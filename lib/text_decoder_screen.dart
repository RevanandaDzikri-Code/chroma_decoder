import 'package:flutter/material.dart';
import 'package:from_css_color/from_css_color.dart';

class TextDecoderScreen extends StatefulWidget {
  const TextDecoderScreen({super.key});

  @override
  State<TextDecoderScreen> createState() => _TextDecoderScreenState();
}

class _TextDecoderScreenState extends State<TextDecoderScreen> {
  final TextEditingController _colorController = TextEditingController();
  Color _backgroundColor = Colors.blueGrey;
  String _hexResult = '#607D8B';
  String _rgbResult = 'RGB(96, 125, 139)';
  String _colorNameResult = 'Custom Color';

  String _colorToHex(Color color) {
    int r = (color.r * 255).round().clamp(0, 255);
    int g = (color.g * 255).round().clamp(0, 255);
    int b = (color.b * 255).round().clamp(0, 255);
    return '#${r.toRadixString(16).padLeft(2, '0')}${g.toRadixString(16).padLeft(2, '0')}${b.toRadixString(16).padLeft(2, '0')}'.toUpperCase();
  }

  void _processColor(String input) {
    String cleanInput = input.trim().toLowerCase();
    if (cleanInput.isEmpty) return;

    try {
      Color detectedColor;
      String nameResult = 'Custom Color';

      if (!RegExp(r'^[a-fA-F0-9]+$').hasMatch(cleanInput) && !cleanInput.startsWith('#')) {
        detectedColor = fromCssColor(cleanInput);
        nameResult = cleanInput.toUpperCase();
      } else {
        String hexInput = cleanInput;
        if (!hexInput.startsWith('#')) {
          hexInput = '#$hexInput';
        }
        detectedColor = fromCssColor(hexInput);
        nameResult = 'HEX CODE';
      }

      int r = (detectedColor.r * 255).round().clamp(0, 255);
      int g = (detectedColor.g * 255).round().clamp(0, 255);
      int b = (detectedColor.b * 255).round().clamp(0, 255);

      setState(() {
        _backgroundColor = detectedColor;
        _hexResult = _colorToHex(detectedColor);
        _rgbResult = 'RGB($r, $g, $b)';
        _colorNameResult = nameResult;
      });
    } catch (e) {
      setState(() {
        _hexResult = 'Invalid Code';
        _rgbResult = 'Invalid RGB';
        _colorNameResult = 'Unknown';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Text & HEX Decoder', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              height: 180,
              decoration: BoxDecoration(
                color: _backgroundColor,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 15, offset: const Offset(0, 8))
                ],
              ),
              child: Center(
                child: Text(
                  _hexResult,
                  style: TextStyle(
                    color: (0.299 * _backgroundColor.r + 0.587 * _backgroundColor.g + 0.114 * _backgroundColor.b) > 0.5 ? Colors.black : Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Card(
              elevation: 0,
              color: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: Color(0xFFECEFF1))),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    ListTile(
                      leading: const CircleAvatar(backgroundColor: Color(0xFFE8EAF6), child: Icon(Icons.label, color: Colors.indigo)),
                      title: const Text('Nama Resmi / Jenis', style: TextStyle(fontSize: 12, color: Colors.black54)),
                      subtitle: Text(_colorNameResult, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                    ),
                    const Padding(padding: EdgeInsets.symmetric(horizontal: 16.0), child: Divider(color: Color(0xFFF1F3F4))),
                    ListTile(
                      leading: const CircleAvatar(backgroundColor: Color(0xFFE8EAF6), child: Icon(Icons.code, color: Colors.indigo)),
                      title: const Text('Format RGB', style: TextStyle(fontSize: 12, color: Colors.black54)),
                      subtitle: Text(_rgbResult, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _colorController,
              decoration: InputDecoration(
                labelText: 'Masukkan Nama Warna / HEX',
                hintText: 'Contoh: skyblue atau #FF5733',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFECEFF1))),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFECEFF1))),
                prefixIcon: const Icon(Icons.color_lens_outlined, color: Colors.indigo),
              ),
              onChanged: _processColor,
            ),
          ],
        ),
      ),
    );
  }
}