import 'package:material_ui/material_ui.dart';

@immutable
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.dailyGoal = 10,
    this.largeText = false,
    this.highContrast = false,
    this.onboardingDone = false,
  });

  static const AppSettings defaults = AppSettings();

  final ThemeMode themeMode;
  final int dailyGoal;
  final bool largeText;
  final bool highContrast;
  final bool onboardingDone;

  AppSettings copyWith({
    ThemeMode? themeMode,
    int? dailyGoal,
    bool? largeText,
    bool? highContrast,
    bool? onboardingDone,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      largeText: largeText ?? this.largeText,
      highContrast: highContrast ?? this.highContrast,
      onboardingDone: onboardingDone ?? this.onboardingDone,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'themeMode': themeMode.name,
      'dailyGoal': dailyGoal,
      'largeText': largeText,
      'highContrast': highContrast,
      'onboardingDone': onboardingDone,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final modeName = json['themeMode'];
    final mode = ThemeMode.values.firstWhere(
      (item) => item.name == modeName,
      orElse: () => ThemeMode.system,
    );

    final rawGoal = (json['dailyGoal'] as num?)?.toInt() ?? 10;

    return AppSettings(
      themeMode: mode,
      dailyGoal: rawGoal < 1 ? 10 : rawGoal,
      largeText: json['largeText'] as bool? ?? false,
      highContrast: json['highContrast'] as bool? ?? false,
      onboardingDone: json['onboardingDone'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppSettings &&
        other.themeMode == themeMode &&
        other.dailyGoal == dailyGoal &&
        other.largeText == largeText &&
        other.highContrast == highContrast &&
        other.onboardingDone == onboardingDone;
  }

  @override
  int get hashCode =>
      Object.hash(themeMode, dailyGoal, largeText, highContrast, onboardingDone);

  @override
  String toString() =>
      'AppSettings(themeMode: ${themeMode.name}, dailyGoal: $dailyGoal, largeText: $largeText, highContrast: $highContrast, onboardingDone: $onboardingDone)';
}
