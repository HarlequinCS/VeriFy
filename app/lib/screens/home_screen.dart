import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../glass.dart';

import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/history_service.dart';
import '../services/image_text_reader.dart';
import 'history_tab.dart';
import 'scan_tab.dart';
import 'trending_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.user,
    required this.auth,
    required this.api,
    required this.history,
    required this.images,
  });

  final AuthUser user;
  final AuthService auth;
  final ApiClient api;
  final HistoryService history;
  final ImageTextReader images;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).height < 700;
    return WavePage(
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(22, compact ? 4 : 12, 20, 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Brand(),
                Glass(
                  radius: 28,
                  child: PopupMenuButton<void>(
                    icon: const Icon(CupertinoIcons.person, size: 25),
                    tooltip: 'Account',
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        enabled: false,
                        child: Text(widget.user.email),
                      ),
                      PopupMenuItem(
                        onTap: widget.auth.signOut,
                        child: const Text('Log out'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Offstage(
                  offstage: _tab != 0,
                  child: ScanTab(api: widget.api, images: widget.images),
                ),
                if (_tab == 1)
                  HistoryTab(
                    uid: widget.user.uid,
                    history: widget.history,
                    api: widget.api,
                  ),
                if (_tab == 2) TrendingTab(api: widget.api),
              ],
            ),
          ),
          if (MediaQuery.viewInsetsOf(context).bottom == 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(17, 8, 17, 12),
              child: GlassSelector(
                selected: _tab,
                labels: const ['Scan', 'History', 'Trending'],
                icons: const [
                  CupertinoIcons.viewfinder,
                  CupertinoIcons.clock,
                  Icons.trending_up_rounded,
                ],
                onChanged: (tab) {
                  FocusScope.of(context).unfocus();
                  setState(() => _tab = tab);
                },
              ),
            ),
        ],
      ),
    );
  }
}
