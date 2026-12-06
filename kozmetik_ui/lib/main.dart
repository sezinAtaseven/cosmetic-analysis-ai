import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'v2/analysis_api.dart';
import 'v2/workspace.dart';

void main() => runApp(const KozmetikApp());

class KozmetikApp extends StatelessWidget {
  const KozmetikApp({super.key, this.analyze, this.scan});

  final AnalyzeLabel? analyze;
  final ScanLabel? scan;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cosmetic Analysis',
      debugShowCheckedModeBanner: false,
      theme: workspaceTheme(),
      locale: const Locale('tr'),
      supportedLocales: const [Locale('tr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: WorkspaceHome(analyze: analyze ?? analyzeLabel, scan: scan),
    );
  }
}
