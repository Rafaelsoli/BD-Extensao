import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:feig_extensao_bd/DAOs/evento_voluntario_dao.dart';
import 'package:feig_extensao_bd/models/evento_voluntario.dart';

class CalendarioVoluntario extends StatefulWidget {
  const CalendarioVoluntario({super.key});

  @override
  State<CalendarioVoluntario> createState() => _CalendarioVoluntarioState();
}

class _CalendarioVoluntarioState extends State<CalendarioVoluntario> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay = DateTime.now();

  String dropdownValue = "Mês";
  final setores = ["Barreiro", "Centro-Sul", "Leste", "Oeste"];
  String setorSelecionado = "Barreiro";

  List<EventoVoluntario> eventosDoDia = [];
  final dao = EventoVoluntarioDAO();

  @override
  void initState() {
    super.initState();
    initializeDateFormatting("pt_BR").then((_) {
      _carregarEventos();
    });
  }

  Future<void> _carregarEventos() async {
    if (_selectedDay == null) return;

    final lista = await dao.buscarPorDataESetor(_selectedDay!, setorSelecionado);

    setState(() {
      eventosDoDia = lista;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF7BA3C7),
      body: Column(
        children: [
          SafeArea(
            child: Container(
              height: 70,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              color: const Color(0xFF7BA3C7),
              child: Row(
                children: [
                  const Spacer(),
                  Image.asset("lib/assets/logo_triangulo.png", height: 45),
                  const Spacer(),
                ],
              ),
            ),
          ),

          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0xFFF7F7F7),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(28),
                ),
              ),
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  const SizedBox(height: 20),

                  // ---------------------- TÍTULO + DROPDOWN ----------------------
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        const Text(
                          "Calendário do Voluntário",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF333333),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton(
                              value: dropdownValue,
                              items: ["Mês", "Semana"]
                                  .map((e) => DropdownMenuItem(
                                  value: e, child: Text(e)))
                                  .toList(),
                              onChanged: (value) {
                                setState(() {
                                  dropdownValue = value!;
                                });
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ---------------------- CALENDÁRIO ----------------------
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: TableCalendar(
                        locale: "pt_BR",
                        firstDay: DateTime.utc(2020),
                        lastDay: DateTime.utc(2030),
                        focusedDay: _focusedDay,
                        selectedDayPredicate: (day) =>
                            isSameDay(_selectedDay, day),
                        onDaySelected: (selectedDay, focusedDay) {
                          setState(() {
                            _selectedDay = selectedDay;
                            _focusedDay = focusedDay;
                          });
                          _carregarEventos();
                        },
                        calendarFormat: CalendarFormat.month,
                        headerStyle: const HeaderStyle(
                          formatButtonVisible: false,
                          titleCentered: true,
                          leftChevronIcon:
                          Icon(Icons.arrow_back_ios, size: 18),
                          rightChevronIcon: Icon(Icons.close, size: 20),
                        ),
                        calendarStyle: const CalendarStyle(
                          todayDecoration: BoxDecoration(
                            color: Color(0xFFB56742),
                            shape: BoxShape.circle,
                          ),
                          selectedDecoration: BoxDecoration(
                            color: Color(0xFFB56742),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  // ---------------------- SETORES HORIZONTAIS ----------------------
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      "Setores da Cidade",
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF333333),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  SizedBox(
                    height: 55,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: setores.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final setor = setores[index];
                        final ativo = setor == setorSelecionado;

                        return GestureDetector(
                          onTap: () {
                            setState(() => setorSelecionado = setor);
                            _carregarEventos();
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 18, vertical: 10),
                            decoration: BoxDecoration(
                              color:
                              ativo ? const Color(0xFFB56742) : Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: ativo
                                    ? const Color(0xFFB56742)
                                    : Colors.grey.shade400,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                setor,
                                style: TextStyle(
                                  color: ativo ? Colors.white : Colors.black87,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 25),

                  // ---------------------- EVENTOS ----------------------
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      "Eventos do Dia\nClique no + para se voluntariar.",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF555555),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  ..._buildEventos(),

                  const SizedBox(height: 70),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------- LISTA DE EVENTOS ----------------------
  List<Widget> _buildEventos() {
    if (eventosDoDia.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text("Nenhum evento encontrado para este dia."),
        ),
        SizedBox(height: 20),
      ];
    }

    return eventosDoDia.map((e) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _eventoCard(
          titulo: e.titulo,
          local: e.local,
          horario: e.horario,
        ),
      );
    }).toList();
  }

  // ---------------------- CARD ----------------------
  Widget _eventoCard({
    required String titulo,
    required String local,
    required String horario,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFB56742)),
          borderRadius: BorderRadius.circular(14),
          color: Colors.white,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFB56742),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "$local\nHorário: $horario",
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black87,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFB56742),
              ),
              child: const Icon(Icons.add, color: Colors.white, size: 22),
            )
          ],
        ),
      ),
    );
  }
}
