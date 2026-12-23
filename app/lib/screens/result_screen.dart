import 'package:flutter/material.dart';

import '../glass.dart';

import '../models/scan_result.dart';
import '../services/api_client.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key, required this.result, required this.api});

  final ScanResult result;
  final ApiClient api;

  Future<void> _report(BuildContext context) async {
    final type = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('What kind of scam is it?'),
        children: [
          for (final entry in scamTypes.entries)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, entry.key),
              child: Text(entry.value),
            ),
        ],
      ),
    );
    if (type == null || !context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    String message;
    try {
      message = await api.report(result.content, type);
    } on ApiException catch (e) {
      message = e.message;
    }
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final verdict = result.verdict;
    final text = Theme.of(context).textTheme;
    return WavePage(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 6),
            child: Row(
              children: [
                const Glass(radius: 30, child: BackButton()),
                Expanded(
                  child: Text(
                    'Result',
                    textAlign: TextAlign.center,
                    style: text.titleMedium,
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 12),
              children: [
                Icon(
                  verdict == Verdict.scam
                      ? Icons.warning_amber_rounded
                      : verdict.icon,
                  size: 68,
                  color: verdict.color,
                ),
                Text(
                  verdict.label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 42,
                    letterSpacing: -1.6,
                    fontWeight: FontWeight.w800,
                    color: verdict.color,
                  ),
                ),
                Text(
                  'Risk score: ${result.score} out of 100',
                  textAlign: TextAlign.center,
                  style: text.titleMedium,
                ),
                if (scamTypes[result.scamType] case final type?
                    when result.scamType != 'other')
                  Text(type, textAlign: TextAlign.center),
                const SizedBox(height: 18),
                if (result.unavailable.isNotEmpty)
                  _Notice(
                    'Partial result. These checks were unavailable: '
                    '${result.unavailable.join(', ')}.',
                  ),
                if (!result.saved)
                  const _Notice(
                    "This result couldn't be saved to your history.",
                  ),
                Glass(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Checked content',
                          style: text.bodyMedium?.copyWith(color: muted),
                        ),
                        const SizedBox(height: 6),
                        // Keep untrusted links non-interactive.
                        Text(
                          result.content,
                          style: const TextStyle(fontSize: 18, height: 1.35),
                        ),
                        if (result.reasons.isNotEmpty ||
                            result.advice.isNotEmpty)
                          const Divider(height: 24),
                        if (result.reasons.isNotEmpty)
                          _Section(
                            verdict == Verdict.noThreats
                                ? 'Why'
                                : 'Warning signs',
                            Icons.info_outline,
                            result.reasons,
                            color: verdict.color,
                          ),
                        if (result.advice.isNotEmpty)
                          _Section(
                            'What to do',
                            Icons.check_circle_outline,
                            result.advice,
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'VeriFy can make mistakes. If unsure, contact the organisation '
                  'through its official website.',
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
            child: Glass(
              radius: 36,
              child: TextButton(
                style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(58),
                  textStyle: text.titleMedium,
                ),
                onPressed: () => _report(context),
                child: const Text('Report as scam'),
              ),
            ),
          ),
        ],
      ),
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

class _Section extends StatelessWidget {
  const _Section(this.title, this.icon, this.items, {this.color = navy});
  final Color color;

  final String title;
  final IconData icon;
  final List<String> items;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 20, color: color),
                const SizedBox(width: 8),
                Expanded(child: Text(item)),
              ],
            ),
          ),
      ],
    ),
  );
}
