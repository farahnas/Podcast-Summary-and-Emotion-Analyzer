import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:audioplayers/audioplayers.dart';

class UploadPage extends StatefulWidget {
  final void Function(Map<String, dynamic>) onAnalysisComplete;

  const UploadPage({super.key, required this.onAnalysisComplete});

  @override
  State<UploadPage> createState() => _UploadPageState();
}

class _UploadPageState extends State<UploadPage> {
  final player = AudioPlayer();
  String? audioUrl;
  String? filePath;

  /// Shows a blocking loading dialog with a message
  void showLoadingDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (_) => AlertDialog(
            content: Row(
              children: [
                const CircularProgressIndicator(),
                const SizedBox(width: 20),
                Expanded(child: Text(message)),
              ],
            ),
          ),
    );
  }

  /// Picks an audio file and uploads it to the backend
  Future<void> pickAndUploadFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['wav', 'mp3'],
    );

    if (result != null && result.files.single.bytes != null) {
      showLoadingDialog("Uploading audio...");

      final fileBytes = result.files.single.bytes!;
      final fileName = result.files.single.name;

      final uri = Uri.parse('http://localhost:8000/upload-audio/');
      final request = http.MultipartRequest('POST', uri)
        ..files.add(
          http.MultipartFile.fromBytes('file', fileBytes, filename: fileName),
        );

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      Navigator.pop(context); // close loading dialog

      if (response.statusCode == 200) {
        final json = jsonDecode(responseBody);
        setState(() {
          audioUrl = json['url'];
          filePath = json['file_path'];
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("✅ Audio uploaded successfully!")),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("❌ Upload failed: ${response.statusCode}")),
        );
      }
    }
  }

  /// Sends file path to backend for analysis
  Future<void> analyzeAudio() async {
    if (filePath == null) return;

    showLoadingDialog("Analyzing audio...");

    final uri = Uri.parse('http://localhost:8000/analyze-audio/');
    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'file_path': filePath}),
    );

    Navigator.pop(context); // close loading dialog

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);
      widget.onAnalysisComplete(result);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("✅ Analysis completed!")));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Analysis failed: ${response.body}")),
      );
    }
  }

  /// Plays the uploaded audio
  void playAudio() {
    if (audioUrl != null) {
      player.play(UrlSource(audioUrl!));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("🎙️ Upload Audio")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            ElevatedButton.icon(
              icon: const Icon(Icons.upload),
              onPressed: pickAndUploadFile,
              label: const Text("Pick and Upload Audio"),
            ),
            const SizedBox(height: 20),
            if (audioUrl != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "🎧 Audio uploaded!",
                    style: TextStyle(fontSize: 16),
                  ),
                  IconButton(
                    icon: const Icon(Icons.play_circle, size: 36),
                    onPressed: playAudio,
                  ),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.analytics),
                    onPressed: analyzeAudio,
                    label: const Text("Start Analysis"),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
