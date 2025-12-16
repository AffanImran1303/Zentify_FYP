import 'package:flutter/material.dart';
import 'package:zentify/admin/home_screen.dart';

// Color Definitions (Consistent with previous screens)
const Color _kPrimaryColor = Color(0xFF00C79A); 
const Color _kLightBackgroundColor = Color(0xFFF7FFF9); 

// Placeholder list of registered slaughter houses
const List<String> _verifiedSlaughterHouses = [
  'Al-Kauthar Halal Abattoir (AKHA)',
  'Jeddah Meat Processing Inc.',
  'Halal Heritage Farms',
  'Global Halal Certification Center',
  'Pioneer Meat Packers',
  'Sunrise Meat Processing',
  'Akron Abattoir Services',
];

class MySlaughterHouseScreen extends StatefulWidget {
  const MySlaughterHouseScreen({super.key});

  @override
  State<MySlaughterHouseScreen> createState() => _MySlaughterHouseScreenState();
}

class _MySlaughterHouseScreenState extends State<MySlaughterHouseScreen> {
  String? _selectedSlaughterHouse;
  final TextEditingController _textEditingController = TextEditingController();
  
  // Key for Form validation
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Helper list to check against the full, case-sensitive verified list
  final List<String> _verifiedList = _verifiedSlaughterHouses;

  // --- Filtering Logic for Autocomplete (Remains case-insensitive for suggestions) ---
  Future<Iterable<String>> _filterSlaughterHouses(TextEditingValue textEditingValue) async {
    if (textEditingValue.text.isEmpty) {
      return const Iterable<String>.empty();
    }
    
    final String lowerCaseQuery = textEditingValue.text.toLowerCase();

    return _verifiedSlaughterHouses.where((house) {
      return house.toLowerCase().startsWith(lowerCaseQuery);
    });
  }
  
  // --- Building the Input Field (TextFormField) ---
  Widget _buildTextFormField(BuildContext context, TextEditingController controller, FocusNode focusNode, VoidCallback onFieldSubmitted) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      onFieldSubmitted: (String value) {
        onFieldSubmitted();
      },
      decoration: InputDecoration(
        labelText: 'Enter or Select Slaughter House',
        hintText: 'e.g., Al-Kauthar',
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        isDense: true,
        fillColor: _kLightBackgroundColor,
        filled: true,
        prefixIcon: const Icon(Icons.home_outlined, color: _kPrimaryColor),
        
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300, width: 1.0),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300, width: 1.0),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
          borderSide: BorderSide(color: _kPrimaryColor, width: 2.0),
        ),
        // Red Borders for Error State
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.red, width: 2.0),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.red, width: 2.0),
        ),
      ),

      // --- DYNAMIC VALIDATION LOGIC ---
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter or select a slaughter house.';
        }
        
        // Check if the exact typed value exists in the official list
        if (!_verifiedList.contains(value)) {
          return 'Sorry, your slaughter house is not registered';
        }
        return null; // Return null if validation passes
      },
      
      onChanged: (value) {
        setState(() {
          _selectedSlaughterHouse = value;
          // IMPORTANT: Manually re-validate on every change for immediate red border feedback
          _formKey.currentState?.validate();
        });
      },
    );
  }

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
                'My Slaughter House',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Enter or Select your Registered Slaughter House',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black54,
                ),
              ),
              
              const SizedBox(height: 30),

              // --- 3. Autocomplete Search Field ---
              Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction, 
                child: Autocomplete<String>(
                  optionsBuilder: _filterSlaughterHouses,
                  fieldViewBuilder: _buildTextFormField,
                  
                  onSelected: (String selection) {
                    setState(() {
                      _selectedSlaughterHouse = selection;
                      _textEditingController.text = selection; 
                    });
                    _formKey.currentState?.validate();
                  },
                  
                  optionsViewBuilder: (BuildContext context, AutocompleteOnSelected<String> onSelected, Iterable<String> options) {
                    return Align(
                      alignment: Alignment.topLeft,
                      child: Material(
                        elevation: 4.0,
                        child: SizedBox(
                          width: MediaQuery.of(context).size.width - (2 * 24.0), 
                          child: ListView.builder(
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            itemCount: options.length,
                            itemBuilder: (BuildContext context, int index) {
                              final String option = options.elementAt(index);
                              return ListTile(
                                leading: const Icon(Icons.factory, color: _kPrimaryColor, size: 20),
                                title: Text(option),
                                onTap: () {
                                  onSelected(option); 
                                },
                              );
                            },
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              
              const SizedBox(height: 20),
              
              const Spacer(), 

              // --- 4. Next Button ---
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () {
                    // Manually trigger validation on button press
                    if (_formKey.currentState?.validate() ?? false) {
                      // Logic executes only if validation passes
                      // --- KEY CHANGE: Navigate to AdminHome and replace the current screen ---
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AdminHomeScreen(
                            slaughterHouseName: _selectedSlaughterHouse!,
                          ),
                        ),
                      );
                    } else {
                       ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please correct the entry before proceeding.')),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _kPrimaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 5,
                  ),
                  child: const Text(
                    'Next',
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
    );
  }
}