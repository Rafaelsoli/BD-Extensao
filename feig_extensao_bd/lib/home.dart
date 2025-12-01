import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart'; // 👈 NOVA IMPORTAÇÃO NECESSÁRIA

import '../models/campaign_model.dart';
import '../models/center_model.dart';
import 'Telas/Details/center_detail_page.dart';
import 'Telas/Utils/app_colors.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int currentBanner = 0;

  @override
  Widget build(BuildContext context) {
    // 🚨 StreamBuilder Principal para gerenciar o estado de autenticação
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.userChanges(),
      builder: (context, authSnapshot) {
        final user = authSnapshot.data;
        final isLoggedIn = user != null;

        return Scaffold(
          backgroundColor: AppColors.headerBlue,
          body: Column(
            children: [
              _buildCustomHeader(),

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
                      const SizedBox(height: 25),

                      // ⭐️ NOVIDADE: Saudação personalizada (Nome do usuário)
                      if (isLoggedIn) _buildUserGreeting(user.uid),
                      
                      const SizedBox(height: 20),
                      
                      // ➡️ Campanhas só aparecem se o usuário estiver logado
                      if (isLoggedIn) ...[
                        _sectionTitle("Campanhas ativas:"),
                        const SizedBox(height: 15), 
                        _buildCampaignCarousel(),
                        const SizedBox(height: 30), 
                      ],
                      
                      // ➡️ Mensagem alternativa se não estiver logado
                      if (!isLoggedIn) ...[
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                            "Faça login para ver as campanhas de doação disponíveis!",
                            style: TextStyle(
                              fontSize: 16,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 30), 
                      ],

                      _sectionTitle("Centros de coleta:"),
                      const SizedBox(height: 15),
                      _buildCentersList(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ============================================
  // NOVO WIDGET: SAUDAÇÃO PERSONALIZADA
  // ============================================
  Widget _buildUserGreeting(String uid) {
    // Busca o documento 'voluntarios/{uid}' para obter o nome
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('voluntarios').doc(uid).snapshots(),
      builder: (context, snapshot) {
        String userName = 'Voluntário'; // Padrão
        
        if (snapshot.hasData && snapshot.data!.exists) {
          final data = snapshot.data!.data() as Map<String, dynamic>?;
          if (data != null && data.containsKey('nome')) {
            userName = data['nome'] ?? 'Voluntário';
            
            // Capitaliza apenas a primeira palavra para ficar mais limpo
            final firstName = userName.split(' ').first;
            userName = firstName;
          }
        }
        
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            // Saudação amigável e forte
            'Olá, $userName!',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary,
            ),
          ),
        );
      },
    );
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
    // Mantido para os Centros de Coleta e o título de "Campanhas" (se logado)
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

  // ============================================
  // CAMPANHAS — FIREBASE (Sem mudanças, exceto onde é chamado)
  // ============================================
  Widget _buildCampaignCarousel() {
    return SizedBox(
      height: 220,
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('campanhas')
            .where('ativo', isEqualTo: true)
            .orderBy('inicio')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text(
                  "Erro ao carregar Campanhas: ${snapshot.error}", 
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.bannerBlue),
            );
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(
              child: Text("Nenhuma campanha ativa."),
            );
          }

          final campaigns = docs
              .map((d) => CampaignModel.fromFirestore(d.data() as Map<String, dynamic>, d.id))
              .toList();

          return Column(
            children: [
              SizedBox(
                height: 190,
                child: PageView.builder(
                  controller: PageController(viewportFraction: 0.92),
                  itemCount: campaigns.length,
                  onPageChanged: (i) => setState(() => currentBanner = i),
                  itemBuilder: (context, index) =>
                      _buildCampaignCard(campaigns[index]),
                ),
              ),
              const SizedBox(height: 10), 
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  campaigns.length,
                  (i) => Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color:
                          currentBanner == i ? AppColors.bannerBlue : Colors.grey,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ... (buildCampaignCard e buildCentersList permanecem os mesmos) ...

  // ============================================
  // CARD DE CAMPANHA (Sem mudanças)
  // ============================================
  Widget _buildCampaignCard(CampaignModel campaign) {
    return GestureDetector(
      onTap: () {
        // Navigator.push... (Deixado comentado conforme original)
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            colors: [Color(0xFF4B8CB3), AppColors.bannerBlue],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              campaign.titulo,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: Text(
                campaign.descricao,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================
  // CENTROS — FIREBASE (Sem mudanças)
  // ============================================
  Widget _buildCentersList() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('coletas')
          .orderBy('nome')
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.only(top: 40),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.bannerBlue),
            ),
          );
        }

        final docs = snapshot.data!.docs;

        if (docs.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: Text("Nenhum centro encontrado."),
          );
        }

        final centers = docs
            .map((d) => CenterModel.fromFirestore(d.data() as Map<String, dynamic>, d.id))
            .toList();

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: centers.length,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemBuilder: (context, index) {
            final center = centers[index];

            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CenterDetailPage(centerId: center.id),
                  ),
                );
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 18),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.network(
                        center.imageUrl,
                        width: 120,
                        height: 80,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                           return Container(
                            width: 120,
                            height: 80,
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(Icons.location_city, color: Colors.grey),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        center.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}