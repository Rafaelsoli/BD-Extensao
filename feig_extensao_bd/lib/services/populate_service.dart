import 'package:cloud_firestore/cloud_firestore.dart';

class PopulateService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> popularColetas() async {
    final coletas = [
      {
        "nome": "FEIG - Unidade Central",
        "descricao": "Ponto principal de coleta da instituição.",
        "horario": "08h às 18h",
        "imagem": "https://i.imgur.com/6eZyQ8B.jpeg",
        "recebe": ["Roupas", "Alimentos", "Produtos de higiene"],
        "localizacao": const GeoPoint(-19.4697, -42.5476),
      },
      {
        "nome": "Centro Social Bairro Nova Esperança",
        "descricao": "Ponto de apoio para campanhas locais.",
        "horario": "09h às 17h",
        "imagem": "https://i.imgur.com/WgU0Mkw.jpeg",
        "recebe": ["Brinquedos", "Alimentos"],
        "localizacao": const GeoPoint(-19.4721, -42.5402),
      },
    ];

    for (var c in coletas) {
      await _db.collection("coletas").add(c);
    }
  }

  Future<void> popularCampanhas() async {
    final campanhas = [
      {
        "titulo": "Campanha do Agasalho",
        "descricao": "Doe agasalhos para famílias carentes.",
        "ativo": true,
        "inicio": Timestamp.fromDate(DateTime(2024, 06, 01)),
        "fim": Timestamp.fromDate(DateTime(2024, 06, 30)),
        "idColetas": [], // pode preencher depois
        "banner": "https://i.imgur.com/ueFfJcX.png"
      },
      {
        "titulo": "Doação de Alimentos",
        "descricao": "Arrecadação para o mês da solidariedade.",
        "ativo": true,
        "inicio": Timestamp.fromDate(DateTime(2024, 07, 05)),
        "fim": Timestamp.fromDate(DateTime(2024, 07, 25)),
        "idColetas": [],
        "banner": "https://i.imgur.com/ZcRrSgO.png"
      },
    ];

    for (var c in campanhas) {
      await _db.collection("campanhas").add(c);
    }
  }
}
