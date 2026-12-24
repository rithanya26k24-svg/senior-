class AppSettings {
  const AppSettings({
    this.darkMode = false,
    this.notificationsEnabled = true,
    this.largeText = false,
  });

  final bool darkMode;
  final bool notificationsEnabled;
  final bool largeText;

  AppSettings copyWith({
    bool? darkMode,
    bool? notificationsEnabled,
    bool? largeText,
  }) {
    return AppSettings(
      darkMode: darkMode ?? this.darkMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      largeText: largeText ?? this.largeText,
    );
  }
}
