import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'cubit/favourites_cubit.dart';
import 'cubit/people_cubit.dart';
import 'cubit/settings_cubit.dart';
import 'data/favourites_db.dart';
import 'data/people_api.dart';
import 'data/settings_store.dart';
import 'screens/people_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final db = await FavouritesDb.open();
  runApp(PeopleBookApp(settings: SettingsStore(prefs), db: db));
}

class PeopleBookApp extends StatelessWidget {
  const PeopleBookApp({super.key, required this.settings, required this.db});

  final SettingsStore settings;
  final FavouritesDb db;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<SettingsStore>.value(value: settings),
        RepositoryProvider<FavouritesDb>.value(value: db),
        RepositoryProvider<PeopleApi>(create: (_) => PeopleApi()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (c) => SettingsCubit(c.read<SettingsStore>())),
          BlocProvider(
            create: (c) =>
                PeopleCubit(c.read<PeopleApi>(), c.read<SettingsStore>())..load(),
          ),
          BlocProvider(
            create: (c) => FavouritesCubit(c.read<FavouritesDb>())..load(),
          ),
        ],
        child: BlocListener<SettingsCubit, Settings>(
          listenWhen: (a, b) =>
              a.pageSize != b.pageSize ||
              !listEquals(a.nationalities, b.nationalities),
          listener: (context, _) => context.read<PeopleCubit>().load(),
          child: BlocBuilder<SettingsCubit, Settings>(
            builder: (context, s) => MaterialApp(
              title: 'People Book',
              themeMode: s.darkMode ? ThemeMode.dark : ThemeMode.light,
              theme: ThemeData(colorSchemeSeed: Colors.indigo),
              darkTheme: ThemeData(
                colorSchemeSeed: Colors.indigo,
                brightness: Brightness.dark,
              ),
              home: const PeopleScreen(),
            ),
          ),
        ),
      ),
    );
  }
}