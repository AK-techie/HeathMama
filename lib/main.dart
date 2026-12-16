import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'data/health_cloud.dart';
import 'providers/health_provider.dart';
import 'screens/welcome_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  final String? storageDirectory;

  const MyApp({super.key, this.storageDirectory});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HealthProvider(
        directory: storageDirectory,
        cloud:
            storageDirectory == null &&
                (kIsWeb || defaultTargetPlatform == TargetPlatform.android)
            ? FirebaseCloud()
            : null,
      )..load(),
      child: MaterialApp(
        title: 'HealthMama',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          useMaterial3: true,
        ),
        home: const WelcomeScreen(),
      ),
    );
  }
}
