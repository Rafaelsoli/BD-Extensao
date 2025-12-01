import 'package:feig_extensao_bd/Telas/Details/VoluntarioProfile.dart';
import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Importe suas telas
import '../Cadastro/EscolhaAcesso.dart';
import '../../home.dart';
import '../Details/CalendarioVoluntario.dart';
import '../Details/VoluntarioProfile.dart'; // 👈 Certifique-se de que o nome está correto

class NavBarMain extends StatefulWidget {
  const NavBarMain({super.key});
  @override
  State<NavBarMain> createState() => _NavBarMainState();
}

class _NavBarMainState extends State<NavBarMain> {
  final PersistentTabController _controller =
      PersistentTabController(initialIndex: 0);

  @override
  Widget build(BuildContext context) {
    // 🚨 StreamBuilder para monitorar o status de login
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.userChanges(),
      builder: (context, snapshot) {
        final isLoggedIn = snapshot.hasData && snapshot.data != null;

        List<Widget> _buildScreens() {
          return [
            const HomePage(),
            const CalendarioVoluntario(),
            // Se logado, vai para o perfil; se não, vai para a Escolha de Acesso
            isLoggedIn ? const UserProfilePage() : const EscolhaAcesso(),
          ];
        }

        List<PersistentBottomNavBarItem> _navBarsItems() {
          return [
            PersistentBottomNavBarItem(
              icon: const Icon(Icons.home),
              title: ("Home"),
              activeColorPrimary: const Color(0xFF3C1F1A), // Use sua cor se quiser personalizar
              inactiveColorPrimary: Colors.grey,
            ),
            PersistentBottomNavBarItem(
              icon: const Icon(Icons.calendar_month),
              title: ("Calendario Voluntario"),
              activeColorPrimary: const Color(0xFF3C1F1A),
              inactiveColorPrimary: Colors.grey,
            ),
            // ⭐️ ITEM DINÂMICO: Cadastro (login/perfil)
            PersistentBottomNavBarItem(
              icon: Icon(isLoggedIn ? Icons.person : Icons.login),
              title: isLoggedIn ? ("Perfil") : ("Cadastro"),
              activeColorPrimary: const Color(0xFF3C1F1A),
              inactiveColorPrimary: Colors.grey,
            ),
          ];
        }

        return PersistentTabView(
          context,
          controller: _controller,
          screens: _buildScreens(),
          items: _navBarsItems(),
          navBarStyle: NavBarStyle.style9, 
          key: ValueKey(isLoggedIn), 
        );
      },
    );
  }
}