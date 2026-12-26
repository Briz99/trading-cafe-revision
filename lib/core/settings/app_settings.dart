import 'dart:convert';

import 'package:meta/meta.dart';

enum ThemeChoice { system, light, dark }

/// User preferences. Immutable; every change returns a new value.
@immutable
class AppSettings {
  const new({
    this.theme = ThemeChoice.system,
    this.textScale = 1.0,
    this.dailyGoal = 20,
    this.reminderEnabled = false,
    this.reminderHour = 8,
    this.reminderMinute = 30,
    this.countdownEnabled = true,
    this.countdownYear = 2027,
    this.countdownMonth = 1,
    this.countdownDay = 19,
  });

  /// Reads saved settings. Total: a missing or malformed field keeps its
  /// default, unreadable text gives the defaults.
  factory fromJson(String text) {
    final Object? decoded;
    try {
      decoded = jsonDecode(text);
    } on FormatException {
      return const AppSettings();
    }
    if (decoded is! Map<String, Object?>) return const AppSettings();
    return AppSettings.fromMap(decoded);
  }

  factory fromMap(Map<String, Object?> map) {
    const defaults = AppSettings();
    T read<T>(String key, T fallback) => switch (map[key]) {
      final T value => value,
      _ => fallback,
    };
    final themeName = read<String>('theme', defaults.theme.name);
    return AppSettings(
      theme: ThemeChoice.values.firstWhere(
        (choice) => choice.name == themeName,
        orElse: () => defaults.theme,
      ),
      textScale: read<num>(
        'textScale',
        defaults.textScale,
      ).toDouble().clamp(minTextScale, maxTextScale),
      dailyGoal: read<int>('dailyGoal', defaults.dailyGoal).clamp(5, 100),
      reminderEnabled: read<bool>('reminderEnabled', defaults.reminderEnabled),
      reminderHour: read<int>(
        'reminderHour',
        defaults.reminderHour,
      ).clamp(0, 23),
      reminderMinute: read<int>(
        'reminderMinute',
        defaults.reminderMinute,
      ).clamp(0, 59),
      countdownEnabled: read<bool>(
        'countdownEnabled',
        defaults.countdownEnabled,
      ),
      countdownYear: read<int>('countdownYear', defaults.countdownYear),
      countdownMonth: read<int>(
        'countdownMonth',
        defaults.countdownMonth,
      ).clamp(1, 12),
      countdownDay: read<int>(
        'countdownDay',
        defaults.countdownDay,
      ).clamp(1, 31),
    );
  }

  static const minTextScale = 0.9;
  static const maxTextScale = 1.4;

  final ThemeChoice theme;

  /// Extra text size on top of the phone's own setting.
  final double textScale;

  /// Answers per day the home screen counts towards.
  final int dailyGoal;

  final bool reminderEnabled;
  final int reminderHour;
  final int reminderMinute;

  final bool countdownEnabled;
  final int countdownYear;
  final int countdownMonth;
  final int countdownDay;

  /// The countdown's target day, as a local date.
  DateTime get countdownDate =>
      DateTime(countdownYear, countdownMonth, countdownDay);

  Map<String, Object?> toMap() => {
    'theme': theme.name,
    'textScale': textScale,
    'dailyGoal': dailyGoal,
    'reminderEnabled': reminderEnabled,
    'reminderHour': reminderHour,
    'reminderMinute': reminderMinute,
    'countdownEnabled': countdownEnabled,
    'countdownYear': countdownYear,
    'countdownMonth': countdownMonth,
    'countdownDay': countdownDay,
  };

  String toJson() => jsonEncode(toMap());

  AppSettings copyWith({
    ThemeChoice? theme,
    double? textScale,
    int? dailyGoal,
    bool? reminderEnabled,
    int? reminderHour,
    int? reminderMinute,
    bool? countdownEnabled,
    DateTime? countdownDate,
  }) => AppSettings(
    theme: theme ?? this.theme,
    textScale: textScale ?? this.textScale,
    dailyGoal: dailyGoal ?? this.dailyGoal,
    reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    reminderHour: reminderHour ?? this.reminderHour,
    reminderMinute: reminderMinute ?? this.reminderMinute,
    countdownEnabled: countdownEnabled ?? this.countdownEnabled,
    countdownYear: countdownDate?.year ?? countdownYear,
    countdownMonth: countdownDate?.month ?? countdownMonth,
    countdownDay: countdownDate?.day ?? countdownDay,
  );

  @override
  bool operator ==(Object other) =>
      other is AppSettings && other.toJson() == toJson();

  @override
  int get hashCode => toJson().hashCode;
}
