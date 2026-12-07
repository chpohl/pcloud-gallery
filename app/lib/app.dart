import 'package:material_ui/material_ui.dart';
import 'package:cumuvue_ui/cumuvue_ui.dart';

class CumuvueApp extends StatelessWidget {
  const CumuvueApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    onGenerateTitle: (context) => AppLocalizations.of(context).appName,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: const StartScreen(),
  );
}

class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Text(
        AppLocalizations.of(context).appName,
        style: Theme.of(context).textTheme.displaySmall,
      ),
    ),
  );
}
