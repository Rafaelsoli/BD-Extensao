import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart'; // ⭐️ Adicionado: Para abrir o mapa

import '../Utils/app_colors.dart';
import '../../../models/center_model.dart'; // Seu CenterModel original

class CenterDetailPage extends StatelessWidget {
  final String centerId;

  const CenterDetailPage({super.key, required this.centerId});

  // Função para abrir o Google Maps
  Future<void> _openMap(GeoPoint location, BuildContext context) async {
    final lat = location.latitude;
    final lng = location.longitude;

    // URL padrão para abrir o Google Maps com coordenadas
    final url = Uri.parse("https://www.google.com/maps/search/?api=1&query=$lat,$lng");

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Não foi possível abrir o mapa.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.headerBlue,
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection("coletas")
            .doc(centerId)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          }

          if (!snapshot.data!.exists) {
            return const Center(
              child: Text(
                "Centro não encontrado.",
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            );
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;

          final center = CenterModel.fromFirestore(data, snapshot.data!.id);

          return Stack( // Usa Stack para posicionar o FloatingActionButton
            children: [
              Column(
                children: [
                  _header(context, center),
                  Expanded(
                    child: _infoCard(center),
                  ),
                ],
              ),
              // Botão do Mapa no canto inferior direito
              Positioned(
                bottom: 20,
                right: 20,
                child: _buildMapButton(context, center), // Passa o contexto e o centro
              ),
            ],
          );
        },
      ),
    );
  }

  // ===========================================================================
  // HEADER COM IMAGEM DO CENTRO
  // ===========================================================================
  // Adicionei o BuildContext para que o BackButton funcione corretamente
  Widget _header(BuildContext context, CenterModel center) {
    return SafeArea(
      bottom: false,
      child: Container(
        height: 260,
        width: double.infinity,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: NetworkImage(center.imageUrl),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          alignment: Alignment.topLeft,
          padding: const EdgeInsets.all(15),
          child: const CircleAvatar(
            backgroundColor: Colors.black54,
            child: BackButton(color: Colors.white),
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // CARD DE INFORMAÇÕES (COM ITENS ACEITOS)
  // ===========================================================================
  Widget _infoCard(CenterModel center) {
    // ⭐️ Usa o getter 'items' para pegar o campo 'recebe'
    final itemsList = center.recebe.isEmpty
          ? "Nenhum item especificado."
          : center.recebe.join(', ');

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      padding: const EdgeInsets.all(22),
      child: ListView(
        children: [
          Text(
            center.name,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),

          const SizedBox(height: 16),

          // ⭐️ Usa o getter 'hours'
          _infoRow(Icons.access_time, "Horário:", center.hours),
          const SizedBox(height: 12),

          // ⭐️ Usa o getter 'address'
          _infoRow(Icons.location_on, "Endereço:", center.address),
          const SizedBox(height: 12),
          
          // ⭐️ Novo: Itens que o Centro Aceita (usando o getter 'items')
          _infoRow(Icons.check_circle_outline, "Itens Aceitos:", itemsList),
          const SizedBox(height: 12),

          const Divider(height: 30),

          const Text(
            "Sobre o Centro",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),

          const SizedBox(height: 8),

          // ⭐️ Usa o getter 'description'
          Text(
            center.description,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 100), // Espaço para o FAB
        ],
      ),
    );
  }

  // ===========================================================================
  // LINHA GENÉRICA DE ÍCONE + TEXTO (MANTIDA)
  // ===========================================================================
  Widget _infoRow(IconData icon, String title, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22, color: AppColors.bannerBlue),
        const SizedBox(width: 10),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
              ),
              children: [
                TextSpan(
                  text: "$title ",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(text: value),
              ],
            ),
        ),
      ),
    ]);
  }

  // ===========================================================================
  // BOTÃO PARA ABRIR NO GOOGLE MAPS (Ação corrigida)
  // ===========================================================================
  Widget _buildMapButton(BuildContext context, CenterModel center) {
    // ⭐️ Usa o getter 'location'
    final bool isLocationValid = center.location.latitude != 0 || center.location.longitude != 0;

  return FloatingActionButton.extended(
    backgroundColor: AppColors.bannerBlue,
    icon: const Icon(Icons.map),
    label: const Text("Ver no mapa"),
    // Chama a função corrigida se a localização for válida
    onPressed: isLocationValid 
      ? () => _openMap(center.location, context) 
      : null, // Desabilita se não houver localização
  );
  }
}