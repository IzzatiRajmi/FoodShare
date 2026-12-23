import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../services/language_service.dart';

class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final current = Localizations.localeOf(context).languageCode;

    return PopupMenuButton<String>(
      tooltip: t.language,
      icon: Icon(Icons.language, color: Colors.green[700]),
      onSelected: (code) => LanguageService.setLanguage(code),
      itemBuilder: (context) => [
        CheckedPopupMenuItem(
          value: 'en',
          checked: current == 'en',
          child: Text(t.english),
        ),
        CheckedPopupMenuItem(
          value: 'ms',
          checked: current == 'ms',
          child: Text(t.bahasaMalaysia),
        ),
      ],
    );
  }
}