import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../models/news_article.dart';
import '../theme/app_theme.dart';
import '../widgets/fade_in_up.dart';
import '../widgets/weather_mini_card.dart';
import '../widgets/news_mini_card.dart';
import '../widgets/home_tabs.dart';
import 'news_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  int _currentIdx = 0;

  late final PageController _pageController;
  late final AnimationController _glow;

  static const _titles = [
    'Lung Capacity',
    'Iodine Tracker',
    'Weather Forecast',
    'Sugar & Glucose',
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 1.0);
    _glow = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _glow.dispose();
    super.dispose();
  }

  void _navTo(String route) {
    Navigator.of(context).pushNamed(route);
  }

  void _onPageChanged(int i) => setState(() => _currentIdx = i);

  void _selectCard(int idx) {
    if (idx != _currentIdx) {
      _pageController.animateToPage(
        idx,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Widget _buildCurrentTabSection(int idx) {
    switch (idx) {
      case 1:
        // Синяя карточка: страница Йода
        return HomeIodineTab(
          pulse: _glow,
          onOpenFull: () => _navTo('/iodine'),
        );
      case 2:
        // Красная карточка: страница Погоды
        return HomeWeatherTab(
          pulse: _glow,
          onOpenFull: () => _navTo('/weather'),
        );
      case 3:
        // Желтая карточка: страница Сахара
        return HomeSugarTab(
          pulse: _glow,
          onOpenFull: () => _navTo('/sugar'),
        );
      case 0:
      default:
        // Фиолетовая карточка: Главная (Home / Спирометрия)
        return _buildHomeDefaultTab();
    }
  }

  Widget _buildHomeDefaultTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WeatherMiniCard(
          temp: 19,
          status: 'Fair',
          location: 'Astana',
          onTap: () => _selectCard(2),
        ),
        const SizedBox(height: 14),
        _HomeTelemetryRow(
          onTapIodine: () => _selectCard(1),
          onTapSugar: () => _selectCard(3),
        ),
        const SizedBox(height: 20),
        _HomeNewsSection(
          articles: NewsArticle.sampleArticles,
          onViewAll: () => _navTo('/news'),
          onArticleTap: (article) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) =>
                    NewsDetailScreen(article: article),
              ),
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgBlack,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),
                FadeInUp(
                  delay: const Duration(milliseconds: 90),
                  child: _Topbar(
                    onMenu: () => _navTo('/profile'),
                    onLongPressMenu: () => _showAppMenu(context),
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  height: 315,
                  child: _Carousel(
                    controller: _pageController,
                    glow: _glow,
                    currentIdx: _currentIdx,
                    onPageChanged: _onPageChanged,
                    onCardTap: (idx) {
                      if (idx != _currentIdx) {
                        _selectCard(idx);
                      } else {
                        if (idx == 0) _navTo('/setup');
                        if (idx == 1) _navTo('/iodine');
                        if (idx == 2) _navTo('/weather');
                        if (idx == 3) _navTo('/sugar');
                      }
                    },
                  ),
                ),
                const SizedBox(height: 14),
                FadeInUp(
                  delay: const Duration(milliseconds: 290),
                  child: _CarouselFooter(
                    title: _titles[_currentIdx],
                    currentIdx: _currentIdx,
                    count: 4,
                    onDotTap: (i) => _pageController.animateToPage(
                      i,
                      duration: const Duration(milliseconds: 380),
                      curve: Curves.easeOutCubic,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                // Динамическая секция страницы, меняющаяся синхронно с каруселью карт
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 320),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: KeyedSubtree(
                    key: ValueKey<int>(_currentIdx),
                    child: _buildCurrentTabSection(_currentIdx),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    ),
  ),
);
}

  void _showAppMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFF141418),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            border: Border(
              top: BorderSide(color: Color(0xFF2A2A32), width: 1.2),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Разделы IONA',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        fontFamily: AppFonts.ui,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: Colors.white70),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _MenuItem(
                  icon: Icons.person_rounded,
                  color: const Color(0xFF38BDF8),
                  title: 'Мой профиль (My page)',
                  subtitle: 'IONA ID, безопасность, 2FA и аккаунт',
                  onTap: () {
                    Navigator.pop(ctx);
                    _navTo('/profile');
                  },
                ),
                _MenuItem(
                  icon: Icons.newspaper_rounded,
                  color: AppColors.accentOrange,
                  title: 'Новости здравоохранения & IONA',
                  subtitle: 'Свежие публикации, исследования и обновления',
                  onTap: () {
                    Navigator.pop(ctx);
                    _navTo('/news');
                  },
                ),
                _MenuItem(
                  icon: Icons.calendar_month_rounded,
                  color: const Color(0xFF8B5CF6),
                  title: 'Календарь приема йода',
                  subtitle: 'Трекинг курса и статистика за месяц',
                  onTap: () {
                    Navigator.pop(ctx);
                    _navTo('/calendar');
                  },
                ),
                _MenuItem(
                  icon: Icons.cloud_outlined,
                  color: const Color(0xFF0284C7),
                  title: 'Погода и микроклимат',
                  subtitle: 'Влажность, температура и солнце',
                  onTap: () {
                    Navigator.pop(ctx);
                    _navTo('/weather');
                  },
                ),
                _MenuItem(
                  icon: Icons.water_drop_rounded,
                  color: const Color(0xFFEAB308),
                  title: 'Сахар и дозы глюкозы',
                  subtitle: 'Инсулин, 3 дозы сахара • (Пока закрыта)',
                  onTap: () {
                    Navigator.pop(ctx);
                    _navTo('/sugar');
                  },
                ),
                _MenuItem(
                  icon: Icons.timer_outlined,
                  color: const Color(0xFF10B981),
                  title: 'Настройки таймера дыхания',
                  subtitle: 'Интервалы оповещений и калибровка',
                  onTap: () {
                    Navigator.pop(ctx);
                    _navTo('/setup');
                  },
                ),
                _MenuItem(
                  icon: Icons.bluetooth_searching_rounded,
                  color: const Color(0xFF38BDF8),
                  title: 'Трубочка IONA I-1',
                  subtitle: 'Сопряжение и статус Bluetooth BLE',
                  onTap: () {
                    Navigator.pop(ctx);
                    _navTo('/connect');
                  },
                ),
                _MenuItem(
                  icon: Icons.logout_rounded,
                  color: const Color(0xFF94A3B8),
                  title: 'Сменить пользователя',
                  subtitle: 'Выйти на экран приветствия и входа',
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.of(context).pushReplacementNamed('/welcome');
                  },
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Topbar extends StatelessWidget {
  const _Topbar({
    required this.onMenu,
    this.onLongPressMenu,
  });

  final VoidCallback onMenu;
  final VoidCallback? onLongPressMenu;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const SizedBox(width: 50),
        const Text(
          'IONA',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
            color: Colors.white,
            fontFamily: AppFonts.ui,
          ),
        ),
        _CircleButton(
          onPressed: onMenu,
          onLongPress: onLongPressMenu,
          icon: Icons.more_horiz_rounded,
          size: 24,
        ),
      ],
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.onPressed,
    required this.icon,
    required this.size,
    this.onLongPress,
  });

  final VoidCallback onPressed;
  final VoidCallback? onLongPress;
  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.circleBtn,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onPressed,
        onLongPress: onLongPress,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 50,
          height: 50,
          child: Icon(icon, color: Colors.white, size: size),
        ),
      ),
    );
  }
}

class _Carousel extends StatefulWidget {
  const _Carousel({
    required this.controller,
    required this.glow,
    required this.currentIdx,
    required this.onPageChanged,
    required this.onCardTap,
  });

  final PageController controller;
  final Animation<double> glow;
  final int currentIdx;
  final void Function(int) onPageChanged;
  final void Function(int) onCardTap;

  @override
  State<_Carousel> createState() => _CarouselState();
}

class _CarouselState extends State<_Carousel> {
  @override
  Widget build(BuildContext context) {
    final cards = _CarouselState.items;

    return ScrollConfiguration(
      behavior: const _AppScrollBehavior(),
      child: PageView.builder(
        controller: widget.controller,
        onPageChanged: widget.onPageChanged,
        physics: const BouncingScrollPhysics(),
        itemCount: cards.length,
        itemBuilder: (context, i) {
          final spec = cards[i];
          return AnimatedBuilder(
            animation: widget.controller,
            builder: (context, child) => _CarouselPageTransform(
              page: _pageFor(i),
              child: child!,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 2),
              child: _CarouselCard(
                spec: spec,
                isActive: i == widget.currentIdx,
                glow: widget.glow,
                onTap: () => widget.onCardTap(i),
              ),
            ),
          );
        },
      ),
    );
  }

  double _pageFor(int i) {
    if (!widget.controller.hasClients) return 0;
    try {
      final v = widget.controller.page ?? widget.currentIdx.toDouble();
      return (v - i).clamp(-1.0, 1.0);
    } catch (_) {
      return 0;
    }
  }

  static const items = [
    _CardSpec(
      label: 'Reminder',
      date: 'On',
      value: '3.3',
      unit: 'Liter • Норма',
      gradient: AppGradients.mainCard,
      glow: Color(0xFFE11877),
    ),
    _CardSpec(
      label: 'Iodine Sensor',
      date: '53 • I',
      value: '150',
      unit: 'мкг • Суточная норма',
      gradient: AppGradients.blueCard,
      glow: Color(0xFF059669),
      isIodine: true,
    ),
    _CardSpec(
      label: 'Weather & Wind',
      date: 'Live • +24°',
      value: '+24°',
      unit: 'Астана · Чистый воздух',
      gradient: AppGradients.midnightCobaltWeatherCard,
      glow: Color(0xFF3B82F6),
      isWeather: true,
    ),
    _CardSpec(
      label: 'Average Glucose',
      date: 'Норма',
      value: '92',
      unit: 'мг/дл • В диапазоне',
      gradient: AppGradients.yellowCard,
      glow: Color(0xFFF43F5E),
      isSugar: true,
    ),
  ];
}

class _AppScrollBehavior extends MaterialScrollBehavior {
  const _AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
        PointerDeviceKind.touch,
        PointerDeviceKind.stylus,
        PointerDeviceKind.invertedStylus,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.mouse,
      };
}

class _CarouselPageTransform extends StatelessWidget {
  const _CarouselPageTransform({required this.page, required this.child});

  final double page;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final abs = page.abs().clamp(0.0, 1.0);
    final opacity = (1.0 - abs * 0.45).clamp(0.0, 1.0);

    return Opacity(
      opacity: opacity,
      child: child,
    );
  }
}

class _CardSpec {
  final String label;
  final String date;
  final String value;
  final String unit;
  final Gradient gradient;
  final Color glow;
  final bool isSugar;
  final bool isIodine;
  final bool isWeather;

  const _CardSpec({
    required this.label,
    required this.date,
    required this.value,
    required this.unit,
    required this.gradient,
    required this.glow,
    this.isSugar = false,
    this.isIodine = false,
    this.isWeather = false,
  });
}

class _CardTickRuler extends StatelessWidget {
  const _CardTickRuler({this.accentColor = const Color(0xFFFAB539)});

  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 22,
      width: 220,
      child: ShaderMask(
        shaderCallback: (rect) => const LinearGradient(
          colors: [
            Colors.transparent,
            Colors.white,
            Colors.white,
            Colors.transparent,
          ],
          stops: [0.0, 0.15, 0.85, 1.0],
        ).createShader(rect),
        blendMode: BlendMode.dstIn,
        child: CustomPaint(
          size: const Size(220, 22),
          painter: _TickRulerPainter(accentColor: accentColor),
        ),
      ),
    );
  }
}

class _TickRulerPainter extends CustomPainter {
  const _TickRulerPainter({required this.accentColor});

  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    const int count = 27;
    final double step = size.width / (count - 1);
    final int centerIdx = count ~/ 2;

    final paintNormal = Paint()
      ..color = Colors.white.withValues(alpha: 0.42)
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round;

    final paintMajor = Paint()
      ..color = Colors.white.withValues(alpha: 0.75)
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;

    final paintCenter = Paint()
      ..color = accentColor
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < count; i++) {
      final double x = i * step;
      double h;
      Paint p;

      if (i == centerIdx) {
        h = 16.0;
        p = paintCenter;
      } else if (i % 5 == 0) {
        h = 11.0;
        p = paintMajor;
      } else {
        h = 6.5;
        p = paintNormal;
      }

      final double y1 = (size.height - h) / 2;
      final double y2 = y1 + h;
      canvas.drawLine(Offset(x, y1), Offset(x, y2), p);
    }
  }

  @override
  bool shouldRepaint(covariant _TickRulerPainter oldDelegate) =>
      oldDelegate.accentColor != accentColor;
}

class _CarouselCard extends StatelessWidget {
  const _CarouselCard({
    required this.spec,
    required this.isActive,
    required this.glow,
    required this.onTap,
  });

  final _CardSpec spec;
  final bool isActive;
  final Animation<double> glow;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedBuilder(
        animation: glow,
        builder: (context, _) {
          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isActive ? 0.55 : 0.35),
                  blurRadius: isActive ? 28 : 16,
                  offset: Offset(0, isActive ? 12 : 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Stack(
                children: [
                  // Чистый фоновый радиальный апертурный градиент
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: spec.gradient,
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.22),
                          width: 1.0,
                        ),
                      ),
                    ),
                  ),

                  // Контент карточки
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Верхняя строка
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              spec.label,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                                fontFamily: AppFonts.ui,
                                shadows: [
                                  Shadow(
                                    color: Colors.black38,
                                    blurRadius: 4,
                                    offset: Offset(0, 1),
                                  ),
                                ],
                              ),
                            ),
                            if (spec.isIodine)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
                                decoration: BoxDecoration(
                                  color: const Color(0x8C091C12),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: Colors.white24, width: 0.8),
                                ),
                                child: const Text(
                                  '53 • I',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    fontFamily: AppFonts.ui,
                                  ),
                                ),
                              )
                            else if (spec.isSugar)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
                                decoration: BoxDecoration(
                                  color: const Color(0x8C330412),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: Colors.white24, width: 0.8),
                                ),
                                child: const Text(
                                  '92 мг/дл',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    fontFamily: AppFonts.ui,
                                  ),
                                ),
                              )
                            else if (spec.isWeather)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
                                decoration: BoxDecoration(
                                  color: const Color(0x8C0B1E5C),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: Colors.white24, width: 0.8),
                                ),
                                child: const Text(
                                  'Live • Ясно',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    fontFamily: AppFonts.ui,
                                  ),
                                ),
                              )
                            else
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                                decoration: BoxDecoration(
                                  color: const Color(0x8C28031E),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: Colors.white24, width: 0.8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text(
                                      'On',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                        fontFamily: AppFonts.ui,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Container(
                                      width: 14,
                                      height: 14,
                                      decoration: const BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),

                        const Spacer(),

                        // Центр: крупный точечный показатель в глубокой апертуре + шкала
                        Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                spec.value,
                                style: const TextStyle(
                                  fontFamily: AppFonts.dots,
                                  fontSize: 54,
                                  letterSpacing: 3,
                                  color: Colors.white,
                                  height: 1.0,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black45,
                                      blurRadius: 8,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                spec.unit,
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white.withValues(alpha: 0.88),
                                  fontFamily: AppFonts.ui,
                                ),
                              ),
                              const SizedBox(height: 14),
                              _CardTickRuler(
                                accentColor: spec.isIodine
                                    ? const Color(0xFF10B981)
                                    : (spec.isSugar
                                        ? const Color(0xFFF43F5E)
                                        : (spec.isWeather
                                            ? const Color(0xFF60A5FA)
                                            : const Color(0xFFFAB539))),
                              ),
                            ],
                          ),
                        ),

                        const Spacer(),

                        // Нижняя минималистичная кнопка-капсула
                        Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                            decoration: BoxDecoration(
                              color: spec.isIodine
                                  ? const Color(0x8C091C12)
                                  : (spec.isSugar
                                      ? const Color(0x8C330412)
                                      : (spec.isWeather
                                          ? const Color(0x8C0B1E5C)
                                          : const Color(0x8C28031E))),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.28),
                                width: 0.9,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  spec.isIodine
                                      ? 'Дневник йода'
                                      : (spec.isSugar
                                          ? 'Анализ сахара'
                                          : (spec.isWeather
                                              ? 'Прогноз погоды'
                                              : 'Календарь и отчет')),
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                    fontFamily: AppFonts.ui,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  width: 18,
                                  height: 18,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.arrow_outward_rounded,
                                    size: 12,
                                    color: spec.isIodine
                                        ? const Color(0xFF091C12)
                                        : (spec.isSugar
                                            ? const Color(0xFF330412)
                                            : (spec.isWeather
                                                ? const Color(0xFF0B1E5C)
                                                : const Color(0xFF28031E))),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CarouselFooter extends StatelessWidget {
  const _CarouselFooter({
    required this.title,
    required this.currentIdx,
    required this.count,
    required this.onDotTap,
  });

  final String title;
  final int currentIdx;
  final int count;
  final void Function(int) onDotTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.3),
                end: Offset.zero,
              ).animate(anim),
              child: child,
            ),
          ),
          child: Text(
            title,
            key: ValueKey(title),
            style: AppFonts.textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (int i = 0; i < count; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeInOutCubic,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == currentIdx ? 16 : 6,
                height: i == currentIdx ? 6 : 5,
                decoration: BoxDecoration(
                  color: i == currentIdx
                      ? Colors.white
                      : AppColors.dotInactive,
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: [
                    BoxShadow(
                      color: i == currentIdx
                          ? Colors.white.withValues(alpha: 0.8)
                          : Colors.transparent,
                      blurRadius: i == currentIdx ? 6 : 0,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _StreakCard extends StatefulWidget {
  const _StreakCard({
    required this.days,
    required this.progress,
    required this.onChanged,
  });

  final int days;
  final double progress;
  final void Function(double) onChanged;

  @override
  State<_StreakCard> createState() => _StreakCardState();
}

class _StreakCardState extends State<_StreakCard>
    with TickerProviderStateMixin {
  static const _dashCount = 16;
  late double _localProgress = widget.progress;
  late final AnimationController _popIn;
  late final AnimationController _thumbPulse;

  @override
  void initState() {
    super.initState();
    _popIn = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
    _thumbPulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _popIn.dispose();
    _thumbPulse.dispose();
    super.dispose();
  }

  double _dashProgress(int i) {
    final t = _popIn.value;
    final start = i / _dashCount;
    final end = (i + 1) / _dashCount;
    return ((t - start) / (end - start)).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return AnimatedBuilder(
          animation: _thumbPulse,
          builder: (context, _) {
            return Container(
              height: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: AppGradients.streakCard,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.streakThumb.withValues(
                        alpha: 0.05 + _thumbPulse.value * 0.04),
                    blurRadius: 18,
                  ),
                ],
              ),
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Daily Streak',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                      letterSpacing: -0.2,
                      fontFamily: AppFonts.ui,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '${widget.days}',
                        style: const TextStyle(
                          fontSize: 38,
                          fontWeight: FontWeight.w500,
                          letterSpacing: -1,
                          color: Colors.white,
                          fontFamily: AppFonts.ui,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'Days',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textDim,
                          fontFamily: AppFonts.ui,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  GestureDetector(
                    onHorizontalDragStart: (details) {
                      final raw = (details.localPosition.dx / (width - 8))
                          .clamp(0.0, 1.0);
                      setState(() => _localProgress = raw);
                      widget.onChanged(raw);
                    },
                    onHorizontalDragUpdate: (details) {
                      final raw = (details.localPosition.dx / (width - 8))
                          .clamp(0.0, 1.0);
                      setState(() => _localProgress = raw);
                      widget.onChanged(raw);
                    },
                    child: SizedBox(
                      height: 30,
                      child: Stack(
                        alignment: Alignment.centerLeft,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              for (int i = 0; i < _dashCount; i++)
                                _dash(i),
                            ],
                          ),
                          Positioned(
                            left: ((width - 8) * _localProgress)
                                .clamp(0.0, width - 8),
                            child: AnimatedBuilder(
                              animation: _thumbPulse,
                              builder: (context, _) {
                                final s = 1 + _thumbPulse.value * 0.15;
                                return Transform.scale(
                                  scale: s,
                                  child: Container(
                                    width: 3,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      color: AppColors.streakThumb,
                                      borderRadius: BorderRadius.circular(2),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.streakThumb
                                              .withValues(
                                                  alpha: 0.5 +
                                                      _thumbPulse.value * 0.5),
                                           blurRadius: (6 +
                                               _thumbPulse.value * 8).clamp(0.0, 50.0),
                                           spreadRadius:
                                               (_thumbPulse.value * 2).clamp(0.0, 20.0),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _dash(int i) {
    final on = i < (_localProgress * _dashCount).round();
    final pop = Curves.easeOutBack.transform(
        _dashProgress(i).clamp(0.0, 1.0));
    final scale = 0.4 + 0.6 * pop;
    final visible = ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 4,
        height: 4,
        decoration: BoxDecoration(
          color: on ? const Color(0xFFD1D1D6) : const Color(0xFF26262A),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
    return Transform.scale(
      scale: scale,
      child: Opacity(
        opacity: pop.clamp(0.0, 1.0),
        child: visible,
      ),
    );
  }
}

class _BreathVolumeCard extends StatefulWidget {
  const _BreathVolumeCard({
    required this.value,
    required this.inhaling,
    required this.onTap,
  });

  final double value;
  final bool inhaling;
  final VoidCallback onTap;

  @override
  State<_BreathVolumeCard> createState() => _BreathVolumeCardState();
}

class _BreathVolumeCardState extends State<_BreathVolumeCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat(reverse: true);
  late double _prevValue = widget.value;

  @override
  void didUpdateWidget(covariant _BreathVolumeCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _prevValue = oldWidget.value;
    }
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _breath,
        builder: (context, _) {
          final v = _breath.value;
          // Base "breathing" settle, plus strong inhale growth
          final scaleY = widget.inhaling
              ? 1.12 + v * 0.22
              : 0.94 + v * 0.08;
          final glow = widget.inhaling
              ? 0.15 + v * 0.25
              : 0.05 + v * 0.06;
          return Container(
            height: 170,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: AppGradients.volumeCard,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFD83D1C).withValues(alpha: glow),
                  blurRadius: 24,
                ),
                const BoxShadow(
                  color: Color(0x14FFFFFF),
                  spreadRadius: 1,
                ),
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Breath Volume',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                          fontFamily: AppFonts.ui,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          TweenAnimationBuilder<double>(
                            tween: Tween(
                              begin: _prevValue,
                              end: widget.value,
                            ),
                            duration: const Duration(milliseconds: 400),
                            curve: Curves.easeOutCubic,
                            builder: (context, val, _) => Text(
                              val.toStringAsFixed(1),
                              style: const TextStyle(
                                fontSize: 30,
                                letterSpacing: 2,
                                color: Colors.white,
                                height: 1,
                                fontFamily: AppFonts.dots,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            'L',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: Colors.white70,
                              fontFamily: AppFonts.ui,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 4,
                  child: Transform.scale(
                    scale: scaleY.clamp(0.4, 1.6),
                    alignment: Alignment.bottomCenter,
                    child: AnimatedBuilder(
                      animation: _breath,
                      builder: (context, _) => CustomPaint(
                        size: const Size(120, 62),
                        painter: _ArcPainter(
                          phase: _breath.value,
                          inhaling: widget.inhaling,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  final double phase;
  final bool inhaling;

  _ArcPainter({required this.phase, required this.inhaling});

  @override
  void paint(Canvas canvas, Size size) {
    final baseLine = Paint()
      ..color = Colors.white.withValues(alpha: 0.25)
      ..strokeWidth = 1.5;

    final dotPaint = Paint()..color = Colors.white;

    // Baseline dashed
    final dash = 2 * phase;
    for (double x = 0; x < size.width; x += 5) {
      canvas.drawLine(
        Offset(x, 54),
        Offset(x + 2.5 + dash, 54),
        baseLine,
      );
    }

    // Path: bump like two arcs
    final path = Path()
      ..moveTo(6, 54)
      ..cubicTo(34, 54 - 22, 52, 54 - 8, 60, 54)
      ..cubicTo(74, 54 - 30, 100, 54 - 12, 114, 54);

    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = inhaling ? 2.4 : 2
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.55 + phase * 0.45);

    canvas.drawPath(path, arcPaint);

    // Pulsing nodes along the path
    final metrics = path.computeMetrics().first;
    const nodes = [3.5, 2.0, 3.5, 2.6];
    for (int i = 0; i < nodes.length; i++) {
      final t = (phase + i * 0.25) % 1.0;
      final p = metrics.getTangentForOffset(t * metrics.length);
      if (p != null) {
        canvas.drawCircle(
          p.position,
          nodes[i] * (0.8 + phase * 0.5),
          dotPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ArcPainter oldDelegate) =>
      oldDelegate.phase != phase || oldDelegate.inhaling != inhaling;
}

class _HomeNewsSection extends StatelessWidget {
  final List<NewsArticle> articles;
  final VoidCallback onViewAll;
  final void Function(NewsArticle) onArticleTap;

  const _HomeNewsSection({
    required this.articles,
    required this.onViewAll,
    required this.onArticleTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.accentOrange.withValues(alpha:0.16),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.newspaper_rounded,
                    color: AppColors.accentOrange,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Новости здоровья',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                    color: Colors.white,
                    fontFamily: AppFonts.ui,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withValues(alpha:0.18),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFF10B981).withValues(alpha:0.4),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 5,
                        height: 5,
                        decoration: const BoxDecoration(
                          color: Color(0xFF10B981),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        'LIVE',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF10B981),
                          letterSpacing: 0.5,
                          fontFamily: AppFonts.ui,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            InkWell(
              onTap: onViewAll,
              borderRadius: BorderRadius.circular(8),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Row(
                  children: [
                    Text(
                      'Все новости',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.blueGlow,
                        fontFamily: AppFonts.ui,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 11,
                      color: AppColors.blueGlow,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 126,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: articles.length + 1,
            separatorBuilder: (context, index) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              if (index == articles.length) {
                return _ViewAllNewsCard(
                  totalCount: articles.length,
                  onTap: onViewAll,
                );
              }
              final article = articles[index];
              return _HomeNewsCard(
                article: article,
                onTap: () => onArticleTap(article),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _HomeTelemetryRow extends StatelessWidget {
  final VoidCallback onTapIodine;
  final VoidCallback onTapSugar;

  const _HomeTelemetryRow({
    required this.onTapIodine,
    required this.onTapSugar,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Left: Iodine Level
        Expanded(
          child: _TelemetryCard(
            label: 'ДНЕВНИК ЙОДА',
            value: '150',
            unit: 'мкг',
            subtitle: '98% норма дня',
            status: 'Активен',
            gradient: AppGradients.blueCard,
            accentColor: const Color(0xFF10B981),
            onTap: onTapIodine,
          ),
        ),
        const SizedBox(width: 10),
        // Right: Average Glucose
        Expanded(
          child: _TelemetryCard(
            label: 'САХАР КРОВИ',
            value: '92',
            unit: 'мг/дл',
            subtitle: 'В целевой норме',
            status: 'TIR 94%',
            gradient: AppGradients.yellowCard,
            accentColor: const Color(0xFFF43F5E),
            onTap: onTapSugar,
          ),
        ),
      ],
    );
  }
}

class _TelemetryCard extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final String subtitle;
  final String status;
  final Gradient gradient;
  final Color accentColor;
  final VoidCallback onTap;

  const _TelemetryCard({
    required this.label,
    required this.value,
    required this.unit,
    required this.subtitle,
    required this.status,
    required this.gradient,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        height: 126,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: gradient,
          border: Border.all(
            color: accentColor.withValues(alpha: 0.38),
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.38),
              blurRadius: 16,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: Colors.white70,
                    fontFamily: AppFonts.ui,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(
                      color: accentColor.withValues(alpha: 0.45),
                      width: 0.8,
                    ),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: accentColor,
                      fontFamily: AppFonts.ui,
                    ),
                  ),
                ),
              ],
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    height: 1.0,
                    letterSpacing: 1.0,
                    color: Colors.white,
                    fontFamily: AppFonts.dots,
                    shadows: [
                      Shadow(
                        color: Colors.black45,
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  unit,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.85),
                    fontFamily: AppFonts.ui,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withValues(alpha: 0.65),
                      fontFamily: AppFonts.ui,
                    ),
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 9,
                  color: accentColor.withValues(alpha: 0.8),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeNewsCard extends StatelessWidget {
  final NewsArticle article;
  final VoidCallback onTap;

  const _HomeNewsCard({
    required this.article,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        width: 232,
        height: 126,
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: RadialGradient(
            center: const Alignment(-0.5, -0.6),
            radius: 1.35,
            colors: article.isFeatured
                ? [
                    article.accentColor.withValues(alpha: 0.32),
                    const Color(0xFF18141F),
                    const Color(0xFF0C0A10),
                  ]
                : [
                    article.accentColor.withValues(alpha: 0.22),
                    const Color(0xFF13141A),
                    const Color(0xFF090A0D),
                  ],
          ),
          border: Border.all(
            color: article.accentColor.withValues(alpha: article.isFeatured ? 0.48 : 0.28),
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.45),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: article.accentColor.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(
                      color: article.accentColor.withValues(alpha: 0.38),
                      width: 1.0,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          color: article.accentColor,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: article.accentColor,
                              blurRadius: 4,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        article.category.label,
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: article.accentColor,
                          fontFamily: AppFonts.ui,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.access_time_rounded, size: 10, color: Colors.white60),
                    const SizedBox(width: 4),
                    Text(
                      article.readTime,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.white60,
                        fontWeight: FontWeight.w500,
                        fontFamily: AppFonts.ui,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Text(
              article.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                height: 1.25,
                fontFamily: AppFonts.ui,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    article.source,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: Colors.white54,
                      fontFamily: AppFonts.ui,
                    ),
                  ),
                ),
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: article.accentColor.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 11,
                    color: article.accentColor,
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

class _ViewAllNewsCard extends StatelessWidget {
  final int totalCount;
  final VoidCallback onTap;

  const _ViewAllNewsCard({
    required this.totalCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        width: 116,
        height: 126,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: const RadialGradient(
            center: Alignment(0.0, -0.3),
            radius: 1.3,
            colors: [
              Color(0xFF1E3A8A),
              Color(0xFF172554),
              Color(0xFF090D18),
            ],
          ),
          border: Border.all(
            color: const Color(0xFF3B82F6).withValues(alpha: 0.35),
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.45),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFF3B82F6).withValues(alpha: 0.22),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.explore_rounded,
                color: Color(0xFF60A5FA),
                size: 18,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Все статьи',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                fontFamily: AppFonts.ui,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '$totalCount тем ↗',
              style: const TextStyle(
                fontSize: 9.5,
                color: Colors.white60,
                fontFamily: AppFonts.ui,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: const Color(0xFF1A1A20),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha:0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          fontFamily: AppFonts.ui,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textDim,
                          fontFamily: AppFonts.ui,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 13,
                  color: Colors.white38,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}