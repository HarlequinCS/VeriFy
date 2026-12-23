import 'package:flutter/material.dart';

import '../glass.dart';

import '../models/scan_result.dart';
import '../services/api_client.dart';
import '../services/history_service.dart';
import 'result_screen.dart';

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
  late final _scans = widget.history.watch(widget.uid);

  Future<void> _delete(ScanResult scan) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this check?'),
        content: const Text("You can't undo this."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await widget.history.delete(widget.uid, scan.id!);
    } on Exception {
      messenger.showSnackBar(
        const SnackBar(content: Text("Couldn't delete it. Please try again.")),
      );
    }
  }

  String _date(DateTime? date) {
    if (date == null) return '';
    final local = date.toLocal();
    final labels = MaterialLocalizations.of(context);
    return '${labels.formatMediumDate(local)}, '
        '${labels.formatTimeOfDay(TimeOfDay.fromDateTime(local))}';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageTitle('History'),
        Expanded(
          child: StreamBuilder<List<ScanResult>>(
            stream: _scans,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(child: Text("Couldn't load your history."));
              }
              final scans = snapshot.data;
              if (scans == null) {
                return const Center(child: CircularProgressIndicator());
              }
              if (scans.isEmpty) {
                return const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.history_rounded, size: 48),
                      SizedBox(height: 12),
                      Text('Your checks will appear here.'),
                    ],
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 16),
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemCount: scans.length,
                itemBuilder: (context, index) {
                  final scan = scans[index];
                  return Glass(
                    radius: 22,
                    child: ListTile(
                      contentPadding: const EdgeInsets.fromLTRB(16, 6, 6, 6),
                      leading: Icon(
                        scan.verdict.icon,
                        color: scan.verdict.color,
                      ),
                      title: Text(
                        scan.content,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        '${scan.verdict.label}${scan.createdAt == null ? '' : ' · ${_date(scan.createdAt)}'}',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: 'Delete',
                        onPressed: () => _delete(scan),
                      ),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              ResultScreen(result: scan, api: widget.api),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
