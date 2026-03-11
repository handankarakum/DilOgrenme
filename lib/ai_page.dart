import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

class AiPage extends StatefulWidget {
  final String language;
  final List<String> words;

  const AiPage({
    super.key,
    required this.language,
    required this.words,
  });

  @override
  State<AiPage> createState() => _AiPageState();
}

class _AiPageState extends State<AiPage> {
  final FlutterTts tts = FlutterTts();

  int index = 0;

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  Future<void> _initTts() async {
    await tts.setLanguage(_languageCode());
    await tts.setSpeechRate(0.5);
  }

  Future<void> speak(String text) async {
    if (text.isEmpty) return;
    await tts.speak(text);
  }

  String _languageCode() {
    switch (widget.language.toLowerCase()) {
      case "english":
        return "en-US";
      case "german":
        return "de-DE";
      case "spanish":
        return "es-ES";
      case "french":
        return "fr-FR";
      case "italian":
        return "it-IT";
      case "portuguese":
        return "pt-PT";
      case "turkish":
        return "tr-TR";
      default:
        return "en-US";
    }
  }

  void nextWord() {
    setState(() {
      index = (index + 1) % widget.words.length;
    });
  }

  void prevWord() {
    setState(() {
      index = index == 0 ? widget.words.length - 1 : index - 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final word = widget.words[index];

    return Scaffold(
      backgroundColor: const Color(0xffF4F6FA),
      appBar: AppBar(
        title: const Text("Telaffuz Çalışması"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            /// 🔹 KELİME KARTI
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 40,
                  horizontal: 24,
                ),
                child: Column(
                  children: [
                    Text(
                      word,
                      style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    IconButton(
                      icon: const Icon(
                        Icons.volume_up,
                        size: 36,
                        color: Colors.deepPurple,
                      ),
                      onPressed: () => speak(word),
                    ),
                  ],
                ),
              ),
            ),

            const Spacer(),

            /// 🔹 BUTONLAR
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.arrow_back),
                      label: const Text("Önceki"),
                      onPressed: prevWord,
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text("Sonraki"),
                      onPressed: nextWord,
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
