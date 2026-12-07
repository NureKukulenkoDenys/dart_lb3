import 'package:music_album_catalog/album.dart';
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
}
