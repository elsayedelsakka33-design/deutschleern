import 'package:flutter/material.dart';

import '../models/content.dart';
import 'unit_screen.dart';

/// Lists every unit of one level (A1 or A2).
class LevelUnitsScreen extends StatelessWidget {
  final String levelCode;

  const LevelUnitsScreen({super.key, required this.levelCode});

  @override
  Widget build(BuildContext context) {
    final ids = levelUnitIds[levelCode] ?? const <String>[];
    return Scaffold(
      appBar: AppBar(
        title: Text('$levelCode · ${levelTitles[levelCode] ?? ''}'),
      ),
      body: FutureBuilder<List<Unit>>(
        future: Future.wait(
          ids.map((id) => Unit.load(unitAssetPath(levelCode, id))),
        ),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Fehler: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final units = snapshot.data!;
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: units.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final unit = units[i];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(child: Text('${i + 1}')),
                  title: Text(unit.title),
                  subtitle: Text('${unit.words.length} Wörter'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => UnitScreen(
                        assetPath: unitAssetPath(levelCode, ids[i]),
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
