import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// Widget to generate and display QR code from any user-provided string
class QRCodeGeneratorWidget extends StatelessWidget {
  final String data;
  final double size;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final EdgeInsets? padding;

  const QRCodeGeneratorWidget({
    super.key,
    required this.data,
    this.size = 250.0,
    this.backgroundColor,
    this.foregroundColor,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: Text(
            'No data provided',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return Container(
      padding: padding ?? const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300, width: 2),
      ),
      child: QrImageView(
        data: data,
        version: QrVersions.auto,
        size: size,
        backgroundColor: backgroundColor ?? Colors.white,
        foregroundColor: foregroundColor ?? Colors.black,
        errorCorrectionLevel: QrErrorCorrectLevel.M,
      ),
    );
  }
}

/// Dialog to show QR code generated from user input
class QRCodeGeneratorDialog extends StatelessWidget {
  final String data;
  final String? title;

  const QRCodeGeneratorDialog({
    super.key,
    required this.data,
    this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title != null) ...[
              Text(
                title!,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
            ],
            // QR Code Display
            QRCodeGeneratorWidget(
              data: data,
              size: 250.0,
            ),
            const SizedBox(height: 24),
            // QR Code Data (optional, for reference)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(
                data,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 10,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 24),
            // Close Button
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }

  /// Show the dialog
  static void show(BuildContext context, String data, {String? title}) {
    showDialog(
      context: context,
      builder: (context) => QRCodeGeneratorDialog(
        data: data,
        title: title,
      ),
    );
  }
}

/// Helper function to generate QR code from string
/// Returns a QrImageView widget
Widget generateQRCodeFromString(
  String data, {
  double size = 250.0,
  Color backgroundColor = Colors.white,
  Color foregroundColor = Colors.black,
}) {
  if (data.isEmpty) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Center(
        child: Text(
          'No data provided',
          style: TextStyle(color: Colors.grey),
        ),
      ),
    );
  }

  return QrImageView(
    data: data,
    version: QrVersions.auto,
    size: size,
    backgroundColor: backgroundColor,
    foregroundColor: foregroundColor,
    errorCorrectionLevel: QrErrorCorrectLevel.M,
  );
}
