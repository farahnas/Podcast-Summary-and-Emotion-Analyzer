import 'package:flutter/material.dart';

class TranscriptPage extends StatelessWidget {
  final Map<String, dynamic>? result;

  const TranscriptPage({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final transcript = result?['transcript'] ?? "No transcript available.";

    return Scaffold(
      appBar: AppBar(title: const Text("📄 Transcript")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Text(transcript, style: const TextStyle(fontSize: 16)),
        ),
      ),
    );
  }
}
