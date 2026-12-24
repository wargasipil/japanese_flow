import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../lock/kana_words.dart';
import '../settings.dart';
import '../theme.dart';
import 'home_widget_channel.dart';
import 'home_widget_kind.dart';
import 'mirip_widget_art.dart';
import 'widget_config_screen.dart';
import 'widget_files.dart';

/// The route Android's `WidgetConfigActivity` starts the app on:
/// `/widget-config?id=<appWidgetId>&kind=<kana|word|quiz|pair>`.
typedef WidgetConfigRoute = ({int id, HomeWidgetKind kind});

WidgetConfigRoute? parseWidgetConfigRoute(String route) {
  final uri = Uri.tryParse(route);
  if (uri == null || uri.path != '/widget-config') return null;
  final id = int.tryParse(uri.queryParameters['id'] ?? '');
  final kind = HomeWidgetKind.byName(uri.queryParameters['kind']);
  if (id == null || id <= 0 || kind == null) return null;
  return (id: id, kind: kind);
}

/// The app as the widget setup screen: the app's theme and language, one
/// screen. Saving writes the widget's pool file and tells Android it is done.
class WidgetConfigApp extends StatelessWidget {
  const WidgetConfigApp({
    super.key,
    required this.settings,
    required this.route,
  });

  final AppSettings settings;
  final WidgetConfigRoute route;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => MaterialApp(
        // The platform route is only for main(); the app has one screen.
        initialRoute: '/',
        onGenerateTitle: (context) => AppLocalizations.of(context).appName,
        theme: lightTheme,
        darkTheme: darkTheme,
        themeMode: settings.themeMode,
        locale: settings.locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        localeListResolutionCallback: (preferred, _) =>
            resolveLocale(preferred),
        home: WidgetConfigPage(route: route),
      ),
    );
  }
}

/// Loads the widget's groups so far (reconfigure), then shows the screen.
class WidgetConfigPage extends StatefulWidget {
  const WidgetConfigPage({super.key, required this.route});

  final WidgetConfigRoute route;

  @override
  State<WidgetConfigPage> createState() => _WidgetConfigPageState();
}

class _WidgetConfigPageState extends State<WidgetConfigPage> {
  late final Future<String?> _folder = HomeWidgetChannel.instance.folder();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _folder,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(body: SizedBox());
        }
        final folder = snapshot.data;
        final files = folder == null ? null : WidgetFiles(folder);
        return WidgetConfigScreen(
          kind: widget.route.kind,
          initialGroups: files?.read(widget.route.id)?.groups,
          onClose: HomeWidgetChannel.instance.configCancel,
          onSave: (groups) async {
            final l = AppLocalizations.of(context);
            // The look-alike widgets need their pictures before they draw.
            final art = widget.route.kind.scripts && folder != null
                ? MiripWidgetArt.ensureFor(context, folder)
                : null;
            final words = await KanaWords.load(DefaultAssetBundle.of(context));
            await art;
            files?.write(
              widget.route.id,
              kind: widget.route.kind,
              groups: groups,
              l: l,
              words: words,
            );
            await HomeWidgetChannel.instance.configDone(widget.route.id);
          },
        );
      },
    );
  }
}
