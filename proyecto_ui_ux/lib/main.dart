import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vocal_trainer/view/home_screen.dart';
//import 'package:vocal_trainer/view/test_screen.dart';

//import 'view/test_screen.dart';
//import 'view/analyzing_screen.dart';
import 'utils/app_colors.dart';
//import 'view/home_screen.dart';


/// ============================================

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Configurar orientación (solo vertical)
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Configurar estilo de barra de estado
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const VocalTrainerApp());
}

class VocalTrainerApp extends StatelessWidget {
  const VocalTrainerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vocal Trainer AI',
      debugShowCheckedModeBanner: false,

      // Tema de la aplicación
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.backgroundDark,

        // Tipografía con Google Fonts
        textTheme: GoogleFonts.quicksandTextTheme(
          ThemeData.dark().textTheme,
        ),

        // Colores del tema
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primary,
          secondary: AppColors.secondary,
          surface: AppColors.surfaceDark,
        ),
      ),

      // Pantalla inicial
      home: const HomeScreen(),
    );
  }
}
