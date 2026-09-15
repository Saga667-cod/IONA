import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class WeatherMiniCard extends StatefulWidget {
  final int temp;
  final String status;
  final String location;
  final VoidCallback onTap;

  const WeatherMiniCard({
    super.key,
    this.temp = 19,
    this.status = 'Fair',
    this.location = 'Astana',
    required this.onTap,
  });

  @override
  State<WeatherMiniCard> createState() => _WeatherMiniCardState();
}

class _WeatherMiniCardState extends State<WeatherMiniCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _starsAnim;

  @override
  void initState() {
    super.initState();
    _starsAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _starsAnim.dispose();
    super.dispose();
  }

  Widget _buildCharacterWidget() {
    return Image.asset(
      'assets/images/character.png',
      fit: BoxFit.contain,
      alignment: Alignment.bottomRight,
      errorBuilder: (context, error, stackTrace) {
        return CustomPaint(
          size: const Size(64, 118),
          painter: _MiniCharacterPainter(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: widget.onTap,
      borderRadius: BorderRadius.circular(28),
      child: Container(
        height: 175,
        decoration: BoxDecoration(
          gradient: AppGradients.midnightCobaltWeatherCard,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.22),
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.55),
              blurRadius: 28,
              offset: const Offset(0, 10),
            ),
            BoxShadow(
              color: const Color(0xFF1D4ED8).withValues(alpha: 0.25),
              blurRadius: 26,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Stack(
            children: [
              // Мерцающие тонкие звезды ночного неба
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _starsAnim,
                  builder: (context, child) {
                    return CustomPaint(
                      painter: _MiniStarsPainter(_starsAnim.value),
                    );
                  },
                ),
              ),

              // Контент карточки
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Верхняя строка: Метка и капсула статуса
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Weather & Air',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            fontFamily: AppFonts.ui,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(100),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.20),
                              width: 1.0,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.nightlight_round,
                                size: 12,
                                color: Color(0xFF93C5FD),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                '${widget.location} • ${widget.status}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                  fontFamily: AppFonts.ui,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    // Центр: Крупная температура точечным шрифтом и статус
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '+${widget.temp}°',
                            style: const TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              height: 1,
                              letterSpacing: 2,
                              fontFamily: AppFonts.dots,
                              shadows: [
                                Shadow(
                                  color: Colors.white60,
                                  blurRadius: 16,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Астана • Чистый горный воздух',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: Colors.white70,
                              fontFamily: AppFonts.ui,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Нижняя строка: минималистичные показатели ветра и AQI
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: Color(0xFF60A5FA),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'Ветер: 07 км/ч • Влажность: 48%',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white60,
                                fontFamily: AppFonts.ui,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981).withValues(alpha: 0.20),
                            borderRadius: BorderRadius.circular(100),
                            border: Border.all(
                              color: const Color(0xFF10B981).withValues(alpha: 0.4),
                              width: 1.0,
                            ),
                          ),
                          child: const Text(
                            'AQI 22 • Идеально',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF6EE7B7),
                              fontFamily: AppFonts.ui,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniStarsPainter extends CustomPainter {
  final double phase;
  _MiniStarsPainter(this.phase);

  static const _coords = [
    Offset(60, 25),
    Offset(80, 55),
    Offset(30, 80),
    Offset(95, 20),
    Offset(50, 110),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < _coords.length; i++) {
      final pos = _coords[i];
      final currentPhase = ((phase + (i * 0.22)) % 1.0);
      final alpha = (0.25 + (currentPhase * 0.75)).clamp(0.0, 1.0);
      final p = Paint()..color = Colors.white.withValues(alpha: alpha);
      final r = 1.2 + (currentPhase * 1.5);
      canvas.drawLine(Offset(pos.dx - r, pos.dy), Offset(pos.dx + r, pos.dy), p);
      canvas.drawLine(Offset(pos.dx, pos.dy - r), Offset(pos.dx, pos.dy + r), p);
    }
  }

  @override
  bool shouldRepaint(covariant _MiniStarsPainter oldDelegate) =>
      oldDelegate.phase != phase;
}

class _MiniCharacterPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final headPaint = Paint()..color = const Color(0xFFFBCFE8);
    final capPaint = Paint()..color = const Color(0xFF38BDF8);
    final hairPaint = Paint()..color = const Color(0xFFEA580C);
    final headphonePaint = Paint()..color = Colors.white;
    final jacketPaint = Paint()..color = const Color(0xFF475569);
    final pantsPaint = Paint()..color = const Color(0xFF1E293B);
    final bootsPaint = Paint()..color = const Color(0xFF78350F);
    final phonePaint = Paint()..color = const Color(0xFF0F172A);
    final screenGlow = Paint()..color = const Color(0xFF67E8F9);

    // Ноги
    final pants = Path()
      ..moveTo(22, 68)
      ..lineTo(44, 68)
      ..lineTo(46, 108)
      ..lineTo(34, 108)
      ..lineTo(33, 84)
      ..lineTo(32, 108)
      ..lineTo(20, 108)
      ..close();
    canvas.drawPath(pants, pantsPaint);

    // Обувь
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(18, 108, 14, 6), const Radius.circular(3)),
      bootsPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(32, 108, 16, 6), const Radius.circular(3)),
      bootsPaint,
    );

    // Туловище
    final jacket = Path()
      ..moveTo(24, 32)
      ..lineTo(46, 34)
      ..lineTo(42, 70)
      ..lineTo(20, 70)
      ..close();
    canvas.drawPath(jacket, jacketPaint);

    // Рука
    final arm = Path()
      ..moveTo(26, 36)
      ..lineTo(8, 48)
      ..lineTo(10, 56)
      ..lineTo(20, 50)
      ..close();
    canvas.drawPath(arm, jacketPaint);

    // Кисть
    canvas.drawCircle(const Offset(7, 47), 3.5, headPaint);

    // Смартфон
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(3, 40, 4.5, 11), const Radius.circular(1.2)),
      phonePaint,
    );
    canvas.drawRect(const Rect.fromLTWH(5.5, 42, 1.8, 7), screenGlow);

    // Шея
    canvas.drawRect(const Rect.fromLTWH(28, 25, 7, 8), headPaint);

    // Лицо
    final face = Path()
      ..moveTo(26, 14)
      ..lineTo(19, 19)
      ..lineTo(24, 25)
      ..lineTo(35, 25)
      ..lineTo(37, 14)
      ..close();
    canvas.drawPath(face, headPaint);

    // Волосы
    canvas.drawCircle(const Offset(37, 20), 5.5, hairPaint);

    // Шапка
    final cap = Path()
      ..moveTo(21, 14)
      ..cubicTo(24, 5, 34, 5, 39, 14)
      ..close();
    canvas.drawPath(cap, capPaint);

    // Наушники
    final band = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..color = Colors.white;
    canvas.drawArc(const Rect.fromLTWH(26, 9, 14, 14), -math.pi, math.pi, false, band);
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(28, 15, 5, 8), const Radius.circular(2.5)),
      headphonePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
