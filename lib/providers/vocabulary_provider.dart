import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hoshikotoba/models/vocabulary.dart';
import 'package:hoshikotoba/services/vocabulary_service.dart';

class VocabularyNotifier extends AsyncNotifier<List<Vocabulary>> {
  @override
  Future<List<Vocabulary>> build() async {
    final vocabularyService = VocabularyService(
      baseUrl: dotenv.env['BASE_URL']!,
      apiKey: dotenv.env['API_KEY']!,
    );

    final vocabularies = await vocabularyService.fetchVocabularies();

    return vocabularies;
  }
}

final vocabularyProvider =
    AsyncNotifierProvider<VocabularyNotifier, List<Vocabulary>>(() {
      return VocabularyNotifier();
    });
