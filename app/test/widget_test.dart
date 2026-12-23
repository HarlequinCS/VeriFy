import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:scamcheck/main.dart';
import 'package:scamcheck/models/scan_result.dart';
import 'package:scamcheck/services/api_client.dart';
import 'package:scamcheck/services/auth_service.dart';
import 'package:scamcheck/services/history_service.dart';
import 'package:scamcheck/services/image_text_reader.dart';

class FakeAuth implements AuthService {
  FakeAuth(this._user);

  AuthUser? _user;
  final _controller = StreamController<AuthUser?>.broadcast();

  @override
  late final Stream<AuthUser?> changes = () async* {
    yield _user;
    yield* _controller.stream;
  }();

  void _set(AuthUser? user) => _controller.add(_user = user);

  @override
  Future<String?> token() async => 'token';

  @override
  Future<void> signIn(String email, String password) async {
    if (password != 'correct') {
      throw const AuthFailure('The email or password is incorrect.');
    }
    _set(AuthUser('u1', email));
  }

  @override
  Future<void> register(String email, String password) async =>
      _set(AuthUser('u1', email));

  @override
  Future<void> resetPassword(String email) async {}

  @override
  Future<void> signOut() async => _set(null);
}

class FakeHistory implements HistoryService {
  final deleted = <String>[];

  @override
  Stream<List<ScanResult>> watch(String uid) => Stream.value(const [
    ScanResult(
      id: 's1',
      content: 'Old scam message',
      verdict: Verdict.scam,
      score: 90,
    ),
  ]);

  @override
  Future<void> delete(String uid, String scanId) async => deleted.add(scanId);
}

class FakeImages implements ImageTextReader {
  FakeImages(this.text);

  final String? text;

  @override
  Future<String?> read({required bool fromCamera}) async =>
      text == 'broken' ? throw Exception('unreadable') : text;
}

const _user = AuthUser('u1', 'a@example.com');

Future<FakeHistory> _pump(
  WidgetTester tester, {
  AuthUser? user = _user,
  MockClientHandler? api,
  String? imageText,
  MockClientHandler? limits,
}) async {
  final history = FakeHistory();
  await tester.pumpWidget(
    VerifyApp(
      auth: FakeAuth(user),
      api: ApiClient(
        getToken: () async => 'token',
        client: MockClient(
          (request) => request.url.path == '/api/scan/limits'
              ? (limits ?? (_) async => http.Response('{}', 404))(request)
              : (api ?? (_) async => http.Response('{}', 200))(request),
        ),
      ),
      history: history,
      images: FakeImages(imageText),
    ),
  );
  await tester.pumpAndSettle();
  return history;
}

void main() {
  testWidgets('login shows errors, then opens the app', (tester) async {
    await _pump(tester, user: null);
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'a@example.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'wrong');
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();
    expect(find.text('The email or password is incorrect.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(1), 'correct');
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();
    expect(find.text('Check now'), findsOneWidget);
  });

  testWidgets('checks a message and shows a partial result', (tester) async {
    late http.Request sent;
    await _pump(
      tester,
      api: (request) async {
        sent = request;
        return http.Response(
          jsonEncode({
            'content': 'Send OTP',
            'verdict': 'scam',
            'score': 88,
            'scam_type': 'phishing',
            'reasons': ['It asks for a code'],
            'advice': ['Do not reply'],
            'unavailable': ['AI analysis'],
            'saved': true,
          }),
          200,
        );
      },
    );
    await tester.enterText(find.byType(TextField), 'Send OTP');
    await tester.tap(find.text('Check now'));
    await tester.pumpAndSettle();

    expect(sent.url.path, '/api/scan/message');
    expect(sent.headers['Authorization'], 'Bearer token');
    expect(find.text('Likely scam'), findsOneWidget);
    expect(find.text('It asks for a code'), findsOneWidget);
    expect(find.textContaining('Partial result'), findsOneWidget);
  });

  testWidgets('shows the checks left today and updates them', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.reset);
    var messages = 1;
    await _pump(
      tester,
      imageText: 'Send your OTP',
      limits: (_) async => http.Response(
        jsonEncode({
          'message': {'limit': 10, 'remaining': messages},
          'link': {'limit': 10, 'remaining': 7},
          'image': {'limit': 5, 'remaining': 4},
        }),
        200,
      ),
      api: (_) async {
        messages--;
        return http.Response('{}', 200);
      },
    );
    expect(find.text('1 of 10 message checks left today'), findsOneWidget);
    await tester.tap(find.text('Link'));
    await tester.pumpAndSettle();
    expect(find.text('7 of 10 link checks left today'), findsOneWidget);

    await tester.tap(find.text('Message'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Hello');
    await tester.drag(find.byType(ListView).first, const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Check now'));
    await tester.tap(find.text('Check now'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, 600));
    await tester.pumpAndSettle();
    expect(find.textContaining('No message checks left'), findsOneWidget);

    await tester.tap(find.text('Image'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose image'));
    await tester.pumpAndSettle();
    expect(find.text('4 of 5 image checks left today'), findsOneWidget);
  });

  testWidgets('explains when the API is unreachable', (tester) async {
    await _pump(tester, api: (_) async => throw http.ClientException('down'));
    await tester.enterText(find.byType(TextField), 'Hello');
    await tester.tap(find.text('Check now'));
    await tester.pumpAndSettle();
    expect(find.textContaining("Can't reach VeriFy"), findsOneWidget);
  });

  testWidgets('history deletes only after confirmation', (tester) async {
    final history = await _pump(tester);
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    expect(history.deleted, isEmpty);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(history.deleted, ['s1']);
  });

  testWidgets('image text can be reviewed and is not sent automatically', (
    tester,
  ) async {
    var requests = 0;
    Object? source;
    await _pump(
      tester,
      imageText: 'Send your OTP',
      api: (request) async {
        requests++;
        source = (jsonDecode(request.body) as Map)['source'];
        return http.Response('{}', 200);
      },
    );
    await tester.tap(find.text('Image'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose image'));
    await tester.pumpAndSettle();

    expect(find.text('Send your OTP'), findsOneWidget);
    expect(find.textContaining('Fix any mistakes'), findsOneWidget);
    expect(requests, 0);

    await tester.tap(find.text('Check now'));
    await tester.pumpAndSettle();
    expect(requests, 1);
    expect(source, 'image');
  });

  for (final (text, message) in [
    ('', 'No text was found'),
    ('broken', "Couldn't read that image"),
    (null, null),
  ]) {
    testWidgets('handles an image result of "$text"', (tester) async {
      await _pump(tester, imageText: text);
      await tester.tap(find.text('Image'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Take photo'));
      await tester.pumpAndSettle();
      expect(find.text('Take photo'), findsOneWidget);
      if (message != null) expect(find.textContaining(message), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  }

  test('an unknown verdict is never shown as safe', () {
    expect(Verdict.parse('unexpected'), Verdict.suspicious);
  });
  testWidgets('link checks and reports use the checked content', (
    tester,
  ) async {
    final requests = <http.Request>[];
    const url = 'https://example.test/';
    await _pump(
      tester,
      api: (r) async {
        requests.add(r);
        return http.Response(
          jsonEncode({'content': url, 'verdict': 'suspicious', 'score': 60}),
          200,
        );
      },
    );
    await tester.tap(find.text('Link'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), url);
    await tester.tap(find.text('Check now'));
    await tester.pumpAndSettle();
    expect(requests.single.url.path, '/api/scan/url');
    expect(jsonDecode(requests.first.body), {'url': url});
    await tester.tap(find.text('Report as scam'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Phishing'));
    await tester.pumpAndSettle();
    expect(requests.last.url.path, '/api/reports');
    expect(jsonDecode(requests.last.body), {
      'content': url,
      'scam_type': 'phishing',
    });
    expect(find.text('Report received.'), findsOneWidget);
  });

  testWidgets('draft survives trending, keyboard and compact layout', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.reset);
    await _pump(
      tester,
      api: (_) async =>
          http.Response('{"types":[{"scam_type":"parcel","total":8}]}', 200),
    );
    await tester.enterText(find.byType(TextField), 'Draft');
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    await tester.pumpAndSettle();
    expect(find.text('Trending'), findsNothing);
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trending'));
    await tester.pumpAndSettle();
    expect(find.text('Parcel scam'), findsOneWidget);
    await tester.tap(find.text('Scan'));
    await tester.pumpAndSettle();
    expect(find.text('Draft'), findsOneWidget);
    await tester.ensureVisible(find.text('Clear'));
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(find.text('Draft'), findsNothing);
  });

  testWidgets('account menu signs out and registration opens', (tester) async {
    await _pump(tester);
    await tester.tap(find.byTooltip('Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Create a new account'));
    await tester.tap(find.text('Create a new account'));
    await tester.pumpAndSettle();
    expect(find.text('Create account'), findsOneWidget);
  });
}
