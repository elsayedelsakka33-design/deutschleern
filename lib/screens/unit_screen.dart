import 'package:flutter/material.dart';

import '../models/content.dart';
import 'flashcard_screen.dart';
import 'grammar_screen.dart';
import 'practice_screens.dart';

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
        final stem = assetPath.split('/').last.replaceAll('.json', '');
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
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => GrammarScreen(level: unit.level),
                  ),
                ),
                icon: const Icon(Icons.rule),
                label: const Text('Grammatik'),
              ),
              if (unit.reading != null) ...[
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TextPracticeScreen(
                        title: 'Lesen · ${unit.title}',
                        heading: unit.reading!.title,
                        body: unit.reading!.text,
                        questions: unit.reading!.questions,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.menu_book),
                  label: const Text('Lesen'),
                ),
              ],
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () {
                  final src = unit.hoeren ?? unit.reading;
                  if (src == null) return;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TextPracticeScreen(
                        title: 'Hören · ${unit.title}',
                        heading: src.title,
                        body: src.text,
                        speech: src.speech,
                        questions: src.questions,
                        hideBody: true,
                        withAudio: true,
                        audioAsset: 'audio/hoeren_$stem.mp3',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.headphones),
                label: const Text('Hören'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SpeakingScreen(
                      title: 'Sprechen · ${unit.title}',
                      words: unit.words,
                      audioBase: stem,
                    ),
                  ),
                ),
                icon: const Icon(Icons.record_voice_over),
                label: const Text('Sprechen'),
              ),
              if (unit.test.isNotEmpty) ...[
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TestScreen(
                        title: 'Test · ${unit.title}',
                        questions: unit.test,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.quiz),
                  label: const Text('Test'),
                ),
              ],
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
