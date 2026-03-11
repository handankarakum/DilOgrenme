import 'package:flutter/material.dart';
import 'language_select_page.dart';
import 'dictionary_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Multi-Language Notebook',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const LanguageSelectPage(),
        '/dictionary': (context) => const DictionaryPage(),
      },
    );
  }
}
