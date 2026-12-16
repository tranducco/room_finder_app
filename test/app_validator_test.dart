import 'package:flutter_test/flutter_test.dart';
import 'package:room_finder_app/core/utils/app_validator.dart';

void main() {
  group('AppValidator.validateEmail', () {
    test('rejects null or empty email', () {
      expect(AppValidator.validateEmail(null), isNotNull);
      expect(AppValidator.validateEmail(''), isNotNull);
      expect(AppValidator.validateEmail('   '), isNotNull);
    });

    test('rejects non-@gmail.com domains', () {
      expect(AppValidator.validateEmail('user@yahoo.com'), isNotNull);
      expect(AppValidator.validateEmail('user@hotmail.com'), isNotNull);
      expect(AppValidator.validateEmail('user@e.tlu.edu.vn'), isNotNull);
      expect(AppValidator.validateEmail('invalid-email'), isNotNull);
    });

    test('accepts valid @gmail.com addresses with trimming', () {
      expect(AppValidator.validateEmail('tranducco@gmail.com'), isNull);
      expect(AppValidator.validateEmail('  nguyen.van_a+1@gmail.com  '), isNull);
    });
  });

  group('AppValidator.validatePassword', () {
    test('rejects null or empty password', () {
      expect(AppValidator.validatePassword(null), isNotNull);
      expect(AppValidator.validatePassword(''), isNotNull);
    });

    test('rejects password shorter than 8 characters', () {
      expect(AppValidator.validatePassword('Ab1@567'), contains('8 ký tự'));
    });

    test('rejects password missing uppercase letter', () {
      expect(AppValidator.validatePassword('abcdef1@'), contains('viết hoa'));
    });

    test('rejects password missing digit', () {
      expect(AppValidator.validatePassword('Abcdefg@'), contains('chữ số'));
    });

    test('rejects password missing special character', () {
      expect(AppValidator.validatePassword('Abcdef12'), contains('ký tự đặc biệt'));
    });

    test('accepts strong password meeting all criteria', () {
      expect(AppValidator.validatePassword('TroTot123@'), isNull);
      expect(AppValidator.validatePassword('Admin#2026'), isNull);
    });
  });

  group('AppValidator.validateConfirmPassword', () {
    test('rejects empty or mismatched confirmation password', () {
      expect(AppValidator.validateConfirmPassword('', 'TroTot123@'), isNotNull);
      expect(AppValidator.validateConfirmPassword('TroTot123!', 'TroTot123@'), contains('không khớp'));
    });

    test('accepts matching confirmation password', () {
      expect(AppValidator.validateConfirmPassword('TroTot123@', 'TroTot123@'), isNull);
    });
  });

  group('AppValidator.validateFullName', () {
    test('rejects empty or single-character full name', () {
      expect(AppValidator.validateFullName(null), isNotNull);
      expect(AppValidator.validateFullName('   '), isNotNull);
      expect(AppValidator.validateFullName('A'), contains('2 ký tự'));
    });

    test('accepts valid Vietnamese full names', () {
      expect(AppValidator.validateFullName('Trần Đức Cơ'), isNull);
      expect(AppValidator.validateFullName('An'), isNull);
    });
  });

  group('AppValidator.validatePhone', () {
    test('rejects empty, wrong length, or non-zero-prefixed phone numbers', () {
      expect(AppValidator.validatePhone(null), isNotNull);
      expect(AppValidator.validatePhone(''), isNotNull);
      expect(AppValidator.validatePhone('091234567'), isNotNull); // 9 digits
      expect(AppValidator.validatePhone('09123456789'), isNotNull); // 11 digits
      expect(AppValidator.validatePhone('8491234567'), isNotNull); // not starting with 0
      expect(AppValidator.validatePhone('09123abcde'), isNotNull);
    });

    test('accepts valid 10-digit Vietnamese phone numbers starting with 0', () {
      expect(AppValidator.validatePhone('0912345678'), isNull);
      expect(AppValidator.validatePhone('  0703672162  '), isNull);
    });
  });
}
