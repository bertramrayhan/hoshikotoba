import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hoshikotoba/models/vocabulary.dart';
import 'package:hoshikotoba/services/settings_service.dart';
import 'package:hoshikotoba/services/vocabulary_service.dart';

class VocabularyNotifier extends AsyncNotifier<List<Vocabulary>> {
  final SettingsService settingsService = SettingsService();

  Future<VocabularyService> createVocabularyService() async {
    final baseUrl = await settingsService.getBaseUrl();
    final apiKey = await settingsService.getApiKey();

    return VocabularyService(baseUrl: baseUrl, apiKey: apiKey);
  }

  @override
  Future<List<Vocabulary>> build() async {
    final vocabularyService = await createVocabularyService();

    final vocabularies = await vocabularyService.fetchVocabularies();

    return vocabularies;
  }

  Future<void> addVocabulary(Vocabulary newVocabulary) async {
    final vocabularyService = await createVocabularyService();

    final vocabulary = await vocabularyService.createVocabulary(newVocabulary);

    List<Vocabulary> listVocabularies = state.value ?? [];

    List<Vocabulary> updatedListVocabularies = [...listVocabularies];
    final int firstIndexBiggerChapter = updatedListVocabularies.indexWhere(
      (item) => item.chapter > vocabulary.chapter,
    );

    if (firstIndexBiggerChapter == -1) {
      updatedListVocabularies.add(vocabulary);
    } else {
      updatedListVocabularies.insert(firstIndexBiggerChapter, vocabulary);
    }

    state = AsyncData(updatedListVocabularies);
  }

  Future<void> removeVocabulary(int id) async {
    final vocabularyService = await createVocabularyService();

    await vocabularyService.deleteVocabulary(id);

    List<Vocabulary> listVocabularies = state.value ?? [];

    List<Vocabulary> updatedListVocabularies = [...listVocabularies];
    updatedListVocabularies.removeWhere((item) => item.id == id);

    state = AsyncData(updatedListVocabularies);
  }
}

final vocabularyProvider =
    AsyncNotifierProvider<VocabularyNotifier, List<Vocabulary>>(() {
      return VocabularyNotifier();
    });
