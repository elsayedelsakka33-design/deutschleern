import 'package:flutter/material.dart';

import '../models/content.dart';

const _storiesAsset = 'assets/data/stories.json';

/// Top level of "Geschichten": pick a level first.
class StoriesHomeScreen extends StatelessWidget {
  const StoriesHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const levels = ['A1', 'A2', 'B1', 'B2'];
    return Scaffold(
      appBar: AppBar(title: const Text('Geschichten')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final code in levels)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                title: Text('$code · ${levelTitles[code] ?? ''}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => StoriesLevelScreen(level: code),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The stories of one level.
class StoriesLevelScreen extends StatelessWidget {
  final String level;

  const StoriesLevelScreen({super.key, required this.level});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Geschichten · $level')),
      body: FutureBuilder<List<Story>>(
        future: Story.loadAll(_storiesAsset),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Fehler: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final items =
              snapshot.data!.where((s) => s.level == level).toList();
          if (items.isEmpty) {
            return const Center(child: Text('Bald verfügbar'));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final s in items)
                Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text(s.title),
                    subtitle: Text(
                        '${s.paragraphs.length} Absätze · ${s.questions.length} Fragen'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => StoryScreen(story: s)),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// One story: text, glossary, and comprehension questions.
class StoryScreen extends StatefulWidget {
  final Story story;

  const StoryScreen({super.key, required this.story});

  @override
  State<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends State<StoryScreen> {
  // question index -> chosen option index
  final Map<int, int> _chosen = {};

  @override
  Widget build(BuildContext context) {
    final s = widget.story;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(s.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final p in s.paragraphs)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(p, style: const TextStyle(fontSize: 17, height: 1.6)),
            ),
          ExpansionTile(
            title: const Text('Wörter und Übersetzung'),
            children: [
              for (final g in s.glossary)
                ListTile(
                  dense: true,
                  title: Text(g.de),
                  subtitle: Text(g.ar),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text('Fragen', style: textTheme.titleMedium),
          for (var qi = 0; qi < s.questions.length; qi++)
            _questionCard(qi, s.questions[qi]),
        ],
      ),
    );
  }

  Widget _questionCard(int qi, Question q) {
    final picked = _chosen[qi];
    final answered = picked != null;
    final right = picked == q.answer;
    return Card(
      margin: const EdgeInsets.only(top: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(q.q, style: const TextStyle(fontWeight: FontWeight.w600)),
            for (var oi = 0; oi < q.options.length; oi++)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      alignment: Alignment.centerLeft,
                      backgroundColor: !answered
                          ? null
                          : oi == q.answer
                              ? Colors.green.shade100
                              : oi == picked
                                  ? Colors.red.shade100
                                  : null,
                    ),
                    onPressed: answered
                        ? null
                        : () => setState(() => _chosen[qi] = oi),
                    child: Text(q.options[oi]),
                  ),
                ),
              ),
            if (answered)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  right ? 'Richtig!' : 'Leider falsch.',
                  style: TextStyle(
                    color: right ? Colors.green.shade800 : Colors.red.shade800,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
