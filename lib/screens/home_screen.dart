import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hoshikotoba/models/vocabulary.dart';
import 'package:hoshikotoba/models/vocabulary_cache.dart';
import 'package:hoshikotoba/providers/vocabulary_provider.dart';
import 'package:hoshikotoba/widgets/app_screen.dart';
import 'package:hoshikotoba/widgets/app_snackbar.dart';
import 'package:hoshikotoba/widgets/vocabulary_list_item.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hoshikotoba/theme/app_colors.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String _query = '';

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

  String _chapterLabel(List<Vocabulary> listVocabularies) {
    if (listVocabularies.isEmpty) return 'Belum ada Bab';
    if (listVocabularies[0].chapter == listVocabularies.last.chapter) {
      return 'Bab ${listVocabularies[0].chapter}';
    }

    return 'Bab ${listVocabularies[0].chapter}-${listVocabularies.last.chapter}';
  }

  Future<void> handleDeleteVocabulary(Vocabulary vocabulary) async {
    try {
      bool? confirmDelete = await confirmDeleteVocabulary(
        context,
        'Hapus kosakata?',
        'Kosakata ${vocabulary.word}: ${vocabulary.meaning} akan dihapus permanen',
      );

      if (confirmDelete == true) {
        await ref
            .read(vocabularyProvider.notifier)
            .removeVocabulary(vocabulary.id!);
        if (mounted) {
          showAppSnackBar(context, 'Kosakata berhasil dihapus', true);
        }
      }
    } catch (e) {
      if (mounted) {
        showAppSnackBar(context, 'Terjadi kesalahan: $e', false);
      }
    }
  }

  Future<bool?> confirmDeleteVocabulary(
    BuildContext context,
    String title,
    String content,
  ) {
    return showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: Text(content),
          actions: [
            TextButton(
              style: TextButton.styleFrom(foregroundColor: AppColors.textMuted),
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Batal'),
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.targetPink,
                textStyle: TextStyle(fontWeight: FontWeight.w600),
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<VocabularyCache> vocabularyCacheAsync = ref.watch(
      vocabularyProvider,
    );

    final VocabularyCache? vocabularyCache = vocabularyCacheAsync.value;

    List<Vocabulary> listVocabularies;
    if (vocabularyCache != null) {
      listVocabularies = vocabularyCache.vocabularies;
    } else {
      listVocabularies = [];
    }

    final List<Vocabulary> filteredVocabularies = listVocabularies.where((
      vocabulary,
    ) {
      final query = _query.toLowerCase().trim();
      return (vocabulary.kanji != null ? vocabulary.kanji!.toLowerCase().contains(query) : false) || vocabulary.word.toLowerCase().contains(query) ||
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
            '${listVocabularies.length} kata · ${_chapterLabel(listVocabularies)}',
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
          if (vocabularyCacheAsync.isLoading)
            const Center(child: CircularProgressIndicator())
          else if (vocabularyCacheAsync.hasError)
            Center(
              child: Text(
                '${vocabularyCacheAsync.error}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            )
          else if (vocabularyCacheAsync.hasValue)
            if (groupedListVocabularies.isNotEmpty)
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
                            kanji: item.kanji ?? '',
                            word: item.word,
                            meaning: item.meaning,
                            isTarget: item.isTarget,
                            onPressed: () => handleDeleteVocabulary(item),
                          ),
                      ],
                    );
                  },
                  separatorBuilder: (context, index) {
                    return SizedBox(height: 12);
                  },
                  itemCount: groupedListVocabularies.length,
                ),
              )
            else
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.auto_awesome,
                        color: AppColors.targetPink,
                        size: 36,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Kata itu belum ada di langitmu',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Coba kata lain, atau tambahkan lewat tab Tambah Kata.',
                        style: Theme.of(context).textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
