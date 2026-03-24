/// Form validation for phone fields that must contain digits only.
String? validatePhoneDigitsOnly(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Please enter your phone number';
  }
  final s = value.trim();
  if (!RegExp(r'^\d+$').hasMatch(s)) {
    return 'Phone number must contain only digits';
  }
  return null;
}
