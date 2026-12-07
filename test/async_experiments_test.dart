import 'package:music_album_catalog/album.dart';
import 'package:music_album_catalog/async_experiments.dart';
import 'package:test/test.dart';

void main() {
  group('Future demonstrations', () {
    test('missing await leaves repository unchanged immediately', () async {
      final album = Album.fromCsv('A;B;2020;C;1;3');
      final result = await demonstrateMissingAwait(album);
      expect(result.immediately, 0);
      expect(result.afterAwait, 1);
    });

    test('Future.wait hides partial successes, .wait reports them', () async {
      final result = await compareWaitErrors();
      expect(result.futureWaitError, contains('альбом №2'));
      expect(result.partialSuccesses, 2);
      expect(result.failedOperations, 1);
      expect(result.errors.single, contains('альбом №2'));
    });

    test('zone catches asynchronous error, not surrounding try', () async {
      await expectLater(
        demonstrateUnawaitedError(),
        completion(contains('зона')),
      );
    });
  });
}
