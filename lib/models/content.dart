import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// One level card on the home screen (A1, A2, B1, B2).
class Level {
  final String code;
  final String title;
  final double progress;

  const Level(this.code, this.title, this.progress);
}

/// A single vocabulary word.
class Word {
  final String id;
  final String article;
  final String de;
  final String ar;
  final String example;

  const Word({
    required this.id,
    this.article = '',
    required this.de,
    required this.ar,
    this.example = '',
  });

  factory Word.fromJson(Map<String, dynamic> j) => Word(
        id: j['id'] as String,
        article: (j['article'] ?? '') as String,
        de: j['de'] as String,
        ar: j['ar'] as String,
        example: (j['example'] ?? '') as String,
      );

  /// Word with its article, e.g. "der Name".
  String get display => article.isEmpty ? de : '$article $de';
}

/// A reading text (or a listening script) with its questions.
class UnitText {
  final String title;
  final String text;
  final String speech;
  final List<Question> questions;

  const UnitText({
    required this.title,
    required this.text,
    required this.questions,
    String? speech,
  }) : speech = speech ?? text;
}

List<Question> _parseQuestions(dynamic raw) => raw == null
    ? const <Question>[]
    : (raw as List)
        .map((e) => Question.fromJson(e as Map<String, dynamic>))
        .toList();

/// A unit (for example "Vorstellung") loaded from a JSON asset.
class Unit {
  final String id;
  final String level;
  final String title;
  final List<String> lessons;
  final List<Word> words;
  final UnitText? reading;
  final UnitText? hoeren;
  final List<Question> test;

  const Unit({
    required this.id,
    required this.level,
    required this.title,
    required this.lessons,
    required this.words,
    this.reading,
    this.hoeren,
    this.test = const <Question>[],
  });

  factory Unit.fromJson(Map<String, dynamic> j) {
    final r = j['reading'] as Map<String, dynamic>?;
    final h = j['hoeren'] as Map<String, dynamic>?;
    return Unit(
      id: j['id'] as String,
      level: j['level'] as String,
      title: j['title'] as String,
      lessons: (j['lessons'] as List).cast<String>(),
      words: (j['words'] as List)
          .map((e) => Word.fromJson(e as Map<String, dynamic>))
          .toList(),
      reading: r == null
          ? null
          : UnitText(
              title: r['title'] as String,
              text: r['text'] as String,
              questions: _parseQuestions(r['questions']),
            ),
      hoeren: h == null
          ? null
          : UnitText(
              title: h['title'] as String,
              text: (h['segments'] as List).map((e) {
                final m = e as Map<String, dynamic>;
                return '${m['s']}: ${m['t']}';
              }).join('\n\n'),
              speech: (h['segments'] as List)
                  .map((e) => (e as Map<String, dynamic>)['t'] as String)
                  .join(' '),
              questions: _parseQuestions(h['questions']),
            ),
      test: _parseQuestions(j['test']),
    );
  }

  static Future<Unit> load(String assetPath) async {
    final raw = await rootBundle.loadString(assetPath);
    return Unit.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }
}

/// A Goethe B2 Schreiben task.
class ExamPrompt {
  final String id;
  final String title;
  final String task;
  final int minWords;
  final int maxWords;
  final List<String> checklist;

  const ExamPrompt({
    required this.id,
    required this.title,
    required this.task,
    required this.minWords,
    required this.maxWords,
    required this.checklist,
  });

  factory ExamPrompt.fromJson(Map<String, dynamic> j) => ExamPrompt(
        id: j['id'] as String,
        title: j['title'] as String,
        task: j['task'] as String,
        minWords: j['minWords'] as int,
        maxWords: j['maxWords'] as int,
        checklist: (j['checklist'] as List).cast<String>(),
      );

  static Future<List<ExamPrompt>> loadAll(String assetPath) async {
    final raw = await rootBundle.loadString(assetPath);
    final j = jsonDecode(raw) as Map<String, dynamic>;
    return (j['prompts'] as List)
        .map((e) => ExamPrompt.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

/// Which units belong to each level. Files are named `<level>_<id>.json`.
const levelUnitIds = <String, List<String>>{
  'A1': [
    'vorstellung', 'familie', 'zahlen_zeit', 'einkaufen', 'wohnung', 'beruf',
    'freizeit', 'farben_wetter', 'essen_restaurant', 'tagesablauf',
    'koerper_gesundheit', 'unterwegs',
  ],
  'A2': [
    'alltag', 'familie_beziehungen', 'schule_ausbildung', 'arbeit_beruf',
    'beim_arzt', 'wohnen_stadt', 'orientierung_verkehr', 'einkaufen_kleidung',
    'essen_mengen', 'wetter_natur', 'medien_technologie', 'feste_traditionen',
    'behoerden_dokumente', 'urlaub_erlebnisse', 'meinungen_zukunft',
  ],
  'B1': [
    'lebenslauf_ziele',
    'arbeitswelt',
    'gesundheit_sport',
    'umwelt_klima',
    'gesellschaft',
    'bildung',
    'konsum_werbung',
    'reisen_kultur',
    'technik_zukunft',
    'geld_finanzen',
    'mobilitaet',
    'beziehungen',
    'nachrichten',
    'natur_tiere',
    'bewerbung',
  ],
  'B2': [
    'arbeit_wandel',
    'energie_nachhaltigkeit',
    'politik_demokratie',
    'psyche_stress',
    'wissenschaft',
    'kunst_kultur',
    'digital_datenschutz',
    'migration',
    'studium',
    'wohnen_stadt_land',
    'tourismus',
    'ehrenamt',
    'sprache',
    'generationen',
    'identitaet',
  ],
};

const levelTitles = <String, String>{
  'A1': 'Anfänger',
  'A2': 'Grundlagen',
  'B1': 'Selbständig',
  'B2': 'Fortgeschritten',
};

/// Asset path of one unit, e.g. assets/data/a2_alltag.json.
String unitAssetPath(String level, String id) =>
    'assets/data/${level.toLowerCase()}_$id.json';

/// A multiple-choice question (used by stories and readings).
class Question {
  final String q;
  final List<String> options;
  final int answer;

  const Question({required this.q, required this.options, required this.answer});

  factory Question.fromJson(Map<String, dynamic> j) => Question(
        q: j['q'] as String,
        options: (j['options'] as List).cast<String>(),
        answer: j['answer'] as int,
      );
}

/// One word of a story's glossary.
class GlossaryItem {
  final String de;
  final String ar;

  const GlossaryItem({required this.de, required this.ar});

  factory GlossaryItem.fromJson(Map<String, dynamic> j) => GlossaryItem(
        de: j['de'] as String,
        ar: j['ar'] as String,
      );
}

/// A short graded story (A1, A2, ...).
class Story {
  final String id;
  final String level;
  final String title;
  final List<String> paragraphs;
  final List<GlossaryItem> glossary;
  final List<Question> questions;

  const Story({
    required this.id,
    required this.level,
    required this.title,
    required this.paragraphs,
    required this.glossary,
    required this.questions,
  });

  factory Story.fromJson(Map<String, dynamic> j) => Story(
        id: j['id'] as String,
        level: j['level'] as String,
        title: j['title'] as String,
        paragraphs: (j['paragraphs'] as List).cast<String>(),
        glossary: (j['glossary'] as List)
            .map((e) => GlossaryItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        questions: (j['questions'] as List)
            .map((e) => Question.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  static Future<List<Story>> loadAll(String assetPath) async {
    final raw = await rootBundle.loadString(assetPath);
    final j = jsonDecode(raw) as Map<String, dynamic>;
    return (j['stories'] as List)
        .map((e) => Story.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

/// One grammar topic (title, Arabic explanation, optional table and examples).
class GrammarTopic {
  final String title;
  final String explainAr;
  final List<List<String>>? table;
  final List<({String de, String ar})> examples;
  final String tipAr;

  const GrammarTopic({
    required this.title,
    required this.explainAr,
    required this.table,
    required this.examples,
    required this.tipAr,
  });

  factory GrammarTopic.fromJson(Map<String, dynamic> j) {
    final rawTable = j['table'];
    final table = rawTable == null
        ? null
        : (rawTable as List)
            .map((row) => (row as List).map((c) => c.toString()).toList())
            .toList();
    final rawExamples = (j['examples'] ?? []) as List;
    return GrammarTopic(
      title: (j['title'] ?? '') as String,
      explainAr: (j['explain_ar'] ?? '') as String,
      table: table,
      examples: rawExamples.map((e) {
        final m = e as Map<String, dynamic>;
        return (de: m['de'] as String, ar: (m['ar'] ?? '') as String);
      }).toList(),
      tipAr: (j['tip_ar'] ?? '') as String,
    );
  }
}

/// A group of grammar topics, for example "Die Zeiten".
class GrammarSection {
  final String title;
  final List<GrammarTopic> topics;

  const GrammarSection({required this.title, required this.topics});

  factory GrammarSection.fromJson(Map<String, dynamic> j) => GrammarSection(
        title: j['title'] as String,
        topics: (j['topics'] as List)
            .map((e) => GrammarTopic.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

/// Full grammar page for one level.
class GrammarDoc {
  final String level;
  final String noteAr;
  final List<GrammarSection> sections;

  const GrammarDoc({
    required this.level,
    required this.noteAr,
    required this.sections,
  });

  factory GrammarDoc.fromJson(Map<String, dynamic> j) => GrammarDoc(
        level: (j['level'] ?? '') as String,
        noteAr: (j['note_ar'] ?? '') as String,
        sections: (j['sections'] as List)
            .map((e) => GrammarSection.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  static Future<GrammarDoc> load(String assetPath) async {
    final raw = await rootBundle.loadString(assetPath);
    return GrammarDoc.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }
}
