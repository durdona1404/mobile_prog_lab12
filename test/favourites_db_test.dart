import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/data/favourites_db.dart';
import 'package:people_book/models/person.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Person _person(String uuid, String first) => Person(
      uuid: uuid,
      firstName: first,
      lastName: 'Test',
      email: '$first@example.com',
      phone: '123',
      city: 'Oslo',
      country: 'Norway',
      postcode: '0150',
      nat: 'NO',
      age: 30,
      thumbnail: 't',
      picture: 'p',
      birthday: DateTime(1996, 1, 1),
      latitude: 59.9,
      longitude: 10.7,
    );

void main() {
  sqfliteFfiInit();
  late FavouritesDb db;

  setUp(() async {
    db = await FavouritesDb.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
  });

  tearDown(() => db.close());

  test('all returns newest first and re-adding keeps count at 2', () async {
    await db.add(_person('a', 'Ann'), savedAt: DateTime(2026, 1, 1));
    await db.add(_person('b', 'Bob'), savedAt: DateTime(2026, 1, 2));
    final list = await db.all();
    expect(list.map((p) => p.uuid), ['b', 'a']);
    await db.add(_person('a', 'Ann'), savedAt: DateTime(2026, 1, 3));
    expect(await db.count(), 2);
  });

  test('isFavourite is false after remove', () async {
    await db.add(_person('a', 'Ann'));
    expect(await db.isFavourite('a'), true);
    await db.remove('a');
    expect(await db.isFavourite('a'), false);
  });
}