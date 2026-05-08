class InputValidators {
  InputValidators._();

  static String? required(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }

    return null;
  }

  static String? email(String? value) {
    final requiredError = required(value, 'Email');
    if (requiredError != null) {
      return requiredError;
    }

    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(value!.trim())) {
      return 'Enter a valid email address';
    }

    return null;
  }

  static String? phoneNumber(String? value) {
    final requiredError = required(value, 'Phone number');
    if (requiredError != null) {
      return requiredError;
    }

    final phoneRegex = RegExp(r'^\d{10}$');
    if (!phoneRegex.hasMatch(value!.trim())) {
      return 'Phone number must be exactly 10 digits';
    }

    return null;
  }

  static String? minLength(String? value, String fieldName, int min) {
    final requiredError = required(value, fieldName);
    if (requiredError != null) {
      return requiredError;
    }

    if (value!.trim().length < min) {
      return '$fieldName must be at least $min characters';
    }

    return null;
  }

  static String? positiveAmount(String? value) {
    final requiredError = required(value, 'Amount');
    if (requiredError != null) {
      return requiredError;
    }

    final amount = double.tryParse(value!.trim());
    if (amount == null || amount <= 0) {
      return 'Amount must be greater than zero';
    }

    return null;
  }
}
