import 'dart:math';

/// Letters and digits that cannot be confused with each other (no 0/O, 1/I).
const _codeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

/// A 6-character join code not already in [taken].
String newJoinCode(Set<String> taken, [Random? random]) {
  final r = random ?? Random();
  while (true) {
    final code = List.generate(
      6,
      (_) => _codeAlphabet[r.nextInt(_codeAlphabet.length)],
    ).join();
    if (!taken.contains(code)) return code;
  }
}

/// "Gachibowli Gladiators" -> "GG", "Hawks" -> "HAW".
String suggestShortName(String name) {
  final words = name.trim().split(RegExp(r'\s+'))
    ..removeWhere((w) => w.isEmpty);
  if (words.isEmpty) return '';
  if (words.length == 1) {
    return words.first.substring(0, min(3, words.first.length)).toUpperCase();
  }
  return words.take(4).map((w) => w[0]).join().toUpperCase();
}

/// Shape check only ("name@bank"); it does not prove the ID exists.
bool isValidUpiId(String id) =>
    RegExp(r'^[A-Za-z0-9._-]{2,}@[A-Za-z][A-Za-z0-9]+$').hasMatch(id);
