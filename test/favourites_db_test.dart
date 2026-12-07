import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/data/favourites_db.dart';
import 'package:people_book/models/person.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Person _samplePerson(String uuid, String first) => Person(
      uuid: uuid,
      firstName: first,
      lastName: 'Tester',
      email: '$first@example.com',
      phone: '555-0100',
      city: 'Tashkent',
      country: 'Uzbekistan',
      postcode: '100000',
      nat: 'UZ',
      age: 25,
      thumbnail: 'https://example.com/t.jpg',
      picture: 'https://example.com/p.jpg',
      birthday: DateTime(2001, 5, 10),
      latitude: 41.2995,
      longitude: 69.2401,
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

  tearDown(() async {
    await db.close();
  });

  test('all() returns newest first and duplicate add keeps count at 2',
      () async {
    final older = _samplePerson('u-1', 'Older');
    final newer = _samplePerson('u-2', 'Newer');

    await db.add(older, savedAt: 1000);
    await db.add(newer, savedAt: 2000);

    final list = await db.all();
    expect(list.map((p) => p.uuid).toList(), ['u-2', 'u-1']);

    await db.add(older, savedAt: 3000);
    expect(await db.count(), 2);
  });

  test('remove deletes row so isFavourite becomes false', () async {
    final person = _samplePerson('u-1', 'Alice');
    await db.add(person);
    expect(await db.isFavourite('u-1'), isTrue);

    await db.remove('u-1');
    expect(await db.isFavourite('u-1'), isFalse);
  });
}