import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/favourites_cubit.dart';
import '../models/person.dart';

class PersonDetailsScreen extends StatelessWidget {
  const PersonDetailsScreen({super.key, required this.person});

  final Person person;

  String _formatDate(DateTime dt) {
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '${dt.year}-$m-$d';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(person.fullName),
        actions: [
          BlocBuilder<FavouritesCubit, FavouritesState>(
            builder: (context, state) {
              final isFav = state is FavouritesLoaded &&
                  state.uuids.contains(person.uuid);
              return IconButton(
                icon: Icon(
                  isFav ? Icons.star : Icons.star_border,
                  color: isFav ? Colors.amber : null,
                ),
                onPressed: () => context.read<FavouritesCubit>().toggle(person),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: ClipOval(
              child: Image.network(
                person.picture,
                width: 140,
                height: 140,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const CircleAvatar(
                  radius: 70,
                  child: Icon(Icons.person, size: 64),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              person.fullName,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: 24),
          ListTile(
            leading: const Icon(Icons.email),
            title: const Text('Email'),
            subtitle: Text(person.email),
          ),
          ListTile(
            leading: const Icon(Icons.phone),
            title: const Text('Phone'),
            subtitle: Text(person.phone),
          ),
          ListTile(
            leading: const Icon(Icons.location_on),
            title: const Text('Address'),
            subtitle: Text(
              '${person.city}, ${person.country} (${person.postcode})',
            ),
          ),
          ListTile(
            leading: const Icon(Icons.cake),
            title: const Text('Birthday'),
            subtitle: Text(
              '${_formatDate(person.birthday)} (Age ${person.age})',
            ),
          ),
          ListTile(
            leading: const Icon(Icons.explore),
            title: const Text('Coordinates'),
            subtitle: Text('${person.latitude}, ${person.longitude}'),
          ),
          if (person.idValue != null)
            ListTile(
              leading: const Icon(Icons.badge),
              title: const Text('ID'),
              subtitle: Text(person.idValue!),
            ),
        ],
      ),
    );
  }
}