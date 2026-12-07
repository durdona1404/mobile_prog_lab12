import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:people_book/data/people_api.dart';

void main() {
  test('error body becomes ApiException', () {
    final api = PeopleApi(
      client: MockClient((_) async => http.Response('{"error": "down"}', 200)),
    );
    expect(api.getPeople(seed: 'x'), throwsA(isA<ApiException>()));
  });
}