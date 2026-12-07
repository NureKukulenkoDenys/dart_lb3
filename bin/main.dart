import 'package:music_album_catalog/album.dart';
import 'package:music_album_catalog/async_repository.dart';

Future<void> main() async {
  final catalog = AsyncRepository<Album>();
  final album = Album.fromCsv(
    'Pink Floyd;The Dark Side of the Moon;1973;Harvest;10;43',
  );
  await catalog.save(album);
  final loaded = await catalog.load(album.id);
  print('Збережено: $loaded');
  print('Кількість записів: ${catalog.length}');
  print('Видалено: ${await catalog.delete(album.id)}');
}
