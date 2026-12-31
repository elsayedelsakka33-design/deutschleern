import 'package:flutter/material.dart';

import '../models/content.dart';
import 'flashcard_screen.dart';

class UnitScreen extends StatelessWidget {
  final String assetPath;

  const UnitScreen({super.key, required this.assetPath});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Unit>(
      future: Unit.load(assetPath),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(child: Text('Fehler: ${snapshot.error}')),
          );
        }
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final unit = snapshot.data!;
        return Scaffold(
          appBar: AppBar(title: Text('${unit.level} · ${unit.title}')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              FilledButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FlashcardScreen(
                      title: unit.title,
                      words: unit.words,
                    ),
                  ),
                ),
                icon: const Icon(Icons.style),
                label: Text('Karteikarten (${unit.words.length} Wörter)'),
              ),
              const SizedBox(height: 16),
              Text('Lektionen', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              ...unit.lessons.asMap().entries.map(
                    (e) => Card(
                      child: ListTile(
                        leading: CircleAvatar(child: Text('${e.key + 1}')),
                        title: Text(e.value),
                      ),
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }
}
