import 'package:camera_param_carrier/presentation/pages/export/export_page.dart';
import 'package:camera_param_carrier/presentation/pages/extract/extract_page.dart';
import 'package:camera_param_carrier/presentation/pages/home/home_page.dart';
import 'package:camera_param_carrier/presentation/pages/lut/lut_library_page.dart';
import 'package:camera_param_carrier/presentation/pages/lut/lut_preview_page.dart';
import 'package:camera_param_carrier/presentation/pages/onboarding/onboarding_page.dart';
import 'package:camera_param_carrier/presentation/pages/param_compare/param_compare_placeholder.dart';
import 'package:camera_param_carrier/presentation/pages/param_search/param_search_page.dart';
import 'package:camera_param_carrier/presentation/pages/param_stats/param_stats_page.dart';
import 'package:camera_param_carrier/presentation/pages/preset_detail/preset_detail_page.dart';
import 'package:camera_param_carrier/presentation/pages/preset_edit/preset_edit_page.dart';
import 'package:camera_param_carrier/presentation/pages/xiaomi_import/xiaomi_import_page.dart';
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
      path: '/xiaomi-import',
      builder: (context, state) => const XiaomiImportPage(),
    ),
    GoRoute(
      path: '/export/:uuid',
      builder: (context, state) {
        final uuid = state.pathParameters['uuid']!;
        return ExportPage(uuid: uuid);
      },
    ),
    GoRoute(
      path: '/lut-library',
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
      path: '/onboarding',
      builder: (context, state) => const OnboardingPage(),
    ),
    GoRoute(
      path: '/param-search',
      builder: (context, state) => const ParamSearchPage(),
    ),
    GoRoute(
      path: '/param-stats',
      builder: (context, state) => const ParamStatsPage(),
    ),
    GoRoute(
      path: '/param-compare',
      builder: (context, state) {
        final uuids = state.uri.queryParametersAll['uuid'] ?? [];
        return ParamComparePlaceholder(uuids: uuids);
      },
    ),
  ],
);

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  bool _showOnboarding = false;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _checkOnboarding();
  }

  Future<void> _checkOnboarding() async {
    final completed = await OnboardingPage.isCompleted();
    if (!completed && mounted) {
      setState(() {
        _showOnboarding = true;
        _initialized = true;
      });
    } else {
      if (mounted) {
        setState(() => _initialized = true);
      }
    }
  }

  void _onOnboardingComplete() {
    setState(() => _showOnboarding = false);
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      return const MaterialApp(
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    return MaterialApp.router(
      title: '摄影参数搬运工',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      routerConfig: _router,
      builder: (context, child) {
        if (_showOnboarding) {
          return OnboardingPage(onComplete: _onOnboardingComplete);
        }
        return child ?? const SizedBox.shrink();
      },
    );
  }
}
