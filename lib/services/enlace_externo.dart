import 'package:url_launcher/url_launcher.dart';

Future<bool> abrirEnlaceExterno(Uri url) =>
    launchUrl(url, mode: LaunchMode.externalApplication);
