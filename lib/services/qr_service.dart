import 'dart:io';
import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';
import 'package:image_picker/image_picker.dart';

class QRService {
  static final BarcodeScanner _barcodeScanner = BarcodeScanner(formats: [BarcodeFormat.qrCode]);

  /// Extract QR code data from an image file
  static Future<String?> extractQRCodeFromImage(File imageFile) async {
    try {
      final inputImage = InputImage.fromFilePath(imageFile.path);
      final List<Barcode> barcodes = await _barcodeScanner.processImage(inputImage);

      if (barcodes.isNotEmpty) {
        // Return the first QR code found
        return barcodes.first.rawValue;
      }
      return null;
    } catch (e) {
      print('Error extracting QR code: $e');
      return null;
    } finally {
      // Note: Don't close the scanner here as it's static and reusable
    }
  }

  /// Extract QR code data from XFile (from image_picker)
  static Future<String?> extractQRCodeFromXFile(XFile imageFile) async {
    try {
      final inputImage = InputImage.fromFilePath(imageFile.path);
      final List<Barcode> barcodes = await _barcodeScanner.processImage(inputImage);

      if (barcodes.isNotEmpty) {
        return barcodes.first.rawValue;
      }
      return null;
    } catch (e) {
      print('Error extracting QR code: $e');
      return null;
    }
  }

  /// Dispose the scanner (call when app closes)
  static Future<void> dispose() async {
    await _barcodeScanner.close();
  }
}

