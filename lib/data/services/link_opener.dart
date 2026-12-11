import 'package:url_launcher/url_launcher.dart';

/// Відкриває посилання в браузері чи іншому застосунку за замовчуванням.
abstract interface class LinkOpener {
  /// `false`, якщо посилання не вдалося відкрити.
  Future<bool> open(Uri uri);
}

/// Реалізація через пакет url_launcher.
class UrlLauncherLinkOpener implements LinkOpener {
  @override
  Future<bool> open(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Exception {
      return false;
    }
  }
}
