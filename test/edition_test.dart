import 'package:music_album_catalog/edition.dart';
import 'package:music_album_catalog/genre.dart';
import 'package:test/test.dart';

void main() {
  test('sealed switch handles all four edition subtypes', () {
    expect(editionKind(const StudioEdition()), 'studio');
    expect(editionKind(const LiveEdition('Київ')), 'live (Київ)');
    expect(editionKind(const RemasteredEdition(2011)), 'remaster (2011)');
    expect(editionKind(const CompilationEdition(3)), 'compilation (3)');
  });

  test('mixin adds playlist badge to studio and live editions', () {
    expect(const StudioEdition().playlistBadge, '[PLAY] Студійний запис');
    expect(
      const LiveEdition('Київ').playlistBadge,
      '[PLAY] Концертний запис: Київ',
    );
  });

  test('remaster and compilation do not implement playlist mixin', () {
    final editions = <AlbumEdition>[
      const RemasteredEdition(2011),
      const CompilationEdition(3),
    ];
    expect(editions.any((edition) => edition is PlaylistBadge), isFalse);
  });

  test('all edition descriptions are polymorphic', () {
    final editions = <AlbumEdition>[
      const StudioEdition(),
      const LiveEdition('Львів'),
      const RemasteredEdition(2020),
      const CompilationEdition(5),
    ];
    expect(editions.map((entry) => entry.describe()).toList(), [
      'Студійний запис',
      'Концертний запис: Львів',
      'Ремастер 2020',
      'Збірка з 5 альбомів',
    ]);
  });

  test('enhanced enum has fields and behavior', () {
    expect(MusicGenre.rock.displayName, 'Рок');
    expect(MusicGenre.jazz.discoveryWeight, 2);
    expect(MusicGenre.electronic.recommendation, contains('вага 4'));
  });
}
