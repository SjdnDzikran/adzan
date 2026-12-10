import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'alarm_service.dart';
import 'home_screen.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final alarms = AlarmService();
  await alarms.init();
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle.dark.copyWith(
      statusBarColor: const Color(0x00000000),
      systemNavigationBarColor: const Color(0x00000000),
    ),
  );
  runApp(AdzanApp(alarms: alarms));
}

class AdzanApp extends StatelessWidget {
  const AdzanApp({super.key, required this.alarms});

  final AlarmService alarms;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Adzan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Allo',
        scaffoldBackgroundColor: Palette.paper,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Palette.spot,
          surface: Palette.paper,
        ),
      ),
      home: HomeScreen(alarms: alarms),
    );
  }
}
