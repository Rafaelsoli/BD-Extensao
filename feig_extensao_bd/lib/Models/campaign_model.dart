import 'package:cloud_firestore/cloud_firestore.dart';

class CampaignModel {
  final String id;
  final String titulo;
  final String descricao;
  final bool ativo;
  final Timestamp inicio;
  final Timestamp fim;
  final List<String> idColetas;
  final String banner;

  CampaignModel({
    required this.id,
    required this.titulo,
    required this.descricao,
    required this.ativo,
    required this.inicio,
    required this.fim,
    required this.idColetas,
    required this.banner,
  });

  factory CampaignModel.fromFirestore(Map<String, dynamic> data, String id) {
    // Definimos uma data de "fallback" para evitar crashes
    final now = Timestamp.now(); 

    // --- CORREÇÃO PRINCIPAL: idColetas ---
    final dynamic coletasData = data['idColetas'];
    List<String> coletasList;

    if (coletasData is List) {
        // Cenário 1: É uma lista (formato correto). Mapeia para List<String>.
        coletasList = coletasData.map((e) => e.toString()).toList();
    } else if (coletasData is String) {
        // Cenário 2: É uma string (formato incorreto/antigo). Cria uma lista de um item.
        coletasList = [coletasData];
    } else {
        // Cenário 3: É null ou outro tipo. Usa uma lista vazia.
        coletasList = [];
    }
    // ----------------------------------------

    // O PROBLEMA ESTAVA AQUI: Campos obrigatórios (required) que podem ser null no Firestore
    return CampaignModel(
      id: id,
      titulo: data['titulo'] ?? 'Título Desconhecido',
      descricao: data['descricao'] ?? 'Sem descrição.',
      ativo: data['ativo'] ?? false,
      
      // Corrigido para garantir que seja um Timestamp, usando 'now' como fallback
      inicio: data['inicio'] as Timestamp? ?? now,
      fim: data['fim'] as Timestamp? ?? now,
      
      // Usa a lista corrigida que trata String e List
      idColetas: coletasList, 
      
      banner: data['banner'] ?? '',
    );
  }
}