import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // Importar Google Fonts
import 'screens/home_screen.dart';
import 'helpers/notification_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationHelper.initialize();
  // No programamos la notificación aquí, sino DESPUÉS de un registro
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Definimos un color principal
    final Color primaryColor = Colors.teal;

    return MaterialApp(
      title: 'Monitor de Ánimo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: primaryColor as MaterialColor,
        // Usar Google Fonts para toda la app
        textTheme: GoogleFonts.nunitoTextTheme(Theme.of(context).textTheme),
        scaffoldBackgroundColor: Colors.grey[50], // Un fondo más suave
        // Estilo de las tarjetas
        cardTheme: CardThemeData(
          elevation: 1,
          shadowColor: Colors.black26,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),

        // Estilo de los botones
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),

        // Estilo de la barra de navegación
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          selectedItemColor: primaryColor,
          unselectedItemColor: Colors.grey.shade600,
          backgroundColor: Colors.white,
          elevation: 8,
        ),
      ),
      home: HomeScreen(),
    );
  }
}
