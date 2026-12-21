import 'package:material_ui/material_ui.dart';
import 'package:hoshikotoba/theme/app_colors.dart';


void showAppSnackBar(BuildContext context, String message, bool isSuccess) {
  final scaffoldMessenger = ScaffoldMessenger.of(context);
  scaffoldMessenger.hideCurrentSnackBar();
  scaffoldMessenger.showSnackBar(
    SnackBar(
      duration: Duration(seconds: isSuccess ? 2 : 4),
      content: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (isSuccess)
            Icon(Icons.check_circle, color: AppColors.accent)
          else
            Icon(Icons.error, color: AppColors.targetPink),
          SizedBox(width: 12),
          Expanded(child: Text(message)),
        ],
      ),
    ),
  );
}
