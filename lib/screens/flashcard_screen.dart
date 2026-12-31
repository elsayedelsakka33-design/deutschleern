import 'package:flutter/material.dart';

import '../models/content.dart';
import '../services/progress_store.dart';
import '../services/srs.dart';

class FlashcardScreen extends StatefulWidget {
  final String title;
  final List<Word> words;

  const FlashcardScreen({super.key, required this.title, required this.words});

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen> {
  Map<String, SrsItem> _items = {};
  List<Word> _queue = [];
  bool _loading = true;
  bool _revealed = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    _items = await ProgressStore.loadAll();
    // New words and words that are due today.
    _queue = widget.words
        .where((w) => _items[w.id] == null || Srs.isDue(_items[w.id]!))
        .toList();
    setState(() => _loading = false);
  }

  Future<void> _answer(bool knewIt) async {
    final word = _queue.first;
    final current = _items[word.id] ?? SrsItem();
    _items[word.id] = Srs.review(current, knewIt);
    await ProgressStore.saveAll(_items);

    setState(() {
      _queue.removeAt(0);
      // Words not known come back again in this session.
      if (!knewIt) _queue.add(word);
      _revealed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _queue.isEmpty
              ? Center(
                  child: Text('Für heute fertig.', style: textTheme.titleLarge),
                )
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text('Noch ${_queue.length} Karten',
                          style: textTheme.labelLarge),
                      const SizedBox(height: 12),
                      Expanded(
                        child: Card(
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(_queue.first.display,
                                      style: textTheme.headlineMedium,
                                      textAlign: TextAlign.center),
                                  const SizedBox(height: 16),
                                  if (_revealed) ...[
                                    Text(_queue.first.ar,
                                        style: textTheme.titleLarge,
                                        textAlign: TextAlign.center),
                                    if (_queue.first.example.isNotEmpty) ...[
                                      const SizedBox(height: 12),
                                      Text(_queue.first.example,
                                          style: textTheme.bodyLarge,
                                          textAlign: TextAlign.center),
                                    ],
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (!_revealed)
                        FilledButton(
                          onPressed: () => setState(() => _revealed = true),
                          child: const Text('Anzeigen'),
                        )
                      else
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => _answer(false),
                                child: const Text('Nochmal'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: FilledButton(
                                onPressed: () => _answer(true),
                                child: const Text('Gewusst'),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
    );
  }
}
