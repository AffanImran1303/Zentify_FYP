// lib/qr_generated_screen.dart
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart'; // REQUIRED PACKAGE

// Color Definitions (Consistent with previous screens)
const Color _kPrimaryColor = Color(0xFF00C79A); 
const Color _kSecondaryColor = Color(0xFF1E1E1E); // For the text/icon color

class QrGeneratedScreen extends StatelessWidget {
  // We expect the batch number or the QR code data string here
  final String batchNumber; 
  
  const QrGeneratedScreen({
    super.key,
    required this.batchNumber, required Map<String, String> details, // The batch number to display below the code
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // --- 1. Back Button ---
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black, size: 30),
                onPressed: () {
                  Navigator.pop(context); 
                },
              ),
              
              const SizedBox(height: 16),

              // --- 2. Title and Subtitle ---
              const Text(
                'QR Code',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Batch QR Generated',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black54,
                ),
              ),
              
              const Spacer(flex: 2), // Push content towards the center

              // --- 3. QR Code Display ---
              Center(
                child: Column(
                  children: [
                    // The main QR Code widget from the qr_flutter package
                    QrImageView(
                      data: 'zentify://batch/$batchNumber', // Example data payload (using a deep link)
                      version: QrVersions.auto,
                      size: 250.0,
                      backgroundColor: Colors.white,
                      foregroundColor: _kSecondaryColor, // Black/Dark text color
                      // Use a custom shape to match the design's rounded corners
                      // You can use the outer square shape for aesthetics
                      eyeStyle: const QrEyeStyle(
                        eyeShape: QrEyeShape.square, // Default, but ensures clarity
                        color: _kSecondaryColor,
                      ),
                      dataModuleStyle: const QrDataModuleStyle(
                        dataModuleShape: QrDataModuleShape.square, // Default
                        color: _kSecondaryColor,
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Batch Number Label
                    Text(
                      'Batch#$batchNumber',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(flex: 3), // Push buttons to the bottom

              // --- 4. Action Buttons (Print and Download) ---
              Row(
                children: [
                  // Print Button (White background, Teal border)
                  Expanded(
                    child: SizedBox(
                      height: 55,
                      child: OutlinedButton(
                        onPressed: () {
                          debugPrint('Print button pressed for Batch#$batchNumber');
                          // Logic for triggering a print job would go here
                        },
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: _kPrimaryColor, width: 2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          backgroundColor: Colors.white,
                        ),
                        child: const Text(
                          'Print',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _kPrimaryColor,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 16),

                  // Download Button (Solid Teal background)
                  Expanded(
                    child: SizedBox(
                      height: 55,
                      child: ElevatedButton(
                        onPressed: () {
                          debugPrint('Download button pressed for Batch#$batchNumber');
                          // Logic for saving the QR code image to device storage
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _kPrimaryColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 5,
                        ),
                        child: const Text(
                          'Download',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}