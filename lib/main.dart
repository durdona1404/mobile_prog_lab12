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

  runApp(
    PeopleBookApp(
      settings: SettingsStore(prefs),
      favouritesDb: db,
    ),
  );
}

class PeopleBookApp extends StatelessWidget {
  const PeopleBookApp({
    super.key,
    required this.settings,
    required this.favouritesDb,
  });

  final SettingsStore settings;
  final FavouritesDb favouritesDb;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => PeopleApi()),
        RepositoryProvider.value(value: settings),
        RepositoryProvider.value(value: favouritesDb),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => SettingsCubit(settings)),
          BlocProvider(
            create: (ctx) => PeopleCubit(
              ctx.read<PeopleApi>(),
              settings,
            )..load(),
          ),
          BlocProvider(
            create: (_) => FavouritesCubit(favouritesDb)..load(),
          ),
        ],
        child: BlocBuilder<SettingsCubit, Settings>(
          builder: (context, state) {
            return MaterialApp(
              title: 'People Book',
              themeMode: state.darkMode ? ThemeMode.dark : ThemeMode.light,
              theme: ThemeData(
                colorSchemeSeed: Colors.teal,
                brightness: Brightness.light,
              ),
              darkTheme: ThemeData(
                colorSchemeSeed: Colors.teal,
                brightness: Brightness.dark,
              ),
              home: const PeopleScreen(),
            );
          },
        ),
      ),
    );
  }
}