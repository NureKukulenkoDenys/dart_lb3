import 'identifiable.dart';

final class AsyncRepository<T extends Identifiable> {
  AsyncRepository({this.latency = const Duration(milliseconds: 20)});

  final Duration latency;

  final Map<String, T> _items = <String, T>{};

  Future<void> save(T item) async {
    await Future<void>.delayed(latency);
    _items[item.id] = item;
  }

  Future<T?> load(String id) async {
    await Future<void>.delayed(latency);
    return _items[id];
  }

  Future<bool> delete(String id) async {
    await Future<void>.delayed(latency);
    return _items.remove(id) != null;
  }

  Future<List<T>> loadAll() async {
    await Future<void>.delayed(latency);
    return List<T>.unmodifiable(_items.values);
  }

  int get length => _items.length;

  Stream<T> watchAll({
    Duration interval = const Duration(milliseconds: 10),
    void Function()? onStart,
  }) async* {
    onStart?.call();
    for (final item in List<T>.of(_items.values)) {
      await Future<void>.delayed(interval);
      yield item;
    }
  }
}
