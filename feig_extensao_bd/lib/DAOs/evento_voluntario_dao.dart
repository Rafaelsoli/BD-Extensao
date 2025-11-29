import 'package:feig_extensao_bd/Database/app_database.dart';
import 'package:feig_extensao_bd/models/evento_voluntario.dart';

class EventoVoluntarioDAO {
  final table = "eventos_voluntarios";

  Future<List<EventoVoluntario>> buscarPorDataESetor(
      DateTime dia, String setor) async {
    final db = await AppDatabase.instance.database;

    final dataFormatada = DateTime(dia.year, dia.month, dia.day).toIso8601String();

    final maps = await db.query(
      table,
      where: "data LIKE ? AND setor = ?",
      whereArgs: ["$dataFormatada%", setor],
    );

    return maps.map((e) => EventoVoluntario.fromMap(e)).toList();
  }
}
