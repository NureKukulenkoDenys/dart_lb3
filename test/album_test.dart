import 'package:music_album_catalog/album.dart';
import 'package:music_album_catalog/album_extensions.dart';
import 'package:test/test.dart';

void main() {
  const csv = 'Nirvana;Nevermind;1991;DGC;12;49';

  test('fromCsv parses all six fields', () {
    final album = Album.fromCsv(csv);
    expect(album.artist, 'Nirvana');
    expect(album.title, 'Nevermind');
    expect(album.year, 1991);
    expect(album.label, 'DGC');
    expect(album.trackCount, 12);
    expect(album.duration, const Duration(minutes: 49));
  });

  test('fromCsv trims whitespace around columns', () {
    final album = Album.fromCsv(' Nirvana ; Nevermind ; 1991 ; DGC ; 12 ; 49 ');
    expect(album.artist, 'Nirvana');
    expect(album.title, 'Nevermind');
    expect(album.label, 'DGC');
  });

  test('fromCsv rejects wrong number of columns', () {
    expect(() => Album.fromCsv('bad;row'), throwsFormatException);
    expect(() => Album.fromCsv('$csv;extra'), throwsFormatException);
  });

  test('fromCsv rejects non-integer columns', () {
    expect(
      () => Album.fromCsv('Nirvana;Nevermind;year;DGC;12;49'),
      throwsFormatException,
    );
    expect(
      () => Album.fromCsv('Nirvana;Nevermind;1991;DGC;many;49'),
      throwsFormatException,
    );
    expect(
      () => Album.fromCsv('Nirvana;Nevermind;1991;DGC;12;long'),
      throwsFormatException,
    );
  });

  test('primary constructor rejects blank text fields', () {
    expect(
      () => Album(' ', 'B', 2000, 'C', 1, const Duration(minutes: 2)),
      throwsArgumentError,
    );
    expect(
      () => Album('A', '', 2000, 'C', 1, const Duration(minutes: 2)),
      throwsArgumentError,
    );
    expect(
      () => Album('A', 'B', 2000, ' ', 1, const Duration(minutes: 2)),
      throwsArgumentError,
    );
  });

  test('primary constructor rejects out-of-range years', () {
    expect(
      () => Album('A', 'B', 1800, 'C', 1, const Duration(minutes: 2)),
      throwsRangeError,
    );
    expect(
      () => Album('A', 'B', 2101, 'C', 1, const Duration(minutes: 2)),
      throwsRangeError,
    );
  });

  test('primary constructor rejects non-positive tracks and duration', () {
    expect(
      () => Album('A', 'B', 2000, 'C', 0, const Duration(minutes: 2)),
      throwsArgumentError,
    );
    expect(
      () => Album('A', 'B', 2000, 'C', 1, Duration.zero),
      throwsArgumentError,
    );
  });

  test('domain year boundaries are valid', () {
    final low = Album('A', 'B', 1900, 'C', 1, const Duration(minutes: 2));
    final high = Album('A', 'B', 2100, 'C', 1, const Duration(minutes: 2));
    expect(low.year, 1900);
    expect(high.year, 2100);
  });

  test('value equality and hashCode deduplicate Set', () {
    final a = Album.fromCsv(csv);
    final b = Album.fromCsv(csv);
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(<Album>{a, b}.length, 1);
  });

  test('albums with different fields are unequal', () {
    final a = Album.fromCsv(csv);
    final b = Album.fromCsv('Nirvana;Nevermind;1991;DGC;13;49');
    expect(a == b, isFalse);
  });

  test('fallback factory returns cached instance', () {
    expect(identical(Album.unknown(), Album.unknown()), isTrue);
  });

  test('computed duration per track uses seconds', () {
    expect(Album.fromCsv(csv).averageTrackDuration.inSeconds, 245);
  });

  test('id is stable across text case', () {
    final a = Album.fromCsv(csv);
    final b = Album.fromCsv('nirvana;NEVERMIND;1991;DGC;12;49');
    expect(a.id, b.id);
  });

  test('extension removes redundant spaces', () {
    expect('  The   Wall  '.asCatalogTitle, 'The Wall');
    expect(''.asCatalogTitle, isEmpty);
  });
}
