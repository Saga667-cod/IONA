import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/fade_in_up.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen>
    with SingleTickerProviderStateMixin {
  bool _reminderOn = true;
  int _hours = 11;
  double _rulerOffset = 0;
  double _dragStartX = 0;
  double _dragStartOffset = 0;
  int _snapTick = 0;
  bool _pressing = false;

  static const _tickStep = 22.0;
  static const _minHours = 1;
  static const _maxHours = 24;

  late final AnimationController _aura = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _aura.dispose();
    super.dispose();
  }

  void _updateRuler(double dx, double startOffset) {
    final delta = dx - _dragStartX;
    var newOffset = startOffset + delta;
    final minX = -(_maxHours - _minHours) * _tickStep;
    if (newOffset > 0) newOffset = newOffset * 0.2;
    if (newOffset < minX) newOffset = minX + (newOffset - minX) * 0.2;
    setState(() {
      _rulerOffset = newOffset;
      final prev = _hours;
      final calc = (-_rulerOffset / _tickStep).round() + _minHours;
      _hours = calc.clamp(_minHours, _maxHours);
      if (_hours != prev) _snapTick++;
    });
  }

  void _snapRuler() {
    final target = -(_hours - _minHours) * _tickStep;
    setState(() {
      _rulerOffset = target;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgBlack,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FadeInUp(
                delay: const Duration(milliseconds: 50),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: const BoxDecoration(
                          color: AppColors.circleBtn,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Colors.white,
                          size: 17,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Text(
                      'Complete setup',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        letterSpacing: -0.3,
                        fontFamily: AppFonts.ui,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: FadeInUp(
                  delay: const Duration(milliseconds: 140),
                  child: AnimatedBuilder(
                    animation: _aura,
                    builder: (context, _) {
                      final breathe = _aura.value;
                      return Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(46),
                          gradient: const RadialGradient(
                            center: Alignment(0.0, -0.05),
                            radius: 0.88,
                            stops: [0.0, 0.38, 0.72, 1.0],
                            colors: [
                              Color(0xFF28031E), // Deep dark velvet plum center
                              Color(0xFFE11877), // Pure radiant hot magenta neon halo
                              Color(0xFFD3A3C0), // Clean lavender transition
                              Color(0xFFC8ADC5), // Soft pastel mauve body
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.52),
                              blurRadius: 36,
                              offset: const Offset(0, 16),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 22),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Reminder',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white,
                                    fontFamily: AppFonts.ui,
                                  ),
                                ),
                                _ReminderSwitch(
                                  on: _reminderOn,
                                  onChanged: (v) =>
                                      setState(() => _reminderOn = v),
                                ),
                              ],
                            ),
                            const Spacer(),
                            _HoursFocus(
                              hours: _hours,
                              offset: _rulerOffset,
                              snapTick: _snapTick,
                              onDragStart: (dx) {
                                setState(() {
                                  _dragStartX = dx;
                                  _dragStartOffset = _rulerOffset;
                                });
                              },
                              onDragUpdate: (dx) =>
                                  _updateRuler(dx, _dragStartOffset),
                              onDragEnd: _snapRuler,
                            ),
                            const Spacer(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _TimeDateBlock(pulse: _aura),
                                _RotaryDial(pulse: _aura),
                              ],
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTapDown: (_) =>
                                  setState(() => _pressing = true),
                              onTapUp: (_) {
                                setState(() => _pressing = false);
                                Navigator.pop(context);
                              },
                              onTapCancel: () =>
                                  setState(() => _pressing = false),
                              child: AnimatedScale(
                                scale: _pressing ? 0.96 : 1.0,
                                duration: const Duration(milliseconds: 120),
                                curve: Curves.easeOut,
                                child: Container(
                                  width: double.infinity,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    color: const Color(0xB8553848),
                                    borderRadius: BorderRadius.circular(26),
                                    border: Border.all(color: Colors.white24),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                            alpha: _pressing ? 0.2 : 0.35),
                                        blurRadius: 18,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Text(
                                        'Start tracking',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                          fontFamily: AppFonts.ui,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      AnimatedScale(
                                        scale:
                                            _pressing ? 0.85 : 1.0,
                                        duration:
                                            const Duration(milliseconds: 120),
                                        child: Container(
                                          width: 24,
                                          height: 24,
                                          decoration: const BoxDecoration(
                                            color: Colors.white,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.add,
                                            color: Color(0xFF331525),
                                            size: 16,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReminderSwitch extends StatelessWidget {
  const _ReminderSwitch({required this.on, required this.onChanged});

  final bool on;
  final void Function(bool) onChanged;

  @override
  Widget build(BuildContext context) {
    final on = this.on;
    return GestureDetector(
      onTap: () => onChanged(!on),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutBack,
        width: 68,
        height: 34,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: on ? const Color(0x993C2030) : const Color(0x73462A38),
          borderRadius: BorderRadius.circular(34),
        ),
        child: Stack(
          children: [
            Align(
              alignment: Alignment.center,
              child: Row(
                children: [
                  Text(
                    'On',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: on ? 1 : 0),
                      fontFamily: AppFonts.ui,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Off',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: on ? 0 : 1),
                      fontFamily: AppFonts.ui,
                    ),
                  ),
                ],
              ),
            ),
            AnimatedAlign(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutBack,
              alignment: on ? Alignment.centerRight : Alignment.centerLeft,
              child: TweenAnimationBuilder<double>(
                tween: Tween(
                    begin: 0,
                    end: on
                        ? 1
                        : 0),
                duration: const Duration(milliseconds: 200),
                builder: (context, t, child) => Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFFE9A8C4)
                            .withValues(alpha: 0.5 + t * 0.4),
                        blurRadius: 7 + t * 6,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HoursFocus extends StatefulWidget {
  const _HoursFocus({
    required this.hours,
    required this.offset,
    required this.snapTick,
    required this.onDragStart,
    required this.onDragUpdate,
    required this.onDragEnd,
  });

  final int hours;
  final double offset;
  final int snapTick;
  final void Function(double) onDragStart;
  final void Function(double) onDragUpdate;
  final VoidCallback onDragEnd;

  @override
  State<_HoursFocus> createState() => _HoursFocusState();
}

class _HoursFocusState extends State<_HoursFocus> {
  @override
  Widget build(BuildContext context) {
    final hours = widget.hours;
    return Column(
      children: [
        TweenAnimationBuilder<double>(
          key: ValueKey('hours-$hours-${widget.snapTick}'),
          tween: Tween(begin: 0.6, end: 1),
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutBack,
          child: Text(
            '$hours',
            style: const TextStyle(
              fontSize: 82,
              fontWeight: FontWeight.w700,
              height: 1,
              letterSpacing: -2,
              color: Colors.white,
              fontFamily: AppFonts.ui,
              shadows: [
                Shadow(color: Color(0xE6FFFFFF), blurRadius: 16),
                Shadow(color: Color(0x80FFFFFF), blurRadius: 35),
                Shadow(color: Colors.black45, blurRadius: 4, offset: Offset(0, 2)),
              ],
            ),
          ),
          builder: (context, t, child) =>
              Transform.scale(scale: t, child: child),
        ),
        const SizedBox(height: 4),
        const Text(
          'hours',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.white,
            fontFamily: AppFonts.ui,
          ),
        ),
        const SizedBox(height: 20),
        GestureDetector(
          onHorizontalDragStart: (details) =>
              widget.onDragStart(details.localPosition.dx),
          onHorizontalDragUpdate: (details) =>
              widget.onDragUpdate(details.localPosition.dx),
          onHorizontalDragEnd: (_) => widget.onDragEnd(),
          onHorizontalDragCancel: widget.onDragEnd,
          child: SizedBox(
            height: 40,
            width: 280,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRect(
                    child: ShaderMask(
                      shaderCallback: (rect) => const LinearGradient(
                        colors: [
                          Colors.transparent,
                          Colors.white,
                          Colors.white,
                          Colors.transparent,
                        ],
                        stops: [0.0, 0.25, 0.75, 1.0],
                      ).createShader(rect),
                      blendMode: BlendMode.dstIn,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          AnimatedPositioned(
                            duration: const Duration(milliseconds: 180),
                            curve: Curves.easeOutCubic,
                            left: widget.offset + 140,
                            top: 0,
                            bottom: 0,
                            child: Row(
                              children: [
                                for (int h = 1; h <= 24; h++)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8.5),
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 120),
                                      curve: Curves.easeOut,
                                      width: 1.5,
                                      height: (h == hours
                                          ? 30
                                          : h.isEven
                                              ? 24
                                              : 14)
                                          .toDouble(),
                                      decoration: BoxDecoration(
                                        color: h == hours
                                            ? AppColors.gold.withValues(
                                                alpha: 1.0)
                                            : Colors.white.withValues(
                                                alpha: h.isEven ? 0.75 : 0.35),
                                        borderRadius:
                                            BorderRadius.circular(1),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Center(
                  child: Container(
                    width: 2.4,
                    height: 30,
                    decoration: BoxDecoration(
                      color: AppColors.gold,
                      borderRadius: BorderRadius.circular(2),
                      boxShadow: [
                        BoxShadow(color: AppColors.gold, blurRadius: 10),
                        BoxShadow(
                          color: AppColors.gold.withValues(alpha: 0.7),
                          blurRadius: 18,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (int i = 0; i < 4; i++)
              Container(
                width: 6,
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i == 0
                      ? Colors.white
                      : Colors.white.withValues(alpha: 0.35),
                  boxShadow: i == 0
                      ? [
                          BoxShadow(
                            color: Colors.white.withValues(alpha: 0.8),
                            blurRadius: 6,
                          ),
                        ]
                      : null,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _TimeDateBlock extends StatelessWidget {
  const _TimeDateBlock({required this.pulse});

  final Animation<double> pulse;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FadeInUp(
              delay: const Duration(milliseconds: 320),
              child: const Text(
                'tue',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  fontFamily: AppFonts.ui,
                ),
              ),
            ),
            const SizedBox(height: 2),
            FadeInUp(
              delay: const Duration(milliseconds: 380),
              child: Text(
                '25',
                style: TextStyle(
                  fontSize: 24,
                  color: Colors.white.withValues(alpha: 0.9),
                  fontFamily: AppFonts.dots,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AnimatedBuilder(
                  animation: pulse,
                  builder: (context, _) {
                    final t = pulse.value;
                    return Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: SweepGradient(
                          startAngle: 0,
                          endAngle: math.pi * 2,
                          colors: [
                            Colors.white,
                            Colors.white.withValues(alpha: 0.25),
                            Colors.white,
                            Colors.white.withValues(alpha: 0.25),
                          ],
                          stops: const [0.0, 0.65, 0.65, 1.0],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.white.withValues(alpha: 0.3 + t * 0.25),
                            blurRadius: 6 + t * 6,
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(width: 10),
                const Text(
                  '10',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    fontFamily: AppFonts.ui,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            AnimatedBuilder(
              animation: pulse,
              builder: (context, _) {
                final t = pulse.value;
                final breathe = 0.5 + 0.5 * t;
                return Row(
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFF43F5E),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFF43F5E)
                                .withValues(alpha: 0.35 + breathe * 0.45),
                            blurRadius: 8 + breathe * 10,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      '00',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        fontFamily: AppFonts.ui,
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ],
    );
  }
}

class _RotaryDial extends StatelessWidget {
  const _RotaryDial({required this.pulse});

  final Animation<double> pulse;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 66,
      height: 66,
      child: AnimatedBuilder(
        animation: pulse,
        builder: (context, _) {
          final t = 0.5 + 0.5 * pulse.value;
          return Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(66, 66),
                painter: _DialTicksPainter(pulse: t),
              ),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const RadialGradient(
                    center: Alignment(-0.5, -0.5),
                    colors: [
                      Colors.white,
                      Color(0xFFE2E8F0),
                      Color(0xFFCBD5E1),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black54.withValues(alpha: 0.55),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                    BoxShadow(
                      color: Colors.white.withValues(alpha: 0.25 + t * 0.4),
                      blurRadius: 8 + t * 8,
                    ),
                  ],
                ),
                child: Center(
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: Color(0xFF0F172A),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DialTicksPainter extends CustomPainter {
  const _DialTicksPainter({required this.pulse});

  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35 + pulse * 0.35)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 30; i++) {
      final angle = i * 12 * math.pi / 180;
      final outer = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      final inner = Offset(
        center.dx + radius * 0.72 * math.cos(angle),
        center.dy + radius * 0.72 * math.sin(angle),
      );
      canvas.drawLine(inner, outer, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DialTicksPainter oldDelegate) =>
      oldDelegate.pulse != pulse;
}