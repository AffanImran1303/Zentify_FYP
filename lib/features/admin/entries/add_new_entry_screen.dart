// lib/features/admin/entries/add_new_entry_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; 
import 'package:provider/provider.dart';
import 'package:zentify/features/admin/entries/entry_confirmation_screen.dart';
import 'package:zentify/providers/auth_provider.dart'; 
import 'dart:math';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';

class AddNewEntryScreen extends StatefulWidget {
  const AddNewEntryScreen({super.key});

  @override
  State<AddNewEntryScreen> createState() => _AddNewEntryScreenState();
}

class _AddNewEntryScreenState extends State<AddNewEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final TextEditingController _productNameController = TextEditingController();
  final TextEditingController _batchNumberController = TextEditingController(); 
  final TextEditingController _productWeightController = TextEditingController();
  final TextEditingController _dateOfSlaughterController = TextEditingController(); 

  String _selectedUnit = 'KG'; 
  final List<String> _unitOptions = ['KG', 'LB', 'Unit', 'Box'];
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _generateBatchNumber();
  }
  
  void _generateBatchNumber() {
    final now = DateTime.now();
    final yearMonth = DateFormat('yyyyMM').format(now);
    final randomSuffix = Random().nextInt(900) + 100; 
    _batchNumberController.text = '#$yearMonth-$randomSuffix';
  }

  @override
  void dispose() {
    _productNameController.dispose();
    _batchNumberController.dispose();
    _productWeightController.dispose();
    _dateOfSlaughterController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dateOfSlaughterController.text = DateFormat('dd MMM yyyy').format(picked);
      });
    }
  }

  void _navigateToReview() {
    if (_formKey.currentState!.validate()) {
      final auth = context.read<AuthProvider>();

      final batchDetails = {
        'productName': _productNameController.text,
        'batchNumber': _batchNumberController.text,
        'productWeight': _productWeightController.text,
        'unit': _selectedUnit, 
        'dateOfSlaughter': _dateOfSlaughterController.text,
        'slaughterHouse': auth.selectedSlaughterHouse,
        'certificationBody': auth.selectedCertificationBody,
        'recordedBy': auth.user?.userInfo?.name ?? 'Unknown Vendor',
      };

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => BatchConfirmationScreen(
            details: batchDetails,
          ),
        ),
      );
    }
  }

  Widget _buildInputField(
    String labelText, 
    TextTheme textTheme, {
    String? hintText,
    TextInputType keyboardType = TextInputType.text,
    TextEditingController? controller,
    bool isExpanded = false,
    String? Function(String?)? validator,
    bool readOnly = false,
    VoidCallback? onTap,
    Widget? customInput,
  }) {
    final Widget inputContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          labelText, 
          style: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.bold, 
            color: AppColors.textPrimary,
          )
        ),
        const SizedBox(height: 8),
        customInput ?? TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          readOnly: readOnly,
          onTap: onTap,
          validator: validator,
          style: textTheme.bodyMedium?.copyWith(
            fontWeight: readOnly ? FontWeight.bold : FontWeight.normal,
            color: readOnly ? AppColors.textSecondary : AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary.withOpacity(0.5)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            fillColor: readOnly ? AppColors.background : AppColors.primary.withOpacity(0.03),
            filled: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.r12), 
              borderSide: const BorderSide(color: AppColors.surface)
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.r12), 
              borderSide: const BorderSide(color: AppColors.surface)
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.r12), 
              borderSide: const BorderSide(color: AppColors.primary, width: 1.5)
            ),
            suffixIcon: onTap != null ? const Icon(Icons.calendar_month_rounded, color: AppColors.primary, size: 20) : null,
          ),
        ),
        const SizedBox(height: 20), 
      ],
    );
    return isExpanded ? Expanded(child: inputContent) : inputContent;
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.p24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary, size: 22),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Add New Entry', style: textTheme.displayMedium?.copyWith(fontSize: 24)),
                        Text('Create a new halal meat batch record', style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                Container(
                  padding: const EdgeInsets.all(AppSizes.p16),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(AppSizes.r12),
                    border: Border.all(color: AppColors.primary.withOpacity(0.1)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.verified_user_rounded, color: AppColors.primary, size: 22),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          "Recording for: ${auth.selectedSlaughterHouse}",
                          style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.bold, color: AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                Row(
                  children: [
                    _buildInputField('Product Name', textTheme, hintText: 'e.g., Beef Loin', isExpanded: true, controller: _productNameController, validator: (v) => v!.isEmpty ? 'Required' : null), 
                    const SizedBox(width: 16),
                    _buildInputField('Batch#', textTheme, isExpanded: true, controller: _batchNumberController, readOnly: true), 
                  ],
                ),

                Row(
                  children: [
                    _buildInputField('Weight', textTheme, keyboardType: TextInputType.number, hintText: '0.00', isExpanded: true, controller: _productWeightController, validator: (v) => v!.isEmpty ? 'Required' : null),
                    const SizedBox(width: 16),
                    _buildInputField(
                      'Unit', 
                      textTheme,
                      isExpanded: true,
                      customInput: DropdownButtonFormField<String>(
                        value: _selectedUnit,
                        style: textTheme.bodyMedium,
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          fillColor: AppColors.primary.withOpacity(0.03),
                          filled: true,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSizes.r12), borderSide: const BorderSide(color: AppColors.surface)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSizes.r12), borderSide: const BorderSide(color: AppColors.surface)),
                        ),
                        items: _unitOptions.map((String value) {
                          return DropdownMenuItem<String>(value: value, child: Text(value));
                        }).toList(),
                        onChanged: (newValue) => setState(() => _selectedUnit = newValue!),
                      ),
                    ),
                  ],
                ),

                _buildInputField(
                  'Date of Slaughter', 
                  textTheme,
                  hintText: 'Select Date', 
                  controller: _dateOfSlaughterController, 
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                  readOnly: true,
                  onTap: () => _selectDate(context),
                ),
                
                const SizedBox(height: 40),

                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _navigateToReview,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.r12)),
                      elevation: 0,
                    ),
                    child: Text('Review & Generate', style: textTheme.labelLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}