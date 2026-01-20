import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:zentify/core/constants/widgets/app_button.dart';
import 'package:zentify/features/admin/dashboard/vendor_home_screen.dart';
import 'package:zentify/providers/auth_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';

class MySlaughterHouseScreen extends StatefulWidget {
  const MySlaughterHouseScreen({super.key});

  @override
  State<MySlaughterHouseScreen> createState() => _MySlaughterHouseScreenState();
}

class _MySlaughterHouseScreenState extends State<MySlaughterHouseScreen> {
  String? _selectedSlaughterHouse;
  String? _selectedCertificationBody;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  List<Map<String, dynamic>> _slaughterHouseData = [];
  List<String> _verifiedNamesOnly = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchSlaughterHouses();
  }

  Future<void> _fetchSlaughterHouses() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('slaughter_houses')
          .where('isVerified', isEqualTo: true)
          .get();

      setState(() {
        _slaughterHouseData = snapshot.docs.map((doc) => {
          'name': doc['name'] as String,
          'certifier': doc['certificationBody'] as String,
        }).toList();

        _verifiedNamesOnly = _slaughterHouseData.map((e) => e['name'] as String).toList();
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Error fetching: $e");
      setState(() => _isLoading = false);
    }
  }

  Iterable<String> _filterSlaughterHouses(TextEditingValue textEditingValue) {
    if (textEditingValue.text.isEmpty) {
      return const Iterable<String>.empty();
    }
    return _verifiedNamesOnly.where((house) {
      return house.toLowerCase().contains(textEditingValue.text.toLowerCase());
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final authProvider = Provider.of<AuthProvider>(context);
    final String userName = authProvider.user?.userInfo?.name ?? "Vendor";

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
            : Padding(
                padding: const EdgeInsets.all(AppSizes.p24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // Back Button (Consistent Style)
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary, size: 24),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () => Navigator.pop(context),
                    ),
                    
                    const SizedBox(height: 25),

                    // Personalized Greeting
                    Text(
                      'Hello, $userName! 👋',
                      style: textTheme.displayMedium?.copyWith(
                        fontSize: 28, 
                        color: AppColors.primary,
                      ),
                    ),
                    
                    const SizedBox(height: 8),
                    
                    Text(
                      'Enter or Select your Registered Slaughter House',
                      style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                    ),
                    
                    const SizedBox(height: 30),

                    // Form with Autocomplete
                    Form(
                      key: _formKey,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      child: Autocomplete<String>(
                        optionsBuilder: _filterSlaughterHouses,
                        onSelected: (String selection) {
                          setState(() {
                            _selectedSlaughterHouse = selection;
                            _selectedCertificationBody = _slaughterHouseData.firstWhere(
                                (element) => element['name'] == selection)['certifier'];
                          });
                          _formKey.currentState?.validate();
                        },
                        fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                          return _buildTextFormField(controller, focusNode, onFieldSubmitted, textTheme);
                        },
                        optionsViewBuilder: (context, onSelected, options) {
                          return _buildOptionsView(onSelected, options, textTheme);
                        },
                      ),
                    ),
                    
                    const Spacer(),
                    
                    // Standardized App Button
                    AppButton(
                      text: 'Continue to Dashboard',
                      onPressed: () async {
                        if (_formKey.currentState?.validate() ?? false) {
                          if (_selectedSlaughterHouse != null && _selectedCertificationBody != null) {
                            await authProvider.setSlaughterHouse(
                              _selectedSlaughterHouse!,
                              _selectedCertificationBody!,
                            );

                            if (!context.mounted) return;

                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AdminHomeScreen(),
                              ),
                            );
                          }
                        }
                      },
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildTextFormField(TextEditingController controller, FocusNode focusNode, VoidCallback onFieldSubmitted, TextTheme textTheme) {
    final bool isCorrect = _verifiedNamesOnly.contains(controller.text);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: controller,
          focusNode: focusNode,
          style: textTheme.bodyLarge, // Standardized input text
          decoration: InputDecoration(
            labelText: 'Slaughter House Name',
            labelStyle: textTheme.labelLarge?.copyWith(color: AppColors.textSecondary),
            hintText: 'e.g., Al-Kauthar',
            hintStyle: textTheme.bodyMedium?.copyWith(color: Colors.grey),
            filled: true,
            fillColor: AppColors.surface,
            prefixIcon: const Icon(Icons.factory_rounded, color: AppColors.primary, size: 20),
            helperText: isCorrect ? 'Verified Slaughter House Found!' : null,
            helperStyle: textTheme.labelSmall?.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.r12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.r12),
              borderSide: BorderSide(color: isCorrect ? AppColors.primary : Colors.transparent),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.r12),
              borderSide: const BorderSide(color: AppColors.primary, width: 2.0),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.r12),
              borderSide: const BorderSide(color: AppColors.error),
            ),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) return 'Field cannot be empty';
            if (!_verifiedNamesOnly.contains(value)) return 'Sorry, house is not registered';
            return null;
          },
          onChanged: (value) {
            setState(() {
              _selectedSlaughterHouse = value;
              _selectedCertificationBody = isCorrect
                  ? _slaughterHouseData.firstWhere((e) => e['name'] == value)['certifier']
                  : null;
            });
          },
        ),
        if (isCorrect && _selectedCertificationBody != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(AppSizes.r12),
              border: Border.all(color: AppColors.primary.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                const Icon(Icons.verified_rounded, color: AppColors.primary, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("CERTIFIED BY", style: textTheme.labelSmall?.copyWith(letterSpacing: 1.2, color: AppColors.textSecondary)),
                      Text(
                        _selectedCertificationBody!,
                        style: textTheme.titleMedium?.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildOptionsView(AutocompleteOnSelected<String> onSelected, Iterable<String> options, TextTheme textTheme) {
    return Align(
      alignment: Alignment.topLeft,
      child: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Material(
          elevation: 8,
          shadowColor: Colors.black26,
          borderRadius: BorderRadius.circular(AppSizes.r12),
          child: Container(
            width: MediaQuery.of(context).size.width - 48,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppSizes.r12),
            ),
            child: ListView.separated(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              itemCount: options.length,
              separatorBuilder: (context, index) => const Divider(height: 1, color: AppColors.surface),
              itemBuilder: (context, index) {
                final option = options.elementAt(index);
                return ListTile(
                  leading: const Icon(Icons.location_on_rounded, color: AppColors.primary, size: 20),
                  title: Text(option, style: textTheme.bodyLarge),
                  onTap: () => onSelected(option),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}