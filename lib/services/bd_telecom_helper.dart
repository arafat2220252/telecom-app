import 'package:material_ui/material_ui.dart';

class BdTelecomOperator {
  const BdTelecomOperator({
    required this.name,
    required this.shortCode,
    required this.color,
    required this.prefixes,
  });

  final String name;
  final String shortCode;
  final Color color;
  final List<String> prefixes;
}

class BdTelecomHelper {
  BdTelecomHelper._();

  static const List<BdTelecomOperator> operators = [
    BdTelecomOperator(
      name: 'Grameenphone',
      shortCode: 'GP',
      color: Color(0xFF0078D4),
      prefixes: ['017', '013'],
    ),
    BdTelecomOperator(
      name: 'Robi',
      shortCode: 'ROBI',
      color: Color(0xFFE11D48),
      prefixes: ['018'],
    ),
    BdTelecomOperator(
      name: 'Airtel',
      shortCode: 'AIRTEL',
      color: Color(0xFFDC2626),
      prefixes: ['016'],
    ),
    BdTelecomOperator(
      name: 'Banglalink',
      shortCode: 'BL',
      color: Color(0xFFF97316),
      prefixes: ['019', '014'],
    ),
    BdTelecomOperator(
      name: 'Teletalk',
      shortCode: 'TT',
      color: Color(0xFF16A34A),
      prefixes: ['015'],
    ),
  ];

  static String sanitizeLocalPhone(String raw) {
    var digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('880') && digits.length >= 13) {
      digits = digits.substring(2);
    } else if (digits.startsWith('88') &&
        digits.length >= 12 &&
        digits.substring(2).startsWith('01')) {
      digits = digits.substring(2);
    }
    return digits.length > 11 ? digits.substring(0, 11) : digits;
  }

  static bool isValidBdNumber(String phone) {
    final clean = sanitizeLocalPhone(phone);
    return RegExp(r'^01[3-9][0-9]{8}$').hasMatch(clean);
  }

  static bool isValidFirestorePhone(String phone) {
    final clean = sanitizeLocalPhone(phone);
    return RegExp(r'^01[0-9]{9}$').hasMatch(clean);
  }

  static String toE164(String phone) {
    final clean = sanitizeLocalPhone(phone);
    if (clean.startsWith('01') && clean.length == 11) {
      return '+880${clean.substring(1)}';
    }
    return '+880$clean';
  }

  static String toInternationalDigits(String phone) {
    final clean = sanitizeLocalPhone(phone);
    if (clean.startsWith('01') && clean.length == 11) {
      return '88$clean';
    }
    return clean;
  }

  static BdTelecomOperator? detectOperator(String phone) {
    final clean = sanitizeLocalPhone(phone);
    if (clean.length < 3) return null;
    final prefix = clean.substring(0, 3);
    for (final op in operators) {
      if (op.prefixes.contains(prefix)) {
        return op;
      }
    }
    return null;
  }
}
