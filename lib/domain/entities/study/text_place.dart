import 'package:freezed_annotation/freezed_annotation.dart';

import '../content/content_language.dart';

part 'text_place.freezed.dart';

/// One paragraph: its page in the file and its entry on that page, both from
/// 0. The same numbers as a link's `?e=` and tipitaka.lk's links.
@freezed
abstract class EntryRef with _$EntryRef {
  const EntryRef._();

  const factory EntryRef({required int page, required int entry}) = _EntryRef;

  /// `page.entry`, as the sheet and links write it: `0.6`.
  String get text => '$page.$entry';

  static final _pattern = RegExp(r'^(\d+)\.(\d+)$');

  /// Reads [text]; null for anything else, a number too long for an int too.
  static EntryRef? tryParse(String? text) {
    final match = _pattern.firstMatch(text ?? '');
    final page = int.tryParse(match?.group(1) ?? '');
    final entry = int.tryParse(match?.group(2) ?? '');
    if (page == null || entry == null) return null;
    return EntryRef(page: page, entry: entry);
  }
}

/// A place in the text that a bookmark, highlight or note link points at: a
/// whole sutta, or a run of its paragraphs. The words are kept because BJT has
/// no fixed paragraph ids (`study-space-design.md`, *A place in the text*).
@freezed
abstract class TextPlace with _$TextPlace {
  const TextPlace._();

  const factory TextPlace({
    /// The sutta (tree node).
    required String nodeKey,

    /// The first paragraph; null for the whole sutta.
    EntryRef? from,

    /// The last paragraph; null, or [from], for one paragraph.
    EntryRef? to,

    /// The side the selection was made on, and so the language of [words].
    ContentLanguage? language,

    /// The passage's first words, at most [maxWords] characters.
    String? words,
  }) = _TextPlace;

  static const maxWords = 500;

  bool get isWholeSutta => from == null;

  /// One paragraph, not a run.
  bool get isOneParagraph => from != null && (to == null || to == from);
}
