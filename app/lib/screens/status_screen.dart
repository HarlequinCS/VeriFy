import 'package:flutter/material.dart';

import '../services/api_client.dart';

/// Phase 1 connection check. Replaced by the login screen in Phase 2.
class StatusScreen extends StatefulWidget {
  const StatusScreen({
    super.key,
    required this.api,
    required this.firebaseReady,
  });

  final ApiClient api;
  final bool firebaseReady;

  @override
  State<StatusScreen> createState() => _StatusScreenState();
}

class _StatusScreenState extends State<StatusScreen> {
  late Future<ApiHealth> _health = widget.api.health();

  void _retry() {
    setState(() {
      _health = widget.api.health();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('VeriFy')),
      body: FutureBuilder<ApiHealth>(
        future: _health,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final health = snapshot.data;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _StatusTile('Laravel API', health?.reachable ?? false),
              _StatusTile('MySQL database', health?.database ?? false),
              _StatusTile('Firebase setup', widget.firebaseReady),
              const SizedBox(height: 16),
              FilledButton(onPressed: _retry, child: const Text('Check again')),
            ],
          );
        },
      ),
    );
  }
}

class _StatusTile extends StatelessWidget {
  const _StatusTile(this.label, this.ok);

  final String label;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        ok ? Icons.check_circle : Icons.error,
        color: ok ? Colors.green : Theme.of(context).colorScheme.error,
      ),
      title: Text(label),
      subtitle: Text(ok ? 'Ready' : 'Not available'),
    );
  }
}
