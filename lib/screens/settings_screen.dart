import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hoshikotoba/models/vocabulary_cache.dart';
import 'package:hoshikotoba/providers/vocabulary_provider.dart';
import 'package:hoshikotoba/services/settings_service.dart';
import 'package:hoshikotoba/services/alarm_service.dart';
import 'package:hoshikotoba/widgets/app_screen.dart';
import 'package:hoshikotoba/widgets/app_snackbar.dart';
import 'package:hoshikotoba/widgets/gradient_button.dart';
import 'package:hoshikotoba/widgets/labeled_text_field.dart';
import 'package:hoshikotoba/widgets/widget_settings_row.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hoshikotoba/theme/app_colors.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen>
    with WidgetsBindingObserver {
  bool _isSaving = false;
  bool _isSyncing = false;
  bool _isTimerActive = false;

  final formatter = DateFormat('d MMM yyyy, HH.mm', 'id_ID');

  final SettingsService settingsService = SettingsService();
  final TextEditingController baseUrlController = TextEditingController();
  final TextEditingController apiKeyController = TextEditingController();

  final AlarmService alarmService = AlarmService();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    loadSettings();
    checkTimerActive();
  }

  @override
  void dispose() {
    baseUrlController.dispose();
    apiKeyController.dispose();

    WidgetsBinding.instance.removeObserver(this);

    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      checkTimerActive();
    }

    super.didChangeAppLifecycleState(state);
  }

  Future<void> checkTimerActive() async {
    bool isTimerActive = await alarmService.canScheduleExactAlarms();

    if (mounted) {
      setState(() {
        _isTimerActive = isTimerActive;
      });
    }
  }

  Future<void> loadSettings() async {
    try {
      final baseUrl = await settingsService.getBaseUrl();
      final apiKey = await settingsService.getApiKey();

      if (mounted) {
        baseUrlController.text = baseUrl;
        apiKeyController.text = apiKey;
      }
    } catch (e) {
      if (mounted) {
        showAppSnackBar(context, 'Pengaturan API gagal didapatkan', false);
      }
    }
  }

  Future<void> saveSettings() async {
    if (mounted) {
      setState(() {
        _isSaving = true;
      });
    }

    try {
      if (baseUrlController.text.trim().isNotEmpty) {
        await settingsService.setBaseUrl(baseUrlController.text.trim());
      }
      if (apiKeyController.text.trim().isNotEmpty) {
        await settingsService.setApiKey(apiKeyController.text.trim());
      }

      ref.invalidate(vocabularyProvider);

      if (mounted) {
        setState(() {
          _isSaving = false;
        });

        showAppSnackBar(context, 'Pengaturan API berhasil disimpan', true);

        handleSyncVocabularies();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });

        showAppSnackBar(context, 'Pengaturan API gagal disimpan: $e', false);
      }
    }
  }

  Future<void> handleSyncVocabularies() async {
    try {
      if (mounted) {
        setState(() {
          _isSyncing = true;
        });
      }

      await ref.read(vocabularyProvider.notifier).syncVocabularies();

      if (mounted) {
        setState(() {
          _isSyncing = false;
        });

        showAppSnackBar(context, 'Sinkronisasi berhasil', true);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSyncing = false;
        });
        showAppSnackBar(context, 'Sinkronisasi gagal: $e', false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<VocabularyCache> vocabularyCacheAsync = ref.watch(
      vocabularyProvider,
    );

    final VocabularyCache? vocabularyCache = vocabularyCacheAsync.value;

    return AppScreen(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pengaturan',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            SizedBox(height: 30),
            Text(
              'SINKRONISASI',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 18,
                fontWeight: FontWeight(600),
              ),
            ),
            SizedBox(height: 6),
            Divider(),
            SizedBox(height: 12),
            LabeledTextField(
              label: 'Alamat API',
              hintText: 'https://api.kosakata.app/v1',
              controller: baseUrlController,
            ),
            SizedBox(height: 24),
            LabeledTextField(
              label: 'API Key',
              hintText: 'password',
              isPassword: true,
              controller: apiKeyController,
            ),
            SizedBox(height: 30),
            GradientButton(
              label: 'Simpan',
              onTap: saveSettings,
              isLoading: _isSaving,
            ),
            SizedBox(height: 30),
            OutlinedButton(
              onPressed: handleSyncVocabularies,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.accent,
                side: BorderSide(color: AppColors.accent),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                minimumSize: Size(double.infinity, 52),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_isSyncing)
                    CircularProgressIndicator(color: AppColors.textPrimary)
                  else ...[
                    Icon(Icons.sync, color: AppColors.accent),
                    SizedBox(width: 6),
                    Text('Sinkron Sekarang'),
                  ],
                ],
              ),
            ),
            SizedBox(height: 12),
            Center(
              child: Text(
                'Terakhir sinkron ${vocabularyCache != null ? formatter.format(vocabularyCache.syncedAt) : 'Tidak diketahui'}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            SizedBox(height: 24),
            Text(
              'WIDGET',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 18,
                fontWeight: FontWeight(600),
              ),
            ),
            SizedBox(height: 6),
            Divider(),
            SizedBox(height: 16),
            WidgetSettingsRow(
              label: 'Izin Timer',
              value: _isTimerActive ? 'Diaktifkan' : 'Belum diaktifkan',
              onTap: () {
                alarmService.openExactAlarmSettings();
              },
            ),
            SizedBox(height: 16),
            WidgetSettingsRow(
              label: 'Ganti Kata',
              value: 'Tiap 15 menit',
              onTap: () {},
            ),
            SizedBox(height: 16),
            WidgetSettingsRow(
              label: 'Arti',
              value: 'Ketuk untuk lihat',
              onTap: () {},
            ),
            SizedBox(height: 16),
            WidgetSettingsRow(
              label: 'Pemilihan',
              value: 'Berbobot',
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }
}
