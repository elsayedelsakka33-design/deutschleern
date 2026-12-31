import 'package:flutter/material.dart';

import '../models/content.dart';

/// Reading (Lesen) or listening script (Hören) with its questions.
/// When [hideBody] is true the text stays hidden until "Text zeigen" is pressed.
class TextPracticeScreen extends StatefulWidget {
  final String title;
  final String heading;
  final String body;
  final bool hideBody;
  final List<Question> questions;

  const TextPracticeScreen({
    super.key,
    required this.title,
    required this.heading,
    required this.body,
    required this.questions,
    this.hideBody = false,
  });

  @override
  State<TextPracticeScreen> createState() => _TextPracticeScreenState();
}

class _TextPracticeScreenState extends State<TextPracticeScreen> {
  late bool _show = !widget.hideBody;
  late final List<int?> _picked =
      List<int?>.filled(widget.questions.length, null);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.heading, style: textTheme.titleMedium),
                  const SizedBox(height: 8),
                  if (_show)
                    Text(widget.body, style: textTheme.bodyLarge)
                  else
                    FilledButton.icon(
                      onPressed: () => setState(() => _show = true),
                      icon: const Icon(Icons.visibility),
                      label: const Text('Text zeigen'),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < widget.questions.length; i++) _questionCard(i),
        ],
      ),
    );
  }

  Widget _questionCard(int i) {
    final q = widget.questions[i];
    final picked = _picked[i];
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(q.q, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            for (var o = 0; o < q.options.length; o++)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: OutlinedButton(
                  onPressed: picked != null
                      ? null
                      : () => setState(() => _picked[i] = o),
                  style: picked == null
                      ? null
                      : OutlinedButton.styleFrom(
                          side: BorderSide(
                            color: o == q.answer
                                ? Colors.green
                                : (o == picked
                                    ? Colors.red
                                    : Colors.grey.shade300),
                            width: 2,
                          ),
                        ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(q.options[o]),
                  ),
                ),
              ),
            if (picked != null)
              Text(
                picked == q.answer
                    ? 'Richtig!'
                    : 'Leider falsch. Die richtige Antwort ist markiert.',
                style: TextStyle(
                  color: picked == q.answer
                      ? Colors.green.shade700
                      : Colors.red.shade700,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Multiple-choice test: one question at a time, then the score.
class TestScreen extends StatefulWidget {
  final String title;
  final List<Question> questions;

  const TestScreen({super.key, required this.title, required this.questions});

  @override
  State<TestScreen> createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> {
  int _index = 0;
  int _score = 0;
  int? _picked;

  void _pick(int o) {
    setState(() {
      _picked = o;
      if (o == widget.questions[_index].answer) _score++;
    });
  }

  void _next() {
    setState(() {
      _index++;
      _picked = null;
    });
  }

  void _restart() {
    setState(() {
      _index = 0;
      _score = 0;
      _picked = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    if (widget.questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: const Center(child: Text('Keine Fragen in dieser Einheit.')),
      );
    }
    if (_index >= widget.questions.length) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$_score von ${widget.questions.length} richtig',
                  style: textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _restart,
                  child: const Text('Nochmal'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final q = widget.questions[_index];
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Frage ${_index + 1} von ${widget.questions.length}',
              style: textTheme.labelLarge),
          const SizedBox(height: 8),
          Text(q.q, style: textTheme.titleMedium),
          const SizedBox(height: 12),
          for (var o = 0; o < q.options.length; o++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OutlinedButton(
                onPressed: _picked != null ? null : () => _pick(o),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(q.options[o]),
                ),
              ),
            ),
          if (_picked != null) ...[
            const SizedBox(height: 8),
            Text(_picked == q.answer ? 'Richtig!' : 'Leider falsch.'),
            const SizedBox(height: 12),
            FilledButton(onPressed: _next, child: const Text('Weiter')),
          ],
        ],
      ),
    );
  }
}
