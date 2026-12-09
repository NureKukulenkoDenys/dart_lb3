import 'package:music_album_catalog/album.dart';
import 'package:music_album_catalog/album_streams.dart';
import 'package:music_album_catalog/album_isolate.dart';
import 'package:music_album_catalog/async_experiments.dart';
import 'package:music_album_catalog/async_repository.dart';

Future<void> main() async {
  final catalog = AsyncRepository<Album>();
  final album = Album.fromCsv(
    'Pink Floyd;The Dark Side of the Moon;1973;Harvest;10;43',
  );
  await catalog.save(album);
  print('Завантажено: ${await catalog.load(album.id)}');
  print('Видалено: ${await catalog.delete(album.id)}');

  final missing = await demonstrateMissingAwait(album);
  print('Без await: ${missing.immediately} → ${missing.afterAwait}');
  final wait = await benchmarkWaits();
  print('Послідовно: ${wait.sequentialMs} мс');
  print('Паралельно: ${wait.concurrentMs} мс');
  final errors = await compareWaitErrors();
  print('Future.wait: ${errors.futureWaitError}');
  print('.wait: ${errors.partialSuccesses} успішні, '
      '${errors.failedOperations} помилка');
  print(await demonstrateUnawaitedError());

  var started = false;
  final stream = albumGenerator(<Album>[album], onStart: () => started = true);
  print('Генератор до підписки: $started');
  await for (final record in stream) {
    print('Stream: ${record.title}');
  }
  print('Генератор після підписки: $started');
  print('Події до підписки: ${await demonstrateBufferedEvents()}');
  print('listen: ${await demonstrateListenCancellation()}');
  print('Помилки потоку: ${await demonstrateStreamErrors()}');
  print('Друга підписка: ${await demonstrateSingleSubscription()}');
  print('Broadcast: ${await demonstrateBroadcast()}');
  print('where/map/take: ${await demonstrateEventPipeline()}');
  final cpu = await benchmarkIsolate();
  print('Синхронно: ${cpu.mainMs} мс, isolate: ${cpu.isolateMs} мс');
  print('Однакові обчислення: ${cpu.mainResult == cpu.isolateResult}');
  print('Глобальна змінна: ${await demonstrateIsolateGlobals()}');
}
