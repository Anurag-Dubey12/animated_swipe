import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../constants/app_constants.dart';
import '../network/backend_status.dart';

/// Resolves the signed-in user's Firestore document, if cloud sync is possible.
class UserScope {
  UserScope(this._status);
  final BackendStatus _status;

  String? get uid => _status.firebaseReady ? FirebaseAuth.instance.currentUser?.uid : null;

  DocumentReference<Map<String, dynamic>>? get userDoc {
    final id = uid;
    if (id == null) return null;
    return FirebaseFirestore.instance.collection(Collections.users).doc(id);
  }

  CollectionReference<Map<String, dynamic>>? collection(String name) => userDoc?.collection(name);
}
