import 'package:flutter/material.dart';

import '../glass.dart';
import '../links.dart';
import '../settings.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) => SubPage(
    title: context.tr('Get help', 'Dapatkan bantuan'),
    children: [
      Panel(
        title: context.tr("I've been scammed", 'Saya telah ditipu'),
        children: [
          Text(
            context.tr(
              'Act right away. Quick action gives the best chance of stopping '
                  'the money.',
              'Bertindak segera. Tindakan pantas memberi peluang terbaik untuk '
                  'menghalang wang itu.',
            ),
          ),
          for (final (i, step) in [
            context.tr(
              'Call 997, the National Scam Response Centre (24 hours), and '
                  "your bank's official hotline.",
              'Hubungi 997, Pusat Respons Scam Kebangsaan (24 jam), dan talian '
                  'rasmi bank anda.',
            ),
            context.tr(
              'Change the passwords of any account you shared, and log out '
                  'other devices.',
              'Tukar kata laluan akaun yang anda kongsi dan log keluar peranti '
                  'lain.',
            ),
            context.tr(
              'If you installed an app from a link, turn off mobile data and '
                  'Wi-Fi, then uninstall it.',
              'Jika anda memasang aplikasi daripada pautan, matikan data dan '
                  'Wi-Fi, kemudian nyahpasangnya.',
            ),
            context.tr(
              'Keep the messages, receipts and account numbers as evidence.',
              'Simpan mesej, resit dan nombor akaun sebagai bukti.',
            ),
            context.tr(
              'Make a police report at any police station.',
              'Buat laporan polis di mana-mana balai polis.',
            ),
          ].indexed)
            Point(
              step,
              icon: const [
                Icons.looks_one_rounded,
                Icons.looks_two_rounded,
                Icons.looks_3_rounded,
                Icons.looks_4_rounded,
                Icons.looks_5_rounded,
              ][i],
            ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => openLink(context, 'tel:997'),
            icon: const Icon(Icons.call),
            label: Text(context.tr('Call 997', 'Hubungi 997')),
          ),
        ],
      ),
      Panel(
        title: context.tr(
          'Check a phone number or bank account',
          'Semak nombor telefon atau akaun bank',
        ),
        children: [
          Text(
            context.tr(
              "Semak Mule is the police's own website. It shows whether a "
                  'phone number, bank account or company has police reports.',
              'Semak Mule ialah laman web rasmi polis. Ia menunjukkan sama ada '
                  'nombor telefon, akaun bank atau syarikat mempunyai laporan '
                  'polis.',
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => openLink(context, semakMule),
            icon: const Icon(Icons.open_in_new_rounded),
            label: Text(context.tr('Open Semak Mule', 'Buka Semak Mule')),
          ),
        ],
      ),
      Panel(
        title: context.tr('Problem with VeriFy?', 'Masalah dengan VeriFy?'),
        children: [
          OutlinedButton.icon(
            onPressed: () => openLink(context, 'mailto:$contactEmail'),
            icon: const Icon(Icons.mail_outline_rounded),
            label: Text(context.tr('Email us', 'E-mel kami')),
          ),
        ],
      ),
    ],
  );
}
