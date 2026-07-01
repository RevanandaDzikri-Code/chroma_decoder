import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'main.dart'; // Import ini dibutuhkan agar bisa membaca list global 'cameras'

class CameraDetectorScreen extends StatefulWidget {
  const CameraDetectorScreen({super.key});

  @override
  State<CameraDetectorScreen> createState() => _CameraDetectorScreenState();
}

class _CameraDetectorScreenState extends State<CameraDetectorScreen> {
  Color _backgroundColor = Colors.blueGrey;
  String _hexResult = '#607D8B';
  String _rgbResult = 'RGB(96, 125, 139)';
  String _colorNameResult = 'Membidik...';

  CameraController? _cameraController;
  bool _isCameraInitialized = false;
  bool _isProcessingFrame = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    if (cameras.isEmpty) return;

    _cameraController = CameraController(
      cameras[0],
      ResolutionPreset.high, // Resolusi seimbang biar jernih dan ga lag
      enableAudio: false,
    );

    try {
      await _cameraController!.initialize();
      if (!mounted) return;

      setState(() {
        _isCameraInitialized = true;
      });

      _cameraController!.startImageStream((CameraImage image) {
        if (_isProcessingFrame) return;
        _isProcessingFrame = true;
        _analyzeCameraFrame(image);
      });
    } catch (e) {
      print("Gagal membuka kamera: $e");
    }
  }

  void _analyzeCameraFrame(CameraImage image) {
    try {
      int width = image.width;
      int height = image.height;
      int centerX = width ~/ 2;
      int centerY = height ~/ 2;

      int yIndex = (centerY * image.planes[0].bytesPerRow) + centerX;
      if (yIndex >= image.planes[0].bytes.length) {
        _isProcessingFrame = false;
        return;
      }

      int yValue = image.planes[0].bytes[yIndex];
      int r = yValue, g = yValue, b = yValue;

      if (image.planes.length >= 3) {
        int uvRowStride = image.planes[1].bytesPerRow;
        int uvPixelStride = image.planes[1].bytesPerPixel ?? 1;
        int uvIndex = ((centerY ~/ 2) * uvRowStride) + ((centerX ~/ 2) * uvPixelStride);

        if (uvIndex < image.planes[1].bytes.length && uvIndex < image.planes[2].bytes.length) {
          int u = image.planes[1].bytes[uvIndex] - 128;
          int v = image.planes[2].bytes[uvIndex] - 128;

          r = (yValue + (1.370705 * v)).round().clamp(0, 255);
          g = (yValue - (0.337633 * u) - (0.698001 * v)).round().clamp(0, 255);
          b = (yValue + (1.732446 * u)).round().clamp(0, 255);
        }
      }

      Color detectedColor = Color.fromARGB(255, r, g, b);
      String hexString = '#${r.toRadixString(16).padLeft(2, '0')}${g.toRadixString(16).padLeft(2, '0')}${b.toRadixString(16).padLeft(2, '0')}'.toUpperCase();

      String closestColorName = 'Custom Color';
      double minDistance = double.infinity;

      final Map<String, Color> commonColors = {
        'BLACK': Colors.black, 'WHITE': Colors.white, 'GRAY': Colors.grey,
        'RED': Colors.red, 'GREEN': Colors.green, 'BLUE': Colors.blue,
        'YELLOW': Colors.yellow, 'ORANGE': Colors.orange, 'PURPLE': Colors.purple,
        'PINK': Colors.pink, 'TEAL': Colors.teal, 'BROWN': Colors.brown,
        'INDIGO': Colors.indigo, 'CYAN': Colors.cyan,
      };

      commonColors.forEach((name, color) {
        int dr = r - (color.r * 255).round();
        int dg = g - (color.g * 255).round();
        int db = b - (color.b * 255).round();
        double distance = (dr * dr + dg * dg + db * db).toDouble();
        if (distance < minDistance) {
          minDistance = distance;
          closestColorName = name;
        }
      });

      if (mounted) {
        setState(() {
          _backgroundColor = detectedColor;
          _hexResult = hexString;
          _rgbResult = 'RGB($r, $g, $b)';
          _colorNameResult = closestColorName;
        });
      }
    } catch (e) {
      print("Gagal menganalisis frame: $e");
    } finally {
      _isProcessingFrame = false;
    }
  }

  @override
  void dispose() {
    _cameraController?.stopImageStream();
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Live Camera Detector', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          if (_isCameraInitialized && _cameraController != null)
            SizedBox(
              width: double.infinity,
              height: double.infinity,
              child: CameraPreview(_cameraController!),
            )
          else
            const Center(child: CircularProgressIndicator(color: Colors.white)),

          Center(
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 5)],
              ),
            ),
          ),

          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.95),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 20, offset: const Offset(0, 4))],
              ),
              child: Row(
                children: [
                  Container(
                    width: 45,
                    height: 45,
                    decoration: BoxDecoration(
                      color: _backgroundColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.black12, width: 2),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_colorNameResult, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87)),
                        Text('HEX: $_hexResult  •  $_rgbResult', style: const TextStyle(fontSize: 12, color: Colors.black54, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}