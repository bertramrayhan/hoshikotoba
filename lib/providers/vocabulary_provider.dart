import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hoshikotoba/models/vocabulary.dart';
import 'package:hoshikotoba/models/vocabulary_cache.dart';
import 'package:hoshikotoba/services/settings_service.dart';
import 'package:hoshikotoba/services/vocabulary_service.dart';
import 'package:hoshikotoba/services/vocabulary_storage_service.dart';

class VocabularyNotifier extends AsyncNotifier<VocabularyCache> {
  final SettingsService settingsService = SettingsService();
  final vocabularyStorageService = VocabularyStorageService();

  Future<VocabularyService> createVocabularyService() async {
    final baseUrl = await settingsService.getBaseUrl();
    final apiKey = await settingsService.getApiKey();

    return VocabularyService(baseUrl: baseUrl, apiKey: apiKey);
  }

  @override
  Future<VocabularyCache> build() async {
    VocabularyCache? vocabulariesCache = await vocabularyStorageService
        .loadVocabularyCache();

    if (vocabulariesCache == null) {
      vocabulariesCache = await syncVocabularies();
    }

    return vocabulariesCache;
  }

  Future<VocabularyCache> syncVocabularies() async {
    final vocabularyService = await createVocabularyService();

    final vocabularies = await vocabularyService.fetchVocabularies();

    final vocabularyCache = await vocabularyStorageService.saveVocabularies(
      vocabularies,
    );

    state = AsyncData(vocabularyCache);

    return vocabularyCache;
  }

  Future<void> addVocabulary(Vocabulary newVocabulary) async {
    final vocabularyService = await createVocabularyService();

    final vocabulary = await vocabularyService.createVocabulary(newVocabulary);

    VocabularyCache? vocabularyCache = state.value;

    if (vocabularyCache == null) return;

    List<Vocabulary> listVocabularies = vocabularyCache.vocabularies;

    List<Vocabulary> updatedListVocabularies = [...listVocabularies];
    final int firstIndexBiggerChapter = updatedListVocabularies.indexWhere(
      (item) => item.chapter > vocabulary.chapter,
    );

    if (firstIndexBiggerChapter == -1) {
      updatedListVocabularies.add(vocabulary);
    } else {
      updatedListVocabularies.insert(firstIndexBiggerChapter, vocabulary);
    }

    VocabularyCache newVocabularyCache = await vocabularyStorageService
        .saveVocabularies(updatedListVocabularies);

    state = AsyncData(newVocabularyCache);
  }

  Future<void> removeVocabulary(int id) async {
    final vocabularyService = await createVocabularyService();

    await vocabularyService.deleteVocabulary(id);

    VocabularyCache? vocabularyCache = state.value;

    if (vocabularyCache == null) return;

    List<Vocabulary> listVocabularies = vocabularyCache.vocabularies;

    List<Vocabulary> updatedListVocabularies = [...listVocabularies];
    updatedListVocabularies.removeWhere((item) => item.id == id);

    VocabularyCache newVocabularyCache = await vocabularyStorageService
        .saveVocabularies(updatedListVocabularies);

    state = AsyncData(newVocabularyCache);
  }
}

final vocabularyProvider =
    AsyncNotifierProvider<VocabularyNotifier, VocabularyCache>(() {
      return VocabularyNotifier();
    });
