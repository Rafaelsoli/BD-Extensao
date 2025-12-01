import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/center_model.dart'; // Verifique se o caminho do seu model está correto

class CenterService {

  // 🎯 Função para buscar TODOS os pontos de coleta
  static Future<List<CenterModel>> fetchAllCollectionCenters() async {
    try {
      final snapshot = await FirebaseFirestore.instance.collection('pontos_coleta').get();
      
      return snapshot.docs.map((doc) {
        // Converte cada documento em um CenterModel usando o factory
        return CenterModel.fromFirestore(doc.data(), doc.id);
      }).toList();
    } catch (e) {
      print('Erro ao buscar todos os pontos de coleta: $e');
      // Retorna uma lista vazia em caso de erro
      return []; 
    }
  }
}