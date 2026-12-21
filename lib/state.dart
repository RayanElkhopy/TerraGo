import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/atlas.dart';

final atlasProvider = Provider((ref) {
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );
  ref.onDispose(() => dio.close(force: true));
  return Atlas(dio);
});
final countriesProvider = FutureProvider(
  (ref) => ref.watch(atlasProvider).read(),
);
final populationProvider = FutureProvider(
  (ref) => ref.watch(atlasProvider).population(),
);
final storage = Provider<SharedPreferences>(
  (ref) => throw StateError('Missing local storage'),
);
final profile = NotifierProvider<Profile, Traveler>(Profile.new);

class Traveler {
  final String name;
  final bool dark;
  final Set<String> stamps, saved;
  Traveler(SharedPreferences prefs)
    : name = prefs.getString('name') ?? '',
      dark = prefs.getBool('dark') ?? false,
      stamps = (prefs.getStringList('stamps') ?? []).toSet(),
      saved = (prefs.getStringList('saved') ?? []).toSet();
}

class Profile extends Notifier<Traveler> {
  SharedPreferences get prefs => ref.read(storage);
  @override
  Traveler build() => Traveler(ref.watch(storage));
  Future<void> rename(String name) async {
    await prefs.setString('name', name.trim());
    state = Traveler(prefs);
  }

  void theme(bool dark) {
    prefs.setBool('dark', dark);
    state = Traveler(prefs);
  }

  void toggle(String code, {bool stamp = false}) {
    final values = {...(stamp ? state.stamps : state.saved)};
    if (!values.add(code)) values.remove(code);
    prefs.setStringList(stamp ? 'stamps' : 'saved', values.toList());
    state = Traveler(prefs);
  }
}
