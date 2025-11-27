import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Necesario para la orientación
import 'package:provider/provider.dart';
import 'features/robots_revolution/presentation/controllers/game_controller.dart';
import 'features/robots_revolution/presentation/pages/game_page.dart';
import 'features/robots_revolution/presentation/pages/start_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Fuerza modo horizontal
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  // Opcional: Pantalla completa inmersiva
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  runApp(
    ChangeNotifierProvider(
      create: (_) => GameController(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rescate Espacial',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        // ... tu tema ...
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const StartPage(),
        '/game': (context) => const GamePage(),
      },
    );
  }
}