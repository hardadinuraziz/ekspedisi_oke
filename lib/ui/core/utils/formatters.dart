/// Lightweight Indonesian currency and number formatting helpers.
String formatRupiah(num value) {
  final isNegative = value < 0;
  final rounded = value.abs().round().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < rounded.length; i++) {
    final positionFromRight = rounded.length - i;
    if (i > 0 && positionFromRight % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(rounded[i]);
  }
  return '${isNegative ? '-Rp ' : 'Rp '}$buffer';
}

String formatNumberId(int value) {
  final str = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < str.length; i++) {
    final positionFromRight = str.length - i;
    if (i > 0 && positionFromRight % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(str[i]);
  }
  return buffer.toString();
}
