import 'package:flutter/material.dart';

class IodineDayData {
  final int day;
  final int month;
  final int year;
  final String dayName;
  final int taken; // мкг
  final int dailyNorm; // мкг
  final int bodySaturation; // %
  final String intakeTime;
  final String status;
  final Color statusColor;

  const IodineDayData({
    required this.day,
    required this.month,
    required this.year,
    required this.dayName,
    required this.taken,
    this.dailyNorm = 150,
    required this.bodySaturation,
    required this.intakeTime,
    required this.status,
    required this.statusColor,
  });

  // Сколько йода не хватало в организме (дефицит в мкг)
  int get deficitMcg => (dailyNorm - taken).clamp(0, dailyNorm);

  // Процент дефицита
  int get deficitPercent => ((deficitMcg / dailyNorm) * 100).round();

  // Была ли принята доза (для точки в календаре)
  bool get hasIntake => taken > 0;

  // Процент выполнения нормы
  int get fulfillmentPercent => ((taken / dailyNorm) * 100).round().clamp(0, 100);

  static final List<IodineDayData> sampleOctober = List.generate(31, (i) {
    final dayNum = i + 1;
    // Определяем день недели для октября 2026 (1 октября 2026 - Чт)
    final date = DateTime(2026, 10, dayNum);
    const dayNames = ['ПН', 'ВТ', 'СР', 'ЧТ', 'ПТ', 'СБ', 'ВС'];
    final name = dayNames[date.weekday - 1];

    // Моделируем данные: пропуски 5, 13, 21, 28 числа
    if (dayNum == 5 || dayNum == 13 || dayNum == 21 || dayNum == 28) {
      return IodineDayData(
        day: dayNum,
        month: 10,
        year: 2026,
        dayName: name,
        taken: 0,
        bodySaturation: 74,
        intakeTime: 'Пропущен',
        status: 'Дефицит',
        statusColor: const Color(0xFFEF4444),
      );
    } else if (dayNum == 9 || dayNum == 18) {
      // Неполная доза
      return IodineDayData(
        day: dayNum,
        month: 10,
        year: 2026,
        dayName: name,
        taken: 90,
        bodySaturation: 84,
        intakeTime: '09:15 Утро',
        status: 'Легкий дефицит',
        statusColor: const Color(0xFFF59E0B),
      );
    } else {
      // Полная доза
      return IodineDayData(
        day: dayNum,
        month: 10,
        year: 2026,
        dayName: name,
        taken: 150,
        bodySaturation: 94 + (dayNum % 4),
        intakeTime: '08:30 Утро',
        status: 'В норме',
        statusColor: const Color(0xFF10B981),
      );
    }
  });

  static IodineDayData getDay(int day) {
    return sampleOctober.firstWhere(
      (d) => d.day == day,
      orElse: () => sampleOctober[13], // default 14th Oct
    );
  }
}
