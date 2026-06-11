import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_colors.dart';
import 'core/services/fleet_data_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FleetDataService.instance.initialize();
  runApp(const EVFleetApp());
}

class EVFleetApp extends StatelessWidget {
  const EVFleetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'EVFleet Pro',
      debugShowCheckedModeBanner: false,
      routerConfig: appRouter,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: const ColorScheme.light(
          primary: AppColors.primary,
          secondary: AppColors.accent,
          surface: AppColors.bgDark,
        ),
        textTheme: GoogleFonts.interTextTheme(
          ThemeData(brightness: Brightness.light).textTheme,
        ),
        scaffoldBackgroundColor: AppColors.bgDark,
      ),
    );
  }
}
