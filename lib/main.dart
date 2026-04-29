import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'data/app_database.dart';
import 'firebase_options.dart';
import 'pages/books_page.dart';
import 'services/app_logger.dart';
import 'services/book_remote_service.dart';
import 'services/book_repository.dart';

Future<void> main() async {
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      AppLogger.info('Inicializando Mi Biblioteca');

      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      AppLogger.info('Firebase inicializado correctamente');

      final database = AppDatabase();
      final remoteService = BookRemoteService();
      final repository = BookRepository(
        localDb: database,
        remoteService: remoteService,
      );

      runApp(MyApp(repository: repository));
    },
    (error, stackTrace) {
      AppLogger.error(
        'Error global no controlado',
        error: error,
        stackTrace: stackTrace,
      );
    },
  );
}

class MyApp extends StatelessWidget {
  final BookRepository repository;

  const MyApp({
    super.key,
    required this.repository,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mi Biblioteca',
      theme: ThemeData(
        colorSchemeSeed: Colors.deepPurple,
        useMaterial3: true,
      ),
      home: BooksPage(repository: repository),
    );
  }
}
