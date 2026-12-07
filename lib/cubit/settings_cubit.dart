import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/settings_store.dart';

class Settings {
  const Settings({
    required this.darkMode,
    required this.pageSize,
    required this.nationalities,
  });

  final bool darkMode;
  final int pageSize;
  final List<String> nationalities;
}

class SettingsCubit extends Cubit<Settings> {
  SettingsCubit(this._store)
      : super(
          Settings(
            darkMode: _store.darkMode,
            pageSize: _store.pageSize,
            nationalities: _store.nationalities,
          ),
        );

  final SettingsStore _store;

  Future<void> setDarkMode(bool value) async {
    await _store.setDarkMode(value);
    emit(Settings(
      darkMode: value,
      pageSize: state.pageSize,
      nationalities: state.nationalities,
    ));
  }

  Future<void> setPageSize(int value) async {
    await _store.setPageSize(value);
    emit(Settings(
      darkMode: state.darkMode,
      pageSize: value,
      nationalities: state.nationalities,
    ));
  }

  Future<void> toggleNationality(String nat) async {
    final updated = List<String>.from(state.nationalities);
    if (updated.contains(nat)) {
      updated.remove(nat);
    } else {
      updated.add(nat);
    }
    await _store.setNationalities(updated);
    emit(Settings(
      darkMode: state.darkMode,
      pageSize: state.pageSize,
      nationalities: updated,
    ));
  }

  Future<void> reset() async {
    await _store.reset();
    emit(Settings(
      darkMode: _store.darkMode,
      pageSize: _store.pageSize,
      nationalities: _store.nationalities,
    ));
  }
}