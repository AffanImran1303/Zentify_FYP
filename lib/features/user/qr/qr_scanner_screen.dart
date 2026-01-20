// lib/features/user/qr/qr_scanner_screen.dart
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:vibration/vibration.dart';
import 'package:zentify/core/routes/app_routes.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  final MobileScannerController _controller = MobileScannerController();
  bool _isProcessing = false;

  /// --- Extract Batch ID from URL ---
  String? _extractBatchId(String rawValue) {
    try {
      String cleanValue = rawValue.trim();

      // 1. Handle URL structure with 'batch/'
      if (cleanValue.contains('batch/')) {
        List<String> parts = cleanValue.split('batch/');
        if (parts.length > 1) {
          String idPart = parts[1];
          if (idPart.startsWith('/')) idPart = idPart.substring(1);
          return idPart;
        }
      }

      // 2. Standard Uri parsing
      if (cleanValue.startsWith('http')) {
        Uri uri = Uri.parse(cleanValue);
        if (uri.fragment.isNotEmpty) return uri.fragment;
        if (uri.pathSegments.isNotEmpty) return uri.pathSegments.last;
      }

      // 3. Raw ID fallback
      return cleanValue.isNotEmpty ? cleanValue : null;
    } catch (e) {
      debugPrint("Extraction Error: $e");
      return null;
    }
  }

  Future<void> _handleBarcode(Barcode barcode) async {
    if (barcode.rawValue == null || _isProcessing) return;

    setState(() => _isProcessing = true);
    await _controller.stop();

    final String rawValue = barcode.rawValue!;
    final String? batchId = _extractBatchId(rawValue);

    if (batchId != null && batchId.isNotEmpty) {
      if (await Vibration.hasVibrator()) {
        Vibration.vibrate(duration: 100);
      }

      if (!mounted) return;

      Navigator.pushReplacementNamed(
        context,
        AppRoutes.qrResult,
        arguments: batchId,
      );
    } else {
      _showErrorDialog("Invalid QR", "Detected: $rawValue");
    }
  }

  void _showErrorDialog(String title, String message) {
    final textTheme = Theme.of(context).textTheme;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.textPrimary, // Dark background for dialog
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.r16)),
        title: Text(title, style: textTheme.titleMedium?.copyWith(color: Colors.redAccent, fontWeight: FontWeight.bold)),
        content: Text(message, style: textTheme.bodyMedium?.copyWith(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              setState(() => _isProcessing = false);
              await _controller.start();
            },
            child: Text("Try Again", style: textTheme.labelLarge?.copyWith(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final double scannerSize = MediaQuery.of(context).size.width * 0.75;

    return Scaffold(
      backgroundColor: AppColors.textPrimary, // Keeping a dark "Lens" feel
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16, vertical: AppSizes.p10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 24),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            
            // Header Text
            Text(
              'Scan Meat Batch',
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Verify Halal authenticity on blockchain',
              style: textTheme.bodyMedium?.copyWith(color: Colors.white54),
            ),
            
            const SizedBox(height: 60),

            // Scanner Viewport
            Center(
              child: SizedBox(
                width: scannerSize,
                height: scannerSize,
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppSizes.p24),
                      child: MobileScanner(
                        controller: _controller,
                        onDetect: (capture) {
                          final List<Barcode> barcodes = capture.barcodes;
                          for (final barcode in barcodes) {
                            if (barcode.rawValue != null) {
                              _handleBarcode(barcode);
                              break;
                            }
                          }
                        },
                        fit: BoxFit.cover,
                      ),
                    ),
                    // Scanner Frame Overlay
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppSizes.p24),
                        border: Border.all(
                          color: AppColors.primary.withOpacity(0.5),
                          width: 3.0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const Spacer(),
            
            // Footer instruction
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppSizes.p24),
              ),
              child: Text(
                'Hold the QR code within the frame',
                style: textTheme.labelSmall?.copyWith(color: Colors.white70),
              ),
            ),
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }
}