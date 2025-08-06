import 'package:flutter/material.dart';
import 'package:card_swiper/card_swiper.dart';

class PlotsPage extends StatelessWidget {
  const PlotsPage({super.key});

  final List<String> plots = const [
    "zcr",
    "mfcc",
    "amplitude",
    "rmse",
    "spectrogram",
    "fft",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("📊 Feature Plots")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Swiper(
          itemCount: plots.length,
          itemWidth: MediaQuery.of(context).size.width * 0.8,
          itemHeight: 400,
          layout: SwiperLayout.STACK,
          loop: false,
          itemBuilder: (BuildContext context, int index) {
            final name = plots[index];
            final imageUrl = "http://localhost:8000/assets/plots/$name.png";

            return Card(
              elevation: 6,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.network(
                      imageUrl,
                      height: 200,
                      fit: BoxFit.contain,
                      errorBuilder:
                          (_, __, ___) =>
                              const Icon(Icons.broken_image, size: 100),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      name.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
