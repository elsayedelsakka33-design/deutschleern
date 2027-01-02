import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../models/content.dart';
import '../services/speaker.dart';

/// Reading (Lesen) or listening script (Hören) with its questions.
/// When [hideBody] is true the text stays hidden until "Text zeigen" is pressed.
class TextPracticeScreen extends StatefulWidget {
  final String title;
  final String heading;
  final String body;
  final bool hideBody;
  final List<Question> questions;
  final String? speech;
  final bool withAudio;
  final String? audioAsset;

  const TextPracticeScreen({
    super.key,
    required this.title,
    required this.heading,
    required this.body,
    required this.questions,
    this.hideBody = false,
    this.speech,
    this.withAudio = false,
    this.audioAsset,
  });

  @override
  State<TextPracticeScreen> createState() => _TextPracticeScreenState();
}

class _TextPracticeScreenState extends State<TextPracticeScreen> {
  late bool _show = !widget.hideBody;
  late final List<int?> _picked =
      List<int?>.filled(widget.questions.length, null);

  @override
  void dispose() {
    stopSpeaking();
    super.dispose();
  }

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
                  if (widget.withAudio) ...[
                    FilledButton.icon(
                      onPressed: () => playAudio(
                          widget.audioAsset, widget.speech ?? widget.body),
                      icon: const Icon(Icons.volume_up),
                      label: const Text('Anhören'),
                    ),
                    const SizedBox(height: 8),
                  ],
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

/// Listen-and-repeat practice. The student speaks the sentence and the phone's
/// speech recognition checks which words were said.
class SpeakingScreen extends StatefulWidget {
  final String title;
  final List<Word> words;
  final String audioBase;

  const SpeakingScreen({
    super.key,
    required this.title,
    required this.words,
    required this.audioBase,
  });

  @override
  State<SpeakingScreen> createState() => _SpeakingScreenState();
}

String _normalize(String s) =>
    s.toLowerCase().replaceAll(RegExp(r'[^a-zäöüß0-9 ]'), ' ');

double _matchScore(String target, String heard) {
  final t = _normalize(target).split(' ').where((e) => e.isNotEmpty).toList();
  final h =
      _normalize(heard).split(' ').where((e) => e.isNotEmpty).toSet();
  if (t.isEmpty) return 0;
  return t.where(h.contains).length / t.length;
}

class _SpeakingScreenState extends State<SpeakingScreen> {
  late final List<Word> _items = () {
    final seen = <String>{};
    return widget.words
        .where((w) => w.example.isNotEmpty && seen.add(w.example))
        .toList();
  }();
  int _index = 0;
  final Set<String> _done = <String>{};
  final stt.SpeechToText _stt = stt.SpeechToText();
  bool _sttReady = false;
  bool _listening = false;
  String _heard = '';

  @override
  void initState() {
    super.initState();
    _initSpeech();
  }

  Future<void> _initSpeech() async {
    try {
      final ok = await _stt.initialize();
      if (mounted) setState(() => _sttReady = ok);
    } catch (_) {
      if (mounted) setState(() => _sttReady = false);
    }
  }

  @override
  void dispose() {
    _stt.stop();
    stopSpeaking();
    super.dispose();
  }

  void _next() {
    setState(() {
      _index = (_index + 1) % _items.length;
      _heard = '';
    });
    stopSpeaking();
  }

  Future<void> _toggleListen() async {
    if (_listening) {
      await _stt.stop();
      setState(() => _listening = false);
      return;
    }
    if (!_sttReady) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('التعرف على الكلام مش متاح على الجهاز ده.'),
      ));
      return;
    }
    setState(() {
      _listening = true;
      _heard = '';
    });
    await _stt.listen(
      localeId: 'de_DE',
      onResult: (r) {
        setState(() {
          _heard = r.recognizedWords;
          if (r.finalResult) _listening = false;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    if (_items.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: const Center(child: Text('Keine Sätze in dieser Einheit.')),
      );
    }
    final w = _items[_index];
    final finished = _done.length == _items.length;
    final score = _matchScore(w.example, _heard);
    final good = score >= 0.8;
    final pct = (score * 100).round();
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Satz ${_index + 1} von ${_items.length} · ${_done.length} geschafft',
            style: textTheme.labelLarge,
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(w.example, style: textTheme.headlineSmall),
                  const SizedBox(height: 10),
                  Text('${w.display} — ${w.ar}', style: textTheme.bodyMedium),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: () => playAudio(
                'audio/ex_${widget.audioBase}_${_index}.mp3', w.example),
            icon: const Icon(Icons.volume_up),
            label: const Text('Vorsprechen'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _toggleListen,
            icon: Icon(_listening ? Icons.stop : Icons.mic),
            label: Text(_listening ? 'Stopp' : 'Nachsprechen'),
          ),
          if (_heard.isNotEmpty) ...[
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Du hast gesagt:', style: textTheme.labelLarge),
                    const SizedBox(height: 4),
                    Text(_heard, style: textTheme.bodyLarge),
                    const SizedBox(height: 8),
                    Text(
                      good
                          ? 'ممتاز! $pct% من الكلمات صح'
                          : 'قريب. $pct% من الكلمات صح، حاول تاني',
                      style: TextStyle(
                        color: good ? Colors.green.shade700 : Colors.orange.shade800,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _next,
                  child: const Text('Weiter'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {
                    setState(() => _done.add(w.example));
                    _next();
                  },
                  icon: const Icon(Icons.check),
                  label: const Text('Gut gesprochen'),
                ),
              ),
            ],
          ),
          if (finished) ...[
            const SizedBox(height: 20),
            Text('Sehr gut! Alle Sätze sind geschafft.',
                style: textTheme.titleMedium),
          ],
        ],
      ),
    );
  }
}
