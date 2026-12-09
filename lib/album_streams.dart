import 'dart:async';

import 'album.dart';

sealed class AlbumEvent {
  const AlbumEvent(this.id);

  final String id;
}

final class AlbumSaved extends AlbumEvent {
  const AlbumSaved(super.id);
}

final class AlbumRemoved extends AlbumEvent {
  const AlbumRemoved(super.id);
}

final class AlbumEventController {
  final StreamController<AlbumEvent> _controller =
      StreamController<AlbumEvent>();

  Stream<AlbumEvent> get stream => _controller.stream;

  void add(AlbumEvent event) => _controller.add(event);

  void addError(Object error) => _controller.addError(error);

  Future<void> close() => _controller.close();
}

Stream<Album> albumGenerator(
  Iterable<Album> albums, {
  Duration interval = const Duration(milliseconds: 10),
  void Function()? onStart,
}) async* {
  onStart?.call();
  for (final album in albums) {
    await Future<void>.delayed(interval);
    yield album;
  }
}

Future<List<String>> demonstrateBufferedEvents() async {
  final controller = AlbumEventController();
  controller.add(const AlbumSaved('album-1'));
  controller.add(const AlbumRemoved('album-2'));
  controller.add(const AlbumSaved('album-3'));
  final events = <String>[];
  final reading = () async {
    await for (final event in controller.stream) {
      events.add(event.id);
    }
  }();
  await controller.close();
  await reading;
  return events;
}

Future<List<String>> demonstrateListenCancellation() async {
  final received = <String>[];
  final done = Completer<void>();
  final subscription = albumGenerator(
    <Album>[
      Album.fromCsv('Pink Floyd;The Wall;1979;Harvest;26;81'),
      Album.fromCsv('Nirvana;Nevermind;1991;DGC;12;49'),
    ],
    interval: Duration.zero,
  ).listen((album) => received.add(album.title), onDone: done.complete);
  try {
    await done.future;
  } finally {
    await subscription.cancel();
  }
  return received;
}

Stream<String> eventsWithError() async* {
  yield 'album-1';
  yield* Stream<String>.error(StateError('Джерело даних недоступне'));
  yield 'album-3';
}

Future<({List<String> awaitFor, List<String> listen, int errors})>
demonstrateStreamErrors() async {
  final fromAwaitFor = <String>[];
  try {
    await for (final event in eventsWithError()) {
      fromAwaitFor.add(event);
    }
  } on StateError {
    fromAwaitFor.add('Зупинено на помилці');
  }

  final fromListen = <String>[];
  var errors = 0;
  final done = Completer<void>();
  final subscription = eventsWithError().listen(
    fromListen.add,
    onError: (Object error, StackTrace stack) {
      errors++;
    },
    onDone: done.complete,
    cancelOnError: false,
  );
  try {
    await done.future;
  } finally {
    await subscription.cancel();
  }
  return (awaitFor: fromAwaitFor, listen: fromListen, errors: errors);
}

Future<String> demonstrateSingleSubscription() async {
  final controller = StreamController<int>();
  final first = controller.stream.listen((_) {});
  var message = 'Друга підписка дозволена';
  try {
    final second = controller.stream.listen((_) {});
    await second.cancel();
  } on StateError catch (error) {
    message = error.toString();
  }
  await first.cancel();
  await controller.close();
  return message;
}

Future<({List<int> first, List<int> second})> demonstrateBroadcast() async {
  final controller = StreamController<int>.broadcast();
  final first = <int>[];
  final second = <int>[];
  final one = controller.stream.listen(first.add);
  final two = controller.stream.listen(second.add);
  controller.add(10);
  controller.add(20);
  await controller.close();
  await one.cancel();
  await two.cancel();
  return (first: first, second: second);
}

Future<List<String>> demonstrateEventPipeline() async {
  final events = Stream<AlbumEvent>.fromIterable(<AlbumEvent>[
    const AlbumSaved('pink-floyd'),
    const AlbumRemoved('nirvana'),
    const AlbumSaved('daft-punk'),
    const AlbumSaved('radiohead'),
  ]);
  return events
      .where((event) => event is AlbumSaved)
      .map((event) => event.id.toUpperCase())
      .take(2)
      .toList();
}
