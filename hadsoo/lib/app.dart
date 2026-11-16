import 'package:flutter/material.dart';

import 'core/router/app_router.dart';
import 'core/strings.dart';
import 'core/theme/app_theme.dart';

class HadsoApp extends StatefulWidget {
  const HadsoApp({super.key, required this.ready});

  /// Completes when the app's data and services are set up.
  final Future<void> ready;

  @override
  State<HadsoApp> createState() => _HadsoAppState();
}

class _HadsoAppState extends State<HadsoApp> {
  late final _router = buildRouter(ready: widget.ready);

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: Strings.appName,
    debugShowCheckedModeBanner: false,
    theme: buildAppTheme(),
    routerConfig: _router,
    builder: (context, child) =>
        Directionality(textDirection: TextDirection.rtl, child: child!),
  );
}
