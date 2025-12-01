import 'package:cloud_firestore/cloud_firestore.dart';

class UserFirestoreService {
  final usersRef =
      FirebaseFirestore.instance.collection('voluntarios');

  Future<void> createUserDocument(
      String uid, String nome, String email, String cargo) async {
    await usersRef.doc(uid).set({
      "nome": nome,
      "email": email,
      "cargo": cargo, // "voluntario" ou "admin"
      "participando": [],
    });
  }

  Future<DocumentSnapshot> getUser(String uid) {
    return usersRef.doc(uid).get();
  }
}
