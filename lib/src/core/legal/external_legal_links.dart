import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../accessibility/accessibility.dart';
import '../l10n/app_strings.dart';

/// الروابط القانونية الرسمية المستضافة على Firebase Hosting.
const String privacyPolicyWebUrl = 'https://game-planet-20e91.web.app/privacy.html';
const String termsOfServiceWebUrl = 'https://game-planet-20e91.web.app/terms.html';

/// يفتح صفحة سياسة الخصوصية في المتصفح الخارجي.
Future<void> openPrivacyPolicyInBrowser(BuildContext context) =>
    _openExternalUrl(
      context,
      url: privacyPolicyWebUrl,
      failureMessage: AppStrings.of(
        context,
      ).text('تعذر فتح سياسة الخصوصية. حاول مرة أخرى.'),
    );

/// يفتح صفحة الشروط والأحكام في المتصفح الخارجي.
Future<void> openTermsInBrowser(BuildContext context) => _openExternalUrl(
  context,
  url: termsOfServiceWebUrl,
  failureMessage: AppStrings.of(
    context,
  ).text('تعذر فتح الشروط. حاول مرة أخرى.'),
);

Future<void> _openExternalUrl(
  BuildContext context, {
  required String url,
  required String failureMessage,
}) async {
  try {
    final launched = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (launched || !context.mounted) return;
  } catch (_) {
    if (!context.mounted) return;
  }
  Accessibility.announce(context, failureMessage);
}
