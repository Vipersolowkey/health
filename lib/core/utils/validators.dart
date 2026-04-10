class Validators {
  static String? requiredField(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required.';
    }
    return null;
  }

  static String? email(String? value) {
    final base = requiredField(value, 'Email');
    if (base != null) {
      return base;
    }
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(value!.trim())) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  static String? password(String? value) {
    final base = requiredField(value, 'Password');
    if (base != null) {
      return base;
    }
    if (value!.trim().length < 6) {
      return 'Password must be at least 6 characters.';
    }
    return null;
  }

  static String? numberInRange(
    String? value,
    String label, {
    required num min,
    required num max,
  }) {
    final base = requiredField(value, label);
    if (base != null) {
      return base;
    }
    final number = num.tryParse(value!);
    if (number == null || number < min || number > max) {
      return '$label must be between $min and $max.';
    }
    return null;
  }

  static String? positiveNumber(String? value, String label) {
    final base = requiredField(value, label);
    if (base != null) {
      return base;
    }
    final number = num.tryParse(value!);
    if (number == null || number <= 0) {
      return 'Enter a valid $label.';
    }
    return null;
  }
}
