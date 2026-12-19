import 'package:hoshikotoba/widgets/app_screen.dart';
import 'package:hoshikotoba/widgets/labeled_text_field.dart';
import 'package:hoshikotoba/widgets/widget_settings_row.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hoshikotoba/theme/app_colors.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
            ),
            SizedBox(height: 24),
            LabeledTextField(
              label: 'API Key',
              hintText: 'password',
              isPassword: true,
            ),
            SizedBox(height: 30),
            OutlinedButton(
              onPressed: () {},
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
                  Icon(Icons.sync, color: AppColors.accent),
                  SizedBox(width: 6),
                  Text('Sinkron Sekarang'),
                ],
              ),
            ),
            SizedBox(height: 12),
            Center(
              child: Text(
                'Terakhir sinkron hari ini 08.30',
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
            WidgetSettingsRow(label: 'Ganti Kata', value: 'Tiap 1 jam'),
            SizedBox(height: 16),
            WidgetSettingsRow(label: 'Arti', value: 'Ketuk untuk lihat'),
            SizedBox(height: 16),
            WidgetSettingsRow(label: 'Pemilihan', value: 'Berbobot'),
          ],
        ),
      ),
    );
  }
}
