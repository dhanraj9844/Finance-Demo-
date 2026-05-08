// Extension methods on double/num
// Usage: 1500.0.toCurrency()  →  "₹1,500.00"
extension NumberExtensions on double {
  // Format as Indian currency
  String toCurrency() {
    // Handle negative numbers
    final abs = this.abs();
    final formatted = abs.toStringAsFixed(2);
    // Add commas for Indian number system
    final parts = formatted.split('.');
    final intPart = parts[0];
    final decPart = parts[1];

    String result = '';
    int count = 0;
    for (int i = intPart.length - 1; i >= 0; i--) {
      if (count == 3 && result.isNotEmpty) {
        result = ',$result';
        count = 0;
      } else if (count == 2 && result.length > 3) {
        result = ',$result';
        count = 0;
      }
      result = intPart[i] + result;
      count++;
    }

    final sign = this < 0 ? '-' : '';
    return '${sign}₹$result.$decPart';
  }

  // Short format: 1500 → ₹1.5K
  String toShort() {
    if (abs() >= 10000000) return '₹${(this / 10000000).toStringAsFixed(1)}Cr';
    if (abs() >= 100000) return '₹${(this / 100000).toStringAsFixed(1)}L';
    if (abs() >= 1000) return '₹${(this / 1000).toStringAsFixed(1)}K';
    return '₹${toStringAsFixed(0)}';
  }
}
