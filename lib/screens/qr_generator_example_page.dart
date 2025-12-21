import 'package:flutter/material.dart';
import '../widgets/qr_code_generator_widget.dart';

/// Example page showing how to generate QR codes from user input
class QRGeneratorExamplePage extends StatefulWidget {
  const QRGeneratorExamplePage({super.key});

  @override
  State<QRGeneratorExamplePage> createState() => _QRGeneratorExamplePageState();
}

class _QRGeneratorExamplePageState extends State<QRGeneratorExamplePage> {
  final TextEditingController _textController = TextEditingController();
  String _qrData = '';

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _generateQRCode() {
    setState(() {
      _qrData = _textController.text.trim();
    });
  }

  void _showQRCodeDialog() {
    if (_qrData.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter some text first'),
        ),
      );
      return;
    }

    QRCodeGeneratorDialog.show(
      context,
      _qrData,
      title: 'Generated QR Code',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Code Generator'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Enter text to generate QR code:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _textController,
              decoration: const InputDecoration(
                hintText: 'Enter any text, URL, or data...',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              onChanged: (value) {
                setState(() {
                  _qrData = value.trim();
                });
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _generateQRCode,
              icon: const Icon(Icons.qr_code),
              label: const Text('Generate QR Code'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: 24),
            if (_qrData.isNotEmpty) ...[
              const Divider(),
              const SizedBox(height: 16),
              const Text(
                'Preview:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: QRCodeGeneratorWidget(
                  data: _qrData,
                  size: 200.0,
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _showQRCodeDialog,
                icon: const Icon(Icons.fullscreen),
                label: const Text('Show in Full Screen Dialog'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
