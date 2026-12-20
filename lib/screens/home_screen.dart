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
  List<List<Vocabulary>> _groupedListVocabularies = [];
  int _totalVocabularies = 0;
  bool _isLoading = true;
  String _error = '';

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
        _isLoading = false;
        _groupedListVocabularies = vocabularies;
        _error = '';
        _totalVocabularies = vocabularies.fold(
          0,
          (total, chapter) => total + chapter.length,
        );
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isLoading = false;
        _error = 'Gagal memuat kosakata: $e';
      });
    }
  }

  String get _chapterLabel {
    final chapterCount = _groupedListVocabularies.length;

    if (chapterCount == 0) return 'Belum ada Bab';
    if (chapterCount == 1) return 'Bab 1';

    return 'Bab 1-$chapterCount';
  }

  @override
  Widget build(BuildContext context) {
    return AppScreen(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Kosakata', style: Theme.of(context).textTheme.headlineMedium),
          SizedBox(height: 6),
          Text(
            '$_totalVocabularies kata · $_chapterLabel',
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
                  final listChapter = _groupedListVocabularies[index];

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

                  return SizedBox(height: 12,);
                },
                itemCount: _groupedListVocabularies.length,
              ),
            ),
        ],
      ),
    );
  }
}
