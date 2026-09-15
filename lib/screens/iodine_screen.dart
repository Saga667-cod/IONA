import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/fade_in_up.dart';
import '../models/iodine_day_data.dart';
import 'calendar_screen.dart';
import 'day_report_screen.dart';

class IodineScreen extends StatefulWidget {
  const IodineScreen({super.key});

  @override
  State<IodineScreen> createState() => _IodineScreenState();
}

class _IodineScreenState extends State<IodineScreen>
    with SingleTickerProviderStateMixin {
  int _dayIdx = 4; // Пт по умолчанию
  int _iodineTaken = 150; // мкг
  int _dosesTaken = 3; // принято микродоз (150 мкг = 3 дозы по 50 мкг)
  int _dosesMax = 3; // суточная норма доз
  int _cartridgePercent = 82; // % в картридже/дозаторе
  int _bodySaturation = 98; // % насыщения организма
  int _streakDays = 14; // дней стабильного приема
  double _markerProgress = 0.65;

  bool _streakFlash = false;
  bool _cartridgeTap = false;

  // Данные по 7 дням недели (Пн, Вт, Ср, Чт, Пт, Сб, Вс)
  static const _weekData = [
    (dayName: 'ПН', date: 10, doses: 3, maxDoses: 3, iodine: 150, hasDot: true, saturation: 96, cart: 92, streak: 10),
    (dayName: 'ВТ', date: 11, doses: 3, maxDoses: 3, iodine: 150, hasDot: true, saturation: 97, cart: 89, streak: 11),
    (dayName: 'СР', date: 12, doses: 3, maxDoses: 3, iodine: 150, hasDot: true, saturation: 98, cart: 87, streak: 12),
    (dayName: 'ЧТ', date: 13, doses: 0, maxDoses: 3, iodine: 0, hasDot: false, saturation: 74, cart: 87, streak: 0),
    (dayName: 'ПТ', date: 14, doses: 3, maxDoses: 3, iodine: 150, hasDot: true, saturation: 98, cart: 82, streak: 14),
    (dayName: 'СБ', date: 15, doses: 3, maxDoses: 3, iodine: 150, hasDot: true, saturation: 99, cart: 79, streak: 15),
    (dayName: 'ВС', date: 16, doses: 3, maxDoses: 3, iodine: 150, hasDot: true, saturation: 98, cart: 76, streak: 16),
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
      _iodineTaken = item.iodine;
      _dosesTaken = item.doses;
      _dosesMax = item.maxDoses;
      _bodySaturation = item.saturation;
      _cartridgePercent = item.cart;
      _streakDays = item.streak;
    });
  }

  void _onWaveDrag(double progress) {
    setState(() {
      _markerProgress = progress.clamp(0.01, 0.99);
      final y = 36 - 22 * math.sin(_markerProgress * math.pi * 5 + 0.6);
      _iodineTaken = (110 + (40 - y) * 1.5).round().clamp(0, 200);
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
                    // Плашка активного статуса трекера йода
                    FadeInUp(
                      delay: const Duration(milliseconds: 110),
                      child: _statusBanner(),
                    ),
                    const SizedBox(height: 8),
                    // Верхняя графа: количество йода и суточная норма с волной усвоения
                    FadeInUp(
                      delay: const Duration(milliseconds: 160),
                      child: _hero(),
                    ),
                    const SizedBox(height: 16),
                    // 4 блока показателей под верхней графой (Календарь, Картридж, Насыщение, Серия)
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
        width: 154,
        height: 32,
        margin: const EdgeInsets.only(top: 4, bottom: 8),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white12),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0EA5E9).withValues(alpha: 0.25),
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
                color: Color(0xFF38BDF8),
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFF38BDF8),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 7),
            const Text(
              'IONA • IODINE 53',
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
                      color: i == _dayIdx ? const Color(0xFF0EA5E9) : Colors.transparent,
                    ),
                    child: Text(
                      _weekData[i].dayName[0],
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: i == _dayIdx ? Colors.white : Colors.white54,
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

  // Стильная плашка статуса трекера йода
  Widget _statusBanner() {
    final isGood = _iodineTaken >= 150;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isGood ? const Color(0xFF031E2E) : const Color(0xFF261010),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isGood
              ? const Color(0xFF38BDF8).withValues(alpha: 0.35)
              : const Color(0xFFEF4444).withValues(alpha: 0.35),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: isGood
                ? const Color(0xFF0EA5E9).withValues(alpha: 0.15)
                : const Color(0xFFEF4444).withValues(alpha: 0.15),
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
              color: isGood
                  ? const Color(0xFF0EA5E9).withValues(alpha: 0.22)
                  : const Color(0xFFEF4444).withValues(alpha: 0.22),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isGood ? Icons.check_circle_rounded : Icons.info_outline_rounded,
              color: isGood ? const Color(0xFF38BDF8) : const Color(0xFFF87171),
              size: 19,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      isGood ? 'НОРМА ЙОДА ВЫПОЛНЕНА' : 'ДЕФИЦИТ ЙОДА',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.7,
                        color: isGood ? const Color(0xFFBAE6FD) : const Color(0xFFFECACA),
                        fontFamily: AppFonts.ui,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: isGood
                            ? const Color(0xFF0284C7).withValues(alpha: 0.3)
                            : const Color(0xFFDC2626).withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        isGood ? '100% • Стабильно' : 'Требуется доза',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: isGood ? const Color(0xFFBAE6FD) : const Color(0xFFFECACA),
                          fontFamily: AppFonts.ui,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  isGood
                      ? 'Суточная норма 150 мкг принята • Баланс щитовидной железы в норме'
                      : 'Примите очередную микродозу для поддержания функции щитовидной железы',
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
  // ВЕРХНЯЯ ГРАФА: Принято йода и уровень нормы с волной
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
                color: Color(0xFF38BDF8),
                boxShadow: [
                  BoxShadow(color: Color(0xFF38BDF8), blurRadius: 6),
                ],
              ),
            ),
            const SizedBox(width: 7),
            const Text(
              '53 • I • Принято йода',
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: Colors.white70,
                fontFamily: AppFonts.ui,
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.verified_rounded,
              size: 14,
              color: Color(0xFF38BDF8),
            ),
          ],
        ),
        const SizedBox(height: 4),
        SizedBox(
          height: 60,
          child: Center(
            child: _AnimatedInt(
              value: _iodineTaken,
              builder: (context, value) => Text(
                '$value',
                style: TextStyle(
                  fontSize: 56,
                  height: 1,
                  letterSpacing: 2,
                  color: Colors.white,
                  fontFamily: AppFonts.dots,
                  shadows: [
                    Shadow(
                      color: const Color(0xFF0EA5E9).withValues(alpha: 0.35),
                      blurRadius: 10,
                    ),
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
              'мкг',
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
                color: const Color(0xFF0284C7).withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFF38BDF8).withValues(alpha: 0.45),
                ),
              ),
              child: Text(
                '$_iodineTaken из 150 мкг • ${((_iodineTaken / 150) * 100).round()}% суточной нормы',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFBAE6FD),
                  fontFamily: AppFonts.ui,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Визуальный ряд 3 доз йода за сутки (по 50 мкг)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildDoseBadge(1, '08:30', '50 мкг', isTaken: _dosesTaken >= 1),
            const SizedBox(width: 8),
            _buildDoseBadge(2, '13:15', '50 мкг', isTaken: _dosesTaken >= 2),
            const SizedBox(width: 8),
            _buildDoseBadge(3, '19:00', '50 мкг', isTaken: _dosesTaken >= 3),
          ],
        ),
        const SizedBox(height: 10),

        // Интерактивная кривая волны усвоения йода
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
                    painter: _IodineWavePainter(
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
      decoration: BoxDecoration(
        color: isTaken
            ? const Color(0xFF0284C7).withValues(alpha: 0.22)
            : Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isTaken
              ? const Color(0xFF38BDF8).withValues(alpha: 0.6)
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
            color: isTaken ? const Color(0xFF38BDF8) : Colors.white38,
          ),
          const SizedBox(width: 4),
          Text(
            '$time • $label',
            style: TextStyle(
              fontSize: 10.5,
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
        // Левая колонка (flex: 3): Блок 1 (Календарь доз) и Блок 3 (Насыщение организма)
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
                  percent: _bodySaturation,
                  pulse: _ambient,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        // Правая колонка (flex: 2): Блок 2 (Картридж) и Блок 4 (Серия дней без пропусков)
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
// БЛОК 1: КАЛЕНДАРЬ ПРИЕМА ДОЗ ЙОДА
// =============================================================================
class _CalendarBlock extends StatelessWidget {
  const _CalendarBlock({
    required this.weekData,
    required this.selectedIdx,
    required this.onSelectDay,
    required this.pulse,
  });

  final List<({String dayName, int date, int doses, int maxDoses, int iodine, bool hasDot, int saturation, int cart, int streak})> weekData;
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
          Color(0xFF032238),
          Color(0xFF021626),
          Color(0xFF010C16),
        ],
      ),
      borderColor: const Color(0xFF38BDF8).withValues(alpha: 0.3),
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
                      color: Color(0xFFBAE6FD),
                    ),
                    SizedBox(width: 5),
                    Text(
                      'Календарь доз йода',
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
                      color: Color(0xFFBAE6FD),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0284C7).withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color(0xFF38BDF8).withValues(alpha: 0.35),
                    ),
                  ),
                  child: Text(
                    '$takenCount/${weekData.length} дней ↗',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFBAE6FD),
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
                      color: Color(0xFF38BDF8),
                      boxShadow: [
                        BoxShadow(color: Color(0xFF38BDF8), blurRadius: 4),
                      ],
                    ),
                  ),
                  const SizedBox(width: 5),
                  const Text(
                    'Точка — норма 150 мкг принята',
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
                    color: const Color(0xFF0284C7).withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFF38BDF8).withValues(alpha: 0.4),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.assessment_outlined, size: 10, color: Color(0xFFBAE6FD)),
                      SizedBox(width: 3),
                      Text(
                        'Отчет дня ↗',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFBAE6FD),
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

  Widget _buildDayColumn(BuildContext context, int idx, ({String dayName, int date, int doses, int maxDoses, int iodine, bool hasDot, int saturation, int cart, int streak}) data) {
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
              ? const Color(0xFF0284C7).withValues(alpha: 0.28)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF38BDF8).withValues(alpha: 0.6)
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
            // ТОЧКА ПРИЕМА ЙОДА
            if (data.hasDot)
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF38BDF8),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0xFF38BDF8),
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
// БЛОК 2: КАРТРИДЖ / ДОЗАТОР ЙОДА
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
            Color(0xFF032238),
            Color(0xFF021626),
            Color(0xFF010C16),
          ],
        ),
        borderColor: const Color(0xFF38BDF8).withValues(alpha: isTapped ? 0.65 : 0.25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.medication_liquid_rounded,
                  size: 13,
                  color: Color(0xFF38BDF8),
                ),
                SizedBox(width: 4),
                Text(
                  'Картридж йода',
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
                              color: Color(0xFF38BDF8),
                              fontFamily: AppFonts.ui,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${(percent * 1.5).round()} / 150 доз',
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
                // Визуальный футуристический картридж с лазурно-синим наполнением
                AnimatedBuilder(
                  animation: pulse,
                  builder: (context, _) => TweenAnimationBuilder<double>(
                    tween: Tween<double>(end: percent / 100.0),
                    duration: const Duration(milliseconds: 380),
                    builder: (context, val, _) => _FuturisticIodineVial(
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

class _FuturisticIodineVial extends StatelessWidget {
  final double percent;
  final double wavePhase;
  final bool isPressed;

  const _FuturisticIodineVial({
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
        color: const Color(0xFF02131F),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF38BDF8).withValues(alpha: 0.5),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0EA5E9).withValues(alpha: 0.3),
            blurRadius: 10,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            // Заливка неоново-синей жидкостью
            FractionallySizedBox(
              heightFactor: percent.clamp(0.05, 1.0),
              widthFactor: 1.0,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFFBAE6FD),
                      Color(0xFF38BDF8),
                      Color(0xFF0284C7),
                      Color(0xFF075985),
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
// БЛОК 3: НАСЫЩЕНИЕ ОРГАНИЗМА ЙОДОМ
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
          Color(0xFF032238),
          Color(0xFF021626),
          Color(0xFF010C16),
        ],
      ),
      borderColor: const Color(0xFF38BDF8).withValues(alpha: 0.28),
      child: Row(
        children: [
          // Круговой радиальный индикатор насыщения
          SizedBox(
            width: 80,
            height: 80,
            child: AnimatedBuilder(
              animation: pulse,
              builder: (context, _) => CustomPaint(
                painter: _RadialIodineSaturationPainter(
                  progress: percent / 100.0,
                  pulse: pulse.value,
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _AnimatedInt(
                        value: percent,
                        builder: (context, value) => Text(
                          '$value%',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            fontFamily: AppFonts.ui,
                          ),
                        ),
                      ),
                      const Text(
                        'баланс',
                        style: TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFFBAE6FD),
                          fontFamily: AppFonts.ui,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.shield_outlined,
                      size: 13,
                      color: Color(0xFF38BDF8),
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Насыщение йодом',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        fontFamily: AppFonts.ui,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Оптимальный уровень',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFBAE6FD),
                    fontFamily: AppFonts.ui,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Щитовидная железа получает стабильную дозировку 150 мкг/день',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.white.withValues(alpha: 0.65),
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
}

// =============================================================================
// БЛОК 4: СЕРИЯ ДНЕЙ БЕЗ ПРОПУСКОВ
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
          radius: 1.2,
          colors: [
            Color(0xFF032238),
            Color(0xFF021626),
            Color(0xFF010C16),
          ],
        ),
        borderColor: const Color(0xFF38BDF8).withValues(alpha: flash ? 0.7 : 0.25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.local_fire_department_rounded,
                  size: 13,
                  color: Color(0xFF38BDF8),
                ),
                SizedBox(width: 4),
                Text(
                  'Серия дней',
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
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                _AnimatedInt(
                  value: days,
                  builder: (context, value) => Text(
                    '$value',
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1,
                      fontFamily: AppFonts.ui,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                const Text(
                  'дней подряд',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFBAE6FD),
                    fontFamily: AppFonts.ui,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            // Прогресс-бар текущего цикла
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: (days / 30).clamp(0.0, 1.0),
                minHeight: 5,
                backgroundColor: Colors.white10,
                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF38BDF8)),
              ),
            ),
            const Spacer(),
            const Row(
              children: [
                Icon(Icons.check_circle_outline_rounded, size: 10, color: Color(0xFFBAE6FD)),
                SizedBox(width: 4),
                Text(
                  'Идеальный баланс',
                  style: TextStyle(
                    fontSize: 9.5,
                    color: Colors.white54,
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

class _RadialIodineSaturationPainter extends CustomPainter {
  final double progress;
  final double pulse;

  _RadialIodineSaturationPainter({required this.progress, required this.pulse});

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
          Color(0xFF0284C7),
          Color(0xFF0EA5E9),
          Color(0xFF38BDF8),
          Color(0xFFBAE6FD),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 1.5 + pulse * 1.8);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweep,
      false,
      glowPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RadialIodineSaturationPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.pulse != pulse;
}

// Интерактивная гармоническая волна усвоения йода
class _IodineWavePainter extends CustomPainter {
  final double marker;
  final double scanner;
  final double bob;
  final int dosesTaken;

  _IodineWavePainter({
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

    // Гармоническая волна усвоения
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
          const Color(0xFF0284C7).withValues(alpha: 0.5),
          Colors.white,
          const Color(0xFF38BDF8).withValues(alpha: 0.6),
        ],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawPath(wave, wavePaint);

    final metrics = wave.computeMetrics().first;

    // Отметки 3 доз йода вдоль кривой волны (20%, 50%, 75%)
    final doseOffsets = [0.20, 0.50, 0.75];
    for (int i = 0; i < doseOffsets.length; i++) {
      final isCompleted = i < dosesTaken;
      final dp = metrics.getTangentForOffset(doseOffsets[i] * metrics.length)?.position;
      if (dp != null) {
        if (isCompleted) {
          final auraPaint = Paint()
            ..color = const Color(0xFF38BDF8).withValues(alpha: 0.4)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
          canvas.drawCircle(dp, 7, auraPaint);
        }
        final dotPaint = Paint()
          ..color = isCompleted ? const Color(0xFF38BDF8) : Colors.white24;
        canvas.drawCircle(dp, isCompleted ? 3.5 : 2.5, dotPaint);

        // Вертикальная черта к базовой оси
        final pinPaint = Paint()
          ..color = isCompleted ? const Color(0xFF38BDF8).withValues(alpha: 0.3) : Colors.white10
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
        ..color = const Color(0xFF38BDF8).withValues(alpha: 0.5 + (0.5 + 0.5 * bob) * 0.4)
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
        ..color = const Color(0xFFBAE6FD).withValues(alpha: 0.6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawCircle(sc, 6, glow);
      canvas.drawCircle(sc, 2.5, markerPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _IodineWavePainter oldDelegate) =>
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
