import 'package:flutter/material.dart';
import '../models/iodine_day_data.dart';
import '../theme/app_theme.dart';
import '../widgets/fade_in_up.dart';

class DayReportScreen extends StatelessWidget {
  final IodineDayData? dayData;

  const DayReportScreen({super.key, this.dayData});

  @override
  Widget build(BuildContext context) {
    // Если данные переданы через аргументы маршрута
    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    final data = dayData ??
        (routeArgs is IodineDayData
            ? routeArgs
            : IodineDayData.getDay(14));

    final isOptimal = data.deficitMcg == 0;
    final isDeficit = data.deficitMcg > 0;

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
                    // Верхний бар с кнопкой назад
                    FadeInUp(
                      delay: const Duration(milliseconds: 60),
                      child: _buildTopBar(context, data),
                    ),
                    const SizedBox(height: 16),
                    // Карточка даты и общего статуса
                    FadeInUp(
                      delay: const Duration(milliseconds: 120),
                      child: _buildDateHero(data, isOptimal),
                    ),
                    const SizedBox(height: 14),
                    // 1. БЛОК: СКОЛЬКО БЫЛО ПРИНЯТО ЙОДА
                    FadeInUp(
                      delay: const Duration(milliseconds: 180),
                      child: _buildIntakeCard(data),
                    ),
                    const SizedBox(height: 12),
                    // 2. БЛОК: НА СКОЛЬКО БЫЛО НЕДОСТАТОЧНО ЙОДА (ДЕФИЦИТ)
                    FadeInUp(
                      delay: const Duration(milliseconds: 240),
                      child: _buildDeficitCard(data, isDeficit),
                    ),
                    const SizedBox(height: 12),
                    // 3. БЛОК: ПОЧАСОВОЙ ГРАФИК УСВОЕНИЯ
                    FadeInUp(
                      delay: const Duration(milliseconds: 300),
                      child: _buildHourlyAbsorptionCard(data),
                    ),
                    const SizedBox(height: 12),
                    // 4. БЛОК: ЗАКЛЮЧЕНИЕ И РЕКОМЕНДАЦИЯ
                    FadeInUp(
                      delay: const Duration(milliseconds: 360),
                      child: _buildRecommendationCard(data, isOptimal),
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

  Widget _buildTopBar(BuildContext context, IodineDayData data) {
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
          child: Row(
            children: [
              const Icon(Icons.analytics_outlined, size: 14, color: Color(0xFF8B5CF6)),
              const SizedBox(width: 6),
              Text(
                'Отчет • ${data.day} Октября',
                style: const TextStyle(
                  fontSize: 13,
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
            Icons.share_outlined,
            color: Colors.white70,
            size: 18,
          ),
        ),
      ],
    );
  }

  Widget _buildDateHero(IodineDayData data, bool isOptimal) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const RadialGradient(
          center: Alignment(-0.6, -0.6),
          radius: 1.4,
          colors: [
            Color(0xFF2E154E),
            Color(0xFF180D2B),
            Color(0xFF0C0616),
          ],
        ),
        border: Border.all(
          color: const Color(0xFF8B5CF6).withValues(alpha: 0.35),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF8B5CF6).withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${data.dayName}, ${data.day} октября 2026',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  fontFamily: AppFonts.ui,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: data.statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: data.statusColor.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: data.statusColor,
                        boxShadow: [
                          BoxShadow(color: data.statusColor, blurRadius: 4),
                        ],
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      data.status,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: data.statusColor,
                        fontFamily: AppFonts.ui,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            isOptimal
                ? 'Суточная норма полностью покрыта. Дефицит йода в организме отсутствует.'
                : 'Зафиксирован недостаток йода. Требуется соблюдение графика приема.',
            style: const TextStyle(
              fontSize: 12.5,
              color: Colors.white70,
              fontFamily: AppFonts.ui,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  // 1-й ключевой блок: сколько йода было принято
  Widget _buildIntakeCard(IodineDayData data) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const RadialGradient(
          center: Alignment(-0.6, -0.4),
          radius: 1.2,
          colors: [
            Color(0xFF1D2845),
            Color(0xFF0F1629),
            Color(0xFF070B16),
          ],
        ),
        border: Border.all(color: const Color(0xFF38BDF8).withValues(alpha: 0.28), width: 1.1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.6),
            blurRadius: 18,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.medication_rounded, size: 16, color: Color(0xFF38BDF8)),
                  SizedBox(width: 6),
                  Text(
                    'Принято йода за день',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      fontFamily: AppFonts.ui,
                    ),
                  ),
                ],
              ),
              Text(
                'Норма: ${data.dailyNorm} мкг',
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.white54,
                  fontFamily: AppFonts.ui,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '${data.taken}',
                style: const TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: -1,
                  height: 1,
                  fontFamily: AppFonts.ui,
                ),
              ),
              const SizedBox(width: 6),
              const Text(
                'мкг',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF38BDF8),
                  fontFamily: AppFonts.ui,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF38BDF8).withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF38BDF8).withValues(alpha: 0.3)),
                ),
                child: Text(
                  '${data.fulfillmentPercent}% от нормы',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF7DD3FC),
                    fontFamily: AppFonts.ui,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Прогресс-бар выполнения
          Stack(
            children: [
              Container(
                height: 7,
                decoration: BoxDecoration(
                  color: Colors.white10,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              FractionallySizedBox(
                widthFactor: (data.fulfillmentPercent / 100.0).clamp(0.0, 1.0),
                child: Container(
                  height: 7,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF0284C7),
                        Color(0xFF38BDF8),
                        Color(0xFF818CF8),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF38BDF8).withValues(alpha: 0.5),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.access_time_rounded, size: 12, color: Colors.white38),
                  const SizedBox(width: 4),
                  Text(
                    'Время приема: ${data.intakeTime}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.white60,
                      fontFamily: AppFonts.ui,
                    ),
                  ),
                ],
              ),
              const Text(
                'Картридж IONA №1',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.white38,
                  fontFamily: AppFonts.ui,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 2-й ключевой блок: на сколько в организме было недостаточно йода (дефицит)
  Widget _buildDeficitCard(IodineDayData data, bool isDeficit) {
    final deficitColor = isDeficit
        ? (data.deficitPercent > 50 ? const Color(0xFFEF4444) : const Color(0xFFF59E0B))
        : const Color(0xFF10B981);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: RadialGradient(
          center: const Alignment(-0.6, -0.4),
          radius: 1.3,
          colors: isDeficit
              ? [
                  const Color(0xFF35120E),
                  const Color(0xFF1E0B08),
                  const Color(0xFF0C0403),
                ]
              : [
                  const Color(0xFF0E2A1F),
                  const Color(0xFF071912),
                  const Color(0xFF030C08),
                ],
        ),
        border: Border.all(
          color: deficitColor.withValues(alpha: 0.35),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.6),
            blurRadius: 18,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    isDeficit ? Icons.warning_amber_rounded : Icons.check_circle_rounded,
                    size: 16,
                    color: deficitColor,
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'Недостаток йода в организме',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      fontFamily: AppFonts.ui,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: deficitColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isDeficit ? 'Дефицит' : 'Оптимально',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: deficitColor,
                    fontFamily: AppFonts.ui,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                isDeficit ? '-${data.deficitMcg}' : '0',
                style: TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.w700,
                  color: deficitColor,
                  letterSpacing: -1,
                  height: 1,
                  fontFamily: AppFonts.ui,
                ),
              ),
              const SizedBox(width: 6),
              const Text(
                'мкг',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white70,
                  fontFamily: AppFonts.ui,
                ),
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    isDeficit
                        ? 'Нехватка: ${data.deficitPercent}%'
                        : 'Дефицит: 0%',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: deficitColor,
                      fontFamily: AppFonts.ui,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Насыщение: ${data.bodySaturation}%',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.white54,
                      fontFamily: AppFonts.ui,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Наглядная шкала дефицита (от критического до нормы)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 6,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFEF4444), // дефицит
                      Color(0xFFF59E0B), // умеренный
                      Color(0xFF10B981), // норма
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 6),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Критический дефицит', style: TextStyle(fontSize: 9.5, color: Colors.white38, fontFamily: AppFonts.ui)),
                  Text('Умеренный', style: TextStyle(fontSize: 9.5, color: Colors.white38, fontFamily: AppFonts.ui)),
                  Text('Баланс в норме', style: TextStyle(fontSize: 9.5, color: Color(0xFF34D399), fontFamily: AppFonts.ui)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 3-й блок: почасовой график усвоения
  Widget _buildHourlyAbsorptionCard(IodineDayData data) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const RadialGradient(
          center: Alignment(-0.6, -0.6),
          radius: 1.3,
          colors: [
            Color(0xFF191428),
            Color(0xFF0F0B18),
            Color(0xFF07050C),
          ],
        ),
        border: Border.all(color: Colors.white10, width: 1.1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Профиль усвоения по часам',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  fontFamily: AppFonts.ui,
                ),
              ),
              Text(
                '24 ч мониторинг',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.white38,
                  fontFamily: AppFonts.ui,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 56,
            child: CustomPaint(
              size: const Size(double.infinity, 56),
              painter: _AbsorptionCurvePainter(hasTaken: data.hasIntake),
            ),
          ),
          const SizedBox(height: 8),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('00:00', style: TextStyle(fontSize: 10, color: Colors.white38, fontFamily: AppFonts.ui)),
              Text('06:00', style: TextStyle(fontSize: 10, color: Colors.white38, fontFamily: AppFonts.ui)),
              Text('08:30 (Прием)', style: TextStyle(fontSize: 10, color: Color(0xFFC4B5FD), fontWeight: FontWeight.w600, fontFamily: AppFonts.ui)),
              Text('14:00', style: TextStyle(fontSize: 10, color: Colors.white38, fontFamily: AppFonts.ui)),
              Text('20:00', style: TextStyle(fontSize: 10, color: Colors.white38, fontFamily: AppFonts.ui)),
            ],
          ),
        ],
      ),
    );
  }

  // 4-й блок: рекомендация IONA
  Widget _buildRecommendationCard(IodineDayData data, bool isOptimal) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: const Color(0xFF141418),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF8B5CF6).withValues(alpha: 0.15),
            ),
            child: const Icon(Icons.tips_and_updates_outlined, size: 18, color: Color(0xFFC4B5FD)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Рекомендация IONA Health',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    fontFamily: AppFonts.ui,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isOptimal
                      ? 'Суточная потребность щитовидной железы полностью удовлетворена (150 мкг). Энергетический метаболизм в норме. Следующая запланированная доза завтра утром.'
                      : 'В этот день организм испытывал дефицит йода (-${data.deficitMcg} мкг). Для поддержания тиреоидных гормонов и концентрации рекомендуется не пропускать следующий плановый сеанс.',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Colors.white70,
                    height: 1.4,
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

class _AbsorptionCurvePainter extends CustomPainter {
  final bool hasTaken;

  _AbsorptionCurvePainter({required this.hasTaken});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Сетка
    final gridPaint = Paint()
      ..color = Colors.white10
      ..strokeWidth = 1.0;
    canvas.drawLine(Offset(0, h), Offset(w, h), gridPaint);
    canvas.drawLine(Offset(0, h * 0.5), Offset(w, h * 0.5), gridPaint);

    final path = Path();
    if (hasTaken) {
      // Плавная кривая с пиком после приема
      path.moveTo(0, h * 0.7);
      path.cubicTo(w * 0.25, h * 0.7, w * 0.35, h * 0.15, w * 0.45, h * 0.1);
      path.cubicTo(w * 0.65, h * 0.05, w * 0.85, h * 0.45, w, h * 0.55);
    } else {
      // Пониженная прямая линия при пропуске
      path.moveTo(0, h * 0.75);
      path.lineTo(w, h * 0.85);
    }

    final strokePaint = Paint()
      ..shader = LinearGradient(
        colors: hasTaken
            ? [
                const Color(0xFF38BDF8),
                const Color(0xFF8B5CF6),
                const Color(0xFFC4B5FD),
              ]
            : [
                const Color(0xFFEF4444),
                const Color(0xFF991B1B),
              ],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, strokePaint);

    // Заливка градиентом под кривой
    final fillPath = Path.from(path)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          (hasTaken ? const Color(0xFF8B5CF6) : const Color(0xFFEF4444)).withValues(alpha: 0.25),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.fill;

    canvas.drawPath(fillPath, fillPaint);

    // Пиковая точка приема
    if (hasTaken) {
      final peak = Offset(w * 0.45, h * 0.1);
      canvas.drawCircle(peak, 5, Paint()..color = Colors.white);
      canvas.drawCircle(peak, 8, Paint()..color = const Color(0xFF8B5CF6).withValues(alpha: 0.4));
    }
  }

  @override
  bool shouldRepaint(covariant _AbsorptionCurvePainter oldDelegate) =>
      oldDelegate.hasTaken != hasTaken;
}
