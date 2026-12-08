import 'package:music_album_catalog/album.dart';
import 'package:music_album_catalog/album_streams.dart';
import 'package:test/test.dart';

void main() {
  group('Album streams', () {
    test('async generator is lazy and preserves event order', () async {
      var started = false;
      final album1 = Album.fromCsv('A;First;2020;Label;2;10');
      final album2 = Album.fromCsv('B;Second;2021;Label;3;15');
      final stream = albumGenerator(
        <Album>[album1, album2],
        interval: Duration.zero,
        onStart: () => started = true,
      );
      expect(started, isFalse);
      await expectLater(
        stream,
        emitsInOrder(<Object>[album1, album2, emitsDone]),
      );
      expect(started, isTrue);
    });

    test('three early events are buffered in order', () async {
      await expectLater(
        demonstrateBufferedEvents(),
        completion(<String>['album-1', 'album-2', 'album-3']),
      );
    });

    test('listen receives events and closes subscription', () async {
      expect(await demonstrateListenCancellation(), <String>[
        'The Wall',
        'Nevermind',
      ]);
    });

    test('await for stops at first error, listen continues', () async {
      final result = await demonstrateStreamErrors();
      expect(result.awaitFor, <String>['album-1', 'Зупинено на помилці']);
      expect(result.listen, <String>['album-1', 'album-3']);
      expect(result.errors, 1);
    });

    test('single-subscription stream refuses second listener', () async {
      expect(await demonstrateSingleSubscription(), contains('already been'));
    });

    test('broadcast delivers events to both listeners', () async {
      final result = await demonstrateBroadcast();
      expect(result.first, <int>[10, 20]);
      expect(result.second, <int>[10, 20]);
    });

    test('where map take pipeline returns only saved events', () async {
      expect(await demonstrateEventPipeline(), <String>[
        'PINK-FLOYD',
        'DAFT-PUNK',
      ]);
    });
  });
}
