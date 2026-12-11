import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/sound_fx.dart';
import '../data/models/vault_note.dart';
import '../data/services/storage_service.dart';
import '../data/services/update_service.dart';

class SettingsProvider extends ChangeNotifier {
  final StorageService _storage;

  late int _themeIndex;
  late bool _isDarkMode;
  late bool _isSoundEnabled;
  late String _vaultPin;
  late List<VaultNote> _vaultNotes;

  bool _isCheckingUpdate = false;
  AppUpdateInfo? _latestUpdate;
  String? _updateError;

  SettingsProvider(this._storage) {
    _themeIndex =
        _storage.getThemeIndex().clamp(0, AppColors.palettes.length - 1);
    _isDarkMode = _storage.getIsDarkMode();
    _isSoundEnabled = _storage.getIsSoundEnabled();
    SoundFx.enabled = _isSoundEnabled;
    _vaultPin = _storage.getVaultPin();
    _vaultNotes = _storage.getVaultNotes();
  }

  int get themeIndex => _themeIndex;
  AppThemePalette get currentPalette => AppColors.palettes[_themeIndex];
  bool get isDarkMode => _isDarkMode;
  bool get isSoundEnabled => _isSoundEnabled;
  String get vaultPin => _vaultPin;
  List<VaultNote> get vaultNotes => List.unmodifiable(_vaultNotes);

  bool get isCheckingUpdate => _isCheckingUpdate;
  AppUpdateInfo? get latestUpdate => _latestUpdate;
  String? get updateError => _updateError;

  Future<void> setThemeIndex(int index) async {
    if (index < 0 || index >= AppColors.palettes.length) return;
    _themeIndex = index;
    notifyListeners();
    await _storage.saveThemeIndex(index);
  }

  Future<void> toggleDarkMode(bool isDark) async {
    _isDarkMode = isDark;
    notifyListeners();
    await _storage.saveIsDarkMode(isDark);
  }

  Future<void> toggleSound(bool enabled) async {
    _isSoundEnabled = enabled;
    SoundFx.enabled = enabled;
    if (enabled) {
      SoundFx.play(KeySoundType.equals);
    }
    notifyListeners();
    await _storage.saveIsSoundEnabled(enabled);
  }

  Future<void> updateVaultPin(String newPin) async {
    final cleaned = newPin.trim();
    if (cleaned.length < 4) return;
    _vaultPin = cleaned;
    notifyListeners();
    await _storage.saveVaultPin(cleaned);
  }

  Future<void> addOrUpdateVaultNote({
    String? id,
    required String title,
    required String content,
  }) async {
    if (id != null) {
      final idx = _vaultNotes.indexWhere((n) => n.id == id);
      if (idx != -1) {
        _vaultNotes[idx] = VaultNote(
          id: id,
          title: title,
          content: content,
          updatedAt: DateTime.now(),
        );
      }
    } else {
      _vaultNotes.insert(
        0,
        VaultNote(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          title: title,
          content: content,
          updatedAt: DateTime.now(),
        ),
      );
    }
    notifyListeners();
    await _storage.saveVaultNotes(_vaultNotes);
  }

  Future<void> deleteVaultNote(String id) async {
    _vaultNotes.removeWhere((n) => n.id == id);
    notifyListeners();
    await _storage.saveVaultNotes(_vaultNotes);
  }

  Future<void> checkForAppUpdate() async {
    if (_isCheckingUpdate) return;
    _isCheckingUpdate = true;
    _updateError = null;
    notifyListeners();

    try {
      _latestUpdate = await UpdateService.checkForUpdates();
    } catch (e) {
      _updateError = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isCheckingUpdate = false;
      notifyListeners();
    }
  }
}