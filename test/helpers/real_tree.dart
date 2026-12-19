import 'dart:convert';
import 'dart:io';

import 'package:the_wisdom_project/data/datasources/tree_local_datasource.dart';
import 'package:the_wisdom_project/domain/entities/navigation/tipitaka_tree_node.dart';
import 'package:wisdom_shared/wisdom_shared.dart';

/// The app's own `tree.json`, read from disk, so it needs no asset bundle and
/// no real time: it loads inside `fakeAsync` too. [failures] loads fail first.
class RealTree implements TreeLocalDataSource {
  RealTree({this.failures = 0});

  int failures;

  static final _tree = TipitakaTree.fromJson(
    jsonDecode(File('assets/data/tree.json').readAsStringSync())
        as Map<String, dynamic>,
  );

  @override
  Future<TipitakaTree> loadSharedTree() async {
    if (failures > 0) {
      failures--;
      throw StateError('tree.json could not be read');
    }
    return _tree;
  }

  @override
  Future<List<TipitakaTreeNode>> loadNavigationTree() =>
      throw UnimplementedError();
}
