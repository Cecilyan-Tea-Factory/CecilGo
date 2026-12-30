import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:flutter_application_1/models/auth_models.dart';
import 'package:flutter_application_1/screens/Startup, login and choosing screens/login/login_screen.dart';
import 'package:flutter_application_1/screens/Startup, login and choosing screens/register/register_screen.dart';
import 'package:flutter_application_1/screens/Startup, login and choosing screens/role/welcome_role_screen.dart';
import 'package:flutter_application_1/screens/dashboard/dashboard_screen.dart';
import 'package:flutter_application_1/services/auth_service.dart';
import 'package:flutter_application_1/services/token_storage.dart';
import 'package:flutter_application_1/widgets/dashboard/cecilgo_floating_bottom_bar.dart';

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

    test('forgot-password send -> verify -> reset executes full API flow', () async {
      final calledPaths = <String>[];
      final mockClient = MockClient((request) async {
        calledPaths.add(request.url.path);
        final body = jsonDecode(request.body) as Map<String, dynamic>;

        if (request.url.path.endsWith('/forgot-password/send-otp')) {
          expect(body['mobile'], '+94 771234567');
          return http.Response(
            jsonEncode({
              'success': true,
              'message': 'OTP sent',
              'mobile': '+94 771234567',
              'resendCooldownSeconds': 30,
              'expiresInSeconds': 300,
              'devOtp': '4821',
            }),
            200,
          );
        }

        if (request.url.path.endsWith('/forgot-password/verify-otp')) {
          expect(body, {'mobile': '+94 771234567', 'code': '4821'});
          return http.Response(
            jsonEncode({
              'success': true,
              'verified': true,
              'message': 'Verified',
              'mobile': '+94 771234567',
              'resetToken': 'tok-xyz-789',
              'resetTokenExpiresInSeconds': 600,
            }),
            200,
          );
        }

        if (request.url.path.endsWith('/forgot-password/reset-password')) {
          expect(body, {
            'mobile': '+94 771234567',
            'resetToken': 'tok-xyz-789',
            'newPassword': 'NewPass@2026',
          });
          return http.Response(
            jsonEncode({
              'success': true,
              'message': 'Password reset successfully.',
            }),
            200,
          );
        }

        return http.Response('{}', 404);
      });

      final service = AuthService(
        client: mockClient,
        tokenStorage: TokenStorage.inMemory(),
        baseUrl: 'http://localhost:5000/api',
      );

      final sendRes = await service.sendForgotPasswordOtp(
        mobile: '+94 771234567',
      );
      expect(sendRes.devOtp, '4821');

      final verifyRes = await service.verifyForgotPasswordOtp(
        mobile: sendRes.mobile,
        code: sendRes.devOtp!,
      );
      expect(verifyRes.verified, isTrue);
      expect(verifyRes.resetToken, 'tok-xyz-789');

      final resetMsg = await service.resetPassword(
        mobile: verifyRes.mobile,
        resetToken: verifyRes.resetToken,
        newPassword: 'NewPass@2026',
      );
      expect(resetMsg, 'Password reset successfully.');
      expect(calledPaths, [
        '/api/auth/forgot-password/send-otp',
        '/api/auth/forgot-password/verify-otp',
        '/api/auth/forgot-password/reset-password',
      ]);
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

    testWidgets(
      'LoginScreen routes into DashboardScreen on success and supports tabs & logout',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final mockClient = MockClient((request) async {
          if (request.url.path.endsWith('/auth/login')) {
            return http.Response(
              jsonEncode({
                'success': true,
                'message': 'Login successful.',
                'user': {
                  'id': 'u42',
                  'userId': 'MGR-40',
                  'fullName': 'John Perera',
                  'mobile': '+94 771234567',
                  'role': 'manager',
                  'isActive': true,
                },
                'accessToken': 'acc-token',
                'refreshToken': 'ref-token',
                'expiresIn': '15m',
              }),
              200,
            );
          }
          if (request.url.path.endsWith('/auth/logout')) {
            return http.Response(
              jsonEncode({'success': true, 'message': 'Logged out.'}),
              200,
            );
          }
          return http.Response('{}', 404);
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

        // Routed into DashboardScreen (Home pill active by default)
        expect(find.byType(DashboardScreen), findsOneWidget);
        expect(find.text('Home'), findsOneWidget);
        expect(find.text('John Perera'), findsOneWidget);
        expect(find.text('Cecilyan Tea Factory Fleet'), findsOneWidget);
        expect(find.text('MGR-40'), findsOneWidget);

        // Switch to Location tab via floating bottom bar tooltip
        await tester.tap(find.byTooltip('Location'));
        await tester.pumpAndSettle();
        expect(find.text('Location'), findsOneWidget);
        expect(find.text('Live Fleet Map'), findsOneWidget);

        // Switch to Vehicle tab -> expands into green bordered "Vehicle" pill
        await tester.tap(find.byTooltip('Vehicle'));
        await tester.pumpAndSettle();
        expect(find.text('Vehicle'), findsOneWidget);
        expect(find.text('Fleet Vehicles & Drivers'), findsOneWidget);

        // Switch to Drivers tab
        await tester.tap(find.byTooltip('Drivers'));
        await tester.pumpAndSettle();
        expect(find.text('Drivers'), findsOneWidget);
        expect(find.text('Assigned Drivers'), findsOneWidget);

        // Switch to Reports tab and mark all alerts read
        await tester.tap(find.byTooltip('Reports'));
        await tester.pumpAndSettle();
        expect(find.text('Reports'), findsOneWidget);
        expect(find.text('Reports & Alerts'), findsOneWidget);
        await tester.tap(find.text('Mark all read'));
        await tester.pumpAndSettle();

        // Switch to Profile tab and log out -> returns to WelcomeScreen
        await tester.tap(find.byTooltip('Profile'));
        await tester.pumpAndSettle();
        expect(find.text('Profile'), findsOneWidget);
        expect(find.text('Account Profile'), findsOneWidget);

        await tester.ensureVisible(find.text('Log Out of Shift'));
        await tester.tap(find.text('Log Out of Shift'));
        await tester.pumpAndSettle();
        expect(find.text('Get Started'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'CecilGoFloatingBottomBar shows 6 tabs for Manager and 5 tabs (with Management) for Admin',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        // Manager: 6 tabs
        await tester.pumpWidget(
          const MaterialApp(
            home: DashboardScreen(
              user: CecilGoUser(
                id: 'u-manager',
                userId: 'MGR-40',
                fullName: 'Shift Manager',
                mobile: '+94 771234567',
                role: 'manager',
                isActive: true,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byTooltip('Management'), findsNothing);
        for (final tab in CecilGoNavTab.values) {
          await tester.tap(find.byTooltip(tab.tooltip));
          await tester.pumpAndSettle();

          expect(
            find.byType(CecilGoFloatingBottomBar),
            findsOneWidget,
            reason: 'Bottom bar missing for manager on ${tab.label}',
          );
          expect(
            find.text(tab.label),
            findsAtLeastNWidgets(1),
            reason: 'Active liquid pill label missing for manager on ${tab.label}',
          );
        }
        expect(tester.takeException(), isNull);

        // Admin: 5 tabs (Home, Location, Management, Reports, Profile)
        await tester.pumpWidget(
          const MaterialApp(
            home: DashboardScreen(
              key: ValueKey('admin-dashboard'),
              user: CecilGoUser(
                id: 'u-admin',
                userId: 'ADM-01',
                fullName: 'Factory Admin',
                mobile: '+94 771234567',
                role: 'admin',
                isActive: true,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byTooltip('Vehicle'), findsNothing);
        expect(find.byTooltip('Drivers'), findsNothing);
        expect(find.text('CecilGo'), findsOneWidget);
        for (final label in ['Home', 'Location', 'Management', 'Reports', 'Profile']) {
          await tester.tap(find.byTooltip(label));
          await tester.pumpAndSettle();

          expect(
            find.byType(CecilGoFloatingBottomBar),
            findsOneWidget,
            reason: 'Bottom bar missing for admin on $label',
          );
          expect(
            find.text(label),
            findsAtLeastNWidgets(1),
            reason: 'Active liquid pill label missing for admin on $label',
          );
        }
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Admin Location map screen displays highland map, telemetry card, and updates on marker tap',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          const MaterialApp(
            home: DashboardScreen(
              initialTab: CecilGoNavTab.map,
              user: CecilGoUser(
                id: 'u-admin',
                userId: 'ADM-01',
                fullName: 'Factory Admin',
                mobile: '+94 771234567',
                role: 'admin',
                isActive: true,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Location'), findsAtLeastNWidgets(1));
        expect(find.text('All Active (8)'), findsOneWidget);
        expect(find.text('Highland Sector'), findsOneWidget);

        // Initially no vehicle is selected -> full map visible, telemetry card hidden
        expect(find.text('WP-4901'), findsNothing);
        expect(find.text('View Details'), findsNothing);

        // Tap VC-401 pin -> telemetry card slides up from the bottom
        await tester.tap(find.text('VC-401'));
        await tester.pumpAndSettle();
        expect(find.text('WP-4901'), findsOneWidget);
        expect(find.text('Ruwan J.'), findsOneWidget);
        expect(find.text('Kalawana Rd'), findsOneWidget);
        expect(find.text('2.45 L'), findsOneWidget);
        expect(find.text('View Details'), findsOneWidget);

        // Tap another vehicle pin (VC-201) -> telemetry card updates live
        await tester.tap(find.text('VC-201'));
        await tester.pumpAndSettle();
        expect(find.text('SG LB-4821'), findsOneWidget);
        expect(find.text('Nimal B.'), findsOneWidget);
        expect(find.text('Pedro Tea Trail'), findsNWidgets(2));

        // Tap close icon -> dismisses card back to full map
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();
        expect(find.text('View Details'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Admin Management vehicle screen supports fuel auto-fill, User toggle, and status filters',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          const MaterialApp(
            home: DashboardScreen(
              initialTab: CecilGoNavTab.vehicle,
              user: CecilGoUser(
                id: 'u-admin',
                userId: 'ADM-01',
                fullName: 'Factory Admin',
                mobile: '+94 771234567',
                role: 'admin',
                isActive: true,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Management'), findsNWidgets(2));
        expect(find.text('WP-2081'), findsOneWidget);
        expect(find.text('Cargo Truck'), findsOneWidget);

        // Entire Log Fuel Fill section is hidden until a vehicle card is clicked
        expect(find.text('Log Fuel Fill'), findsNothing);
        expect(find.text('Recent Entries (Auto-fill)'), findsNothing);
        expect(find.text('Save Fuel Record'), findsNothing);

        // Tap WP-2081 -> reveals Log Fuel Fill header & fuel entry form
        await tester.tap(find.text('WP-2081'));
        await tester.pumpAndSettle();
        expect(find.text('Log Fuel Fill'), findsOneWidget);
        expect(find.text('Recent Entries (Auto-fill)'), findsOneWidget);
        expect(find.text('Save Fuel Record'), findsOneWidget);

        // Tap "42.0 L" recent entry -> auto-fills fuel volume
        await tester.ensureVisible(find.text('42.0 L'));
        await tester.tap(find.text('42.0 L'));
        await tester.pumpAndSettle();

        // Save fuel record
        await tester.ensureVisible(find.text('Save Fuel Record'));
        await tester.tap(find.text('Save Fuel Record'));
        await tester.pumpAndSettle();
        expect(
          find.text('Saved 42.0 L fuel record for WP-2081.'),
          findsOneWidget,
        );

        // Dismiss fuel record SnackBar before tapping '+' FAB
        ScaffoldMessenger.of(
          tester.element(find.byTooltip('Add Vehicle')),
        ).clearSnackBars();
        await tester.pumpAndSettle();

        // Tap '+' FAB on Vehicle tab -> opens Vehicles popup dialog and adds WP-2056
        await tester.tap(find.byTooltip('Add Vehicle'));
        await tester.pumpAndSettle();
        expect(find.text('Vehicles'), findsOneWidget);
        expect(find.text('Vehicle Type'), findsOneWidget);
        expect(find.text('Number Plate'), findsOneWidget);
        expect(find.text('GPS Tracker No'), findsOneWidget);
        expect(find.text('Assigned Driver'), findsOneWidget);
        expect(find.text('Mileage'), findsOneWidget);
        expect(find.text('KM per Litre'), findsOneWidget);
        expect(find.text('Cancel'), findsOneWidget);
        expect(find.text('Save'), findsOneWidget);

        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();
        expect(find.text('Added vehicle WP-2056 (Cargo Truck).'), findsOneWidget);

        // Switch segmented toggle to User
        await tester.tap(find.text('User'));
        await tester.pumpAndSettle();
        expect(find.text('43'), findsOneWidget);
        expect(find.text('01'), findsOneWidget);
        expect(find.text('Saman Kumar'), findsOneWidget);
        expect(find.text('Pending Approval'), findsOneWidget);
        expect(find.text('Ruwan Jayasinghe'), findsOneWidget);
        expect(find.text('Verified'), findsOneWidget);
        expect(find.text('Dumindu Patabandi'), findsOneWidget);
        expect(find.text('Audit Log >'), findsOneWidget);

        // Approve pending user -> status flips to Verified and pending count updates to 00
        await tester.tap(find.text('Approve'));
        await tester.pumpAndSettle();
        expect(find.text('00'), findsOneWidget);
        expect(find.text('Pending Approval'), findsNothing);
        expect(find.text('Verified'), findsNWidgets(2));

        // Clear SnackBar before tapping Add User FAB
        ScaffoldMessenger.of(
          tester.element(find.byTooltip('Add User')),
        ).clearSnackBars();
        await tester.pumpAndSettle();

        // Tap Add User FAB -> opens Add New User dialog (Estate Manager default)
        await tester.tap(find.byTooltip('Add User'));
        await tester.pumpAndSettle();
        expect(find.text('Add New User'), findsOneWidget);
        expect(find.text('User Role'), findsOneWidget);
        expect(find.text('Estate Manager'), findsOneWidget);
        expect(find.text('Unique User ID'), findsOneWidget);
        expect(find.text('Mail address'), findsOneWidget);
        expect(find.text('Status'), findsNothing);

        // Switch dropdown to Admin -> shows Unique User ID, Mail address, AND Status
        await tester.tap(find.text('Estate Manager'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Admin').last);
        await tester.pumpAndSettle();
        expect(find.text('Unique User ID'), findsOneWidget);
        expect(find.text('Mail address'), findsOneWidget);
        expect(find.text('Status'), findsOneWidget);

        // Switch dropdown to Driver -> hides Unique User ID & Mail address, keeps Status
        await tester.tap(find.text('Admin').last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Driver').last);
        await tester.pumpAndSettle();
        expect(find.text('Unique User ID'), findsNothing);
        expect(find.text('Mail address'), findsNothing);
        expect(find.text('Status'), findsOneWidget);

        // Save new Driver -> adds Kumar Jayakody to the user list
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();
        expect(find.text('Added Driver: Kumar Jayakody.'), findsOneWidget);
        expect(find.text('Kumar Jayakody'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Admin Reports and History screen renders timeline, export CSV, and weekly chart',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          const MaterialApp(
            home: DashboardScreen(
              initialTab: CecilGoNavTab.reports,
              user: CecilGoUser(
                id: 'u-admin',
                userId: 'ADM-01',
                fullName: 'Factory Admin',
                mobile: '+94 771234567',
                role: 'admin',
                isActive: true,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Reports and History'), findsOneWidget);
        expect(find.text('Today'), findsOneWidget);
        expect(find.text('Export CSV'), findsOneWidget);
        expect(find.text('Trip VC-105 Completed'), findsOneWidget);
        expect(find.text('Vehicle VC-401 Offline'), findsOneWidget);
        expect(find.text('Trip VC-303 Started'), findsOneWidget);
        expect(find.text('FUEL CONSUMPTION'), findsOneWidget);
        expect(find.text('SELECT ACTIVE VEHICLE'), findsOneWidget);
        expect(find.text('AVERAGE MILEAGE CALCULATION'), findsOneWidget);
        expect(find.text('4.80 km/L'), findsOneWidget);
        expect(find.text('Cruise / Haul'), findsOneWidget);
        expect(find.text('Hill Climb'), findsOneWidget);
        expect(find.text('Idle & Station'), findsOneWidget);

        // Selecting VC-401 updates mileage calculation & efficiency donut live
        await tester.ensureVisible(find.text('Offline'));
        await tester.tap(find.text('Offline'));
        await tester.pumpAndSettle();
        expect(find.text('5.10 km/L'), findsOneWidget);
        expect(find.text('121%'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Admin Profile screen renders identity card, sections, idling alert control, and Logout button',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          const MaterialApp(
            home: DashboardScreen(
              initialTab: CecilGoNavTab.profile,
              user: CecilGoUser(
                id: 'u-admin',
                userId: 'ADM-01',
                fullName: 'Dumindu Rajapaksha',
                mobile: '+94 771234567',
                role: 'admin',
                isActive: true,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Profile'), findsNWidgets(2));
        expect(find.text('Dumindu Rajapaksha'), findsOneWidget);
        expect(find.text('ADMIN'), findsOneWidget);
        expect(find.text('Cecilyan Natural Tea Estates PLC'), findsOneWidget);
        expect(find.text('Personal Information'), findsOneWidget);
        expect(find.text('Privacy & Security'), findsOneWidget);
        expect(find.text('Notifications'), findsOneWidget);
        expect(find.text('Idling Alert'), findsOneWidget);
        expect(find.text('20 min'), findsOneWidget);
        expect(find.text('About CecilGo'), findsOneWidget);
        expect(find.text('Language'), findsOneWidget);
        expect(find.text('Logout'), findsOneWidget);

        // Tap Idling Alert pill -> cycles 20 min -> 30 min
        await tester.ensureVisible(find.text('20 min'));
        await tester.tap(find.text('20 min'));
        await tester.pumpAndSettle();
        expect(find.text('30 min'), findsOneWidget);

        // Tap Personal Information -> opens mint edit popup with 4 pill fields & Save Changes
        await tester.ensureVisible(find.text('Personal Information'));
        await tester.tap(find.text('Personal Information'));
        await tester.pumpAndSettle();

        expect(find.text('Full Name'), findsOneWidget);
        expect(find.text('Mobile Number'), findsOneWidget);
        expect(find.text('Mail address'), findsOneWidget);
        expect(find.text('Unique User ID'), findsOneWidget);
        expect(find.text('+94'), findsOneWidget);
        expect(find.text('Save Changes'), findsOneWidget);

        // Edit Full Name and tap Save Changes -> updates Profile card live
        await tester.enterText(
          find.byType(TextField).first,
          'Dumindu Samarakoon',
        );
        await tester.tap(find.text('Save Changes'));
        await tester.pumpAndSettle();
        expect(find.text('Dumindu Samarakoon'), findsOneWidget);

        // Tap About CecilGo -> opens mint popup with About CecilGo heading and description
        await tester.ensureVisible(find.text('About CecilGo'));
        await tester.tap(find.text('About CecilGo'));
        await tester.pumpAndSettle();
        expect(find.text('About'), findsOneWidget);
        expect(
          find.textContaining('real-time vehicle location tracking'),
          findsOneWidget,
        );

        // Dismiss About CecilGo sheet
        Navigator.of(tester.element(find.text('About'))).pop();
        await tester.pumpAndSettle();

        // Tap Language -> opens mint Language selector popup with English/Tamil/Sinhala
        await tester.ensureVisible(find.text('Language'));
        await tester.tap(find.text('Language'));
        await tester.pumpAndSettle();
        expect(find.text('English'), findsOneWidget);
        expect(find.text('Tamil'), findsOneWidget);
        expect(find.text('Sinhala'), findsOneWidget);
        await tester.tap(find.text('Tamil'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Save Changes'));
        await tester.pumpAndSettle();
        expect(find.text('Language updated to Tamil.'), findsOneWidget);

        // Tap Privacy & Security -> opens scrollable mint policy popup
        await tester.ensureVisible(find.text('Privacy & Security'));
        await tester.tap(find.text('Privacy & Security'));
        await tester.pumpAndSettle();
        expect(find.text('1. What Information We Collect'), findsOneWidget);
        expect(find.text('2. Shift-Only Tracking Guarantee'), findsOneWidget);
        expect(find.text('4. Security & Data Protection'), findsOneWidget);
        expect(
          find.text('5. Data Retention & Your Rights (PDPA Alignment)'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  });
}
