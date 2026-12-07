import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/people_cubit.dart';
import '../cubit/settings_cubit.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const _availableNats = ['us', 'gb', 'fr', 'de', 'es', 'dk', 'nl'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: BlocBuilder<SettingsCubit, Settings>(
        builder: (context, settings) {
          final cubit = context.read<SettingsCubit>();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SwitchListTile(
                title: const Text('Dark mode'),
                value: settings.darkMode,
                onChanged: cubit.setDarkMode,
              ),
              const Divider(),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'People per page',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 10, label: Text('10')),
                  ButtonSegment(value: 20, label: Text('20')),
                  ButtonSegment(value: 50, label: Text('50')),
                ],
                selected: {settings.pageSize},
                onSelectionChanged: (selection) =>
                    cubit.setPageSize(selection.first),
              ),
              const SizedBox(height: 16),
              const Text(
                'Nationalities (empty = all)',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final nat in _availableNats)
                    FilterChip(
                      label: Text(nat.toUpperCase()),
                      selected: settings.nationalities.contains(nat),
                      onSelected: (_) => cubit.toggleNationality(nat),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () async {
                  final peopleCubit = context.read<PeopleCubit>();
                  await cubit.reset();
                  await peopleCubit.load();
                },
                icon: const Icon(Icons.restore),
                label: const Text('Reset defaults'),
              ),
            ],
          );
        },
      ),
    );
  }
}