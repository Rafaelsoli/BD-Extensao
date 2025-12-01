import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  // Criar usuário (Receptor/Admin)
  Future<void> register(
      String email,
      String senha,
      String nome,
      String tipo,
      ) async {
    try {
      UserCredential cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: senha,
      );

      String uid = cred.user!.uid;

      // Note: A coleção deve ser "voluntarios" ou "receptores/admins", 
      // mas mantive "voluntarios" conforme seu código original.
      await _db.collection("voluntarios").doc(uid).set({
        "uid": uid,
        "email": email,
        "nome": nome,
        "tipo": tipo, // "admin" ou "voluntario"
        "createdAt": FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print("ERRO AO CRIAR USUÁRIO -> $e");
      rethrow;
    }
  }

  // Login: Agora retorna o TIPO (String) do usuário após o login
  Future<String?> login(String email, String senha) async {
    try {
      // 1. Autentica com Email e Senha
      UserCredential cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: senha,
      );

      final uid = cred.user!.uid;

      // 2. Busca o documento do usuário no Firestore
      DocumentSnapshot userDoc = await _db
          .collection("voluntarios") // 🚨 COLEÇÃO DEVE SER EXATAMENTE ESTA
          .doc(uid)
          .get();

      if (userDoc.exists) {
        final data = userDoc.data() as Map<String, dynamic>;
        final tipo = data['tipo'] as String?; // 🚨 CAMPO DEVE SER EXATAMENTE 'tipo'
        
        // **DEBUG AQUI:** Imprima o tipo lido para verificar
        print('DEBUG: Tipo de Usuário lido do Firestore: $tipo'); 

        return tipo;
      } else {
        await _auth.signOut(); 
        throw Exception("Dados do usuário (documento Firestore) não encontrados.");
      }
    } catch (e) {
      print("ERRO AO FAZER LOGIN -> $e");
      rethrow;
    }
  }

  // 🎯 Adicione isso ao seu AuthService.dart
  Future<String?> getUserType(String uid) async {
    try {
      DocumentSnapshot userDoc = await _db
          .collection("voluntarios")
          .doc(uid)
          .get();

      if (userDoc.exists) {
        final data = userDoc.data() as Map<String, dynamic>;
        return data['tipo'] as String?;
      }
      return null;
    } catch (e) {
      print("ERRO AO BUSCAR TIPO DE USUÁRIO: $e");
      return null;
    }
  }

  // Logout
  Future<void> logout() async {
    await _auth.signOut();
  }
}