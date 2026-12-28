import 'package:flutter/material.dart';

import '../glass.dart';
import '../models/scan_result.dart';
import '../services/api_client.dart';
import '../services/history_service.dart';
import '../settings.dart';
import 'result_screen.dart';

const _pageSize = 100;

class HistoryTab extends StatefulWidget {
  const HistoryTab({
    super.key,
    required this.uid,
    required this.history,
    required this.api,
  });

  final String uid;
  final HistoryService history;
  final ApiClient api;

  @override
  State<HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<HistoryTab> {
  int _limit = _pageSize;
  late Stream<List<ScanResult>> _scans = widget.history.watch(widget.uid);
  String _search = '';
  Verdict? _verdict;

  void _showOlder() => setState(() {
    _limit += _pageSize;
    _scans = widget.history.watch(widget.uid, limit: _limit);
  });

  Future<void> _confirm(String title, Future<void> Function() action) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(
          context.tr("You can't undo this.", 'Ini tidak boleh dibatalkan.'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.tr('Cancel', 'Batal')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.tr('Delete', 'Padam')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await action();
    } on Exception {
      if (!mounted) return;
      showMessage(
        context,
        context.tr(
          "Couldn't delete it. Please try again.",
          'Tidak dapat dipadam. Sila cuba lagi.',
        ),
      );
    }
  }

  String _date(DateTime? date) {
    if (date == null) return '';
    final local = date.toLocal();
    final labels = MaterialLocalizations.of(context);
    return ' · ${labels.formatMediumDate(local)}, '
        '${labels.formatTimeOfDay(TimeOfDay.fromDateTime(local))}';
  }

  Widget _message(IconData icon, String text) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 48),
        const SizedBox(height: 12),
        Text(text, textAlign: TextAlign.center),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => StreamBuilder<List<ScanResult>>(
    stream: _scans,
    builder: (context, snapshot) {
      final scans = snapshot.data;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: PageTitle(context.tr('History', 'Sejarah'))),
              if (scans != null && scans.isNotEmpty)
                IconButton(
                  tooltip: context.tr('Delete all', 'Padam semua'),
                  icon: const Icon(Icons.delete_sweep_outlined),
                  onPressed: () => _confirm(
                    context.tr(
                      'Delete your whole history?',
                      'Padam semua sejarah anda?',
                    ),
                    () => widget.history.deleteAll(widget.uid),
                  ),
                ),
              const SizedBox(width: 14),
            ],
          ),
          Expanded(
            child: snapshot.hasError
                ? _message(
                    Icons.cloud_off,
                    context.tr(
                      "Couldn't load your history.",
                      'Sejarah anda tidak dapat dimuatkan.',
                    ),
                  )
                : scans == null
                ? const Center(child: CircularProgressIndicator())
                : scans.isEmpty
                ? _message(
                    Icons.history_rounded,
                    context.tr(
                      'Your checks will appear here.',
                      'Semakan anda akan muncul di sini.',
                    ),
                  )
                : _list(scans),
          ),
        ],
      );
    },
  );

  Widget _list(List<ScanResult> scans) {
    final search = _search.toLowerCase();
    final shown = [
      for (final scan in scans)
        if ((_verdict == null || scan.verdict == _verdict) &&
            scan.content.toLowerCase().contains(search))
          scan,
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        TextField(
          onChanged: (value) => setState(() => _search = value.trim()),
          decoration: InputDecoration(
            hintText: context.tr('Search your checks', 'Cari semakan anda'),
            prefixIcon: const Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final verdict in [null, ...Verdict.values])
              ChoiceChip(
                label: Text(
                  verdict?.label(context) ?? context.tr('All', 'Semua'),
                ),
                selected: _verdict == verdict,
                onSelected: (_) => setState(() => _verdict = verdict),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: _message(
              Icons.search_off,
              context.tr('No matching checks.', 'Tiada semakan yang sepadan.'),
            ),
          ),
        for (final scan in shown)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Glass(
              radius: 22,
              child: ListTile(
                contentPadding: const EdgeInsets.fromLTRB(16, 6, 6, 6),
                leading: Icon(
                  scan.verdict.icon,
                  color: scan.verdict.color(context),
                ),
                title: Text(
                  scan.content,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  '${scan.verdict.label(context)}${_date(scan.createdAt)}',
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: context.tr('Delete', 'Padam'),
                  onPressed: () => _confirm(
                    context.tr('Delete this check?', 'Padam semakan ini?'),
                    () => widget.history.delete(widget.uid, scan.id!),
                  ),
                ),
                onTap: () => openPage(
                  context,
                  ResultScreen(result: scan, api: widget.api),
                ),
              ),
            ),
          ),
        if (scans.length >= _limit)
          OutlinedButton(
            onPressed: _showOlder,
            child: Text(
              context.tr('Show older checks', 'Tunjuk yang lebih lama'),
            ),
          ),
      ],
    );
  }
}
