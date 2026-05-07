import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/request_model.dart';
import 'api_service.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<User?> _getUser() async {
    User? user = _auth.currentUser;
    if (user == null) {
      try {
        user = await _auth.authStateChanges()
            .timeout(const Duration(seconds: 3))
            .firstWhere((u) => u != null, orElse: () => null);
      } catch (e) {
        return null;
      }
    }
    return user;
  }

  // ─── COLLECTIONS ───────────────────────────────────────

  // GET COLLECTIONS
  Stream<List<String>> getCollections() async* {
    final user = await _getUser();
    if (user == null) {
      yield ['Default'];
      return;
    }

    yield* _firestore
        .collection('users')
        .doc(user.uid)
        .collection('collections')
        .snapshots()
        .map((snap) {
      final names = snap.docs.map((d) => d['name'] as String).toList();
      if (!names.contains('Default')) names.insert(0, 'Default');
      return names;
    });
  }

  // ADD COLLECTION
  Future<void> addCollection(String name) async {
    final user = await _getUser();
    if (user == null) return;

    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('collections')
        .add({'name': name});
  }

  // DELETE COLLECTION
  Future<void> deleteCollection(String name) async {
    final user = await _getUser();
    if (user == null) return;

    // Delete collection doc
    final snap = await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('collections')
        .where('name', isEqualTo: name)
        .get();

    for (var doc in snap.docs) {
      await doc.reference.delete();
    }

    // Move all requests in this collection to Default
    final requests = await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('requests')
        .where('collectionName', isEqualTo: name)
        .get();

    for (var doc in requests.docs) {
      await doc.reference.update({'collectionName': 'Default'});
    }
  }

  // ─── REQUESTS ──────────────────────────────────────────

  // SAVE REQUEST
  Future<void> saveRequestWithResponse({
    required RequestModel request,
    required ApiResponse response,
  }) async {
    final user = await _getUser();
    if (user == null) return;

    final ref = _firestore
        .collection('users')
        .doc(user.uid)
        .collection('requests');

    dynamic safeData;
    if (response.data is Map || response.data is List) {
      safeData = response.data;
    } else {
      safeData = response.data.toString();
    }

    await ref.doc(request.id).set({
      "id": request.id,
      "name": request.name,
      "method": request.method,
      "url": request.url,
      "headers": request.headers,
      "body": request.body,
      "collectionName": request.collectionName,
      "response": {
        "statusCode": response.statusCode,
        "data": safeData,
        "error": response.error,
        "responseTime": response.responseTime,
      },
      "timestamp": FieldValue.serverTimestamp(),
    });
  }

  // GET REQUESTS
  Stream<List<RequestModel>> getRequests({String? collection}) async* {
    final user = await _getUser();
    if (user == null) {
      yield [];
      return;
    }

    var query = _firestore
        .collection('users')
        .doc(user.uid)
        .collection('requests')
        .orderBy('timestamp', descending: true);

    yield* query.snapshots().map((snapshot) {
      var requests = snapshot.docs
          .map((doc) => RequestModel.fromMap(doc.data()))
          .toList();

      // Filter by collection if specified
      if (collection != null && collection != 'All') {
        requests = requests
            .where((r) => r.collectionName == collection)
            .toList();
      }

      return requests;
    });
  }

  // DELETE REQUEST
  Future<void> deleteRequest(String id) async {
    final user = await _getUser();
    if (user == null) return;

    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('requests')
        .doc(id)
        .delete();
  }
}