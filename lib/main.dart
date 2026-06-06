import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'providers/rock_provider.dart';
import 'services/firebase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await FirebaseService.instance.initialize();

  runApp(
    ChangeNotifierProvider(
      create: (_) => RockProvider(),
      child: const DolKiugiApp(),
    ),
  );
}
