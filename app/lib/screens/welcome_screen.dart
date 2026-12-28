import 'package:flutter/material.dart';

import '../glass.dart';
import '../settings.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _pages = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      (
        Icons.search_rounded,
        context.tr('Check before you trust it', 'Semak sebelum anda percaya'),
        context.tr(
          'Paste a message or link, or choose a screenshot. VeriFy looks for '
              'signs of a scam and explains what it found.',
          'Tampal mesej atau pautan, atau pilih tangkapan skrin. VeriFy '
              'mencari tanda-tanda scam dan menerangkan hasilnya.',
        ),
      ),
      (
        Icons.share_rounded,
        context.tr('Share it from any app', 'Kongsi dari mana-mana aplikasi'),
        context.tr(
          'In WhatsApp or your gallery, tap Share and choose VeriFy.',
          'Dalam WhatsApp atau galeri, tekan Kongsi dan pilih VeriFy.',
        ),
      ),
      (
        Icons.lock_outline_rounded,
        context.tr('Your privacy comes first', 'Privasi anda diutamakan'),
        context.tr(
          'Images stay on your phone. Phone, IC and account numbers we detect '
              'are hidden before text goes to AI. No checker is always right, '
              'so stay careful.',
          'Imej kekal pada telefon anda. Nombor telefon, kad pengenalan dan '
              'akaun yang kami kesan disembunyikan sebelum teks dihantar ke '
              'AI. Tiada penyemak yang sentiasa betul, jadi kekal berhati-hati.',
        ),
      ),
    ];
    final last = _page == pages.length - 1;
    return WavePage(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 12, 12, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Brand(),
                TextButton(
                  onPressed: () =>
                      settings.setLanguage(settings.isMalay ? 'en' : 'ms'),
                  child: Text(context.tr('Bahasa Melayu', 'English')),
                ),
              ],
            ),
          ),
          Expanded(
            child: PageView(
              controller: _pages,
              onPageChanged: (page) => setState(() => _page = page),
              children: [
                for (final (icon, title, text) in pages)
                  Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(22),
                      child: Panel(
                        children: [
                          const SizedBox(height: 12),
                          Icon(
                            icon,
                            size: 72,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(height: 20),
                          Text(
                            title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 30,
                              height: 1.1,
                              letterSpacing: -1,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            text,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 16, height: 1.45),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < pages.length; i++)
                Container(
                  width: i == _page ? 22 : 8,
                  height: 8,
                  margin: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: Theme.of(context).colorScheme.onSurface
                        .withValues(alpha: i == _page ? 1 : .35),
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 6),
            child: FilledButton(
              onPressed: last
                  ? settings.finishWelcome
                  : () => _pages.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut,
                    ),
              child: Center(
                child: Text(
                  last
                      ? context.tr('Get started', 'Mula')
                      : context.tr('Next', 'Seterusnya'),
                ),
              ),
            ),
          ),
          TextButton(
            onPressed: last ? null : settings.finishWelcome,
            child: Text(last ? '' : context.tr('Skip', 'Langkau')),
          ),
        ],
      ),
    );
  }
}
