import 'package:material_ui/material_ui.dart';
import '../models/country.dart';

class Quiz extends StatefulWidget {
  final List<Country> countries;
  const Quiz({super.key, required this.countries});
  @override
  State<Quiz> createState() => _QuizState();
}

class _QuizState extends State<Quiz> {
  late List<Country> _round;
  late List<Country> _options;
  int _index = 0, _score = 0;
  Country? _choice;
  @override
  void initState() {
    super.initState();
    _reset();
  }

  void _reset() {
    _round = (List.of(widget.countries)..shuffle()).take(5).toList();
    _score = 0;
    _index = 0;
    _prepare();
  }

  void _prepare() {
    _choice = null;
    final others = List.of(widget.countries)
      ..remove(_round[_index])
      ..shuffle();
    _options = [_round[_index], ...others.take(3)]..shuffle();
  }

  @override
  Widget build(BuildContext context) {
    final finished = _index == _round.length;
    return Scaffold(
      appBar: AppBar(title: const Text('Flag quiz')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            if (finished) ...[
              const Icon(Icons.emoji_events_outlined, size: 86),
              Text(
                'Score  $_score / ${_round.length}',
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              FilledButton(
                onPressed: () => setState(_reset),
                child: const Text('Play again'),
              ),
            ] else ...[
              Text(
                'Flag ${_index + 1} of ${_round.length}   ·   Score $_score',
              ),
              Image.asset(
                'assets/flags/${_round[_index].code}.png',
                height: 92,
              ),
              for (final c in _options)
                Card(
                  child: ListTile(
                    title: Text(c.name),
                    trailing: _choice == null
                        ? null
                        : c == _round[_index]
                        ? const Icon(Icons.check_circle)
                        : c == _choice
                        ? const Icon(Icons.cancel)
                        : null,
                    onTap: _choice != null
                        ? null
                        : () => setState(() {
                            _choice = c;
                            if (c == _round[_index]) _score++;
                          }),
                  ),
                ),
              if (_choice != null)
                FilledButton(
                  onPressed: () => setState(() {
                    _index++;
                    if (_index < _round.length) _prepare();
                  }),
                  child: Text(
                    _index == _round.length - 1 ? 'See score' : 'Next flag',
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
