import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:scamcheck/main.dart';
import 'package:scamcheck/services/api_client.dart';

void main() {
  Future<void> pump(WidgetTester tester, MockClientHandler handler) async {
    await tester.pumpWidget(
      VerifyApp(
        api: ApiClient(client: MockClient(handler)),
        firebaseReady: true,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows everything ready when the API is healthy', (tester) async {
    await pump(
      tester,
      (_) async => http.Response(
        '{"service":"VeriFy API","status":"ok","database":true}',
        200,
      ),
    );
    expect(find.text('Ready'), findsNWidgets(3));
  });

  testWidgets('shows API and database unavailable when offline', (
    tester,
  ) async {
    await pump(tester, (_) async => throw http.ClientException('offline'));
    expect(find.text('Not available'), findsNWidgets(2));
    expect(find.text('Ready'), findsOneWidget);
  });
}
