import 'dart:math';

const _letters = 'abcdefghijklmnopqrstuvwxyz';
const _lettersAndDigits = '${_letters}0123456789';
const recordIdLength = 12;

final Random _random = Random.secure();

/// What [newRecordId] makes: 12 of `a`–`z` and `0`–`9`, the first a letter.
final RegExp recordIdPattern = RegExp(
  '^[a-z][a-z0-9]{${recordIdLength - 1}}\$',
);

/// A new random id, about 62 bits: a device's id, or a record with no place
/// to name it (a highlight, a note). Shorter than a UUID because every sync
/// reads every id (`sheet-sync-design.md`, *Decided*).
String newRecordId() {
  final id = StringBuffer(_letters[_random.nextInt(_letters.length)]);
  for (var i = 1; i < recordIdLength; i++) {
    id.write(_lettersAndDigits[_random.nextInt(_lettersAndDigits.length)]);
  }
  return id.toString();
}
