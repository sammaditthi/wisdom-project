import 'package:freezed_annotation/freezed_annotation.dart';

import 'text_place.dart';

part 'bookmark.freezed.dart';

/// A bookmark: a sutta, or one paragraph (`study-space-design.md`,
/// *Bookmarks*).
@freezed
abstract class Bookmark with _$Bookmark {
  const Bookmark._();

  const factory Bookmark({
    required String id,

    /// Never a run of paragraphs: [TextPlace.to] is null.
    required TextPlace place,
    required DateTime created,

    /// The canon text version [place] was last checked against.
    required String canon,
  }) = _Bookmark;

  /// The id of a bookmark on [place], made from the place so that two devices
  /// bookmarking it offline make one record: `dn-1-1` for a sutta,
  /// `dn-1-1@0.6` for a paragraph.
  static String idFor(TextPlace place) => switch (place.from) {
    null => place.nodeKey,
    final from => '${place.nodeKey}@${from.text}',
  };
}
