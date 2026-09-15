import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/fade_in_up.dart';

class DeviceConnectScreen extends StatefulWidget {
  const DeviceConnectScreen({super.key});

  @override
  State<DeviceConnectScreen> createState() => _DeviceConnectScreenState();
}

class _DeviceConnectScreenState extends State<DeviceConnectScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _radarController;
  bool _isConnecting = false;
  bool _isConnected = false;
  String _statusText = 'Трубочка I-1 готова к сопряжению';

  @override
  void initState() {
    super.initState();
    _radarController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat();
  }

  @override
  void dispose() {
    _radarController.dispose();
    super.dispose();
  }

  void _handleConnect() {
    setState(() {
      _isConnecting = true;
      _statusText = 'Синхронизация BLE с IONA I-1...';
    });

    Future.delayed(const Duration(milliseconds: 850), () {
      if (!mounted) return;
      setState(() {
        _statusText = 'Калибровка датчиков давления и потока...';
      });
    });

    Future.delayed(const Duration(milliseconds: 1750), () {
      if (!mounted) return;
      setState(() {
        _isConnecting = false;
        _isConnected = true;
        _statusText = 'Трубочка I-1 успешно сопряжена!';
      });

      Future.delayed(const Duration(milliseconds: 950), () {
        if (!mounted) return;
        Navigator.of(context).pushReplacementNamed('/home');
      });
    });
  }

  @override
  Widget build(BuildContext context) {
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
                  // Dynamic Island
                  FadeInUp(
                    delay: const Duration(milliseconds: 50),
                    child: Center(
                      child: Container(
                        width: 144,
                        height: 32,
                        margin: const EdgeInsets.only(top: 4, bottom: 8),
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white12),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF38BDF8).withValues(alpha: 0.25),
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
                            const SizedBox(width: 8),
                            const Text(
                              'IONA • BLE I-1',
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

                  // Topbar
                  FadeInUp(
                    delay: const Duration(milliseconds: 80),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.of(context).pushReplacementNamed('/welcome'),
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
                        GestureDetector(
                          onTap: () => Navigator.of(context).pushReplacementNamed('/home'),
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
                                  'Пропустить ↗',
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

                  const SizedBox(height: 16),

                  // Радар-модуль поиска Bluetooth в фирменном неоновом стиле
                  FadeInUp(
                    delay: const Duration(milliseconds: 120),
                    child: Container(
                      height: 180,
                      decoration: BoxDecoration(
                        gradient: const RadialGradient(
                          center: Alignment.center,
                          radius: 1.1,
                          colors: [
                            Color(0xFF152A4A),
                            Color(0xFF0F1E38),
                            Color(0xFF070E1A),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: const Color(0xFF38BDF8).withValues(alpha: 0.3),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF0F1E38).withValues(alpha: 0.6),
                            blurRadius: 20,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          AnimatedBuilder(
                            animation: _radarController,
                            builder: (context, _) => CustomPaint(
                              size: const Size(180, 180),
                              painter: _IonaBleRadarPainter(
                                progress: _radarController.value,
                                isConnected: _isConnected,
                              ),
                            ),
                          ),
                          // Иконка центрального узла IONA
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: _isConnected
                                    ? [const Color(0xFF10B981), const Color(0xFF059669)]
                                    : [const Color(0xFF0284C7), const Color(0xFF0369A1)],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: (_isConnected
                                          ? const Color(0xFF10B981)
                                          : const Color(0xFF38BDF8))
                                      .withValues(alpha: 0.5),
                                  blurRadius: 14,
                                ),
                              ],
                            ),
                            child: Icon(
                              _isConnected
                                  ? Icons.check_rounded
                                  : Icons.bluetooth_searching_rounded,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Заголовок и текущий статус
                  FadeInUp(
                    delay: const Duration(milliseconds: 160),
                    child: Column(
                      children: [
                        const Text(
                          'Подключение к трубочке',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            fontFamily: AppFonts.ui,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _isConnected
                                    ? const Color(0xFF10B981)
                                    : const Color(0xFF38BDF8),
                                boxShadow: [
                                  BoxShadow(
                                    color: (_isConnected
                                            ? const Color(0xFF10B981)
                                            : const Color(0xFF38BDF8))
                                        .withValues(alpha: 0.6),
                                    blurRadius: 6,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _statusText,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.white.withValues(alpha: 0.75),
                                fontFamily: AppFonts.ui,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // КАРТОЧКА УСТРОЙСТВА «IONA I-1» В СТИЛЕ СИНЕЙ КАРТОЧКИ IONA
                  FadeInUp(
                    delay: const Duration(milliseconds: 200),
                    child: Container(
                        decoration: BoxDecoration(
                          gradient: AppGradients.blueCard,
                          borderRadius: BorderRadius.circular(32),
                          border: Border.all(
                            color: _isConnected
                                ? const Color(0xFF10B981)
                                : const Color(0xFF38BDF8).withValues(alpha: 0.45),
                            width: 1.4,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF0EA5E9).withValues(alpha: 0.25),
                              blurRadius: 28,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.35),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: const Color(0xFF38BDF8).withValues(alpha: 0.35),
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '53 • I-1',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFFBAE6FD),
                                          letterSpacing: 0.5,
                                          fontFamily: AppFonts.ui,
                                        ),
                                      ),
                                      SizedBox(width: 5),
                                      Text(
                                        '1-я версия',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                          fontFamily: AppFonts.ui,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 9, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: _isConnected
                                        ? const Color(0xFF10B981).withValues(alpha: 0.25)
                                        : const Color(0xFF0284C7).withValues(alpha: 0.25),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: _isConnected
                                          ? const Color(0xFF10B981)
                                          : const Color(0xFF38BDF8).withValues(alpha: 0.5),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        _isConnected
                                            ? Icons.check_circle_rounded
                                            : Icons.bluetooth_connected_rounded,
                                        size: 12,
                                        color: _isConnected
                                            ? const Color(0xFF34D399)
                                            : const Color(0xFF38BDF8),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        _isConnected ? 'Подключено' : 'В сети',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: _isConnected
                                              ? const Color(0xFF34D399)
                                              : const Color(0xFFBAE6FD),
                                          fontFamily: AppFonts.ui,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 16),

                            Row(
                              children: [
                                // Схематичный рендер трубочки I-1
                                _TubeMiniBlueprint(isConnected: _isConnected),

                                const SizedBox(width: 16),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'IONA I-1',
                                        style: TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                          fontFamily: AppFonts.ui,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      const Text(
                                        'Умная дыхательная трубочка',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.white70,
                                          fontFamily: AppFonts.ui,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: const [
                                          Icon(Icons.battery_5_bar_rounded,
                                              size: 13, color: Color(0xFF34D399)),
                                          SizedBox(width: 3),
                                          Text(
                                            '94%',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.white70,
                                            ),
                                          ),
                                          SizedBox(width: 10),
                                          Icon(Icons.wifi_rounded,
                                              size: 12, color: Color(0xFF38BDF8)),
                                          SizedBox(width: 3),
                                          Text(
                                            '-42 dBm',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: Colors.white54,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Кнопка подключения в фирменном неоновом стиле
                  FadeInUp(
                    delay: const Duration(milliseconds: 240),
                    child: GestureDetector(
                      onTap: _isConnecting || _isConnected ? null : _handleConnect,
                      child: Container(
                        height: 54,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: _isConnected
                                ? [const Color(0xFF059669), const Color(0xFF047857)]
                                : [const Color(0xFF0284C7), const Color(0xFF0369A1)],
                          ),
                          borderRadius: BorderRadius.circular(27),
                          border: Border.all(
                            color: (_isConnected
                                    ? const Color(0xFF10B981)
                                    : const Color(0xFF38BDF8))
                                .withValues(alpha: 0.6),
                            width: 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: (_isConnected
                                      ? const Color(0xFF10B981)
                                      : const Color(0xFF0284C7))
                                  .withValues(alpha: 0.35),
                              blurRadius: 18,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Center(
                          child: _isConnecting
                              ? const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        valueColor:
                                            AlwaysStoppedAnimation(Colors.white),
                                      ),
                                    ),
                                    SizedBox(width: 12),
                                    Text(
                                      'Подключение трубочки I-1...',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                        fontFamily: AppFonts.ui,
                                      ),
                                    ),
                                  ],
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      _isConnected
                                          ? 'Трубочка подключена ✓'
                                          : 'Подключить I-1',
                                      style: const TextStyle(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                        fontFamily: AppFonts.ui,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const Icon(Icons.arrow_forward_rounded,
                                        size: 18, color: Colors.white),
                                  ],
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

// Миниатюра умной трубочки I-1
class _TubeMiniBlueprint extends StatelessWidget {
  final bool isConnected;

  const _TubeMiniBlueprint({required this.isConnected});

  @override
  Widget build(BuildContext context) {
    final activeColor = isConnected ? const Color(0xFF10B981) : const Color(0xFF38BDF8);

    return Container(
      width: 44,
      height: 64,
      decoration: BoxDecoration(
        color: const Color(0xFF081220),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: activeColor.withValues(alpha: 0.4)),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 18,
            height: 48,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
              ),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white24, width: 0.8),
            ),
          ),
          Positioned(
            top: 4,
            child: Container(
              width: 10,
              height: 7,
              decoration: BoxDecoration(
                color: const Color(0xFF475569),
                borderRadius: BorderRadius.circular(2.5),
              ),
            ),
          ),
          Positioned(
            top: 26,
            child: Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: activeColor,
                boxShadow: [
                  BoxShadow(
                    color: activeColor.withValues(alpha: 0.8),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Радар-сканер Bluetooth
class _IonaBleRadarPainter extends CustomPainter {
  final double progress;
  final bool isConnected;

  _IonaBleRadarPainter({required this.progress, required this.isConnected});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = size.width / 2 - 10;
    final color = isConnected ? const Color(0xFF10B981) : const Color(0xFF38BDF8);

    for (int i = 1; i <= 3; i++) {
      final r = maxR * (i / 3.0);
      final ringPaint = Paint()
        ..color = color.withValues(alpha: 0.14)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;
      canvas.drawCircle(center, r, ringPaint);
    }

    final pulseR = maxR * progress;
    final pulsePaint = Paint()
      ..color = color.withValues(alpha: (0.35 * (1.0 - progress)).clamp(0.0, 0.35))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    canvas.drawCircle(center, pulseR, pulsePaint);

    if (!isConnected) {
      final sweepAngle = progress * 2 * math.pi;
      final sweepPaint = Paint()
        ..shader = SweepGradient(
          startAngle: 0,
          endAngle: math.pi / 2,
          colors: [
            Colors.transparent,
            color.withValues(alpha: 0.22),
          ],
          transform: GradientRotation(sweepAngle),
        ).createShader(Rect.fromCircle(center: center, radius: maxR));

      canvas.drawCircle(center, maxR, sweepPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _IonaBleRadarPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.isConnected != isConnected;
}
