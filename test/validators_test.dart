import 'package:flutter_test/flutter_test.dart';
import 'package:prochain_train/features/auth/validators.dart';
import 'package:prochain_train/l10n/app_localizations_en.dart';

void main() {
  final l10n = AppLocalizationsEn();
  final v = Validators(l10n);

  group('email', () {
    test('is required', () {
      expect(v.email(''), l10n.errEmailRequired);
      expect(v.email('   '), l10n.errEmailRequired);
      expect(v.email(null), l10n.errEmailRequired);
    });

    test('rejects malformed addresses', () {
      for (final bad in [
        'amel',
        'amel@',
        '@example.com',
        'amel@example',
        'a b@example.com',
        'amel@example.c',
      ]) {
        expect(v.email(bad), l10n.errEmailInvalid, reason: bad);
      }
    });

    test('accepts valid addresses, ignoring surrounding spaces', () {
      for (final ok in [
        'amel@example.com',
        ' amel.b+trains@mail.example.tn ',
      ]) {
        expect(v.email(ok), isNull, reason: ok);
      }
    });
  });

  group('new password', () {
    test(
      'is required',
      () => expect(v.newPassword(''), l10n.errPasswordRequired),
    );
    test(
      'needs 8 characters',
      () => expect(v.newPassword('abc1234'), l10n.errPasswordTooShort),
    );
    test('needs a letter and a digit', () {
      expect(v.newPassword('abcdefgh'), l10n.errPasswordWeak);
      expect(v.newPassword('12345678'), l10n.errPasswordWeak);
    });
    test('accepts letters in any script', () {
      expect(v.newPassword('train2027'), isNull);
      expect(v.newPassword('قطار12345'), isNull);
    });
  });

  test('an existing password only needs to be filled in', () {
    expect(v.existingPassword(''), l10n.errPasswordRequired);
    expect(v.existingPassword('abc'), isNull);
  });

  test('the confirmation must match the password', () {
    var password = 'train2027';
    final confirm = v.confirmPassword(() => password);
    expect(confirm(''), l10n.errPasswordRequired);
    expect(confirm('train2026'), l10n.errPasswordMismatch);
    expect(confirm('train2027'), isNull);
    password = 'changed99';
    expect(confirm('train2027'), l10n.errPasswordMismatch);
  });

  group('name', () {
    test('is required', () => expect(v.name('  '), l10n.errNameRequired));
    test('needs 2 characters', () => expect(v.name('A'), l10n.errNameTooShort));
    test('accepts a name', () => expect(v.name('أمل'), isNull));
  });
}
