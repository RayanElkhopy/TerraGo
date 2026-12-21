import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../state.dart';
import '../widgets/pass.dart';
import '../models/country.dart';

class Explore extends ConsumerStatefulWidget {
  const Explore({super.key});
  @override
  ConsumerState<Explore> createState() => _ExploreState();
}

class _ExploreState extends ConsumerState<Explore> {
  int _tab = 0;
  String _query = '', _filter = 'All';
  @override
  Widget build(BuildContext context) {
    final user = ref.watch(profile);
    return Scaffold(
      appBar: AppBar(
        title: Text(['Explore', 'Favorites', 'My passport'][_tab]),
        actions: [
          IconButton(
            tooltip: 'Flag quiz',
            onPressed: ref
                .watch(countriesProvider)
                .maybeWhen(
                  data: (list) =>
                      () => context.push('/quiz', extra: list),
                  orElse: () => null,
                ),
            icon: const Icon(Icons.quiz_outlined),
          ),
          IconButton(
            tooltip: 'Change theme',
            onPressed: () => ref.read(profile.notifier).theme(!user.dark),
            icon: Icon(user.dark ? Icons.light_mode : Icons.dark_mode_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: ref
                .watch(countriesProvider)
                .when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (_, _) => Center(
                    child: FilledButton(
                      onPressed: () => ref.invalidate(countriesProvider),
                      child: const Text('Reload atlas'),
                    ),
                  ),
                  data: (list) => _body(list, user),
                ),
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() {
          _tab = i;
          _query = '';
          _filter = 'All';
        }),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_outline),
            label: 'Favorites',
          ),
          NavigationDestination(
            icon: Icon(Icons.book_outlined),
            label: 'Passport',
          ),
        ],
      ),
    );
  }

  Widget _body(List<Country> all, Traveler user) {
    final items = all
        .where(
          (c) => switch (_tab) {
            1 => user.saved.contains(c.code),
            2 => user.stamps.contains(c.code),
            _ => c.matches(_query, _filter),
          },
        )
        .toList();
    return CustomScrollView(
      key: ValueKey(_tab),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList.list(
            children: [
              if (_tab != 1) Passport(user: user, total: all.length),
              if (_tab == 0) ...[
                const SizedBox(height: 18),
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'Country or capital',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (s) => setState(() => _query = s),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final name in {'All', ...all.map((c) => c.region)})
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(name),
                            selected: name == _filter,
                            onSelected: (_) => setState(() => _filter = name),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        if (items.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Text(
                [
                  'No matches. Try another capital or region.',
                  'Tap a heart to save a country.',
                  'Open a country and collect your first stamp.',
                ][_tab],
                textAlign: TextAlign.center,
              ),
            ),
          )
        else if (_tab == 2)
          SliverToBoxAdapter(
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 180,
                mainAxisExtent: 148,
              ),
              itemCount: items.length,
              itemBuilder: (_, i) => _stamp(items[i]),
            ),
          )
        else
          SliverList.builder(
            itemCount: items.length,
            itemBuilder: (_, i) {
              final c = items[i];
              return ListTile(
                onTap: () => context.push('/country', extra: c),
                leading: Hero(
                  tag: c.code,
                  child: Image.asset('assets/flags/${c.code}.png', height: 32),
                ),
                title: Text(c.name),
                subtitle: Text(c.capital),
                trailing: IconButton(
                  tooltip: 'Toggle favorite',
                  icon: Icon(
                    user.saved.contains(c.code)
                        ? Icons.favorite
                        : Icons.favorite_border,
                  ),
                  onPressed: () => ref.read(profile.notifier).toggle(c.code),
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _stamp(Country c) => Card(
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(24),
      side: BorderSide(color: Theme.of(context).colorScheme.primary),
    ),
    child: InkWell(
      onTap: () => context.push('/country', extra: c),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            children: [
              Image.asset('assets/flags/${c.code}.png', height: 36),
              Text(c.iso, style: Theme.of(context).textTheme.titleLarge),
              Text(c.name),
            ],
          ),
        ),
      ),
    ),
  );
}
