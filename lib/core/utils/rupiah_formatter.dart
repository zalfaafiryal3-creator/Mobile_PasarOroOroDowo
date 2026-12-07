String formatRupiah(Object? value) {
  if (value is num) {
    return 'Rp ${_formatAmount(value.round().toString())}';
  }

  if (value is! String) return '';

  final range = RegExp(
    r'^\s*(?:Rp\s*)?([\d.,]+)\s*[-–—]\s*(?:Rp\s*)?([\d.,]+)\s*$',
    caseSensitive: false,
  ).firstMatch(value);
  if (range != null) {
    return 'Rp ${_formatAmount(range.group(1)!)}–'
        'Rp ${_formatAmount(range.group(2)!)}';
  }

  final amount = RegExp(
    r'^\s*(?:Rp\s*)?([\d.,]+)\s*$',
    caseSensitive: false,
  ).firstMatch(value);
  if (amount != null) {
    return 'Rp ${_formatAmount(amount.group(1)!)}';
  }

  return value;
}

String _formatAmount(String value) {
  final digits = value.replaceAll(RegExp(r'[.,]'), '');
  if (!RegExp(r'^\d+$').hasMatch(digits)) return value;

  return digits.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');
}
