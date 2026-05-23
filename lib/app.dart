import 'package:camera_param_carrier/presentation/pages/lut/lut_library_page.dart';
import 'package:camera_param_carrier/presentation/pages/lut/lut_preview_page.dart';
import 'package:camera_param_carrier/presentation/pages/lut/zip_import_preview_page.dart';
import 'package:camera_param_carrier/presentation/pages/settings/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

final _router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const LutLibraryPage(),
    ),
    GoRoute(
      path: '/lut/:uuid',
      builder: (context, state) {
        final uuid = state.pathParameters['uuid']!;
        return LutPreviewPage(uuid: uuid);
      },
    ),
    GoRoute(
      path: '/zip-preview',
      builder: (context, state) {
        final zipPath = state.extra as String;
        return ZipImportPreviewPage(zipPath: zipPath);
      },
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsPage(),
    ),
  ],
);

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'LUT Library',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      routerConfig: _router,
    );
  }
}
