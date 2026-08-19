# MathAnimals

Bilingual (English / Hebrew) mobile educational math game for children ages 4–10, built with **Godot 4.x** per the [MathAnimals PRD](MathAnimals_PRD.md).

## Requirements

- [Godot 4.3+](https://godotengine.org/download) with mobile export templates (for iOS/Android builds)

## Run locally

```bash
# macOS (Godot in PATH or full path)
godot --path . res://scenes/Main.tscn

# Or open the project folder in Godot Editor and press F5
```

## Project structure

```
scenes/          All game screens (Home, Level Select, Game, etc.)
scripts/         Game logic, autoloads, components
assets/          Placeholder art, audio, UI (replace with final assets)
locales/         English + Hebrew translations (strings.csv)
tools/           Asset generator script
```

## Regenerate placeholder assets

```bash
python3 tools/generate_assets.py
python3 - <<'PY'
# Regenerate .translation files after editing strings.csv
import csv
from pathlib import Path
root = Path('locales')
rows = list(csv.DictReader(open(root/'strings.csv', encoding='utf-8')))
for lang in ('en', 'he'):
    lines = [f'[gd_resource type="Translation" format=3]\n\n[resource]\nlocale = "{lang}"\nstrings = {{']
    for row in rows:
        val = row[lang].replace('\\', '\\\\').replace('"', '\\"')
        lines.append(f'"{row["keys"]}": "{val}",')
    lines.append('}')
    (root / f'strings.{lang}.translation').write_text('\n'.join(lines), encoding='utf-8')
PY
```

## Features implemented

- 10 levels with progressive difficulty (addition → subtraction → mixed → multiplication → division)
- Visual counting mode (levels 1–5) with full and partial sprite layouts
- 3 lives, star ratings, save/load progress (`user://save_data.json`)
- English / Hebrew UI with RTL layout support
- First-launch tutorial on Level 1
- Timer on levels 5–10 (configurable in Settings)
- Pause menu, level complete / fail flows
- TTS narration fallback when pre-recorded audio is unavailable

## Export (Android / iOS)

Export presets are in `export_presets.cfg` (PRD: Android SDK 24–34, iOS 14+, offline/no internet permission).

1. Install Godot 4.3+ **mobile export templates**
2. Open **Project → Export**
3. Configure signing (Android keystore / iOS team + provisioning)
4. Export to `build/MathAnimals.apk` or `build/MathAnimals.ipa`

```bash
# CLI export (after templates + signing configured)
godot --headless --export-release "Android" build/MathAnimals.apk
godot --headless --export-release "iOS" build/MathAnimals.ipa
```

- Art and audio are **programmatic placeholders** — swap files under `assets/` with final production assets listed in the PRD.
- Fonts live in `assets/fonts/` (Fredoka One, Nunito Bold, Secular One, Varela Round). Loaded via `GameFonts` autoload.
- Portrait mobile resolution: **720×1280**.
