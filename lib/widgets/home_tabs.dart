import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/news_article.dart';
import '../models/iodine_day_data.dart';
import '../theme/app_theme.dart';
import '../widgets/weather_mini_card.dart';
import '../widgets/news_mini_card.dart';
import '../screens/news_detail_screen.dart';
import '../screens/calendar_screen.dart';
import '../screens/day_report_screen.dart';

// =============================================================================
// ВКЛАДКА 1: ДАШБОРД ЙОДА (ПОД СИНЕЙ КАРТОЧКОЙ)
// =============================================================================
class HomeIodineTab extends StatefulWidget {
  const HomeIodineTab({
    super.key,
    required this.onOpenFull,
    required this.pulse,
  });

  final VoidCallback onOpenFull;
  final Animation<double> pulse;

  @override
  State<HomeIodineTab> createState() => _HomeIodineTabState();
}

class _HomeIodineTabState extends State<HomeIodineTab> {
  int _dayIdx = 4; // Пт
  int _iodineTaken = 150;
  int _dosesTaken = 3;
  int _bodySaturation = 98;
  int _cartridgePercent = 82;
  int _streakDays = 14;
  double _markerProgress = 0.65;
  bool _cartridgeTap = false;
  bool _streakFlash = false;

  static const _weekData = [
    (dayName: 'ПН', date: 10, doses: 3, maxDoses: 3, iodine: 150, hasDot: true, saturation: 96, cart: 92, streak: 10),
    (dayName: 'ВТ', date: 11, doses: 3, maxDoses: 3, iodine: 150, hasDot: true, saturation: 97, cart: 89, streak: 11),
    (dayName: 'СР', date: 12, doses: 3, maxDoses: 3, iodine: 150, hasDot: true, saturation: 98, cart: 87, streak: 12),
    (dayName: 'ЧТ', date: 13, doses: 0, maxDoses: 3, iodine: 0, hasDot: false, saturation: 74, cart: 87, streak: 0),
    (dayName: 'ПТ', date: 14, doses: 3, maxDoses: 3, iodine: 150, hasDot: true, saturation: 98, cart: 82, streak: 14),
    (dayName: 'СБ', date: 15, doses: 3, maxDoses: 3, iodine: 150, hasDot: true, saturation: 99, cart: 79, streak: 15),
    (dayName: 'ВС', date: 16, doses: 3, maxDoses: 3, iodine: 150, hasDot: true, saturation: 98, cart: 76, streak: 16),
  ];

  void _selectDay(int idx) {
    if (idx == _dayIdx) return;
    final item = _weekData[idx];
    setState(() {
      _dayIdx = idx;
      _iodineTaken = item.iodine;
      _dosesTaken = item.doses;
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
    final isGood = _iodineTaken >= 150;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Статусный баннер трекера йода
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            gradient: const RadialGradient(
              center: Alignment(-0.6, -0.5),
              radius: 1.4,
              colors: [
                Color(0xFF0F3A22),
                Color(0xFF082214),
                Color(0xFF030D08),
              ],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: const Color(0xFF10B981).withValues(alpha: 0.38),
              width: 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.22),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFF10B981),
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'НОРМА ЙОДА ВЫПОЛНЕНА',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.7,
                        color: Color(0xFFA7F3D0),
                        fontFamily: AppFonts.ui,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '150 мкг принято • Баланс 98%',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: Colors.white70,
                        fontFamily: AppFonts.ui,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF059669).withValues(alpha: 0.28),
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(
                    color: const Color(0xFF10B981).withValues(alpha: 0.4),
                    width: 0.8,
                  ),
                ),
                child: const Text(
                  '100%',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFA7F3D0),
                    fontFamily: AppFonts.ui,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // 2. Ряд 3 доз йода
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

        // 3. Интерактивная кривая усвоения йода
        LayoutBuilder(
          builder: (context, c) {
            final w = c.maxWidth;
            return GestureDetector(
              onHorizontalDragStart: (d) => _onWaveDrag(d.localPosition.dx / w),
              onHorizontalDragUpdate: (d) => _onWaveDrag(d.localPosition.dx / w),
              child: SizedBox(
                height: 50,
                child: AnimatedBuilder(
                  animation: widget.pulse,
                  builder: (context, _) => CustomPaint(
                    size: Size(w, 50),
                    painter: _EmbeddedIodineWavePainter(
                      marker: _markerProgress,
                      scanner: widget.pulse.value,
                      bob: math.sin(widget.pulse.value * 2 * math.pi),
                      dosesTaken: _dosesTaken,
                    ),
                  ),
                ),
              ),
            );
          },
        ),

        const SizedBox(height: 14),

        // 4. Сетка 4 блоков (Календарь, Картридж, Насыщение, Серия)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Левая колонка (flex: 3): Календарь + Насыщение
            Expanded(
              flex: 3,
              child: Column(
                children: [
                  _buildCalendarBlock(context),
                  const SizedBox(height: 10),
                  _buildSaturationBlock(),
                ],
              ),
            ),
            const SizedBox(width: 10),
            // Правая колонка (flex: 2): Картридж + Серия
            Expanded(
              flex: 2,
              child: Column(
                children: [
                  _buildCartridgeBlock(),
                  const SizedBox(height: 10),
                  _buildStreakBlock(),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDoseBadge(int num, String time, String label, {required bool isTaken}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isTaken
            ? const Color(0xFF059669).withValues(alpha: 0.22)
            : Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isTaken
              ? const Color(0xFF10B981).withValues(alpha: 0.6)
              : Colors.white12,
          width: 1.0,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isTaken ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
            size: 11,
            color: isTaken ? const Color(0xFF10B981) : Colors.white38,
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

  Widget _buildCalendarBlock(BuildContext context) {
    final takenCount = _weekData.where((d) => d.hasDot).length;
    return _TabGlassShell(
      height: 138,
      background: const RadialGradient(
        center: Alignment(-0.6, -0.6),
        radius: 1.35,
        colors: [Color(0xFF0F3A22), Color(0xFF082214), Color(0xFF030D08)],
      ),
      borderColor: const Color(0xFF10B981).withValues(alpha: 0.38),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const CalendarScreen())),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.calendar_today_rounded, size: 12, color: Color(0xFFA7F3D0)),
                    SizedBox(width: 5),
                    Text(
                      'Календарь приема',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white, fontFamily: AppFonts.ui),
                    ),
                    SizedBox(width: 3),
                    Icon(Icons.arrow_forward_ios_rounded, size: 8, color: Color(0xFFA7F3D0)),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF059669).withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.35)),
                  ),
                  child: Text(
                    '$takenCount/${_weekData.length} дн',
                    style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: Color(0xFFA7F3D0), fontFamily: AppFonts.ui),
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (int i = 0; i < _weekData.length; i++)
                _buildDayItem(i, _weekData[i]),
            ],
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Курс в норме', style: TextStyle(fontSize: 9.5, color: Colors.white60, fontFamily: AppFonts.ui)),
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (c) => DayReportScreen(dayData: IodineDayData.getDay(_weekData[_dayIdx].date))),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF059669).withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.4)),
                  ),
                  child: const Text('Отчет ↗', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: Color(0xFFA7F3D0), fontFamily: AppFonts.ui)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDayItem(int idx, ({String dayName, int date, int doses, int maxDoses, int iodine, bool hasDot, int saturation, int cart, int streak}) data) {
    final isSelected = idx == _dayIdx;
    return GestureDetector(
      onTap: () => _selectDay(idx),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF059669).withValues(alpha: 0.28) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isSelected ? const Color(0xFF10B981).withValues(alpha: 0.6) : Colors.transparent, width: 1),
        ),
        child: Column(
          children: [
            Text(data.dayName, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: isSelected ? Colors.white : Colors.white38, fontFamily: AppFonts.ui)),
            const SizedBox(height: 2),
            Text('${data.date}', style: TextStyle(fontSize: 12, fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500, color: isSelected ? Colors.white : Colors.white70, fontFamily: AppFonts.ui)),
            const SizedBox(height: 3),
            if (data.hasDot)
              Container(
                width: 5,
                height: 5,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF10B981),
                  boxShadow: [BoxShadow(color: Color(0xFF10B981), blurRadius: 5)],
                ),
              )
            else
              Container(width: 3, height: 1.5, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(1))),
          ],
        ),
      ),
    );
  }

  Widget _buildCartridgeBlock() {
    return GestureDetector(
      onTap: () {
        setState(() => _cartridgeTap = true);
        Future.delayed(const Duration(milliseconds: 260), () {
          if (mounted) setState(() => _cartridgeTap = false);
        });
      },
      child: _TabGlassShell(
        height: 138,
        background: const RadialGradient(
          center: Alignment(-0.5, -0.4),
          radius: 1.35,
          colors: [Color(0xFF0F3A22), Color(0xFF082214), Color(0xFF030D08)],
        ),
        borderColor: const Color(0xFF10B981).withValues(alpha: _cartridgeTap ? 0.65 : 0.35),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.medication_liquid_rounded, size: 12, color: Color(0xFF10B981)),
                SizedBox(width: 4),
                Text('Картридж', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white, fontFamily: AppFonts.ui)),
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
                          Text('$_cartridgePercent', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: Colors.white, height: 1, fontFamily: AppFonts.dots)),
                          const SizedBox(width: 2),
                          const Text('%', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF10B981), fontFamily: AppFonts.ui)),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text('${(_cartridgePercent * 1.5).round()}/150 доз', style: const TextStyle(fontSize: 9.5, color: Colors.white60, fontFamily: AppFonts.ui)),
                    ],
                  ),
                ),
                _EmbeddedVial(percent: _cartridgePercent / 100.0, isPressed: _cartridgeTap, color: const Color(0xFF10B981)),
              ],
            ),
            const Spacer(),
            const Text('Флакон активен', style: TextStyle(fontSize: 8.5, color: Colors.white38, fontFamily: AppFonts.ui)),
          ],
        ),
      ),
    );
  }

  Widget _buildSaturationBlock() {
    return _TabGlassShell(
      height: 118,
      background: const RadialGradient(
        center: Alignment(-0.6, -0.4),
        radius: 1.3,
        colors: [Color(0xFF0F3A22), Color(0xFF082214), Color(0xFF030D08)],
      ),
      borderColor: const Color(0xFF10B981).withValues(alpha: 0.35),
      child: Row(
        children: [
          SizedBox(
            width: 68,
            height: 68,
            child: AnimatedBuilder(
              animation: widget.pulse,
              builder: (context, _) => CustomPaint(
                painter: _EmbeddedRadialPainter(progress: _bodySaturation / 100.0, pulse: widget.pulse.value, color: const Color(0xFF10B981)),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('$_bodySaturation%', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: AppFonts.dots)),
                      const Text('баланс', style: TextStyle(fontSize: 7.5, color: Color(0xFFA7F3D0), fontFamily: AppFonts.ui)),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Icon(Icons.shield_outlined, size: 12, color: Color(0xFF10B981)),
                    SizedBox(width: 4),
                    Text('Насыщение', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white, fontFamily: AppFonts.ui)),
                  ],
                ),
                SizedBox(height: 3),
                Text('Оптимальный уровень', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Color(0xFFA7F3D0), fontFamily: AppFonts.ui)),
                SizedBox(height: 1),
                Text('Баланс в норме', style: TextStyle(fontSize: 9.5, color: Colors.white60, fontFamily: AppFonts.ui)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStreakBlock() {
    return GestureDetector(
      onTap: () {
        setState(() => _streakFlash = true);
        Future.delayed(const Duration(milliseconds: 320), () {
          if (mounted) setState(() => _streakFlash = false);
        });
      },
      child: _TabGlassShell(
        height: 118,
        background: const RadialGradient(
          center: Alignment(-0.5, -0.4),
          radius: 1.3,
          colors: [Color(0xFF0F3A22), Color(0xFF082214), Color(0xFF030D08)],
        ),
        borderColor: const Color(0xFF10B981).withValues(alpha: _streakFlash ? 0.7 : 0.35),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.local_fire_department_rounded, size: 12, color: Color(0xFF10B981)),
                SizedBox(width: 4),
                Text('Серия', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white, fontFamily: AppFonts.ui)),
              ],
            ),
            const Spacer(),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text('$_streakDays', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white, height: 1, fontFamily: AppFonts.dots)),
                const SizedBox(width: 3),
                const Text('дней', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: Color(0xFFA7F3D0), fontFamily: AppFonts.ui)),
              ],
            ),
            const SizedBox(height: 5),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: (_streakDays / 30).clamp(0.0, 1.0),
                minHeight: 4,
                backgroundColor: Colors.white12,
                valueColor: const AlwaysStoppedAnimation(Color(0xFF10B981)),
              ),
            ),
            const Spacer(),
            const Text('Без пропусков', style: TextStyle(fontSize: 8.5, color: Colors.white54, fontFamily: AppFonts.ui)),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// ВКЛАДКА 2: ДАШБОРД ПОГОДЫ И МИКРОКЛИМАТА (СПЕЦИАЛИЗИРОВАННЫЕ ВИДЖЕТЫ)
// =============================================================================
class HomeWeatherTab extends StatefulWidget {
  const HomeWeatherTab({
    super.key,
    required this.onOpenFull,
    required this.pulse,
  });

  final VoidCallback onOpenFull;
  final Animation<double> pulse;

  @override
  State<HomeWeatherTab> createState() => _HomeWeatherTabState();
}

class _HomeWeatherTabState extends State<HomeWeatherTab> {
  int _selectedHourIdx = 0;

  static const _hourlyData = [
    (time: 'Сейчас', temp: 24, icon: Icons.wb_sunny_rounded, pop: 0, humidity: 48),
    (time: '15:00', temp: 25, icon: Icons.wb_sunny_rounded, pop: 0, humidity: 46),
    (time: '16:00', temp: 24, icon: Icons.wb_cloudy_rounded, pop: 5, humidity: 49),
    (time: '17:00', temp: 23, icon: Icons.wb_cloudy_rounded, pop: 15, humidity: 52),
    (time: '18:00', temp: 21, icon: Icons.grain_rounded, pop: 40, humidity: 62),
    (time: '19:00', temp: 19, icon: Icons.grain_rounded, pop: 65, humidity: 71),
    (time: '20:00', temp: 18, icon: Icons.wb_twilight_rounded, pop: 20, humidity: 68),
    (time: '21:00', temp: 17, icon: Icons.nightlight_round, pop: 0, humidity: 65),
    (time: '22:00', temp: 16, icon: Icons.nightlight_round, pop: 0, humidity: 64),
    (time: '00:00', temp: 14, icon: Icons.nightlight_round, pop: 0, humidity: 67),
  ];

  static const _weekData = [
    (day: 'ПН', date: '10', min: 14, max: 22, icon: Icons.wb_sunny_rounded, isToday: false, pop: 0),
    (day: 'ВТ', date: '11', min: 15, max: 24, icon: Icons.wb_sunny_rounded, isToday: false, pop: 0),
    (day: 'СР', date: '12', min: 16, max: 23, icon: Icons.wb_cloudy_rounded, isToday: false, pop: 10),
    (day: 'ЧТ', date: '13', min: 12, max: 18, icon: Icons.grain_rounded, isToday: false, pop: 65),
    (day: 'ПТ', date: '14', min: 15, max: 25, icon: Icons.wb_sunny_rounded, isToday: true, pop: 0),
    (day: 'СБ', date: '15', min: 16, max: 26, icon: Icons.wb_sunny_rounded, isToday: false, pop: 0),
    (day: 'ВС', date: '16', min: 14, max: 21, icon: Icons.wb_cloudy_rounded, isToday: false, pop: 20),
  ];

  @override
  Widget build(BuildContext context) {
    final cur = _hourlyData[_selectedHourIdx];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Быстрый статус-бар микроклимата
        _buildQuickAtmosphereBanner(cur),

        const SizedBox(height: 12),

        // 2. Горизонтальный почасовой таймлайн (24-часовой прогноз)
        _buildHourlyTimeline(),

        const SizedBox(height: 12),

        // 3. Сетка 2x2: Датчики и микроклимат в апертурных градиентах
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildAqiAirQualityCard()),
            const SizedBox(width: 10),
            Expanded(child: _buildUvIndexCard()),
          ],
        ),

        const SizedBox(height: 10),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildWindCompassCard()),
            const SizedBox(width: 10),
            Expanded(child: _buildBarometerCard()),
          ],
        ),
      ],
    );
  }

  // --- 1. Быстрый статус-бар ---
  Widget _buildQuickAtmosphereBanner(({int humidity, IconData icon, int pop, int temp, String time}) cur) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        gradient: const RadialGradient(
          center: Alignment(-0.6, -0.5),
          radius: 1.4,
          colors: [Color(0xFF1E3A8A), Color(0xFF172554), Color(0xFF0F172A)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFF3B82F6).withValues(alpha: 0.38),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFF3B82F6).withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: Icon(
              cur.icon,
              color: const Color(0xFF93C5FD),
              size: 20,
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
                      'АСТАНА • ЯСНО',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.7,
                        color: Color(0xFFDBEAFE),
                        fontFamily: AppFonts.ui,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'AQI 22 • Чистый',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF6EE7B7),
                          fontFamily: AppFonts.ui,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '+${cur.temp}°C • До заката 5 ч 47 мин • Осадки: ${cur.pop}%',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.75),
                    fontFamily: AppFonts.ui,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF3B82F6).withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: const Color(0xFF3B82F6).withValues(alpha: 0.4),
              ),
            ),
            child: const Text(
              'УФ 3',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFFBFDBFE),
                fontFamily: AppFonts.ui,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- 2. Почасовой горизонтальный таймлайн ---
  Widget _buildHourlyTimeline() {
    return _TabGlassShell(
      height: 128,
      background: const RadialGradient(
        center: Alignment(-0.6, -0.6),
        radius: 1.4,
        colors: [Color(0xFF0E2046), Color(0xFF081229), Color(0xFF030712)],
      ),
      borderColor: const Color(0xFF3B82F6).withValues(alpha: 0.28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.schedule_rounded, size: 12, color: Color(0xFF93C5FD)),
                  SizedBox(width: 5),
                  Text(
                    'Почасовой прогноз (24 ч)',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      fontFamily: AppFonts.ui,
                    ),
                  ),
                ],
              ),
              Text(
                'Астана ↗',
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFDBEAFE).withValues(alpha: 0.7),
                  fontFamily: AppFonts.ui,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  for (int i = 0; i < _hourlyData.length; i++) ...[
                    GestureDetector(
                      onTap: () => setState(() => _selectedHourIdx = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 58,
                        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                        decoration: BoxDecoration(
                          color: i == _selectedHourIdx
                              ? const Color(0xFF2563EB).withValues(alpha: 0.3)
                              : Colors.white.withValues(alpha: 0.03),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: i == _selectedHourIdx
                                ? const Color(0xFF3B82F6).withValues(alpha: 0.8)
                                : Colors.white10,
                            width: 1.1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Text(
                              _hourlyData[i].time,
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: i == _selectedHourIdx ? FontWeight.w700 : FontWeight.w500,
                                color: i == _selectedHourIdx ? Colors.white : Colors.white54,
                                fontFamily: AppFonts.ui,
                              ),
                            ),
                            Icon(
                              _hourlyData[i].icon,
                              size: 16,
                              color: i == _selectedHourIdx ? const Color(0xFFDBEAFE) : Colors.white70,
                            ),
                            if (_hourlyData[i].pop > 0)
                              Text(
                                '${_hourlyData[i].pop}%',
                                style: const TextStyle(
                                  fontSize: 8,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF38BDF8),
                                  fontFamily: AppFonts.ui,
                                ),
                              )
                            else
                              const SizedBox(height: 10),
                            Text(
                              '+${_hourlyData[i].temp}°',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: i == _selectedHourIdx ? Colors.white : Colors.white70,
                                fontFamily: AppFonts.dots,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (i < _hourlyData.length - 1) const SizedBox(width: 7),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- 3. Траектория солнца и золотой час ---
  Widget _buildSunCycleCard() {
    return _TabGlassShell(
      height: 130,
      background: const RadialGradient(
        center: Alignment(0.0, -0.7),
        radius: 1.4,
        colors: [Color(0xFF102550), Color(0xFF09152E), Color(0xFF030712)],
      ),
      borderColor: const Color(0xFF3B82F6).withValues(alpha: 0.28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.wb_sunny_outlined, size: 12, color: Color(0xFF60A5FA)),
                  SizedBox(width: 5),
                  Text(
                    'Солнечный цикл & Освещенность',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      fontFamily: AppFonts.ui,
                    ),
                  ),
                ],
              ),
              Text(
                'Световой день: 14 ч 34 мин',
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFFBFDBFE),
                  fontFamily: AppFonts.ui,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Expanded(
            child: AnimatedBuilder(
              animation: widget.pulse,
              builder: (context, _) => CustomPaint(
                painter: _SunTrajectoryPainter(
                  sunProgress: 0.62,
                  pulse: widget.pulse.value,
                ),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSunMiniChip(Icons.wb_twilight_rounded, 'Золотой час', '19:40 - 20:20', const Color(0xFF60A5FA)),
              _buildSunMiniChip(Icons.nights_stay_rounded, 'Сумерки', '20:55', const Color(0xFFA855F7)),
              _buildSunMiniChip(Icons.dark_mode_rounded, 'Луна', '74% 🌔', const Color(0xFF38BDF8)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSunMiniChip(IconData icon, String label, String value, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 10, color: color),
        const SizedBox(width: 3),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 7.5, color: Colors.white38, fontFamily: AppFonts.ui)),
            Text(value, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: color, fontFamily: AppFonts.ui)),
          ],
        ),
      ],
    );
  }

  // --- 4A. Качество воздуха AQI ---
  Widget _buildAqiAirQualityCard() {
    return _TabGlassShell(
      height: 126,
      background: const RadialGradient(
        center: Alignment(-0.6, -0.4),
        radius: 1.35,
        colors: [Color(0xFF132A5E), Color(0xFF0C193C), Color(0xFF060B18)],
      ),
      borderColor: const Color(0xFF3B82F6).withValues(alpha: 0.38),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.air_rounded, size: 12, color: Color(0xFF10B981)),
                  SizedBox(width: 4),
                  Text('Воздух & AQI', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: AppFonts.ui)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text('Чистый', style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w700, color: Color(0xFF6EE7B7), fontFamily: AppFonts.ui)),
              ),
            ],
          ),
          const Spacer(),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              const Text(
                '22',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  fontFamily: AppFonts.dots,
                  height: 1,
                ),
              ),
              const SizedBox(width: 4),
              const Text('AQI', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF34D399), fontFamily: AppFonts.ui)),
            ],
          ),
          const Spacer(),
          const Text('PM2.5: 5.8 • Отлично', style: TextStyle(fontSize: 9.5, color: Colors.white60, fontFamily: AppFonts.ui)),
        ],
      ),
    );
  }

  // --- 4B. УФ-индекс ---
  Widget _buildUvIndexCard() {
    return _TabGlassShell(
      height: 126,
      background: const RadialGradient(
        center: Alignment(0.6, -0.4),
        radius: 1.35,
        colors: [Color(0xFF132A5E), Color(0xFF0C193C), Color(0xFF060B18)],
      ),
      borderColor: const Color(0xFF3B82F6).withValues(alpha: 0.38),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.wb_sunny_rounded, size: 12, color: Color(0xFF60A5FA)),
                  SizedBox(width: 4),
                  Text('УФ-Индекс', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: AppFonts.ui)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                decoration: BoxDecoration(
                  color: const Color(0xFF2563EB).withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text('Низкий', style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w700, color: Color(0xFF93C5FD), fontFamily: AppFonts.ui)),
              ),
            ],
          ),
          const Spacer(),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              const Text(
                '3',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  fontFamily: AppFonts.dots,
                  height: 1,
                ),
              ),
              const SizedBox(width: 4),
              const Text('УФ', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF93C5FD), fontFamily: AppFonts.ui)),
            ],
          ),
          const Spacer(),
          const Text('Защита не требуется', style: TextStyle(fontSize: 9.5, color: Colors.white60, fontFamily: AppFonts.ui)),
        ],
      ),
    );
  }

  // --- 4C. Роза ветров и компас ---
  Widget _buildWindCompassCard() {
    return _TabGlassShell(
      height: 126,
      background: const RadialGradient(
        center: Alignment(-0.5, -0.4),
        radius: 1.35,
        colors: [Color(0xFF132A5E), Color(0xFF0C193C), Color(0xFF060B18)],
      ),
      borderColor: const Color(0xFF3B82F6).withValues(alpha: 0.38),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.explore_rounded, size: 12, color: Color(0xFF60A5FA)),
                  SizedBox(width: 4),
                  Text('Ветер', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: AppFonts.ui)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                decoration: BoxDecoration(
                  color: const Color(0xFF38BDF8).withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text('СВ бриз', style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w700, color: Color(0xFF93C5FD), fontFamily: AppFonts.ui)),
              ),
            ],
          ),
          const Spacer(),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              const Text(
                '07',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  fontFamily: AppFonts.dots,
                  height: 1,
                ),
              ),
              const SizedBox(width: 4),
              const Text('км/ч', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFFDBEAFE), fontFamily: AppFonts.ui)),
            ],
          ),
          const Spacer(),
          const Text('Порывы до 4 м/с', style: TextStyle(fontSize: 9.5, color: Colors.white60, fontFamily: AppFonts.ui)),
        ],
      ),
    );
  }

  // --- 4D. Барометр и влажность ---
  Widget _buildBarometerCard() {
    return _TabGlassShell(
      height: 126,
      background: const RadialGradient(
        center: Alignment(0.5, -0.4),
        radius: 1.35,
        colors: [Color(0xFF132A5E), Color(0xFF0C193C), Color(0xFF060B18)],
      ),
      borderColor: const Color(0xFF3B82F6).withValues(alpha: 0.38),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.water_drop_rounded, size: 12, color: Color(0xFF38BDF8)),
                  SizedBox(width: 4),
                  Text('Влажность', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: AppFonts.ui)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                decoration: BoxDecoration(
                  color: const Color(0xFF38BDF8).withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text('Норма', style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w700, color: Color(0xFF93C5FD), fontFamily: AppFonts.ui)),
              ),
            ],
          ),
          const Spacer(),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              const Text(
                '48',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  fontFamily: AppFonts.dots,
                  height: 1,
                ),
              ),
              const SizedBox(width: 2),
              const Text('%', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF60A5FA), fontFamily: AppFonts.ui)),
            ],
          ),
          const Spacer(),
          const Text('Давление: 1014 гПа', style: TextStyle(fontSize: 9.5, color: Colors.white60, fontFamily: AppFonts.ui)),
        ],
      ),
    );
  }

  // --- 5. 7-дневный прогноз с графическими капсулами ---
  Widget _buildWeekCapsuleForecast() {
    return _TabGlassShell(
      height: 232,
      background: const RadialGradient(
        center: Alignment(-0.6, -0.6),
        radius: 1.3,
        colors: [Color(0xFF102550), Color(0xFF09152E), Color(0xFF030712)],
      ),
      borderColor: const Color(0xFF3B82F6).withValues(alpha: 0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.calendar_month_rounded, size: 12, color: Color(0xFFDBEAFE)),
                  SizedBox(width: 5),
                  Text(
                    'Прогноз на 7 дней (Диапазоны температур)',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      fontFamily: AppFonts.ui,
                    ),
                  ),
                ],
              ),
              Text(
                'Астана ↗',
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF93C5FD),
                  fontFamily: AppFonts.ui,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (final item in _weekData)
                  _buildDayCapsuleRow(item),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayCapsuleRow(({String date, String day, IconData icon, bool isToday, int max, int min, int pop}) d) {
    return Row(
      children: [
        // День и дата
        SizedBox(
          width: 52,
          child: Text(
            '${d.day} ${d.date}',
            style: TextStyle(
              fontSize: 10,
              fontWeight: d.isToday ? FontWeight.w800 : FontWeight.w500,
              color: d.isToday ? const Color(0xFF60A5FA) : Colors.white70,
              fontFamily: AppFonts.ui,
            ),
          ),
        ),
        // Иконка погоды
        Icon(
          d.icon,
          size: 14,
          color: d.isToday ? const Color(0xFFDBEAFE) : Colors.white60,
        ),
        const SizedBox(width: 8),
        // Мин температура
        SizedBox(
          width: 28,
          child: Text(
            '+${d.min}°',
            style: const TextStyle(
              fontSize: 10,
              color: Colors.white38,
              fontWeight: FontWeight.w600,
              fontFamily: AppFonts.ui,
            ),
          ),
        ),
        // Капсула диапазона (мин 10°, макс 30°)
        Expanded(
          child: LayoutBuilder(
            builder: (context, c) {
              return CustomPaint(
                size: Size(c.maxWidth, 8),
                painter: _TempRangeBarPainter(
                  minVal: d.min.toDouble(),
                  maxVal: d.max.toDouble(),
                  overallMin: 10,
                  overallMax: 30,
                  isToday: d.isToday,
                  currentTemp: 24,
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 8),
        // Макс температура
        SizedBox(
          width: 28,
          child: Text(
            '+${d.max}°',
            style: TextStyle(
              fontSize: 10.5,
              color: d.isToday ? Colors.white : Colors.white70,
              fontWeight: FontWeight.w700,
              fontFamily: AppFonts.ui,
            ),
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// PAINTER: Солнечная траектория (SunTrajectoryPainter)
// -----------------------------------------------------------------------------
class _SunTrajectoryPainter extends CustomPainter {
  final double sunProgress; // 0.0 .. 1.0 (0.62 = ~14:30)
  final double pulse;

  _SunTrajectoryPainter({
    required this.sunProgress,
    required this.pulse,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Горизонт
    final horizonPaint = Paint()
      ..color = Colors.white10
      ..strokeWidth = 1.0;
    canvas.drawLine(Offset(8, h - 8), Offset(w - 8, h - 8), horizonPaint);

    // Параболическая траектория солнца
    final arcPath = Path();
    arcPath.moveTo(14, h - 8);
    arcPath.quadraticBezierTo(w * 0.5, -4, w - 14, h - 8);

    // Градиентная дуга в ночных сапфировых/кобальтовых тонах
    final arcPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF93C5FD), Color(0xFF3B82F6), Color(0xFF1D4ED8)],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawPath(arcPath, arcPaint);

    // Точки восхода и заката
    final sunriseDot = Paint()..color = const Color(0xFF93C5FD);
    final sunsetDot = Paint()..color = const Color(0xFF1D4ED8);
    canvas.drawCircle(Offset(14, h - 8), 3.0, sunriseDot);
    canvas.drawCircle(Offset(w - 14, h - 8), 3.0, sunsetDot);

    // Подписи времени на горизонте
    const tp1 = TextSpan(
      text: '05:48 Восход',
      style: TextStyle(fontSize: 7.5, color: Color(0xFFBFDBFE), fontFamily: AppFonts.ui),
    );
    final painter1 = TextPainter(text: tp1, textDirection: TextDirection.ltr)..layout();
    painter1.paint(canvas, Offset(8, h - 22));

    const tp2 = TextSpan(
      text: '20:22 Закат',
      style: TextStyle(fontSize: 7.5, color: Color(0xFF93C5FD), fontFamily: AppFonts.ui),
    );
    final painter2 = TextPainter(text: tp2, textDirection: TextDirection.ltr)..layout();
    painter2.paint(canvas, Offset(w - painter2.width - 8, h - 22));

    // Позиция солнца на дуге (t = sunProgress)
    final metrics = arcPath.computeMetrics().first;
    final sunPos = metrics.getTangentForOffset(sunProgress * metrics.length)?.position;
    if (sunPos != null) {
      // Свечение солнца
      final glowPaint = Paint()
        ..color = const Color(0xFF3B82F6).withValues(alpha: 0.5 + pulse * 0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawCircle(sunPos, 8.0, glowPaint);

      // Тело солнца
      canvas.drawCircle(sunPos, 4.5, Paint()..color = const Color(0xFFDBEAFE));
      canvas.drawCircle(sunPos, 2.5, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant _SunTrajectoryPainter old) => true;
}

// -----------------------------------------------------------------------------
// PAINTER: Компас ветра (WindCompassPainter)
// -----------------------------------------------------------------------------
class _WindCompassPainter extends CustomPainter {
  final double angleRad;

  _WindCompassPainter({required this.angleRad});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 3;

    // Внешний диск
    final discPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, discPaint);

    final borderPaint = Paint()
      ..color = const Color(0xFF3B82F6).withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(center, radius, borderPaint);

    // Риски компаса (Север, Восток, Юг, Запад)
    final tickPaint = Paint()..color = Colors.white24..strokeWidth = 1.2;
    canvas.drawLine(Offset(center.dx, center.dy - radius + 2), Offset(center.dx, center.dy - radius + 5), tickPaint);
    canvas.drawLine(Offset(center.dx, center.dy + radius - 5), Offset(center.dx, center.dy + radius - 2), tickPaint);
    canvas.drawLine(Offset(center.dx - radius + 2, center.dy), Offset(center.dx - radius + 5, center.dy), tickPaint);
    canvas.drawLine(Offset(center.dx + radius - 5, center.dy), Offset(center.dx + radius - 2, center.dy), tickPaint);

    // Стрелка компаса направленная по angleRad
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angleRad);

    // Сапфирово-синяя стрелка (Север / направление ветра)
    final needlePath = Path();
    needlePath.moveTo(0, -radius + 4);
    needlePath.lineTo(4, 3);
    needlePath.lineTo(0, 0);
    needlePath.close();

    canvas.drawPath(needlePath, Paint()..color = const Color(0xFF3B82F6));

    // Белая обратная стрелка
    final tailPath = Path();
    tailPath.moveTo(0, radius - 4);
    tailPath.lineTo(-4, -3);
    tailPath.lineTo(0, 0);
    tailPath.close();

    canvas.drawPath(tailPath, Paint()..color = Colors.white38);

    // Центральная точка
    canvas.drawCircle(Offset.zero, 2.5, Paint()..color = Colors.white);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _WindCompassPainter old) => old.angleRad != angleRad;
}

// -----------------------------------------------------------------------------
// PAINTER: Капсула диапазона температур (TempRangeBarPainter)
// -----------------------------------------------------------------------------
class _TempRangeBarPainter extends CustomPainter {
  final double minVal;
  final double maxVal;
  final double overallMin;
  final double overallMax;
  final bool isToday;
  final double currentTemp;

  _TempRangeBarPainter({
    required this.minVal,
    required this.maxVal,
    required this.overallMin,
    required this.overallMax,
    required this.isToday,
    required this.currentTemp,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Фоновая подложка капсулы
    final bgRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, (h - 4) / 2, w, 4),
      const Radius.circular(2),
    );
    canvas.drawRRect(bgRRect, Paint()..color = Colors.white10);

    // Активная полоса диапазона
    final range = overallMax - overallMin;
    final leftX = ((minVal - overallMin) / range * w).clamp(0.0, w);
    final rightX = ((maxVal - overallMin) / range * w).clamp(0.0, w);

    if (rightX > leftX) {
      final activeRRect = RRect.fromRectAndRadius(
        Rect.fromLTRB(leftX, (h - 5) / 2, rightX, (h + 5) / 2),
        const Radius.circular(3),
      );

      final activePaint = Paint()
        ..shader = LinearGradient(
          colors: [
            const Color(0xFF60A5FA),
            const Color(0xFF3B82F6),
            isToday ? const Color(0xFF1D4ED8) : const Color(0xFF2563EB),
          ],
        ).createShader(Rect.fromLTRB(leftX, 0, rightX, h));

      canvas.drawRRect(activeRRect, activePaint);

      // Для сегодняшнего дня: точка текущей температуры
      if (isToday) {
        final curX = ((currentTemp - overallMin) / range * w).clamp(leftX, rightX);
        final dotPaint = Paint()..color = Colors.white;
        canvas.drawCircle(Offset(curX, h / 2), 3.2, dotPaint);
        canvas.drawCircle(
          Offset(curX, h / 2),
          5.0,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.4)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.0,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TempRangeBarPainter old) => true;
}

// =============================================================================
// ВКЛАДКА 3: ДАШБОРД САХАРА (ПОД ЖЕЛТОЙ КАРТОЧКОЙ)
// =============================================================================
class HomeSugarTab extends StatefulWidget {
  const HomeSugarTab({
    super.key,
    required this.onOpenFull,
    required this.pulse,
  });

  final VoidCallback onOpenFull;
  final Animation<double> pulse;

  @override
  State<HomeSugarTab> createState() => _HomeSugarTabState();
}

class _HomeSugarTabState extends State<HomeSugarTab> {
  int _dayIdx = 4;
  int _glucose = 92;
  int _dosesTaken = 3;
  int _dosesMax = 4;
  int _cartridgePercent = 68;
  int _timeInRange = 94;
  int _streakDays = 14;
  double _markerProgress = 0.65;
  bool _cartridgeTap = false;
  bool _streakFlash = false;

  static const _weekData = [
    (dayName: 'ПН', date: 10, doses: 4, maxDoses: 4, glucose: 90, hasDot: true, inRange: 95, cart: 76, streak: 10),
    (dayName: 'ВТ', date: 11, doses: 3, maxDoses: 4, glucose: 88, hasDot: true, inRange: 92, cart: 74, streak: 11),
    (dayName: 'СР', date: 12, doses: 4, maxDoses: 4, glucose: 94, hasDot: true, inRange: 93, cart: 72, streak: 12),
    (dayName: 'ЧТ', date: 13, doses: 0, maxDoses: 4, glucose: 135, hasDot: false, inRange: 78, cart: 72, streak: 0),
    (dayName: 'ПТ', date: 14, doses: 3, maxDoses: 4, glucose: 92, hasDot: true, inRange: 94, cart: 68, streak: 14),
    (dayName: 'СБ', date: 15, doses: 4, maxDoses: 4, glucose: 91, hasDot: true, inRange: 96, cart: 66, streak: 15),
    (dayName: 'ВС', date: 16, doses: 4, maxDoses: 4, glucose: 89, hasDot: true, inRange: 98, cart: 64, streak: 16),
  ];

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Статусный баннер трекера сахара
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            gradient: const RadialGradient(
              center: Alignment(-0.6, -0.5),
              radius: 1.4,
              colors: [
                Color(0xFF3B0B18),
                Color(0xFF22050D),
                Color(0xFF0F0205),
              ],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: const Color(0xFFF43F5E).withValues(alpha: 0.38),
              width: 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFFF43F5E).withValues(alpha: 0.22),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.water_drop_rounded,
                  color: Color(0xFFFDA4AF),
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ГЛЮКОЗА В НОРМЕ',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.7,
                        color: Color(0xFFFDA4AF),
                        fontFamily: AppFonts.ui,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '92 мг/дл • Целевой диапазон 70–140 мг/дл',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: Colors.white70,
                        fontFamily: AppFonts.ui,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFE11D48).withValues(alpha: 0.28),
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(
                    color: const Color(0xFFF43F5E).withValues(alpha: 0.4),
                    width: 0.8,
                  ),
                ),
                child: const Text(
                  'TIR 94%',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFFDA4AF),
                    fontFamily: AppFonts.ui,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Ряд доз сахара
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildDoseBadge(1, '08:30', '1 доза', isTaken: _dosesTaken >= 1),
            const SizedBox(width: 6),
            _buildDoseBadge(2, '13:15', '2 доза', isTaken: _dosesTaken >= 2),
            const SizedBox(width: 6),
            _buildDoseBadge(3, '17:00', '3 доза', isTaken: _dosesTaken >= 3),
            const SizedBox(width: 6),
            _buildDoseBadge(4, '21:30', '4 доза', isTaken: _dosesTaken >= 4),
          ],
        ),

        const SizedBox(height: 10),

        // Волна сахара
        LayoutBuilder(
          builder: (context, c) {
            final w = c.maxWidth;
            return GestureDetector(
              onHorizontalDragStart: (d) => _onWaveDrag(d.localPosition.dx / w),
              onHorizontalDragUpdate: (d) => _onWaveDrag(d.localPosition.dx / w),
              child: SizedBox(
                height: 50,
                child: AnimatedBuilder(
                  animation: widget.pulse,
                  builder: (context, _) => CustomPaint(
                    size: Size(w, 50),
                    painter: _EmbeddedSugarWavePainter(
                      marker: _markerProgress,
                      scanner: widget.pulse.value,
                      bob: math.sin(widget.pulse.value * 2 * math.pi),
                      dosesTaken: _dosesTaken,
                    ),
                  ),
                ),
              ),
            );
          },
        ),

        const SizedBox(height: 14),

        // 4 блока
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Column(
                children: [
                  _buildCalendarBlock(context),
                  const SizedBox(height: 10),
                  _buildSaturationBlock(),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: Column(
                children: [
                  _buildCartridgeBlock(),
                  const SizedBox(height: 10),
                  _buildStreakBlock(),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDoseBadge(int num, String time, String label, {required bool isTaken}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isTaken ? const Color(0xFFE11D48).withValues(alpha: 0.22) : Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isTaken ? const Color(0xFFF43F5E).withValues(alpha: 0.6) : Colors.white12, width: 1.1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(isTaken ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, size: 10, color: isTaken ? const Color(0xFFFDA4AF) : Colors.white38),
          const SizedBox(width: 3),
          Text('$time • $label', style: TextStyle(fontSize: 9.5, fontWeight: isTaken ? FontWeight.w700 : FontWeight.w500, color: isTaken ? Colors.white : Colors.white38, fontFamily: AppFonts.ui)),
        ],
      ),
    );
  }

  Widget _buildCalendarBlock(BuildContext context) {
    final takenCount = _weekData.where((d) => d.hasDot).length;
    return _TabGlassShell(
      height: 138,
      background: const RadialGradient(
        center: Alignment(-0.6, -0.6),
        radius: 1.35,
        colors: [Color(0xFF3B0B18), Color(0xFF22050D), Color(0xFF0F0205)],
      ),
      borderColor: const Color(0xFFF43F5E).withValues(alpha: 0.38),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.calendar_today_rounded, size: 12, color: Color(0xFFFDA4AF)),
                  SizedBox(width: 5),
                  Text('Календарь доз', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white, fontFamily: AppFonts.ui)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFE11D48).withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFF43F5E).withValues(alpha: 0.35)),
                ),
                child: Text('$takenCount/${_weekData.length} дн', style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: Color(0xFFFDA4AF), fontFamily: AppFonts.ui)),
              ),
            ],
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (int i = 0; i < _weekData.length; i++)
                GestureDetector(
                  onTap: () => _selectDay(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
                    decoration: BoxDecoration(
                      color: i == _dayIdx ? const Color(0xFFE11D48).withValues(alpha: 0.22) : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: i == _dayIdx ? const Color(0xFFF43F5E).withValues(alpha: 0.5) : Colors.transparent),
                    ),
                    child: Column(
                      children: [
                        Text(_weekData[i].dayName, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: i == _dayIdx ? Colors.white : Colors.white38, fontFamily: AppFonts.ui)),
                        const SizedBox(height: 2),
                        Text('${_weekData[i].date}', style: TextStyle(fontSize: 12, fontWeight: i == _dayIdx ? FontWeight.w700 : FontWeight.w500, color: i == _dayIdx ? Colors.white : Colors.white70, fontFamily: AppFonts.ui)),
                        const SizedBox(height: 3),
                        if (_weekData[i].hasDot)
                          Container(width: 5, height: 5, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFF43F5E), boxShadow: [BoxShadow(color: Color(0xFFF43F5E), blurRadius: 4)]))
                        else
                          Container(width: 3, height: 1.5, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(1))),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const Spacer(),
          const Text('Курс в норме', style: TextStyle(fontSize: 9.5, color: Colors.white60, fontFamily: AppFonts.ui)),
        ],
      ),
    );
  }

  Widget _buildCartridgeBlock() {
    return GestureDetector(
      onTap: () {
        setState(() => _cartridgeTap = true);
        Future.delayed(const Duration(milliseconds: 260), () {
          if (mounted) setState(() => _cartridgeTap = false);
        });
      },
      child: _TabGlassShell(
        height: 138,
        background: const RadialGradient(
          center: Alignment(-0.5, -0.4),
          radius: 1.35,
          colors: [Color(0xFF3B0B18), Color(0xFF22050D), Color(0xFF0F0205)],
        ),
        borderColor: const Color(0xFFF43F5E).withValues(alpha: _cartridgeTap ? 0.65 : 0.35),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.medication_liquid_rounded, size: 12, color: Color(0xFFF43F5E)),
                SizedBox(width: 4),
                Text('Картридж', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white, fontFamily: AppFonts.ui)),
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
                          Text('$_cartridgePercent', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: Colors.white, height: 1, fontFamily: AppFonts.dots)),
                          const SizedBox(width: 2),
                          const Text('%', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFFF43F5E), fontFamily: AppFonts.ui)),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text('${(_cartridgePercent * 2)}/200 ед', style: const TextStyle(fontSize: 9.5, color: Colors.white60, fontFamily: AppFonts.ui)),
                    ],
                  ),
                ),
                _EmbeddedVial(percent: _cartridgePercent / 100.0, isPressed: _cartridgeTap, color: const Color(0xFFF43F5E)),
              ],
            ),
            const Spacer(),
            const Text('Флакон активен', style: TextStyle(fontSize: 8.5, color: Colors.white38, fontFamily: AppFonts.ui)),
          ],
        ),
      ),
    );
  }

  Widget _buildSaturationBlock() {
    return _TabGlassShell(
      height: 118,
      background: const RadialGradient(
        center: Alignment(-0.6, -0.4),
        radius: 1.35,
        colors: [Color(0xFF3B0B18), Color(0xFF22050D), Color(0xFF0F0205)],
      ),
      borderColor: const Color(0xFFF43F5E).withValues(alpha: 0.38),
      child: Row(
        children: [
          SizedBox(
            width: 68,
            height: 68,
            child: AnimatedBuilder(
              animation: widget.pulse,
              builder: (context, _) => CustomPaint(
                painter: _EmbeddedRadialPainter(progress: _timeInRange / 100.0, pulse: widget.pulse.value, color: const Color(0xFFF43F5E)),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('$_timeInRange%', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: AppFonts.dots)),
                      const Text('TIR', style: TextStyle(fontSize: 7.5, color: Color(0xFFFDA4AF), fontFamily: AppFonts.ui)),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Icon(Icons.timeline_rounded, size: 12, color: Color(0xFFFDA4AF)),
                    SizedBox(width: 4),
                    Text('В диапазоне TIR', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white, fontFamily: AppFonts.ui)),
                  ],
                ),
                SizedBox(height: 3),
                Text('Цель > 70% достигнута', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Color(0xFFFDA4AF), fontFamily: AppFonts.ui)),
                SizedBox(height: 1),
                Text('Стабильный контроль', style: TextStyle(fontSize: 9.5, color: Colors.white60, fontFamily: AppFonts.ui)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStreakBlock() {
    return GestureDetector(
      onTap: () {
        setState(() => _streakFlash = true);
        Future.delayed(const Duration(milliseconds: 320), () {
          if (mounted) setState(() => _streakFlash = false);
        });
      },
      child: _TabGlassShell(
        height: 118,
        background: const RadialGradient(
          center: Alignment(-0.5, -0.4),
          radius: 1.35,
          colors: [Color(0xFF3B0B18), Color(0xFF22050D), Color(0xFF0F0205)],
        ),
        borderColor: const Color(0xFFF43F5E).withValues(alpha: _streakFlash ? 0.7 : 0.38),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.local_fire_department_rounded, size: 12, color: Color(0xFFF43F5E)),
                SizedBox(width: 4),
                Text('Серия', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white, fontFamily: AppFonts.ui)),
              ],
            ),
            const Spacer(),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text('$_streakDays', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white, height: 1, fontFamily: AppFonts.dots)),
                const SizedBox(width: 3),
                const Text('дней', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: Color(0xFFFDA4AF), fontFamily: AppFonts.ui)),
              ],
            ),
            const SizedBox(height: 5),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: (_streakDays / 30).clamp(0.0, 1.0),
                minHeight: 4,
                backgroundColor: Colors.white10,
                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFF43F5E)),
              ),
            ),
            const Spacer(),
            const Text('Без нарушений', style: TextStyle(fontSize: 8.5, color: Colors.white54, fontFamily: AppFonts.ui)),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// ОБЩИЕ ВСПОМОГАТЕЛЬНЫЕ ВИДЖЕТЫ ДЛЯ ВКЛАДОК
// =============================================================================
class _TabGlassShell extends StatelessWidget {
  const _TabGlassShell({
    required this.height,
    required this.background,
    required this.child,
    this.borderColor,
  });

  final double height;
  final Gradient background;
  final Widget child;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: background,
        border: Border.all(color: borderColor ?? Colors.white12, width: 1.0),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.45), blurRadius: 16, offset: const Offset(0, 5)),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: child,
    );
  }
}

Widget _buildOpenButton({
  required String title,
  required Color color,
  required VoidCallback onTap,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.35), width: 1.1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: color,
              fontFamily: AppFonts.ui,
            ),
          ),
        ],
      ),
    ),
  );
}

class _EmbeddedVial extends StatelessWidget {
  const _EmbeddedVial({
    required this.percent,
    required this.isPressed,
    required this.color,
  });

  final double percent;
  final bool isPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 22,
      height: 56,
      transform: Matrix4.diagonal3Values(isPressed ? 1.08 : 1.0, isPressed ? 1.08 : 1.0, 1.0),
      transformAlignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF030D15),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 1.1),
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.25), blurRadius: 8),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            FractionallySizedBox(
              heightFactor: percent.clamp(0.05, 1.0),
              widthFactor: 1.0,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      color.withValues(alpha: 0.9),
                      color,
                      color.withValues(alpha: 0.6),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 2,
              top: 12,
              child: Container(width: 3, height: 1, color: Colors.white30),
            ),
            Positioned(
              left: 2,
              top: 26,
              child: Container(width: 5, height: 1, color: Colors.white54),
            ),
            Positioned(
              left: 2,
              top: 40,
              child: Container(width: 3, height: 1, color: Colors.white30),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmbeddedRadialPainter extends CustomPainter {
  final double progress;
  final double pulse;
  final Color color;

  _EmbeddedRadialPainter({required this.progress, required this.pulse, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 3;

    final track = Paint()
      ..color = Colors.white10
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5;
    canvas.drawCircle(center, radius, track);

    final sweep = 2 * math.pi * progress.clamp(0.0, 1.0);
    final arc = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 1.0 + pulse * 1.5);

    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), -math.pi / 2, sweep, false, arc);
  }

  @override
  bool shouldRepaint(covariant _EmbeddedRadialPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.pulse != pulse;
}

class _EmbeddedIodineWavePainter extends CustomPainter {
  final double marker;
  final double scanner;
  final double bob;
  final int dosesTaken;

  _EmbeddedIodineWavePainter({
    required this.marker,
    required this.scanner,
    required this.bob,
    required this.dosesTaken,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final axis = Paint()..color = Colors.white12..strokeWidth = 1.0;
    canvas.drawLine(Offset(8, 25), Offset(size.width - 8, 25), axis);

    final wave = Path();
    for (double x = 0; x <= size.width; x++) {
      final y = 25 - 16 * math.sin(((x / size.width) * math.pi * 5) + 0.6);
      if (x == 0) {
        wave.moveTo(x, y);
      } else {
        wave.lineTo(x, y);
      }
    }

    final wavePaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF0284C7), Colors.white, Color(0xFF38BDF8)],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    canvas.drawPath(wave, wavePaint);

    final metrics = wave.computeMetrics().first;
    final offsets = [0.20, 0.50, 0.75];
    for (int i = 0; i < offsets.length; i++) {
      final isComp = i < dosesTaken;
      final dp = metrics.getTangentForOffset(offsets[i] * metrics.length)?.position;
      if (dp != null) {
        final dot = Paint()..color = isComp ? const Color(0xFF38BDF8) : Colors.white24;
        canvas.drawCircle(dp, isComp ? 3.0 : 2.0, dot);
      }
    }

    final sc = metrics.getTangentForOffset(scanner * metrics.length)?.position;
    if (sc != null) {
      final glow = Paint()..color = const Color(0xFFBAE6FD).withValues(alpha: 0.6)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
      canvas.drawCircle(sc, 5, glow);
      canvas.drawCircle(sc, 2, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant _EmbeddedIodineWavePainter old) => true;
}

class _EmbeddedSugarWavePainter extends CustomPainter {
  final double marker;
  final double scanner;
  final double bob;
  final int dosesTaken;

  _EmbeddedSugarWavePainter({
    required this.marker,
    required this.scanner,
    required this.bob,
    required this.dosesTaken,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final axis = Paint()..color = Colors.white12..strokeWidth = 1.0;
    canvas.drawLine(Offset(8, 25), Offset(size.width - 8, 25), axis);

    final wave = Path();
    for (double x = 0; x <= size.width; x++) {
      final y = 25 - 16 * math.sin(((x / size.width) * math.pi * 5) + 0.6);
      if (x == 0) {
        wave.moveTo(x, y);
      } else {
        wave.lineTo(x, y);
      }
    }

    final wavePaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFF59E0B), Colors.white, Color(0xFFFBBF24)],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    canvas.drawPath(wave, wavePaint);

    final metrics = wave.computeMetrics().first;
    final offsets = [0.20, 0.45, 0.70, 0.90];
    for (int i = 0; i < offsets.length; i++) {
      final isComp = i < dosesTaken;
      final dp = metrics.getTangentForOffset(offsets[i] * metrics.length)?.position;
      if (dp != null) {
        final dot = Paint()..color = isComp ? const Color(0xFFFBBF24) : Colors.white24;
        canvas.drawCircle(dp, isComp ? 3.0 : 2.0, dot);
      }
    }

    final sc = metrics.getTangentForOffset(scanner * metrics.length)?.position;
    if (sc != null) {
      final glow = Paint()..color = const Color(0xFFFDE68A).withValues(alpha: 0.6)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
      canvas.drawCircle(sc, 5, glow);
      canvas.drawCircle(sc, 2, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant _EmbeddedSugarWavePainter old) => true;
}
