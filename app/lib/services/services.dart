import 'api_client.dart';
import 'auth_service.dart';
import 'history_service.dart';
import 'image_text_reader.dart';
import 'share_receiver.dart';

/// Everything the screens need, passed down as one object.
class Services {
  const Services({
    required this.auth,
    required this.api,
    required this.history,
    required this.images,
    required this.share,
  });

  final AuthService auth;
  final ApiClient api;
  final HistoryService history;
  final ImageTextReader images;
  final ShareReceiver share;
}
