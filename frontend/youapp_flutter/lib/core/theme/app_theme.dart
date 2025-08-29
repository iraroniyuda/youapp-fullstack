import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppTheme {
  static const bg1 = Color(0xFF1F4247);
  static const bg2 = Color(0xFF0D1D23);
  static const bg3 = Color(0xFF09141A);

  static const card     = Color(0xFF161B22);
  static const surface2 = Color(0xFF0F141A);
  static const border   = Color(0xFF30363D);

  static const primary  = Color(0xFF58A6FF);
  static const text     = Color(0xFFE6EDF3);
  static const subtext  = Color(0xFF8B949E);
  static const golden   = Color(0xFFE6C15A);
  static const white08 = Color(0x14FFFFFF);


  static const RadialGradient backgroundGradient = RadialGradient(
    colors: [bg1, bg2, bg3],
    stops: [0.00, 0.55, 1.00],
    center: Alignment.topRight,
    radius: 1.15,
  );

  static const LinearGradient primaryCta = LinearGradient(
    colors: [Color(0xFF62CDCB), Color(0xFF4599DB)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static LinearGradient primaryCtaDimmed([double opacity = 0.35]) => LinearGradient(
        colors: const [Color(0xFF62CDCB), Color(0xFF4599DB)]
            .map((c) => c.withOpacity(opacity))
            .toList(),
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      );

  static const List<Color> _goldenStops = <Color>[
    Color(0xFF94783E),
    Color(0xFFF3EDA6),
    Color(0xFFF8FAE5),
    Color(0xFFFFE2BE),
    Color(0xFFD5BE88),
    Color(0xFFF8FAE5),
    Color(0xFFD5BE88),
  ];
  static const LinearGradient goldenGradient = LinearGradient(
    colors: _goldenStops,
    stops: [0.00, 0.22, 0.35, 0.50, 0.65, 0.80, 1.00],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static BoxDecoration gradientButtonDecoration({double radius = 12, bool dimmed = false}) =>
      BoxDecoration(
        gradient: dimmed ? primaryCtaDimmed() : primaryCta,
        borderRadius: BorderRadius.circular(radius),
      );

  static List<BoxShadow> ctaGlow({bool enabled = true}) => enabled
      ? [
          BoxShadow(
            color: const Color(0xFF62CDCB).withOpacity(0.30),
            blurRadius: 26,
            spreadRadius: -2,
            offset: const Offset(0, 18),
          ),
          BoxShadow(
            color: const Color(0xFF4599DB).withOpacity(0.22),
            blurRadius: 36,
            spreadRadius: -6,
            offset: const Offset(0, 18),
          ),
        ]
      : const [];

  static ThemeData dark() {
    final base = ThemeData.dark();

    return base.copyWith(
      useMaterial3: false,
      scaffoldBackgroundColor: Colors.transparent,

      colorScheme: const ColorScheme.dark(
        primary: primary,
        surface: card,
        background: Colors.transparent,
        onPrimary: Colors.white,
        onSurface: text,
      ),

      textTheme: base.textTheme.apply(bodyColor: text, displayColor: text),

      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: text,
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),

      cardTheme: CardTheme(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: border),
        ),
      ),
      dividerTheme: const DividerThemeData(color: border, thickness: 1, space: 1),
      iconTheme: const IconThemeData(color: text),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0x221F4247),
        hintStyle: const TextStyle(color: subtext),
        labelStyle: const TextStyle(color: subtext),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primary, width: 1.2),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          backgroundColor: primary,
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          foregroundColor: text,
          side: const BorderSide(color: border),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: surface2,
        labelStyle: const TextStyle(color: text),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: Color(0xFF0F141A),
        contentTextStyle: TextStyle(color: text),
        behavior: SnackBarBehavior.floating,
      ),

      bottomSheetTheme: const BottomSheetThemeData(backgroundColor: Colors.transparent),
    );
  }
}
