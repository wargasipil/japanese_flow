import 'package:url_launcher/url_launcher.dart';

/// The privacy policy page (GitHub Pages from docs/privacy.html), the same
/// link as the Play listing.
final privacyPolicyUrl = Uri.parse(
  'https://wargasipil.github.io/japanese_flow/privacy.html',
);

/// Opens a web page in the phone's browser. The app itself has no INTERNET
/// permission: the browser loads the page. Tests swap [open].
abstract final class WebLink {
  static Future<bool> Function(Uri url) open = (url) =>
      launchUrl(url, mode: LaunchMode.externalApplication);
}
