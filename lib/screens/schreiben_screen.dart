import 'package:flutter/material.dart';

import '../models/content.dart';

const connectors = [
  'Erstens',
  'Zweitens',
  'Beispielsweise',
  'Einerseits',
  'Andererseits',
  'Außerdem',
  'Zusammenfassend',
];

class SchreibenScreen extends StatefulWidget {
  const SchreibenScreen({super.key});

  @override
  State<SchreibenScreen> createState() => _SchreibenScreenState();
}

class _SchreibenScreenState extends State<SchreibenScreen> {
  final _controller = TextEditingController();
  final _checked = <String>{};
  List<ExamPrompt> _prompts = [];
  int _index = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prompts =
        await ExamPrompt.loadAll('assets/data/schreiben_b2.json');
    setState(() {
      _prompts = prompts;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int get _wordCount {
    final t = _controller.text.trim();
    return t.isEmpty ? 0 : t.split(RegExp(r'\s+')).length;
  }

  void _insertConnector(String word) {
    final current = _controller.text.trimRight();
    _controller.text = current.isEmpty ? '$word ' : '$current $word ';
    _controller.selection =
        TextSelection.collapsed(offset: _controller.text.length);
    setState(() {});
  }

  void _changePrompt(int delta) {
    setState(() {
      _index = (_index + delta).clamp(0, _prompts.length - 1).toInt();
      _checked.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final prompt = _prompts[_index];
    final count = _wordCount;
    final inRange = count >= prompt.minWords && count <= prompt.maxWords;
    final errorColor = Theme.of(context).colorScheme.error;

    return Scaffold(
      appBar: AppBar(title: Text('Schreiben B2 · ${prompt.title}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(prompt.task),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: connectors
                .map((c) => ActionChip(
                      label: Text(c),
                      onPressed: () => _insertConnector(c),
                    ))
                .toList(),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            maxLines: 12,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: 'Schreiben Sie hier...',
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Wörter: $count (${prompt.minWords}–${prompt.maxWords})',
            style: TextStyle(color: inRange ? Colors.green : errorColor),
          ),
          const SizedBox(height: 16),
          Text('Checkliste', style: Theme.of(context).textTheme.titleMedium),
          ...prompt.checklist.map(
            (c) => CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(c),
              value: _checked.contains(c),
              onChanged: (v) => setState(() {
                v == true ? _checked.add(c) : _checked.remove(c);
              }),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _index > 0 ? () => _changePrompt(-1) : null,
                  child: const Text('Zurück'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: _index < _prompts.length - 1
                      ? () => _changePrompt(1)
                      : null,
                  child: const Text('Weiter'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
