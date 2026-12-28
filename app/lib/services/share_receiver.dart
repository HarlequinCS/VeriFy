import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Text or an image sent from another app's Share menu.
class SharedItem {
  const SharedItem({this.text, this.imagePath});

  final String? text;
  final String? imagePath;
}

/// Holds the latest shared item until the Scan tab takes it.
class ShareReceiver extends ValueNotifier<SharedItem?> {
  ShareReceiver() : super(null);

  static const _channel = MethodChannel('verify/share');

  Future<void> start() async {
    _channel.setMethodCallHandler((call) async => _receive(call.arguments));
    _receive(await _channel.invokeMethod<Object?>('initial'));
  }

  void _receive(Object? data) {
    if (data case {'text': String text} when text.trim().isNotEmpty) {
      value = SharedItem(text: text.trim());
    } else if (data case {'image': String path}) {
      value = SharedItem(imagePath: path);
    }
  }

  SharedItem? take() {
    final item = value;
    value = null;
    return item;
  }
}
