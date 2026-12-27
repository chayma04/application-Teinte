import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AccountService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  /// Deletes analyses, chats and wardrobe (not the account).
  Future<void> deleteData() async {
    final uid = _auth.currentUser!.uid;
    for (final name in ['analyses', 'chat_messages', 'chat_sessions']) {
      await _deleteAll(_db.collection(name).where('user_id', isEqualTo: uid));
    }
    await _deleteAll(_db.collection('users').doc(uid).collection('wardrobe'));
  }

  Future<void> deleteAccount(String password) async {
    final user = _auth.currentUser!;
    // Re-authenticate first, so we never wipe data and then fail.
    await user.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: user.email!, password: password),
    );
    await deleteData();
    await _db.collection('users').doc(user.uid).delete();
    await user.delete();
  }

  Future<void> _deleteAll(Query<Map<String, dynamic>> query) async {
    while (true) {
      final page = await query.limit(400).get();
      if (page.docs.isEmpty) return;
      final batch = _db.batch();
      for (final doc in page.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
  }
}