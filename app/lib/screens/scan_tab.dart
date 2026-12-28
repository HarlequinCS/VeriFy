import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../glass.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/services.dart';
import '../settings.dart';
import 'result_screen.dart';
import 'verify_email_screen.dart';

enum _Mode { message, link, image }

const _maxMessage = 5000;

class ScanTab extends StatefulWidget {
  const ScanTab({super.key, required this.services, required this.user});

  final Services services;
  final AuthUser user;

  @override
  State<ScanTab> createState() => _ScanTabState();
}

class _ScanTabState extends State<ScanTab> {
  final _input = TextEditingController();
  _Mode _mode = _Mode.message;
  bool _busy = false;
  bool _fromImage = false;
  String? _error;
  Map<String, CheckLimit> _limits = const {};
  late final AppLifecycleListener _lifecycle;

  ApiClient get _api => widget.services.api;

  bool get _isLink => _mode == _Mode.link;

  /// Text read from an image counts as an image check.
  String get _limitType => _isLink
      ? 'link'
      : _mode == _Mode.image || _fromImage
      ? 'image'
      : 'message';

  String get _malayType => switch (_limitType) {
    'link' => 'pautan',
    'image' => 'imej',
    _ => 'mesej',
  };

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _loadLimits);
    _loadLimits();
    widget.services.share.addListener(_takeShared);
    WidgetsBinding.instance.addPostFrameCallback((_) => _takeShared());
  }

  /// Fills in what another app shared. Nothing is sent until "Check now".
  void _takeShared() {
    if (!mounted || _busy) return;
    final item = widget.services.share.take();
    if (item?.text case final text?) {
      final link = RegExp(r'^https?://\S+$').hasMatch(text);
      _input.text = text.characters.take(_maxMessage).toString();
      setState(() {
        _mode = link ? _Mode.link : _Mode.message;
        _fromImage = false;
        _error = null;
      });
    } else if (item?.imagePath case final path?) {
      _useImage(() => widget.services.images.readFile(path));
    }
  }

  Future<void> _loadLimits() async {
    try {
      final limits = await _api.limits();
      if (mounted) setState(() => _limits = limits);
    } on ApiException {
      // Only a hint: the server still enforces the limits.
      if (mounted) setState(() => _limits = const {});
    }
  }

  @override
  void dispose() {
    widget.services.share.removeListener(_takeShared);
    _lifecycle.dispose();
    _input.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted || data?.text == null) return;
    _input.text = data!.text!;
    setState(() => _fromImage = false);
  }

  void _clear() {
    _input.clear();
    setState(() {
      _fromImage = false;
      _error = null;
    });
  }

  Future<void> _readImage({required bool fromCamera}) =>
      _useImage(() => widget.services.images.read(fromCamera: fromCamera));

  Future<void> _useImage(Future<String?> Function() read) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final text = await read();
      if (!mounted || text == null) return;
      if (text.isEmpty) {
        setState(
          () => _error = context.tr(
            'No text was found. Try a clearer or larger image.',
            'Tiada teks ditemui. Cuba imej yang lebih jelas atau besar.',
          ),
        );
        return;
      }
      _input.text = text.characters.take(_maxMessage).toString();
      setState(() {
        _mode = _Mode.message;
        _fromImage = true;
      });
    } on Exception {
      if (mounted) {
        setState(
          () => _error = context.tr(
            "Couldn't read that image. Try another one.",
            'Imej itu tidak dapat dibaca. Cuba imej lain.',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _scan() async {
    final text = _input.text.trim();
    if (text.isEmpty) {
      setState(
        () => _error = _isLink
            ? context.tr('Enter a link first.', 'Masukkan pautan dahulu.')
            : context.tr('Enter a message first.', 'Masukkan mesej dahulu.'),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = _isLink
          ? await _api.scanUrl(text)
          : await _api.scanMessage(text, fromImage: _fromImage);
      if (!mounted) return;
      _loadLimits();
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ResultScreen(result: result, api: _api),
        ),
      );
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
      _loadLimits();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).height < 700;
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(20, compact ? 4 : 20, 20, 12),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: compact ? 550 : 315),
            child: Text(
              context.tr('Check for scams', 'Semak scam'),
              style: TextStyle(
                fontSize: compact ? 34 : 50,
                height: 1.02,
                letterSpacing: -1.9,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        SizedBox(height: compact ? 12 : 26),
        GlassSelector(
          selected: _mode.index,
          labels: [
            context.tr('Message', 'Mesej'),
            context.tr('Link', 'Pautan'),
            context.tr('Image', 'Imej'),
          ],
          onChanged: _busy
              ? null
              : (index) {
                  FocusScope.of(context).unfocus();
                  setState(() {
                    _mode = _Mode.values[index];
                    _error = null;
                  });
                },
        ),
        if (_limits[_limitType] case final limit?)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              limit.remaining == 0
                  ? context.tr(
                      'No $_limitType checks left today. Resets at midnight.',
                      'Tiada lagi semakan $_malayType hari ini. Ditetapkan '
                          'semula pada tengah malam.',
                    )
                  : context.tr(
                      '${limit.remaining} of ${limit.limit} $_limitType checks '
                          'left today',
                      'Baki ${limit.remaining} daripada ${limit.limit} semakan '
                          '$_malayType hari ini',
                    ),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: limit.remaining == 0
                    ? Theme.of(context).colorScheme.error
                    : null,
              ),
            ),
          ),
        SizedBox(height: compact ? 12 : 22),
        ...(!widget.user.emailVerified
            ? _verifyFirst()
            : _mode == _Mode.image
            ? _imageInput()
            : _textInput()),
      ],
    );
  }

  List<Widget> _verifyFirst() => [
    Panel(
      title: context.tr('Verify your email', 'Sahkan e-mel anda'),
      children: [
        Text(
          context.tr(
            'Open the link we sent to ${widget.user.email} to start checking.',
            'Buka pautan yang dihantar ke ${widget.user.email} untuk mula '
                'menyemak.',
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () => openPage(
            context,
            VerifyEmailScreen(
              auth: widget.services.auth,
              email: widget.user.email,
            ),
          ),
          child: Text(context.tr('Continue', 'Teruskan')),
        ),
      ],
    ),
  ];

  List<Widget> _imageInput() {
    final theme = Theme.of(context);
    return [
      Text(
        context.tr(
          'Choose a screenshot or photo of the message. You can check the text '
              'before it is sent.',
          'Pilih tangkapan skrin atau foto mesej. Anda boleh semak teksnya '
              'sebelum dihantar.',
        ),
      ),
      const SizedBox(height: 16),
      FilledButton.icon(
        onPressed: _busy ? null : () => _readImage(fromCamera: false),
        icon: const Icon(Icons.photo_library),
        label: Text(context.tr('Choose image', 'Pilih imej')),
      ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: _busy ? null : () => _readImage(fromCamera: true),
        icon: const Icon(Icons.photo_camera),
        label: Text(context.tr('Take photo', 'Ambil foto')),
      ),
      if (_busy)
        const Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        ),
      if (_error != null)
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Text(
            _error!,
            style: TextStyle(color: theme.colorScheme.error),
          ),
        ),
      const SizedBox(height: 16),
      Text(
        context.tr(
          'The image is read on your phone and is not uploaded. VeriFy checks '
              'the words, not whether a photo or receipt is genuine.',
          'Imej dibaca pada telefon anda dan tidak dimuat naik. VeriFy '
              'menyemak perkataan, bukan ketulenan foto atau resit.',
        ),
        style: theme.textTheme.bodySmall,
      ),
    ];
  }

  List<Widget> _textInput() {
    return [
      if (_fromImage && !_isLink)
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Text(
            context.tr(
              'Text read from your image. Fix any mistakes, especially in '
                  'links, and remove private details.',
              'Teks dibaca daripada imej anda. Betulkan kesilapan, terutamanya '
                  'pada pautan, dan buang butiran peribadi.',
            ),
          ),
        ),
      Glass(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _input,
                enabled: !_busy,
                style: const TextStyle(
                  fontSize: 19,
                  height: 1.3,
                  letterSpacing: -.35,
                ),
                minLines: _isLink
                    ? 2
                    : MediaQuery.sizeOf(context).height < 700
                    ? 3
                    : 4,
                maxLines: _isLink ? 3 : 12,
                maxLength: _isLink ? 2048 : _maxMessage,
                keyboardType: _isLink
                    ? TextInputType.url
                    : TextInputType.multiline,
                decoration: InputDecoration(
                  isCollapsed: true,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  hintText: _isLink
                      ? context.tr('Paste the link', 'Tampal pautan')
                      : context.tr('Paste the message', 'Tampal mesej'),
                  errorText: _error,
                  errorMaxLines: 4,
                ),
              ),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: _busy ? null : _paste,
                    icon: const Icon(Icons.content_paste_rounded, size: 18),
                    label: Text(context.tr('Paste', 'Tampal')),
                    style: TextButton.styleFrom(
                      backgroundColor: isDark(context)
                          ? Colors.white12
                          : Colors.white70,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _busy ? null : _clear,
                    icon: const Icon(Icons.clear, size: 18),
                    label: Text(context.tr('Clear', 'Kosongkan')),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 18),
      FilledButton(
        onPressed: _busy ? null : _scan,
        child: _busy
            ? const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Row(
                children: [
                  const SizedBox(width: 24),
                  Expanded(
                    child: Text(
                      context.tr('Check now', 'Semak sekarang'),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const Icon(Icons.arrow_forward_rounded),
                ],
              ),
      ),
      const SizedBox(height: 16),
      Glass(
        radius: 18,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            context.tr(
              'VeriFy hides phone, IC and account numbers before sending text '
                  'to AI. Remove names and other private details first.',
              'VeriFy menyembunyikan nombor telefon, kad pengenalan dan akaun '
                  'sebelum menghantar teks ke AI. Buang nama dan butiran '
                  'peribadi lain dahulu.',
            ),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ),
    ];
  }
}
