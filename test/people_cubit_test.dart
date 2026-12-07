import 'dart:io';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:people_book/cubit/people_cubit.dart';
import 'package:people_book/data/people_api.dart';
import 'package:people_book/data/settings_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late PeopleApi api;
  late SettingsStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'seed': 'lab12'});
    store = SettingsStore(await SharedPreferences.getInstance());
    final fixture = File('test/fixtures/people.json').readAsStringSync();
    api = PeopleApi(
      client: MockClient((_) async => http.Response(fixture, 200)),
    );
  });

  blocTest<PeopleCubit, PeopleState>(
    'load() emits PeopleLoading then PeopleLoaded',
    build: () => PeopleCubit(api, store),
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<PeopleLoading>(),
      isA<PeopleLoaded>(),
    ],
  );
}