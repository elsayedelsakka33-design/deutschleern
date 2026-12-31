import 'package:flutter/material.dart';

import '../models/content.dart';

/// Full grammar page for one level (A1 or A2), grouped by section.
class GrammarScreen extends StatelessWidget {
  final String level;

  const GrammarScreen({super.key, required this.level});

  String get _assetPath => switch (level) {
        'A2' => 'assets/data/a2_grammar_full.json',
        'B1' => 'assets/data/b1_grammar_full.json',
        'B2' => 'assets/data/b2_grammar_full.json',
        _ => 'assets/data/a1_grammar_full.json',
      };

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text('Grammatik $level')),
      body: FutureBuilder<GrammarDoc>(
        future: GrammarDoc.load(_assetPath),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Fehler: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final doc = snapshot.data!;
          final children = <Widget>[
            Text(doc.noteAr, style: textTheme.bodyMedium),
            const SizedBox(height: 12),
          ];
          for (final section in doc.sections) {
            children.add(Padding(
              padding: const EdgeInsets.only(top: 16, bottom: 8),
              child: Text(section.title, style: textTheme.titleLarge),
            ));
            for (final topic in section.topics) {
              children.add(_TopicCard(topic: topic));
            }
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: children,
          );
        },
      ),
    );
  }
}

class _TopicCard extends StatelessWidget {
  final GrammarTopic topic;

  const _TopicCard({required this.topic});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(topic.title, style: textTheme.titleMedium),
            if (topic.explainAr.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(topic.explainAr),
            ],
            if (topic.table != null) ...[
              const SizedBox(height: 10),
              _GrammarTable(rows: topic.table!),
            ],
            if (topic.examples.isNotEmpty) ...[
              const SizedBox(height: 10),
              for (final e in topic.examples)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text('${e.de}  —  ${e.ar}'),
                ),
            ],
            if (topic.tipAr.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('نصيحة: ${topic.tipAr}',
                  style: textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}

class _GrammarTable extends StatelessWidget {
  final List<List<String>> rows;

  const _GrammarTable({required this.rows});

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) return const SizedBox.shrink();
    // Table needs every row to have the same number of cells.
    final columns =
        rows.map((r) => r.length).reduce((a, b) => a > b ? a : b);
    final bold = const TextStyle(fontWeight: FontWeight.w600);
    return Table(
      border: TableBorder.all(color: Colors.grey.shade300),
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        for (var r = 0; r < rows.length; r++)
          TableRow(
            children: [
              for (var c = 0; c < columns; c++)
                Padding(
                  padding: const EdgeInsets.all(6),
                  child: Text(
                    c < rows[r].length ? rows[r][c] : '',
                    style: r == 0 ? bold : null,
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
