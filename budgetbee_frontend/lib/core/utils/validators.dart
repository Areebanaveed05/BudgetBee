class Validators {
  // Email Validation
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Please enter your email.";
    }

    final emailRegExp = RegExp(
      r'^[\w\.-]+@([\w-]+\.)+[\w-]{2,4}$',
    );

    if (!emailRegExp.hasMatch(value.trim())) {
      return "Please enter a valid email address.";
    }

    return null;
  }

  // Password Validation
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return "Please enter your password.";
    }

    if (value.length < 6) {
      return "Password must be at least 6 characters.";
    }

    return null;
  }

  // Full Name Validation
  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Please enter your full name.";
    }

    if (value.trim().length < 3) {
      return "Name must be at least 3 characters.";
    }

    return null;
  }

  // Confirm Password Validation
  static String? validateConfirmPassword(
    String? value,
    String password,
  ) {
    if (value == null || value.isEmpty) {
      return "Please confirm your password.";
    }

    if (value != password) {
      return "Passwords do not match.";
    }

    return null;
  }
}