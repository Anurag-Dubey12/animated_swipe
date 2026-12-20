import 'dart:convert';

import 'package:flutter/services.dart';

import '../error/exceptions.dart';

/// Loads the bundled JSON seed content from `assets/data`.
class SeedAssetLoader {
  SeedAssetLoader([AssetBundle? bundle]) : _bundle = bundle ?? rootBundle;
  final AssetBundle _bundle;
  final _cache = <String, List<Map<String, dynamic>>>{};

  Future<List<Map<String, dynamic>>> loadList(String name) async {
    if (_cache[name] case final cached?) return cached;
    try {
      final raw = await _bundle.loadString('assets/data/$name.json');
      final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
      return _cache[name] = list;
    } catch (e) {
      throw CacheException('Missing seed asset $name: $e');
    }
  }
}
