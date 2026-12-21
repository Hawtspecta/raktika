import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants.dart';
import 'core/router.dart';
import 'core/theme.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    const ProviderScope(
      child: AvvareApp(),
    ),
  );
}

class AvvareApp extends ConsumerWidget {
  const AvvareApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: '${AvvareConstants.appName} — ${AvvareConstants.conceptBadge}',
      debugShowCheckedModeBanner: false,
      theme: buildAvvareTheme(),
      routerConfig: router,
    );
  }
}
