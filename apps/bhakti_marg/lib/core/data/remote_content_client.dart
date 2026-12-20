import 'package:cloud_firestore/cloud_firestore.dart';

import '../error/exceptions.dart';
import '../network/backend_status.dart';

/// Reads public, admin-managed content collections from Cloud Firestore.
class RemoteContentClient {
  RemoteContentClient(this._status);
  final BackendStatus _status;

  FirebaseFirestore get firestore {
    if (!_status.firebaseReady) throw const BackendUnavailableException();
    return FirebaseFirestore.instance;
  }

  Future<List<Map<String, dynamic>>> fetchCollection(String collection) async {
    try {
      final snap = await firestore.collection(collection).get().timeout(const Duration(seconds: 8));
      return snap.docs.map((d) => <String, dynamic>{...d.data(), 'id': d.id}).toList();
    } on BackendUnavailableException {
      rethrow;
    } catch (e) {
      throw ServerException(e.toString());
    }
  }
}
