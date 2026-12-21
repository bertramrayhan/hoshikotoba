import 'package:hoshikotoba/models/vocabulary.dart';
import 'package:hoshikotoba/services/vocabulary_service.dart';
import 'package:hoshikotoba/widgets/app_screen.dart';
import 'package:hoshikotoba/widgets/app_snackbar.dart';
import 'package:hoshikotoba/widgets/gradient_button.dart';
import 'package:hoshikotoba/widgets/labeled_dropdown_button.dart';
import 'package:hoshikotoba/widgets/labeled_round_text_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hoshikotoba/theme/app_colors.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AddWordScreen extends StatefulWidget {
  const AddWordScreen({super.key});

  @override
  State<AddWordScreen> createState() => _AddWordScreenState();
}

class _AddWordScreenState extends State<AddWordScreen> {
  bool _isTarget = false;
  int _selectedChapter = 1;
  bool _isSaving = false;

  final wordController = TextEditingController();
  final meaningController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    wordController.dispose();
    meaningController.dispose();

    super.dispose();
  }

  FormFieldValidator<String> textFieldValidator(String message) {
    return (value) {
      if (value == null) {
        return message;
      }

      value = value.trim();
      if (value.isEmpty) {
        return message;
      }
      return null;
    };
  }

  Future<void> addVocabulary() async {
    if (_formKey.currentState!.validate() && !_isSaving) {
      if (mounted) {
        setState(() {
          _isSaving = true;
        });
      }

      String word = wordController.text.trim();
      String meaning = meaningController.text.trim();
      Vocabulary newVocabulary = Vocabulary(
        word: word,
        meaning: meaning,
        chapter: _selectedChapter,
        isTarget: _isTarget,
      );

      final vocabularyService = VocabularyService(
        baseUrl: dotenv.env['BASE_URL']!,
        apiKey: dotenv.env['API_KEY']!,
      );

      try {
        final vocabulary = await vocabularyService.createVocabulary(
          newVocabulary,
        );

        if (mounted) {
          _formKey.currentState!.reset();

          setState(() {
            _selectedChapter = 1;
            _isTarget = false;
          });
          showAppSnackBar(context, 'Kosakata berhasil ditambahkan!', true);
        }
      } catch (e) {
        if (mounted) {
          showAppSnackBar(context, 'Terjadi kesalahan: $e', false);
        }
      } finally {
        if (mounted) {
          setState(() {
            _isSaving = false;
          });
        }
      }
    }
  }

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
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LabeledRoundTextField(
                      label: 'Kata Jepang',
                      hintText: 'Masukkan Kata Jepang',
                      controller: wordController,
                      validator: textFieldValidator('Kata tidak boleh kosong'),
                    ),
                    LabeledRoundTextField(
                      label: 'Arti',
                      hintText: 'Masukkan Arti',
                      controller: meaningController,
                      validator: textFieldValidator("Arti tidak boleh kosong"),
                    ),
                  ],
                ),
              ),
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
          GradientButton(
            label: 'Simpan',
            isLoading: _isSaving,
            onTap: addVocabulary,
          ),
        ],
      ),
    );
  }
}
