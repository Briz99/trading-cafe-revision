import 'package:shared_preferences/shared_preferences.dart';

/// Durable storage of one small text document.
abstract interface class DocumentStore {
  Future<String?> read();

  Future<void> write(String document);
}

/// On-device storage under one key.
class SharedPreferencesDocumentStore implements DocumentStore {
  new(this.storageKey, {SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  final String storageKey;
  final SharedPreferencesAsync _preferences;

  @override
  Future<String?> read() => _preferences.getString(storageKey);

  @override
  Future<void> write(String document) =>
      _preferences.setString(storageKey, document);
}

/// Volatile storage, for tests.
class InMemoryDocumentStore implements DocumentStore {
  new([this.document]);

  String? document;

  @override
  Future<String?> read() async => document;

  @override
  Future<void> write(String document) async => this.document = document;
}
