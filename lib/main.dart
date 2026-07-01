import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'dashboard_screen.dart';

List<CameraDescription> cameras = [];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    cameras = await availableCameras();
  } catch (e) {
    print("Kamera tidak ditemukan: $e");
  }
  runApp(const ChromaDecoderApp());
}

class ChromaDecoderApp extends StatelessWidget {
  const ChromaDecoderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Chroma Decoder Pro',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple, brightness: Brightness.light),
        useMaterial3: true,
      ),
      home: const DashboardScreen(), // Membuka dashboard utama
    );
  }
}