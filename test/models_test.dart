import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/models/people_page.dart';
import 'package:people_book/models/person.dart';

void main() {
  test('PeoplePage parses fixture with String postcodes and double coordinates',
      () {
    final raw = File('test/fixtures/people.json').readAsStringSync();
    final page = PeoplePage.fromJson(jsonDecode(raw) as Map<String, dynamic>);

    expect(page.people, hasLength(3));
    expect(page.seed, 'lab12');
    expect(page.page, 1);
    expect(page.people.first.postcode, isA<String>());
    expect(page.people.first.latitude, isA<double>());
    expect(page.people.first.longitude, isA<double>());
  });

  test('Person.fromJson handles int postcode and null id.value', () {
    final map = <String, dynamic>{
      'name': {'first': 'Test', 'last': 'User'},
      'location': {
        'city': 'Berlin',
        'country': 'Germany',
        'postcode': 12345,
        'coordinates': {'latitude': '-69.8246', 'longitude': '134.1234'},
      },
      'email': 'test@example.com',
      'login': {'uuid': 'abc-123'},
      'dob': {'date': '2000-01-01T00:00:00.000Z', 'age': 26},
      'phone': '123-456',
      'id': {'name': 'TAX', 'value': null},
      'picture': {
        'large': 'https://example.com/l.jpg',
        'thumbnail': 'https://example.com/t.jpg',
      },
      'nat': 'DE',
    };

    final person = Person.fromJson(map);
    expect(person.postcode, '12345');
    expect(person.idValue, isNull);
    expect(person.latitude, -69.8246);
  });
}