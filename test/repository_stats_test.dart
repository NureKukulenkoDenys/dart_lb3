import 'package:music_album_catalog/album.dart';
import 'package:music_album_catalog/album_stats.dart';
import 'package:music_album_catalog/repository.dart';
import 'package:test/test.dart';

void main() {
  const csv = 'Nirvana;Nevermind;1991;DGC;12;49';

  test('repository supports typed lookup and filtering', () {
    final repository = Repository<Album>();
    final album = Album.fromCsv(csv);
    repository.add(album);
    expect(repository.findById(album.id), same(album));
    expect(repository.where((entry) => entry.year < 2000).length, 1);
    expect(repository.findById('missing'), isNull);
    expect(repository.all.length, 1);
    expect(repository.length, 1);
  });

  test('repository replaces an entry with the same identifier', () {
    final repository = Repository<Album>();
    final a = Album.fromCsv(csv);
    final b = Album.fromCsv('Nirvana;Nevermind;1991;DGC;13;49');
    repository.add(a);
    repository.add(b);
    expect(repository.length, 1);
    expect(repository.findById(a.id), same(b));
  });

  test('repository exposes unmodifiable copy of its items', () {
    final repository = Repository<Album>();
    final a = Album.fromCsv(csv);
    repository.add(a);
    final snapshot = repository.all;
    expect(() => snapshot.add(a), throwsUnsupportedError);
    repository.add(Album.fromCsv('Queen;A Night at the Opera;1975;EMI;12;43'));
    expect(snapshot.length, 1);
    expect(repository.all.length, 2);
  });

  test('named record aggregates correctly and guarded patterns classify', () {
    final albums = <Album>[
      Album.fromCsv(csv),
      Album.fromCsv('Queen;A Night at the Opera;1975;EMI;12;43'),
    ];
    final (:count, :totalTracks, :totalDuration) = summarizeAlbums(albums);
    expect(count, 2);
    expect(totalTracks, 24);
    expect(totalDuration.inMinutes, 92);
    expect(classifyAlbum(albums.first), 'Розширений повноформатний альбом');
    expect(classifyAlbum(albums.last), 'Стандартний альбом');
  });

  test('summarization of empty iterable produces zero values', () {
    final stats = summarizeAlbums(<Album>[]);
    expect(stats.count, 0);
    expect(stats.totalTracks, 0);
    expect(stats.totalDuration, Duration.zero);
  });

  test('classifyAlbum handles mini albums and 45 minute boundary', () {
    final mini = Album('A', 'Mini', 2020, 'C', 4, const Duration(minutes: 15));
    final extended = Album(
      'B',
      'Full',
      2020,
      'C',
      12,
      const Duration(minutes: 45),
    );
    expect(classifyAlbum(mini), 'Мініальбом');
    expect(classifyAlbum(extended), 'Розширений повноформатний альбом');
  });
}
