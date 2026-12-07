import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/people_cubit.dart';
import '../widgets/person_tile.dart';
import 'favourites_screen.dart';
import 'settings_screen.dart';

class PeopleScreen extends StatelessWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('People Book'),
        actions: [
          IconButton(
            icon: const Icon(Icons.star),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const FavouritesScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: BlocBuilder<PeopleCubit, PeopleState>(
        builder: (context, state) {
          switch (state) {
            case PeopleLoading():
              return const Center(child: CircularProgressIndicator());
            case PeopleError(:final message):
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(message, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => context.read<PeopleCubit>().load(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            case PeopleLoaded():
              return RefreshIndicator(
                onRefresh: () => context.read<PeopleCubit>().refresh(),
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: state.people.length + 1,
                  itemBuilder: (context, i) {
                    if (i < state.people.length) {
                      return PersonTile(person: state.people[i]);
                    }
                    return Padding(
                      padding: const EdgeInsets.all(16),
                      child: state.loadingMore
                          ? const Center(child: CircularProgressIndicator())
                          : TextButton(
                              onPressed: () =>
                                  context.read<PeopleCubit>().loadMore(),
                              child: Text(
                                  'Load more (${state.people.length} shown)'),
                            ),
                    );
                  },
                ),
              );
          }
        },
      ),
    );
  }
}