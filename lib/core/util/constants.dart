import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_html/html.dart' as html;
import 'package:url_launcher/url_launcher.dart';

Future<void> openURL(BuildContext context, String url,
    {String? windowName}) async {
  if (kIsWeb && html.window.navigator.onLine == false) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('You’re offline. Try this link when you reconnect.')),
    );
    return;
  }

  final uri = Uri.tryParse(url);
  var didLaunch = false;

  if (uri != null) {
    try {
      didLaunch = await launchUrl(uri, webOnlyWindowName: windowName);
    } on Exception {
      // Platform and browser launch errors use the same feedback as a false result.
    }
  }

  if (!didLaunch && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Unable to open this link right now.')),
    );
  }
}
