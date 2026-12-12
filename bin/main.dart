import 'package:music_album_catalog/album.dart';
import 'package:music_album_catalog/album_isolate.dart';
import 'package:music_album_catalog/album_streams.dart';
import 'package:music_album_catalog/async_experiments.dart';
import 'package:music_album_catalog/async_repository.dart';

/// Послідовно демонструє асинхронні операції, потоки та ізоляти.
Future<void> main() async {
  print('ЛР №3 — Асинхронна та паралельна обробка альбомів');
  final repository = AsyncRepository<Album>();
  final albums = <Album>[
    Album.fromCsv('Pink Floyd;The Dark Side of the Moon;1973;Harvest;10;43'),
    Album.fromCsv('Nirvana;Nevermind;1991;DGC;12;49'),
    Album.fromCsv('Daft Punk;Discovery;2001;Virgin;14;60'),
  ];
  for (final album in albums) {
    await repository.save(album);
  }
  print('Збережено альбомів: ${repository.length}');
  print('Пошук: ${await repository.load(albums.first.id)}');
  print('Видалено: ${await repository.delete(albums.last.id)}');
  final missing = await demonstrateMissingAwait(albums.first);
  print(
    'Без await: одразу=${missing.immediately}, після очікування=${missing.afterAwait}',
  );
  final benchmark = await benchmarkWaits();
  print(
    'Три операції по 500 мс: послідовно ${benchmark.sequentialMs} мс, одночасно ${benchmark.concurrentMs} мс',
  );
  final failures = await compareWaitErrors();
  print('Future.wait: ${failures.futureWaitError}');
  print(
    '.wait: ${failures.partialSuccesses} результати, ${failures.failedOperations} помилка; ${failures.errors}',
  );
  print('Асинхронний try/catch: ${await demonstrateUnawaitedError()}');
  var generatorStarted = false;
  final generator = albumGenerator(
    albums,
    onStart: () => generatorStarted = true,
  );
  print('До підписки генератор активний: $generatorStarted');
  await for (final album in generator) {
    print('Надійшов альбом: ${album.title}');
  }
  print('Після підписки генератор активний: $generatorStarted');
  print('Події до підписки: ${await demonstrateBufferedEvents()}');
  print('Підписка listen: ${await demonstrateListenCancellation()}');
  final streamErrors = await demonstrateStreamErrors();
  print('await for: ${streamErrors.awaitFor}');
  print(
    'listen(cancelOnError: false): ${streamErrors.listen}, помилок=${streamErrors.errors}',
  );
  print('Single subscription: ${await demonstrateSingleSubscription()}');
  print('Broadcast: ${await demonstrateBroadcast()}');
  print('where/map/take: ${await demonstrateEventPipeline()}');
  final cpu = await benchmarkIsolate();
  print(
    'Важке обчислення: main=${cpu.mainMs} мс, Isolate.run=${cpu.isolateMs} мс',
  );
  print('Навантаження: ${cpu.itemCount} значень × ${cpu.passes} проходів');
  print(
    'Таймер 20 мс: mainTicks=${cpu.mainTicks}, workerTicks=${cpu.workerTicks}',
  );
  print(
    'Затримка першого тіку main=${cpu.mainFirstTickMs} мс; максимальна пауза worker=${cpu.workerMaxGapMs} мс',
  );
  print('Результати збігаються: ${cpu.mainResult == cpu.isolateResult}');
  print('Глобальний стан: ${await demonstrateIsolateGlobals()}');
  // Машиночитний рядок для автоматичного формування таблиці звіту.
  print(
    'BENCHMARK sequential=${benchmark.sequentialMs} concurrent=${benchmark.concurrentMs} items=${cpu.itemCount} passes=${cpu.passes} main=${cpu.mainMs} worker=${cpu.isolateMs} mainTicks=${cpu.mainTicks} workerTicks=${cpu.workerTicks} firstTick=${cpu.mainFirstTickMs} workerGap=${cpu.workerMaxGapMs}',
  );
}
