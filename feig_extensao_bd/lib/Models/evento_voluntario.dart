class EventoVoluntario {
  int? id;
  String titulo;
  String local;
  String horario;
  String setor;        // Ex: "Barreiro"
  DateTime data;       // Dia do evento

  EventoVoluntario({
    this.id,
    required this.titulo,
    required this.local,
    required this.horario,
    required this.setor,
    required this.data,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'local': local,
      'horario': horario,
      'setor': setor,
      'data': data.toIso8601String(),
    };
  }

  factory EventoVoluntario.fromMap(Map<String, dynamic> map) {
    return EventoVoluntario(
      id: map['id'],
      titulo: map['titulo'],
      local: map['local'],
      horario: map['horario'],
      setor: map['setor'],
      data: DateTime.parse(map['data']),
    );
  }
}
