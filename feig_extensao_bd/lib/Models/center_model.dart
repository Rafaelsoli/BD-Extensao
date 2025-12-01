import 'package:cloud_firestore/cloud_firestore.dart';

class CenterModel {
  final String id;
  final String nome;
  final String descricao;
  final String horario;
  final String imagem;
  final List<dynamic> recebe;
  final GeoPoint localizacao;

  CenterModel({
    required this.id,
    required this.nome,
    required this.descricao,
    required this.horario,
    required this.imagem,
    required this.recebe,
    required this.localizacao,
  });

  factory CenterModel.fromFirestore(Map<String, dynamic> data, String id) {
    return CenterModel(
      id: id,
      nome: data['nome'] ?? '',
      descricao: data['descricao'] ?? '',
      horario: data['horario'] ?? '',
      imagem: data['imagem'] ?? '',
      recebe: data['recebe'] ?? [],
      localizacao: data['localizacao'] ?? const GeoPoint(0, 0),
    );
  }

  // ===========================================================
  // GETTERS PARA COMPATIBILIDADE COM A TELA
  // ===========================================================

  /// usado na home e em cards
  String get imageUrl => imagem;

  /// nome exibido
  String get name => nome;

  /// usado no detalhe
  String get description => descricao;

  /// usado como "hours"
  String get hours => horario;

  /// usado como "address" — se quiser colocar endereço REAL depois, mude aqui
  String get address => "Ponto de coleta da FEIG";

  /// compatível com center.location
  GeoPoint get location => localizacao;
}
