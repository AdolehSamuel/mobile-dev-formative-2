abstract final class Validators {
  static String? required(String? value, {String field = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$field is required.';
    }
    return null;
  }

  static String? aluEmail(String? value) {
    final String email = (value ?? '').trim();
    if (email.isEmpty) {
      return 'Email is required.';
    }
    final RegExp pattern = RegExp(r'^[\w.\-]+@alustudent\.com$');
    if (!pattern.hasMatch(email)) {
      return 'Use your ALU email (name@alustudent.com).';
    }
    return null;
  }

  static String? password(String? value) {
    final String password = value ?? '';
    if (password.length < 6) {
      return 'Password must be at least 6 characters.';
    }
    return null;
  }

  static String? url(String? value) {
    final String text = (value ?? '').trim();
    if (text.isEmpty) {
      return null;
    }
    final Uri? uri = Uri.tryParse(text);
    if (uri == null || !uri.isAbsolute) {
      return 'Enter a valid URL (https://...).';
    }
    return null;
  }
}
