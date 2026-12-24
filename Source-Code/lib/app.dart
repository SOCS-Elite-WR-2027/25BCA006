import 'package:flutter/material.dart';

import 'providers/nursery_provider.dart';
import 'screens/main_shell.dart';
import 'theme/app_theme.dart';

class NurseryApp extends StatefulWidget {
  const NurseryApp({super.key});

  @override
  State<NurseryApp> createState() => _NurseryAppState();
}

class _NurseryAppState extends State<NurseryApp> {
  final NurseryProvider provider = NurseryProvider();

  @override
  Widget build(BuildContext context) {
    return NurseryScope(
      provider: provider,
      child: MaterialApp(
        title: 'Nursery Plant Count',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        home: const MainShell(),
      ),
    );
  }

  @override
  void dispose() {
    provider.dispose();
    super.dispose();
  }
}
