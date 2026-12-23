import 'package:flutter/material.dart';

import '../glass.dart';

import '../models/scan_result.dart';
import '../services/api_client.dart';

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
                TextButton(onPressed: _reload, child: const Text('Try again')),
              ],
            ),
          );
        }
        final data = snapshot.data!;
        return ListView(
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            const PageTitle('Trending'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Glass(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Reported in the last 30 days', style: heading),
                      if (data.types.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Text('No scams have been reported yet.'),
                        ),
                      for (final entry in data.types.entries)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(scamTypes[entry.key] ?? 'Other'),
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
                          'Websites reported by several users',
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
