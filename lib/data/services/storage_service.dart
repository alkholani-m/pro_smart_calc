import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';
import '../models/history_item.dart';
import '../models/vault_note.dart';

class StorageService {
  final SharedPreferences _prefs;

  StorageService(this._prefs);

  static Future<StorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  int getThemeIndex() => _prefs.getInt(AppConstants.keyThemeIndex) ?? 0;

  Future<void> saveThemeIndex(int index) async {
    await _prefs.setInt(AppConstants.keyThemeIndex, index);
  }

  bool getIsDarkMode() => _prefs.getBool(AppConstants.keyIsDarkMode) ?? true;

  Future<void> saveIsDarkMode(bool isDark) async {
    await _prefs.setBool(AppConstants.keyIsDarkMode, isDark);
  }

  bool getIsSoundEnabled() =>
      _prefs.getBool(AppConstants.keySoundEnabled) ?? true;

  Future<void> saveIsSoundEnabled(bool enabled) async {
    await _prefs.setBool(AppConstants.keySoundEnabled, enabled);
  }

  bool getIsDegree() => _prefs.getBool(AppConstants.keyIsDegree) ?? true;

  Future<void> saveIsDegree(bool isDegree) async {
    await _prefs.setBool(AppConstants.keyIsDegree, isDegree);
  }

  List<HistoryItem> getHistory() {
    final rawList = _prefs.getStringList(AppConstants.keyHistory) ?? [];
    final items = <HistoryItem>[];
    for (final raw in rawList) {
      try {
        items.add(HistoryItem.fromJson(raw));
      } catch (_) {}
    }
    return items;
  }

  Future<void> saveHistory(List<HistoryItem> items) async {
    final encoded = items.take(100).map((e) => e.toJson()).toList();
    await _prefs.setStringList(AppConstants.keyHistory, encoded);
  }

  String getVaultPin() =>
      _prefs.getString(AppConstants.keyVaultPin) ?? AppConstants.defaultVaultPin;

  Future<void> saveVaultPin(String newPin) async {
    await _prefs.setString(AppConstants.keyVaultPin, newPin);
  }

  List<VaultNote> getVaultNotes() {
    final rawList = _prefs.getStringList(AppConstants.keyVaultNotes) ?? [];
    final notes = <VaultNote>[];
    for (final raw in rawList) {
      try {
        notes.add(VaultNote.fromJson(raw));
      } catch (_) {}
    }
    return notes;
  }

  Future<void> saveVaultNotes(List<VaultNote> notes) async {
    final encoded = notes.map((e) => e.toJson()).toList();
    await _prefs.setStringList(AppConstants.keyVaultNotes, encoded);
  }
}