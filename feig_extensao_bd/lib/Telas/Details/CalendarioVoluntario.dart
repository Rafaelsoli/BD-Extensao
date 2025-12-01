import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

// Se você estiver usando um arquivo de cores global, use este import:
// import 'Utils/app_colors.dart'; 

class CalendarioVoluntario extends StatefulWidget {
  const CalendarioVoluntario({super.key});

  @override
  State<CalendarioVoluntario> createState() => _CalendarioVoluntarioState();
}

class _CalendarioVoluntarioState extends State<CalendarioVoluntario> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay = DateTime.now();

  // 1. DADOS DE EVENTOS
  final Map<DateTime, List<dynamic>> _events = {};
  List<Map<String, dynamic>> _allCampaignsData = [];
  List<Map<String, dynamic>> _eventsOnSelectedDay = [];

  // LISTA DE IDs DAS CAMPANHAS QUE O USUÁRIO JÁ ESTÁ PARTICIPANDO
  List<String> _userParticipations = []; 

  CalendarFormat _calendarFormat = CalendarFormat.month;
  String dropdownValue = "Mês"; 

  @override
  void initState() {
    super.initState();
    initializeDateFormatting("pt_BR");
    _loadAllData(DateTime.now());
  }

  // ===============================================
  // LÓGICA DE CARREGAMENTO DE DADOS DO FIREBASE
  // ===============================================
  
  Future<void> _loadAllData(DateTime day) async {
    // 1. Carrega as participações (usando IDs de CAMPANHAS)
    await _loadUserParticipations();
    
    // 2. Carrega todas as campanhas e preenche o mapa _events (marcadores)
    await _loadCampaigns(); 
    
    // 3. Carrega os eventos para o dia selecionado (lista de cartões)
    _loadDailyEvents(day);
  }

  DateTime _normalizeDate(DateTime date) {
    return DateTime.utc(date.year, date.month, date.day);
  }

  Future<void> _loadUserParticipations() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return; 

    try {
      final doc = await FirebaseFirestore.instance.collection('voluntarios').doc(user.uid).get();
      if (doc.exists) {
        final data = doc.data();
        setState(() {
          // A lista deve conter IDs de CAMPANHAS
          _userParticipations = List<String>.from(data?['participacoes_coletas'] ?? []);
        });
      }
    } catch (e) {
      print('Erro ao carregar participações do usuário: $e');
    }
  }

  Future<void> _loadCampaigns() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('campanhas')
          .where('ativo', isEqualTo: true)
          .orderBy('inicio')
          .get();

      final tempEvents = <DateTime, List<dynamic>>{}; 
      final campaignList = <Map<String, dynamic>>[];

      for (var doc in snapshot.docs) {
        final data = doc.data();
        
        // ⭐️ CORREÇÃO ESSENCIAL: Adiciona o ID do documento do Firestore ao mapa
        // Isso garante que cada campanha tenha um ID único.
        campaignList.add({...data, 'id': doc.id}); 

        final inicioTimestamp = data['inicio'] as Timestamp;
        final fimTimestamp = data['fim'] as Timestamp;

        DateTime inicio = _normalizeDate(inicioTimestamp.toDate());
        DateTime fim = _normalizeDate(fimTimestamp.toDate());

        for (var day = inicio; day.isBefore(fim.add(const Duration(days: 1))); day = day.add(const Duration(days: 1))) {
          final normalizedDay = _normalizeDate(day);
          
          if (tempEvents[normalizedDay] == null) {
            tempEvents[normalizedDay] = [data]; 
          } else {
            tempEvents[normalizedDay]!.add(data);
          }
        }
      }

      setState(() {
        _events.clear(); 
        _events.addAll(tempEvents); 
        _allCampaignsData = campaignList; 
      });

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao carregar campanhas: $e')),
        );
      }
    }
  }

  Future<void> _loadDailyEvents(DateTime day) async {
    final normalizedDay = _normalizeDate(day);
    
    List<Map<String, dynamic>> dailyEvents = [];
    
    for (var campaign in _allCampaignsData) {
      final inicio = _normalizeDate((campaign['inicio'] as Timestamp).toDate());
      final fim = _normalizeDate((campaign['fim'] as Timestamp).toDate());

      // ⭐️ Pega o ID da Campanha, que agora está garantido no mapa
      final campaignId = campaign['id'] as String;

      // Verifica se o dia selecionado está dentro do intervalo da campanha
      if (normalizedDay.isAtSameMomentAs(inicio) || 
          (normalizedDay.isAfter(inicio) && normalizedDay.isBefore(fim.add(const Duration(days: 1))))
      ) {
        final campaignTitle = campaign['titulo'] as String? ?? 'Campanha Sem Título';
        
        // Proteção contra o campo idColetas salvo como String
        final dynamic idColetasData = campaign['idColetas'];
        List<dynamic> idColetas;
        
        if (idColetasData is List) {
          idColetas = idColetasData;
        } else if (idColetasData is String) {
          idColetas = [idColetasData];
        } else {
          idColetas = [];
        }
        
        // VERIFICAÇÃO DE PARTICIPAÇÃO NA CAMPANHA:
        bool isParticipatingInCampaign = _userParticipations.contains(campaignId); 

        if (idColetas.isNotEmpty) {
            
            for (String coletaId in idColetas.map((e) => e.toString())) {
                final coletaDoc = await FirebaseFirestore.instance.collection('coletas').doc(coletaId).get();
                if (coletaDoc.exists) {
                    final coletaData = coletaDoc.data()!;
                    
                    final nomeColeta = coletaData.containsKey('nome') 
                        ? coletaData['nome'] 
                        : coletaData.containsKey('titulo') 
                            ? coletaData['titulo'] 
                            : coletaDoc.id;

                    dailyEvents.add({
                        'id': campaignId, // ID da CAMPANHA
                        'idColeta': coletaDoc.id, 
                        'tituloCampanha': campaignTitle, 
                        'nomeColeta': nomeColeta, 
                        'endereco': coletaData['address'] ?? 'Endereço Indisponível',
                        'horario': coletaData['horario'] ?? '09:00 às 17:00', 
                        'isParticipating': isParticipatingInCampaign, // Status de participação na Campanha
                    });
                }
            }
        }
      }
    }

    setState(() {
      _eventsOnSelectedDay = dailyEvents;
      _selectedDay = day;
    });
  }

  // Lógica para Voluntariar-se / Desparticipar (Usa ID da Campanha)
  void _handleVolunteer(String campaignId, bool currentlyParticipating) async {
    final user = FirebaseAuth.instance.currentUser;
    
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Você precisa estar logado para se voluntariar!')),
      );
      return;
    }

    final voluntarioRef = FirebaseFirestore.instance.collection('voluntarios').doc(user.uid);
    
    try {
      if (currentlyParticipating) {
        // AÇÃO: REMOVER PARTICIPAÇÃO (USA ID da CAMPANHA)
        await voluntarioRef.update({
          'participacoes_coletas': FieldValue.arrayRemove([campaignId]) 
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Participação removida com sucesso.'),
            backgroundColor: Color(0xFFD67D55),
          ),
        );
      } else {
        // AÇÃO: ADICIONAR PARTICIPAÇÃO (USA ID da CAMPANHA)
        await voluntarioRef.update({
          'participacoes_coletas': FieldValue.arrayUnion([campaignId])
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sua participação foi registrada com sucesso!'),
            backgroundColor: Color(0xFF4DB6AC), 
          ),
        );
      }
      
      // ATUALIZAÇÃO DA INTERFACE: Recarrega as listas após a operação
      await _loadUserParticipations();
      _loadDailyEvents(_selectedDay ?? DateTime.now());

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao atualizar participação: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }


  // ===============================================
  // WIDGETS
  // ===============================================
  
  List<dynamic> _getEventsForDay(DateTime day) {
    return _events[_normalizeDate(day)] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    const Color headerColor = Color(0xFF7BA3C7);
    const Color backgroundColor = Color(0xFFF7F7F7);

    return Scaffold(
      backgroundColor: headerColor,
      body: Column(
        children: [
          // ---------------------- HEADER ----------------------
          SafeArea(
            child: Container(
              height: 70,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              color: headerColor,
              child: Row(
                children: [
                  const BackButton(color: Colors.white),
                  const Spacer(),
                  Image.asset("lib/assets/logo_triangulo.png", height: 45),
                  const Spacer(),
                  const SizedBox(width: 48),
                ],
              ),
            ),
          ),

          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: backgroundColor,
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
                          "Calendário de Eventos",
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
                            child: DropdownButton<String>(
                              value: dropdownValue,
                              items: ["Mês", "Semana"]
                                  .map((e) => DropdownMenuItem(
                                        value: e, child: Text(e)))
                                  .toList(),
                              onChanged: (value) {
                                setState(() {
                                  dropdownValue = value!;
                                  _calendarFormat = value == "Mês"
                                      ? CalendarFormat.month
                                      : CalendarFormat.week;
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
                            _focusedDay = focusedDay;
                          });
                          _loadAllData(selectedDay); 
                        },
                        onPageChanged: (focusedDay) {
                          _focusedDay = focusedDay;
                        },
                        calendarFormat: _calendarFormat,
                        headerStyle: HeaderStyle(
                          formatButtonVisible: false,
                          titleCentered: true,
                          rightChevronIcon: const Icon(Icons.arrow_forward_ios, size: 18), 
                          leftChevronIcon: const Icon(Icons.arrow_back_ios, size: 18),
                          titleTextFormatter: (date, locale) => DateFormat.yMMMM(locale).format(date),
                        ),
                        eventLoader: _getEventsForDay,
                        calendarStyle: const CalendarStyle(
                          todayDecoration: BoxDecoration(
                            color: Color(0xFFD67D55),
                            shape: BoxShape.circle,
                          ),
                          selectedDecoration: BoxDecoration(
                            color: Color(0xFFB56742),
                            shape: BoxShape.circle,
                          ),
                          markerDecoration: BoxDecoration(
                            color: Color(0xFF4DB6AC),
                            shape: BoxShape.circle,
                          ),
                          weekendTextStyle: TextStyle(color: Color(0xFFD67D55)),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  // ---------------------- EVENTOS DO DIA ----------------------
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Eventos do Dia",
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF333333),
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          "Clique no '+' para participar ou no '-' para desparticipar.",
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF555555),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 15),

                  // Lista de Eventos do Dia
                  _buildDailyEvents(),

                  const SizedBox(height: 70),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyEvents() {
    if (_eventsOnSelectedDay.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Text(
          "Nenhum evento encontrado para ${_selectedDay != null ? DateFormat('dd/MM/yyyy').format(_selectedDay!) : 'o dia selecionado'}.",
          style: const TextStyle(color: Colors.grey),
        ),
      );
    }

    return Column(
      children: _eventsOnSelectedDay.map((event) {
        final id = event['id'] as String; 
        final tituloCampanha = event['tituloCampanha'] as String;
        final nomeColeta = event['nomeColeta'] as String;
        final horario = event['horario'] as String;
        final isParticipating = event['isParticipating'] as bool;

        // Se houver múltiplas coletas para a mesma campanha no mesmo dia,
        // garantimos que o ID da campanha seja passado para o cartão
        // e o status de participação seja o mesmo para todos.
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _eventoCard(
            eventId: id, // ID da CAMPANHA
            titulo: tituloCampanha, 
            subtitulo: nomeColeta,
            horario: horario,
            isParticipating: isParticipating,
          ),
        );
      }).toList(),
    );
  }

  // ---------------------- CARD DE EVENTO ----------------------
  Widget _eventoCard({
    required String eventId, // ID da Campanha
    required String titulo,
    required String subtitulo, 
    required String horario,
    required bool isParticipating, 
  }) {
    const primaryCardColor = Color(0xFFB56742);
    const successColor = Color(0xFF4DB6AC);
    const removeColor = Color(0xFFD67D55); 
    
    Widget actionWidget;

    if (isParticipating) {
      // CASO 1: Voluntário JÁ está participando (Mostra CHECK e REMOVE)
      actionWidget = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 1. Botão de Status (CHECK) - Verde
          Container(
            padding: const EdgeInsets.all(6),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: successColor, 
            ),
            child: const Icon(Icons.check, color: Colors.white, size: 22),
          ),
          
          const SizedBox(width: 8), 
          
          // 2. Botão de Remoção (REMOVE) - Vermelho
          GestureDetector(
            // onTap para REMOVER (Passa isParticipating = true para a função)
            onTap: () => _handleVolunteer(eventId, true), 
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: removeColor, 
              ),
              child: const Icon(Icons.remove, color: Colors.white, size: 22),
            ),
          ),
        ],
      );
    } else {
      // CASO 2: Voluntário NÃO está participando (Mostra ADD)
      actionWidget = GestureDetector(
        // onTap para ADICIONAR (Passa isParticipating = false para a função)
        onTap: () => _handleVolunteer(eventId, false), 
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: primaryCardColor, 
          ),
          child: const Icon(Icons.add, color: Colors.white, size: 22),
        ),
      );
    }


    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          // Borda muda de cor (Verde se cadastrado, Laranja se não)
          border: Border.all(color: isParticipating ? successColor : primaryCardColor), 
          borderRadius: BorderRadius.circular(14),
          color: Colors.white,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Título da Campanha
                  Text(
                    titulo,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      // Título muda de cor
                      color: isParticipating ? successColor : primaryCardColor, 
                    ),
                  ),
                  const SizedBox(height: 6),
                  
                  // Nome da Coleta/Evento
                  Text(
                    subtitulo,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Detalhes: Horário
                  Text(
                    "$horario", 
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF757575),
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            
            actionWidget,
          ],
        ),
      ),
    );
  }
}