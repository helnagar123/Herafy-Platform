import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/core/utils/validators.dart';

void main() {
  group('Validators.normalizeDigits & normalizePhone', () {
    test('converts Arabic-Indic and Eastern Arabic numerals to ASCII', () {
      expect(Validators.normalizeDigits('٠١٠١٩٤٨٢٧٣١'), '01019482731');
      expect(Validators.normalizeDigits('۰۱۲۳۴۵۶۷۸۹'), '0123456789');
      expect(Validators.normalizePhone(' ٠١٠-١٩٤٨ ٢٧٣١ '), '01019482731');
    });
  });

  group('Validators.egyptianPhone', () {
    test('accepts valid 11-digit Egyptian numbers (010, 011, 012, 015)', () {
      expect(Validators.egyptianPhone('01019482731'), isNull);
      expect(Validators.egyptianPhone('01112345678'), isNull);
      expect(Validators.egyptianPhone('01298765432'), isNull);
      expect(Validators.egyptianPhone('01555555555'), isNull);
      expect(Validators.egyptianPhone('٠١٠١٩٤٨٢٧٣١'), isNull);
    });

    test('rejects empty, short, wrong prefix, or email inputs', () {
      expect(Validators.egyptianPhone(''), 'يرجى إدخال رقم الهاتف');
      expect(Validators.egyptianPhone('   '), 'يرجى إدخال رقم الهاتف');
      expect(
        Validators.egyptianPhone('01012'),
        'يرجى إدخال رقم هاتف مصري صحيح يبدأ بـ 010 أو 011 أو 012 أو 015',
      );
      expect(
        Validators.egyptianPhone('01312345678'),
        'يرجى إدخال رقم هاتف مصري صحيح يبدأ بـ 010 أو 011 أو 012 أو 015',
      );
      expect(
        Validators.egyptianPhone('010123456789'),
        'يرجى إدخال رقم هاتف مصري صحيح يبدأ بـ 010 أو 011 أو 012 أو 015',
      );
      expect(
        Validators.egyptianPhone('user@example.com'),
        'يرجى إدخال رقم هاتف مصري صحيح يبدأ بـ 010 أو 011 أو 012 أو 015',
      );
    });
  });

  group('Validators.loginPassword & newPassword & confirmPassword', () {
    test('loginPassword requires non-empty input', () {
      expect(Validators.loginPassword(''), isNotNull);
      expect(Validators.loginPassword('secret'), isNull);
    });

    test('newPassword enforces >= 8 chars with letters and digits', () {
      expect(Validators.newPassword(''), 'يرجى إدخال كلمة المرور');
      expect(Validators.newPassword('abc1234'), isNotNull);
      expect(Validators.newPassword('abcdefgh'), isNotNull);
      expect(Validators.newPassword('12345678'), isNotNull);
      expect(Validators.newPassword('Herafy12'), isNull);
      expect(Validators.newPassword('حرفي12345'), isNull);
      expect(Validators.newPassword('Herafy١٢'), isNull);
    });

    test('confirmPassword checks exact match', () {
      expect(Validators.confirmPassword('', 'Herafy12'), isNotNull);
      expect(
        Validators.confirmPassword('Different1', 'Herafy12'),
        'كلمتا المرور غير متطابقتين',
      );
      expect(Validators.confirmPassword('Herafy12', 'Herafy12'), isNull);
    });
  });

  group('Validators.otpCode', () {
    test(
      'accepts 6 digits including Arabic-Indic and rejects invalid input',
      () {
        expect(Validators.otpCode('482910'), isNull);
        expect(Validators.otpCode('٤٨٢٩١٠'), isNull);
        expect(Validators.otpCode('12345'), isNotNull);
        expect(Validators.otpCode('12345a'), isNotNull);
        expect(Validators.otpCode(''), isNotNull);
      },
    );
  });
}
