// Form field validators for TaskMate
class Validators {
  static String? email(String? value) {
    if (value == null || value.isEmpty) return 'Email required';
    final emailRegex = RegExp(r'^\S+@\S+\.\S+$'); // ✅ fixed regex
    if (!emailRegex.hasMatch(value)) return 'Invalid email';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password required';
    if (value.length < 6) return 'Minimum 6 characters';
    return null;
  }

  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) return 'Name required';
    if (value.length < 2) return 'Name too short';
    return null;
  }

  static String? requiredField(String? value) {
    if (value == null || value.trim().isEmpty) return 'Required';
    return null;
  }
}
