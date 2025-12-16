// lib/add_new_entry_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; 
import 'package:zentify/admin/QR_Code_screen.dart';
import 'dart:math'; // Required for generating a random batch suffix

// Color Definitions (Consistent with previous screens)
const Color _kPrimaryColor = Color(0xFF00C79A); 
const Color _kLightBackgroundColor = Color(0xFFF7FFF9); 

// --- 1. CONVERTED TO STATEFULWIDGET TO MANAGE FORM STATE ---
class AddNewEntryScreen extends StatefulWidget {
  const AddNewEntryScreen({super.key});

  @override
  State<AddNewEntryScreen> createState() => _AddNewEntryScreenState();
}

class _AddNewEntryScreenState extends State<AddNewEntryScreen> {
  // --- FORM STATE MANAGEMENT ---
  final _formKey = GlobalKey<FormState>();
  
  // Controllers to capture user input
  final TextEditingController _productNameController = TextEditingController();
  final TextEditingController _batchNumberController = TextEditingController(); // Batch number is now auto-generated
  final TextEditingController _productWeightController = TextEditingController();
  final TextEditingController _unitController = TextEditingController();
  final TextEditingController _slaughterHouseController = TextEditingController();
  final TextEditingController _certificationBodyController = TextEditingController();
  final TextEditingController _dateOfSlaughterController = TextEditingController(); 

  DateTime? _selectedDate;

  // --- BATCH GENERATION LOGIC ---
  @override
  void initState() {
    super.initState();
    _generateBatchNumber(); // <--- GENERATE BATCH NUMBER ON INIT
  }
  
  void _generateBatchNumber() {
    // Generate a simple, unique-looking batch number: #YYYYMM-XXX
    final now = DateTime.now();
    final yearMonth = DateFormat('yyyyMM').format(now);
    
    // Simulate a random unique ID (e.g., last 3 digits of a sequential counter)
    final randomSuffix = Random().nextInt(900) + 100; // Generates a number between 100 and 999
    
    final generatedBatch = '#$yearMonth-$randomSuffix';
    
    // Set the controller's text immediately
    _batchNumberController.text = generatedBatch;
  }
  // -----------------------------

  @override
  void dispose() {
    _productNameController.dispose();
    _batchNumberController.dispose();
    _productWeightController.dispose();
    _unitController.dispose();
    _slaughterHouseController.dispose();
    _certificationBodyController.dispose();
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
            primaryColor: _kPrimaryColor,
            colorScheme: const ColorScheme.light(primary: _kPrimaryColor),
            buttonTheme: const ButtonThemeData(textTheme: ButtonTextTheme.primary),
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

  // --- Form Submission Logic ---
  void _generateQrCode() {
    // Validate all fields *except* the Batch# since it's auto-generated and read-only.
    if (_formKey.currentState!.validate()) {
      final batchDetails = {
        'productName': _productNameController.text,
        'batchNumber': _batchNumberController.text, // Guaranteed to be filled
        'productWeight': _productWeightController.text,
        'unit': _unitController.text,
        'slaughterHouse': _slaughterHouseController.text,
        'certificationBody': _certificationBodyController.text,
        'dateOfSlaughter': _dateOfSlaughterController.text,
      };

      debugPrint('Form Data: $batchDetails');

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => QrGeneratedScreen(
            batchNumber: batchDetails['batchNumber']!,
            details: batchDetails,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields correctly.')),
      );
    }
  }

  // --- UPDATED HELPER WIDGET ---
  Widget _buildInputField(
    String labelText, {
    String? hintText,
    TextInputType keyboardType = TextInputType.text,
    TextEditingController? controller,
    bool isExpanded = false,
    String? Function(String?)? validator,
    bool readOnly = false, // Used for date picker AND Batch#
    VoidCallback? onTap,
  }) {
    final Widget inputContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          labelText,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          readOnly: readOnly, // Applied here
          onTap: onTap,
          validator: validator,
          style: TextStyle(
            color: readOnly ? Colors.black54 : Colors.black, // Subtle styling change for read-only
            fontWeight: readOnly ? FontWeight.bold : FontWeight.normal,
          ),
          decoration: InputDecoration(
            hintText: hintText,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            isDense: true,
            fillColor: readOnly ? Colors.grey.shade100 : _kLightBackgroundColor, // Slightly different fill for read-only
            filled: true,
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.red, width: 2.0),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.red, width: 2.0),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.grey, width: 1.0),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: Colors.grey.shade300,
                width: 1.0,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: readOnly ? Colors.grey.shade300 : _kPrimaryColor, // No primary border on read-only focus
                width: 2.0,
              ),
            ),
            suffixIcon: onTap != null ? const Icon(Icons.calendar_today, color: Colors.black54, size: 20) : null,
          ),
        ),
        const SizedBox(height: 20), 
      ],
    );

    return isExpanded ? Expanded(child: inputContent) : inputContent;
  }

  // --- VALIDATOR FUNCTION ---
  String? _requiredValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'This field is required.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // --- 1. Back Button (Unchanged) ---
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.black, size: 30),
                  onPressed: () {
                    Navigator.pop(context); 
                  },
                ),
                
                const SizedBox(height: 16),

                // --- 2. Title and Subtitle (Unchanged) ---
                const Text(
                  'Add New Entry',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Create a new halal meat batch record with source, certification, and trace details',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black54,
                  ),
                ),
                
                const SizedBox(height: 40),

                // --- 3. Form Fields (Rows) ---
                
                // Row 1: Product Name & Batch # (Batch# is now ReadOnly and Auto-Generated)
                Row(
                  children: [
                    _buildInputField('Product Name', hintText: 'e.g., Beef/Loin', isExpanded: true, controller: _productNameController, validator: _requiredValidator), 
                    const SizedBox(width: 16),
                    // BATCH # FIELD (READ-ONLY)
                    _buildInputField(
                      'Batch#', 
                      hintText: 'Auto-Generated', 
                      isExpanded: true, 
                      controller: _batchNumberController, 
                      readOnly: true, // <--- User cannot change this
                      validator: null, // <--- No validator needed since it's set in code
                    ), 
                  ],
                ),

                // Row 2: Product Weight & Unit 
                Row(
                  children: [
                    _buildInputField('Product Weight', keyboardType: TextInputType.number, hintText: 'e.g., 79', isExpanded: true, controller: _productWeightController, validator: _requiredValidator),
                    const SizedBox(width: 16),
                    _buildInputField('Unit', hintText: 'e.g., Kilogram/Unit', isExpanded: true, controller: _unitController, validator: _requiredValidator),
                  ],
                ),

                // Row 3: Slaughter House
                _buildInputField('Slaughter House', hintText: 'Full name or ID', controller: _slaughterHouseController, validator: _requiredValidator), 

                // Row 4: Certification Body
                _buildInputField('Certification Body', hintText: 'Name of Halal Certifier', controller: _certificationBodyController, validator: _requiredValidator), 

                // Row 5: Date of Slaughter 
                _buildInputField(
                  'Date of Slaughter', 
                  hintText: 'DD Month YYYY', 
                  controller: _dateOfSlaughterController, 
                  validator: _requiredValidator,
                  readOnly: true,
                  onTap: () => _selectDate(context),
                ),
                
                const SizedBox(height: 50),

                // --- 4. Generate QR Code Button ---
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _generateQrCode,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _kPrimaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 5,
                    ),
                    child: const Text(
                      'Generate QR Code',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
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