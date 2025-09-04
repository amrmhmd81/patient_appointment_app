import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:patient_appointment_app/data/services/hive_provider.dart';
class SettingsState {
  final bool isFirstLaunch;
  final bool isLoggedIn;
  final ThemeMode themeMode;
  final bool isLoading;
  const SettingsState({
    this.isFirstLaunch = true,
    this.isLoggedIn = false,
    this.themeMode = ThemeMode.light,
    this.isLoading = false,
  });
  SettingsState copyWith({
    bool? isFirstLaunch,
    bool? isLoggedIn,
    ThemeMode? themeMode,
    bool? isLoading,
  }) {
    return SettingsState(
      isFirstLaunch: isFirstLaunch ?? this.isFirstLaunch,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      themeMode: themeMode ?? this.themeMode,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
class SettingsNotifier extends StateNotifier<SettingsState> {
  final Ref ref;
  SettingsNotifier(this.ref) : super(const SettingsState()) {
    _loadSettings();
  }
  Future<void> _loadSettings() async {
    state = state.copyWith(isLoading: true);
    try {
      final hiveService = ref.read(hiveServiceProvider);
      final isFirstLaunch = !hiveService.isLoggedIn && hiveService.userPhone == null;
      final isLoggedIn = hiveService.isLoggedIn;
      const themeMode = ThemeMode.light;
      state = SettingsState(
        isFirstLaunch: isFirstLaunch,
        isLoggedIn: isLoggedIn,
        themeMode: themeMode,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }
  Future<void> setFirstLaunchCompleted() async {
    state = state.copyWith(isFirstLaunch: false);
  }
  Future<void> setLoggedIn(bool isLoggedIn, {String? phoneNumber}) async {
    final hiveService = ref.read(hiveServiceProvider);
    if (isLoggedIn && phoneNumber != null) {
      await hiveService.login(phoneNumber);
    } else if (!isLoggedIn) {
      await hiveService.logout();
    }
    state = state.copyWith(isLoggedIn: isLoggedIn);
  }
  Future<void> setThemeMode(ThemeMode themeMode) async {
    state = state.copyWith(themeMode: themeMode);
  }
  Future<void> logout() async {
    await setLoggedIn(false);
  }
  Future<void> refresh() async {
    await _loadSettings();
  }
}
final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier(ref);
});
final isFirstLaunchProvider = Provider<bool>((ref) {
  return ref.watch(settingsProvider).isFirstLaunch;
});
final isLoggedInSettingsProvider = Provider<bool>((ref) {
  return ref.watch(settingsProvider).isLoggedIn;
});
final themeModeProvider = Provider<ThemeMode>((ref) {
  return ref.watch(settingsProvider).themeMode;
});
