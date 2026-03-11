import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'notebook_page.dart';
import 'dictionary_page.dart';

class LanguageSelectPage extends StatefulWidget {
  const LanguageSelectPage({super.key});

  @override
  State<LanguageSelectPage> createState() => _LanguageSelectPageState();
}

class _LanguageSelectPageState extends State<LanguageSelectPage> {
  final TextEditingController usernameCtrl = TextEditingController();

  final Map<String, bool> languages = {
    "English": false,
    "Deutsch": false,
    "Français": false,
    "Español": false,
    "Türkçe": false,
    "Italiano": false,
    "Português": false,
  };

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString("username", usernameCtrl.text.trim());

    final selectedLanguages =
    languages.entries.where((e) => e.value).map((e) => e.key).toList();

    if (selectedLanguages.isEmpty) {
      selectedLanguages.add("English");
    }

    await prefs.setStringList("languages", selectedLanguages);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Hoş Geldin"),
        actions: [
          /// 🔹 SÖZLÜK BUTONU (ARTIK GÖZÜKÜR)
          IconButton(
            icon: const Icon(Icons.book),
            tooltip: "Sözlük",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DictionaryPage()),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: usernameCtrl,
              decoration: const InputDecoration(
                labelText: "Kullanıcı Adı",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              "Öğrenmek istediğiniz dilleri seçin:",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                children: languages.keys.map((lang) {
                  return CheckboxListTile(
                    title: Text(lang),
                    value: languages[lang],
                    onChanged: (v) {
                      setState(() {
                        languages[lang] = v ?? false;
                      });
                    },
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  if (usernameCtrl.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Lütfen kullanıcı adınızı girin"),
                      ),
                    );
                    return;
                  }

                  await save();

                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const NotebookPage(),
                    ),
                  );
                },
                child: const Text("Devam"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
