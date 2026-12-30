// The app shell follows the Supabase session, including when the session
// ends without the user signing out (CR-06).
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:ceylon_review/application/auth_provider.dart';
import 'package:ceylon_review/main.dart';

String _jwt() {
  String part(Object json) =>
      base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
  return '${part({'alg': 'HS256'})}.'
      '${part({'sub': 'u1', 'exp': 4102444800})}.${part('sig')}';
}

void main() {
  testWidgets('a session ended by the backend signs the app out',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    late ProviderContainer container;
    await tester.runAsync(() async {
      await Supabase.initialize(
        url: 'https://test.example',
        publishableKey: 'sb_publishable_test',
        debug: false,
        authOptions: const FlutterAuthClientOptions(
          autoRefreshToken: false,
          detectSessionInUri: false,
          localStorage: EmptyLocalStorage(),
        ),
        httpClient: MockClient((request) async => http.Response(
            request.url.path.endsWith('/token')
                ? jsonEncode({
                    'access_token': _jwt(),
                    'token_type': 'bearer',
                    'expires_in': 3600,
                    'refresh_token': 'r',
                    'user': {
                      'id': 'u1',
                      'aud': 'authenticated',
                      'email': 'a@example.com',
                      'app_metadata': <String, dynamic>{},
                      'user_metadata': <String, dynamic>{},
                      'created_at': '2026-01-01T00:00:00Z',
                    },
                  })
                : '{}',
            200,
            headers: {'content-type': 'application/json'},
            request: request)),
      );
      await Supabase.instance.client.auth
          .signInWithPassword(email: 'a@example.com', password: 'secret');
    });
    container = ProviderContainer();
    addTearDown(container.dispose);
    // Stays on the splash screen: only the session wiring is under test.
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container, child: const CeylonReviewApp()));
    expect(container.read(authProvider)?.id, 'u1');

    // Straight to the SDK, as an expired refresh token would be handled.
    await tester.runAsync(() async {
      await Supabase.instance.client.auth.signOut();
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
    await tester.pump();

    expect(container.read(authProvider), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(Supabase.instance.dispose);
  });
}
