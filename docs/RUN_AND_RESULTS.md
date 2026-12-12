# Запуск та результати ЛР3

Потрібен Dart SDK 3.13 або новіший, Python 3 та пакети pymupdf і pillow для PDF. Виконуйте з кореня репозиторію, бажано в `C:\Projects\dart_lb3`, поза OneDrive. Архів виправлень накладається на наявний репозиторій, тести та pubspec.lock залишаються на місці.

```powershell
dart --version
dart pub get
dart format .
dart analyze --fatal-infos
dart fix --dry-run
dart test --reporter expanded
dart run bin/main.dart
```

Або запустіть `VERIFY_AND_REPORT.bat` (чи `python tools/verify_and_report.py`). Скрипт видаляє лише згенерований кеш `.dart_tool`, відновлює залежності, зберігає повний stdout/stderr та коди завершення у `docs/verification/`. Результат `Dart_LB3_verified.pdf` створюється в корені тільки за успішних перевірок і наявності вимірювань. Справжні текстові протоколи перетворюються на рисунки, а не імітацію скриншотів.

## Контрольні критерії
- `dart analyze --fatal-infos`: відсутні зауваження, включно з public_member_api_docs.
- `dart test`: усі наявні тести проходять; зокрема Future.wait hides partial successes, .wait reports them. Очікувані 2 успіхи й 1 помилка.
- `bin/main.dart` завершується без винятку; три операції по 500 мс вимірюються Stopwatch.
- CPU: 1 000 000 значень × адаптивна кількість проходів; очікується навантаження в сотні мілісекунд. Таймер 20 мс показує нуль викликів під час синхронного обчислення і наявність викликів під час Isolate.run. Виводяться затримка першого тіку й максимальна пауза. Метрики збігаються; worker=99, main=8.
- Фактичні числа містяться в `docs/verification/run.txt`, а не в заздалегідь заповненій таблиці. Рядок BENCHMARK переноситься у звіт.

Якщо виникає `package_config.json did not contain its own root package`, відкрийте копію репозиторію за коротким ASCII-шляхом, видаліть `.dart_tool` і повторіть `dart pub get`.
