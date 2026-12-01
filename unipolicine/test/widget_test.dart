// ignore_for_file: avoid_relative_lib_imports
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../lib/utils/format.dart';

void main() {
  test('seatCompare ordena por fila y luego por número', () {
    final seats = ['B2', 'A10', 'A2', 'J1']..sort(seatCompare);
    expect(seats, ['A2', 'A10', 'B2', 'J1']);
  });

  test('money muestra dos decimales', () {
    expect(money(75), '\$75.00');
    expect(money(150.5), '\$150.50');
  });

  test('hexToColor convierte colores y usa el de respaldo', () {
    expect(hexToColor('#FF8A3D'), const Color(0xFFFF8A3D));
    expect(hexToColor(null), const Color(0xFF1B3F8B));
  });

  test('sameDay compara solo la fecha', () {
    expect(sameDay(DateTime(2026, 11, 25, 9), DateTime(2026, 11, 25, 23)), isTrue);
    expect(sameDay(DateTime(2026, 11, 25), DateTime(2026, 11, 26)), isFalse);
  });

  test('formatos de fecha y hora en español', () {
    expect(longDate(DateTime(2026, 11, 25)), 'Mié 25 Nov');
    expect(hourText(DateTime(2026, 1, 1, 9, 5)), '09:05');
  });
}
