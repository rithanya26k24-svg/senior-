class AuthValidators {
  const AuthValidators._();

  static String? requiredName(String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Enter your full name.';
    }
    if (text.length < 2) {
      return 'Name must be at least 2 characters.';
    }
    return null;
  }

  static String? emailOrMobile(String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Enter your email or mobile number.';
    }

    final bool email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text);
    final bool mobile = RegExp(r'^\+?[0-9\s\-]{7,15}$').hasMatch(text);
    if (!email && !mobile) {
      return 'Enter a valid email address or mobile number.';
    }
    return null;
  }

  static String? email(String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Enter your email address.';
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  static String? password(String? value) {
    final String text = value ?? '';
    if (text.isEmpty) {
      return 'Enter a password.';
    }
    if (text.length < 8) {
      return 'Password must be at least 8 characters.';
    }
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Confirm your password.';
    }
    if (value != password) {
      return 'Passwords do not match.';
    }
    return null;
  }

  static String? resetCode(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter the reset code.';
    }
    if (!RegExp(r'^\d{6}$').hasMatch(value.trim())) {
      return 'Reset code must contain 6 digits.';
    }
    return null;
  }
}
