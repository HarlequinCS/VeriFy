import 'package:flutter/material.dart';

import '../glass.dart';

import 'package:flutter/services.dart';

import '../services/api_client.dart';
import '../services/image_text_reader.dart';
import 'result_screen.dart';

enum _Mode { message, link, image }

const _maxMessage = 5000;

class ScanTab extends StatefulWidget {
  const ScanTab({super.key, required this.api, required this.images});

  final ApiClient api;
  final ImageTextReader images;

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

  bool get _isLink => _mode == _Mode.link;

  /// Text read from an image counts as an image check.
  String get _limitType => _isLink
      ? 'link'
      : _mode == _Mode.image || _fromImage
      ? 'image'
      : 'message';

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _loadLimits);
    _loadLimits();
  }

  Future<void> _loadLimits() async {
    try {
      final limits = await widget.api.limits();
      if (mounted) setState(() => _limits = limits);
    } on ApiException {
      // Only a hint: the server still enforces the limits.
      if (mounted) setState(() => _limits = const {});
    }
  }

  @override
  void dispose() {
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

  Future<void> _readImage({required bool fromCamera}) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final text = await widget.images.read(fromCamera: fromCamera);
      if (!mounted || text == null) return;
      if (text.isEmpty) {
        setState(
          () => _error = 'No text was found. Try a clearer or larger image.',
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
        setState(() => _error = "Couldn't read that image. Try another one.");
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _scan() async {
    final text = _input.text.trim();
    if (text.isEmpty) {
      setState(
        () =>
            _error = _isLink ? 'Enter a link first.' : 'Enter a message first.',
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
          ? await widget.api.scanUrl(text)
          : await widget.api.scanMessage(text, fromImage: _fromImage);
      if (!mounted) return;
      _loadLimits();
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ResultScreen(result: result, api: widget.api),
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
              'Check for scams',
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
          labels: const ['Message', 'Link', 'Image'],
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
                  ? 'No $_limitType checks left today. Resets at midnight.'
                  : '${limit.remaining} of ${limit.limit} $_limitType checks '
                        'left today',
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
        ...(_mode == _Mode.image ? _imageInput() : _textInput()),
      ],
    );
  }

  List<Widget> _imageInput() {
    final theme = Theme.of(context);
    return [
      const Text(
        'Choose a screenshot or photo of the message. You can check the text '
        'before it is sent.',
      ),
      const SizedBox(height: 16),
      FilledButton.icon(
        onPressed: _busy ? null : () => _readImage(fromCamera: false),
        icon: const Icon(Icons.photo_library),
        label: const Text('Choose image'),
      ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: _busy ? null : () => _readImage(fromCamera: true),
        icon: const Icon(Icons.photo_camera),
        label: const Text('Take photo'),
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
        'The image is read on your phone and is not uploaded. VeriFy checks '
        'the words, not whether a photo or receipt is genuine.',
        style: theme.textTheme.bodySmall,
      ),
    ];
  }

  List<Widget> _textInput() {
    return [
      if (_fromImage && !_isLink)
        const Padding(
          padding: EdgeInsets.only(bottom: 16),
          child: Text(
            'Text read from your image. Fix any mistakes, especially in links, '
            'and remove private details.',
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
                  hintText: _isLink ? 'Paste the link' : 'Paste the message',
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
                    label: const Text('Paste'),
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white70,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _busy ? null : _clear,
                    icon: const Icon(Icons.clear, size: 18),
                    label: const Text('Clear'),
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
            : const Row(
                children: [
                  SizedBox(width: 24),
                  Expanded(
                    child: Text('Check now', textAlign: TextAlign.center),
                  ),
                  Icon(Icons.arrow_forward_rounded),
                ],
              ),
      ),
      const SizedBox(height: 16),
      Glass(
        radius: 18,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            'VeriFy hides phone, IC and account numbers before sending text '
            'to AI. Remove names and other '
            'private details first.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ),
    ];
  }
}
