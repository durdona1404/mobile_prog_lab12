import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../models/person.dart';
import '../screens/person_details_screen.dart';

class PersonTile extends StatelessWidget {
  const PersonTile({super.key, required this.person});

  final Person person;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: ClipOval(
        child: Image.network(
          person.thumbnail,
          width: 48,
          height: 48,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const SizedBox(
            width: 48,
            height: 48,
            child: Icon(Icons.person),
          ),
        ),
      ),
      title: Text(person.fullName),
      subtitle: Text('${person.city}, ${person.country} · ${person.nat}'),
      trailing: BlocBuilder<FavouritesCubit, FavouritesState>(
        builder: (context, state) {
          final fav = state.ids.contains(person.uuid);
          return IconButton(
            icon: Icon(fav ? Icons.star : Icons.star_border),
            onPressed: () => context.read<FavouritesCubit>().toggle(person),
          );
        },
      ),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => DetailsScreen(person: person)),
      ),
    );
  }
}