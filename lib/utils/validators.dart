class Validators {
  static String? validateEmpty(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName cannot be empty';
    }
    return null;
  }

  static String? validatePhoneBD(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number required';
    }
    final RegExp phoneRegex = RegExp(r'^01[3-9]\d{8}$');
    if (!phoneRegex.hasMatch(value)) {
      return 'Enter Valid Mobile Number';
    }
    return null;
  }

  static String? validatePin(String? value) {
    if (value == null || value.isEmpty) {
      return 'PIN required';
    }
    if (value.length != 5 || int.tryParse(value) == null) {
      return 'Enter exactly 5 digits';
    }
    return null;
  }
}
