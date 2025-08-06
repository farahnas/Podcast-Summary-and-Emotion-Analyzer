import 'package:flutter/material.dart';

class ChapterPage extends StatelessWidget {
  final Map<String, dynamic>? result;

  const ChapterPage({super.key, required this.result});

  String format(Duration d) =>
      "${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}";

  @override
  Widget build(BuildContext context) {
    final chapters = result?['chapters'] ?? [];

    return Scaffold(
      appBar: AppBar(title: const Text("📚 Chapters & Emotions")),
      body: ListView.builder(
        itemCount: chapters.length,
        itemBuilder: (context, i) {
          final ch = chapters[i];
          final start = Duration(milliseconds: ch['start']);
          final end = Duration(milliseconds: ch['end']);

          return ExpansionTile(
            title: Text("🕒 ${format(start)} - ${format(end)} | ${ch['gist']}"),
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Summary: ${ch['summary']}"),
                    Text(
                      "Emotion: ${ch['emotion']}",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
