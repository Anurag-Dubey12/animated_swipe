import 'package:bhakti_marg/core/storage/key_value_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A fresh in-memory key-value store for each test.
Future<KeyValueStore> memoryStore([Map<String, Object> initial = const {}]) async {
  SharedPreferences.setMockInitialValues(initial);
  return KeyValueStore(await SharedPreferences.getInstance());
}
