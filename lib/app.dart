import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'models/country.dart';
import 'screens/explore.dart';
import 'screens/details.dart';
import 'screens/quiz.dart';
import 'state.dart';

final routerProvider = Provider((ref) {
  final router = GoRouter(
    redirect: (_, s) {
      final welcome = s.uri.path == '/welcome';
      if (ref.read(profile).name.isEmpty) return welcome ? null : '/welcome';
      return welcome ? '/' : null;
    },
    routes: [
      GoRoute(path: '/welcome', builder: (_, _) => const Welcome()),
      GoRoute(path: '/', builder: (_, _) => const Explore()),
      GoRoute(
        path: '/country',
        builder: (_, s) => s.extra is Country
            ? Details(country: s.extra as Country)
            : const Explore(),
      ),
      GoRoute(
        path: '/quiz',
        builder: (_, s) => s.extra is List<Country>
            ? Quiz(countries: s.extra as List<Country>)
            : const Explore(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
const pine = Color(0xff073f3d);
const gold = Color(0xffffda90);
ThemeData _theme(Brightness mode) {
  final colors = ColorScheme.fromSeed(seedColor: pine, brightness: mode);
  return ThemeData(
    colorScheme: colors,
    useMaterial3: true,
    textTheme: TextTheme(
      headlineMedium: TextStyle(
        fontSize: 30,
        letterSpacing: -1,
        fontWeight: FontWeight.w800,
        color: colors.onSurface,
      ),
      titleLarge: TextStyle(
        fontWeight: FontWeight.bold,
        color: colors.onSurface,
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(18)),
      ),
    ),
  );
}

class TerraGo extends ConsumerWidget {
  const TerraGo({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    title: 'TerraGo',
    debugShowCheckedModeBanner: false,
    routerConfig: ref.watch(routerProvider),
    theme: _theme(Brightness.light),
    darkTheme: _theme(Brightness.dark),
    themeMode: ref.watch(profile.select((p) => p.dark))
        ? ThemeMode.dark
        : ThemeMode.light,
  );
}

class Welcome extends ConsumerStatefulWidget {
  const Welcome({super.key});
  @override
  ConsumerState<Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends ConsumerState<Welcome> {
  final _key = GlobalKey<FormState>();
  final _name = TextEditingController();
  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    if (!_key.currentState!.validate()) return;
    await ref.read(profile.notifier).rename(_name.text);
    if (mounted) context.go('/');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Form(
              key: _key,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: Image.asset('assets/horizon.png'),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'TerraGo',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const Text(
                    'Explore the world, one passport stamp at a time.',
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _name,
                    maxLength: 24,
                    decoration: const InputDecoration(
                      labelText: 'Traveler name',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (v) => (v ?? '').trim().length < 2
                        ? 'Enter at least 2 characters'
                        : null,
                    onFieldSubmitted: (_) => _start(),
                  ),
                  FilledButton.icon(
                    onPressed: _start,
                    icon: const Icon(Icons.flight_takeoff),
                    label: const Text('Start exploring'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
