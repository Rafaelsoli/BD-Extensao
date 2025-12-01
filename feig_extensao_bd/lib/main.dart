import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Necessário para o AuthChecker

import 'Telas/Utils/app_colors.dart';
import 'Telas/Cadastro/EscolhaAcesso.dart';
import 'Telas/Cadastro/Login.dart';
import 'Telas/Utils/Navbar.dart'; // NavBarMain se refere a este arquivo
import 'home.dart';
import 'Telas/Cadastro/CadastroReceptor.dart';
import 'Telas/Cadastro/CadastroVoluntario.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
// 🚨 IMPORTAÇÕES DO NOVO ROTEADOR:
import 'user_type_router.dart'; // 🚨 Verifique o caminho real do arquivo!

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await initializeDateFormatting('pt_BR', null);

  runApp(const ProviderScope(child: MyApp()));
}

// NOVO WIDGET: Tela de Carregamento Simples
class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(color: AppColors.headerBlue),
      ),
    );
  }
}


// 🎯 WIDGET REVISADO: Checa se o usuário está logado, esperando a resposta do Firebase
class AuthChecker extends StatelessWidget {
  const AuthChecker({super.key});

  @override
  Widget build(BuildContext context) {
    // Escuta as mudanças no estado de autenticação do Firebase
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        
        if (snapshot.hasData && snapshot.data != null) {
          return const UserTypeRouter();
        } 
        

        else {
          return const NavBarMain(); 
        }
      },
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Projeto de Doações',

      supportedLocales: const [
        Locale('en', 'US'), // Inglês (Padrão)
        Locale('pt', 'BR'), // Português do Brasil
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate, // Textos e mensagens do Material (Botões, Meses, etc.)
        GlobalWidgetsLocalizations.delegate, // Direção de texto (LTR/RTL)
        GlobalCupertinoLocalizations.delegate, // iOS-style widgets
      ],
      locale: const Locale('pt', 'BR'),
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.background,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.headerBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.headerBlue,
          background: AppColors.background,
          primary: AppColors.headerBlue,
        ),
        useMaterial3: true,
      ),
      
      home: const AuthChecker(), 
      
      routes: {
        '/Home': (_) => const HomePage(),
        '/Notifications': (_) => const Login(),
        '/Cadastro': (_) => const EscolhaAcesso(),
        '/cadVoluntario': (_) => const CadastroVoluntario(), 
        '/cadReceptor': (_) => const CadastroReceptor(),
        '/login': (_) => const Login(),
      },
    );
  }
}