import 'package:flutter/material.dart';

import '../glass.dart';
import '../links.dart';
import '../services/auth_service.dart';
import '../settings.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.auth});

  final AuthService auth;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _registering = false;
  bool _agreed = false;
  bool _hidden = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) =>
      RegExp(r'^\S+@\S+\.\S+$').hasMatch(value?.trim() ?? '')
      ? null
      : context.tr(
          'Enter a valid email address.',
          'Masukkan alamat e-mel yang sah.',
        );

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return context.tr('Enter your password.', 'Masukkan kata laluan anda.');
    }
    if (_registering && value.length < 8) {
      return context.tr(
        'Use at least 8 characters.',
        'Gunakan sekurang-kurangnya 8 aksara.',
      );
    }
    return null;
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _submit() {
    if (_busy || !_form.currentState!.validate()) return;
    if (_registering && !_agreed) {
      setState(
        () => _error = context.tr(
          'Please agree to the terms and privacy policy first.',
          'Sila bersetuju dengan terma dan dasar privasi dahulu.',
        ),
      );
      return;
    }
    final email = _email.text.trim();
    _run(
      () => _registering
          ? widget.auth.register(email, _password.text)
          : widget.auth.signIn(email, _password.text),
    );
  }

  void _reset() {
    final problem = _validateEmail(_email.text);
    if (problem != null) {
      setState(
        () => _error = context.tr(
          'Enter your email above first.',
          'Masukkan e-mel anda di atas dahulu.',
        ),
      );
      return;
    }
    _run(() async {
      await widget.auth.resetPassword(_email.text.trim());
      if (!mounted) return;
      showMessage(
        context,
        context.tr(
          'If this email has an account, a reset link is on its way.',
          'Jika e-mel ini mempunyai akaun, pautan tetapan semula sedang dihantar.',
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return WavePage(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Glass(
          radius: 32,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: Brand(size: 62)),
                  const SizedBox(height: 16),
                  Text(
                    context.tr(
                      'Check suspicious messages and links',
                      'Semak mesej dan pautan yang mencurigakan',
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    decoration: InputDecoration(
                      labelText: context.tr('Email', 'E-mel'),
                      prefixIcon: const Icon(Icons.mail_outline_rounded),
                    ),
                    validator: _validateEmail,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _password,
                    obscureText: _hidden,
                    autofillHints: [
                      _registering
                          ? AutofillHints.newPassword
                          : AutofillHints.password,
                    ],
                    decoration: InputDecoration(
                      labelText: context.tr('Password', 'Kata laluan'),
                      prefixIcon: const Icon(Icons.lock_outline_rounded),
                      suffixIcon: IconButton(
                        tooltip: _hidden
                            ? context.tr('Show password', 'Tunjuk kata laluan')
                            : context.tr(
                                'Hide password',
                                'Sembunyi kata laluan',
                              ),
                        icon: Icon(
                          _hidden ? Icons.visibility : Icons.visibility_off,
                        ),
                        onPressed: () => setState(() => _hidden = !_hidden),
                      ),
                    ),
                    validator: _validatePassword,
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  if (_registering) ...[
                    const SizedBox(height: 8),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: _agreed,
                      onChanged: (value) =>
                          setState(() => _agreed = value ?? false),
                      title: Text(
                        context.tr(
                          'I agree to the terms and privacy policy',
                          'Saya bersetuju dengan terma dan dasar privasi',
                        ),
                      ),
                    ),
                    Wrap(
                      children: [
                        TextButton(
                          onPressed: () => openLink(context, webPage('terms')),
                          child: Text(context.tr('Read terms', 'Baca terma')),
                        ),
                        TextButton(
                          onPressed: () =>
                              openLink(context, webPage('privacy')),
                          child: Text(
                            context.tr(
                              'Read privacy policy',
                              'Baca dasar privasi',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        _error!,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _busy ? null : _submit,
                    child: Text(
                      _registering
                          ? context.tr('Create account', 'Cipta akaun')
                          : context.tr('Log in', 'Log masuk'),
                    ),
                  ),
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => setState(() {
                            _registering = !_registering;
                            _error = null;
                          }),
                    child: Text(
                      _registering
                          ? context.tr(
                              'I already have an account',
                              'Saya sudah ada akaun',
                            )
                          : context.tr(
                              'Create a new account',
                              'Cipta akaun baharu',
                            ),
                    ),
                  ),
                  if (!_registering)
                    TextButton(
                      onPressed: _busy ? null : _reset,
                      child: Text(
                        context.tr('Forgot password?', 'Lupa kata laluan?'),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
