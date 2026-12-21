import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hoshikotoba/models/vocabulary.dart';
import 'package:hoshikotoba/services/vocabulary_service.dart';
import 'package:hoshikotoba/widgets/app_screen.dart';
import 'package:hoshikotoba/widgets/vocabulary_list_item.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hoshikotoba/theme/app_colors.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Vocabulary> _listVocabularies = [];
  bool _isLoading = true;
  String _error = '';
  String _query = '';

  @override
  void initState() {
    super.initState();
    loadVocabularies();
  }

  Future<void> loadVocabularies() async {
    final vocabularyService = VocabularyService(
      baseUrl: dotenv.env['BASE_URL']!,
      apiKey: dotenv.env['API_KEY']!,
    );

    try {
      final vocabularies = await vocabularyService.fetchVocabularies();

      if (!mounted) {
        return;
      }

      setState(() {
        _listVocabularies = vocabularies;
        _error = '';
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _error = 'Gagal memuat kosakata: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  List<List<Vocabulary>> groupingListVocabularies(
    List<Vocabulary> listVocabularies,
  ) {
    List<List<Vocabulary>> groupedListVocabularies = [];

    if (listVocabularies.isNotEmpty) {
      List<Vocabulary> groupedVocabularies = [];
      for (var vocabulary in listVocabularies) {
        if (groupedVocabularies.isNotEmpty &&
            groupedVocabularies[0].chapter != vocabulary.chapter) {
          groupedListVocabularies.add(groupedVocabularies);
          groupedVocabularies = [];
        }

        groupedVocabularies.add(vocabulary);
      }

      groupedListVocabularies.add(groupedVocabularies);
    }

    return groupedListVocabularies;
  }

  String get _chapterLabel {
    if (_listVocabularies.isEmpty) return 'Belum ada Bab';
    if (_listVocabularies[0].chapter == _listVocabularies.last.chapter)
      return 'Bab ${_listVocabularies[0].chapter}';

    return 'Bab ${_listVocabularies[0].chapter}-${_listVocabularies.last.chapter}';
  }

  @override
  Widget build(BuildContext context) {
    final List<Vocabulary> filteredVocabularies = _listVocabularies.where((
      vocabulary,
    ) {
      final query = _query.toLowerCase().trim();
      return vocabulary.word.toLowerCase().contains(query) ||
          vocabulary.meaning.toLowerCase().contains(query);
    }).toList();
    final List<List<Vocabulary>> groupedListVocabularies =
        groupingListVocabularies(filteredVocabularies);

    return AppScreen(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Kosakata', style: Theme.of(context).textTheme.headlineMedium),
          SizedBox(height: 6),
          Text(
            '${_listVocabularies.length} kata · $_chapterLabel',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          SizedBox(height: 24),
          TextField(
            decoration: InputDecoration(
              hintText: 'Cari kata',
              hintStyle: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 16,
              ),
              prefixIcon: const Icon(Icons.search, color: AppColors.textMuted),
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: BorderSide(color: AppColors.outline),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: BorderSide(color: AppColors.accent),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: BorderSide(color: AppColors.outline),
              ),
            ),
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            onChanged: (value) {
              setState(() {
                _query = value;
              });
            },
          ),
          SizedBox(height: 24),
          if (_isLoading)
            const Center(child: CircularProgressIndicator())
          else if (_error != '')
            Center(
              child: Text(
                _error,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            )
          else
            Expanded(
              child: ListView.separated(
                itemBuilder: (context, index) {
                  final listChapter = groupedListVocabularies[index];

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 16),
                      Text(
                        'BAB ${listChapter[0].chapter}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textMuted,
                          letterSpacing: 1.2,
                        ),
                      ),
                      SizedBox(height: 12),
                      const Divider(),
                      for (var item in listChapter)
                        VocabularyListItem(
                          word: item.word,
                          meaning: item.meaning,
                          isTarget: item.isTarget,
                        ),
                    ],
                  );
                },
                separatorBuilder: (context, index) {
                  return SizedBox(height: 12);
                },
                itemCount: groupedListVocabularies.length,
              ),
            ),
        ],
      ),
    );
  }
}
