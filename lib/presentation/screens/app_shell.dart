import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/feature_flags.dart';
import '../../core/localization/l10n/app_localizations.dart';
import '../../core/utils/responsive_utils.dart';
import '../providers/app_section_provider.dart';
import '../providers/navigation_rail_provider.dart';
import '../widgets/settings/settings_dialog.dart';
import 'home_screen.dart';
import 'notes_screen.dart';
import 'reader_screen.dart';
import 'research_screen.dart';

/// The sections the rail and the bottom bar offer, in display order. Home
/// waits on [kEnableHome] and Notes on [kEnableStudySpace]; both stay in
/// [AppSection] so nothing else has to change to bring them back.
List<AppSection> get _navSections => [
  if (kEnableHome) AppSection.home,
  AppSection.reader,
  AppSection.research,
  if (kEnableStudySpace) AppSection.notes,
];

/// The app's top-level shell: an icon-only [NavigationRail] on tablet/desktop
/// and a labelled bottom [NavigationBar] on mobile, switching between the
/// [_navSections].
///
/// The sections live in an [IndexedStack] so the ReaderScreen keeps its
/// state (open document tabs, tree expansion, scroll positions) while
/// another section is shown. Each section owns its own Scaffold/AppBar —
/// this shell only owns the navigation chrome.
class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final section = ref.watch(selectedAppSectionProvider);
    final isTabletOrDesktop = ResponsiveUtils.isTabletOrDesktop(context);
    // Hidden only while the Reader shows: its settings menu holds the switch,
    // and other sections have no menu to bring the rail back.
    final railHidden =
        ref.watch(navigationRailHiddenProvider) && section == AppSection.reader;

    // One spec per shown section, in _navSections order. The exhaustive
    // switch means adding a section won't compile until it gets an icon and
    // a label here. Records because the rail and the bottom bar (different
    // destination widget types) share a single definition.
    final sections = [
      for (final s in _navSections)
        switch (s) {
          AppSection.home => (
            icon: Icons.home_outlined,
            selectedIcon: Icons.home,
            label: l10n.navHome,
          ),
          AppSection.reader => (
            icon: Icons.menu_book_outlined,
            selectedIcon: Icons.menu_book,
            label: l10n.navReader,
          ),
          AppSection.research => (
            icon: Icons.auto_awesome_outlined,
            selectedIcon: Icons.auto_awesome,
            label: l10n.navResearch,
          ),
          AppSection.notes => (
            icon: Icons.edit_note_outlined,
            selectedIcon: Icons.edit_note,
            label: l10n.navNotes,
          ),
        },
    ];

    // A position in the nav, not the enum index: with sections hidden the
    // two no longer line up.
    final navIndex = _navSections.indexOf(section);

    void selectSection(int index) {
      ref.read(selectedAppSectionProvider.notifier).state = _navSections[index];
    }

    return Scaffold(
      body: Row(
        children: [
          if (isTabletOrDesktop && !railHidden)
            NavigationRail(
              selectedIndex: navIndex,
              onDestinationSelected: selectSection,
              // VS Code-thin: 48 is still the Material minimum tap target.
              // The 56-wide pill would be squashed, so the filled icon alone
              // marks the selection.
              minWidth: 48,
              useIndicator: false,
              // Icons only. The labels below are still read by screen
              // readers; the tooltips show them on hover and stay out of
              // semantics so the label isn't announced twice.
              labelType: NavigationRailLabelType.none,
              // Settings is not a destination — it opens a dialog over
              // whatever section you are in, so it sits apart, at the foot.
              trailingAtBottom: true,
              trailing: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: IconButton(
                  icon: const Icon(Icons.settings_outlined),
                  tooltip: l10n.settings,
                  onPressed: () => SettingsDialog.show(context),
                ),
              ),
              destinations: [
                for (final s in sections)
                  NavigationRailDestination(
                    icon: Tooltip(
                      message: s.label,
                      excludeFromSemantics: true,
                      child: Icon(s.icon),
                    ),
                    selectedIcon: Tooltip(
                      message: s.label,
                      excludeFromSemantics: true,
                      child: Icon(s.selectedIcon),
                    ),
                    label: Text(s.label),
                  ),
              ],
            ),
          Expanded(
            child: IndexedStack(
              index: section.index,
              // Same exhaustive-switch trick: order matches AppSection.values
              // by construction. Each widget is a canonical const instance,
              // so identical instances are reused every build and the
              // IndexedStack keeps its children's state.
              children: [
                for (final s in AppSection.values)
                  switch (s) {
                    // Off, Home is not built at all, so its clock and sun
                    // maths do not run behind the other sections.
                    AppSection.home =>
                      kEnableHome
                          ? const HomeScreen()
                          : const SizedBox.shrink(),
                    AppSection.reader => const ReaderScreen(),
                    AppSection.research => const ResearchScreen(),
                    // Off, Notes is not built either: it would open notes.db.
                    AppSection.notes =>
                      kEnableStudySpace
                          ? const NotesScreen()
                          : const SizedBox.shrink(),
                  },
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: isTabletOrDesktop
          ? null
          : NavigationBar(
              selectedIndex: navIndex,
              onDestinationSelected: selectSection,
              destinations: [
                for (final s in sections)
                  NavigationDestination(
                    icon: Icon(s.icon),
                    selectedIcon: Icon(s.selectedIcon),
                    label: s.label,
                  ),
              ],
            ),
    );
  }
}
