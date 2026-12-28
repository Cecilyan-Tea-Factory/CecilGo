import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:flutter_application_1/models/auth_models.dart';
import 'package:flutter_application_1/screens/Startup, login and choosing screens/login/login_screen.dart';
import 'package:flutter_application_1/screens/Startup, login and choosing screens/register/register_screen.dart';
import 'package:flutter_application_1/screens/Startup, login and choosing screens/role/welcome_role_screen.dart';
import 'package:flutter_application_1/services/auth_service.dart';
import 'package:flutter_application_1/services/token_storage.dart';

void main() {
  group('AuthService HTTP integration', () {
    test('register sends expected payload and stores JWT tokens', () async {
      Map<String, dynamic>? capturedBody;
      Uri? capturedUri;

      final mockClient = MockClient((request) async {
        capturedUri = request.url;
        capturedBody = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Account registered successfully.',
            'user': {
              'id': 'u1',
              'userId': 'MGR012',
              'fullName': 'John Perera',
              'mobile': '+94 771234567',
              'role': 'manager',
              'isActive': true,
            },
            'accessToken': 'access-jwt-123',
            'refreshToken': 'refresh-jwt-456',
            'expiresIn': '15m',
          }),
          201,
          headers: {'content-type': 'application/json'},
        );
      });

      final storage = TokenStorage.inMemory();
      final service = AuthService(
        client: mockClient,
        tokenStorage: storage,
        baseUrl: 'http://localhost:5000/api',
      );

      final result = await service.register(
        role: 'manager',
        fullName: 'John Perera',
        mobile: '+94 771234567',
        userId: 'MGR012',
        password: 'Tea@2026',
      );

      expect(capturedUri.toString(), 'http://localhost:5000/api/auth/register');
      expect(capturedBody, {
        'role': 'manager',
        'fullName': 'John Perera',
        'mobile': '+94 771234567',
        'userId': 'MGR012',
        'password': 'Tea@2026',
      });
      expect(result.user.userId, 'MGR012');
      expect(await storage.getAccessToken(), 'access-jwt-123');
      expect(await storage.getRefreshToken(), 'refresh-jwt-456');
    });

    test('login throws structured ApiException on 401 error', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'success': false,
            'code': 'INVALID_CREDENTIALS',
            'message': 'Invalid credentials. 4 attempt(s) remaining before lockout.',
          }),
          401,
          headers: {'content-type': 'application/json'},
        );
      });

      final service = AuthService(
        client: mockClient,
        tokenStorage: TokenStorage.inMemory(),
        baseUrl: 'http://localhost:5000/api',
      );

      await expectLater(
        () => service.login(
          role: 'manager',
          identifier: 'MGR-40',
          password: 'Wrong@2026',
        ),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 401)
              .having((e) => e.code, 'code', 'INVALID_CREDENTIALS'),
        ),
      );
    });
  });

  group('Screens wired to live AuthService', () {
    testWidgets('RegisterScreen calls AuthService.register and handles success', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Account registered successfully.',
            'user': {
              'id': 'u1',
              'userId': 'MGR012',
              'fullName': 'John Perera',
              'mobile': '+94 771234567',
              'role': 'manager',
              'isActive': true,
            },
            'accessToken': 'acc',
            'refreshToken': 'ref',
            'expiresIn': '15m',
          }),
          201,
        );
      });

      final authService = AuthService(
        client: mockClient,
        tokenStorage: TokenStorage.inMemory(),
        baseUrl: 'http://localhost:5000/api',
      );

      AuthResponse? registeredSession;
      await tester.pumpWidget(
        MaterialApp(
          home: RegisterScreen(
            initialRole: CecilGoRole.manager,
            authService: authService,
            onRegisterSuccess: (session) => registeredSession = session,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'John Perera');
      await tester.enterText(fields.at(1), '771234567');
      await tester.enterText(fields.at(2), 'MGR012');
      await tester.enterText(fields.at(3), 'Tea@2026');
      await tester.enterText(fields.at(4), 'Tea@2026');

      await tester.ensureVisible(find.byType(AnimatedContainer).last);
      await tester.tap(find.byType(AnimatedContainer).last);
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Register Now'));
      await tester.tap(find.text('Register Now'));
      await tester.pumpAndSettle();

      expect(registeredSession, isNotNull);
      expect(registeredSession!.user.userId, 'MGR012');
      expect(tester.takeException(), isNull);
    });

    testWidgets('LoginScreen calls AuthService.login and shows inline error on 401', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'success': false,
            'code': 'INVALID_CREDENTIALS',
            'message': 'Invalid credentials. Please check your ID/mobile and password.',
          }),
          401,
        );
      });

      final authService = AuthService(
        client: mockClient,
        tokenStorage: TokenStorage.inMemory(),
        baseUrl: 'http://localhost:5000/api',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: LoginScreen(
            initialRole: CecilGoRole.manager,
            authService: authService,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).at(0), 'MGR-40');
      await tester.enterText(find.byType(TextField).at(1), 'Tea@2026');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Log In to Shift'));
      await tester.pumpAndSettle();

      expect(
        find.text('Invalid credentials. Please check your ID/mobile and password.'),
        findsWidgets,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
