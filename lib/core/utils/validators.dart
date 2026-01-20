class Validators {
  static String? validateNotEmpty(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label cannot be empty';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    final emailRegExp = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (value == null || value.isEmpty) return 'Email is required';
    if (!emailRegExp.hasMatch(value)) return 'Enter a valid email address';
    return null;
  }
}