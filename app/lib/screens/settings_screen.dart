import 'package:flutter/material.dart';

import '../glass.dart';
import '../settings.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Widget _choices<T>(
    BuildContext context,
    String title,
    T selected,
    Map<T, String> options,
    ValueChanged<T> onChanged,
  ) => Panel(
    title: title,
    children: [
      for (final MapEntry(:key, :value) in options.entries)
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(value),
          selected: key == selected,
          trailing: key == selected ? const Icon(Icons.check_rounded) : null,
          onTap: () => onChanged(key),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: settings,
    builder: (context, _) => SubPage(
      title: context.tr('Settings', 'Tetapan'),
      children: [
        _choices<String?>(
          context,
          context.tr('Language', 'Bahasa'),
          settings.language,
          {
            null: context.tr('Same as phone', 'Sama seperti telefon'),
            'en': 'English',
            'ms': 'Bahasa Melayu',
          },
          settings.setLanguage,
        ),
        _choices<ThemeMode>(
          context,
          context.tr('Appearance', 'Paparan'),
          settings.theme,
          {
            ThemeMode.system: context.tr(
              'Same as phone',
              'Sama seperti telefon',
            ),
            ThemeMode.light: context.tr('Light', 'Cerah'),
            ThemeMode.dark: context.tr('Dark', 'Gelap'),
          },
          settings.setTheme,
        ),
        Panel(
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.tr('Larger text', 'Teks lebih besar')),
              value: settings.largeText,
              onChanged: settings.setLargeText,
            ),
          ],
        ),
      ],
    ),
  );
}
