// lib/features/user/qr/qr_result_screen.dart
import 'package:flutter/material.dart';
import 'package:zentify/data/blockchain/services.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';

class QrResultScreen extends StatefulWidget {
  final String batchNumber;

  const QrResultScreen({super.key, required this.batchNumber});

  @override
  State<QrResultScreen> createState() => _QrResultScreenState();
}

class _QrResultScreenState extends State<QrResultScreen> {
  late Future<Map<String, dynamic>> _batchDetails;
  final BlockchainService _blockchainService = BlockchainService();

  @override
  void initState() {
    super.initState();
    _batchDetails = _fetchData();
  }

  Future<Map<String, dynamic>> _fetchData() async {
    await _blockchainService.init();
    return await _blockchainService.getBatchDetails(widget.batchNumber);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary, // Vibrant background for the success state
      body: FutureBuilder<Map<String, dynamic>>(
        future: _batchDetails,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.white));
          } else if (snapshot.hasError) {
            return _buildErrorState(snapshot.error.toString());
          } else {
            return _buildSuccessState(snapshot.data!);
          }
        },
      ),
    );
  }

  Widget _buildSuccessState(Map<String, dynamic> data) {
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      child: Column(
        children: [
          // Header Section
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 60, bottom: 40),
            decoration: const BoxDecoration(
              color: AppColors.surface, // Light mint/white surface
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(AppSizes.r20),
                bottomRight: Radius.circular(AppSizes.r20),
              ),
            ),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(AppSizes.p20),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_rounded, color: Colors.white, size: 60),
                ),
                const SizedBox(height: 16),
                Text(
                  "Halal Verified",
                  style: textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Trusted and Verified by Zentify",
                  style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),

          // Details Section
          Padding(
            padding: const EdgeInsets.all(AppSizes.p24),
            child: Column(
              children: [
                _buildExpansionCard(
                  "Product Information",
                  Icons.shopping_basket_outlined,
                  [
                    _dataRow("Product Type", data['productName']),
                    _dataRow("Weight", "${data['productWeight']} ${data['unit']}"),
                    _dataRow("Batch Number", data['batchNumber']),
                  ],
                ),
                _buildExpansionCard(
                  "Origin Details",
                  Icons.location_on_outlined,
                  [
                    _dataRow("Facility", data['slaughterHouse']),
                    _dataRow("Halal Certification", data['certificationBody']),
                  ],
                ),
                _buildExpansionCard(
                  "Slaughter Details",
                  Icons.verified_user_outlined,
                  [
                    _dataRow("Date", data['dateOfSlaughter']),
                    _dataRow("Method", "Islamic Hand Slaughter"),
                    _dataRow("Supervisor", "Sheikh Ali"),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  "Blockchain records are immutable and permanent.",
                  style: textTheme.labelSmall?.copyWith(color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpansionCard(String title, IconData icon, List<Widget> children) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.p16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.r20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: true,
          leading: Icon(icon, color: AppColors.primary),
          title: Text(
            title,
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(children: children),
            )
          ],
        ),
      ),
    );
  }

  Widget _dataRow(String label, String value) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary)),
          Text(
            value,
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: AppSizes.p24),
        padding: const EdgeInsets.all(AppSizes.p32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppSizes.p24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 64),
            const SizedBox(height: 20),
            Text(
              "Verification Failed",
              style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              "Batch ${widget.batchNumber} could not be verified on the blockchain. This record may be invalid or pending.",
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.r12)),
                  elevation: 0,
                ),
                child: Text(
                  "Scan Another",
                  style: textTheme.labelLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}