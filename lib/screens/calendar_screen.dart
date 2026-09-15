import 'package:flutter/material.dart';
import '../models/iodine_day_data.dart';
import '../theme/app_theme.dart';
import '../widgets/fade_in_up.dart';
import 'day_report_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  int _selectedDay = 14; // Default October 14th

  void _openDayReport(IodineDayData dayData) {
    setState(() => _selectedDay = dayData.day);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => DayReportScreen(dayData: dayData),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = IodineDayData.sampleOctober;
    final takenDaysCount = list.where((d) => d.taken > 0).length;
    final missedDaysCount = list.length - takenDaysCount;

    return Scaffold(
      backgroundColor: AppColors.bgBlack,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 12),
                    // Верхний бар
                    FadeInUp(
                      delay: const Duration(milliseconds: 60),
                      child: _buildTopBar(context),
                    ),
                    const SizedBox(height: 16),
                    // Карточка статистики за месяц
                    FadeInUp(
                      delay: const Duration(milliseconds: 120),
                      child: _buildMonthSummaryCard(takenDaysCount, missedDaysCount),
                    ),
                    const SizedBox(height: 16),
                    // Главная сетка интерактивного календаря с отметками точками
                    FadeInUp(
                      delay: const Duration(milliseconds: 180),
                      child: _buildMonthCalendarGrid(list),
                    ),
                    const SizedBox(height: 14),
                    // Легенда обозначений
                    FadeInUp(
                      delay: const Duration(milliseconds: 240),
                      child: _buildLegend(),
                    ),
                    const SizedBox(height: 14),
                    // Карточка подсказки
                    FadeInUp(
                      delay: const Duration(milliseconds: 300),
                      child: _buildHintBanner(),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: AppColors.circleBtn,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: 18,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF151518),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white10),
          ),
          child: const Row(
            children: [
              Icon(Icons.calendar_month_rounded, size: 15, color: Color(0xFF8B5CF6)),
              SizedBox(width: 6),
              Text(
                'Октябрь 2026',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  fontFamily: AppFonts.ui,
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(
            color: AppColors.circleBtn,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.tune_rounded,
            color: Colors.white70,
            size: 18,
          ),
        ),
      ],
    );
  }

  Widget _buildMonthSummaryCard(int takenCount, int missedCount) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const RadialGradient(
          center: Alignment(-0.25, -0.45),
          radius: 1.35,
          stops: [0.0, 0.42, 0.78, 1.0],
          colors: [
            Color(0xFF091C12), // Dark emerald obsidian center
            Color(0xFF10B981), // Glowing emerald halo
            Color(0xFF0B3A25), // Smooth transition
            Color(0xFF040E08), // Obsidian edge
          ],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.22),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.55),
            blurRadius: 28,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: const Color(0xFF10B981).withValues(alpha: 0.22),
            blurRadius: 24,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('Принято', '$takenCount дн', Colors.white, Icons.check_circle_outline_rounded),
          Container(width: 1, height: 36, color: Colors.white24),
          _buildStatItem('Пропущено', '$missedCount дн', const Color(0xFFFCA5A5), Icons.cancel_outlined),
          Container(width: 1, height: 36, color: Colors.white24),
          _buildStatItem('Серия', '14 циклов', const Color(0xFF6EE7B7), Icons.local_fire_department_rounded),
        ],
      ),
    );
  }

  Widget _buildStatItem(String title, String value, Color color, IconData icon) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.white70,
                fontFamily: AppFonts.ui,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16.5,
            fontWeight: FontWeight.w800,
            color: color,
            fontFamily: AppFonts.ui,
          ),
        ),
      ],
    );
  }

  Widget _buildMonthCalendarGrid(List<IodineDayData> list) {
    const weekDays = ['ПН', 'ВТ', 'СР', 'ЧТ', 'ПТ', 'СБ', 'ВС'];
    // 1 Октября 2026 - это Четверг (индекс 3, т.е. 3 пустых слота перед 1 числом)
    const firstWeekdayOffset = 3;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const RadialGradient(
          center: Alignment(-0.6, -0.6),
          radius: 1.4,
          colors: [
            Color(0xFF141720),
            Color(0xFF0F1016),
            Color(0xFF08090C),
          ],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14), width: 1.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.65),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Заголовки дней недели
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (final wd in weekDays)
                SizedBox(
                  width: 36,
                  child: Center(
                    child: Text(
                      wd,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white38,
                        fontFamily: AppFonts.ui,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          // Сетка дат месяца (31 день)
          Wrap(
            spacing: 8,
            runSpacing: 10,
            children: [
              // Пустые ячейки смещения
              for (int i = 0; i < firstWeekdayOffset; i++)
                const SizedBox(width: 36, height: 48),
              // Ячейки дней октября
              for (final dayData in list)
                _buildDayCell(dayData),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDayCell(IodineDayData data) {
    final isSelected = data.day == _selectedDay;
    final hasTaken = data.taken > 0;
    final isFull = data.taken == data.dailyNorm;

    return GestureDetector(
      onTap: () => _openDayReport(data),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 36,
        height: 48,
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF8B5CF6).withValues(alpha: 0.22)
              : (hasTaken ? Colors.white.withValues(alpha: 0.04) : Colors.transparent),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF8B5CF6)
                : (data.day == 14 ? Colors.white30 : Colors.transparent),
            width: isSelected ? 1.4 : 1.0,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${data.day}',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? Colors.white
                    : (hasTaken ? Colors.white : Colors.white38),
                fontFamily: AppFonts.ui,
              ),
            ),
            const SizedBox(height: 4),
            // ТОЧКА ОТМЕТКИ ПРИЕМА ЙОДА
            if (hasTaken)
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isFull ? const Color(0xFF8B5CF6) : const Color(0xFFF59E0B),
                  boxShadow: [
                    BoxShadow(
                      color: (isFull ? const Color(0xFF8B5CF6) : const Color(0xFFF59E0B))
                          .withValues(alpha: 0.8),
                      blurRadius: 5,
                      spreadRadius: 0.5,
                    ),
                  ],
                ),
              )
            else
              Container(
                width: 4,
                height: 1.5,
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF141418),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _LegendItem(color: Color(0xFF8B5CF6), text: 'Принято (150 мкг)'),
          _LegendItem(color: Color(0xFFF59E0B), text: 'Частично'),
          _LegendItem(color: Color(0xFFEF4444), text: 'Пропуск'),
        ],
      ),
    );
  }

  Widget _buildHintBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: const Color(0xFF8B5CF6).withValues(alpha: 0.1),
        border: Border.all(color: const Color(0xFF8B5CF6).withValues(alpha: 0.25)),
      ),
      child: const Row(
        children: [
          Icon(Icons.touch_app_outlined, size: 18, color: Color(0xFFC4B5FD)),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Нажмите на любую дату, чтобы открыть детальный отчет за этот день: сколько йода принято и на сколько в организме был дефицит.',
              style: TextStyle(
                fontSize: 11.5,
                color: Color(0xFFE2E8F0),
                fontFamily: AppFonts.ui,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String text;

  const _LegendItem({required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            boxShadow: [
              BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 4),
            ],
          ),
        ),
        const SizedBox(width: 5),
        Text(
          text,
          style: const TextStyle(
            fontSize: 10.5,
            color: Colors.white60,
            fontFamily: AppFonts.ui,
          ),
        ),
      ],
    );
  }
}
