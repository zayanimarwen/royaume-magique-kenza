/// Le Royaume Magique de Kenza — point d'entrée.
library;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart' hide GlobalMaterialLocalizations;
import 'package:material_ui/material_ui.dart';

import 'app/app_controller.dart';
import 'app/providers.dart';
import 'app/router.dart';
import 'core/storage/local_store.dart';
import 'ui/graphics/asset_registry.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await LocalStore.open();
  final sources = await ContentSources.fromAssets();
  // Illustrations remplaçables : registre vide tant qu'aucun lot n'est livré.
  AssetRegistry.current.value = await AssetRegistry.load(rootBundle);
  final app = AppController(store: store, sources: sources);
  await app.init();
  runApp(
    ProviderScope(
      overrides: [appProvider.overrideWith((ref) => app)],
      child: KingdomApp(app: app),
    ),
  );
}

class KingdomApp extends StatefulWidget {
  final AppController app;
  const KingdomApp({super.key, required this.app});
  @override
  State<KingdomApp> createState() => _KingdomAppState();
}

class _KingdomAppState extends State<KingdomApp> with WidgetsBindingObserver {
  late final router = buildRouter(onboarded: () => widget.app.profile.onboarded);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.app.addListener(_onChange);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.app.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() => setState(() {});

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Sauvegarde et silence immédiats quand l'application passe en arrière-plan.
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      widget.app.save();
      widget.app.audio.stopAll();
      widget.app.endSession();
    } else if (state == AppLifecycleState.resumed) {
      widget.app.audio.resume();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.app.theme;
    return MaterialApp.router(
      title: 'Le Royaume Magique de Kenza',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      locale: const Locale('fr', 'FR'),
      supportedLocales: const [Locale('fr', 'FR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        // ignore: deprecated_member_use
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(widget.app.parent.textScale)),
        child: child!,
      ),
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: t.primary, primary: t.primary, secondary: t.secondary),
        fontFamily: 'Andika',
        useMaterial3: true,
      ),
    );
  }
}
