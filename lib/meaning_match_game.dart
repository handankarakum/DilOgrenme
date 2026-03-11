import 'dart:math';
import 'package:flutter/material.dart';

class MeaningMatchGamePage extends StatefulWidget {
  // NotebookPage'den 'wordsWithMeanings' adıyla gönderiyoruz
  final List<Map<String, String>> wordsWithMeanings;

  const MeaningMatchGamePage({super.key, required this.wordsWithMeanings});

  @override
  State<MeaningMatchGamePage> createState() => _MeaningMatchGamePageState();
}

class _MeaningMatchGamePageState extends State<MeaningMatchGamePage> {
  late List<String> words;
  late List<String> meanings;
  late List<bool> openWords;
  late List<bool> openMeanings;
  int? firstWordIndex;
  int? firstMeaningIndex;
  int score = 0;

  @override
  void initState() {
    super.initState();
    words = widget.wordsWithMeanings.map((e) => e["word"]!).toList()..shuffle(Random());
    meanings = widget.wordsWithMeanings.map((e) => e["meaning"]!).toList()..shuffle(Random());
    openWords = List.filled(words.length, false);
    openMeanings = List.filled(meanings.length, false);
  }

  void checkMatch() {
    if (firstWordIndex != null && firstMeaningIndex != null) {
      final word = words[firstWordIndex!];
      final meaning = meanings[firstMeaningIndex!];

      final correctMeaning = widget.wordsWithMeanings
          .firstWhere((e) => e["word"] == word)["meaning"];

      if (meaning == correctMeaning) {
        setState(() => score += 10);
      } else {
        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) {
            setState(() {
              openWords[firstWordIndex!] = false;
              openMeanings[firstMeaningIndex!] = false;
            });
          }
        });
      }
      firstWordIndex = null;
      firstMeaningIndex = null;
    }
  }

  // ... Geri kalan UI kodların aynı kalabilir ...
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Kelime-Anlam Eşleştirme"), actions: [Center(child: Text("Puan: $score  "))]),
      body: Row(
        children: [
          Expanded(child: _buildList(words, openWords, true)),
          Expanded(child: _buildList(meanings, openMeanings, false)),
        ],
      ),
    );
  }

  Widget _buildList(List<String> items, List<bool> opens, bool isWord) {
    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (_, i) => GestureDetector(
        onTap: () {
          if (opens[i]) return;
          setState(() {
            opens[i] = true;
            if (isWord) firstWordIndex = i; else firstMeaningIndex = i;
          });
          checkMatch();
        },
        child: Card(
          color: opens[i] ? Colors.blue.shade100 : Colors.grey.shade300,
          child: Padding(padding: const EdgeInsets.all(16.0), child: Text(items[i])),
        ),
      ),
    );
  }
}