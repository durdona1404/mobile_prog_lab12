import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/models/people_page.dart';
import 'package:people_book/models/person.dart';

void main() {
  test('fixture gives three people with string postcode and double coordinates', () {
    final json = jsonDecode(File('test/fixtures/people.json').readAsStringSync())
        as Map<String, dynamic>;
    final page = PeoplePage.fromJson(json);
    expect(page.people.length, 3);
    for (final p in page.people) {
      expect(p.postcode, isA<String>());
      expect(p.latitude, isA<double>());
      expect(p.longitude, isA<double>());
    }
  });

  test('numeric postcode and null id value do not crash', () {
    final person = Person.fromJson({
      'name': {'first': 'Ann', 'last': 'Lee'},
      'location': {
        'city': 'Oslo',
        'country': 'Norway',
        'postcode': 12345,
        'coordinates': {'latitude': '-69.8246', 'longitude': '134.8719'},
      },
      'email': 'ann@example.com',
      'login': {'uuid': 'u-1'},
      'dob': {'date': '1990-05-01T10:00:00.000Z', 'age': 36},
      'phone': '123',
      'id': {'name': 'FN', 'value': null},
      'picture': {'large': 'l', 'thumbnail': 't'},
      'nat': 'NO',
    });
    expect(person.postcode, '12345');
    expect(person.idValue, isNull);
    expect(person.latitude, -69.8246);
  });
}