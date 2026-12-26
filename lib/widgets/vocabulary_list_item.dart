import 'package:hoshikotoba/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

class VocabularyListItem extends StatelessWidget {
  const VocabularyListItem({
    super.key,
    required this.kanji,
    required this.word,
    required this.meaning,
    this.isTarget = false,
    required this.onPressed,
  });

  final String kanji;
  final String word;
  final String meaning;
  final bool isTarget;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Divider(),
        Padding(
          padding: EdgeInsets.symmetric(vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      if (kanji.isNotEmpty) ...[
                        Text(
                          kanji,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        SizedBox(width: 6),
                        Text(
                          word,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ] else
                        Text(
                          word,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      if (isTarget) ...[
                        SizedBox(width: 6),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.targetPink,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: 2),
                  Text(meaning, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
              IconButton(
                onPressed: onPressed,
                icon: Icon(Icons.delete, color: AppColors.textMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
