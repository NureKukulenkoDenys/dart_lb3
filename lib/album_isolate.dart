import 'dart:isolate';

typedef IsolateBenchmark = ({
  int mainMs,
  int isolateMs,
  int mainResult,
  int isolateResult,
});

int globalAlbumRevision = 0;

int computeCatalogMetric(List<int> values) {
  const modulus = 1000000007;
  var total = 0;
  for (var repetition = 0; repetition < 8; repetition++) {
    for (final value in values) {
      total = (total + (value * value + repetition) % 997) % modulus;
    }
  }
  return total;
}

Future<IsolateBenchmark> benchmarkIsolate({int itemCount = 150000}) async {
  final values = List<int>.generate(itemCount, (i) => (i * 37) % 1000);
  final timer = Stopwatch()..start();
  final mainResult = computeCatalogMetric(values);
  final mainMs = timer.elapsedMilliseconds;

  timer
    ..reset()
    ..start();
  final isolateResult = await Isolate.run(() => computeCatalogMetric(values));
  final isolateMs = timer.elapsedMilliseconds;
  timer.stop();

  return (
    mainMs: mainMs,
    isolateMs: isolateMs,
    mainResult: mainResult,
    isolateResult: isolateResult,
  );
}

Future<({int inIsolate, int inMain})> demonstrateIsolateGlobals() async {
  globalAlbumRevision = 8;
  final inIsolate = await Isolate.run(() {
    globalAlbumRevision = 99;
    return globalAlbumRevision;
  });
  return (inIsolate: inIsolate, inMain: globalAlbumRevision);
}
