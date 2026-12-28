import 'package:flutter/material.dart';

import '../glass.dart';
import '../services/auth_service.dart';
import '../settings.dart';

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key, required this.auth, required this.email});

  final AuthService auth;
  final String email;

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } on AuthFailure catch (e) {
      if (mounted) showMessage(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _check() => _run(() async {
    final verified = await widget.auth.checkVerified();
    if (!mounted) return;
    showMessage(
      context,
      verified
          ? context.tr('Your email is verified.', 'E-mel anda telah disahkan.')
          : context.tr(
              "It isn't verified yet. Open the link in the email first.",
              'Ia belum disahkan. Buka pautan dalam e-mel dahulu.',
            ),
    );
    if (verified) Navigator.of(context).pop();
  });

  Future<void> _resend() => _run(() async {
    await widget.auth.sendVerification();
    if (!mounted) return;
    showMessage(context, context.tr('Email sent.', 'E-mel dihantar.'));
  });

  @override
  Widget build(BuildContext context) => SubPage(
    title: context.tr('Verify your email', 'Sahkan e-mel anda'),
    children: [
      Panel(
        children: [
          Text(
            context.tr(
              'We sent a link to ${widget.email}. Open it, then come back here. '
                  "If you can't find it, check your spam folder.",
              'Kami telah menghantar pautan ke ${widget.email}. Buka pautan '
                  'itu, kemudian kembali ke sini. Jika tiada, semak folder spam.',
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _busy ? null : _check,
            child: Text(
              context.tr("I've opened the link", 'Saya sudah buka pautan'),
            ),
          ),
          TextButton(
            onPressed: _busy ? null : _resend,
            child: Text(context.tr('Send it again', 'Hantar semula')),
          ),
        ],
      ),
    ],
  );
}
