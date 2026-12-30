import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/models/auth_models.dart';
import 'package:flutter_application_1/screens/Startup, login and choosing screens/getstarted/welcome_screen.dart';
import 'package:flutter_application_1/screens/Startup, login and choosing screens/login/create_new_password_screen.dart';
import 'package:flutter_application_1/screens/Startup, login and choosing screens/login/login_screen.dart';
import 'package:flutter_application_1/screens/Startup, login and choosing screens/onboarding/feature_onboarding_screen.dart';
import 'package:flutter_application_1/screens/Startup, login and choosing screens/register/register_screen.dart';
import 'package:flutter_application_1/screens/Startup, login and choosing screens/role/welcome_role_screen.dart';
import 'package:flutter_application_1/screens/dashboard/dashboard_screen.dart';
import 'package:flutter_application_1/services/auth_service.dart';
import 'package:flutter_application_1/services/token_storage.dart';
import 'package:flutter_application_1/widgets/dashboard/cecilgo_floating_bottom_bar.dart';

void main() {
  testWidgets('WelcomeScreen renders branding and CTA elements', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CecilGoApp());
    await tester.pumpAndSettle();

    expect(find.text('Cecil'), findsOneWidget);
    expect(find.text('Go'), findsOneWidget);
    expect(
      find.text('Industrial Tea Leaf Collection &\nFleet Logistics'),
      findsOneWidget,
    );
    expect(find.text('Get Started'), findsOneWidget);
    expect(
      find.textContaining('Already registered?', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('Log In to CecilGo'), findsOneWidget);
    expect(find.byType(Image), findsNWidgets(2));
  });

  testWidgets('Get Started and Log In to CecilGo callbacks fire on tap', (
    WidgetTester tester,
  ) async {
    var getStartedTapped = false;
    var loginTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: WelcomeScreen(
          onGetStarted: () => getStartedTapped = true,
          onLoginTap: () => loginTapped = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(getStartedTapped, isTrue);

    await tester.tap(find.text('Log In to CecilGo'));
    await tester.pumpAndSettle();
    expect(loginTapped, isTrue);
  });

  testWidgets('Get Started navigates to 3-screen horizontal onboarding flow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const CecilGoApp());
    await tester.pumpAndSettle();

    // Navigate from WelcomeScreen to Feature Screen 01
    await tester.tap(find.text('Get Started'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.text('Live Location Tracking'), findsOneWidget);
    expect(find.text('4G LIVE'), findsOneWidget);

    // Swipe left to Feature Screen 02
    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Route Playback History'), findsOneWidget);
    expect(find.text('Transit 38 km/h'), findsOneWidget);
    expect(find.text('10:45 AM (Current)'), findsOneWidget);

    // Tap Next to advance to Feature Screen 03
    await tester.tap(find.text('Next'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Real-Time Alerts'), findsOneWidget);
    expect(find.text('Collection Shift Active'), findsOneWidget);
    expect(find.text('Weighbridge Logged'), findsOneWidget);
    expect(find.text('Select Your Role'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Tap "Select Your Role" to navigate to WelcomeRoleScreen
    await tester.tap(find.text('Select Your Role'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to CecilGo'), findsOneWidget);
    expect(find.text('Continue as Manager'), findsOneWidget);

    // Tap Admin role card and verify CTA updates to "Continue as Admin"
    await tester.tap(find.text('Admin'));
    await tester.pumpAndSettle();

    expect(find.text('Continue as Admin'), findsOneWidget);

    // Tap Continue as Admin -> opens RegisterScreen with Active: Admin
    await tester.tap(find.text('Continue as Admin'));
    await tester.pumpAndSettle();

    expect(find.text('Register Your Account'), findsOneWidget);
    expect(find.text('Active: Admin'), findsOneWidget);

    // Switch role to Manager inside RegisterScreen
    await tester.tap(find.text('Manager'));
    await tester.pumpAndSettle();
    expect(find.text('Active: Manager'), findsOneWidget);

    // Back to WelcomeRoleScreen -> back to FeatureOnboardingScreen -> WelcomeScreen
    await tester.tap(find.byTooltip('Back to Role Selection'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to CecilGo'), findsOneWidget);

    // Tap back button on WelcomeRoleScreen to return to FeatureOnboardingScreen
    await tester.tap(find.byTooltip('Back to Onboarding'));
    await tester.pumpAndSettle();

    expect(find.text('Real-Time Alerts'), findsOneWidget);

    // Tap back button on FeatureOnboardingScreen to return to WelcomeScreen
    await tester.tap(find.byTooltip('Back to Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('Get Started'), findsOneWidget);
  });

  testWidgets('WelcomeRoleScreen passes selected role and fits phone sizes', (
    WidgetTester tester,
  ) async {
    String? selectedRole;
    for (final size in const [Size(360, 640), Size(430, 932)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      selectedRole = null;
      await tester.pumpWidget(
        MaterialApp(
          home: WelcomeRoleScreen(onContinue: (role) => selectedRole = role),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Admin'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue as Admin'));
      await tester.pumpAndSettle();

      expect(selectedRole, 'admin');
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('LoginScreen validates inputs, toggles password, and submits', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    Map<String, dynamic>? submittedPayload;
    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(
          initialRole: CecilGoRole.admin,
          onLoginSubmit: (payload) => submittedPayload = payload,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Logging in as: Admin'), findsOneWidget);

    // Invalid submit shows inline validation errors
    await tester.tap(find.text('Log In to Shift'));
    await tester.pumpAndSettle();
    expect(submittedPayload, isNull);
    expect(find.text('Enter your User ID.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);

    // Switch to Mobile Number mode, verify Sri Lanka mobile field renders, then back to User ID
    await tester.tap(find.text('Mobile Number'));
    await tester.pumpAndSettle();
    expect(find.text('+94'), findsOneWidget);
    expect(find.text('77 123 4567'), findsOneWidget);

    await tester.tap(find.text('User ID'));
    await tester.pumpAndSettle();
    expect(find.text('ADM5643'), findsOneWidget);

    // Enter valid Unique ID and valid password (8+ chars + 1 special)
    await tester.enterText(find.byType(TextField).at(0), 'ADM5643');
    await tester.enterText(find.byType(TextField).at(1), 'Tea@2026');
    await tester.pumpAndSettle();

    // Checkmark appears on valid ID
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);

    // Toggle password visibility
    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);

    // Submit valid form
    await tester.tap(find.text('Log In to Shift'));
    await tester.pumpAndSettle();

    expect(submittedPayload, {
      'role': 'admin',
      'identifier': 'ADM5643',
      'password': 'Tea@2026',
      'rememberDevice': true,
    });
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Back button on FeatureOnboardingScreen returns to Get Started even from LoginScreen',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const CecilGoApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Log In to CecilGo'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome Back'), findsOneWidget);

      await tester.ensureVisible(find.text('Register Your Account'));
      await tester.tap(find.text('Register Your Account'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Live Location Tracking'), findsOneWidget);

      await tester.tap(find.byTooltip('Back to Get Started'));
      await tester.pumpAndSettle();
      expect(find.text('Get Started'), findsOneWidget);
    },
  );

  testWidgets('Forgot Password popup opens, validates phone, and sends OTP', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final mockAuthService = AuthService(
      client: MockClient((request) async {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        if (request.url.path.endsWith('/forgot-password/send-otp')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'message': '4-digit verification code sent.',
              'mobile': body['mobile'],
              'resendCooldownSeconds': 30,
              'expiresInSeconds': 300,
              'devOtp': '1234',
            }),
            200,
          );
        }
        if (request.url.path.endsWith('/forgot-password/verify-otp')) {
          if (body['code'] == '1234') {
            return http.Response(
              jsonEncode({
                'success': true,
                'verified': true,
                'message': 'Verification code confirmed.',
                'mobile': body['mobile'],
                'resetToken': 'reset-token-abc',
                'resetTokenExpiresInSeconds': 600,
              }),
              200,
            );
          }
          return http.Response(
            jsonEncode({
              'success': false,
              'code': 'INVALID_OTP',
              'message': 'Incorrect verification code. Please try again.',
            }),
            400,
          );
        }
        if (request.url.path.endsWith('/forgot-password/reset-password')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'message': 'Password has been reset successfully.',
            }),
            200,
          );
        }
        return http.Response(jsonEncode({'success': false}), 404);
      }),
      tokenStorage: TokenStorage.inMemory(),
      baseUrl: 'http://localhost:5000/api',
    );

    await tester.pumpWidget(
      MaterialApp(home: LoginScreen(authService: mockAuthService)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Forgot Password?'));
    await tester.pumpAndSettle();

    expect(find.text('Forgot password'), findsOneWidget);
    expect(find.text('Registered Mobile Number'), findsOneWidget);
    expect(find.text('Send OTP'), findsOneWidget);

    // Empty submit shows inline validation
    await tester.tap(find.text('Send OTP'));
    await tester.pumpAndSettle();
    expect(
      find.text('Please enter your registered mobile number.'),
      findsOneWidget,
    );

    // Enter valid 9-digit number and submit -> opens Verification popup
    await tester.enterText(find.byType(TextField).last, '771234567');
    await tester.tap(find.text('Send OTP'));
    await tester.pumpAndSettle();

    expect(find.text('Forgot password'), findsNothing);
    expect(find.text('Verification'), findsOneWidget);
    expect(find.text('Enter 4-Digit SMS Code'), findsOneWidget);
    expect(find.textContaining('00:30', findRichText: true), findsOneWidget);

    // Tap pencil edit button -> redirects back to Forgot password popup
    await tester.tap(find.byTooltip('Edit mobile number'));
    await tester.pumpAndSettle();
    expect(find.text('Forgot password'), findsOneWidget);

    // Send OTP again -> Verification popup opens
    await tester.tap(find.text('Send OTP'));
    await tester.pumpAndSettle();
    expect(find.text('Verification'), findsOneWidget);

    // Wait 30 seconds -> timer hits 00:00 and Resend Code resets to 00:30
    await tester.pump(const Duration(seconds: 30));
    expect(find.textContaining('00:00', findRichText: true), findsOneWidget);

    await tester.tap(find.text('Resend Code'));
    await tester.pump();
    expect(find.textContaining('00:30', findRichText: true), findsOneWidget);

    // Enter WRONG 4 digits first -> shows loading, then Wrong OTP! badge
    final otpFields = find.descendant(
      of: find.byType(SingleChildScrollView).last,
      matching: find.byType(TextField),
    );
    await tester.enterText(otpFields.at(0), '9');
    await tester.enterText(otpFields.at(1), '9');
    await tester.enterText(otpFields.at(2), '9');
    await tester.enterText(otpFields.at(3), '9');
    await tester.tap(find.text('Verify & Reset Password'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Verifying Code...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Wrong OTP!'), findsOneWidget);
    expect(find.text('Verified!'), findsNothing);

    await tester.tap(find.text('Try Again'));
    await tester.pumpAndSettle();
    expect(find.text('Verification'), findsOneWidget);

    // Enter CORRECT demo OTP (1234) -> shows loading, then Verified! -> Create New Password
    await tester.enterText(otpFields.at(0), '1');
    await tester.enterText(otpFields.at(1), '2');
    await tester.enterText(otpFields.at(2), '3');
    await tester.enterText(otpFields.at(3), '4');
    await tester.tap(find.text('Verify & Reset Password'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Verifying Code...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Verified!'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1400));
    await tester.pumpAndSettle();

    expect(find.text('Create New Password'), findsOneWidget);
    expect(find.text('PASSWORD REQUIREMENTS'), findsOneWidget);
    expect(find.text('Reset Password'), findsOneWidget);

    // Enter valid matching passwords and tap Reset Password -> Loading -> Success popup
    final pwFields = find.byType(TextField);
    await tester.enterText(pwFields.at(0), 'Cecil@2026');
    await tester.enterText(pwFields.at(1), 'Cecil@2026');
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Reset Password'));
    await tester.tap(find.text('Reset Password'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('Updating Password...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 850));
    await tester.pumpAndSettle();

    expect(find.text('Password Reset\nSuccessfully'), findsOneWidget);
    expect(find.text('Return to Login'), findsOneWidget);

    // Tap Return to Login -> redirects back to LoginScreen
    await tester.tap(find.text('Return to Login'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('WelcomeScreen fits compact Android & large iOS phone sizes', (
    WidgetTester tester,
  ) async {
    for (final size in const [
      Size(360, 640), // Compact Android
      Size(375, 667), // iPhone SE
      Size(430, 932), // Large iPhone Pro Max
    ]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const CecilGoApp());
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Get Started'), findsOneWidget);

      final screenCenterX = size.width / 2;
      final buttonCenterX = tester.getCenter(find.text('Get Started')).dx;
      expect(buttonCenterX, moreOrLessEquals(screenCenterX, epsilon: 1.0));
    }
  });

  testWidgets('RegisterScreen validates User ID, Terms checkbox, and submits', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    Map<String, dynamic>? registeredPayload;
    await tester.pumpWidget(
      MaterialApp(
        home: RegisterScreen(
          initialRole: CecilGoRole.manager,
          onRegisterSubmit: (payload) => registeredPayload = payload,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Register Your Account'), findsOneWidget);

    // Empty submit shows updated Admin User ID prompt & Terms error
    await tester.ensureVisible(find.text('Register Now'));
    await tester.tap(find.text('Register Now'));
    await tester.pumpAndSettle();

    expect(
      find.text('Please enter the User ID that Admin gave.'),
      findsOneWidget,
    );
    expect(
      find.text('Please agree to the Terms & Privacy Policy.'),
      findsOneWidget,
    );

    // Fill all fields & tick Terms checkbox
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'John Perera');
    await tester.enterText(fields.at(1), '771234567');
    await tester.enterText(fields.at(2), 'MGR012');
    await tester.enterText(fields.at(3), 'Tea@2026');
    await tester.enterText(fields.at(4), 'Tea@2026');

    await tester.ensureVisible(find.byType(AnimatedContainer).last);
    // Tap the Terms checkbox
    await tester.tap(find.byType(AnimatedContainer).last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Register Now'));
    await tester.tap(find.text('Register Now'));
    await tester.pumpAndSettle();

    expect(registeredPayload, {
      'role': 'manager',
      'fullName': 'John Perera',
      'mobile': '+94 771234567',
      'userId': 'MGR012',
      'password': 'Tea@2026',
    });
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'All app screens render without overflow across Android & iOS sizes',
    (WidgetTester tester) async {
      const viewports = [
        Size(360, 640), // Compact Android
        Size(375, 667), // iPhone SE
        Size(393, 852), // iPhone 15 / standard Android
        Size(430, 932), // Large iPhone Pro Max / 20:9 Android
      ];

      final screens = <Widget>[
        const FeatureOnboardingScreen(),
        const WelcomeRoleScreen(),
        const LoginScreen(),
        const RegisterScreen(),
        const CreateNewPasswordScreen(),
        const DashboardScreen(
          user: CecilGoUser(
            id: 'u1',
            userId: 'MGR034',
            fullName: 'John Perera',
            mobile: '+94 771234567',
            role: 'manager',
            isActive: true,
          ),
        ),
        const DashboardScreen(
          initialTab: CecilGoNavTab.map,
          user: CecilGoUser(
            id: 'u2',
            userId: 'ADM-01',
            fullName: 'Factory Admin',
            mobile: '+94 771234567',
            role: 'admin',
            isActive: true,
          ),
        ),
        const DashboardScreen(
          initialTab: CecilGoNavTab.vehicle,
          user: CecilGoUser(
            id: 'u3',
            userId: 'ADM-01',
            fullName: 'Factory Admin',
            mobile: '+94 771234567',
            role: 'admin',
            isActive: true,
          ),
        ),
      ];

      for (final size in viewports) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        for (final screen in screens) {
          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(
                size: size,
                padding: const EdgeInsets.only(top: 47, bottom: 34),
              ),
              child: MaterialApp(home: screen),
            ),
          );
          if (screen is FeatureOnboardingScreen) {
            await tester.pump(const Duration(milliseconds: 500));
          } else {
            await tester.pumpAndSettle();
          }
          expect(
            tester.takeException(),
            isNull,
            reason: '${screen.runtimeType} overflowed on $size',
          );
        }
      }
    },
  );
}
