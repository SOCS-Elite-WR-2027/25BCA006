import 'package:flutter/material.dart';

import 'providers/nursery_provider.dart';
import 'screens/main_shell.dart';
import 'services/nursery_repository.dart';
import 'theme/app_theme.dart';

class NurseryApp extends StatefulWidget {
  const NurseryApp({this.provider, super.key});

  final NurseryProvider? provider;

  @override
  State<NurseryApp> createState() => _NurseryAppState();
}

class _NurseryAppState extends State<NurseryApp> {
  late final NurseryProvider _provider;
  late final bool _ownsProvider;

  @override
  void initState() {
    super.initState();
    _ownsProvider = widget.provider == null;
    _provider = widget.provider ??
        NurseryProvider(
          repository: NurseryRepository(),
          autoLoad: true,
        );
  }

  @override
  Widget build(BuildContext context) {
    return NurseryScope(
      provider: _provider,
      child: AnimatedBuilder(
        animation: _provider,
        builder: (context, _) {
          return MaterialApp(
            title: 'Nursery Plant Count',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: _provider.themeMode,
            home: const MainShell(),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    if (_ownsProvider) {
      _provider.dispose();
    }
    super.dispose();
  }
}
