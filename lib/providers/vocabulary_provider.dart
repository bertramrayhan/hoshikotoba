import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hoshikotoba/models/vocabulary.dart';
import 'package:hoshikotoba/services/vocabulary_service.dart';

class VocabularyNotifier extends AsyncNotifier<List<Vocabulary>> {
  VocabularyService get vocabularyService {
    return VocabularyService(
      baseUrl: dotenv.env['BASE_URL']!,
      apiKey: dotenv.env['API_KEY']!,
    );
  }

  @override
  Future<List<Vocabulary>> build() async {
    final vocabularies = await vocabularyService.fetchVocabularies();

    return vocabularies;
  }

  Future<void> addVocabulary(Vocabulary newVocabulary) async {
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
