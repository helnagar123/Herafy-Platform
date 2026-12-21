import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/core/utils/validators.dart';

void main() {
  group('Validators.normalizeDigits, normalizePhone & normalizeEmail', () {
    test('converts Arabic-Indic and Eastern Arabic numerals to ASCII', () {
      expect(Validators.normalizeDigits('٠١٠١٩٤٨٢٧٣١'), '01019482731');
      expect(Validators.normalizeDigits('۰۱۲۳۴۵۶۷۸۹'), '0123456789');
      expect(Validators.normalizePhone(' ٠١٠-١٩٤٨ ٢٧٣١ '), '01019482731');
      expect(
        Validators.normalizeEmail('  Ahmed.Hassan@Example.COM '),
        'ahmed.hassan@example.com',
      );
    });
  });

  group('Validators.fullName & email', () {
    test('validates full name required and <= 150 chars', () {
      expect(Validators.fullName(''), 'يرجى إدخال الاسم الكامل');
      expect(Validators.fullName('   '), 'يرجى إدخال الاسم الكامل');
      expect(Validators.fullName('أحمد حسن'), isNull);
      expect(Validators.fullName('a' * 151), isNotNull);
    });

    test('validates email format and required', () {
      expect(Validators.email(''), 'يرجى إدخال البريد الإلكتروني');
      expect(Validators.email('not-an-email'), 'يرجى إدخال بريد إلكتروني صحيح');
      expect(Validators.email('ahmed@herafy.eg'), isNull);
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

    test(
      'newPassword aligns with Backend Identity (>=8, upper, lower, digit)',
      () {
        expect(Validators.newPassword(''), 'يرجى إدخال كلمة المرور');
        expect(Validators.newPassword('Abc1234'), isNotNull); // < 8
        expect(Validators.newPassword('herafy123'), isNotNull); // no upper
        expect(Validators.newPassword('HERAFY123'), isNotNull); // no lower
        expect(Validators.newPassword('HerafyAbc'), isNotNull); // no digit
        expect(Validators.newPassword('Herafy12'), isNull);
        expect(Validators.newPassword('Herafy١٢'), isNull);
      },
    );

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
