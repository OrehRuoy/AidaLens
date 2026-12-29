import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/pattern_models.dart';
import '../services/iap_service.dart';
import '../services/pattern_storage.dart';

class AppController extends ChangeNotifier {
  AppController({IapService? iapService, List<CrossStitchPattern>? initialPatterns})
      : iap = iapService ?? IapService() {
    if (initialPatterns != null) {
      _savedPatterns.addAll(initialPatterns);
    }
  }

  static const String _keyNightMode = 'pref_warm_night_mode_v1';

  final IapService iap;
  bool _warmNightMode = false;
  final List<CrossStitchPattern> _savedPatterns = [];
  bool _initialized = false;

  bool get warmNightMode => _warmNightMode;
  ThemeMode get themeMode => _warmNightMode ? ThemeMode.dark : ThemeMode.light;
  List<CrossStitchPattern> get savedPatterns =>
      List<CrossStitchPattern>.unmodifiable(_savedPatterns);
  bool get initialized => _initialized;

  Future<void> init() async {
    if (_initialized) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      _warmNightMode = prefs.getBool(_keyNightMode) ?? false;
    } catch (_) {}
    await iap.init();
    final loaded = await PatternStorage.loadAll();
    _savedPatterns
      ..clear()
      ..addAll(loaded);
    _initialized = true;
    notifyListeners();
  }

  Future<void> toggleNightMode() async {
    _warmNightMode = !_warmNightMode;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyNightMode, _warmNightMode);
    } catch (_) {}
  }

  void setNightModeForPreview(bool value) {
    _warmNightMode = value;
    notifyListeners();
  }

  Future<void> upsertPattern(CrossStitchPattern pattern, {bool persist = true}) async {
    final idx = _savedPatterns.indexWhere((p) => p.id == pattern.id);
    if (idx >= 0) {
      _savedPatterns[idx] = pattern;
    } else {
      _savedPatterns.insert(0, pattern);
    }
    notifyListeners();
    if (persist) await PatternStorage.saveAll(_savedPatterns);
  }

  Future<void> removePattern(String id) async {
    _savedPatterns.removeWhere((p) => p.id == id);
    notifyListeners();
    await PatternStorage.saveAll(_savedPatterns);
  }

  Future<void> persistProgress() async {
    notifyListeners();
    await PatternStorage.saveAll(_savedPatterns);
  }

  @override
  void dispose() {
    iap.dispose();
    super.dispose();
  }
}
