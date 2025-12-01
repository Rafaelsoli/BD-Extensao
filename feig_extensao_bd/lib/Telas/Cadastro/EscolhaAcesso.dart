import 'package:feig_extensao_bd/Telas/Cadastro/CadastroReceptor.dart';
import 'package:feig_extensao_bd/Telas/Cadastro/CadastroVoluntario.dart';
import 'package:feig_extensao_bd/Telas/Cadastro/Login.dart';
import 'package:flutter/material.dart';
import '../../services/populate_service.dart';


class EscolhaAcesso extends StatelessWidget {
const EscolhaAcesso({super.key});


@override
Widget build(BuildContext context) {
  final buttonStyle = ElevatedButton.styleFrom(
    backgroundColor: const Color(0xFF3C1F1A),
    foregroundColor: Colors.white,
    minimumSize: const Size(double.infinity, 52),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
    textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
);


  return Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 100),
              Center(child: Image.asset('lib/assets/logo_triangulo_brown.png', height: 150)),
              const SizedBox(height: 100),
              const Text(
                'Escolha a forma de se cadastrar',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                style: buttonStyle,
                onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CadastroVoluntario(), 
                      ),
                    );
                  },
                child: const Text('Voluntário'),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: buttonStyle,
                onPressed: () {
                    Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CadastroReceptor(), 
                    ),
                  );
                },
                child: const Text('Receptor'),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () { 
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const Login(), 
                      ),
                    );
                  },
                  child: const Text(
                  'Já tem uma conta? Entrar',
                  style: TextStyle(color: Colors.blue, fontSize: 16),
                ),
              ),
              ElevatedButton(
                onPressed: () async {
                  final p = PopulateService();
                  await p.popularColetas();
                  await p.popularCampanhas();

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Banco populado com sucesso!")),
                  );
                },
                child: const Text("Popular Banco"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}