import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/favourites_db.dart';
import '../models/person.dart';

sealed class FavouritesState {
  const FavouritesState();
}

final class FavouritesLoading extends FavouritesState {
  const FavouritesLoading();
}

final class FavouritesLoaded extends FavouritesState {
  const FavouritesLoaded({
    required this.favourites,
    required this.uuids,
    this.query = '',
  });

  final List<Person> favourites;
  final Set<String> uuids;
  final String query;
}

class FavouritesCubit extends Cubit<FavouritesState> {
  FavouritesCubit(this._db) : super(const FavouritesLoading());

  final FavouritesDb _db;
  String _query = '';

  Future<void> load([String? query]) async {
    if (query != null) _query = query;
    final allRows = await _db.all();
    final visibleRows =
        _query.trim().isEmpty ? allRows : await _db.search(_query.trim());
    if (isClosed) return;
    emit(FavouritesLoaded(
      favourites: visibleRows,
      uuids: allRows.map((p) => p.uuid).toSet(),
      query: _query,
    ));
  }

  Future<void> toggle(Person person) async {
    if (await _db.isFavourite(person.uuid)) {
      await _db.remove(person.uuid);
    } else {
      await _db.add(person);
    }
    await load();
  }

  Future<void> remove(String uuid) async {
    await _db.remove(uuid);
    await load();
  }

  Future<void> updateNote(String uuid, String? note) async {
    final cleaned = (note == null || note.trim().isEmpty) ? null : note.trim();
    await _db.updateNote(uuid, cleaned);
    await load();
  }
}