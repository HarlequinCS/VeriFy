import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'glass.dart';
import 'services/api_client.dart';
import 'settings.dart';

const contactEmail = 'verify@scanwithveritas.tech';
const semakMule = 'https://semakmule.rmp.gov.my';

/// A page on VeriFy's own website, such as 'privacy'.
String webPage(String page) =>
    '${apiBaseUrl.replaceFirst(RegExp(r'/api$'), '')}/$page'
    '${settings.isMalay ? '?lang=ms' : ''}';

/// Opens one of VeriFy's own fixed links, never a link from a checked message.
Future<void> openLink(BuildContext context, String url) async {
  var opened = false;
  try {
    opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
  } on Exception {
    // Handled below.
  }
  if (!opened && context.mounted) {
    showMessage(
      context,
      context.tr("Couldn't open it on this phone.", 'Tidak dapat dibuka.'),
    );
  }
}
