import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/settings_repository.dart';

final class SettingsState extends Equatable {
  final String currency;
  final ThemeMode themeMode;

  const SettingsState({
    this.currency = 'AED',
    this.themeMode = ThemeMode.system,
  });

  SettingsState copyWith({String? currency, ThemeMode? themeMode}) {
    return SettingsState(
      currency: currency ?? this.currency,
      themeMode: themeMode ?? this.themeMode,
    );
  }

  @override
  List<Object?> get props => [currency, themeMode];
}

/// Provided ABOVE MaterialApp (app-scoped, unlike the screen-scoped cubits)
/// because theme and currency affect the whole widget tree.
class SettingsCubit extends Cubit<SettingsState> {
  final SettingsRepository _repository;
  StreamSubscription<Map<String, String>>? _subscription;

  SettingsCubit({required SettingsRepository repository})
      : _repository = repository,
        super(const SettingsState()) {
    _subscription = _repository.watchAll().listen((settings) {
      emit(SettingsState(
        currency: settings[SettingsKeys.currency] ?? 'AED',
        themeMode: switch (settings[SettingsKeys.themeMode]) {
          'light' => ThemeMode.light,
          'dark' => ThemeMode.dark,
          _ => ThemeMode.system,
        },
      ));
    });
  }

  Future<void> setCurrency(String currency) =>
      _repository.set(SettingsKeys.currency, currency);

  Future<void> setThemeMode(ThemeMode mode) =>
      _repository.set(SettingsKeys.themeMode, mode.name);

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
