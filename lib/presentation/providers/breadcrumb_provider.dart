import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../utils/content_text_formatter.dart';
import 'content_language_provider.dart';
import 'navigation_tree_provider.dart';
import 'pali_letter_options_provider.dart';
import 'tab_provider.dart';

/// Drawn between the names of a path: the breadcrumb, a copied path and a
/// search result's.
const breadcrumbSeparator = ' \u203A ';

/// One name on a node's path: `displayName` to show, `nodeKey` to open.
typedef NodePathSegment = ({String nodeKey, String displayName});

/// The path to a node, itself last, in root→leaf order and in the Content
/// Language. Empty for a key the tree doesn't have, or before the tree loads.
final nodePathProvider = Provider.autoDispose
    .family<List<NodePathSegment>, String>((ref, nodeKey) {
      // Get ancestor keys (root → leaf order) via shared tree-walk provider
      final keys = ref.watch(ancestorKeysProvider(nodeKey));
      if (keys.isEmpty) return [];

      // Watch the Content Language — re-renders names when the setting changes.
      final language = ref.watch(effectiveContentLanguageProvider);

      // Watch the Pali-letter switches — re-renders names when a switch flips.
      final options = ref.watch(paliLetterOptionsProvider);

      // Map each key to its display name in the selected Content Language, routed
      // through the shared formatter (applies Pali conjuncts only when Pali).
      return keys.map((key) {
        final node = ref.watch(nodeByKeyProvider(key));
        if (node == null) return (nodeKey: key, displayName: key);
        return (
          nodeKey: key,
          displayName: formatNodeLabel(node, language, options),
        );
      }).toList();
    });

/// The breadcrumb: the active tab's [nodePathProvider]. Empty with no tab.
final breadcrumbPathProvider = Provider<List<NodePathSegment>>((ref) {
  // Watch the active node key — changes on tab switch/close
  final nodeKey = ref.watch(activeNodeKeyProvider);
  return nodeKey == null ? [] : ref.watch(nodePathProvider(nodeKey));
});
