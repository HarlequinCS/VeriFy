import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../glass.dart';
import '../models/scan_result.dart';
import '../services/api_client.dart';
import '../settings.dart';
import 'help_screen.dart';

/// Breaks links so nobody can open one from a shared warning by accident.
String defuse(String text) => text
    .replaceAllMapped(
      RegExp('http(s?)://', caseSensitive: false),
      (match) => 'hxxp${match[1]}://',
    )
    .replaceAllMapped(
      RegExp(r'\S+'),
      (word) => _price.hasMatch(word[0]!)
          ? word[0]!
          : word[0]!.replaceAllMapped(
              RegExp(r'(\w)\.(?=\w)'),
              (match) => '${match[1]}[.]',
            ),
    );

/// A plain amount such as RM3.50, which is not a link.
final _price = RegExp(
  r'^[^\w$]*(rm|myr|usd|\$)?\d[\d,]*\.\d{1,2}[^\w/:@]*$',
  caseSensitive: false,
);

class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key, required this.result, required this.api});

  final ScanResult result;
  final ApiClient api;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool? _rating;

  ScanResult get result => widget.result;

  Future<void> _tell(Future<String> Function() action) async {
    String message;
    try {
      message = await action();
    } on ApiException catch (e) {
      message = e.message;
    }
    if (mounted) showMessage(context, message);
  }

  Future<void> _report() async {
    final type = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(
          context.tr('What kind of scam is it?', 'Apakah jenis scam ini?'),
        ),
        children: [
          for (final key in scamTypeKeys)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, key),
              child: Text(scamTypeLabel(context, key)),
            ),
        ],
      ),
    );
    if (type == null) return;
    await _tell(() => widget.api.report(result.content, type));
  }

  Future<void> _rate(bool correct) => _tell(() async {
    final message = await widget.api.rate(result.id!, correct: correct);
    if (mounted) setState(() => _rating = correct);
    return message;
  });

  Future<void> _share() => SharePlus.instance.share(
    ShareParams(
      text: [
        '${say('VeriFy check', 'Semakan VeriFy')}: ${result.verdict.spoken} '
            '(${result.score}/100)',
        '"${defuse(result.content)}"',
        for (final reason in result.reasons) '- ${defuse(reason)}',
        say(
          'VeriFy can make mistakes. Always confirm with the official source.',
          'VeriFy boleh membuat kesilapan. Sentiasa sahkan dengan sumber rasmi.',
        ),
      ].join('\n'),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final verdict = result.verdict;
    final color = verdict.color(context);
    final text = Theme.of(context).textTheme;
    return SubPage(
      title: context.tr('Result', 'Keputusan'),
      children: [
        Icon(
          verdict == Verdict.scam ? Icons.warning_amber_rounded : verdict.icon,
          size: 68,
          color: color,
        ),
        Text(
          verdict.label(context),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 40,
            height: 1.15,
            letterSpacing: -1.6,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        Text(
          context.tr(
            'Risk score: ${result.score} out of 100',
            'Skor risiko: ${result.score} daripada 100',
          ),
          textAlign: TextAlign.center,
          style: text.titleMedium,
        ),
        if (!const ['none', 'other'].contains(result.scamType))
          Text(
            scamTypeLabel(context, result.scamType),
            textAlign: TextAlign.center,
          ),
        const SizedBox(height: 18),
        if (result.unavailable.isNotEmpty)
          _Notice(
            context.tr(
              'Partial result. These checks were unavailable: '
                  '${result.unavailable.join(', ')}.',
              'Keputusan separa. Semakan ini tidak tersedia: '
                  '${result.unavailable.join(', ')}.',
            ),
          ),
        if (!result.saved)
          _Notice(
            context.tr(
              "This result couldn't be saved to your history.",
              'Keputusan ini tidak dapat disimpan dalam sejarah anda.',
            ),
          ),
        Panel(
          children: [
            Text(
              context.tr('Checked content', 'Kandungan yang disemak'),
              style: text.bodySmall,
            ),
            const SizedBox(height: 6),
            // Keep untrusted links non-interactive.
            Text(
              result.content,
              style: const TextStyle(fontSize: 18, height: 1.35),
            ),
            if (result.reasons.isNotEmpty || result.advice.isNotEmpty)
              const Divider(height: 24),
            if (result.reasons.isNotEmpty) ...[
              Text(
                verdict == Verdict.noThreats
                    ? context.tr('Why', 'Sebab')
                    : context.tr('Warning signs', 'Tanda amaran'),
                style: text.titleMedium,
              ),
              for (final reason in result.reasons)
                Point(reason, icon: Icons.info_outline, color: color),
              const SizedBox(height: 16),
            ],
            if (result.advice.isNotEmpty) ...[
              Text(
                context.tr('What to do', 'Apa yang perlu dibuat'),
                style: text.titleMedium,
              ),
              for (final advice in result.advice)
                Point(advice, icon: Icons.check_circle_outline),
            ],
          ],
        ),
        if (verdict != Verdict.noThreats)
          FilledButton.icon(
            onPressed: () => openPage(context, const HelpScreen()),
            icon: const Icon(Icons.support_rounded),
            label: Text(
              context.tr(
                'I already paid or replied',
                'Saya sudah bayar atau balas',
              ),
            ),
          ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _report,
                child: Text(
                  context.tr('Report as scam', 'Lapor sebagai scam'),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton(
                onPressed: _share,
                child: Text(
                  context.tr('Share result', 'Kongsi keputusan'),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (result.id != null)
          Panel(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      context.tr(
                        'Was this result right?',
                        'Adakah keputusan ini betul?',
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: context.tr('Yes, it was right', 'Ya, betul'),
                    isSelected: _rating == true,
                    selectedIcon: const Icon(Icons.thumb_up),
                    icon: const Icon(Icons.thumb_up_outlined),
                    onPressed: () => _rate(true),
                  ),
                  IconButton(
                    tooltip: context.tr('No, it was wrong', 'Tidak, salah'),
                    isSelected: _rating == false,
                    selectedIcon: const Icon(Icons.thumb_down),
                    icon: const Icon(Icons.thumb_down_outlined),
                    onPressed: () => _rate(false),
                  ),
                ],
              ),
            ],
          ),
        Text(
          context.tr(
            'VeriFy can make mistakes. If unsure, contact the organisation '
                'through its official website.',
            'VeriFy boleh membuat kesilapan. Jika tidak pasti, hubungi '
                'organisasi itu melalui laman web rasminya.',
          ),
          style: text.bodySmall,
        ),
      ],
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(leading: const Icon(Icons.cloud_off), title: Text(message)),
  );
}
