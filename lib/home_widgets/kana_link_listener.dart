import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../kana_sheet/kana_sheet.dart';
import '../mirip/mirip_focus.dart';
import 'home_widget_channel.dart';

/// Opens a kana's sheet when a home-screen widget was tapped: the tap that
/// started the app, and taps while it runs. A look-alike widget's link opens
/// the group's card in the Mirip tab instead ([miripFocus]; the kana page
/// of that script handles it). Sits under the Navigator.
class KanaLinkListener extends StatefulWidget {
  const KanaLinkListener({super.key, required this.child});

  final Widget child;

  @override
  State<KanaLinkListener> createState() => _KanaLinkListenerState();
}

class _KanaLinkListenerState extends State<KanaLinkListener> {
  StreamSubscription<KanaLink>? _links;

  @override
  void initState() {
    super.initState();
    _links = HomeWidgetChannel.instance.links.listen(_open);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final link = await HomeWidgetChannel.instance.initialLink();
      if (link != null) _open(link);
    });
  }

  @override
  void dispose() {
    _links?.cancel();
    super.dispose();
  }

  void _open(KanaLink link) {
    if (!mounted) return;
    // One sheet at a time: close what is open (another sheet, the menu).
    Navigator.of(context).popUntil((route) => route.isFirst);
    if (link.mirip case final id?) {
      miripFocus.value = MiripFocus(id);
      return;
    }
    showKanaSheet(
      context,
      kana: link.kana,
      romaji: link.romaji,
      katakana: link.katakana,
      tab: link.tab,
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
