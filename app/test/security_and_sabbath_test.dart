import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hema/core/config/env.dart';
import 'package:hema/core/data/models.dart';
import 'package:hema/core/sabbath/sunset.dart';
import 'package:hema/features/auth/auth_repository.dart';

String _jwt(Map<String, Object> payload) {
  String b64(Object o) => base64Url.encode(utf8.encode(jsonEncode(o))).replaceAll('=', '');
  return '${b64({'alg': 'HS256', 'typ': 'JWT'})}.${b64(payload)}.signature';
}

void main() {
  group('Env refuses keys that bypass row level security', () {
    test('service_role JWT is rejected', () {
      expect(Env.isPrivilegedKey(_jwt({'role': 'service_role'})), isTrue);
    });
    test('new-style secret key is rejected', () {
      expect(Env.isPrivilegedKey('sb_secret_abc123'), isTrue);
    });
    test('anon JWT and publishable key are accepted', () {
      expect(Env.isPrivilegedKey(_jwt({'role': 'anon'})), isFalse);
      expect(Env.isPrivilegedKey('sb_publishable_abc123'), isFalse);
    });
  });

  group('password rule matches the server (10+, upper, lower, digit)', () {
    test('weak passwords fail', () {
      for (final p in ['short1A', 'alllowercase123', 'ALLUPPERCASE123', 'NoDigitsHereAtAll']) {
        expect(AuthRepository.isStrongPassword(p), isFalse, reason: p);
      }
    });
    test('strong password passes', () {
      expect(AuthRepository.isStrongPassword('Mlima2026Sabato'), isTrue);
    });
  });

  group('role terms', () {
    final a = RoleAssignment(
      id: 'x', orgId: 'o', role: AppRole.clerk,
      termStart: DateTime(2026, 1, 1), termEnd: DateTime(2026, 12, 31),
    );
    test('active inside the term, inclusive', () {
      expect(a.isActiveOn(DateTime(2026, 1, 1)), isTrue);
      expect(a.isActiveOn(DateTime(2026, 12, 31, 23, 59)), isTrue);
    });
    test('ends automatically after term_end', () {
      expect(a.isActiveOn(DateTime(2027, 1, 1)), isFalse);
      expect(a.isActiveOn(DateTime(2025, 12, 31)), isFalse);
    });
  });

  group('Sabbath sunset', () {
    // Maua, Kenya (near the equator): sunset is always close to 18:30-18:50 EAT.
    const lat = 0.2321, lng = 37.9405;

    // Real values: earliest ~18:15 EAT in late October, latest ~18:45 EAT in February.
    test('sunset in Maua falls between 18:10 and 18:50 Nairobi time all year', () {
      for (var m = 1; m <= 12; m++) {
        final s = Sunset.utc(DateTime.utc(2026, m, 15), lat, lng)!;
        final minutes = s.hour * 60 + s.minute;
        expect(minutes, inInclusiveRange(15 * 60 + 10, 15 * 60 + 50), reason: 'month $m: $s');
      }
    });

    test('a Wednesday points at the coming Friday sunset', () {
      final w = Sunset.nextSabbath(DateTime.utc(2026, 12, 2, 9), lat, lng)!; // Wed
      expect(w.start.weekday, DateTime.friday);
      expect(w.end.weekday, DateTime.saturday);
      expect(w.isNow, isFalse);
    });

    test('Saturday morning is inside the Sabbath', () {
      final w = Sunset.nextSabbath(DateTime.utc(2026, 12, 5, 7), lat, lng)!; // Sat 10:00 EAT
      expect(w.isNow, isTrue);
    });

    test('Saturday after sunset moves to next week', () {
      final w = Sunset.nextSabbath(DateTime.utc(2026, 12, 5, 17), lat, lng)!; // Sat 20:00 EAT
      expect(w.isNow, isFalse);
      expect(w.start.day, 11);
    });
  });
}
