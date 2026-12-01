import 'package:flutter/material.dart';

const _days = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
const _months = [
  'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
  'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic',
];

String weekdayShort(DateTime d) => _days[d.weekday - 1];
String shortDate(DateTime d) => '${_days[d.weekday - 1]} ${d.day}';
String longDate(DateTime d) =>
    '${_days[d.weekday - 1]} ${d.day} ${_months[d.month - 1]}';
String hourText(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
String money(num v) => '\$${v.toStringAsFixed(2)}';

bool sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

Color hexToColor(String? hex, {Color fallback = const Color(0xFF1B3F8B)}) {
  if (hex == null || hex.isEmpty) return fallback;
  final h = hex.replaceAll('#', '');
  final value = int.tryParse(h.length == 6 ? 'FF$h' : h, radix: 16);
  return value == null ? fallback : Color(value);
}

/// Ordena asientos como A1, A2, ..., B1, B2...
int seatCompare(String a, String b) {
  final r = a[0].compareTo(b[0]);
  if (r != 0) return r;
  return int.parse(a.substring(1)).compareTo(int.parse(b.substring(1)));
}
