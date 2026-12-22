import 'package:hoshikotoba/models/vocabulary.dart';

class VocabularyCache {
  final DateTime syncedAt;
  final List<Vocabulary> vocabularies;

  VocabularyCache({required this.syncedAt, required this.vocabularies});

  factory VocabularyCache.fromJson(Map<String, dynamic> json) {
    return VocabularyCache(
      syncedAt: DateTime.parse(json['synced_at']),
      vocabularies: (json['words'] as List<dynamic>)
          .map((item) => Vocabulary.fromJson(item))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'synced_at': syncedAt.toIso8601String(),
      'words': vocabularies.map((item) => item.toJson()).toList(),
    };
  }
}
