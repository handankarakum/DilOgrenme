import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class DictionaryPage extends StatefulWidget {
  const DictionaryPage({super.key});

  @override
  State<DictionaryPage> createState() => _DictionaryPageState();
}

class _DictionaryPageState extends State<DictionaryPage> {
  final TextEditingController controller = TextEditingController();
  bool loading = false;
  String result = "";
  String turkish = "";

  // 🌍 Desteklenen diller
  final Map<String, String> languages = {
    "English": "en",
    "German": "de",
    "Spanish": "es",
    "French": "fr",
    "Italian": "it",
    "Portuguese": "pt",
  };
  String selectedLanguage = "en";

  /// 🔍 Kelime arama
  Future<void> search(String word) async {
    if (word.isEmpty) return;

    FocusScope.of(context).unfocus(); // klavyeyi kapat
    setState(() {
      loading = true;
      result = "";
      turkish = "";
    });

    try {
      final url = Uri.parse(
          "https://api.dictionaryapi.dev/api/v2/entries/$selectedLanguage/${Uri.encodeComponent(word)}");
      final res = await http.get(url);

      if (res.statusCode != 200) {
        if (!mounted) return;
        setState(() {
          result = "❌ Bu kelime bulunamadı";
          loading = false;
        });
        return;
      }

      final data = jsonDecode(res.body);
      if (data is! List || data.isEmpty) {
        if (!mounted) return;
        setState(() {
          result = "❌ Sonuç bulunamadı";
          loading = false;
        });
        return;
      }

      final meanings = data[0]["meanings"];
      if (meanings == null || meanings.isEmpty) {
        if (!mounted) return;
        setState(() {
          result = "❌ Anlam bulunamadı";
          loading = false;
        });
        return;
      }

      final definition = meanings[0]["definitions"][0]["definition"];

      // Basit Türkçe çeviri (daha sonra gerçek çeviri API'si ekleyebilirsin)
      final translated = await _translateToTurkish(definition);
      if (!mounted) return;

      setState(() {
        result = definition;
        turkish = translated;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        result = "⚠️ İnternet veya API hatası";
        loading = false;
      });
    }
  }

  /// 🔹 Basit Türkçe çeviri (şimdilik aynı metin)
  Future<String> _translateToTurkish(String text) async {
    return text;
  }

  /// 📒 Kelimeyi deftere ekle
  Future<void> addToNotebook() async {
    if (controller.text.isEmpty || result.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList("words_${selectedLanguage}") ?? [];
    list.add("${controller.text}:$result");
    await prefs.setStringList("words_${selectedLanguage}", list);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Kelime deftere eklendi!"),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Çok Dilli Sözlük"),
        centerTitle: true,
        backgroundColor: Colors.indigo[700],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 🌍 Dil seçimi
            DropdownButtonFormField<String>(
              initialValue: selectedLanguage,
              decoration: InputDecoration(
                labelText: "Dil Seç",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: languages.entries
                  .map((e) => DropdownMenuItem(
                value: e.value,
                child: Text(e.key),
              ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  selectedLanguage = value!;
                  controller.clear();
                  result = "";
                  turkish = "";
                });
              },
            ),
            const SizedBox(height: 16),
            // 🔎 Kelime girişi
            TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: "Bilmediğiniz kelimeyi yazın",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () => search(controller.text.trim()),
                ),
              ),
              onSubmitted: (val) => search(val.trim()),
            ),
            const SizedBox(height: 20),
            // 📘 Sonuç gösterimi
            if (loading)
              const CircularProgressIndicator()
            else if (result.isNotEmpty)
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                elevation: 3,
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Anlam:",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo[700],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(result, style: const TextStyle(fontSize: 16)),
                      if (turkish.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text("Türkçe:",
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.indigo[700])),
                        const SizedBox(height: 6),
                        Text(turkish,
                            style: const TextStyle(
                                fontSize: 16, color: Colors.grey)),
                      ],
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: ElevatedButton.icon(
                          onPressed: addToNotebook,
                          icon: const Icon(Icons.add),
                          label: const Text("Deftere Ekle"),
                        ),
                      )
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
