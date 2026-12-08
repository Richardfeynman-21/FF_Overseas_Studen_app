/// Static reusable form input validation utilities for the Fly & Flourish Student Portal.
class Validators {
  Validators._();

  // Email regex RFC 5322 compliant subset
  static final RegExp _emailRegExp = RegExp(
    r'^[a-zA-Z0-9.!#$%&’*+/=?^_`{|}~-]+@[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)+$',
  );

  // Phone number with optional country code (+91, +1, etc.)
  static final RegExp _phoneRegExp = RegExp(
    r'^\+?[1-9]\d{1,14}$',
  );

  // Name regex (letters, spaces, hyphens, dots, apostrophes)
  static final RegExp _nameRegExp = RegExp(
    r"^[a-zA-Z\s\-'.]{2,60}$",
  );

  // Passport number regex (1 letter followed by 7-8 digits or international standard)
  static final RegExp _passportRegExp = RegExp(
    r'^[A-Z0-9]{6,12}$',
    caseSensitive: false,
  );

  /// Validates required text fields
  static String? required(String? value, [String fieldName = 'Field']) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required.';
    }
    return null;
  }

  /// Validates email address format
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email address is required.';
    }
    final trimmed = value.trim();
    if (!_emailRegExp.hasMatch(trimmed)) {
      return 'Please enter a valid email address.';
    }
    return null;
  }

  /// Validates student login or registration password
  static String? password(String? value, {int minLength = 8}) {
    if (value == null || value.isEmpty) {
      return 'Password is required.';
    }
    if (value.length < minLength) {
      return 'Password must be at least $minLength characters long.';
    }
    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain at least one uppercase letter.';
    }
    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain at least one number.';
    }
    if (!value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      return 'Password must contain at least one special character.';
    }
    return null;
  }

  /// Validates confirm password matches original password
  static String? confirmPassword(String? value, String originalPassword) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password.';
    }
    if (value != originalPassword) {
      return 'Passwords do not match.';
    }
    return null;
  }

  /// Validates mobile phone number
  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required.';
    }
    final cleaned = value.replaceAll(RegExp(r'[\s\-]'), '');
    if (!_phoneRegExp.hasMatch(cleaned)) {
      return 'Please enter a valid phone number with country code.';
    }
    return null;
  }

  /// Validates full name or first/last name
  static String? name(String? value, [String fieldName = 'Name']) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required.';
    }
    final trimmed = value.trim();
    if (trimmed.length < 2) {
      return '$fieldName must be at least 2 characters.';
    }
    if (!_nameRegExp.hasMatch(trimmed)) {
      return '$fieldName contains invalid characters.';
    }
    return null;
  }

  /// Validates numeric integer or decimal values
  static String? number(
    String? value, {
    String fieldName = 'Value',
    double? min,
    double? max,
  }) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required.';
    }
    final parsed = double.tryParse(value.trim());
    if (parsed == null) {
      return '$fieldName must be a valid number.';
    }
    if (min != null && parsed < min) {
      return '$fieldName cannot be less than $min.';
    }
    if (max != null && parsed > max) {
      return '$fieldName cannot be greater than $max.';
    }
    return null;
  }

  /// Validates GPA (e.g. 0.0 to 4.0 or 0.0 to 10.0 scale)
  static String? gpa(String? value, {double maxGpa = 10.0}) {
    if (value == null || value.trim().isEmpty) {
      return 'GPA is required.';
    }
    final parsed = double.tryParse(value.trim());
    if (parsed == null || parsed < 0.0 || parsed > maxGpa) {
      return 'Please enter a valid GPA between 0.0 and $maxGpa.';
    }
    return null;
  }

  /// Validates Percentage score (0% to 100%)
  static String? percentage(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Percentage score is required.';
    }
    final parsed = double.tryParse(value.trim());
    if (parsed == null || parsed < 0.0 || parsed > 100.0) {
      return 'Please enter a valid percentage between 0% and 100%.';
    }
    return null;
  }

  /// Validates English proficiency test score (IELTS: 0.0-9.0, TOEFL: 0-120, PTE: 10-90, Duolingo: 10-160)
  static String? languageScore(String? value, String testType) {
    if (value == null || value.trim().isEmpty) {
      return '$testType score is required.';
    }
    final parsed = double.tryParse(value.trim());
    if (parsed == null) {
      return 'Invalid score format.';
    }

    switch (testType.toUpperCase()) {
      case 'IELTS':
        if (parsed < 0.0 || parsed > 9.0 || (parsed * 2) % 1 != 0) {
          return 'IELTS score must be between 0.0 and 9.0 in increments of 0.5.';
        }
        break;
      case 'TOEFL':
        if (parsed < 0 || parsed > 120) {
          return 'TOEFL score must be between 0 and 120.';
        }
        break;
      case 'PTE':
        if (parsed < 10 || parsed > 90) {
          return 'PTE score must be between 10 and 90.';
        }
        break;
      case 'DUOLINGO':
        if (parsed < 10 || parsed > 160) {
          return 'Duolingo score must be between 10 and 160.';
        }
        break;
    }
    return null;
  }

  /// Validates international passport number
  static String? passportNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Passport number is required.';
    }
    final trimmed = value.trim().replaceAll(' ', '');
    if (!_passportRegExp.hasMatch(trimmed)) {
      return 'Please enter a valid passport number.';
    }
    return null;
  }

  /// Validates 6-digit OTP code
  static String? otpCode(String? value, {int length = 6}) {
    if (value == null || value.trim().isEmpty) {
      return 'OTP code is required.';
    }
    final trimmed = value.trim();
    if (trimmed.length != length || int.tryParse(trimmed) == null) {
      return 'Please enter a valid $length-digit OTP code.';
    }
    return null;
  }
}
