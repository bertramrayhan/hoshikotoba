import 'package:hoshikotoba/widgets/app_background.dart';
import 'package:hoshikotoba/widgets/vocabulary_list_item.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hoshikotoba/theme/app_colors.dart';

const _dummyWords = [
  (word: 'いきます', meaning: 'Pergi', isTarget: false),
  (word: 'きます', meaning: 'Datang', isTarget: false),
  (word: 'かえります', meaning: 'Pulang', isTarget: false),
  (word: 'でんしゃ', meaning: 'Kereta', isTarget: true),
  (word: 'ともだち', meaning: 'teman', isTarget: false),
];

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 24, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Kosakata',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              SizedBox(height: 6),
              Text(
                '62 kata · Bab 1-6',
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
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.textMuted,
                  ),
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
                onTapOutside: (_) =>
                    FocusManager.instance.primaryFocus?.unfocus(),
              ),
              SizedBox(height: 36),
              Text('BAB 6', style: Theme.of(context).textTheme.labelSmall),
              SizedBox(height: 6),
              Expanded(
                child: ListView.separated(
                  itemBuilder: (context, index) {
                    final item = _dummyWords[index];
                    return VocabularyListItem(
                      word: item.word,
                      meaning: item.meaning,
                      isTarget: item.isTarget,
                    );
                  },
                  separatorBuilder: (context, index) => const Divider(),
                  itemCount: _dummyWords.length,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
