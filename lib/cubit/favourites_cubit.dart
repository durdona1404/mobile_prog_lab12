import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/favourites_db.dart';
import '../models/person.dart';

class FavouritesState {
  const FavouritesState({
    this.all = const [],
    this.shown = const [],
    this.query = '',
  });

  final List<Person> all;
  final List<Person> shown;
  final String query;

  Set<String> get ids => {for (final p in all) p.uuid};
  int get total => all.length;
}

class FavouritesCubit extends Cubit<FavouritesState> {
  FavouritesCubit(this._db) : super(const FavouritesState());

  final FavouritesDb _db;

  Future<void> load() => _reload(state.query);

  Future<void> search(String text) => _reload(text.trim());

  Future<void> toggle(Person person) async {
    if (state.ids.contains(person.uuid)) {
      await _db.remove(person.uuid);
    } else {
      await _db.add(person);
    }
    await _reload(state.query);
  }

  Future<void> remove(String uuid) async {
    await _db.remove(uuid);
    await _reload(state.query);
  }

  Future<void> updateNote(String uuid, String note) async {
    await _db.updateNote(uuid, note);
    await _reload(state.query);
  }

  Future<void> _reload(String query) async {
    final all = await _db.all();
    final shown = query.isEmpty ? all : await _db.search(query);
    if (isClosed) return;
    emit(FavouritesState(all: all, shown: shown, query: query));
  }
}