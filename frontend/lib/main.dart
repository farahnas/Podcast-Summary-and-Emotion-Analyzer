import 'package:flutter/material.dart';
import 'pages/upload_page.dart';
import 'pages/transcript_page.dart';
import 'pages/chapter_page.dart';
import 'pages/plots_page.dart';

void main() => runApp(const AudioAnalyzerApp());

class AudioAnalyzerApp extends StatefulWidget {
  const AudioAnalyzerApp({super.key});

  @override
  State<AudioAnalyzerApp> createState() => _AudioAnalyzerAppState();
}

class _AudioAnalyzerAppState extends State<AudioAnalyzerApp> {
  int _currentIndex = 0;
  Map<String, dynamic>? analysisResult;

  void updateAnalysisResult(Map<String, dynamic> result) {
    setState(() => analysisResult = result);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      UploadPage(onAnalysisComplete: updateAnalysisResult),
      TranscriptPage(result: analysisResult),
      ChapterPage(result: analysisResult),
      const PlotsPage(),
    ];

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: pages[_currentIndex],
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected:
              (int index) => setState(() => _currentIndex = index),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.upload), label: 'Upload'),
            NavigationDestination(
              icon: Icon(Icons.article),
              label: 'Transcript',
            ),
            NavigationDestination(
              icon: Icon(Icons.library_books),
              label: 'Chapters',
            ),
            NavigationDestination(icon: Icon(Icons.insights), label: 'Plots'),
          ],
        ),
      ),
    );
  }
}
