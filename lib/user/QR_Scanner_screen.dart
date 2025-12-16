// lib/qr_scanner_screen.dart
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart'; // REQUIRED PACKAGE

// Color Definitions (Matching the design)
const Color _kBackgroundColor = Color(0xFF1E1E1E); // Dark background color
const Color _kPrimaryColor = Color(0xFF00C79A);     // Highlight/Accent color
const Color _kScannerBorderColor = Color(0xFFB3FFF0); // Lighter border for the scanner box

// --- 1. Convert to a StatefulWidget to manage the camera lifecycle ---
class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  // Use MobileScannerController if you need fine-grained control, 
  // but we'll use the simplest MobileScanner widget here.

  void _handleBarcode(Barcode barcode) {
    // This function runs every time a QR code is successfully scanned.
    if (barcode.rawValue != null) {
      final String result = barcode.rawValue!;
      debugPrint('QR Code Scanned: $result');

      // Prevent continuous scanning and navigate to the result screen
      // NOTE: You should navigate to your "Verification Result" screen here.
      // For now, we pop the scanner screen.
      
      // OPTIONAL: Show a temporary alert or navigate
      // Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => VerificationResultScreen(data: result)));
      
      // Simple pop:
      Navigator.pop(context, result); 
    }
  }

  @override
  Widget build(BuildContext context) {
    // Determine the size of the square scanner area
    final double scannerSize = MediaQuery.of(context).size.width * 0.75;
    
    return Scaffold(
      backgroundColor: _kBackgroundColor,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            // --- 1. Top Bar / Back Button ---
            Padding(
              padding: const EdgeInsets.only(top: 16.0, left: 16.0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white, size: 30),
                    onPressed: () {
                      Navigator.pop(context); // Go back to the User Home Screen
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // --- 2. Title and Subtitle ---
            const Center(
              child: Column(
                children: [
                  Text(
                    'Scan to Verify',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Authentic Halal',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Point your camera at the QR code',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 60),

            // --- 3. QR Scanner Area (The Live Camera View) ---
            Center(
              child: SizedBox(
                width: scannerSize,
                height: scannerSize,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    children: [
                      // --- The actual live camera view from the package ---
                      MobileScanner(
                        onDetect: (capture) {
                          final List<Barcode> barcodes = capture.barcodes;
                          if (barcodes.isNotEmpty) {
                            _handleBarcode(barcodes.first);
                          }
                        },
                        // The fit property ensures the camera feed fills the container
                        fit: BoxFit.cover, 
                      ),

                      // --- Scanner Overlay (The green border and corner lines) ---
                      // We use Positioned.fill and a CustomPaint or a Container/Border 
                      // to draw the outline based on the original design.
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: _kScannerBorderColor, // The bright green border
                              width: 3.0,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            // --- 4. Bottom Filler ---
            const Spacer(),
          ],
        ),
      ),
    );
  }
}