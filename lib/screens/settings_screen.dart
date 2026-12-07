import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/people_cubit.dart';
import '../cubit/settings_cubit.dart';

const _nats = ['us', 'gb', 'fr', 'nl', 'de', 'es', 'dk', 'ch'];

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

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
              const SizedBox(height: 8),
              const Text('People per page'),
              const SizedBox(height: 8),
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 10, label: Text('10')),
                  ButtonSegment(value: 20, label: Text('20')),
                  ButtonSegment(value: 50, label: Text('50')),
                ],
                selected: {settings.pageSize},
                onSelectionChanged: (s) => cubit.setPageSize(s.first),
              ),
              const SizedBox(height: 16),
              const Text('Nationalities (none selected means all)'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final code in _nats)
                    FilterChip(
                      label: Text(code.toUpperCase()),
                      selected: settings.nationalities.contains(code),
                      onSelected: (_) => cubit.toggleNationality(code),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              OutlinedButton(
                onPressed: () async {
                  final people = context.read<PeopleCubit>();
                  await cubit.reset();
                  await people.load();
                },
                child: const Text('Reset'),
              ),
            ],
          );
        },
      ),
    );
  }
}