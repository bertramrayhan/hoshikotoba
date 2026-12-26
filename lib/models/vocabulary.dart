class Vocabulary {
  final int? id;
  final String word, meaning;
  final String? kanji, reading, note;
  final int chapter;
  final bool isTarget;

  Vocabulary({
    this.id,
    this.kanji,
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
      kanji: json['kanji'],
      word: json['word'],
      reading: json['reading'],
      meaning: json['meaning'],
      chapter: json['chapter'],
      isTarget: json['is_target'],
      note: json['note'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'kanji': kanji,
      'word': word,
      'reading': reading,
      'meaning': meaning,
      'chapter': chapter,
      'is_target': isTarget,
      'note': note
    };
  }
}
