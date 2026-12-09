import 'package:music_album_catalog/album_isolate.dart';
import 'package:test/test.dart';

void main() {
  group('Isolate demonstrations', () {
    test('result is the same inside and outside isolate', () async {
      final result = await benchmarkIsolate(itemCount: 50);
      expect(result.mainResult, result.isolateResult);
    });

    test('worker changes do not affect the main global variable', () async {
      final result = await demonstrateIsolateGlobals();
      expect(result.inIsolate, 99);
      expect(result.inMain, 8);
    });
  });
}
