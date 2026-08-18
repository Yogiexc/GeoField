import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';
import 'package:geofield/core/router/app_router.dart';
import 'package:geofield/core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Supabase.initialize(
    url: 'https://hgwcwomjeesvrxuemkrg.supabase.co',
    publishableKey: 'sb_publishable_-DJNXeRER4CFTlScQ4UHVQ_6PGat0Gl',
  );

  runApp(
    DevicePreview(
      enabled: !kReleaseMode,
      builder: (context) => const ProviderScope(
        child: GeoFieldApp(),
      ),
    ),
  );
}

class GeoFieldApp extends StatelessWidget {
  const GeoFieldApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'GeoField',
      theme: AppTheme.lightTheme,
      // We will only use light theme for this enterprise app as requested by "Light interface"
      themeMode: ThemeMode.light,
      routerConfig: AppRouter.router,
      debugShowCheckedModeBanner: false,
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,
    );
  }
}
