# Лабораторна робота №3 — Асинхронна та паралельна обробка даних

Варіант №8 — Каталог музичних альбомів. Група ПЗПІ-23-8, потік 2.

## Мета і функціональність
Розвиток моделі Album з ЛР2: асинхронні CRUD-операції, порівняння послідовного та одночасного очікування, типізована обробка помилок Future, ліниві потоки, контролери, підписки, broadcast, where/map/take, ізоляти та автоматичні тести. Дані зберігаються у пам’яті; затримки імітуються Future.delayed.

## Структура
- `lib/album.dart`, `edition.dart`, `repository.dart` та інші базові модулі — модель ЛР2.
- `lib/async_repository.dart` — save/load/delete/loadAll/watchAll.
- `lib/async_experiments.dart` — Stopwatch, Future.wait, .wait, runZonedGuarded.
- `lib/album_streams.dart` — async*, StreamController, listen, cancel, broadcast.
- `lib/album_isolate.dart` — CPU-експеримент і незалежність глобальних змінних.
- `bin/main.dart` — демонстрація.
- `test/` — наявні 42 тести (не видалені під час доопрацювання).
- `docs/RUN_AND_RESULTS.md` — запуск, вимірювання та фіксація результатів.

## Доопрацювання
`ParallelWaitError<List<int?>, List<AsyncError?>>` забезпечує статичні типи списків. У CPU-експерименті використано 1 000 000 значень і щонайменше 128 проходів; калібрування збільшує кількість проходів до вимірюваного навантаження близько 450 мс або більше. Таймер 20 мс у головному ізоляті рахує фактичні виклики під час CPU-роботи, а не Timer.tick, який може пропускати тікі. Однакова метрика виконується двома способами. Заміри залежать від ПК, а Isolate.run не гарантує меншого загального часу.

## Запуск
Потрібен Dart SDK 3.13+. Рекомендована локальна папка без OneDrive та кирилиці, наприклад `C:\Projects\dart_lb3`.

```sh
dart pub get
dart format .
dart analyze
dart test --reporter expanded
dart run bin/main.dart
```

Для автоматичного збереження логів та формування PDF: `python -m pip install pymupdf pillow`, потім `python tools/verify_and_report.py`. Деталі — [docs/RUN_AND_RESULTS.md](docs/RUN_AND_RESULTS.md).

До публічних оголошень додано `///`; правило `public_member_api_docs` увімкнено разом з `unawaited_futures` і `discarded_futures`.
