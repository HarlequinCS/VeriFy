import 'package:flutter/material.dart';

import '../glass.dart';

import '../models/scan_result.dart';
import '../services/api_client.dart';
import '../settings.dart';

class TrendingTab extends StatefulWidget {
  const TrendingTab({super.key, required this.api});

  final ApiClient api;

  @override
  State<TrendingTab> createState() => _TrendingTabState();
}

class _TrendingTabState extends State<TrendingTab> {
  late Future<Trending> _trending = widget.api.trending();

  void _reload() => setState(() {
    _trending = widget.api.trending();
  });

  @override
  Widget build(BuildContext context) {
    final heading = Theme.of(context).textTheme.titleMedium;
    return FutureBuilder<Trending>(
      future: _trending,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${snapshot.error}', textAlign: TextAlign.center),
                TextButton(
                  onPressed: _reload,
                  child: Text(context.tr('Try again', 'Cuba lagi')),
                ),
              ],
            ),
          );
        }
        final data = snapshot.data!;
        return ListView(
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            PageTitle(context.tr('Trending', 'Trend')),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Glass(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        context.tr(
                          'Reported in the last 30 days',
                          'Dilaporkan dalam 30 hari lalu',
                        ),
                        style: heading,
                      ),
                      if (data.types.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Text(
                            context.tr(
                              'No scams have been reported yet.',
                              'Belum ada scam yang dilaporkan.',
                            ),
                          ),
                        ),
                      for (final entry in data.types.entries)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(scamTypeLabel(context, entry.key)),
                          trailing: Text('${entry.value}', style: heading),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (data.domains.isNotEmpty) ...[
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Glass(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          context.tr(
                            'Websites reported by several users',
                            'Laman web dilaporkan oleh beberapa pengguna',
                          ),
                          style: heading,
                        ),
                        for (final entry in data.domains.entries)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.public_off),
                            title: Text(entry.key),
                            trailing: Text('${entry.value}', style: heading),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
