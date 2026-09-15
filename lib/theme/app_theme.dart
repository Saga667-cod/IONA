import 'package:flutter/material.dart';

class AppColors {
  static const bgBlack = Color(0xFF000000);
  static const screenBg = Color(0xFF0D0D0F);
  static const cardDark = Color(0xFF121215);
  static const textPure = Colors.white;
  static const textDim = Color(0xFF8C8C93);
  static const accentOrange = Color(0xFFFF5500);

  static const circleBtn = Color(0xFF17171A);
  static const circleBtnActive = Color(0xFF222226);
  static const dotInactive = Color(0xFF2B2B30);

  static const streakThumb = Color(0xFFFAB539);
  static const gold = Color(0xFFFACC15);
  static const blueGlow = Color(0xFF38BDF8);
  static const trainingText = Color(0xFF293885);
  static const graphLine = Color(0x40222226);
}

class AppGradients {
  /// Card 0: Lilac / Pastel Mauve with Hot Magenta & Deep Velvet Plum Aperture
  /// (Стиль эталонного скриншота: пастельный лиловый корпус + неоновый горячий малиновый ореол + глубокий центр)
  static const mainCard = RadialGradient(
    center: Alignment(0.0, -0.05),
    radius: 0.95,
    stops: [0.0, 0.38, 0.72, 1.0],
    colors: [
      Color(0xFF28031E), // Deep dark velvet plum center
      Color(0xFFE11877), // Pure radiant hot magenta neon halo
      Color(0xFFD3A3C0), // Smooth luminous lavender transition
      Color(0xFFC8ADC5), // Soft pastel mauve body
    ],
  );

  /// Card 1: Soft Pastel Sage / Mint with Emerald Green & Dark Forest Obsidian Aperture
  /// (Стиль эталонного сенсора Veri: пастельная мята + сияющий изумрудный ореол + обсидиановый центр)
  static const blueCard = RadialGradient(
    center: Alignment(0.0, -0.05),
    radius: 0.95,
    stops: [0.0, 0.38, 0.72, 1.0],
    colors: [
      Color(0xFF091C12), // Deep dark velvet forest obsidian center
      Color(0xFF059669), // Vivid radiant emerald neon halo
      Color(0xFF86CCA0), // Smooth luminous sage transition
      Color(0xFFA1C2AB), // Soft pastel sage/mint body
    ],
  );

  /// Card 2: Hyper-Vibrant Electric Royal Cobalt & Celestial Sapphire
  /// (Стиль Slava Kornilov AI OS Wind: чистый ультрамарин и сапфир без грязи)
  static const midnightCobaltWeatherCard = RadialGradient(
    center: Alignment(0.0, -0.12),
    radius: 1.15,
    stops: [0.0, 0.40, 0.76, 1.0],
    colors: [
      Color(0xFF0B1E5C), // Deep cosmic midnight navy core
      Color(0xFF1D4ED8), // Vivid electric royal blue
      Color(0xFF3B82F6), // Pure luminous sapphire halo
      Color(0xFF818CF8), // Clean celestial periwinkle edge
    ],
  );

  static const sunsetWeatherCard = midnightCobaltWeatherCard;
  static const redCard = midnightCobaltWeatherCard;

  static const iodineCard = blueCard;

  /// Card 3: Warm Sunset Peach / Coral with Hot Ruby & Deep Garnet Aperture
  /// (Стиль эталонного Glucose / Sleep: теплый коралл + неоновый рубиновый ореол + бархатный гранат)
  static const yellowCard = RadialGradient(
    center: Alignment(0.0, -0.05),
    radius: 0.95,
    stops: [0.0, 0.38, 0.72, 1.0],
    colors: [
      Color(0xFF330412), // Deep dark velvet garnet center
      Color(0xFFF43F5E), // Blazing vibrant neon coral-ruby halo
      Color(0xFFFDA4AF), // Soft warm peach-rose transition
      Color(0xFFF6A38F), // Warm soft coral body
    ],
  );

  static const streakCard = RadialGradient(
    center: Alignment(-0.2, -0.6),
    radius: 1.3,
    colors: [
      Color(0xFF222634),
      Color(0xFF161822),
      Color(0xFF0E1017),
    ],
  );

  static const trainingCard = RadialGradient(
    center: Alignment(-0.2, -0.5),
    radius: 1.3,
    colors: [
      Color(0xFF1E3A8A),
      Color(0xFF172554),
      Color(0xFF0A0F1D),
    ],
  );

  static const volumeCard = RadialGradient(
    center: Alignment(-0.2, -0.5),
    radius: 1.3,
    colors: [
      Color(0xFF881337),
      Color(0xFF4C0519),
      Color(0xFF1F020A),
    ],
  );
}

class AppFonts {
  /// Inter — чистый современный гротеск для UI-текста, кнопок, подписей
  static const ui = 'Inter';

  /// NDot55 — точечный матричный шрифт Nothing OS для крупных цифр и показателей
  static const dots = 'NDot55';

  static const TextTheme textTheme = TextTheme(
    // Для крупных цифровых показателей: глюкоза 3.3, температура 29°, пульс 07
    displaySmall: TextStyle(
      fontFamily: dots,
      fontSize: 46,
      letterSpacing: 4,
      color: AppColors.textPure,
      shadows: [Shadow(color: Colors.white54, blurRadius: 14)],
      height: 1,
    ),
    // Для заголовков секций и важного текста
    titleMedium: TextStyle(
      fontFamily: ui,
      fontSize: 16,
      fontWeight: FontWeight.w500,
      color: AppColors.textPure,
    ),
    // Для основного контента
    bodyMedium: TextStyle(
      fontFamily: ui,
      fontSize: 15,
      fontWeight: FontWeight.w400,
      color: AppColors.textPure,
    ),
  );
}