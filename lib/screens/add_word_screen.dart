import 'package:hoshikotoba/widgets/app_screen.dart';
import 'package:hoshikotoba/widgets/gradient_button.dart';
import 'package:hoshikotoba/widgets/labeled_dropdown_button.dart';
import 'package:hoshikotoba/widgets/labeled_round_text_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hoshikotoba/theme/app_colors.dart';

class AddWordScreen extends StatefulWidget {
  const AddWordScreen({super.key});

  @override
  State<AddWordScreen> createState() => _AddWordScreenState();
}

class _AddWordScreenState extends State<AddWordScreen> {
  bool _isTarget = false;
  int _selectedChapter = 1;

  @override
  Widget build(BuildContext context) {
    return AppScreen(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tambah Kata',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              SizedBox(height: 30),
              LabeledRoundTextField(
                label: 'Kata Jepang',
                hintText: 'Masukkan Kata Jepang',
              ),
              LabeledRoundTextField(label: 'Arti', hintText: 'Masukkan Arti'),
              LabeledDropdownButton(
                label: 'Bab',
                value: _selectedChapter,
                items: [1, 2, 3, 4, 5, 6, 7],
                onChanged: (value) {
                  setState(() {
                    _selectedChapter = value ?? _selectedChapter;
                  });
                },
              ),
              SizedBox(height: 24),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Target yang lagi diingat',
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                  Switch(
                    value: _isTarget,
                    onChanged: (value) {
                      setState(() {
                        _isTarget = value;
                      });
                    },
                    activeTrackColor: AppColors.accent,
                    activeThumbColor: Colors.white,
                  ),
                ],
              ),
            ],
          ),
          GradientButton(label: 'Simpan'),
        ],
      ),
    );
  }
}
