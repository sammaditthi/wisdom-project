// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_si.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('si'),
  ];

  /// The title of the application
  ///
  /// In en, this message translates to:
  /// **'Sammaditthi'**
  String get appTitle;

  /// Title for the reading screen
  ///
  /// In en, this message translates to:
  /// **'Reader'**
  String get readerTitle;

  /// Tooltip for the app bar menu button while the navigator is hidden
  ///
  /// In en, this message translates to:
  /// **'Show navigator'**
  String get showNavigator;

  /// Tooltip for the app bar menu button while the navigator shows
  ///
  /// In en, this message translates to:
  /// **'Hide navigator'**
  String get hideNavigator;

  /// Label for Pali-only reader layout
  ///
  /// In en, this message translates to:
  /// **'Pali only'**
  String get layoutPaliOnly;

  /// Label for Sinhala-only reader layout
  ///
  /// In en, this message translates to:
  /// **'Sinhala only'**
  String get layoutSinhalaOnly;

  /// Tooltip and screen-reader label of the reader toolbar's layout button, naming the current layout (e.g. Layout: Stacked)
  ///
  /// In en, this message translates to:
  /// **'Layout: {name}'**
  String currentLayout(String name);

  /// Label for side-by-side reader layout showing both Pali and Sinhala horizontally
  ///
  /// In en, this message translates to:
  /// **'Side by side'**
  String get layoutSideBySide;

  /// Label for stacked reader layout showing Pali and Sinhala in alternating paragraphs
  ///
  /// In en, this message translates to:
  /// **'Stacked'**
  String get layoutStacked;

  /// Label for Pali language
  ///
  /// In en, this message translates to:
  /// **'Pali'**
  String get paliLanguageLabel;

  /// Label for Sinhala language
  ///
  /// In en, this message translates to:
  /// **'සිංහල'**
  String get sinhalaLanguageLabel;

  /// Loading indicator text
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// Error message when content fails to load
  ///
  /// In en, this message translates to:
  /// **'Error loading content'**
  String get errorLoadingContent;

  /// Error message when navigation tree fails to load
  ///
  /// In en, this message translates to:
  /// **'Error loading navigation tree'**
  String get errorLoadingTree;

  /// Not shown in the app. The static site's search button reads the Sinhala value from app_si.arb, so do not delete it as unused.
  ///
  /// In en, this message translates to:
  /// **'Search Tipitaka...'**
  String get searchPlaceholder;

  /// Message shown when search returns no results
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get noResultsFound;

  /// Button label to expand all tree nodes
  ///
  /// In en, this message translates to:
  /// **'Expand all'**
  String get expandAll;

  /// Button label to collapse all tree nodes
  ///
  /// In en, this message translates to:
  /// **'Collapse all'**
  String get collapseAll;

  /// Label for settings menu. Also the label of the ⌘, row in the Keyboard shortcuts tab
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// Label for the theme setting in the settings menu
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// Label for the light theme option in the theme selector
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// Label for the app/UI language setting (pure localization of interface labels)
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get appLanguage;

  /// Label for the content language setting — which text/translation is shown for data labels (tree, breadcrumbs, search, dialogs, tabs)
  ///
  /// In en, this message translates to:
  /// **'Content language'**
  String get contentLanguage;

  /// Section header for the Pali letter (conjunct) display switches in the settings menu
  ///
  /// In en, this message translates to:
  /// **'Pali letters'**
  String get paliLetters;

  /// Switch 3 — toggles standard ligatures (rakaransaya, yansaya, repaya and the common conjunct pairs) for Pali text. Default on.
  ///
  /// In en, this message translates to:
  /// **'Standard ligatures'**
  String get paliStandardLigatures;

  /// Switch 2 — toggles the rare old-Pali ligatures that need UN-type fonts. Default off.
  ///
  /// In en, this message translates to:
  /// **'Special Pali letters'**
  String get paliSpecialLetters;

  /// Switch 1 — toggles the touching join (ZWJ before hal) for remaining clusters plus long-to-short vowel shortening. Default on.
  ///
  /// In en, this message translates to:
  /// **'Touching letters'**
  String get paliTouching;

  /// Section header for the screen-layout switches in the settings menu (hide navigation bar)
  ///
  /// In en, this message translates to:
  /// **'App layout'**
  String get appLayout;

  /// Switch that hides the side navigation rail (Reader / Research icons) on tablet and desktop. Saved across restarts.
  ///
  /// In en, this message translates to:
  /// **'Hide navigation bar'**
  String get hideNavigationBar;

  /// Label for font size setting
  ///
  /// In en, this message translates to:
  /// **'Font size'**
  String get fontSize;

  /// Label for small font size option
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get fontSizeSmall;

  /// Label for medium font size option
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get fontSizeMedium;

  /// Label for large font size option
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get fontSizeLarge;

  /// Label for extra large font size option
  ///
  /// In en, this message translates to:
  /// **'Extra large'**
  String get fontSizeExtraLarge;

  /// Button label to close a dialog or screen
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// Hint text shown in search input field. Also the label of the ⇧⌘F row in the Keyboard shortcuts tab, so it names what the box says
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchHint;

  /// Tooltip for toggle button that switches between prefix matching and exact word matching in search
  ///
  /// In en, this message translates to:
  /// **'Exact word match'**
  String get isExactMatchToggle;

  /// Title for the refine search dialog
  ///
  /// In en, this message translates to:
  /// **'Refine search'**
  String get refineSearch;

  /// Label for the refine button/chip
  ///
  /// In en, this message translates to:
  /// **'Refine'**
  String get refine;

  /// Tooltip for the chevron button that expands the dictionary bottom sheet to full height
  ///
  /// In en, this message translates to:
  /// **'Expand'**
  String get expand;

  /// Tooltip for the chevron button that collapses the dictionary bottom sheet to its minimum height
  ///
  /// In en, this message translates to:
  /// **'Collapse'**
  String get collapse;

  /// Label for the scope section in refine dialog
  ///
  /// In en, this message translates to:
  /// **'Scope'**
  String get scope;

  /// Header above the Pali/Sinhala toggle in the Refine Search dialog that chooses which language(s) the search looks in
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get searchLanguageLabel;

  /// Search results tab + section header: combined best matches across all categories
  ///
  /// In en, this message translates to:
  /// **'Top Results'**
  String get searchTabTopResults;

  /// Search results tab + section header: matches in sutta/section/commentary titles
  ///
  /// In en, this message translates to:
  /// **'Titles'**
  String get searchTabTitles;

  /// Search results tab + section header: matches in the body content of texts
  ///
  /// In en, this message translates to:
  /// **'Full Text'**
  String get searchTabFullText;

  /// Search results tab + section header: dictionary definition matches
  ///
  /// In en, this message translates to:
  /// **'Definitions'**
  String get searchTabDefinitions;

  /// Label for a canonical-reference jump result (e.g. typing 'SN 15.3'). Pinned above results, not shown as a browsable tab.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get searchTabReference;

  /// Header above the list of the user's recent search queries
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get recentSearches;

  /// Tooltip on the ✕ that deletes one entry from the recent searches list
  ///
  /// In en, this message translates to:
  /// **'Remove from recent searches'**
  String get removeRecentSearch;

  /// Expand link revealing additional secondary matches from the same text
  ///
  /// In en, this message translates to:
  /// **'Show {count} more'**
  String viewMore(int count);

  /// Expand link under a definition cut to two lines, showing its full meaning, or under the recent searches, showing the older ones
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get showMore;

  /// Collapse link that hides the expanded secondary matches, a definition's full meaning, or the older recent searches, again
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get showLess;

  /// Button in a Top results section header that opens that section's own tab
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// Footer under a results list that shows only the first part of the matches
  ///
  /// In en, this message translates to:
  /// **'Viewing {shown} out of {total} results'**
  String viewingResults(int shown, int total);

  /// Button label to reset to defaults
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// Button label to clear selections. Also on a row of the Notes page's Read tab: takes that one text off it
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// Label for the action that clears all recent searches
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAll;

  /// Label for 'All' scope chip (no filter)
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get scopeAll;

  /// Label for Sutta Pitaka scope chip
  ///
  /// In en, this message translates to:
  /// **'Sutta'**
  String get scopeSutta;

  /// Label for Vinaya Pitaka scope chip
  ///
  /// In en, this message translates to:
  /// **'Vinaya'**
  String get scopeVinaya;

  /// Label for Abhidhamma Pitaka scope chip
  ///
  /// In en, this message translates to:
  /// **'Abhidhamma'**
  String get scopeAbhidhamma;

  /// Label for Commentaries (Atthakatha) scope chip
  ///
  /// In en, this message translates to:
  /// **'Commentaries'**
  String get scopeCommentaries;

  /// Scope chip for the books outside the Tipitaka and commentaries (tree node 'anya', e.g. Visuddhimagga)
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get scopeOther;

  /// Match menu option: the words may be anywhere in the same text, in any order
  ///
  /// In en, this message translates to:
  /// **'Anywhere in the same text'**
  String get anywhereInText;

  /// Tooltip for the app bar search icon on phones; tapping it opens the search field
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get openSearch;

  /// Tooltip for the filter-row button that opens the match options menu
  ///
  /// In en, this message translates to:
  /// **'Match options'**
  String get matchOptions;

  /// Match menu section header: how each typed word is matched
  ///
  /// In en, this message translates to:
  /// **'How each word matches'**
  String get matchEachWord;

  /// Match menu option and button label: a word matches anything that starts with it
  ///
  /// In en, this message translates to:
  /// **'Starts with'**
  String get matchStartsWith;

  /// Tooltip on the Starts with option
  ///
  /// In en, this message translates to:
  /// **'Finds the word and its longer forms'**
  String get matchStartsWithHint;

  /// Match menu option and button label: only the exact word matches
  ///
  /// In en, this message translates to:
  /// **'Exact word'**
  String get matchWholeWord;

  /// Tooltip on the Exact word option
  ///
  /// In en, this message translates to:
  /// **'Finds only the exact word'**
  String get matchWholeWordHint;

  /// Match menu section header, shown for two or more words
  ///
  /// In en, this message translates to:
  /// **'How words sit together'**
  String get matchHowWordsSit;

  /// Match menu option: the words must be together, as typed
  ///
  /// In en, this message translates to:
  /// **'As a phrase'**
  String get matchPhrase;

  /// Tooltip on the As a phrase option
  ///
  /// In en, this message translates to:
  /// **'Finds the words together, in the order typed'**
  String get matchPhraseHint;

  /// Short form of As a phrase, added to the match button label
  ///
  /// In en, this message translates to:
  /// **'Phrase'**
  String get matchPhraseShort;

  /// Tooltip on the Anywhere in the same text option
  ///
  /// In en, this message translates to:
  /// **'Finds the words in any order'**
  String get matchAnywhereHint;

  /// Short form of Anywhere in the same text, added to the match button label
  ///
  /// In en, this message translates to:
  /// **'Anywhere'**
  String get matchAnywhereShort;

  /// Match menu option: the words must be within a few words of each other
  ///
  /// In en, this message translates to:
  /// **'Near each other'**
  String get matchNear;

  /// Tooltip on the Near each other option
  ///
  /// In en, this message translates to:
  /// **'Finds the words close together'**
  String get matchNearHint;

  /// Short form of Near each other, added to the match button label
  ///
  /// In en, this message translates to:
  /// **'Gap {count}'**
  String matchNearShort(int count);

  /// Distance shown beside the - / + stepper under Near each other
  ///
  /// In en, this message translates to:
  /// **'Within {count} words'**
  String matchNearWithin(int count);

  /// Tooltip for the - button of the distance stepper
  ///
  /// In en, this message translates to:
  /// **'Smaller gap'**
  String get smallerGap;

  /// Tooltip for the + button of the distance stepper
  ///
  /// In en, this message translates to:
  /// **'Larger gap'**
  String get largerGap;

  /// Match menu action: back to Starts with, As a phrase, distance 10
  ///
  /// In en, this message translates to:
  /// **'Reset to default'**
  String get resetToDefault;

  /// Message shown when dictionary lookup returns no results
  ///
  /// In en, this message translates to:
  /// **'No definitions found'**
  String get noDefinitionsFound;

  /// Title for dictionary lookup feature
  ///
  /// In en, this message translates to:
  /// **'Dictionary'**
  String get dictionaryLookup;

  /// Error message when dictionary lookup fails
  ///
  /// In en, this message translates to:
  /// **'Error loading definitions'**
  String get errorLoadingDefinitions;

  /// Label for button to navigate to commentary (atthakatha) of current text
  ///
  /// In en, this message translates to:
  /// **'Commentary'**
  String get commentary;

  /// Label for button to navigate to root text (sutta) from commentary
  ///
  /// In en, this message translates to:
  /// **'Root text'**
  String get rootText;

  /// Tooltip for button to scroll to the beginning of the sutta when opened mid-document from FTS
  ///
  /// In en, this message translates to:
  /// **'Go to beginning'**
  String get scrollToBeginning;

  /// Tooltip for the reader's previous buttons (toolbar and end of text), naming the sutta stepped to
  ///
  /// In en, this message translates to:
  /// **'Previous: {name}'**
  String previousSutta(String name);

  /// Tooltip for the reader's next buttons (toolbar and end of text), naming the sutta stepped to
  ///
  /// In en, this message translates to:
  /// **'Next: {name}'**
  String nextSutta(String name);

  /// Small word above the sutta name on the previous button at the end of the text
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// Small word above the sutta name on the next button at the end of the text
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// Placeholder text for the in-page search text field
  ///
  /// In en, this message translates to:
  /// **'Find in page'**
  String get findInPage;

  /// Shown when in-page search finds no matches
  ///
  /// In en, this message translates to:
  /// **'0 / 0'**
  String get noInPageMatches;

  /// Tooltip for previous match button in in-page search
  ///
  /// In en, this message translates to:
  /// **'Previous match'**
  String get previousMatch;

  /// Tooltip for next match button in in-page search
  ///
  /// In en, this message translates to:
  /// **'Next match'**
  String get nextMatch;

  /// Tooltip for the backspace key on the dictionary search keyboard
  ///
  /// In en, this message translates to:
  /// **'Backspace'**
  String get backspace;

  /// Label for 'All' dictionary filter chip (no filter)
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get dictFilterAll;

  /// Label for Sinhala dictionary filter chip
  ///
  /// In en, this message translates to:
  /// **'Sinhala'**
  String get dictFilterSinhala;

  /// Label for English dictionary filter chip
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get dictFilterEnglish;

  /// Title for the refine dictionaries dialog
  ///
  /// In en, this message translates to:
  /// **'Refine dictionaries'**
  String get dictRefineTitle;

  /// Section label in the refine dictionaries dialog
  ///
  /// In en, this message translates to:
  /// **'DICTIONARIES'**
  String get dictRefineSectionLabel;

  /// Button label to dismiss a dialog after completing changes
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// Error message shown when a URL cannot be launched
  ///
  /// In en, this message translates to:
  /// **'Could not open link'**
  String get couldNotOpenLink;

  /// Title shown in any panel when the server is unreachable (no network, timeout, etc.)
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the server'**
  String get statusOfflineTitle;

  /// Supporting line shown under statusOfflineTitle
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get statusOfflineDescription;

  /// Specific error title shown in the search panel when a non-network failure occurs
  ///
  /// In en, this message translates to:
  /// **'Error loading results'**
  String get errorLoadingSearch;

  /// Supporting line shown under each panel-specific error title (errorLoadingSearch, errorLoadingTree, errorLoadingContent, errorLoadingDefinitions).
  ///
  /// In en, this message translates to:
  /// **'Please try again in a moment.'**
  String get statusErrorDescription;

  /// Shown in the search panel when the query is empty or otherwise invalid
  ///
  /// In en, this message translates to:
  /// **'Enter a valid search query'**
  String get statusInvalidQuery;

  /// Empty state for a specific search category tab
  ///
  /// In en, this message translates to:
  /// **'No {category} found'**
  String statusNoResultsForCategory(String category);

  /// Homage shown above the reader's empty state. English rendering by Ven. Katukurunde Ñāṇananda, The Law of Dependent Arising, p. 15 — https://seeingthroughthenet.net/wp-content/uploads/2016/12/The-Law-of-Dependent-Arising_LE_Rev_1.0.pdf
  ///
  /// In en, this message translates to:
  /// **'Homage be! To the Fortunate One – the Worthy, Fully Enlightened!'**
  String get readerEmptyHomage;

  /// Empty state shown in the reader before any text has been selected
  ///
  /// In en, this message translates to:
  /// **'Select a text from the navigator to begin reading'**
  String get statusSelectSuttaToRead;

  /// Empty state shown in the reader when the loaded document has no pages in range
  ///
  /// In en, this message translates to:
  /// **'No content to display'**
  String get statusNoContentToDisplay;

  /// Empty state shown in the navigation tree when no root nodes exist
  ///
  /// In en, this message translates to:
  /// **'No content available'**
  String get statusNoTreeContent;

  /// Label of the Home destination in the navigation rail / bottom navigation bar
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// Label of the Reader (Tipitaka reading) destination in the navigation rail / bottom navigation bar
  ///
  /// In en, this message translates to:
  /// **'Reader'**
  String get navReader;

  /// Label of the Research (AI Q&A) destination in the navigation rail / bottom navigation bar
  ///
  /// In en, this message translates to:
  /// **'Research'**
  String get navResearch;

  /// Label of the Notes destination in the navigation rail / bottom navigation bar
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get navNotes;

  /// Button that clears the Q&A transcript to start a fresh conversation
  ///
  /// In en, this message translates to:
  /// **'New chat'**
  String get researchNewChat;

  /// Placeholder shown in the Q&A dialog before the first question is asked
  ///
  /// In en, this message translates to:
  /// **'Ask a question from the Pali Canon.'**
  String get researchEmptyState;

  /// Research: the faint second line under the empty state, saying where a question goes before one is typed. Short on purpose — the fuller statement is researchPrivacyDetail in Settings
  ///
  /// In en, this message translates to:
  /// **'Supported by Google Gemini (free tier). Do not include any personal information.'**
  String get researchPrivacyNote;

  /// Hint text inside the Q&A question input field, shown on every turn. Names no part of the corpus — the store holds the commentaries too. The field has no labelText, so this doubles as its accessible name and must not be empty
  ///
  /// In en, this message translates to:
  /// **'Ask your question'**
  String get researchInputHint;

  /// Tooltip on the send button in the Q&A dialog
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get researchSend;

  /// Label for the Fast answer mode in the Research mode switch (flash-lite model tier)
  ///
  /// In en, this message translates to:
  /// **'Fast'**
  String get researchModeFast;

  /// One-line hint under the Fast option in the Research mode menu
  ///
  /// In en, this message translates to:
  /// **'Fastest answers'**
  String get researchModeFastHint;

  /// Label for the Thinking answer mode in the Research mode switch (full-flash model tier)
  ///
  /// In en, this message translates to:
  /// **'Thinking'**
  String get researchModeThinking;

  /// One-line hint under the Thinking option in the Research mode menu
  ///
  /// In en, this message translates to:
  /// **'Deeper reasoning'**
  String get researchModeThinkingHint;

  /// Tooltip on the Fast/Thinking mode switch button in the Research header
  ///
  /// In en, this message translates to:
  /// **'Answer mode'**
  String get researchModeTooltip;

  /// In-flight loading row label shown while waiting for an answer in Fast mode
  ///
  /// In en, this message translates to:
  /// **'Answering…'**
  String get researchBusyFast;

  /// In-flight loading row label shown while waiting for an answer in Thinking mode
  ///
  /// In en, this message translates to:
  /// **'Thinking…'**
  String get researchBusyThinking;

  /// Small label at the top of the bottom sheet showing one citation's details
  ///
  /// In en, this message translates to:
  /// **'Cited source'**
  String get researchCitedSource;

  /// Label above the English SuttaCentral snippet in the citation peek — the passage the answer was grounded on
  ///
  /// In en, this message translates to:
  /// **'Matched passage · SuttaCentral'**
  String get researchMatchedPassage;

  /// Heading above chips for sources the answer was grounded on but did not cite inline
  ///
  /// In en, this message translates to:
  /// **'Other sources'**
  String get researchOtherSources;

  /// Button in the citation sheet that opens the cited text in a reader tab
  ///
  /// In en, this message translates to:
  /// **'Open in reader'**
  String get researchOpenInReader;

  /// Shown in the citation sheet when the cited source has no concordance entry to open in the reader
  ///
  /// In en, this message translates to:
  /// **'This source isn\'t linked to this edition yet.'**
  String get researchCitationNotLinked;

  /// Action that copies the shareable URL of a text (citation sheet, the reader's ⋮ menu)
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get copyLink;

  /// Confirmation after a link was copied (the citation sheet's button label, or a snackbar in the reader)
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get linkCopied;

  /// The reader's ⋮ menu row that copies the breadcrumb: the text's place in the Tipitaka, names joined by ›
  ///
  /// In en, this message translates to:
  /// **'Copy path'**
  String get copyPath;

  /// Snackbar in the reader after Copy path
  ///
  /// In en, this message translates to:
  /// **'Path copied'**
  String get pathCopied;

  /// The reader's bookmark menu: the row ticked while the text is bookmarked. A noun
  ///
  /// In en, this message translates to:
  /// **'Bookmark'**
  String get bookmark;

  /// Tooltip of the reader's bookmark button while the text is not bookmarked. A verb
  ///
  /// In en, this message translates to:
  /// **'Bookmark'**
  String get bookmarkAction;

  /// Tooltip of the reader's bookmark button while the text is bookmarked
  ///
  /// In en, this message translates to:
  /// **'Bookmarked'**
  String get bookmarked;

  /// The reader's bookmark menu: the row that keeps the text for later. Replaces the Read mark. Also the Notes page's tab that lists those texts
  ///
  /// In en, this message translates to:
  /// **'Read later'**
  String get readMarkLater;

  /// The reader's bookmark menu: the row that marks the text as read (past tense). Replaces the Read later mark. Also the Notes page's tab that lists those texts
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get readMarkRead;

  /// Snackbar when a bookmark or read mark could not be saved
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Try again.'**
  String get saveFailed;

  /// On the web, when this tab is too old to save or to list bookmarks and read marks: a newer version of the app has changed the database
  ///
  /// In en, this message translates to:
  /// **'The app was updated in another tab. Reload this page to continue.'**
  String get reloadAfterUpdate;

  /// The Notes page's tab that lists the bookmarked texts
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get bookmarks;

  /// The Notes page: button on a row of the Bookmarks tab
  ///
  /// In en, this message translates to:
  /// **'Remove bookmark'**
  String get removeBookmark;

  /// The Notes page: button on a row of the Read later tab. Moves the text to the Read tab
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get markAsRead;

  /// The Notes page: button that takes a text off the Read later tab
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// The Notes page on a phone: tooltip on the ✕ of a row of the Bookmarks tab
  ///
  /// In en, this message translates to:
  /// **'Remove from bookmarks'**
  String get removeFromBookmarks;

  /// The Notes page on a phone: tooltip on the ✕ of a row of the Read later tab
  ///
  /// In en, this message translates to:
  /// **'Remove from Read later'**
  String get removeFromReadLater;

  /// The Notes page on a phone: tooltip on the ✕ of a row of the Read tab
  ///
  /// In en, this message translates to:
  /// **'Remove from Read'**
  String get removeFromRead;

  /// Button on the Notes page's messages: puts back the mark just changed
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// The Notes page: message after a bookmark is removed
  ///
  /// In en, this message translates to:
  /// **'Bookmark removed'**
  String get bookmarkRemoved;

  /// The Notes page: message after a text moves from Read later to Read
  ///
  /// In en, this message translates to:
  /// **'Marked as read'**
  String get markedAsRead;

  /// The Notes page: message after a text is taken off the Read later tab
  ///
  /// In en, this message translates to:
  /// **'Removed from Read later'**
  String get removedFromReadLater;

  /// The Notes page: message after a text is taken off the Read tab
  ///
  /// In en, this message translates to:
  /// **'Removed from Read'**
  String get removedFromRead;

  /// The Notes page: the Bookmarks tab while it is empty
  ///
  /// In en, this message translates to:
  /// **'No bookmarks yet'**
  String get noBookmarks;

  /// The Notes page: the Read later tab while it is empty
  ///
  /// In en, this message translates to:
  /// **'Nothing to read later yet'**
  String get nothingToReadLater;

  /// The Notes page: the Read tab while it is empty
  ///
  /// In en, this message translates to:
  /// **'Nothing marked as read yet'**
  String get nothingMarkedAsRead;

  /// The Notes page: under the message of an empty tab
  ///
  /// In en, this message translates to:
  /// **'Use the bookmark button while reading'**
  String get useBookmarkButton;

  /// Snackbar when opening a reader tab is refused because the most tabs allowed are already open
  ///
  /// In en, this message translates to:
  /// **'You have {count} tabs open. Close one before opening another.'**
  String tabLimitReached(int count);

  /// Button to re-send the last question after a retriable Q&A error
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get researchRetry;

  /// Q&A error when the answer service can't be reached (offline / unreachable)
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t connect. Check your internet and try again.'**
  String get researchErrorOffline;

  /// Q&A error when the request exceeded the client timeout or the gateway timed out
  ///
  /// In en, this message translates to:
  /// **'This is taking longer than usual. Please try again.'**
  String get researchErrorTimeout;

  /// Q&A error when the rate limit / quota is exhausted; retry later. Shown in Fast mode (already the most generous quota, so no mode hint)
  ///
  /// In en, this message translates to:
  /// **'Research has had a lot of questions just now. Please try again in a few minutes.'**
  String get researchErrorRateLimited;

  /// Q&A rate-limit error shown in Thinking mode; adds a hint to switch to Fast mode, which has more quota
  ///
  /// In en, this message translates to:
  /// **'Research has had a lot of questions just now. Try again in a few minutes, or switch to Fast mode.'**
  String get researchErrorRateLimitedThinking;

  /// Q&A error when the service is unavailable, cold-starting, or upstream is overloaded
  ///
  /// In en, this message translates to:
  /// **'Research is busy right now. Please try again in a moment.'**
  String get researchErrorServiceBusy;

  /// Q&A error when the app is not authorised (401/403) — a build issue, not user-fixable, so no retry
  ///
  /// In en, this message translates to:
  /// **'Research isn\'t available right now. Please try again later.'**
  String get researchErrorNotAuthorised;

  /// Q&A error when the model can't answer (safety block / empty answer); the user should rephrase
  ///
  /// In en, this message translates to:
  /// **'I couldn\'t find an answer to that in the canon. Try rephrasing, or ask about a specific teaching.'**
  String get researchErrorCannotAnswer;

  /// Generic Q&A error for a server fault or a malformed response; retry
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our end. Please try again.'**
  String get researchErrorServerError;

  /// Q&A error when the server was killed for exceeding its compute limit (Cloudflare 1102); retry usually succeeds
  ///
  /// In en, this message translates to:
  /// **'That answer took too much to finish. Please try again — a simpler question may help.'**
  String get researchErrorResourceLimit;

  /// Neutral notice (paired with Retry) when reopening a chat whose last question never received an answer — the original error was transient state and is gone
  ///
  /// In en, this message translates to:
  /// **'This question wasn\'t answered yet.'**
  String get researchQuestionNotAnswered;

  /// Header above the list of saved research chats
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get researchRecent;

  /// Placeholder in the Recent panel when no chats have been saved
  ///
  /// In en, this message translates to:
  /// **'No chats yet'**
  String get researchNoRecentChats;

  /// Banner shown in place of the input once a chat has used all its turns
  ///
  /// In en, this message translates to:
  /// **'This chat has reached its length limit. Start a new chat to continue.'**
  String get researchChatLimitReached;

  /// Tooltip/label for deleting a saved chat from the Recent panel
  ///
  /// In en, this message translates to:
  /// **'Delete chat'**
  String get researchDeleteChat;

  /// Relative timestamp for under a minute ago
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get relativeTimeJustNow;

  /// Relative timestamp, minutes granularity
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute ago} other{{count} minutes ago}}'**
  String relativeTimeMinutesAgo(int count);

  /// Relative timestamp, hours granularity
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour ago} other{{count} hours ago}}'**
  String relativeTimeHoursAgo(int count);

  /// Relative timestamp for one calendar day ago
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get relativeTimeYesterday;

  /// Relative timestamp, days granularity (2–6 days; older shows a date)
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} days ago}}'**
  String relativeTimeDaysAgo(int count);

  /// Headline of the first-visit screen while the browser downloads the texts and the dictionary
  ///
  /// In en, this message translates to:
  /// **'Downloading the texts'**
  String get databaseInstallTitle;

  /// Explanation under the first-visit progress bar: why the download is happening, and that the app waits for all of it
  ///
  /// In en, this message translates to:
  /// **'The texts and the dictionary are saved on this device for offline reading. The app opens when the download finishes.'**
  String get databaseInstallDescription;

  /// Line under the first-visit explanation, in every browser (Chrome too): the browser the web app is tested in
  ///
  /// In en, this message translates to:
  /// **'Works best in Google Chrome.'**
  String get databaseInstallBrowserHint;

  /// Shown on the first-visit screen while the browser is checked and old copies are swept, before any download starts
  ///
  /// In en, this message translates to:
  /// **'Getting ready…'**
  String get databaseInstallPreparing;

  /// Progress under the first-visit download bar, over every database together: a whole percentage, then megabytes
  ///
  /// In en, this message translates to:
  /// **'{percent}% · {received} MB of {total} MB'**
  String databaseInstallProgress(int percent, int received, int total);

  /// First-visit failure title when the storage the databases need is unavailable: a browser without it, or one whose storage check failed once
  ///
  /// In en, this message translates to:
  /// **'The texts could not be saved here'**
  String get databaseInstallUnsupportedTitle;

  /// First-visit failure message: a retry may work, otherwise switch to the browser that works
  ///
  /// In en, this message translates to:
  /// **'If trying again doesn\'t help, use Google Chrome.'**
  String get databaseInstallUnsupportedDescription;

  /// First-visit failure title when the browser refuses the storage the texts need
  ///
  /// In en, this message translates to:
  /// **'Not enough space'**
  String get databaseInstallOutOfSpaceTitle;

  /// First-visit failure message when storage was refused; a private window can also refuse it
  ///
  /// In en, this message translates to:
  /// **'There is not enough space on this device for the texts. Free some space and try again.'**
  String get databaseInstallOutOfSpaceDescription;

  /// First-visit failure title when the download stopped or arrived incomplete
  ///
  /// In en, this message translates to:
  /// **'The download did not finish'**
  String get databaseInstallFailedTitle;

  /// First-visit failure message for a stopped download or a saved copy that will not open. 'Site settings' and 'Delete data' are Chrome's own labels; deleting the site's data is the only way to clear a broken copy
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again. To reset, open Chrome\'s site settings → Delete data.'**
  String get databaseInstallFailedDescription;

  /// Button on the first-visit screen that starts the failed download again
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get databaseInstallRetry;

  /// Static web site only: link in a sutta or chapter page's toolbar that opens the same page in the app (Flutter web), in a new tab
  ///
  /// In en, this message translates to:
  /// **'Read in the app'**
  String get readInApp;

  /// Tooltip and accessible name of a ⋮ menu: the reader toolbar's in the app, and the static web site toolbar's on narrow screens
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get moreOptions;

  /// Not shown yet: kept for the system share sheet, a planned row in the reader's ⋮ menu
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// App on the web only: item in the reader's ⋮ menu that opens the text being read on the static web site, in a new tab
  ///
  /// In en, this message translates to:
  /// **'Open as HTML page'**
  String get openAsHtmlPage;

  /// Item in the reader's ⋮ menu that opens the text being read on suttacentral.net, in its English translation where there is one. SuttaCentral is a name: never translated
  ///
  /// In en, this message translates to:
  /// **'Open on SuttaCentral'**
  String get openOnSuttaCentral;

  /// Tooltip of the reader toolbar's sliders button, which holds only the settings you change while reading (font size, hide navigation bar)
  ///
  /// In en, this message translates to:
  /// **'Reader settings'**
  String get readerSettings;

  /// Settings dialog: name of the tab holding appearance, language and Pali letters
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get settingsGeneral;

  /// Settings dialog: name of the credits tab. Pali for rejoicing in another's merit; left untranslated in English
  ///
  /// In en, this message translates to:
  /// **'Anumodanā'**
  String get settingsAnumodana;

  /// Settings > General: section header above the theme control
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// Settings > General: section header above the app- and content-language controls
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// Settings > General: the dark option of the theme control
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// Settings > General: hint under the theme control explaining why the Dark option cannot be chosen yet
  ///
  /// In en, this message translates to:
  /// **'A dark theme is coming soon.'**
  String get themeDarkComingSoon;

  /// Settings > General: one-line explanation of what the app-language control changes
  ///
  /// In en, this message translates to:
  /// **'The language you\'d like the app to use.'**
  String get appLanguageHint;

  /// Settings > General: one-line explanation of what the content-language control changes
  ///
  /// In en, this message translates to:
  /// **'The language of titles such as sutta names.'**
  String get contentLanguageHint;

  /// Settings > General: one-line explanation of the three Pali-letter switches
  ///
  /// In en, this message translates to:
  /// **'How joined Pali letters are shown.'**
  String get paliLettersHint;

  /// Settings > General: section header above what Research sends to Google
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacy;

  /// Settings > General > Privacy: what Google's unpaid-tier terms allow it to do with a question. Checked against ai.google.dev/gemini-api/terms on 2026-10-24; re-check if the Worker ever moves to the paid tier, where Google does not use prompts to improve its products
  ///
  /// In en, this message translates to:
  /// **'Research sends your question to Google Gemini to answer it. On the free service we use, Google may use that information to improve its services, and reviewers may read it. Do not include any personal information.'**
  String get researchPrivacyDetail;

  /// Settings > Anumodanā: section header above the thanks to the reciters who preserved the canon orally
  ///
  /// In en, this message translates to:
  /// **'The Bhāṇaka lineage'**
  String get anumodanaLineage;

  /// Settings > Anumodanā: the thanks to the reciters. Placeholder wording, to be reviewed
  ///
  /// In en, this message translates to:
  /// **'To the lineages of reciters who held the Tipiṭaka in memory and passed it on, generation by generation.'**
  String get anumodanaLineageBody;

  /// Settings > Anumodanā: section header above the editions the app's text comes from
  ///
  /// In en, this message translates to:
  /// **'Text sources'**
  String get anumodanaTextSources;

  /// Settings > Anumodanā: what tipitaka.lk supplies, and its licence. The licence covers the Buddha Jayanti Pali text and its Sinhala translation, not the aṭṭhakathā
  ///
  /// In en, this message translates to:
  /// **'The digital edition of the Buddha Jayanti Pali text, its Sinhala translation, and the aṭṭhakathā.\nPali text and Sinhala translation under CC BY-ND 4.0.'**
  String get anumodanaTipitakaLkUse;

  /// Settings > Anumodanā: the two things SuttaCentral supplies, and its licence. Named, not explained — a credit says what the source gives, as the tipitaka.lk row above it does, and leaves what we do with it to where it is used
  ///
  /// In en, this message translates to:
  /// **'English translations and sutta numbering.\nCC0 1.0.'**
  String get anumodanaSuttaCentralUse;

  /// Settings > Anumodanā: section header above the bundled dictionaries
  ///
  /// In en, this message translates to:
  /// **'Dictionaries'**
  String get anumodanaDictionaries;

  /// Settings > Anumodanā: one line saying what the dictionaries below are for, and why they are in this order
  ///
  /// In en, this message translates to:
  /// **'The dictionaries used for word lookups, listed alphabetically.'**
  String get anumodanaDictionariesHint;

  /// Settings > Anumodanā: label above the dictionaries that translate Pali into Sinhala
  ///
  /// In en, this message translates to:
  /// **'Pali – Sinhala'**
  String get anumodanaDictGroupSinhala;

  /// Settings > Anumodanā: label above the dictionaries that translate Pali into English
  ///
  /// In en, this message translates to:
  /// **'Pali – English'**
  String get anumodanaDictGroupEnglish;

  /// Settings > Anumodanā: the Digital Pali Dictionary's required citation and licence. Proper names and the version are not translated
  ///
  /// In en, this message translates to:
  /// **'Bodhirasa Bhikkhu, Digital Pāḷi Dictionary v0.2.20250709. CC BY-NC-SA 4.0.'**
  String get anumodanaDpdLicence;

  /// Settings > Anumodanā: section header above the credits for converting between letters — the Singlish scheme, the code our Singlish search is adapted from, and the Pali script converter. A future Singlish key-chart tab takes a typing name, not this one
  ///
  /// In en, this message translates to:
  /// **'Transliteration'**
  String get anumodanaTransliteration;

  /// Settings > Anumodanā: what the UCSC Language Technology Research Laboratory supplies. SinGlish is their name for the scheme and is not translated
  ///
  /// In en, this message translates to:
  /// **'The SinGlish scheme for typing Sinhala in English letters.'**
  String get anumodanaUcscSinglishUse;

  /// Settings > Anumodanā: what Open-SL's sinhala-unicode-converter supplies, and its licence. Say 'adapted', never that we use it unchanged: the divergences are listed in singlish_transliterator.dart. The MIT notice itself is registered in main.dart
  ///
  /// In en, this message translates to:
  /// **'The code Singlish search is adapted from.\nMIT.'**
  String get anumodanaSinhalaUnicodeConverterUse;

  /// Settings > Anumodanā: what pali-converter does for the app (at build time, in tools/dict-populate.js), who made it, and on what terms. Its source header requires the author's permission for any use, which the project holds in writing. Proper names are not translated
  ///
  /// In en, this message translates to:
  /// **'Conversion of romanized Pali into Sinhala letters.\nPath Nirvana Foundation. Used with permission.'**
  String get anumodanaPaliConverterUse;

  /// Settings > Anumodanā: section header above the credit for the moon images on Home's Today card
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get anumodanaImages;

  /// Settings > Anumodanā: what NASA's Scientific Visualization Studio supplies. 'Images', not 'photographs': they are rendered from spacecraft data. Sinhala says ඡායාරූප all the same: රූප alone reads as the Dhamma term. Nothing that reads as NASA endorsing the app
  ///
  /// In en, this message translates to:
  /// **'The images of the moon.'**
  String get anumodanaNasaMoonUse;

  /// Settings > Anumodanā: section header above Buddhist Sun, the app whose ideas the dawn, midday and uposatha times follow
  ///
  /// In en, this message translates to:
  /// **'Inspiration'**
  String get anumodanaInspiration;

  /// Settings > Anumodanā: what Buddhist Sun inspired, and who made it. Ideas only, no code: nothing that says we use or adapt it. Proper names are not translated
  ///
  /// In en, this message translates to:
  /// **'The first idea for Vinaya times.\nBhante Subhuti.'**
  String get anumodanaBuddhistSunUse;

  /// Settings > Anumodanā: section header above the thanks to everyone who helped build the app
  ///
  /// In en, this message translates to:
  /// **'Those who contributed'**
  String get anumodanaContributors;

  /// Settings > Anumodanā: thanks to everyone who helped build the app, ending in an aspiration for them. The Sinhala is the original and the English follows it: the two gifts named are guidance and time, and wisdom is what is wished for them, not what they gave
  ///
  /// In en, this message translates to:
  /// **'To all who offered their guidance and time — may it help you grow in wisdom.'**
  String get anumodanaContributorsBody;

  /// Settings > Anumodanā: section header above the font licence and the open-source licences
  ///
  /// In en, this message translates to:
  /// **'Licences'**
  String get anumodanaLicences;

  /// Settings > Anumodanā: link that opens Flutter's licence list
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get openSourceLicences;

  /// Settings > General: section header above the version
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// Settings > General: label of the row showing the running build. The number itself is not localized
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get versionLabel;

  /// Accessible name of the button that opens a credited source's website
  ///
  /// In en, this message translates to:
  /// **'Open {name}'**
  String openLinkTo(String name);

  /// Settings dialog: name of the tab listing every keyboard shortcut (desktop only). Also the label of the ⌘/ row in that tab
  ///
  /// In en, this message translates to:
  /// **'Keyboard shortcuts'**
  String get settingsKeyboardShortcuts;

  /// Keyboard shortcuts tab: section of the search keys
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get shortcutGroupSearch;

  /// Keyboard shortcuts tab: section of the keys used in the reader (tabs, previous/next text, navigator, font size, scroll)
  ///
  /// In en, this message translates to:
  /// **'Reader'**
  String get shortcutGroupReader;

  /// Keyboard shortcuts tab: section of the keys that switch the reading layout
  ///
  /// In en, this message translates to:
  /// **'Layout'**
  String get shortcutGroupLayout;

  /// Keyboard shortcuts tab: last section, the keys that work anywhere in the app (Settings, this list, copy, Esc)
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get shortcutGroupApp;

  /// Keyboard shortcuts tab: row for the down-arrow key that moves from the search box into the results, or into the recent searches while the box is empty
  ///
  /// In en, this message translates to:
  /// **'Go to results'**
  String get shortcutGoToResults;

  /// Keyboard shortcuts tab: row for the key that moves to the previous reader tab
  ///
  /// In en, this message translates to:
  /// **'Previous tab'**
  String get shortcutPreviousTab;

  /// Keyboard shortcuts tab: row for the key that moves to the next reader tab
  ///
  /// In en, this message translates to:
  /// **'Next tab'**
  String get shortcutNextTab;

  /// Keyboard shortcuts tab: row for the key that closes the active reader tab
  ///
  /// In en, this message translates to:
  /// **'Close tab'**
  String get shortcutCloseTab;

  /// Keyboard shortcuts tab: row for the key that opens the previous text (sutta, commentary section…), like the toolbar's previous button
  ///
  /// In en, this message translates to:
  /// **'Previous text'**
  String get shortcutPreviousText;

  /// Keyboard shortcuts tab: row for the key that opens the next text (sutta, commentary section…), like the toolbar's next button
  ///
  /// In en, this message translates to:
  /// **'Next text'**
  String get shortcutNextText;

  /// Keyboard shortcuts tab: row for the key that shows or hides the navigator (the tree of texts)
  ///
  /// In en, this message translates to:
  /// **'Show/hide navigator'**
  String get shortcutToggleNavigator;

  /// Keyboard shortcuts tab: row for the key that moves the reader menu's Font size slider up
  ///
  /// In en, this message translates to:
  /// **'Increase font size'**
  String get shortcutIncreaseFontSize;

  /// Keyboard shortcuts tab: row for the key that moves the reader menu's Font size slider down
  ///
  /// In en, this message translates to:
  /// **'Decrease font size'**
  String get shortcutDecreaseFontSize;

  /// Keyboard shortcuts tab: row for the key that returns the font size to its default
  ///
  /// In en, this message translates to:
  /// **'Reset font size'**
  String get shortcutResetFontSize;

  /// Keyboard shortcuts tab: row for the up and down arrow keys, which scroll the text a little
  ///
  /// In en, this message translates to:
  /// **'Scroll'**
  String get shortcutScroll;

  /// Keyboard shortcuts tab: row for Page Up and Page Down (fn + arrow on a Mac laptop), which scroll the text a page
  ///
  /// In en, this message translates to:
  /// **'Scroll a page'**
  String get shortcutScrollPage;

  /// Keyboard shortcuts tab: row for the copy key
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get shortcutCopy;

  /// Keyboard shortcuts tab: row for Esc, which closes the most recently opened menu, panel or dialog
  ///
  /// In en, this message translates to:
  /// **'Close menu, panel or dialog'**
  String get shortcutCloseOverlay;

  /// Settings dialog: name of the tab that picks the city and the dawn method for the Today card on Home. Time as in the Pali kāla, the right time; not a clock setting
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get settingsVinayaTimes;

  /// Settings > Time: one line at the top of the tab saying what it is for, since the tab name alone could read as a clock setting
  ///
  /// In en, this message translates to:
  /// **'Dawn, midday and uposatha days.'**
  String get vinayaTimesIntro;

  /// Today card: an intl DateFormat pattern, not words. An uposatha's weekday, day and month, all short: Tue 24 Nov. Reorder the letters for the language; do not translate them
  ///
  /// In en, this message translates to:
  /// **'EEE d MMM'**
  String get vinayaTimesDatePattern;

  /// Today card: headline in the last hour before solar midday
  ///
  /// In en, this message translates to:
  /// **'Midday in {minutes} min'**
  String vinayaTimesMiddayIn(int minutes);

  /// Today card: the line under the moon on the day before an uposatha
  ///
  /// In en, this message translates to:
  /// **'Uposatha tomorrow'**
  String get vinayaTimesUposathaTomorrow;

  /// Today card: the line under the moon on the uposatha day itself
  ///
  /// In en, this message translates to:
  /// **'Uposatha today'**
  String get vinayaTimesUposathaToday;

  /// Today card: after the date of the next uposatha when it falls on the full moon, e.g. Tue 24 Nov · Full moon uposatha
  ///
  /// In en, this message translates to:
  /// **'Full moon uposatha'**
  String get vinayaTimesFullMoon;

  /// Today card: after the date of the next uposatha when it falls on the new moon, e.g. Wed 9 Dec · New moon uposatha
  ///
  /// In en, this message translates to:
  /// **'New moon uposatha'**
  String get vinayaTimesNewMoon;

  /// Settings > Time: section header above the list of cities
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get vinayaTimesLocation;

  /// Settings > Time: hint under the Location header
  ///
  /// In en, this message translates to:
  /// **'Midday and aruṇa are worked out for this place.'**
  String get vinayaTimesLocationHint;

  /// Settings > Time: today's solar midday beside each city, and in the summary box, e.g. Midday 11:54
  ///
  /// In en, this message translates to:
  /// **'Midday {time}'**
  String vinayaTimesMiddayAt(String time);

  /// Settings > Time: section header above the four ways of reckoning dawn. Aruṇa is the Pali word
  ///
  /// In en, this message translates to:
  /// **'Aruṇa (dawn)'**
  String get vinayaTimesDawn;

  /// Settings > Time: hint under the Aruṇa header. Each method row shows the dawn time it gives tomorrow in the chosen city
  ///
  /// In en, this message translates to:
  /// **'Aruṇa ends vikāla and begins the day. The times are tomorrow\'s, for {city}.'**
  String vinayaTimesDawnHint(String city);

  /// Settings > Time: a dawn method, named after the Pa-Auk forest monastery tradition
  ///
  /// In en, this message translates to:
  /// **'Pa-Auk'**
  String get dawnMethodPaAuk;

  /// Settings > Time: the rule of the Pa-Auk dawn method
  ///
  /// In en, this message translates to:
  /// **'40 minutes before sunrise'**
  String get dawnMethodPaAukRule;

  /// Settings > Time: a dawn method, named after the Na-Uyana forest monastery. The default
  ///
  /// In en, this message translates to:
  /// **'Na-Uyana'**
  String get dawnMethodNaUyana;

  /// Settings > Time: the rule of the Na-Uyana dawn method
  ///
  /// In en, this message translates to:
  /// **'30 minutes before sunrise'**
  String get dawnMethodNaUyanaRule;

  /// Settings > Time: a dawn method, the astronomical term
  ///
  /// In en, this message translates to:
  /// **'Civil twilight'**
  String get dawnMethodCivilTwilight;

  /// Settings > Time: the rule of the civil twilight dawn method
  ///
  /// In en, this message translates to:
  /// **'The sun 6° below the horizon'**
  String get dawnMethodCivilTwilightRule;

  /// Settings > Time: a dawn method, sunrise itself
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get dawnMethodSunrise;

  /// Settings > Time: the rule of the sunrise dawn method
  ///
  /// In en, this message translates to:
  /// **'The sun\'s top edge on the horizon'**
  String get dawnMethodSunriseRule;

  /// Settings > Time: small heading of the summary box under the two lists
  ///
  /// In en, this message translates to:
  /// **'{city} · today'**
  String vinayaTimesSummaryTitle(String city);

  /// Settings > Time: summary box, the dawn that ends today's vikāla
  ///
  /// In en, this message translates to:
  /// **'Vikāla until {time} tomorrow'**
  String vinayaTimesSummaryVikala(String time);

  /// Settings > Time: the next uposatha's date, above the buttons that move it. The date follows vinayaTimesDatePattern: Wed 9 Dec
  ///
  /// In en, this message translates to:
  /// **'Next uposatha: {date}'**
  String vinayaTimesNextUposatha(String date);

  /// Settings > Time: under the next uposatha's date, what the buttons are for
  ///
  /// In en, this message translates to:
  /// **'If your monastery keeps another day, move it here. The later dates move with it.'**
  String get vinayaTimesCorrectionHint;

  /// Settings > Time: button that moves the next uposatha to the day before
  ///
  /// In en, this message translates to:
  /// **'A day earlier'**
  String get vinayaTimesDayEarlier;

  /// Settings > Time: button that moves the next uposatha to the day after
  ///
  /// In en, this message translates to:
  /// **'A day later'**
  String get vinayaTimesDayLater;

  /// Settings > Time: footnote under the summary box
  ///
  /// In en, this message translates to:
  /// **'Uposatha dates follow the Sangha calendar, which can differ from the public Poya day.'**
  String get vinayaTimesCalendarNote;

  /// Settings > Time: city name
  ///
  /// In en, this message translates to:
  /// **'Colombo'**
  String get cityColombo;

  /// Settings > Time: city name
  ///
  /// In en, this message translates to:
  /// **'Kandy'**
  String get cityKandy;

  /// Settings > Time: city name
  ///
  /// In en, this message translates to:
  /// **'Galle'**
  String get cityGalle;

  /// Settings > Time: city name
  ///
  /// In en, this message translates to:
  /// **'Kurunegala'**
  String get cityKurunegala;

  /// Settings > Time: city name
  ///
  /// In en, this message translates to:
  /// **'Anuradhapura'**
  String get cityAnuradhapura;

  /// Settings > Time: city name
  ///
  /// In en, this message translates to:
  /// **'Jaffna'**
  String get cityJaffna;

  /// Settings > Time: city name
  ///
  /// In en, this message translates to:
  /// **'Trincomalee'**
  String get cityTrincomalee;

  /// Settings > Time: city name
  ///
  /// In en, this message translates to:
  /// **'Batticaloa'**
  String get cityBatticaloa;

  /// Home: small heading at the top left of the Today card, level with the date
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get homeToday;

  /// Today card: an intl DateFormat pattern, not words. Today's full weekday, day, month and year: Wednesday 18 Nov 2026. The weekday is drawn bold wherever it falls. Reorder the letters for the language; do not translate them
  ///
  /// In en, this message translates to:
  /// **'EEEE d MMM y'**
  String get vinayaTimesFullDatePattern;

  /// Today card: tooltip and screen-reader label of the date-and-city button, which opens Settings > Time
  ///
  /// In en, this message translates to:
  /// **'Location: {city}. Change'**
  String vinayaTimesChangeLocation(String city);

  /// Today card: label at the left end of the sun arc, today's dawn. Aruṇa is the Pali word
  ///
  /// In en, this message translates to:
  /// **'Aruṇa {time}'**
  String vinayaTimesArunaAt(String time);

  /// Today card: label at the right end of the sun arc
  ///
  /// In en, this message translates to:
  /// **'Sunset {time}'**
  String vinayaTimesSunsetAt(String time);

  /// Today card: label beside the marker on the sun arc, the current time
  ///
  /// In en, this message translates to:
  /// **'Now {time}'**
  String vinayaTimesNowAt(String time);

  /// Today card: what a screen reader says for the sun arc drawing
  ///
  /// In en, this message translates to:
  /// **'Sun path today: aruṇa {dawn}, midday {midday}, sunset {sunset}'**
  String vinayaTimesArcLabel(String dawn, String midday, String sunset);

  /// Today card: headline from dawn until an hour before solar midday
  ///
  /// In en, this message translates to:
  /// **'Midday in {hours} h {minutes} min'**
  String vinayaTimesMiddayInHours(int hours, int minutes);

  /// Today card: the midday headline when the time left is a whole number of hours, e.g. Midday in 2 h
  ///
  /// In en, this message translates to:
  /// **'Midday in {hours} h'**
  String vinayaTimesMiddayInWholeHours(int hours);

  /// Today card: headline from midday until the next dawn
  ///
  /// In en, this message translates to:
  /// **'Vikāla until aruṇa {time}'**
  String vinayaTimesVikalaUntil(String time);

  /// Today card: the fortnight that ends on a full moon, and which of its 14 or 15 days today is
  ///
  /// In en, this message translates to:
  /// **'Waxing · day {day} of {total}'**
  String vinayaTimesWaxing(int day, int total);

  /// Today card: the fortnight that ends on a new moon, and which of its 14 or 15 days today is
  ///
  /// In en, this message translates to:
  /// **'Waning · day {day} of {total}'**
  String vinayaTimesWaning(int day, int total);

  /// Today card: the line under the moon two to five days before an uposatha; earlier, the fortnight line shows instead
  ///
  /// In en, this message translates to:
  /// **'Uposatha in {days} days'**
  String vinayaTimesUposathaIn(int days);

  /// Today card: what a screen reader says for the night arc drawing, shown from sunset to aruṇa
  ///
  /// In en, this message translates to:
  /// **'Moon path tonight: sunset {sunset}, aruṇa {dawn}'**
  String vinayaTimesNightArcLabel(String sunset, String dawn);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'si'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'si':
      return AppLocalizationsSi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
