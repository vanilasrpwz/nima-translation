# Am I Nima — фанатские переводы

[English](README.md) · Русский · [ไทย](README.th.md)

Мод добавляет в [Am I Nima](https://store.steampowered.com/app/3224600/) русский, французский, немецкий, испанский, бразильский португальский, японский, упрощённый китайский, корейский и тайский. Это плагин для BepInEx 5, называется NimaTranslation.

Переведено всё, что читаешь в игре, включая страницы дневника и поиск слов. Файлы игры не трогаются, сейвы открываются и без мода. Если в обновлении игры появятся новые реплики, они будут по-английски, пока перевод не догонит.

## Установка

Скачайте `NimaTranslation-<версия>.zip` со страницы [Releases](../../releases) и распакуйте прямо в папку игры, рядом с `Am I Nima.exe` (Steam → Am I Nima → Управление → Просмотреть локальные файлы). Чтобы удалить мод, удалите `BepInEx/plugins/NimaTranslation`.

Если BepInEx 5 уже стоит ради других модов, скопируйте из архива только `BepInEx/plugins/NimaTranslation`.

Язык меняется в Settings → Display → Language, на титульном экране или в паузе. Переключается сразу, перезапуск не нужен. Ненужные языки можно просто удалить из `BepInEx/plugins/NimaTranslation/languages/`.

Нашли кривую фразу или текст, который не влезает? Заведите issue со скриншотом и приложите `BepInEx/LogOutput.log` и `BepInEx/NimaTranslation-untranslated.log` из папки игры.

## Сборка

Нужны Windows, .NET SDK 6 или новее и Python 3. Сама игра не нужна: плагин собирается против stub-сборок из `lib/refs` (сам Unity берётся из NuGet).

```bat
build.cmd                  :: zip в dist\
build.cmd -Version 1.2.3
python -X utf8 scripts\check-languages.py
python -X utf8 scripts\check-ink-vars.py
```

`build.cmd` скачивает в `.cache/` BepInEx 5.4.23.6 и сверяет его хэш. Собрать против своей копии игры: `dotnet build src\NimaTranslation -p:ManagedDir="<игра>\Am I Nima_Data\Managed"`.

GitHub Actions делает то же самое на каждый push, zip остаётся в артефактах запуска. Тег `v*` создаёт релиз.

Что где лежит:

- `src/NimaTranslation/` — плагин (C#, BepInEx 5, Harmony)
- `languages/<код>/` — переводы: `language.json`, `strings.json` и картинки дневника
- `fonts/` — шрифты с лицензиями
- `scripts/` — сборка, проверки, `update-refs.ps1` и генератор картинок дневника
- `docs/TECHNICAL.md` — как устроен плагин и как добавить язык; `docs/FORMAT.md` — формат пакетов

После обновления игры `scripts\update-refs.ps1` нужен, только если сборка сломалась. Строки, которых мод ещё не знает, попадают в `BepInEx/NimaTranslation-untranslated.log` — их надо добавить в `strings.json`.

## Лицензии

Код — MIT, см. [LICENSE](LICENSE). Шрифты — SIL Open Font License, файлы лицензий лежат рядом с ними. BepInEx (LGPL-2.1) скачивается при сборке и здесь не хранится. В `lib/refs` лежат stubs сборок игры: только сигнатуры API, без логики игры и ресурсов, нужны лишь для компиляции (см. `lib/refs/README.md`).

Am I Nima принадлежит HO! Games. Это неофициальный фанатский проект.
