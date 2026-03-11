import 'package:flutter/material.dart';

class WordAddDialog extends StatefulWidget {
  final String language;
  const WordAddDialog({super.key, required this.language});

  @override
  State<WordAddDialog> createState() => _WordAddDialogState();
}

class _WordAddDialogState extends State<WordAddDialog> {
  final wordCtrl = TextEditingController();
  final meaningCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text("Yeni kelime ekle (${widget.language})"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: wordCtrl,
            decoration: const InputDecoration(labelText: "Kelime"),
          ),
          TextField(
            controller: meaningCtrl,
            decoration: const InputDecoration(labelText: "Anlamı"),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("İptal")),
        ElevatedButton(
          onPressed: () {
            final word = wordCtrl.text.trim();
            final meaning = meaningCtrl.text.trim();
            if (word.isEmpty || meaning.isEmpty) return;
            Navigator.pop(context, {"word": word, "meaning": meaning});
          },
          child: const Text("Ekle"),
        ),
      ],
    );
  }
}
