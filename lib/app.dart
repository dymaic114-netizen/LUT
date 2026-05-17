import 'package:camera_param_carrier/presentation/pages/extract/extract_page.dart';
import 'package:camera_param_carrier/presentation/pages/export/export_page.dart';
import 'package:camera_param_carrier/presentation/pages/home/home_page.dart';
import 'package:camera_param_carrier/presentation/pages/preset_detail/preset_detail_page.dart';
import 'package:camera_param_carrier/presentation/pages/preset_edit/preset_edit_page.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

final _router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomePage(),
    ),
    GoRoute(
      path: '/extract',
      builder: (context, state) => const ExtractPage(),
    ),
    GoRoute(
      path: '/preset/:uuid',
      builder: (context, state) {
        final uuid = state.pathParameters['uuid']!;
        return PresetDetailPage(uuid: uuid);
      },
    ),
    GoRoute(
      path: '/preset/:uuid/edit',
      builder: (context, state) {
        final uuid = state.pathParameters['uuid']!;
        return PresetEditPage(uuid: uuid);
      },
    ),
    GoRoute(
      path: '/export/:uuid',
      builder: (context, state) {
        final uuid = state.pathParameters['uuid']!;
        return ExportPage(uuid: uuid);
      },
    ),
  ],
);

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: '摄影参数搬运工',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      routerConfig: _router,
    );
  }
}
