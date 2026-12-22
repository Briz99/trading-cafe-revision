import 'package:shared_preferences/shared_preferences.dart';

/// Durable storage of the learner's progress, as one serialised document.
abstract interface class ProgressStore {
  Future<String?> read();

  Future<void> write(String document);
}

/// On-device storage. The whole history is a few kilobytes, so one key is
/// enough; a database can replace this behind the same interface later.
class SharedPreferencesProgressStore implements ProgressStore {
  new({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const storageKey = 'progress_v1';

  final SharedPreferencesAsync _preferences;

  @override
  Future<String?> read() => _preferences.getString(storageKey);

  @override
  Future<void> write(String document) =>
      _preferences.setString(storageKey, document);
}

/// Volatile storage, for tests and previews.
class InMemoryProgressStore implements ProgressStore {
  new([this.document]);

  String? document;

  @override
  Future<String?> read() async => document;

  @override
  Future<void> write(String document) async => this.document = document;
}
