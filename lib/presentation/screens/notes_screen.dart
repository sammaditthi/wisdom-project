import 'dart:math' as math;

import 'package:dartz/dartz.dart' show Either, Unit;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/constants.dart';
import '../../core/localization/l10n/app_localizations.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/responsive_utils.dart';
import '../../domain/entities/failure.dart';
import '../../domain/entities/study/bookmark.dart';
import '../../domain/entities/study/read_mark.dart';
import '../providers/app_section_provider.dart';
import '../providers/navigation_tree_provider.dart';
import '../providers/study_space_provider.dart';
import '../widgets/common/category_tab_bar.dart';
import '../widgets/common/save_failed_message.dart';
import '../widgets/common/status_message_view.dart';
import '../widgets/notes/mark_row.dart';

enum _NotesTab { bookmarks, readLater, read }

/// The Notes section: the person's bookmarks, and the texts they marked *Read
/// later* or *Read*, a tab each. Hidden until `kEnableStudySpace` is on.
class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  _NotesTab _tab = _NotesTab.bookmarks;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final gutter = ResponsiveUtils.isTabletOrDesktop(context) ? 32.0 : 16.0;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Home's column, as side padding: the list then scrolls from
            // anywhere on the page, not only over the column.
            final side = math.max(
              gutter,
              (constraints.maxWidth - PaneWidthConstants.pageColumnMax) / 2,
            );

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(side, 24, side, 12),
                  child: Text(
                    l10n.navNotes,
                    style: context.typography.dialogTitle,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: side),
                  child: CategoryTabBar(
                    tabs: [
                      (label: l10n.bookmarks, badge: null),
                      (label: l10n.readMarkLater, badge: null),
                      (label: l10n.readMarkRead, badge: null),
                    ],
                    selectedIndex: _tab.index,
                    onSelected: (index) =>
                        setState(() => _tab = _NotesTab.values[index]),
                  ),
                ),
                Expanded(
                  child: _MarkList(tab: _tab, side: side),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// One tab's rows, newest first, or the message that stands in for them.
class _MarkList extends ConsumerWidget {
  final _NotesTab tab;

  /// The page's side padding.
  final double side;

  const _MarkList({required this.tab, required this.side});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final bookmarks = ref.watch(bookmarksProvider);
    final readMarks = ref.watch(readMarksProvider);
    final tree = ref.watch(navigationTreeProvider);
    // The shell keeps this page alive behind the other sections. Showing it
    // again redraws the rows, so "5 minutes ago" isn't from the last visit.
    ref.watch(selectedAppSectionProvider);

    // `value` is the last good list, which a later read that fails keeps.
    List<MarkRow> readMarkRows(ReadStatus status) => [
      for (final mark in readMarks.value ?? const <ReadMark>[])
        if (mark.status == status) _readMarkRow(context, ref, mark),
    ];
    final (list, rows, emptyTitle) = switch (tab) {
      _NotesTab.bookmarks => (
        bookmarks,
        [
          for (final bookmark in bookmarks.value ?? const <Bookmark>[])
            _bookmarkRow(context, ref, bookmark),
        ],
        l10n.noBookmarks,
      ),
      _NotesTab.readLater => (
        readMarks,
        readMarkRows(ReadStatus.later),
        l10n.nothingToReadLater,
      ),
      _NotesTab.read => (
        readMarks,
        readMarkRows(ReadStatus.read),
        l10n.nothingMarkedAsRead,
      ),
    };

    // Not after a failed read: there may be marks it couldn't list.
    if (rows.isEmpty && list.hasValue && !list.hasError) {
      return StatusMessageView(
        variant: StatusVariant.empty,
        // The button the line below names.
        iconOverride: Icons.bookmark_border,
        title: emptyTitle,
        description: l10n.useBookmarkButton,
      );
    }
    // The names and the paths are the tree's, so the rows wait for it too.
    if (rows.isEmpty || !tree.hasValue) {
      final error = rows.isEmpty ? list.error : tree.error;
      if (error == null) {
        return const StatusMessageView(variant: StatusVariant.loading);
      }
      return StatusMessageView(
        variant: StatusVariant.error,
        title: error is ReloadNeededFailure
            ? l10n.reloadAfterUpdate
            : l10n.errorLoadingContent,
      );
    }

    return ListView.separated(
      // Each tab keeps its own place.
      key: PageStorageKey(tab),
      padding: EdgeInsets.fromLTRB(side, 8, side, 24),
      itemCount: rows.length,
      separatorBuilder: (context, index) => Divider(
        height: 1,
        color: Theme.of(context).colorScheme.outlineVariant,
      ),
      itemBuilder: (context, index) => rows[index],
    );
  }

  MarkRow _bookmarkRow(BuildContext context, WidgetRef ref, Bookmark bookmark) {
    final l10n = AppLocalizations.of(context);

    return MarkRow(
      key: ValueKey(bookmark.nodeKey),
      nodeKey: bookmark.nodeKey,
      markedAt: bookmark.created,
      actions: [
        RemoveMarkButton(
          label: l10n.removeBookmark,
          tooltip: l10n.removeFromBookmarks,
          onPressed: () {
            final bookmarks = ref.read(bookmarkRepositoryProvider);
            _change(
              context,
              bookmarks.removeBookmark(bookmark.nodeKey),
              message: l10n.bookmarkRemoved,
              undo: () => bookmarks.putBack(bookmark),
            );
          },
        ),
      ],
    );
  }

  MarkRow _readMarkRow(BuildContext context, WidgetRef ref, ReadMark mark) {
    final l10n = AppLocalizations.of(context);
    final isLater = mark.status == ReadStatus.later;

    return MarkRow(
      key: ValueKey(mark.nodeKey),
      nodeKey: mark.nodeKey,
      markedAt: mark.since,
      actions: [
        if (isLater)
          MarkAsReadButton(
            onPressed: () {
              final marks = ref.read(readMarkRepositoryProvider);
              _change(
                context,
                marks.setReadMark(mark.nodeKey, ReadStatus.read),
                message: l10n.markedAsRead,
                undo: () => marks.putBack(mark),
              );
            },
          ),
        RemoveMarkButton(
          label: isLater ? l10n.remove : l10n.clear,
          tooltip: isLater ? l10n.removeFromReadLater : l10n.removeFromRead,
          onPressed: () {
            final marks = ref.read(readMarkRepositoryProvider);
            _change(
              context,
              marks.removeReadMark(mark.nodeKey),
              message: isLater
                  ? l10n.removedFromReadLater
                  : l10n.removedFromRead,
              undo: () => marks.putBack(mark),
            );
          },
        ),
      ],
    );
  }

  /// Once [save] has saved, shows [message] with an *Undo* that runs [undo].
  /// [context] is the list's, not a row's: the row is gone by then.
  Future<void> _change(
    BuildContext context,
    Future<Either<Failure, Unit>> save, {
    required String message,
    required Future<Either<Failure, Unit>> Function() undo,
  }) async {
    // Both taken before the wait, as showIfSaveFails does.
    final messenger = ScaffoldMessenger.of(context);
    final undoLabel = AppLocalizations.of(context).undo;

    if (!await showIfSaveFails(context, save)) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          // Otherwise a message with a button stays up until it is tapped.
          persist: false,
          action: SnackBarAction(
            label: undoLabel,
            onPressed: () => showIfSaveFails(context, undo()),
          ),
        ),
      );
  }
}
