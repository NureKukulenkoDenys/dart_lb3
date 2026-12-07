import 'package:music_album_catalog/album.dart';
import 'package:music_album_catalog/async_repository.dart';
import 'package:test/test.dart';

void main() {
  const csv = 'Nirvana;Nevermind;1991;DGC;12;49';
  late AsyncRepository<Album> repository;
  late Album album;

  setUp(() {
    repository = AsyncRepository<Album>(latency: Duration.zero);
    album = Album.fromCsv(csv);
  });

  group('AsyncRepository', () {
    test('save and load return the same album', () async {
      await repository.save(album);
      await expectLater(repository.load(album.id), completion(album));
    });

    test('load missing id returns null', () async {
      await expectLater(repository.load('absent'), completion(isNull));
    });

    test('delete returns true and removes entry', () async {
      await repository.save(album);
      await expectLater(repository.delete(album.id), completion(isTrue));
      expect(await repository.load(album.id), isNull);
    });

    test('delete missing id returns false', () async {
      await expectLater(repository.delete('absent'), completion(isFalse));
    });

    test('loadAll produces unmodifiable copy', () async {
      await repository.save(album);
      final items = await repository.loadAll();
      expect(items, hasLength(1));
      expect(() => items.clear(), throwsUnsupportedError);
    });
  });
}
