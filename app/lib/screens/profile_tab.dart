import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';

import '../glass.dart';
import '../links.dart';
import '../models/profile.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/history_service.dart';
import '../services/services.dart';
import '../settings.dart';
import 'help_screen.dart';
import 'settings_screen.dart';

class Avatar extends StatelessWidget {
  const Avatar(this.code, {super.key, this.size = 72});

  final String code;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = avatars[code] ?? avatars['shield']!;
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: color,
      child: Icon(icon, size: size * .55, color: Colors.white),
    );
  }
}

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key, required this.user, required this.services});

  final AuthUser user;
  final Services services;

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  Profile? _profile;
  HistoryStats? _stats;
  String? _error;
  bool _exporting = false;

  Services get _services => widget.services;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    await Future.wait([
      _services.api
          .profile()
          .then((profile) {
            if (mounted) setState(() => _profile = profile);
          })
          .onError<ApiException>((e, _) {
            if (mounted) setState(() => _error = e.message);
          }),
      _services.history
          .stats(widget.user.uid)
          .then((stats) {
            if (mounted) setState(() => _stats = stats);
          })
          .onError<Exception>((_, _) {
            // The numbers simply stay as a dash, for example when offline.
          }),
    ]);
  }

  Future<void> _edit() async {
    final saved = await Navigator.of(context).push(
      MaterialPageRoute<Profile>(
        builder: (_) =>
            EditProfileScreen(api: _services.api, profile: _profile!),
      ),
    );
    if (saved != null && mounted) setState(() => _profile = saved);
  }

  Future<void> _export() async {
    setState(() => _exporting = true);
    try {
      final account = await _services.api.exportAccount();
      final history = await _services.history.export(widget.user.uid);
      final text = const JsonEncoder.withIndent(
        '  ',
      ).convert({'email': widget.user.email, ...account, 'history': history});
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(utf8.encode(text), mimeType: 'application/json'),
          ],
          fileNameOverrides: ['verify-data.json'],
        ),
      );
    } on Exception catch (e) {
      if (!mounted) return;
      showMessage(
        context,
        e is ApiException
            ? e.message
            : context.tr(
                "Couldn't prepare your data. Please try again.",
                'Data anda tidak dapat disediakan. Sila cuba lagi.',
              ),
      );
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _logOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.tr('Log out of VeriFy?', 'Log keluar VeriFy?')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.tr('Cancel', 'Batal')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.tr('Log out', 'Log keluar')),
          ),
        ],
      ),
    );
    if (confirmed == true) await _services.auth.signOut();
  }

  Future<void> _about() async {
    final info = await PackageInfo.fromPlatform();
    if (!mounted) return;
    showAboutDialog(
      context: context,
      applicationName: 'VeriFy',
      applicationVersion: info.version,
      children: [
        Text(
          context.tr(
            'A student project that helps people in Malaysia spot scam '
                'messages and links.',
            'Projek pelajar yang membantu orang ramai di Malaysia mengesan '
                'mesej dan pautan scam.',
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profile = _profile;
    final joined = widget.user.createdAt;
    return ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        PageTitle(context.tr('Profile', 'Profil')),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Panel(
                children: [
                  Row(
                    children: [
                      Avatar(profile?.avatar ?? 'shield'),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile?.name ??
                                  context.tr('VeriFy user', 'Pengguna VeriFy'),
                              style: theme.textTheme.titleMedium,
                            ),
                            Text(widget.user.email),
                            if (joined != null)
                              Text(
                                context.tr('Joined ', 'Sertai ') +
                                    MaterialLocalizations.of(context)
                                        .formatMediumDate(joined.toLocal()),
                                style: theme.textTheme.bodySmall,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_error != null) ...[
                    Text(
                      _error!,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                    TextButton(
                      onPressed: _load,
                      child: Text(context.tr('Try again', 'Cuba lagi')),
                    ),
                  ] else
                    OutlinedButton(
                      onPressed: profile == null ? null : _edit,
                      child: Text(context.tr('Edit profile', 'Sunting profil')),
                    ),
                ],
              ),
              Panel(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Stat(
                        _stats?.total,
                        context.tr('Saved checks', 'Semakan disimpan'),
                      ),
                      _Stat(
                        _stats?.scams,
                        context.tr('Scams found', 'Scam ditemui'),
                      ),
                      _Stat(
                        profile?.reports,
                        context.tr('Reports sent', 'Laporan dihantar'),
                      ),
                    ],
                  ),
                ],
              ),
              Panel(
                title: context.tr('Badges', 'Lencana'),
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (earned, icon, label) in [
                        (
                          (_stats?.total ?? 0) >= 1,
                          Icons.flag_rounded,
                          context.tr('First check', 'Semakan pertama'),
                        ),
                        (
                          (_stats?.total ?? 0) >= 10,
                          Icons.verified_rounded,
                          context.tr('10 checks', '10 semakan'),
                        ),
                        (
                          (_stats?.scams ?? 0) >= 1,
                          Icons.gpp_good_rounded,
                          context.tr('Scam spotter', 'Pengesan scam'),
                        ),
                        (
                          (profile?.reports ?? 0) >= 1,
                          Icons.volunteer_activism_rounded,
                          context.tr('Community helper', 'Pembantu komuniti'),
                        ),
                        (
                          profile?.quizBest == 100,
                          Icons.school_rounded,
                          context.tr('Scam smart', 'Bijak scam'),
                        ),
                      ])
                        Chip(
                          avatar: Icon(
                            earned ? icon : Icons.lock_outline_rounded,
                            size: 18,
                          ),
                          label: Text(label),
                          backgroundColor: earned
                              ? theme.colorScheme.primaryContainer
                              : Colors.transparent,
                        ),
                    ],
                  ),
                ],
              ),
              Panel(
                children: [
                  _Item(
                    Icons.tune_rounded,
                    context.tr('Settings', 'Tetapan'),
                    () => openPage(context, const SettingsScreen()),
                  ),
                  _Item(
                    Icons.alternate_email_rounded,
                    context.tr('Change email', 'Tukar e-mel'),
                    () => openPage(
                      context,
                      ChangeEmailScreen(
                        auth: _services.auth,
                        email: widget.user.email,
                      ),
                    ),
                  ),
                  _Item(
                    Icons.key_rounded,
                    context.tr('Change password', 'Tukar kata laluan'),
                    () => openPage(
                      context,
                      ChangePasswordScreen(auth: _services.auth),
                    ),
                  ),
                  _Item(
                    Icons.support_rounded,
                    context.tr('Get help', 'Dapatkan bantuan'),
                    () => openPage(context, const HelpScreen()),
                  ),
                  _Item(
                    Icons.privacy_tip_outlined,
                    context.tr('Privacy policy', 'Dasar privasi'),
                    () => openLink(context, webPage('privacy')),
                  ),
                  _Item(
                    Icons.description_outlined,
                    context.tr('Terms of use', 'Terma penggunaan'),
                    () => openLink(context, webPage('terms')),
                  ),
                  _Item(
                    Icons.info_outline_rounded,
                    context.tr('About VeriFy', 'Tentang VeriFy'),
                    _about,
                  ),
                ],
              ),
              Panel(
                children: [
                  _Item(
                    Icons.download_rounded,
                    context.tr('Download my data', 'Muat turun data saya'),
                    _exporting ? null : _export,
                  ),
                  _Item(
                    Icons.logout_rounded,
                    context.tr('Log out', 'Log keluar'),
                    _logOut,
                  ),
                  _Item(
                    Icons.delete_forever_outlined,
                    context.tr('Delete account', 'Padam akaun'),
                    () => openPage(
                      context,
                      DeleteAccountScreen(services: _services),
                    ),
                    color: theme.colorScheme.error,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.value, this.label);

  final int? value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(
          value?.toString() ?? '–',
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    ),
  );
}

class _Item extends StatelessWidget {
  const _Item(this.icon, this.label, this.onTap, {this.color});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon, color: color),
    title: Text(label, style: TextStyle(color: color)),
    onTap: onTap,
  );
}

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({
    super.key,
    required this.api,
    required this.profile,
  });

  final ApiClient api;
  final Profile profile;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final _name = TextEditingController(text: widget.profile.name);
  late String _avatar = widget.profile.avatar;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final name = _name.text.trim();
    try {
      final saved = await widget.api.saveProfile(
        name: name.isEmpty ? null : name,
        avatar: _avatar,
      );
      if (mounted) Navigator.of(context).pop(saved);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      showMessage(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) => SubPage(
    title: context.tr('Edit profile', 'Sunting profil'),
    children: [
      Panel(
        children: [
          TextField(
            controller: _name,
            maxLength: 50,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: context.tr('Display name', 'Nama paparan'),
            ),
          ),
          const SizedBox(height: 8),
          Text(context.tr('Picture', 'Gambar')),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final code in avatars.keys)
                Semantics(
                  button: true,
                  selected: code == _avatar,
                  label: code,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => setState(() => _avatar = code),
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          width: 3,
                          color: code == _avatar
                              ? Theme.of(context).colorScheme.primary
                              : Colors.transparent,
                        ),
                      ),
                      child: Avatar(code, size: 52),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      FilledButton(
        onPressed: _busy ? null : _save,
        child: Text(context.tr('Save', 'Simpan')),
      ),
    ],
  );
}

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key, required this.auth});

  final AuthService auth;

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _current = TextEditingController();
  final _replacement = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _replacement.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_replacement.text.length < 8) {
      setState(
        () => _error = context.tr(
          'Use at least 8 characters.',
          'Gunakan sekurang-kurangnya 8 aksara.',
        ),
      );
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.auth.changePassword(_current.text, _replacement.text);
      if (!mounted) return;
      showMessage(
        context,
        context.tr('Password changed.', 'Kata laluan ditukar.'),
      );
      Navigator.of(context).pop();
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => SubPage(
    title: context.tr('Change password', 'Tukar kata laluan'),
    children: [
      Panel(
        children: [
          TextField(
            controller: _current,
            obscureText: true,
            decoration: InputDecoration(
              labelText: context.tr('Current password', 'Kata laluan semasa'),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _replacement,
            obscureText: true,
            decoration: InputDecoration(
              labelText: context.tr('New password', 'Kata laluan baharu'),
              errorText: _error,
              errorMaxLines: 3,
            ),
          ),
        ],
      ),
      FilledButton(
        onPressed: _busy ? null : _save,
        child: Text(context.tr('Change password', 'Tukar kata laluan')),
      ),
    ],
  );
}

class ChangeEmailScreen extends StatefulWidget {
  const ChangeEmailScreen({super.key, required this.auth, required this.email});

  final AuthService auth;
  final String email;

  @override
  State<ChangeEmailScreen> createState() => _ChangeEmailScreenState();
}

class _ChangeEmailScreenState extends State<ChangeEmailScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;
  String? _sentTo;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final email = _email.text.trim();
    if (email.toLowerCase() == widget.email.toLowerCase()) {
      setState(
        () => _error = context.tr(
          'This is already your email.',
          'Ini sudah menjadi e-mel anda.',
        ),
      );
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.auth.changeEmail(_password.text, email);
      if (mounted) setState(() => _sentTo = email);
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _logInAgain() async {
    final navigator = Navigator.of(context);
    await widget.auth.signOut();
    navigator.popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) => SubPage(
    title: context.tr('Change email', 'Tukar e-mel'),
    children: _sentTo == null ? _form() : _sent(_sentTo!),
  );

  List<Widget> _form() => [
    Panel(
      children: [
        Text(
          context.tr(
            'Your email now: ${widget.email}',
            'E-mel anda sekarang: ${widget.email}',
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: context.tr('New email', 'E-mel baharu'),
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _password,
          obscureText: true,
          decoration: InputDecoration(
            labelText: context.tr('Current password', 'Kata laluan semasa'),
            errorText: _error,
            errorMaxLines: 3,
          ),
        ),
      ],
    ),
    FilledButton(
      onPressed: _busy ? null : _send,
      child: Text(context.tr('Send the link', 'Hantar pautan')),
    ),
  ];

  // The wording also fits an address that already has an account, because
  // Firebase does not reveal that.
  List<Widget> _sent(String email) => [
    Panel(
      title: context.tr('Check your new email', 'Semak e-mel baharu anda'),
      children: [
        Text(
          context.tr(
            'If $email can be used, we sent it a link. Open the link, then '
                'log in with your new email and the same password.\n\n'
                'Your email stays the same until you open it. If nothing '
                'arrives, check your spam folder or try another address.',
            'Jika $email boleh digunakan, kami telah menghantar pautan. Buka '
                'pautan itu, kemudian log masuk dengan e-mel baharu dan kata '
                'laluan yang sama.\n\n'
                'E-mel anda kekal sama sehingga pautan dibuka. Jika tiada '
                'e-mel, semak folder spam atau cuba alamat lain.',
          ),
        ),
      ],
    ),
    FilledButton(
      onPressed: _logInAgain,
      child: Text(context.tr("I've opened the link", 'Saya sudah buka pautan')),
    ),
  ];
}

class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key, required this.services});

  final Services services;

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final navigator = Navigator.of(context);
    try {
      await widget.services.auth.confirmPassword(_password.text);
      await widget.services.api.deleteAccountData();
      await widget.services.auth.deleteLogin();
      navigator.popUntil((route) => route.isFirst);
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => SubPage(
    title: context.tr('Delete account', 'Padam akaun'),
    children: [
      Panel(
        children: [
          Text(
            context.tr(
              'This permanently deletes your login, profile, history and '
                  "reports. You can't undo it.",
              'Ini memadam log masuk, profil, sejarah dan laporan anda secara '
                  'kekal. Ia tidak boleh dibatalkan.',
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _password,
            obscureText: true,
            decoration: InputDecoration(
              labelText: context.tr(
                'Enter your password to confirm',
                'Masukkan kata laluan untuk sahkan',
              ),
              errorText: _error,
              errorMaxLines: 3,
            ),
          ),
        ],
      ),
      FilledButton(
        onPressed: _busy ? null : _delete,
        child: Text(
          _busy
              ? context.tr('Deleting…', 'Sedang memadam…')
              : context.tr('Delete my account', 'Padam akaun saya'),
        ),
      ),
    ],
  );
}
