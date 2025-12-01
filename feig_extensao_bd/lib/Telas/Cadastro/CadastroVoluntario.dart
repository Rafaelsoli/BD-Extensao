import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';        // ← NECESSÁRIO
import 'package:cloud_firestore/cloud_firestore.dart';    // ← NECESSÁRIO
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';


class CadastroVoluntario extends ConsumerStatefulWidget {
  const CadastroVoluntario({super.key});

  @override
  ConsumerState<CadastroVoluntario> createState() => _CadastroVoluntarioState();
}

class _CadastroVoluntarioState extends ConsumerState<CadastroVoluntario> {
  final nomeController = TextEditingController();
  final emailController = TextEditingController();
  final cpfController = TextEditingController();
  final cepController = TextEditingController();
  final senhaController = TextEditingController();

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
                'Cadastro de Voluntário',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30),

              _buildField('Nome', controller: nomeController),
              _buildField('Email', controller: emailController),
              _buildField('CPF', helper: 'Porque precisamos do seu CPF', controller: cpfController),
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
            "voluntario",
          );

          if (mounted) {
            Navigator.pop(context); // ← agora vai voltar
          }

        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Erro: $e")),
          );
        }
      },
      child: const Text('Cadastrar'),
    );
  }
}
