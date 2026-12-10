import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Formats digits as Indonesian thousand-separated amounts while typing.
class IdrInputFormatter extends TextInputFormatter {
  IdrInputFormatter({this.locale = 'id_ID'});

  final String locale;

  static final _digitsOnly = RegExp(r'\D');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(_digitsOnly, '');
    if (digits.isEmpty) {
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    final value = int.tryParse(digits);
    if (value == null) return oldValue;

    final formatted = NumberFormat('#,###', locale).format(value);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  static int? parseDigits(String raw) {
    final digits = raw.replaceAll(_digitsOnly, '');
    if (digits.isEmpty) return null;
    return int.tryParse(digits);
  }

  static String formatDigits(int value, {String locale = 'id_ID'}) {
    return NumberFormat('#,###', locale).format(value);
  }
}
