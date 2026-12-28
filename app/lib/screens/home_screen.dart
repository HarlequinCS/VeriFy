import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../glass.dart';
import '../services/auth_service.dart';
import '../services/services.dart';
import '../settings.dart';
import 'help_screen.dart';
import 'history_tab.dart';
import 'learn_tab.dart';
import 'profile_tab.dart';
import 'scan_tab.dart';
import 'trending_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.user, required this.services});

  final AuthUser user;
  final Services services;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  Services get _services => widget.services;

  @override
  void initState() {
    super.initState();
    _services.share.addListener(_openShared);
  }

  @override
  void dispose() {
    _services.share.removeListener(_openShared);
    super.dispose();
  }

  /// The Scan tab takes the shared item itself.
  void _openShared() {
    if (_services.share.value == null) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
    setState(() => _tab = 0);
  }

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
                  child: IconButton(
                    icon: const Icon(Icons.support_rounded, size: 25),
                    tooltip: context.tr('Help', 'Bantuan'),
                    onPressed: () => openPage(context, const HelpScreen()),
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
                  child: ScanTab(services: _services, user: widget.user),
                ),
                if (_tab == 1)
                  HistoryTab(
                    uid: widget.user.uid,
                    history: _services.history,
                    api: _services.api,
                  ),
                if (_tab == 2) LearnTab(api: _services.api),
                if (_tab == 3) TrendingTab(api: _services.api),
                if (_tab == 4)
                  ProfileTab(user: widget.user, services: _services),
              ],
            ),
          ),
          if (MediaQuery.viewInsetsOf(context).bottom == 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(17, 8, 17, 12),
              child: GlassSelector(
                selected: _tab,
                labels: [
                  context.tr('Scan', 'Imbas'),
                  context.tr('History', 'Sejarah'),
                  context.tr('Learn', 'Belajar'),
                  context.tr('Trending', 'Trend'),
                  context.tr('Profile', 'Profil'),
                ],
                icons: const [
                  CupertinoIcons.viewfinder,
                  CupertinoIcons.clock,
                  CupertinoIcons.book,
                  Icons.trending_up_rounded,
                  CupertinoIcons.person,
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
