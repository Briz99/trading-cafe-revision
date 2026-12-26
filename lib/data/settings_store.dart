import 'package:shared_preferences/shared_preferences.dart';

/// Durable storage of the settings, as one serialised document.
abstract interface class SettingsStore {
  Future<String?> read();

  Future<void> write(String document);
}

class SharedPreferencesSettingsStore implements SettingsStore {
  new({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const storageKey = 'settings_v1';

  final SharedPreferencesAsync _preferences;

  @override
  Future<String?> read() => _preferences.getString(storageKey);

  @override
  Future<void> write(String document) =>
      _preferences.setString(storageKey, document);
}

class InMemorySettingsStore implements SettingsStore {
  new([this.document]);

  String? document;

  @override
  Future<String?> read() async => document;

  @override
  Future<void> write(String document) async => this.document = document;
}
