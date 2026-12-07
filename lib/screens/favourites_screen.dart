import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/favourites_cubit.dart';
import '../models/person.dart';
import 'person_details_screen.dart';

class FavouritesScreen extends StatefulWidget {
  const FavouritesScreen({super.key});

  @override
  State<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends State<FavouritesScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _editNote(BuildContext context, Person person) async {
    final controller = TextEditingController(text: person.note ?? '');
    final cubit = context.read<FavouritesCubit>();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Note for ${person.firstName}'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Write a short note...',
            border: OutlineInputBorder(),
          ),
          maxLines: 2,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              cubit.updateNote(person.uuid, controller.text);
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: BlocBuilder<FavouritesCubit, FavouritesState>(
          builder: (context, state) {
            final count = state is FavouritesLoaded ? state.uuids.length : 0;
            return Text('Favourites ($count)');
          },
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Search by first or last name...',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    context.read<FavouritesCubit>().load('');
                  },
                ),
              ),
              onChanged: (value) => context.read<FavouritesCubit>().load(value),
            ),
          ),
          Expanded(
            child: BlocBuilder<FavouritesCubit, FavouritesState>(
              builder: (context, state) {
                if (state is! FavouritesLoaded) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.favourites.isEmpty) {
                  return const Center(child: Text('No saved favourites yet.'));
                }
                return ListView.separated(
                  itemCount: state.favourites.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final person = state.favourites[index];
                    return Dismissible(
                      key: ValueKey(person.uuid),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: Colors.red,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (_) =>
                          context.read<FavouritesCubit>().remove(person.uuid),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundImage: NetworkImage(person.thumbnail),
                          onBackgroundImageError: (_, _) {},
                          child: const Icon(Icons.person),
                        ),
                        title: Text(person.fullName),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${person.city}, ${person.country} · ${person.nat}',
                            ),
                            if (person.note != null && person.note!.isNotEmpty)
                              Text(
                                'Note: ${person.note}',
                                style: TextStyle(
                                  fontStyle: FontStyle.italic,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.edit_note),
                          tooltip: 'Edit note',
                          onPressed: () => _editNote(context, person),
                        ),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => PersonDetailsScreen(person: person),
                          ),
                        ),
                      ),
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