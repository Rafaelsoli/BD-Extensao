import 'package:feig_extensao_bd/Telas/Utils/Navbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

// 🚨 AJUSTE AS IMPORTAÇÕES:
import '../providers/auth_provider.dart'; // Seu Auth Provider
import '/Telas/Details/AdminHomePage.dart';     // Sua Admin Page
import '../home.dart'; // Sua tela Home Padrão (Voluntário/Receptor)
import '/Telas/Cadastro/Login.dart'; 


class UserTypeRouter extends ConsumerStatefulWidget {
  const UserTypeRouter({super.key});

  @override
  ConsumerState<UserTypeRouter> createState() => _UserTypeRouterState();
}

class _UserTypeRouterState extends ConsumerState<UserTypeRouter> {
  late Future<Widget> _destinationFuture;

  @override
  void initState() {
    super.initState();
    _destinationFuture = _fetchDestinationScreen();
  }

  // Função que busca o tipo do usuário no Firestore
  Future<Widget> _fetchDestinationScreen() async {
    final auth = ref.read(authServiceProvider);
    final user = FirebaseAuth.instance.currentUser;
    
    if (user == null) {
      return const Login(); 
    }

    // 🚨 Chame o método getUserType que adicionamos ao AuthService
    final userType = await auth.getUserType(user.uid); 

    if (userType == 'admin') {
      return const AdminHomePage();
    } else {
      // Se for voluntário, receptor ou qualquer outro
      return const NavBarMain(); 
    }
  }

  @override
  Widget build(BuildContext context) {
    // O FutureBuilder decide qual tela mostrar após a busca do cargo
    return FutureBuilder<Widget>(
      future: _destinationFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasData) {
          return snapshot.data!;
        }
        return const Scaffold(body: Center(child: Text("Erro: Falha ao carregar a rota de destino.")));
      },
    );
  }
}