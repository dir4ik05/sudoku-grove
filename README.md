# Судоку Роща

**BYKOV GAME FACTORY** · Flutter · Android и iOS · 1.2.0+3

Офлайн-судоку с четырьмя уровнями сложности, ежедневными задачами, заметками и подсказками. Прогресс хранится на устройстве. Игра поддерживает русский и английский языки, светлый и тёмный режимы и четыре палитры поля.

<p>
  <img src="release/screens/01-home.png" width="225" alt="Главное меню">
  <img src="release/screens/03-play.png" width="225" alt="Игровое поле">
  <img src="release/screens/09-night.png" width="225" alt="Ночная тема">
</p>

## Установить на Android

[Скачать APK](https://github.com/dir4ik05/sudoku-grove/releases/download/v1.2.0-test/grove-1.2.0-test.apk) · [Скачать ZIP с APK](https://github.com/dir4ik05/sudoku-grove/releases/download/v1.2.0-test/Sudoku-1.2.0-Android.zip) · [Все файлы версии 1.2.0](https://github.com/dir4ik05/sudoku-grove/releases/tag/v1.2.0-test)

Тестовая версия для Android 7.0 и новее. Если телефон блокирует загрузку APK, можно извлечь тот же файл из ZIP. Для сохранения прогресса обновляйте приложение поверх версии с той же подписью.

## Продолжить разработку

Проект самодостаточен. Откройте корень с `pubspec.yaml`, посмотрите [текущее состояние](PROJECT_STATE.md), [архитектуру](ARCHITECTURE.md) и [инструкции для агента](AGENTS.md). Встроенный пакет `packages/game_core` уже находится в дереве исходников. При изменении версии или оформления примените `game.json` командой `python3 tool/configure.py`.

## Окружение

Flutter 3.50.4 stable, Dart 3.14.4, Android SDK 36, Build Tools 36.0.0, NDK 28.2.13676358, JDK 21. Минимум Android 7.0 (API 24), iOS 15. На чистой машине установите Flutter и Android toolchain, проверьте `flutter doctor -v`. Для скриптов нужны Bash, Python 3.11+, Git, для значков ImageMagick 7 и Inkscape. ANDROID_HOME должен указывать на SDK.

## Запуск и проверка

```bash
flutter pub get --enforce-lockfile
flutter devices
flutter run
tool/qa.sh format
tool/qa.sh screens
tool/android.sh test
```

Без параметра screens проверка не заменяет снимки. Для пересоздания банка запустите `dart run tool/generate.dart 96`, отформатируйте файл и перепроверьте его тестами. Для обычной сборки генерация не нужна. Файлы тестового выпуска и контрольные суммы попадают в dist/test. Проверка уже собранного выпуска выполняется командой `python3 tool/check.py test`. Установка через `tool/device.sh SERIAL` использует ADB. На телефоне можно открыть APK вручную. Тестовая и магазинная подписи различаются, обновление поверх тестовой версии не гарантировано. При удалении игры локальные партии пропадут.

## Подпись владельца

Используйте существующий ключ для обновлений. Для первого выпуска можно создать новый вне проекта с запросом пароля в терминале.

```bash
keytool -genkeypair -v -keystore "$HOME/grove-release.jks" -storetype JKS -keyalg RSA -keysize 3072 -validity 10000 -alias grove
```

Сохраните защищённую резервную копию. В локальном файле android/key.properties задайте четыре строки с настоящими значениями.

```properties
storeFile=/absolute/path/grove-release.jks
storePassword=REPLACE_LOCALLY
keyAlias=grove
keyPassword=REPLACE_LOCALLY
```

Ограничьте доступ командой `chmod 600 android/key.properties`. Запустите `tool/android.sh store`, проверьте dist/store и отпечаток сертификата. Список задач и официальные источники находятся в [release/STORES.md](release/STORES.md). Никакой скрипт не загружает файлы в магазин.

## iOS на Mac

Установите Xcode и совместимый Flutter, выполните `flutter doctor -v`, `flutter pub get` и `flutter build ios --release --no-codesign`. Откройте ios/Runner.xcworkspace, выберите Team и Bundle ID, настройте подпись. Проверьте `flutter run -d DEVICE_ID` на устройстве. После проверки профилей выполните `flutter build ipa --release`. На Linux проект не собирался для iOS.
