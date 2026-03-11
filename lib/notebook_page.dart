import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ai_page.dart';
import 'memory_game_page.dart';
import 'meaning_match_game.dart';
import 'word_add_dialog.dart';

class NotebookPage extends StatefulWidget {
  const NotebookPage({super.key});

  @override
  State<NotebookPage> createState() => _NotebookPageState();
}

class _NotebookPageState extends State<NotebookPage>
    with SingleTickerProviderStateMixin {
  List<String> languages = [];
  late TabController tabController;
  Map<String, List<Map<String, String>>> wordsByLanguage = {};

  @override
  void initState() {
    super.initState();
    _loadLanguages();
  }

  Future<void> _loadLanguages() async {
    final prefs = await SharedPreferences.getInstance();
    languages = prefs.getStringList("languages") ?? ["English"];
    tabController = TabController(length: languages.length, vsync: this);
    await _loadAllWords();
    setState(() {});
  }

  Future<void> _loadAllWords() async {
    final prefs = await SharedPreferences.getInstance();
    for (final lang in languages) {
      final list = prefs.getStringList("words_$lang") ?? [];
      wordsByLanguage[lang] = list.map((e) {
        final p = e.split(":");
        return {"word": p[0], "meaning": p.length > 1 ? p[1] : ""};
      }).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (languages.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.indigo[700],
        title: const Text("Kelime Defterim"),
        bottom: TabBar(
          controller: tabController,
          isScrollable: true,
          indicatorColor: Colors.orangeAccent,
          tabs: languages.map((e) => Tab(text: e)).toList(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.smart_toy),
            onPressed: _openAiPage,
          ),
          IconButton(
            icon: const Icon(Icons.extension),
            onPressed: _openMemoryGame,
          ),
          IconButton(
            icon: const Icon(Icons.check_box),
            onPressed: _openMatchGame,
          ),
        ],
      ),
      body: TabBarView(
        controller: tabController,
        children: languages.map((lang) {
          final list = wordsByLanguage[lang] ?? [];
          if (list.isEmpty) return _empty();

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: list.length,
            itemBuilder: (_, i) => _wordCard(list[i]),
          );
        }).toList(),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.indigo[700],
        child: const Icon(Icons.add),
        onPressed: _addWord,
      ),
    );
  }

  Widget _wordCard(Map<String, String> item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.indigo,
          child: Text(item["word"]![0].toUpperCase()),
        ),
        title: Text(item["word"]!,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(item["meaning"]!,
            style: const TextStyle(fontStyle: FontStyle.italic)),
      ),
    );
  }

  Widget _empty() {
    return const Center(
      child: Text("Henüz kelime yok"),
    );
  }

  void _addWord() async {
    final lang = languages[tabController.index];
    final res = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => WordAddDialog(language: lang),
    );

    if (res == null) return;

    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList("words_$lang") ?? [];
    list.add("${res["word"]}:${res["meaning"]}");
    await prefs.setStringList("words_$lang", list);
    await _loadAllWords();
    setState(() {});
  }

  void _openAiPage() {
    final lang = languages[tabController.index];
    final words =
    wordsByLanguage[lang]!.map((e) => e["word"]!).toList();
    if (words.isEmpty) return;
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => AiPage(language: lang, words: words)));
  }

  void _openMemoryGame() {
    final lang = languages[tabController.index];
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => MemoryGamePage(
                words:
                wordsByLanguage[lang]!.map((e) => e["word"]!).toList())));
  }

  void _openMatchGame() {
    final lang = languages[tabController.index];
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => MeaningMatchGamePage(
                wordsWithMeanings: wordsByLanguage[lang]!)));
  }
}
