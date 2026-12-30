import 'package:material_ui/material_ui.dart';

/// High-contrast semantic tokens separating primary words from their antonyms,
/// plus learning-state accents tailored for language study.
@immutable
class PolarityColors extends ThemeExtension<PolarityColors> {
  const PolarityColors({
    required this.wordAccent,
    required this.onWordAccent,
    required this.wordContainer,
    required this.onWordContainer,
    required this.wordBorder,
    required this.antonymAccent,
    required this.onAntonymAccent,
    required this.antonymContainer,
    required this.onAntonymContainer,
    required this.antonymBorder,
    required this.mastered,
    required this.masteredContainer,
    required this.onMasteredContainer,
    required this.learning,
    required this.learningContainer,
    required this.onLearningContainer,
    required this.bridgeSurface,
    required this.onBridgeSurface,
  });

  // Primary word polarity (cool deep cobalt-indigo)
  final Color wordAccent;
  final Color onWordAccent;
  final Color wordContainer;
  final Color onWordContainer;
  final Color wordBorder;

  // Antonym polarity (warm high-contrast terracotta-rust)
  final Color antonymAccent;
  final Color onAntonymAccent;
  final Color antonymContainer;
  final Color onAntonymContainer;
  final Color antonymBorder;

  // Mastery / progress semantics
  final Color mastered;
  final Color masteredContainer;
  final Color onMasteredContainer;
  final Color learning;
  final Color learningContainer;
  final Color onLearningContainer;

  // Neutral bridge token (connectors, spectrum midpoint, arrows)
  final Color bridgeSurface;
  final Color onBridgeSurface;

  static const PolarityColors light = PolarityColors(
    wordAccent: Color(0xFF1D4E89),
    onWordAccent: Color(0xFFFFFFFF),
    wordContainer: Color(0xFFE5EFFA),
    onWordContainer: Color(0xFF0E2B4D),
    wordBorder: Color(0xFFB3CAE6),
    antonymAccent: Color(0xFFA8421E),
    onAntonymAccent: Color(0xFFFFFFFF),
    antonymContainer: Color(0xFFFBEAE2),
    onAntonymContainer: Color(0xFF541C09),
    antonymBorder: Color(0xFFE8BEAC),
    mastered: Color(0xFF1B6B4D),
    masteredContainer: Color(0xFFDDF3E9),
    onMasteredContainer: Color(0xFF0A3826),
    learning: Color(0xFF8C5B00),
    learningContainer: Color(0xFFFFF1CE),
    onLearningContainer: Color(0xFF472D00),
    bridgeSurface: Color(0xFFECEFF4),
    onBridgeSurface: Color(0xFF334155),
  );

  static const PolarityColors dark = PolarityColors(
    wordAccent: Color(0xFF8FC1F7),
    onWordAccent: Color(0xFF0B2746),
    wordContainer: Color(0xFF16324F),
    onWordContainer: Color(0xFFDCEBFF),
    wordBorder: Color(0xFF2D557D),
    antonymAccent: Color(0xFFFFB091),
    onAntonymAccent: Color(0xFF4D1A08),
    antonymContainer: Color(0xFF4C2314),
    onAntonymContainer: Color(0xFFFFE5D9),
    antonymBorder: Color(0xFF7B3E28),
    mastered: Color(0xFF7AD6AE),
    masteredContainer: Color(0xFF113A2A),
    onMasteredContainer: Color(0xFFD0F7E6),
    learning: Color(0xFFF6C667),
    learningContainer: Color(0xFF423008),
    onLearningContainer: Color(0xFFFFECC2),
    bridgeSurface: Color(0xFF232A32),
    onBridgeSurface: Color(0xFFCBD5E1),
  );

  @override
  PolarityColors copyWith({
    Color? wordAccent,
    Color? onWordAccent,
    Color? wordContainer,
    Color? onWordContainer,
    Color? wordBorder,
    Color? antonymAccent,
    Color? onAntonymAccent,
    Color? antonymContainer,
    Color? onAntonymContainer,
    Color? antonymBorder,
    Color? mastered,
    Color? masteredContainer,
    Color? onMasteredContainer,
    Color? learning,
    Color? learningContainer,
    Color? onLearningContainer,
    Color? bridgeSurface,
    Color? onBridgeSurface,
  }) {
    return PolarityColors(
      wordAccent: wordAccent ?? this.wordAccent,
      onWordAccent: onWordAccent ?? this.onWordAccent,
      wordContainer: wordContainer ?? this.wordContainer,
      onWordContainer: onWordContainer ?? this.onWordContainer,
      wordBorder: wordBorder ?? this.wordBorder,
      antonymAccent: antonymAccent ?? this.antonymAccent,
      onAntonymAccent: onAntonymAccent ?? this.onAntonymAccent,
      antonymContainer: antonymContainer ?? this.antonymContainer,
      onAntonymContainer: onAntonymContainer ?? this.onAntonymContainer,
      antonymBorder: antonymBorder ?? this.antonymBorder,
      mastered: mastered ?? this.mastered,
      masteredContainer: masteredContainer ?? this.masteredContainer,
      onMasteredContainer: onMasteredContainer ?? this.onMasteredContainer,
      learning: learning ?? this.learning,
      learningContainer: learningContainer ?? this.learningContainer,
      onLearningContainer: onLearningContainer ?? this.onLearningContainer,
      bridgeSurface: bridgeSurface ?? this.bridgeSurface,
      onBridgeSurface: onBridgeSurface ?? this.onBridgeSurface,
    );
  }

  @override
  PolarityColors lerp(covariant ThemeExtension<PolarityColors>? other, double t) {
    if (other is! PolarityColors) return this;
    return PolarityColors(
      wordAccent: Color.lerp(wordAccent, other.wordAccent, t)!,
      onWordAccent: Color.lerp(onWordAccent, other.onWordAccent, t)!,
      wordContainer: Color.lerp(wordContainer, other.wordContainer, t)!,
      onWordContainer: Color.lerp(onWordContainer, other.onWordContainer, t)!,
      wordBorder: Color.lerp(wordBorder, other.wordBorder, t)!,
      antonymAccent: Color.lerp(antonymAccent, other.antonymAccent, t)!,
      onAntonymAccent: Color.lerp(onAntonymAccent, other.onAntonymAccent, t)!,
      antonymContainer: Color.lerp(antonymContainer, other.antonymContainer, t)!,
      onAntonymContainer: Color.lerp(onAntonymContainer, other.onAntonymContainer, t)!,
      antonymBorder: Color.lerp(antonymBorder, other.antonymBorder, t)!,
      mastered: Color.lerp(mastered, other.mastered, t)!,
      masteredContainer: Color.lerp(masteredContainer, other.masteredContainer, t)!,
      onMasteredContainer: Color.lerp(onMasteredContainer, other.onMasteredContainer, t)!,
      learning: Color.lerp(learning, other.learning, t)!,
      learningContainer: Color.lerp(learningContainer, other.learningContainer, t)!,
      onLearningContainer: Color.lerp(onLearningContainer, other.onLearningContainer, t)!,
      bridgeSurface: Color.lerp(bridgeSurface, other.bridgeSurface, t)!,
      onBridgeSurface: Color.lerp(onBridgeSurface, other.onBridgeSurface, t)!,
    );
  }
}

extension PolarityColorsContext on BuildContext {
  PolarityColors get polarity =>
      Theme.of(this).extension<PolarityColors>() ?? PolarityColors.light;
}
