import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/providers.dart';
import 'core/models/models.dart';
import 'core/services/env.dart';
import 'core/services/firebase_service.dart';
import 'core/services/repository.dart';
import 'core/services/repository_firebase.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Env.load();

  final prefs = await SharedPreferences.getInstance();

  final articles = await _loadArticles();

  MyoviaRepository repo;

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    debugPrint('MYOVIA: Firebase initialized successfully.');

    if (kIsWeb) {
      FirebaseFirestore.instance.settings = const Settings(
        webExperimentalAutoDetectLongPolling: true,
      );

      debugPrint('MYOVIA: Firestore Web transport configured.');
    }

    repo = RepoFirebase(FirebaseService(), prefs);

    debugPrint('MYOVIA: Firebase repository initialized.');
  } catch (e, stackTrace) {
    debugPrint('MYOVIA FIREBASE INITIALIZATION ERROR: $e');
    debugPrintStack(stackTrace: stackTrace);

    repo = RepoOffline(prefs, articles);

    debugPrint('MYOVIA: Offline repository activated.');
  }
  runApp(
    ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        repositoryProvider.overrideWithValue(repo),
      ],
      child: const MyoviaApp(),
    ),
  );
}

Future<List<Article>> _loadArticles() async {
  try {
    final raw = await rootBundle.loadString('assets/data/articles.json');

    return (jsonDecode(raw) as List)
        .map((e) => Article.fromMap((e as Map).cast<String, dynamic>()))
        .toList();
  } catch (e) {
    debugPrint('MYOVIA: Could not load local articles: $e');
    return const [];
  }
}
