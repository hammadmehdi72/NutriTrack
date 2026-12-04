// PURPOSE:  Input checking rules.
// USES:     Regular expressions.
// STRATEGY: Return an error message, or nothing when the input is fine.
// DOES:     Checks email, password, required fields and numbers.

class AppValidators {
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  // Password Security & Strength Checks
  static bool hasMinLength(String? value, [int min = 8]) => value != null && value.length >= min;
  static bool hasUppercase(String? value) => value != null && RegExp(r'[A-Z]').hasMatch(value);
  static bool hasLowercase(String? value) => value != null && RegExp(r'[a-z]').hasMatch(value);
  static bool hasDigit(String? value) => value != null && RegExp(r'[0-9]').hasMatch(value);
  static bool hasSpecialChar(String? value) =>
      value != null && RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(value);

  /// Calculates a strength score between 0.0 and 1.0 (and 0-4 int)
  static int getPasswordStrengthScore(String? value) {
    if (value == null || value.isEmpty) return 0;
    int score = 0;
    if (value.length >= 6) score++;
    if (hasUppercase(value) && hasLowercase(value)) score++;
    if (hasDigit(value)) score++;
    if (hasSpecialChar(value) || value.length >= 10) score++;
    return score;
  }

  static String getPasswordStrengthLabel(int score) {
    switch (score) {
      case 1:
        return 'Weak';
      case 2:
        return 'Fair';
      case 3:
        return 'Good';
      case 4:
        return 'Strong';
      default:
        return 'Too Short';
    }
  }

  static String? validateConfirmPassword(String? value, String originalPassword) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != originalPassword) {
      return 'Passwords do not match';
    }
    return null;
  }

  static String? validateRequired(String? value, [String fieldName = 'Field']) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName cannot be empty';
    }
    return null;
  }

  static String? validatePositiveNumber(String? value, [String fieldName = 'Value']) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    final numVal = double.tryParse(value.trim());
    if (numVal == null || numVal < 0) {
      return 'Enter a valid positive number';
    }
    return null;
  }
}
