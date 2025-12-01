import 'package:feig_extensao_bd/Telas/Utils/Navbar.dart';
import 'package:feig_extensao_bd/home.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../Details/AdminHomePage.dart'; // <--- Importação necessária
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart'; // Mantenha a importação do seu provider

class Login extends ConsumerStatefulWidget {
  const Login({super.key});

  @override
  ConsumerState<Login> createState() => _LoginState();
}

class _LoginState extends ConsumerState<Login> {
  final emailController = TextEditingController();
  final senhaController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    senhaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: ListView(
            children: [
              const SizedBox(height: 60),
              Center(child: Image.asset('lib/assets/logo_triangulo_brown.png', height: 80)),
              const SizedBox(height: 40),

              _field('Email', controller: emailController),
              _field('Senha', obscure: true, controller: senhaController),
              const SizedBox(height: 20),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3C1F1A),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30)),
                  textStyle:
                      const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                onPressed: () async {
                  final auth = ref.read(authServiceProvider);

                  try {
                    // 1. Faz o login e armazena o TIPO retornado (E.g., 'admin')
                    final String? userType = await auth.login(
                      emailController.text,
                      senhaController.text,
                    );
                    
                    // console output já confirmou que userType é 'admin'

                    if (mounted) {
                      // 2. Decide a navegação COM BASE NO TIPO RETORNADO
                      if (userType == 'admin') {
                        // NAVEGAÇÃO FORÇADA PARA ADMIN
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (context) => const AdminHomePage()),
                          (Route<dynamic> route) => false, // LIMPA A PILHA
                        );
                      } else if (userType == 'voluntario') {
                        // NAVEGAÇÃO FORÇADA PARA USUÁRIO COMUM
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (context) => const NavBarMain()), 
                          (Route<dynamic> route) => false, // LIMPA A PILHA
                        );
                      } else {
                        // Se o tipo for nulo ou diferente de 'admin'/'voluntario'
                        await auth.logout(); 
                      }
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Erro no Login: ${e.toString()}")),
                      );
                    }
                  }
                },
                child: const Text('Entrar'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(String label,
      {bool obscure = false, required TextEditingController controller}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: label.contains('Email') 
            ? TextInputType.emailAddress 
            : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}