import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/fade_in_up.dart';
import '../models/iodine_day_data.dart';
import 'calendar_screen.dart';
import 'day_report_screen.dart';

class SugarScreen extends StatefulWidget {
  const SugarScreen({super.key});

  @override
  State<SugarScreen> createState() => _SugarScreenState();
}

class _SugarScreenState extends State<SugarScreen>
    with SingleTickerProviderStateMixin {
  int _dayIdx = 4; // Пт по умолчанию
  int _glucose = 92; // мг/дл
  int _dosesTaken = 3; // принято доз сахара
  int _dosesMax = 4; // суточная норма доз
  int _cartridgePercent = 68; // % в картридже/дозаторе
  int _timeInRange = 94; // % времени в норме
  int _streakDays = 14; // дней стабильного сахара
  double _markerProgress = 0.65;

  bool _streakFlash = false;
  bool _cartridgeTap = false;

  // Данные по 7 дням недели (Пн, Вт, Ср, Чт, Пт, Сб, Вс)
  static const _weekData = [
    (dayName: 'ПН', date: 10, doses: 4, maxDoses: 4, glucose: 90, hasDot: true, inRange: 95, cart: 76, streak: 10),
    (dayName: 'ВТ', date: 11, doses: 3, maxDoses: 4, glucose: 88, hasDot: true, inRange: 92, cart: 74, streak: 11),
    (dayName: 'СР', date: 12, doses: 4, maxDoses: 4, glucose: 94, hasDot: true, inRange: 93, cart: 72, streak: 12),
    (dayName: 'ЧТ', date: 13, doses: 0, maxDoses: 4, glucose: 135, hasDot: false, inRange: 78, cart: 72, streak: 0),
    (dayName: 'ПТ', date: 14, doses: 3, maxDoses: 4, glucose: 92, hasDot: true, inRange: 94, cart: 68, streak: 14),
    (dayName: 'СБ', date: 15, doses: 4, maxDoses: 4, glucose: 91, hasDot: true, inRange: 96, cart: 66, streak: 15),
    (dayName: 'ВС', date: 16, doses: 4, maxDoses: 4, glucose: 89, hasDot: true, inRange: 98, cart: 64, streak: 16),
  ];

  late final AnimationController _ambient = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  )..repeat();

  @override
  void dispose() {
    _ambient.dispose();
    super.dispose();
  }

  void _selectDay(int idx) {
    if (idx == _dayIdx) return;
    final item = _weekData[idx];
    setState(() {
      _dayIdx = idx;
      _glucose = item.glucose;
      _dosesTaken = item.doses;
      _dosesMax = item.maxDoses;
      _timeInRange = item.inRange;
      _cartridgePercent = item.cart;
      _streakDays = item.streak;
    });
  }

  void _onWaveDrag(double progress) {
    setState(() {
      _markerProgress = progress.clamp(0.01, 0.99);
      final y = 36 - 22 * math.sin(_markerProgress * math.pi * 5 + 0.6);
      _glucose = (72 + (40 - y) * 1.25).round().clamp(60, 160);
    });
  }

  @override
  Widget build(BuildContext context) {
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
                    FadeInUp(
                      delay: const Duration(milliseconds: 40),
                      child: _dynamicIsland(),
                    ),
                    FadeInUp(
                      delay: const Duration(milliseconds: 70),
                      child: _topbar(),
                    ),
                    const SizedBox(height: 10),
                    // Плашка «Раздел пока закрыт»
                    FadeInUp(
                      delay: const Duration(milliseconds: 110),
                      child: _lockedBanner(),
                    ),
                    const SizedBox(height: 8),
                    // Верхняя графа: количество доз сахара и уровень глюкозы
                    FadeInUp(
                      delay: const Duration(milliseconds: 160),
                      child: _hero(),
                    ),
                    const SizedBox(height: 16),
                    // 4 блока показателей под верхней графой
                    FadeInUp(
                      delay: const Duration(milliseconds: 240),
                      child: _widgetsGrid(),
                    ),
                    const SizedBox(height: 26),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _dynamicIsland() {
    return Center(
      child: Container(
        width: 146,
        height: 32,
        margin: const EdgeInsets.only(top: 4, bottom: 8),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white12),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFF59E0B).withValues(alpha: 0.2),
              blurRadius: 12,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFF59E0B),
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFFF59E0B),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 7),
            const Text(
              'IONA • GLUCOSE',
              style: TextStyle(
                fontSize: 10,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w700,
                color: Colors.white70,
                fontFamily: AppFonts.ui,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _topbar() {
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
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFF151518),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white10),
          ),
          child: Row(
            children: [
              for (int i = 0; i < _weekData.length; i++)
                GestureDetector(
                  onTap: () => _selectDay(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOutCubic,
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i == _dayIdx ? const Color(0xFFF59E0B) : Colors.transparent,
                    ),
                    child: Text(
                      _weekData[i].dayName[0],
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: i == _dayIdx ? Colors.black : Colors.white54,
                        fontFamily: AppFonts.ui,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  // Стильная плашка «Пока закрыта / В разработке»
  Widget _lockedBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1B1406),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFF59E0B).withValues(alpha: 0.35),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF59E0B).withValues(alpha: 0.12),
            blurRadius: 14,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: const Color(0xFFF59E0B).withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.lock_rounded,
              color: Color(0xFFFBBF24),
              size: 17,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'РАЗДЕЛ ПОКА ЗАКРЫТ',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.7,
                        color: Color(0xFFFDE68A),
                        fontFamily: AppFonts.ui,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF59E0B).withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'В разработке',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFFDE68A),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Калибровка сенсора сахара и подключение дозатора',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.7),
                    fontFamily: AppFonts.ui,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // ВЕРХНЯЯ ГРАФА: Количество доз сахара и уровень глюкозы с волной
  // ===========================================================================
  Widget _hero() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFF59E0B),
                boxShadow: [
                  BoxShadow(color: Color(0xFFF59E0B), blurRadius: 6),
                ],
              ),
            ),
            const SizedBox(width: 7),
            const Text(
              'Принято сахара • Глюкоза',
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: Colors.white70,
                fontFamily: AppFonts.ui,
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.lock_outline_rounded,
              size: 13,
              color: Color(0xFFFBBF24),
            ),
          ],
        ),
        const SizedBox(height: 4),
        SizedBox(
          height: 60,
          child: Center(
            child: _AnimatedInt(
              value: _glucose,
              builder: (context, value) => Text(
                '$value',
                style: const TextStyle(
                  fontSize: 56,
                  height: 1,
                  letterSpacing: 2,
                  color: Colors.white,
                  fontFamily: AppFonts.dots,
                  shadows: [
                    Shadow(color: Color(0xFFF59E0B), blurRadius: 22),
                    Shadow(color: Colors.white70, blurRadius: 10),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'мг/дл',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.white70,
                fontFamily: AppFonts.ui,
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFF59E0B).withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.4),
                ),
              ),
              child: Text(
                '$_dosesTaken из $_dosesMax доз принято • ${((_dosesTaken / _dosesMax) * 100).round()}%',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFFDE68A),
                  fontFamily: AppFonts.ui,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Визуальный ряд 4 доз сахара за сутки
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildDoseBadge(1, '08:30', '1 доза', isTaken: _dosesTaken >= 1),
            const SizedBox(width: 8),
            _buildDoseBadge(2, '13:15', '2 доза', isTaken: _dosesTaken >= 2),
            const SizedBox(width: 8),
            _buildDoseBadge(3, '17:00', '3 доза', isTaken: _dosesTaken >= 3),
            const SizedBox(width: 8),
            _buildDoseBadge(4, '21:30', '4 доза', isTaken: _dosesTaken >= 4),
          ],
        ),
        const SizedBox(height: 10),

        // Интерактивная кривая волны сахара с отметками доз
        LayoutBuilder(
          builder: (context, c) {
            final w = c.maxWidth;
            return GestureDetector(
              onHorizontalDragStart: (d) =>
                  _onWaveDrag(d.localPosition.dx / w),
              onHorizontalDragUpdate: (d) =>
                  _onWaveDrag(d.localPosition.dx / w),
              child: SizedBox(
                height: 52,
                child: AnimatedBuilder(
                  animation: _ambient,
                  builder: (context, _) => CustomPaint(
                    size: Size(w, 52),
                    painter: _SugarWavePainter(
                      marker: _markerProgress,
                      scanner: _ambient.value,
                      bob: math.sin(_ambient.value * 2 * math.pi),
                      dosesTaken: _dosesTaken,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildDoseBadge(int num, String time, String label, {required bool isTaken}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: isTaken
            ? const Color(0xFFF59E0B).withValues(alpha: 0.22)
            : Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isTaken
              ? const Color(0xFFF59E0B).withValues(alpha: 0.6)
              : Colors.white12,
          width: 1.1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isTaken ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
            size: 11,
            color: isTaken ? const Color(0xFFFBBF24) : Colors.white38,
          ),
          const SizedBox(width: 4),
          Text(
            '$time • $label',
            style: TextStyle(
              fontSize: 10,
              fontWeight: isTaken ? FontWeight.w700 : FontWeight.w500,
              color: isTaken ? Colors.white : Colors.white38,
              fontFamily: AppFonts.ui,
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 4 БЛОКА ПОКАЗАТЕЛЕЙ
  // ===========================================================================
  Widget _widgetsGrid() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Левая колонка (flex: 3): Блок 1 (Календарь доз) и Блок 3 (Сахар в организме / Time in range)
        Expanded(
          flex: 3,
          child: Column(
            children: [
              FadeInUp(
                delay: const Duration(milliseconds: 320),
                child: _CalendarBlock(
                  weekData: _weekData,
                  selectedIdx: _dayIdx,
                  onSelectDay: _selectDay,
                  pulse: _ambient,
                ),
              ),
              const SizedBox(height: 10),
              FadeInUp(
                delay: const Duration(milliseconds: 390),
                child: _BodySaturationBlock(
                  percent: _timeInRange,
                  pulse: _ambient,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        // Правая колонка (flex: 2): Блок 2 (Картридж) и Блок 4 (Серия дней без нарушений)
        Expanded(
          flex: 2,
          child: Column(
            children: [
              FadeInUp(
                delay: const Duration(milliseconds: 440),
                child: _CartridgeBlock(
                  percent: _cartridgePercent,
                  isTapped: _cartridgeTap,
                  pulse: _ambient,
                  onTap: () {
                    setState(() => _cartridgeTap = true);
                    Future.delayed(const Duration(milliseconds: 260), () {
                      if (!mounted) return;
                      setState(() => _cartridgeTap = false);
                    });
                  },
                ),
              ),
              const SizedBox(height: 10),
              FadeInUp(
                delay: const Duration(milliseconds: 500),
                child: _StreakCyclesBlock(
                  days: _streakDays,
                  flash: _streakFlash,
                  pulse: _ambient,
                  onTap: () {
                    setState(() => _streakFlash = true);
                    Future.delayed(const Duration(milliseconds: 320), () {
                      if (!mounted) return;
                      setState(() => _streakFlash = false);
                    });
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// =============================================================================
// БЛОК 1: КАЛЕНДАРЬ ПРИЕМА ДОЗ САХАРА
// =============================================================================
class _CalendarBlock extends StatelessWidget {
  const _CalendarBlock({
    required this.weekData,
    required this.selectedIdx,
    required this.onSelectDay,
    required this.pulse,
  });

  final List<({String dayName, int date, int doses, int maxDoses, int glucose, bool hasDot, int inRange, int cart, int streak})> weekData;
  final int selectedIdx;
  final void Function(int) onSelectDay;
  final Animation<double> pulse;

  @override
  Widget build(BuildContext context) {
    final takenCount = weekData.where((d) => d.hasDot).length;

    return _GlassCardShell(
      height: 142,
      background: const RadialGradient(
        center: Alignment(-0.6, -0.6),
        radius: 1.3,
        colors: [
          Color(0xFF2E1906),
          Color(0xFF190E04),
          Color(0xFF0C0702),
        ],
      ),
      borderColor: const Color(0xFFF59E0B).withValues(alpha: 0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CalendarScreen()),
              );
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 13,
                      color: Color(0xFFFDE68A),
                    ),
                    SizedBox(width: 5),
                    Text(
                      'Календарь доз сахара',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        fontFamily: AppFonts.ui,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 10,
                      color: Color(0xFFFDE68A),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color(0xFFF59E0B).withValues(alpha: 0.35),
                    ),
                  ),
                  child: Text(
                    '$takenCount/${weekData.length} дней ↗',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFFDE68A),
                      fontFamily: AppFonts.ui,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          // Сетка 7 дней недели с датами и точками приема доз
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (int i = 0; i < weekData.length; i++)
                _buildDayColumn(context, i, weekData[i]),
            ],
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFFF59E0B),
                      boxShadow: [
                        BoxShadow(color: Color(0xFFF59E0B), blurRadius: 4),
                      ],
                    ),
                  ),
                  const SizedBox(width: 5),
                  const Text(
                    'Точка — дозы приняты',
                    style: TextStyle(
                      fontSize: 9.5,
                      color: Colors.white54,
                      fontFamily: AppFonts.ui,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DayReportScreen(
                        dayData: IodineDayData.getDay(weekData[selectedIdx].date),
                      ),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFFF59E0B).withValues(alpha: 0.4),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.assessment_outlined, size: 10, color: Color(0xFFFDE68A)),
                      SizedBox(width: 3),
                      Text(
                        'Отчет дня ↗',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFFDE68A),
                          fontFamily: AppFonts.ui,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDayColumn(BuildContext context, int idx, ({String dayName, int date, int doses, int maxDoses, int glucose, bool hasDot, int inRange, int cart, int streak}) data) {
    final isSelected = idx == selectedIdx;
    return GestureDetector(
      onTap: () {
        if (isSelected) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DayReportScreen(
                dayData: IodineDayData.getDay(data.date),
              ),
            ),
          );
        } else {
          onSelectDay(idx);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFF59E0B).withValues(alpha: 0.22)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFF59E0B).withValues(alpha: 0.5)
                : Colors.transparent,
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Text(
              data.dayName,
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : Colors.white38,
                fontFamily: AppFonts.ui,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${data.date}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? Colors.white : Colors.white70,
                fontFamily: AppFonts.ui,
              ),
            ),
            const SizedBox(height: 4),
            // ТОЧКА ПРИЕМА ДОЗ САХАРА
            if (data.hasDot)
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFF59E0B),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0xFFF59E0B),
                      blurRadius: 6,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              )
            else
              Container(
                width: 6,
                height: 6,
                alignment: Alignment.center,
                child: Container(
                  width: 3,
                  height: 1.5,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// БЛОК 2: КАРТРИДЖ / СЕНСОР САХАРА
// =============================================================================
class _CartridgeBlock extends StatelessWidget {
  const _CartridgeBlock({
    required this.percent,
    required this.isTapped,
    required this.pulse,
    required this.onTap,
  });

  final int percent;
  final bool isTapped;
  final Animation<double> pulse;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: _GlassCardShell(
        height: 142,
        background: const RadialGradient(
          center: Alignment(-0.5, -0.4),
          radius: 1.3,
          colors: [
            Color(0xFF291A07),
            Color(0xFF150D03),
            Color(0xFF0A0601),
          ],
        ),
        borderColor: const Color(0xFFF59E0B).withValues(alpha: isTapped ? 0.65 : 0.25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.medication_liquid_rounded,
                  size: 13,
                  color: Color(0xFFFBBF24),
                ),
                SizedBox(width: 4),
                Text(
                  'Картридж сахара',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    fontFamily: AppFonts.ui,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          _AnimatedInt(
                            value: percent,
                            builder: (context, value) => Text(
                              '$value',
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                height: 1,
                                fontFamily: AppFonts.ui,
                              ),
                            ),
                          ),
                          const SizedBox(width: 3),
                          const Text(
                            '%',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFFBBF24),
                              fontFamily: AppFonts.ui,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${(percent * 2).clamp(0, 200)} / 200 ед',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          color: Colors.white54,
                          fontFamily: AppFonts.ui,
                        ),
                      ),
                    ],
                  ),
                ),
                // Визуальный футуристический картридж с янтарно-золотым наполнением
                AnimatedBuilder(
                  animation: pulse,
                  builder: (context, _) => TweenAnimationBuilder<double>(
                    tween: Tween<double>(end: percent / 100.0),
                    duration: const Duration(milliseconds: 380),
                    builder: (context, val, _) => _FuturisticVial(
                      percent: val,
                      wavePhase: pulse.value * 2 * math.pi,
                      isPressed: isTapped,
                    ),
                  ),
                ),
              ],
            ),
            const Spacer(),
            const Row(
              children: [
                Icon(Icons.touch_app_outlined, size: 10, color: Colors.white38),
                SizedBox(width: 3),
                Text(
                  'Тапните для проверки',
                  style: TextStyle(
                    fontSize: 9.5,
                    color: Colors.white38,
                    fontFamily: AppFonts.ui,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FuturisticVial extends StatelessWidget {
  final double percent;
  final double wavePhase;
  final bool isPressed;

  const _FuturisticVial({
    required this.percent,
    required this.wavePhase,
    this.isPressed = false,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 24,
      height: 64,
      transform: Matrix4.diagonal3Values(isPressed ? 1.08 : 1.0, isPressed ? 1.08 : 1.0, 1.0),
      transformAlignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF0E0A02),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFF59E0B).withValues(alpha: 0.5),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF59E0B).withValues(alpha: 0.25),
            blurRadius: 10,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            // Заливка янтарно-золотой жидкостью
            FractionallySizedBox(
              heightFactor: percent.clamp(0.05, 1.0),
              widthFactor: 1.0,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFFFDE68A),
                      Color(0xFFF59E0B),
                      Color(0xFFB45309),
                    ],
                  ),
                ),
              ),
            ),
            // Пузырек жидкости
            Positioned(
              bottom: 12 + 10 * math.sin(wavePhase),
              child: Container(
                width: 3.5,
                height: 3.5,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.8),
                ),
              ),
            ),
            // Метки делений
            Positioned(
              left: 3,
              top: 14,
              child: Container(width: 4, height: 1, color: Colors.white30),
            ),
            Positioned(
              left: 3,
              top: 30,
              child: Container(width: 6, height: 1, color: Colors.white54),
            ),
            Positioned(
              left: 3,
              top: 46,
              child: Container(width: 4, height: 1, color: Colors.white30),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// БЛОК 3: САХАР В КРОВИ (TIME IN RANGE / В ЦЕЛЕВОМ ДИАПАЗОНЕ)
// =============================================================================
class _BodySaturationBlock extends StatelessWidget {
  const _BodySaturationBlock({
    required this.percent,
    required this.pulse,
  });

  final int percent;
  final Animation<double> pulse;

  @override
  Widget build(BuildContext context) {
    return _GlassCardShell(
      height: 122,
      background: const RadialGradient(
        center: Alignment(-0.6, -0.4),
        radius: 1.2,
        colors: [
          Color(0xFF0D281E),
          Color(0xFF081812),
          Color(0xFF030A07),
        ],
      ),
      borderColor: const Color(0xFF10B981).withValues(alpha: 0.28),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.health_and_safety_outlined,
                      size: 13,
                      color: Color(0xFF34D399),
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Сахар в норме',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        fontFamily: AppFonts.ui,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    _AnimatedInt(
                      value: percent,
                      builder: (context, value) => Text(
                        '$value',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1,
                          fontFamily: AppFonts.ui,
                        ),
                      ),
                    ),
                    const SizedBox(width: 3),
                    const Text(
                      '%',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF34D399),
                        fontFamily: AppFonts.ui,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'В диапазоне 70–120 мг/дл',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                    color: Colors.white60,
                    fontFamily: AppFonts.ui,
                  ),
                ),
              ],
            ),
          ),
          // Круговой неоновый индикатор нормы
          AnimatedBuilder(
            animation: pulse,
            builder: (context, _) => SizedBox(
              width: 64,
              height: 64,
              child: CustomPaint(
                painter: _RadialSaturationPainter(
                  progress: percent / 100.0,
                  pulse: pulse.value,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// БЛОК 4: СЕРИЯ ДНЕЙ БЕЗ СКАЧКОВ САХАРА
// =============================================================================
class _StreakCyclesBlock extends StatelessWidget {
  const _StreakCyclesBlock({
    required this.days,
    required this.flash,
    required this.pulse,
    required this.onTap,
  });

  final int days;
  final bool flash;
  final Animation<double> pulse;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: _GlassCardShell(
        height: 122,
        background: const RadialGradient(
          center: Alignment(-0.5, -0.4),
          radius: 1.3,
          colors: [
            Color(0xFF381507),
            Color(0xFF200C04),
            Color(0xFF0F0501),
          ],
        ),
        borderColor: (flash ? const Color(0xFFF59E0B) : const Color(0xFFF97316))
            .withValues(alpha: 0.35),
        child: AnimatedBuilder(
          animation: pulse,
          builder: (context, _) {
            final breathe = 0.5 + 0.5 * math.sin(pulse.value * 2 * math.pi);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.local_fire_department_rounded,
                          size: 14,
                          color: Color(0xFFF97316),
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Серия баланса',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            fontFamily: AppFonts.ui,
                          ),
                        ),
                      ],
                    ),
                    Transform.scale(
                      scale: 0.9 + breathe * 0.2 + (flash ? 0.3 : 0.0),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFF97316).withValues(alpha: 0.2),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFF97316).withValues(alpha: 0.4 * breathe),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.repeat_rounded,
                          size: 12,
                          color: Color(0xFFFDBA74),
                        ),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    _AnimatedInt(
                      value: days,
                      builder: (context, value) => Text(
                        '$value',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1,
                          fontFamily: AppFonts.ui,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      'дней',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFFFDBA74),
                        fontFamily: AppFonts.ui,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                const Text(
                  'без резких скачков',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: Colors.white54,
                    fontFamily: AppFonts.ui,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// =============================================================================
// ВСПОМОГАТЕЛЬНЫЕ КЛАССЫ И PAINTERS
// =============================================================================
class _GlassCardShell extends StatelessWidget {
  const _GlassCardShell({
    required this.background,
    required this.height,
    required this.child,
    this.borderColor,
  });

  final Gradient background;
  final double height;
  final Widget child;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: background,
        border: Border.all(
          color: borderColor ?? Colors.white12,
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.65),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(13),
      child: child,
    );
  }
}

class _RadialSaturationPainter extends CustomPainter {
  final double progress;
  final double pulse;

  _RadialSaturationPainter({required this.progress, required this.pulse});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;

    final trackPaint = Paint()
      ..color = Colors.white10
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    final sweep = 2 * math.pi * progress.clamp(0.0, 1.0);

    final glowPaint = Paint()
      ..shader = const SweepGradient(
        startAngle: -math.pi / 2,
        colors: [
          Color(0xFF059669),
          Color(0xFF10B981),
          Color(0xFF34D399),
          Color(0xFF6EE7B7),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 1.5 + pulse * 2.0);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweep,
      false,
      glowPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RadialSaturationPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.pulse != pulse;
}

// Волна сахара с отметками принятых доз
class _SugarWavePainter extends CustomPainter {
  final double marker;
  final double scanner;
  final double bob;
  final int dosesTaken;

  _SugarWavePainter({
    required this.marker,
    required this.scanner,
    required this.bob,
    required this.dosesTaken,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final axisPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.16)
      ..strokeWidth = 1.0;

    canvas.drawLine(Offset(10, 36), Offset(size.width - 10, 36), axisPaint);

    // Волна сахара
    final wave = Path();
    for (double x = 0; x <= size.width; x++) {
      final y = 36 - 22 * math.sin(((x / size.width) * math.pi * 5) + 0.6);
      if (x == 0) {
        wave.moveTo(x, y);
      } else {
        wave.lineTo(x, y);
      }
    }

    final wavePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          const Color(0xFFF59E0B).withValues(alpha: 0.4),
          Colors.white,
          const Color(0xFFFBBF24).withValues(alpha: 0.5),
        ],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawPath(wave, wavePaint);

    final metrics = wave.computeMetrics().first;

    // Отметки принятых доз сахара вдоль графика волны (доза 1: 20%, доза 2: 50%, доза 3: 75%)
    final doseOffsets = [0.20, 0.50, 0.75];
    for (int i = 0; i < doseOffsets.length; i++) {
      final isCompleted = i < dosesTaken;
      final dp = metrics.getTangentForOffset(doseOffsets[i] * metrics.length)?.position;
      if (dp != null) {
        if (isCompleted) {
          final auraPaint = Paint()
            ..color = const Color(0xFFF59E0B).withValues(alpha: 0.4)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
          canvas.drawCircle(dp, 7, auraPaint);
        }
        final dotPaint = Paint()
          ..color = isCompleted ? const Color(0xFFFBBF24) : Colors.white24;
        canvas.drawCircle(dp, isCompleted ? 3.5 : 2.5, dotPaint);

        // Вертикальная вспомогательная черта к оси
        final pinPaint = Paint()
          ..color = isCompleted ? const Color(0xFFF59E0B).withValues(alpha: 0.3) : Colors.white10
          ..strokeWidth = 1;
        canvas.drawLine(dp, Offset(dp.dx, 36), pinPaint);
      }
    }

    final markerPaint = Paint()..color = Colors.white;

    // Интерактивный бегунок
    final mp = metrics.getTangentForOffset(marker * metrics.length)?.position;
    if (mp != null) {
      final my = mp.dy + bob * 2.5;
      final glowPaint = Paint()
        ..color = const Color(0xFFF59E0B).withValues(alpha: 0.5 + (0.5 + 0.5 * bob) * 0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9);
      canvas.drawCircle(Offset(mp.dx, my), 9, glowPaint);
      canvas.drawLine(Offset(mp.dx, my), Offset(mp.dx, 36),
          markerPaint..strokeWidth = 1.6);
      final tri = Path()
        ..moveTo(mp.dx, my)
        ..lineTo(mp.dx - 4, my + 6)
        ..lineTo(mp.dx + 4, my + 6)
        ..close();
      canvas.drawPath(tri, markerPaint);
      canvas.drawCircle(Offset(mp.dx, 36), 3, markerPaint);
    }

    // Бегущий световой импульс сканера
    final sc = metrics
        .getTangentForOffset(scanner * metrics.length)
        ?.position;
    if (sc != null) {
      final glow = Paint()
        ..color = const Color(0xFFFDE68A).withValues(alpha: 0.6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawCircle(sc, 6, glow);
      canvas.drawCircle(sc, 2.5, markerPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SugarWavePainter oldDelegate) =>
      oldDelegate.marker != marker ||
      oldDelegate.scanner != scanner ||
      oldDelegate.bob != bob ||
      oldDelegate.dosesTaken != dosesTaken;
}

class _AnimatedInt extends StatefulWidget {
  const _AnimatedInt({required this.value, required this.builder});

  final int value;
  final Widget Function(BuildContext, int) builder;

  @override
  State<_AnimatedInt> createState() => _AnimatedIntState();
}

class _AnimatedIntState extends State<_AnimatedInt>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );
  late Animation<int> _anim;

  @override
  void initState() {
    super.initState();
    _anim = IntTween(
      begin: widget.value,
      end: widget.value,
    ).animate(CurvedAnimation(parent: _c, curve: Curves.easeOutCubic));
  }

  @override
  void didUpdateWidget(covariant _AnimatedInt oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _anim = IntTween(
        begin: oldWidget.value,
        end: widget.value,
      ).animate(CurvedAnimation(parent: _c, curve: Curves.easeOutCubic));
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, _) => widget.builder(context, _anim.value),
    );
  }
}