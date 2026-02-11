import 'package:flutter/material.dart';
import 'package:digitail_v1/generated/l10n.dart';
import 'package:digitail_v1/main.dart';

Future<void> showLanguageSelector(BuildContext context) async {
  final locales = S.supportedLocales;
  final current = Localizations.localeOf(context);

  // Store the root context before showing bottom sheet
  final rootContext = context;

  await showModalBottomSheet<void>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                S.of(context)!.settingsLanguage,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
            ),
            const Divider(height: 1),
            ...locales.map((locale) {
              final isSelected = locale.languageCode == current.languageCode;
              return ListTile(
                title: Text(_labelForLocale(context, locale)),
                trailing: isSelected
                    ? const Icon(Icons.check, color: Color(0xFF3B6FF5))
                    : null,
                onTap: () {
                  // Close the bottom sheet first
                  Navigator.of(ctx).pop();
                  // Then change locale using the root context
                  MyApp.setLocale(rootContext, locale);
                },
              );
            }),
            const SizedBox(height: 8),
          ],
        ),
      );
    },
  );
}

String _labelForLocale(BuildContext context, Locale locale) {
  final s = S.of(context);
  if (s == null) return locale.languageCode.toUpperCase();
  switch (locale.languageCode) {
    case 'en':
      return s.languageEnglish;
    case 'es':
      return s.languageSpanish;
    default:
      return locale.languageCode.toUpperCase();
  }
}
