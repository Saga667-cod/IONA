import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/fade_in_up.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late final PageController _pageController;
  late final AnimationController _ambient;
  int _currentPage = 0;

  static const _slides = [
    (
      title: 'Умная спирометрия I-1',
      subtitle:
          'Контроль емкости легких, скорости выдоха и персонализированные тренировки дыхания.',
      tag: 'СПИРОМЕТРИЯ • I-1',
      metric: '3.3 L',
      metricUnit: 'Объем легких',
      gradient: AppGradients.mainCard,
      glow: Color(0xFFDC328C),
      icon: Icons.air_rounded,
    ),
    (
      title: 'Биобаланс и йод',
      subtitle:
          'Мониторинг курса насыщения йодом, суточные дозы и статус картриджа дозатора.',
      tag: 'БИОБАЛАНС • ЙОД',
      metric: '150 мкг',
      metricUnit: 'Суточная норма',
      gradient: AppGradients.blueCard,
      glow: Color(0xFF0EA5E9),
      icon: Icons.science_outlined,
    ),
    (
      title: 'Глюкоза и биометрия',
      subtitle:
          'Интеграция сенсора сахара, отслеживание 4 суточных доз и времени в целевом балансе.',
      tag: 'САХАР • ГЛЮКОЗА',
      metric: '92 мг/дл',
      metricUnit: 'В целевой норме',
      gradient: AppGradients.yellowCard,
      glow: Color(0xFFEAB308),
      icon: Icons.water_drop_rounded,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _ambient = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _ambient.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentSlide = _slides[_currentPage];

    return Scaffold(
      backgroundColor: AppColors.bgBlack,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 6),
                  // Dynamic Island в стиле IONA
                  FadeInUp(
                    delay: const Duration(milliseconds: 50),
                    child: Center(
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
                              color: currentSlide.glow.withValues(alpha: 0.25),
                              blurRadius: 14,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: currentSlide.glow,
                                boxShadow: [
                                  BoxShadow(
                                    color: currentSlide.glow,
                                    blurRadius: 6,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'IONA • ECOSYSTEM',
                              style: TextStyle(
                                fontSize: 10.5,
                                letterSpacing: 1.2,
                                fontWeight: FontWeight.w700,
                                color: Colors.white70,
                                fontFamily: AppFonts.ui,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Верхний бар с кнопкой быстрого демо
                  FadeInUp(
                    delay: const Duration(milliseconds: 80),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFF16161A),
                                border: Border.all(color: Colors.white24, width: 1),
                              ),
                              child: const Icon(
                                Icons.grain_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Text(
                              'IONA',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 2.2,
                                color: Colors.white,
                                fontFamily: AppFonts.ui,
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () =>
                              Navigator.of(context).pushReplacementNamed('/home'),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFF141418),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.white12),
                            ),
                            child: const Row(
                              children: [
                                Text(
                                  'Демо ↗',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white70,
                                    fontFamily: AppFonts.ui,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Центральная интерактивная витрина карточек в фирменном стиле IONA
                  FadeInUp(
                    delay: const Duration(milliseconds: 140),
                    child: SizedBox(
                      height: 250,
                      child: PageView.builder(
                        controller: _pageController,
                        onPageChanged: (i) => setState(() => _currentPage = i),
                        itemCount: _slides.length,
                        itemBuilder: (context, idx) {
                          final item = _slides[idx];
                          return AnimatedBuilder(
                            animation: _ambient,
                            builder: (context, _) => Container(
                              margin: const EdgeInsets.symmetric(horizontal: 6),
                              decoration: BoxDecoration(
                                gradient: item.gradient,
                                borderRadius: BorderRadius.circular(28),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.22),
                                  width: 1.0,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: item.glow.withValues(
                                        alpha: 0.25 + 0.15 * _ambient.value),
                                    blurRadius: 32,
                                    offset: const Offset(0, 12),
                                  ),
                                ],
                              ),
                              padding: const EdgeInsets.all(22),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withValues(alpha: 0.35),
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(
                                            color: Colors.white.withValues(alpha: 0.2),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(item.icon,
                                                size: 13, color: Colors.white),
                                            const SizedBox(width: 5),
                                            Text(
                                              item.tag,
                                              style: const TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                                letterSpacing: 0.8,
                                                color: Colors.white,
                                                fontFamily: AppFonts.ui,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        width: 10,
                                        height: 10,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Colors.white,
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.white.withValues(alpha: 0.8),
                                              blurRadius: 8,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  Center(
                                    child: Column(
                                      children: [
                                        Text(
                                          item.metric,
                                          style: const TextStyle(
                                            fontSize: 44,
                                            height: 1,
                                            letterSpacing: 2,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                            fontFamily: AppFonts.dots,
                                            shadows: [
                                              Shadow(
                                                  color: Colors.black54,
                                                  blurRadius: 16),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          item.metricUnit,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.white.withValues(alpha: 0.8),
                                            fontFamily: AppFonts.ui,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'IONA HEALTH CORE',
                                        style: TextStyle(
                                          fontSize: 10,
                                          letterSpacing: 1.2,
                                          color: Colors.white54,
                                          fontFamily: AppFonts.ui,
                                        ),
                                      ),
                                      Icon(
                                        Icons.arrow_forward_rounded,
                                        color: Colors.white.withValues(alpha: 0.6),
                                        size: 16,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Индикаторы пагинации слайдов
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _slides.length,
                      (index) => GestureDetector(
                        onTap: () => _pageController.animateToPage(
                          index,
                          duration: const Duration(milliseconds: 320),
                          curve: Curves.easeOutCubic,
                        ),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: _currentPage == index ? 22 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: _currentPage == index
                                ? currentSlide.glow
                                : Colors.white24,
                            borderRadius: BorderRadius.circular(3),
                            boxShadow: _currentPage == index
                                ? [
                                    BoxShadow(
                                      color: currentSlide.glow.withValues(alpha: 0.6),
                                      blurRadius: 6,
                                    ),
                                  ]
                                : null,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Текстовое описание
                  FadeInUp(
                    delay: const Duration(milliseconds: 190),
                    child: Column(
                      children: [
                        Text(
                          currentSlide.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: -0.3,
                            fontFamily: AppFonts.ui,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            currentSlide.subtitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13.5,
                              color: Colors.white.withValues(alpha: 0.65),
                              height: 1.4,
                              fontFamily: AppFonts.ui,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Кнопки действий в стиле IONA (темные неоновые капсулы)
                  FadeInUp(
                    delay: const Duration(milliseconds: 240),
                    child: GestureDetector(
                      onTap: () {
                        Navigator.of(context).pushNamed('/login');
                      },
                      child: Container(
                        height: 54,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              Color(0xFF1E293B),
                              Color(0xFF0F172A),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(27),
                          border: Border.all(
                            color: const Color(0xFF38BDF8).withValues(alpha: 0.5),
                            width: 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF38BDF8).withValues(alpha: 0.2),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'Войти в аккаунт IONA',
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                fontFamily: AppFonts.ui,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              width: 28,
                              height: 28,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xFF38BDF8),
                              ),
                              child: const Icon(
                                Icons.arrow_forward_rounded,
                                size: 16,
                                color: Color(0xFF0B1220),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  FadeInUp(
                    delay: const Duration(milliseconds: 280),
                    child: GestureDetector(
                      onTap: () {
                        Navigator.of(context).pushNamed('/register');
                      },
                      child: Container(
                        height: 52,
                        decoration: BoxDecoration(
                          color: const Color(0xFF121216),
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.16),
                            width: 1.1,
                          ),
                        ),
                        child: const Center(
                          child: Text(
                            'Создать новый профиль',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                              color: Colors.white70,
                              fontFamily: AppFonts.ui,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
