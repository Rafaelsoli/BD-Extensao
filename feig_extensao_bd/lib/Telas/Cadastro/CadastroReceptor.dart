import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
// Certifique-se de importar o arquivo correto da AdminHomePage
import '../Details/AdminHomePage.dart'; // <--- ASSUMINDO QUE ESTE É O CAMINHO CORRETO
import 'package:firebase_auth/firebase_auth.dart';

class CadastroReceptor extends ConsumerStatefulWidget {
  const CadastroReceptor({super.key});

  @override
  ConsumerState<CadastroReceptor> createState() => _CadastroReceptorState();
}

class _CadastroReceptorState extends ConsumerState<CadastroReceptor> {
  final nomeController = TextEditingController();
  final emailController = TextEditingController();
  final cnpjController = TextEditingController();
  final telefoneController = TextEditingController();
  final cepController = TextEditingController();
  final senhaController = TextEditingController();

  @override
  void dispose() {
    nomeController.dispose();
    emailController.dispose();
    cnpjController.dispose();
    telefoneController.dispose();
    cepController.dispose();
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
              const SizedBox(height: 30),
              Center(child: Image.asset('lib/assets/logo_triangulo_brown.png', height: 80)),
              const SizedBox(height: 20),
              const Text(
                'Cadastro de Admin',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30),

              _buildField('Nome', controller: nomeController),
              _buildField('Email', controller: emailController),
              _buildField('CNPJ', helper: 'Porque precisamos do seu CNPJ', controller: cnpjController),
              _buildField('Telefone', controller: telefoneController),
              _buildField('CEP', controller: cepController),
              _buildField('Senha', obscure: true, controller: senhaController),

              const SizedBox(height: 20),
              _submitButton(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(String label,
      {bool obscure = false, String? helper, required TextEditingController controller}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: label.contains('Email') 
            ? TextInputType.emailAddress 
            : label.contains('Telefone') || label.contains('CEP') || label.contains('CNPJ') 
            ? TextInputType.number 
            : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          helperText: helper,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Widget _submitButton(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF3C1F1A),
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
      onPressed: () async {
        final auth = ref.read(authServiceProvider);

        try {
          await auth.register(
            emailController.text,
            senhaController.text,
            nomeController.text,
            "admin", // Tipo fixo para Admin
          );

          if (mounted) {
            // NAVEGAÇÃO FORÇADA: Vai para AdminHomePage e limpa a pilha de rotas.
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const AdminHomePage()), 
              (Route<dynamic> route) => false, 
            );
          }

        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Erro no cadastro: $e")),
          );
        }
      },
      child: const Text('Cadastrar'),
    );
  }
}