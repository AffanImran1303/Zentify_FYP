// lib/features/admin/entries/qr_generated_screen.dart
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:screenshot/screenshot.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zentify/features/admin/dashboard/vendor_home_screen.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';

class QrGeneratedScreen extends StatefulWidget {
  final String batchNumber;
  final String transactionHash;

  const QrGeneratedScreen({
    super.key,
    required this.batchNumber,
    required this.transactionHash,
  });

  @override
  State<QrGeneratedScreen> createState() => _QrGeneratedScreenState();
}

class _QrGeneratedScreenState extends State<QrGeneratedScreen> {
  final ScreenshotController _screenshotController = ScreenshotController();

  // Opens Etherscan to view the transaction
  Future<void> _launchEtherscan() async {
    final Uri url = Uri.parse('https://sepolia.etherscan.io/tx/${widget.transactionHash}');
    if (!await launchUrl(url)) {
      _showErrorSnackBar('Could not launch blockchain explorer');
    }
  }

  // Generates and opens the PDF Print/Save dialog directly
  Future<void> _exportCertificatePdf() async {
    try {
      // Capture the QR code card UI as an image for the PDF
      final Uint8List? imageBytes = await _screenshotController.capture(
        delay: const Duration(milliseconds: 300),
      );

      if (imageBytes == null) throw Exception("Capture failed");

      final pdf = pw.Document();
      final image = pw.MemoryImage(imageBytes);

      // Create A4 Document Layout
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return pw.Center(
              child: pw.Column(
                mainAxisAlignment: pw.MainAxisAlignment.center,
                children: [
                  pw.Text("ZENTIFY HALAL RECORD", 
                    style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(height: 5),
                  pw.Text("Blockchain Verified Traceability", 
                    style: const pw.TextStyle(fontSize: 12)),
                  pw.Divider(thickness: 1),
                  pw.SizedBox(height: 20),
                  pw.Container(
                    padding: const pw.EdgeInsets.all(10),
                    child: pw.Image(image, width: 300, height: 300),
                  ),
                  pw.SizedBox(height: 20),
                  pw.Text("Batch ID: ${widget.batchNumber}", 
                    style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(height: 10),
                  pw.Text("Tx Hash: ${widget.transactionHash}", 
                    style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey)),
                  pw.SizedBox(height: 30),
                  pw.Text("Scan to verify product origin on the Sepolia Blockchain", 
                    style: const pw.TextStyle(fontSize: 10)),
                ],
              ),
            );
          },
        ),
      );

      // Triggers the native "Save as PDF" or "Print" system window
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
        name: 'Zentify_Batch_${widget.batchNumber}.pdf',
      );

    } catch (e) {
      debugPrint("Export Error: $e");
      _showErrorSnackBar("Failed to generate PDF. Please try again.");
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: AppColors.textPrimary),
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const AdminHomeScreen()),
              (route) => false,
            );
          },
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.p24),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 80),
                    const SizedBox(height: 24),
                    Text('Registered Successfully', 
                      style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(
                      'The Halal certificate is now immutable\non the blockchain.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 40),

                    // Card for Visual Confirmation and Screenshot capture
                    Screenshot(
                      controller: _screenshotController,
                      child: Container(
                        padding: const EdgeInsets.all(AppSizes.p24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(AppSizes.p24),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))
                          ],
                          border: Border.all(color: AppColors.surface),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            QrImageView(
                              data: 'https://zentify-verify.web.app/batch/${widget.batchNumber}',
                              version: QrVersions.auto,
                              size: 180.0,
                              foregroundColor: AppColors.textPrimary,
                            ),
                            const SizedBox(height: 16),
                            Text('Batch # ${widget.batchNumber}', 
                              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text('SCAN TO VERIFY', style: textTheme.labelSmall?.copyWith(
                              color: AppColors.primary, fontWeight: FontWeight.bold, letterSpacing: 2
                            )),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Blockchain Link
                    Text("BLOCKCHAIN PROOF", 
                      style: textTheme.labelSmall?.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: _launchEtherscan,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(AppSizes.r12),
                          border: Border.all(color: AppColors.primary.withOpacity(0.1)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.link_rounded, color: AppColors.primary, size: 20),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("Transaction Hash", 
                                    style: textTheme.labelSmall?.copyWith(color: AppColors.textSecondary)),
                                  Text(
                                    widget.transactionHash,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.bold,
                                      decoration: TextDecoration.underline,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.open_in_new_rounded, color: AppColors.primary, size: 16),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // Direct Export Button
            Padding(
              padding: const EdgeInsets.all(AppSizes.p24),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: _exportCertificatePdf,
                  icon: const Icon(Icons.picture_as_pdf_outlined, color: Colors.white),
                  label: Text('Export Certificate PDF', 
                    style: textTheme.labelLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.r16)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}