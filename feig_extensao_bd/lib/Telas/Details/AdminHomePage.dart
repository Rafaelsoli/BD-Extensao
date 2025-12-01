import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../Utils/app_colors.dart';
import 'CollectionPointScreen.dart'; // A ser criada
import 'CampaignScreen.dart'; // A ser criada

class AdminHomePage extends StatelessWidget {
  const AdminHomePage({super.key});

  void _handleLogout(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();
      // Você deve navegar para a tela de Login ou Home após o logout
      // Exemplo: Navigator.pushAndRemoveUntil(...)
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sessão encerrada com sucesso!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao fazer logout: $e')),
      );
    }
  }

  Widget _buildCustomHeader() {
    // ... (implementação do header customizado com logo)
    return Container(
      height: 180, 
      color: AppColors.headerBlue,
      alignment: Alignment.center,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.only(top: 30),
          child: Image.asset(
            'lib/assets/logo_triangulo.png', 
            height: 60,
          ),
        ),
      ),
    );
  }

  Widget _buildAdminCard({
    required BuildContext context,
    required String title,
    required IconData icon,
    required Color color,
    required Widget targetScreen,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      color: Colors.white,
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => targetScreen),
          );
        },
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: color.withOpacity(0.1),
                child: Icon(icon, color: color, size: 30),
              ),
              const SizedBox(width: 20),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              const Icon(Icons.arrow_forward_ios, color: AppColors.textSecondary, size: 18),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.headerBlue,
      body: Column(
        children: [
          // HEADER com botão de Logout
          Stack(
            children: [
              _buildCustomHeader(),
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

          // CONTEÚDO PRINCIPAL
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
                  const SizedBox(height: 30),
                  
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      '🛠️ Painel de Administração',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),

                  // CARD 1: Pontos de Coleta
                  _buildAdminCard(
                    context: context,
                    title: 'Pontos de Coleta',
                    icon: Icons.location_on,
                    color: AppColors.navSelected, 
                    targetScreen: const CollectionPointsScreen(),
                  ),

                  // CARD 2: Campanhas
                  _buildAdminCard(
                    context: context,
                    title: 'Campanhas',
                    icon: Icons.volunteer_activism,
                    color: AppColors.navUnselected, 
                    targetScreen: const CampaignsScreen(),
                  ),
                  
                  const SizedBox(height: 50),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}