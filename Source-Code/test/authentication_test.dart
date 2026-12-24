import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:senior_sync/core/models/user.dart';
import 'package:senior_sync/features/authentication/data/auth_validators.dart';
import 'package:senior_sync/features/authentication/data/authentication_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues(<String, Object>{});

  group('AuthValidators', () {
    test('accepts valid name, email, mobile, and password', () {
      expect(AuthValidators.requiredName('Alex Morgan'), isNull);
      expect(
        AuthValidators.emailOrMobile('alex@example.com'),
        isNull,
      );
      expect(
        AuthValidators.emailOrMobile('+91 9876543210'),
        isNull,
      );
      expect(AuthValidators.password('welcome123'), isNull);
      expect(
        AuthValidators.confirmPassword('welcome123', 'welcome123'),
        isNull,
      );
    });

    test('rejects invalid name, identifier, password, and confirmation', () {
      expect(AuthValidators.requiredName(''), isNotNull);
      expect(AuthValidators.emailOrMobile('not-valid'), isNotNull);
      expect(AuthValidators.password('short'), isNotNull);
      expect(
        AuthValidators.confirmPassword('different', 'welcome123'),
        isNotNull,
      );
      expect(AuthValidators.resetCode('123'), isNotNull);
      expect(AuthValidators.resetCode('123456'), isNull);
    });
  });

  group('demo authentication', () {
    test('registers and signs in an email account', () async {
      final LocalAuthenticationService auth =
          LocalAuthenticationService.instance;

      final User registered = await auth.register(
        name: 'Alex Morgan',
        email: 'alex@example.com',
        password: 'welcome123',
        role: 'Senior Citizen',
      );
      final User signedIn = await auth.signIn(
        email: 'alex@example.com',
        password: 'welcome123',
      );

      expect(registered.name, 'Alex Morgan');
      expect(signedIn.email, 'alex@example.com');
      expect(signedIn.role.name, 'seniorCitizen');
    });

    test('rejects invalid sign-in and registration submissions', () async {
      final LocalAuthenticationService auth =
          LocalAuthenticationService.instance;

      await expectLater(
        auth.signIn(email: 'missing@example.com', password: 'welcome123'),
        throwsArgumentError,
      );
      await expectLater(
        auth.signIn(email: 'alex@example.com', password: 'short'),
        throwsArgumentError,
      );
      await expectLater(
        auth.register(
          name: '',
          email: 'alex@example.com',
          password: 'welcome123',
          role: 'Senior Citizen',
        ),
        throwsArgumentError,
      );
    });

    test('demo password reset validates required values', () async {
      final LocalAuthenticationService auth =
          LocalAuthenticationService.instance;

      await auth.requestPasswordReset('alex@example.com');
      await auth.resetPassword(
        emailOrMobile: 'alex@example.com',
        code: '123456',
        newPassword: 'newwelcome123',
      );

      await expectLater(
        auth.resetPassword(
          emailOrMobile: 'alex@example.com',
          code: '',
          newPassword: 'short',
        ),
        throwsArgumentError,
      );
    });
  });
}
