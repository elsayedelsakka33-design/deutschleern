import 'package:flutter/material.dart';

import '../services/settings.dart';
import '../models/content.dart';
import '../widgets/level_card.dart';
import 'grammar_screen.dart';
import 'level_units_screen.dart';
import 'schreiben_screen.dart';
import 'stories_screen.dart';

const levels = [
  Level('A1', 'Anfänger', 1.0),
  Level('A2', 'Grundlagen', 0.45),
  Level('B1', 'Selbständig', 0.10),
  Level('B2', 'Fortgeschritten', 0.0),
];

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openLevel(BuildContext context, Level level) {
    if (levelUnitIds.containsKey(level.code)) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => LevelUnitsScreen(levelCode: level.code),
        ),
      );
    } else {
      _comingSoon(context);
    }
  }

  void _comingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Bald verfügbar')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dein Lernweg'),
        actions: [
          ValueListenableBuilder<ThemeMode>(
            valueListenable: themeModeNotifier,
            builder: (context, mode, _) => IconButton(
              tooltip: mode == ThemeMode.dark ? 'الوضع الفاتح' : 'الوضع الداكن',
              icon: Icon(mode == ThemeMode.dark
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded),
              onPressed: toggleThemeMode,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.3,
            children: levels
                .map((l) => LevelCard(
                      level: l,
                      onTap: () => _openLevel(context, l),
                    ))
                .toList(),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 2.9,
            children: [
            OutlinedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const GrammarScreen(level: 'A1'),
                ),
              ),
              icon: const Icon(Icons.school_outlined),
              label: const Text('Grammatik A1'),
            ),
            OutlinedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const GrammarScreen(level: 'A2'),
                ),
              ),
              icon: const Icon(Icons.school_outlined),
              label: const Text('Grammatik A2'),
            ),
            OutlinedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const GrammarScreen(level: 'B1'),
                ),
              ),
              icon: const Icon(Icons.school_outlined),
              label: const Text('Grammatik B1'),
            ),
            OutlinedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const GrammarScreen(level: 'B2'),
                ),
              ),
              icon: const Icon(Icons.school_outlined),
              label: const Text('Grammatik B2'),
            ),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.auto_stories),
              title: const Text('Geschichten'),
              subtitle: const Text('Kurze Texte nach Level, mit Fragen'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const StoriesHomeScreen()),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _GoetheCard(
            onSchreiben: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SchreibenScreen()),
            ),
            onOther: () => _comingSoon(context),
            onB2Units: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const LevelUnitsScreen(levelCode: 'B2'),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        onDestinationSelected: (index) {
          if (index == 1) {
            _pickWordsLevel(context);
          } else if (index == 2) {
            _comingSoon(context);
          }
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Start'),
          NavigationDestination(icon: Icon(Icons.style), label: 'Wörter'),
          NavigationDestination(
              icon: Icon(Icons.bar_chart), label: 'Fortschritt'),
        ],
      ),
    );
  }

  /// "Wörter" tab: choose a level, then its unit list (Karteikarten live there).
  void _pickWordsLevel(BuildContext context) {
    final available =
        levels.where((l) => levelUnitIds.containsKey(l.code)).toList();
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Wähle ein Level für die Wörter',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            for (final l in available)
              ListTile(
                leading: const Icon(Icons.style),
                title: Text('${l.code} · ${l.title}'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LevelUnitsScreen(levelCode: l.code),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _GoetheCard extends StatelessWidget {
  final VoidCallback onSchreiben;
  final VoidCallback onOther;
  final VoidCallback onB2Units;

  const _GoetheCard({
    required this.onSchreiben,
    required this.onOther,
    required this.onB2Units,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Goethe-Zertifikat B2',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 2.9,
              children: [
                OutlinedButton.icon(
                  onPressed: onB2Units,
                  icon: const Icon(Icons.menu_book),
                  label: const Text('Lesen'),
                ),
                OutlinedButton.icon(
                  onPressed: onB2Units,
                  icon: const Icon(Icons.headphones),
                  label: const Text('Hören'),
                ),
                OutlinedButton.icon(
                  onPressed: onSchreiben,
                  icon: const Icon(Icons.edit),
                  label: const Text('Schreiben'),
                ),
                OutlinedButton.icon(
                  onPressed: onOther,
                  icon: const Icon(Icons.mic),
                  label: const Text('Sprechen'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
