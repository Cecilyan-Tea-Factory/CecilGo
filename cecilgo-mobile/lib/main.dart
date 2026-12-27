import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'screens/Startup, login and choosing screens/getstarted/welcome_screen.dart';
import 'theme/cecilgo_colors.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const CecilGoApp());
}

class CecilGoApp extends StatelessWidget {
  const CecilGoApp({super.key});

  static final ThemeData _appTheme = _buildTheme();

  static ThemeData _buildTheme() {
    final baseTheme = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: CecilGoColors.forestPin,
        surface: CecilGoColors.mintBackgroundTop,
      ),
    );
    return baseTheme.copyWith(
      textTheme: GoogleFonts.plusJakartaSansTextTheme(baseTheme.textTheme),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CecilGo',
      debugShowCheckedModeBanner: false,
      theme: _appTheme,
      // Keep native device dimensions & keyboard viewInsets while clamping
      // extreme OS accessibility font scales so pill inputs never overflow.
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(
            textScaler: mq.textScaler.clamp(
              minScaleFactor: 0.90,
              maxScaleFactor: 1.15,
            ),
          ),
          child: child!,
        );
      },
      home: const WelcomeScreen(),
    );
  }
}
