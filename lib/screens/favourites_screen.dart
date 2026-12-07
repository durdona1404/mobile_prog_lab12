import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../widgets/person_tile.dart';

class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: BlocBuilder<FavouritesCubit, FavouritesState>(
          builder: (context, state) => Text('Favourites (${state.total})'),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search by name',
                border: OutlineInputBorder(),
              ),
              onChanged: context.read<FavouritesCubit>().search,
            ),
          ),
          Expanded(
            child: BlocBuilder<FavouritesCubit, FavouritesState>(
              builder: (context, state) {
                if (state.shown.isEmpty) {
                  return const Center(child: Text('No favourites'));
                }
                return ListView.builder(
                  itemCount: state.shown.length,
                  itemBuilder: (context, i) {
                    final p = state.shown[i];
                    return Dismissible(
                      key: ValueKey(p.uuid),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: Colors.red,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 16),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (_) =>
                          context.read<FavouritesCubit>().remove(p.uuid),
                      child: PersonTile(person: p),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}