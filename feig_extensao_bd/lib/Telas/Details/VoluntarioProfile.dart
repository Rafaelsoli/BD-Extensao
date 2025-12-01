import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart'; 
import '../Cadastro/Login.dart';

import '../Utils/app_colors.dart'; 

class UserProfilePage extends StatelessWidget {
  const UserProfilePage({super.key});

  // Função de logout (MANTIDA)
  void _handleLogout(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();
      if (context.mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const Login()), 
          (Route<dynamic> route) => false,
        );
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sessão encerrada com sucesso!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao fazer logout: $e')),
      );
    }
  }

  // ⭐️ FUNÇÃO REVISADA: Agora busca os detalhes das Campanhas (collection 'campanhas')
  Future<List<Map<String, dynamic>>> _fetchRegisteredEvents(List<String> eventIds) async {
    if (eventIds.isEmpty) return [];

    final events = <Map<String, dynamic>>[];
    
    // ⭐️ MUDANÇA AQUI: Busca os documentos de 'campanhas'
    final campanhasRef = FirebaseFirestore.instance.collection('campanhas');

    // O método whereIn aceita no máximo 10 itens por consulta. 
    if (eventIds.length > 10) {
      eventIds = eventIds.sublist(0, 10); // Limita para evitar erro de consulta
    }
    
    try {
      // ⭐️ Consulta a coleção 'campanhas'
      final snapshot = await campanhasRef.where(FieldPath.documentId, whereIn: eventIds).get();

      for (var doc in snapshot.docs) {
        final data = doc.data();
        
        // Adaptação: Campanhas geralmente têm um campo 'titulo' e 'descricao'
        final title = data['titulo'] as String? ?? 'Campanha Sem Nome';
        final description = data['descricao'] as String? ?? 'Detalhes indisponíveis.';
        
        // As campanhas têm datas de 'inicio' e 'fim'
        DateTime date = DateTime.now(); // Padrão
        String dateRange = 'Período Indefinido';
        String addressInfo = 'Local de Coleta: N/A';

        if (data.containsKey('inicio') && data['inicio'] is Timestamp) {
          date = (data['inicio'] as Timestamp).toDate();
        }
        
        // Formata o período de duração da campanha
        if (data.containsKey('inicio') && data.containsKey('fim') && 
            data['inicio'] is Timestamp && data['fim'] is Timestamp) {
            
            final inicio = (data['inicio'] as Timestamp).toDate();
            final fim = (data['fim'] as Timestamp).toDate();
            
            final format = DateFormat('dd MMM yyyy', 'pt_BR');
            dateRange = 'De ${format.format(inicio)} até ${format.format(fim)}';
        }

        // Se você quiser mostrar a lista de coletas
        if (data.containsKey('idColetas') && data['idColetas'] is List) {
            final coletas = List<String>.from(data['idColetas']);
            addressInfo = 'Locais Cadastrados: ${coletas.length}';
        }
        
        events.add({
          'id': doc.id,
          'title': title,
          'date': date, // Usando a data de início para ordenação
          'description': description,
          'dateRange': dateRange, // Novo campo para mostrar o período
          'addressInfo': addressInfo, // Novo campo para informação de locais
        });
      }
      
      // Ordena por data (mais recente primeiro)
      events.sort((a, b) => b['date'].compareTo(a['date'])); 

    } catch (e) {
      print('Erro ao buscar detalhes das campanhas: $e');
    }
    return events;
  }
   
  // ============================================
  // HEADER (sem mudanças)
  // ============================================
  Widget _buildCustomHeader() {
    return Container(
      height: 140,
      color: AppColors.headerBlue,
      alignment: Alignment.center,
      child: SafeArea(
        bottom: false,
        child: Image.asset(
          'lib/assets/logo_triangulo.png',
          height: 50,
        ),
      ),
    );
  }

  // ============================================
  // SECTION TITLE (sem mudanças)
  // ============================================
  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }


@override
Widget build(BuildContext context) {
  final user = FirebaseAuth.instance.currentUser;
  final uid = user?.uid;

  final userStream = uid != null
      ? FirebaseFirestore.instance.collection('voluntarios').doc(uid).snapshots()
      : null;

  return Scaffold(
    backgroundColor: AppColors.headerBlue, 
    body: Column(
      children: [
        // 1. HEADER CUSTOMIZADO COM BOTÃO DE LOGOUT
        Stack(
          children: [
            Container(
              height: 180, 
              color: AppColors.headerBlue,
              alignment: Alignment.center,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.only(top: 30),
                  child: Image.asset(
                    'lib/assets/logo_triangulo.png',
                    height: 50,
                  ),
                ),
              ),
            ),
            // Botão de Logout no canto superior direito
            Positioned(
              top: 40, 
              right: 10,
              child: SafeArea(
                child: IconButton(
                  icon: const Icon(Icons.logout, color: Colors.white, size: 28), 
                  onPressed: () => _handleLogout(context),
                  tooltip: 'Sair da conta',
                ),
              ),
            ),
          ],
        ),

        // 2. CONTEÚDO PRINCIPAL (COM CANTOS ARREDONDADOS)
        Expanded(
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.background, 
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
            ),
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                const SizedBox(height: 20), 

                // SEÇÃO DO PERFIL (Foto e Nome)
                Center(
                  child: Column(
                    children: [
                      // Foto de Perfil
                      Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          const CircleAvatar(
                            radius: 50,
                            backgroundColor: Colors.grey,
                            child: Icon(Icons.person, size: 60, color: Colors.white),
                          ),
                          // Ícone de Edição (Cor: navSelected)
                          Positioned(
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: AppColors.navSelected, 
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.edit, size: 18, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Nome do Voluntário e Lista de Eventos (Depende do Stream)
                      userStream == null
                          ? const Text("Erro ao carregar usuário")
                          : StreamBuilder<DocumentSnapshot>(
                              stream: userStream,
                              builder: (context, snapshot) {
                                if (snapshot.connectionState == ConnectionState.waiting) {
                                  return const Text("Carregando...");
                                }

                                String nome = 'Voluntário';
                                List<String> participacoes = [];

                                if (snapshot.hasData && snapshot.data!.exists) {
                                  final data = snapshot.data!.data() as Map<String, dynamic>?;
                                  nome = data?['nome'] ?? 'Voluntário';
                                  // ⭐️ Lista de IDs de CAMPANHAS
                                  participacoes = List<String>.from(data?['participacoes_coletas'] ?? []);
                                }

                                return Column(
                                  children: [
                                    Text(
                                      nome,
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    // Passa a lista de IDs para a seção de eventos
                                    _buildEventList(participacoes), 
                                  ],
                                );
                              },
                            ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
  
  // ⭐️ REVISADO: Agora exibe os detalhes da CAMPANHA
  Widget _buildEventList(List<String> eventIds) {
    
    Widget header = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Text(
        "Campanhas Cadastradas", // Título ajustado
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary.withOpacity(0.8),
        ),
      ),
    );

    if (eventIds.isEmpty) {
        return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
                header,
                const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: Text(
                        "Você ainda não está cadastrado em nenhuma campanha. Voluntarie-se!",
                        style: TextStyle(color: AppColors.textSecondary),
                    ),
                ),
            ],
        );
    }


    // Lista de Eventos (Busca assíncrona dos detalhes das CAMPANHAS)
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _fetchRegisteredEvents(eventIds),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              header,
              const Center(child: Padding(
                padding: EdgeInsets.all(20.0),
                child: CircularProgressIndicator(color: AppColors.navSelected),
              )),
            ],
          );
        }

        if (snapshot.hasError) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              header,
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Text('Erro ao carregar campanhas: ${snapshot.error}', style: const TextStyle(color: Colors.red)),
              ),
            ],
          );
        }

        final events = snapshot.data ?? [];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            header,
            ...events.map((event) {
              return Padding(
                padding: const EdgeInsets.only(left: 20, right: 20, bottom: 12),
                // Contêiner com Borda Arredondada Branca
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        spreadRadius: 1,
                        blurRadius: 5,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.navSelected, 
                          radius: 20,
                          child: const Icon(Icons.volunteer_activism, color: Colors.white, size: 20), // Ícone de Campanha
                        ),
                        title: Text(
                          event['title']!, 
                          style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              event['description']!, 
                              maxLines: 2, 
                              overflow: TextOverflow.ellipsis, 
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Período: ${event['dateRange']}', // Mostra o período da campanha
                              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                            ),
                             Text(
                              '${event['addressInfo']}', // Mostra a info de locais
                              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
            const SizedBox(height: 50),
          ],
        );
      },
    );
  }
}