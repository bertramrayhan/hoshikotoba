import 'package:hoshikotoba/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

class LabeledDropdownButton<T> extends StatelessWidget {
  const LabeledDropdownButton({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged
  });

  final String label;
  final T value;
  final List<T> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        SizedBox(height: 12),
        DropdownButtonFormField<T>(
          initialValue: value,
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.outline),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.accent),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.outline),
            ),
          ),
          items: items
              .map(
                (option) =>
                    DropdownMenuItem(value: option, child: Text('$option')),
              )
              .toList(),
          dropdownColor: AppColors.surface,
          icon: Icon(Icons.expand_more, color: AppColors.textMuted),
          style: TextStyle(color: AppColors.textPrimary, fontSize: 16),
          onChanged: onChanged,
          menuMaxHeight: 240,
        ),
      ],
    );
  }
}
