import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../models/person.dart';

class DetailsScreen extends StatefulWidget {
  const DetailsScreen({super.key, required this.person});

  final Person person;

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  late final TextEditingController _note;

  @override
  void initState() {
    super.initState();
    final fav = context
        .read<FavouritesCubit>()
        .state
        .all
        .where((p) => p.uuid == widget.person.uuid)
        .firstOrNull;
    _note = TextEditingController(text: fav?.note ?? '');
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.person;
    final birthday = p.birthday.toIso8601String().substring(0, 10);
    return Scaffold(
      appBar: AppBar(
        title: Text(p.fullName),
        actions: [
          BlocBuilder<FavouritesCubit, FavouritesState>(
            builder: (context, state) => IconButton(
              icon: Icon(state.ids.contains(p.uuid)
                  ? Icons.star
                  : Icons.star_border),
              onPressed: () => context.read<FavouritesCubit>().toggle(p),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: ClipOval(
              child: Image.network(
                p.picture,
                width: 160,
                height: 160,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.person, size: 160),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(p.fullName, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text('Email: ${p.email}'),
          Text('Phone: ${p.phone}'),
          Text('Address: ${p.city}, ${p.country} ${p.postcode}'),
          Text('Birthday: $birthday (age ${p.age})'),
          Text('Coordinates: ${p.latitude}, ${p.longitude}'),
          BlocBuilder<FavouritesCubit, FavouritesState>(
            builder: (context, state) {
              if (!state.ids.contains(p.uuid)) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Column(
                  children: [
                    TextField(
                      controller: _note,
                      decoration: const InputDecoration(labelText: 'Note'),
                    ),
                    const SizedBox(height: 8),
                    FilledButton(
                      onPressed: () => context
                          .read<FavouritesCubit>()
                          .updateNote(p.uuid, _note.text),
                      child: const Text('Save note'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}