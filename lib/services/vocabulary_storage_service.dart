import 'dart:convert';
import 'dart:io';

import 'package:hoshikotoba/models/vocabulary.dart';
import 'package:hoshikotoba/models/vocabulary_cache.dart';
import 'package:path_provider/path_provider.dart';

class VocabularyStorageService {
  Future<File> _jsonFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/hoshikotoba.json');
  }

  Future<VocabularyCache> saveVocabularies(
    List<Vocabulary> vocabularies,
  ) async {
    final file = await _jsonFile();

    final vocabularyCache = VocabularyCache(
      syncedAt: DateTime.now(),
      vocabularies: vocabularies,
    );
    final content = jsonEncode(vocabularyCache.toJson());
    await file.writeAsString(content);

    return vocabularyCache;
  }

  Future<VocabularyCache?> loadVocabularyCache() async {
    final file = await _jsonFile();

    if (!await file.exists()) {
      return null;
    }

    final content = await file.readAsString();
    final decoded = jsonDecode(content);
    final VocabularyCache vocabularyCache = VocabularyCache.fromJson(decoded);

    return vocabularyCache;
  }
}
