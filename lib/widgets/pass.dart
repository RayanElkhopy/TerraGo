import 'package:material_ui/material_ui.dart';
import '../app.dart' show pine, gold;
import '../state.dart';

class Passport extends StatelessWidget {
  final Traveler user;
  final int total;
  const Passport({super.key, required this.user, required this.total});
  @override
  Widget build(BuildContext context) {
    final count = user.stamps.length;
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset('assets/horizon.png', fit: BoxFit.cover),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [pine, pine.withValues(alpha: 0.45)],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.public, color: gold),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'TERRAGO   /   PASSPORT',
                        style: TextStyle(
                          color: gold,
                          letterSpacing: 1.5,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  user.name,
                  style: Theme.of(
                    context,
                  ).textTheme.headlineMedium?.copyWith(color: Colors.white),
                ),
                Text(
                  '$count of $total stamps collected',
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: total == 0 ? 0 : count / total,
                  color: gold,
                  backgroundColor: Colors.white24,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
