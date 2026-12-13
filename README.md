# Am I Nima — fan translations

English · [Русский](README.ru.md) · [ไทย](README.th.md)

A mod that adds Russian, French, German, Spanish, Brazilian Portuguese, Japanese, Simplified Chinese, Korean and Thai to [Am I Nima](https://store.steampowered.com/app/3224600/). It's a BepInEx 5 plugin called NimaTranslation.

Everything you read in the game is translated, including the diary pages and the word search. The game files stay as they are, and your saves still work without the mod. If the game gets an update with new lines, those show up in English until the translation catches up.

## Installing

Grab `NimaTranslation-<version>.zip` from [Releases](../../releases) and unpack it into the game folder, next to `Am I Nima.exe` (Steam → Am I Nima → Manage → Browse local files). To remove the mod, delete `BepInEx/plugins/NimaTranslation`.

If you already have BepInEx 5 for other mods, copy only `BepInEx/plugins/NimaTranslation` from the zip.

The language is in Settings → Display → Language, on the title screen or in the pause menu. It switches right away, no restart needed. To drop languages you don't need, delete their folders from `BepInEx/plugins/NimaTranslation/languages/`.

Found a bad line or text that doesn't fit? Open an issue with a screenshot and attach `BepInEx/LogOutput.log` and `BepInEx/NimaTranslation-untranslated.log` from the game folder.

## Building

You need Windows, the .NET SDK 6 or newer and Python 3. The game itself isn't needed: the plugin compiles against the stubs in `lib/refs` (Unity itself comes from NuGet).

```bat
build.cmd                  :: zip in dist\
build.cmd -Version 1.2.3
python -X utf8 scripts\check-languages.py
python -X utf8 scripts\check-ink-vars.py
```

`build.cmd` downloads BepInEx 5.4.23.6 into `.cache/` and checks its hash. To build against your own copy of the game instead, run `dotnet build src\NimaTranslation -p:ManagedDir="<game>\Am I Nima_Data\Managed"`.

GitHub Actions does the same on every push and keeps the zip as a run artifact. Pushing a `v*` tag makes a release.

Where things are:

- `src/NimaTranslation/` — the plugin (C#, BepInEx 5, Harmony)
- `languages/<code>/` — the translations: `language.json`, `strings.json` and the diary images
- `fonts/` — fonts with their licences
- `scripts/` — build, checks, `update-refs.ps1` and the diary image generator
- `docs/TECHNICAL.md` — how the plugin works and how to add a language; `docs/FORMAT.md` — the pack format

After a game update, run `scripts\update-refs.ps1` only if the build breaks. Lines the mod doesn't know yet end up in `BepInEx/NimaTranslation-untranslated.log`; add them to `strings.json`.

## Licences

The code is MIT, see [LICENSE](LICENSE). The fonts are under the SIL Open Font License, and the licence files ship with them. BepInEx (LGPL-2.1) is downloaded at build time and isn't kept here. `lib/refs` holds stubs of the game assemblies: only API signatures, no game logic or assets, used just for compiling (see `lib/refs/README.md`).

Am I Nima belongs to HO! Games. This is an unofficial fan project.
