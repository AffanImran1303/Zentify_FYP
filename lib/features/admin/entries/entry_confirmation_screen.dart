// lib/features/admin/entries/batch_confirmation_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:zentify/data/blockchain/services.dart';
import 'package:zentify/features/admin/entries/qr_generated_screen.dart';
import 'package:zentify/providers/auth_provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';

class BatchConfirmationScreen extends StatefulWidget {
  final Map<String, String?> details;

  const BatchConfirmationScreen({super.key, required this.details});

  @override
  State<BatchConfirmationScreen> createState() => _BatchConfirmationScreenState();
}

class _BatchConfirmationScreenState extends State<BatchConfirmationScreen> {
  bool _isLoading = false;
  bool _isEstimating = false; 
  String _estimatedCost = "Calculating...";
  String _estimatedTime = "≈ 15 sec";

  @override
  void initState() {
    super.initState();
    _fetchBlockchainEstimates();
  }

  Future<void> _fetchBlockchainEstimates() async {
    if (!mounted) return;
    setState(() => _isEstimating = true);
    
    try {
      final blockchain = BlockchainService();
      await blockchain.init();
      final cost = await blockchain.estimateRegistrationCost(widget.details);
      
      if (mounted) {
        setState(() {
          _estimatedCost = cost;
          _isEstimating = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _estimatedCost = "Unavailable";
          _isEstimating = false;
        });
      }
    }
  }

  void _handleConfirm(TextTheme textTheme) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.p24)),
          content: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(color: AppColors.primary, strokeWidth: 3),
                const SizedBox(height: 24),
                Text("Registering on Blockchain", style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Text(
                  "Please do not close the app.\nThis usually takes 10-15 seconds.",
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        );
      },
    );

    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final vendorKey = auth.user?.privKey; 
      if (vendorKey == null) throw Exception("Wallet session not found.");

      final blockchain = BlockchainService();
      await blockchain.init();
      
      final txHash = await blockchain.registerBatch({
        'productName': widget.details['productName'],
        'batchNumber': widget.details['batchNumber'],
        'productWeight': widget.details['productWeight'],
        'unit': widget.details['unit'],
        'slaughterHouse': widget.details['slaughterHouse'],
        'certificationBody': widget.details['certificationBody'],
        'dateOfSlaughter': widget.details['dateOfSlaughter'],
      }, vendorKey);
      
      await blockchain.waitForReceipt(txHash);

      if (mounted) {
        Navigator.pop(context); 
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => QrGeneratedScreen(
              batchNumber: widget.details['batchNumber']!,
              transactionHash: txHash,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        _showErrorSnackBar(e.toString());
      }
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Registry Failed: $message"),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String? value, TextTheme textTheme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: AppColors.primary),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: textTheme.labelSmall?.copyWith(color: AppColors.textSecondary, letterSpacing: 0.5)),
                Text(value ?? "N/A", style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(IconData icon, String label, String value, TextTheme textTheme, {Widget? trailing}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(height: 6),
        Text(label, style: textTheme.labelSmall?.copyWith(fontSize: 9, letterSpacing: 0.5, color: AppColors.textSecondary)),
        const SizedBox(height: 2),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(value, style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.bold)),
            if (trailing != null) ...[
              const SizedBox(width: 4),
              trailing,
            ],
          ],
        ),
      ],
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
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary, size: 20),
          onPressed: _isLoading ? null : () => Navigator.pop(context),
        ),
        title: Text('Review Batch', style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.p24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    // 1. Permanence Warning remains at the very top for safety
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.error.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(AppSizes.r12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.warning_amber_rounded, color: AppColors.error, size: 18),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Verify details. Blockchain records are permanent.', 
                              style: textTheme.labelSmall?.copyWith(color: AppColors.error, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 2. NETWORK STATS MOVED HERE (BEFORE BATCH INFO)
                    Text("TRANSACTION DETAILS", style: textTheme.labelSmall?.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppSizes.r20),
                        color: AppColors.primary.withOpacity(0.04),
                        border: Border.all(color: AppColors.primary.withOpacity(0.1)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildStatChip(Icons.timer_outlined, "EST. TIME", _estimatedTime, textTheme),
                          Container(width: 1, height: 30, color: AppColors.surface),
                          _buildStatChip(
                            Icons.account_balance_wallet_outlined, 
                            "EST. COST", 
                            _estimatedCost,
                            textTheme,
                            trailing: GestureDetector(
                              onTap: _isEstimating ? null : _fetchBlockchainEstimates,
                              child: _isEstimating 
                                ? const SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary))
                                : const Icon(Icons.refresh_rounded, size: 16, color: AppColors.primary),
                            ),
                          ),
                          Container(width: 1, height: 30, color: AppColors.surface),
                          _buildStatChip(Icons.hub_outlined, "NETWORK", "Sepolia", textTheme),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // 3. BATCH INFORMATION MOVED AFTER STATS
                    Text("BATCH INFORMATION", style: textTheme.labelSmall?.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    
                    Container(
                      padding: const EdgeInsets.all(AppSizes.p16),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(AppSizes.r20),
                        border: Border.all(color: AppColors.surface),
                      ),
                      child: Column(
                        children: [
                          _buildDetailRow(Icons.inventory_2_outlined, "Product", widget.details['productName'], textTheme),
                          _buildDetailRow(Icons.tag_rounded, "Batch Number", widget.details['batchNumber'], textTheme),
                          _buildDetailRow(Icons.scale_outlined, "Weight", "${widget.details['productWeight']} ${widget.details['unit']}", textTheme),
                          _buildDetailRow(Icons.calendar_today_outlined, "Slaughter Date", widget.details['dateOfSlaughter'], textTheme),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 4),
                            child: Divider(color: AppColors.surface),
                          ),
                          _buildDetailRow(Icons.factory_outlined, "Slaughterhouse", widget.details['slaughterHouse'], textTheme),
                          _buildDetailRow(Icons.verified_outlined, "Certifier", widget.details['certificationBody'], textTheme),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // Fixed Button at bottom - ensure no overflow
            Padding(
              padding: const EdgeInsets.all(AppSizes.p24),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : () => _handleConfirm(textTheme),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary, 
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.r16)),
                  ),
                  child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text('Confirm & Register', style: textTheme.labelLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}