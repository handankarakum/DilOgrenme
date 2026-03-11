import 'dart:math';
import 'package:flutter/material.dart';

class MemoryGamePage extends StatefulWidget {
  final List<String> words; // Sadece kelime listesi bekler

  const MemoryGamePage({super.key, required this.words});

  @override
  State<MemoryGamePage> createState() => _MemoryGamePageState();
}

// ... Paylaştığın MemoryGamePage kodunun geri kalanı burada aynen kullanılabilir ...
class _MemoryGamePageState extends State<MemoryGamePage> {
  late List<String> cards;
  late List<bool> open; // Kartların açık/kapalı durumu
  int? first; // İlk açılan kartın indeksi
  int score = 0;

  final List<Color> colors = [
    Colors.blue.shade200,
    Colors.green.shade200,
    Colors.orange.shade200,
    Colors.purple.shade200,
    Colors.red.shade200,
    Colors.teal.shade200,
  ];

  @override
  void initState() {
    super.initState();
    cards = [...widget.words, ...widget.words]..shuffle(Random());
    open = List.filled(cards.length, false);
  }

  void tap(int i) async {
    if (open[i]) return; // Zaten açık karta basılamaz

    setState(() => open[i] = true);

    if (first == null) {
      first = i;
    } else {
      // İkinci kart açıldı, 1 saniye bekle
      await Future.delayed(const Duration(seconds: 1));

      if (cards[first!] == cards[i]) {
        // Eşleşme var
        setState(() => score += 10);
      } else {
        // Eşleşme yok, kartları tekrar kapat
        setState(() {
          open[first!] = false;
          open[i] = false;
        });
      }

      first = null; // Sıra temizlendi
    }
  }

  Color getCardColor(int i) => colors[i % colors.length];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Kelime-Kelime Hafıza Oyunu"),
        actions: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Center(
              child: Text("Puan: $score",
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: cards.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemBuilder: (_, i) => GestureDetector(
          onTap: () => tap(i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            decoration: BoxDecoration(
              color: open[i] ? getCardColor(i) : Colors.grey.shade300,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                    color: Colors.black26, blurRadius: 6, offset: Offset(2, 2)),
              ],
            ),
            child: Center(
              child: Text(
                open[i] ? cards[i] : "?",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: open[i] ? Colors.white : Colors.black54,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
