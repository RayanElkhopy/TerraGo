import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/country.dart';
import '../state.dart';

class Details extends ConsumerWidget {
  final Country country;
  const Details({super.key, required this.country});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stamped = ref.watch(profile).stamps.contains(country.code);
    final data = ref.watch(populationProvider);
    final facts = {
      'Capital': country.capital,
      'Region': country.region,
      'Languages': country.languages,
      'Currency codes': country.currency,
    };
    return Scaffold(
      appBar: AppBar(title: Text(country.name)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: Hero(
                tag: country.code,
                child: Image.asset(
                  'assets/flags/${country.code}.png',
                  height: 84,
                ),
              ),
            ),
            Text(
              country.name,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () =>
                  ref.read(profile.notifier).toggle(country.code, stamp: true),
              icon: Icon(
                stamped ? Icons.check_circle : Icons.add_circle_outline,
              ),
              label: Text(stamped ? 'Remove stamp' : 'Collect stamp'),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: facts.length,
                itemBuilder: (_, i) {
                  final f = facts.entries.elementAt(i);
                  return ListTile(
                    title: Text(f.key),
                    subtitle: Text(f.value.isEmpty ? 'Unavailable' : f.value),
                  );
                },
              ),
            ),
            Card(
              child: Column(
                children: [
                  ListTile(
                    title: const Text('Population · 2024'),
                    subtitle: data.when(
                      loading: () => const LinearProgressIndicator(),
                      error: (e, _) => Text('$e'),
                      data: (map) => Text(
                        map[country.iso]?.toString().replaceAllMapped(
                              RegExp(r'(\d)(?=(\d{3})+$)'),
                              (m) => '${m[1]},',
                            ) ??
                            'No figures available',
                      ),
                    ),
                  ),
                  if (!data.isLoading)
                    TextButton(
                      onPressed: () => ref.invalidate(populationProvider),
                      child: Text(data.hasError ? 'Retry' : 'Refresh'),
                    ),
                  const Padding(
                    padding: EdgeInsets.only(bottom: 14),
                    child: Text('World Bank · SP.POP.TOTL'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
