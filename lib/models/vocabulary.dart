class Vocabulary {
  final int id;
  final String word, meaning;
  final String? reading, note;
  final int chapter;
  final bool isTarget;

  Vocabulary({
    required this.id,
    required this.word,
    this.reading,
    required this.meaning,
    required this.chapter,
    required this.isTarget,
    this.note,
  });

  factory Vocabulary.fromJson(Map<String, dynamic> json) {
    return Vocabulary(
      id: json['id'],
      word: json['word'],
      reading: json['reading'],
      meaning: json['meaning'],
      chapter: json['chapter'],
      isTarget: json['is_target'],
      note: json['note'],
    );
  }
}
