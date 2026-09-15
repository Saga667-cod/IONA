import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/fade_in_up.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen>
    with SingleTickerProviderStateMixin {
  int _dayIdx = 4; // Пт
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

  static const _weekWeather = [
    (day: 'ПН', date: '10', min: 14, max: 22, icon: Icons.wb_sunny_rounded, isToday: false, pop: 0, condition: 'Ясно'),
    (day: 'ВТ', date: '11', min: 15, max: 24, icon: Icons.wb_sunny_rounded, isToday: false, pop: 0, condition: 'Ясно'),
    (day: 'СР', date: '12', min: 16, max: 23, icon: Icons.wb_cloudy_rounded, isToday: false, pop: 10, condition: 'Облачно'),
    (day: 'ЧТ', date: '13', min: 12, max: 18, icon: Icons.grain_rounded, isToday: false, pop: 65, condition: 'Дождь'),
    (day: 'ПТ', date: '14', min: 15, max: 25, icon: Icons.wb_sunny_rounded, isToday: true, pop: 0, condition: 'Солнечно'),
    (day: 'СБ', date: '15', min: 16, max: 26, icon: Icons.wb_sunny_rounded, isToday: false, pop: 0, condition: 'Ясно'),
    (day: 'ВС', date: '16', min: 14, max: 21, icon: Icons.wb_cloudy_rounded, isToday: false, pop: 20, condition: 'Переменно'),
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
    setState(() {
      _dayIdx = idx;
    });
  }

  @override
  Widget build(BuildContext context) {
    final curHour = _hourlyData[_selectedHourIdx];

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
                    const SizedBox(height: 12),
                    // Плашка статуса микроклимата
                    FadeInUp(
                      delay: const Duration(milliseconds: 110),
                      child: _statusBanner(curHour),
                    ),
                    const SizedBox(height: 12),
                    // Центральный hero: точечная температура и статус
                    FadeInUp(
                      delay: const Duration(milliseconds: 150),
                      child: _hero(curHour),
                    ),
                    const SizedBox(height: 14),
                    // 1. Почасовой прогноз (24-часовой скролл)
                    FadeInUp(
                      delay: const Duration(milliseconds: 200),
                      child: _buildHourlyTimeline(),
                    ),
                    const SizedBox(height: 12),
                    // 2. Панорамная карточка: Траектория солнца и световой день
                    FadeInUp(
                      delay: const Duration(milliseconds: 240),
                      child: _buildSunCycleCard(),
                    ),
                    const SizedBox(height: 12),
                    // 3. Сетка 2x2: Датчики и микроклимат
                    FadeInUp(
                      delay: const Duration(milliseconds: 280),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _buildAqiAirQualityCard()),
                          const SizedBox(width: 10),
                          Expanded(child: _buildUvIndexCard()),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    FadeInUp(
                      delay: const Duration(milliseconds: 320),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _buildWindCompassCard()),
                          const SizedBox(width: 10),
                          Expanded(child: _buildBarometerCard()),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    // 4. 7-дневный прогноз с графическими капсулами диапазона
                    FadeInUp(
                      delay: const Duration(milliseconds: 360),
                      child: _buildWeekCapsuleForecast(),
                    ),
                    const SizedBox(height: 28),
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
        width: 174,
        height: 32,
        margin: const EdgeInsets.only(top: 4, bottom: 8),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white12),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF3B82F6).withValues(alpha: 0.25),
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
                color: Color(0xFF60A5FA),
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFF3B82F6),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 7),
            const Text(
              'IONA • WEATHER & RADAR',
              style: TextStyle(
                fontSize: 9.5,
                letterSpacing: 1.1,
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

  // Верхний бар БЕЗ кнопки назад
  Widget _topbar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFF151518),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white10),
          ),
          child: Row(
            children: [
              for (int i = 0; i < _weekWeather.length; i++)
                GestureDetector(
                  onTap: () => _selectDay(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOutCubic,
                    width: 34,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i == _dayIdx ? const Color(0xFF3B82F6) : Colors.transparent,
                    ),
                    child: Text(
                      _weekWeather[i].day[0],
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

  // Стильная плашка статуса погоды в сапфирово-синих тонах
  Widget _statusBanner(({int humidity, IconData icon, int pop, int temp, String time}) cur) {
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

  // Центральный блок температуры
  Widget _hero(({int humidity, IconData icon, int pop, int temp, String time}) cur) {
    return Column(
      children: [
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF3B82F6),
              ),
            ),
            const SizedBox(width: 6),
            const Text(
              'WEATHER FORECAST • ASTANA',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.9,
                color: Colors.white70,
                fontFamily: AppFonts.ui,
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.wb_sunny_rounded, size: 14, color: Color(0xFF60A5FA)),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          '+${cur.temp}°',
          style: const TextStyle(
            fontSize: 64,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            height: 1.0,
            letterSpacing: -1.0,
            fontFamily: AppFonts.dots,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Солнечно',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                fontFamily: AppFonts.ui,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
              decoration: BoxDecoration(
                color: const Color(0xFF1E3A8A).withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFF3B82F6).withValues(alpha: 0.45),
                ),
              ),
              child: const Text(
                'Ощущается как +23° • УФ-индекс 3',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFDBEAFE),
                  fontFamily: AppFonts.ui,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // 1. Почасовой таймлайн
  Widget _buildHourlyTimeline() {
    return _WeatherGlassShell(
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

  // 2. Траектория солнца и золотой час
  Widget _buildSunCycleCard() {
    return _WeatherGlassShell(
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
              animation: _ambient,
              builder: (context, _) => CustomPaint(
                painter: _SunTrajectoryPainter(
                  sunProgress: 0.62,
                  pulse: _ambient.value,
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

  // 3A. Качество воздуха AQI
  Widget _buildAqiAirQualityCard() {
    return _WeatherGlassShell(
      height: 148,
      background: const RadialGradient(
        center: Alignment(-0.6, -0.4),
        radius: 1.3,
        colors: [Color(0xFF0D1D3E), Color(0xFF070F22), Color(0xFF030712)],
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
                  Icon(Icons.air_rounded, size: 12, color: Color(0xFF10B981)),
                  SizedBox(width: 4),
                  Text('Воздух & AQI', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: AppFonts.ui)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text('Чистый', style: TextStyle(fontSize: 8, fontWeight: FontWeight.w700, color: Color(0xFF6EE7B7), fontFamily: AppFonts.ui)),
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
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  fontFamily: AppFonts.dots,
                  height: 1,
                ),
              ),
              const SizedBox(width: 4),
              const Text('AQI', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF34D399), fontFamily: AppFonts.ui)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: SizedBox(
              height: 5,
              child: Stack(
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF10B981), Color(0xFF38BDF8), Color(0xFF3B82F6), Color(0xFF8B5CF6)],
                      ),
                    ),
                  ),
                  Align(
                    alignment: const Alignment(-0.78, 0.0),
                    child: Container(
                      width: 4,
                      height: 5,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('PM2.5: 5.8 µg', style: TextStyle(fontSize: 8.5, color: Colors.white70, fontFamily: AppFonts.ui)),
              Text('PM10: 12.4 µg', style: TextStyle(fontSize: 8.5, color: Colors.white70, fontFamily: AppFonts.ui)),
            ],
          ),
          const SizedBox(height: 2),
          const Text('Идеально для ингалятора IONA', style: TextStyle(fontSize: 8, color: Color(0xFF6EE7B7), fontFamily: AppFonts.ui)),
        ],
      ),
    );
  }

  // 3B. УФ-индекс
  Widget _buildUvIndexCard() {
    return _WeatherGlassShell(
      height: 148,
      background: const RadialGradient(
        center: Alignment(0.6, -0.4),
        radius: 1.3,
        colors: [Color(0xFF0D1D3E), Color(0xFF070F22), Color(0xFF030712)],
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
                  Icon(Icons.wb_sunny_rounded, size: 12, color: Color(0xFF60A5FA)),
                  SizedBox(width: 4),
                  Text('УФ-Индекс', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: AppFonts.ui)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: const Color(0xFF2563EB).withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text('Умеренный', style: TextStyle(fontSize: 8, fontWeight: FontWeight.w700, color: Color(0xFF93C5FD), fontFamily: AppFonts.ui)),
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
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  fontFamily: AppFonts.dots,
                  height: 1,
                ),
              ),
              const SizedBox(width: 4),
              const Text('УФ', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF93C5FD), fontFamily: AppFonts.ui)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: SizedBox(
              height: 5,
              child: Stack(
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF10B981), Color(0xFF38BDF8), Color(0xFF3B82F6), Color(0xFF7C3AED)],
                      ),
                    ),
                  ),
                  Align(
                    alignment: const Alignment(-0.45, 0.0),
                    child: Container(
                      width: 4,
                      height: 5,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          const Text('Пик: 13:00 - 15:00 (до 5.4)', style: TextStyle(fontSize: 8.5, color: Colors.white70, fontFamily: AppFonts.ui)),
          const SizedBox(height: 2),
          const Text('SPF 15 рекомендуется на солнце', style: TextStyle(fontSize: 8, color: Color(0xFFBFDBFE), fontFamily: AppFonts.ui)),
        ],
      ),
    );
  }

  // 3C. Роза ветров и компас
  Widget _buildWindCompassCard() {
    return _WeatherGlassShell(
      height: 138,
      background: const RadialGradient(
        center: Alignment(-0.5, -0.4),
        radius: 1.3,
        colors: [Color(0xFF0D1D3E), Color(0xFF070F22), Color(0xFF030712)],
      ),
      borderColor: const Color(0xFF3B82F6).withValues(alpha: 0.28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.explore_rounded, size: 12, color: Color(0xFF60A5FA)),
              SizedBox(width: 4),
              Text('Ветер & Направление', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: AppFonts.ui)),
            ],
          ),
          const Spacer(),
          Row(
            children: [
              SizedBox(
                width: 46,
                height: 46,
                child: CustomPaint(
                  painter: _WindCompassPainter(angleRad: -0.78), // 315° NW
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '4.2',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            fontFamily: AppFonts.dots,
                            height: 1,
                          ),
                        ),
                        SizedBox(width: 2),
                        Text('м/с', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: Color(0xFFDBEAFE), fontFamily: AppFonts.ui)),
                      ],
                    ),
                    SizedBox(height: 2),
                    Text('15.1 км/ч • СЗ бриз', style: TextStyle(fontSize: 8.5, color: Color(0xFF93C5FD), fontFamily: AppFonts.ui)),
                  ],
                ),
              ),
            ],
          ),
          const Spacer(),
          const Text('Порывы до 7.1 м/с • Направление 315°', style: TextStyle(fontSize: 8, color: Colors.white54, fontFamily: AppFonts.ui)),
        ],
      ),
    );
  }

  // 3D. Барометр и влажность
  Widget _buildBarometerCard() {
    return _WeatherGlassShell(
      height: 138,
      background: const RadialGradient(
        center: Alignment(0.5, -0.4),
        radius: 1.3,
        colors: [Color(0xFF0D1D3E), Color(0xFF070F22), Color(0xFF030712)],
      ),
      borderColor: const Color(0xFF3B82F6).withValues(alpha: 0.28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.speed_rounded, size: 12, color: Color(0xFF38BDF8)),
              SizedBox(width: 4),
              Text('Барометр & Влага', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: AppFonts.ui)),
            ],
          ),
          const Spacer(),
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '756',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            fontFamily: AppFonts.dots,
                            height: 1,
                          ),
                        ),
                        SizedBox(width: 2),
                        Text('мм', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: Color(0xFFDBEAFE), fontFamily: AppFonts.ui)),
                      ],
                    ),
                    SizedBox(height: 2),
                    Text('Влажность: 48%', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: Color(0xFF38BDF8), fontFamily: AppFonts.ui)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF38BDF8).withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.water_drop_rounded, size: 18, color: Color(0xFF38BDF8)),
              ),
            ],
          ),
          const Spacer(),
          const Text('Точка росы: +11°C • Стабильное', style: TextStyle(fontSize: 8, color: Colors.white54, fontFamily: AppFonts.ui)),
        ],
      ),
    );
  }

  // 4. 7-дневный прогноз с графическими капсулами
  Widget _buildWeekCapsuleForecast() {
    return _WeatherGlassShell(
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
                for (final item in _weekWeather)
                  _buildDayCapsuleRow(item),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayCapsuleRow(({String condition, String date, String day, IconData icon, bool isToday, int max, int min, int pop}) d) {
    return Row(
      children: [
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
        Icon(
          d.icon,
          size: 14,
          color: d.isToday ? const Color(0xFFDBEAFE) : Colors.white60,
        ),
        const SizedBox(width: 8),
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
// GLASS CONTAINER
// -----------------------------------------------------------------------------
class _WeatherGlassShell extends StatelessWidget {
  final double height;
  final Widget child;
  final Gradient background;
  final Color borderColor;

  const _WeatherGlassShell({
    required this.height,
    required this.child,
    required this.background,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        gradient: background,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: 1.1),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3B82F6).withValues(alpha: 0.16),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

// -----------------------------------------------------------------------------
// PAINTER: Солнечная траектория (SunTrajectoryPainter)
// -----------------------------------------------------------------------------
class _SunTrajectoryPainter extends CustomPainter {
  final double sunProgress;
  final double pulse;

  _SunTrajectoryPainter({
    required this.sunProgress,
    required this.pulse,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final horizonPaint = Paint()
      ..color = Colors.white10
      ..strokeWidth = 1.0;
    canvas.drawLine(Offset(8, h - 8), Offset(w - 8, h - 8), horizonPaint);

    final arcPath = Path();
    arcPath.moveTo(14, h - 8);
    arcPath.quadraticBezierTo(w * 0.5, -4, w - 14, h - 8);

    final arcPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF93C5FD), Color(0xFF3B82F6), Color(0xFF1D4ED8)],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawPath(arcPath, arcPaint);

    final sunriseDot = Paint()..color = const Color(0xFF93C5FD);
    final sunsetDot = Paint()..color = const Color(0xFF1D4ED8);
    canvas.drawCircle(Offset(14, h - 8), 3.0, sunriseDot);
    canvas.drawCircle(Offset(w - 14, h - 8), 3.0, sunsetDot);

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

    final metrics = arcPath.computeMetrics().first;
    final sunPos = metrics.getTangentForOffset(sunProgress * metrics.length)?.position;
    if (sunPos != null) {
      final glowPaint = Paint()
        ..color = const Color(0xFF3B82F6).withValues(alpha: 0.5 + pulse * 0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawCircle(sunPos, 8.0, glowPaint);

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

    final discPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, discPaint);

    final borderPaint = Paint()
      ..color = const Color(0xFF3B82F6).withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(center, radius, borderPaint);

    final tickPaint = Paint()..color = Colors.white24..strokeWidth = 1.2;
    canvas.drawLine(Offset(center.dx, center.dy - radius + 2), Offset(center.dx, center.dy - radius + 5), tickPaint);
    canvas.drawLine(Offset(center.dx, center.dy + radius - 5), Offset(center.dx, center.dy + radius - 2), tickPaint);
    canvas.drawLine(Offset(center.dx - radius + 2, center.dy), Offset(center.dx - radius + 5, center.dy), tickPaint);
    canvas.drawLine(Offset(center.dx + radius - 5, center.dy), Offset(center.dx + radius - 2, center.dy), tickPaint);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angleRad);

    // Стрелка компаса цвета Midnight Cobalt
    final needlePath = Path();
    needlePath.moveTo(0, -radius + 4);
    needlePath.lineTo(4, 3);
    needlePath.lineTo(0, 0);
    needlePath.close();

    canvas.drawPath(needlePath, Paint()..color = const Color(0xFF3B82F6));

    final tailPath = Path();
    tailPath.moveTo(0, radius - 4);
    tailPath.lineTo(-4, -3);
    tailPath.lineTo(0, 0);
    tailPath.close();

    canvas.drawPath(tailPath, Paint()..color = Colors.white38);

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

    final bgRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, (h - 4) / 2, w, 4),
      const Radius.circular(2),
    );
    canvas.drawRRect(bgRRect, Paint()..color = Colors.white10);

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