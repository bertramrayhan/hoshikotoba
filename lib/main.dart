import 'package:hoshikotoba/screens/add_word_screen.dart';
import 'package:hoshikotoba/screens/home_screen.dart';
import 'package:hoshikotoba/screens/settings_screen.dart';
import 'package:hoshikotoba/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hoshikotoba',
      theme: AppTheme.dark,
      debugShowCheckedModeBanner: false,
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Center(child: SettingsScreen()),
    );
  }
}
