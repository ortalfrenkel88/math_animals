# MathAnimals — Final Product Requirements Document (PRD)

> **Document type:** Final PRD — pre–production-resolution development pass  
> **Product:** MathAnimals (חיות המספרים)  
> **Target platform:** Mobile (iOS & Android), portrait  
> **Engine:** Godot 4.3+ (project tested on 4.6)  
> **Audience:** Children ages 4–10  
> **Languages:** English (default), Hebrew (RTL)  
> **Version:** 2.0.0 FINAL  
> **Status:** ✅ Approved for Final Development Pass  
> **Date:** 2026-08-19  
> **Resolution target:** 720 × 1280 viewport (production art & UI at 2× where noted)

---

## Document scope & related artifacts

| Artifact | Role | Notes |
|----------|------|-------|
| **This document (`MathAnimals_PRD_FINAL.md`)** | Single source of truth | Governs all final-resolution Godot work |
| **`MathAnimals_PRD_FINAL.pdf`** | PDF export of this PRD | Regenerate: `python3 tools/generate_prd_pdf.py` |
| `MathAnimals_PRD.md` v1.2.0 | Historical pre-build spec | Superseded by this document |
| `PRD.pdf` (Leah's Market v2.1) | **Separate product** | React Native/Flutter market game with AI, parent dashboard, stalls — **not in scope for this repo** |
| `instructions.md` | Agent development workflow | **Section 22** — mandatory agent rules & step mapping |
| Current Godot codebase | As-built baseline v1.0 prototype | Placeholder art/audio; core loop implemented |

---

## 1. Executive summary

**MathAnimals** is an offline-first, bilingual educational math game. Children progress through **10 levels** of increasing difficulty (addition → subtraction → mixed → multiplication → division), with **visual counting scaffolds** in early levels and **8 animal mascots** as guides.

A **v1.0 prototype** exists in Godot with the full gameplay loop, save system, bilingual UI, tutorial, timer, pause, and placeholder assets. The **final development pass** replaces placeholders with production assets, closes documented UX gaps, and prepares store-ready iOS/Android builds at **720×1280**.

**Design principles (carried from product intent):**
- No lives = frustration spiral for young kids in early levels — **3 lives with retry on same question** (not a hard fail screen for low star scores)
- Minimal reading — TTS + visual counting + audio feedback
- **No network, no accounts, no ads, no IAP** in v1.0
- **No "fail screen" for low scores** — finishing 10 questions with ≤3 correct shows a gentle retry prompt on the complete screen; only **0 lives mid-level** routes to Level Fail

---

## 2. Goals & success metrics

| Goal | Metric | Final pass target |
|------|--------|-------------------|
| Teach arithmetic 0–100 | ≥80% correct before advancing (parent observation) | Level 4+ star avg ≥2.0 in playtesting |
| Engagement | Avg session ≥5 min | Playtest n≥5 children |
| Progressive difficulty | Completion rate decreases gradually | No level with <40% first-try completion in band 6–10 |
| Visual scaffold | Levels 1–3 always show sprites when operands ≤10 | 100% in QA |
| Bilingual | 100% UI via `tr()`; RTL verified | Zero hardcoded user-facing strings |
| Production quality | All art/audio/fonts at target resolution | Zero programmatic placeholder assets in release build |

---

## 3. Target audience

- **Primary:** Children 4–10 (English / Hebrew households)
- **Secondary:** Parents monitoring local save progress (no cloud dashboard in v1.0)
- **Reading level:** Minimal — audio + visuals carry instructions
- **Device:** Phone & tablet, portrait only

---

## 4. Core gameplay loop

```
[Main — 2s splash with animal row]
        ↓
[Home Screen]  ←→  [Language toggle 🇬🇧 / 🇮🇱]
        ↓
[Level Select — 10-node path, RTL mirrored in Hebrew]
        ↓
[Level start → intro mascot animation]
        ↓
[Level 1 first launch only → Tutorial overlay (3 steps, skippable after 2s)]
        ↓
[Question loop × 10]
  Visual mode by level:
  ├─ 1–3: Full sprite grid (both operands as animals)
  ├─ 4–5: Partial (left operand sprites, right operand digit) — fallback to numeric if left > 10
  └─ 6–10: Mascot + numeric question only
        ↓
[Player taps 1 of 4 answer buttons]
  ├─ Correct → sparkle + green flash + happy sfx + 0.6s → next question
  └─ Wrong   → red wiggle + sad sfx + lose 1 life
               → 2nd wrong on same Q → hint text + hint animation
               → 0 lives → Level Fail scene
               → else → same question, buttons re-enabled, timer restarted
        ↓
[10 questions done → Level Complete]
  ├─ Stars 1–3 → unlock next level, show Next / Home
  ├─ Stars 0   → show fail message + Try Again / Home (stay on LevelComplete)
  └─ Level 5 + stars ≥1 → Coco grow_up animation + grow_up_msg
        ↓
[Save progress → Level Select or next level]
```

---

## 5. Game structure

### 5.1 Level overview

| Level | Operation(s) | Answer range | Visual mode | Mascot | Timer |
|-------|-------------|--------------|-------------|--------|-------|
| 1 | + | 2–5 | Full sprites | Benny 🐰 | Off |
| 2 | + | 2–10 | Full sprites | Benny 🐰 | Off |
| 3 | − | 1–9 | Full sprites | Fifi 🐸 | Off |
| 4 | + / − | 0–20 | Partial sprites | Coco 🐱 | Off |
| 5 | + / − | 0–30 | Partial sprites | Coco 🐱 | 30s |
| 6 | × (×1–5) | 1–50 | Numeric | Leo 🦁 | 30s |
| 7 | × (×1–10) | 1–100 | Numeric | Ellie 🐘 | 25s |
| 8 | ÷ (÷1–5) | 1–50 | Numeric | Felix 🦊 | 25s |
| 9 | ÷ (÷1–10) | 1–100 | Numeric | Ollie 🦉 | 20s |
| 10 | + − × ÷ mixed | ≤100 | Numeric | Una 🦄 | 20s |

> **As-built change from v1.2.0:** Levels 1–2 use operands **1–4 / 1–9** (not 0) so every question has countable sprites. Level 3 uses **a ≥ 2, b ≥ 1** so subtraction always removes at least one animal.

### 5.2 Questions per level

- **10 questions** per session
- Random within level constraints; **no duplicate** `(op, a, b)` in one session
- After 20 generation attempts, allow duplicate silently
- Division: whole-number answers only

### 5.3 Star rating

Based on **correct answers out of 10** (any attempt per slot counts):

| Stars | Condition | Outcome |
|-------|-----------|---------|
| ⭐⭐⭐ | 9–10 correct | Save; unlock next if ≥1 star |
| ⭐⭐ | 7–8 correct | Save; unlock next if ≥1 star |
| ⭐ | 4–6 correct | Save; unlock next if ≥1 star |
| Fail | ≤3 correct | No unlock; Try Again from complete screen |

### 5.4 Lives

- **3 lives** per level attempt
- **0 lives** → `LevelFail.tscn` (Try Again / Home)
- Low star score (≤3 correct) after completing all 10 questions is **not** a lives failure — handled on `LevelComplete.tscn`

---

## 6. Tutorial (Level 1, first launch only)

Triggered when `save_data.first_launch == true`. Shown as **inline overlay** on GameScreen (not a separate scene).

| Step | Content | Action |
|------|---------|--------|
| 1 | Benny intro bubble: `tutorial_step_1` | Tap anywhere |
| 2 | Sample `2 + 1` with sprites: `tutorial_step_2` | Tap anywhere |
| 3 | Answer buttons highlighted: `tutorial_step_3` | Tap anywhere → dismiss |
| Skip | `btn_skip` button | Visible after 2s |

On dismiss: `first_launch = false`, save, load first real question.

---

## 7. Visual counting mode

### 7.1 Full mode (levels 1–3)

- Sprite area in upper ~38% of screen; mascot hidden
- **Question label shows two lines:** equation (`2 + 1 = ?`) + localized count prompt (`q_count_add` / `q_count_sub`)
- Addition: `a` sprites left, `b` sprites right, separated by operator
- Subtraction: `a` solid sprites left; `b` faded sprites (modulate 0.4) + ❌ overlay right

### 7.2 Partial mode (levels 4–5)

- **Left operand = sprites; right operand = digit** (deterministic, no randomization)
- If left operand > 10 → numeric-only for that question (`visual_mode = "none"`)

### 7.3 Sprite layout

| Operand | Layout |
|---------|--------|
| 0 | Label "0" (no sprites) |
| 1–5 | Single row (max 5 columns in grid) |
| 6–10 | Grid, 5 columns, two rows |
| >10 | No sprites (numeric fallback) |

- Render size: **64×64 px** (source art **128×128 px** @2×)
- Gap: 8px; pop-in stagger 0.05s/sprite
- Tap sprite: count sfx + scale wiggle; does **not** submit answer

### 7.4 Level 5 → 6 transition

On Level 5 complete with stars ≥1: Coco `grow_up` animation + `grow_up_msg` + `grow_up` narration. Level 6+ shows mascot in upper area, no counting groups.

---

## 8. Animal characters

### 8.1 Roster

| Animal | ID | Levels | Counting sprite in gameplay |
|--------|-----|--------|----------------------------|
| Bunny | benny | 1–2 | Yes |
| Frog | fifi | 3 | Yes |
| Cat | coco | 4–5 | Yes |
| Lion | leo | 6 | No (decorative on Home only) |
| Elephant | ellie | 7 | No |
| Fox | felix | 8 | No |
| Owl | ollie | 9 | No |
| Unicorn | una | 10 | No |

### 8.2 Animation implementation (as-built)

- **Node:** `AnimatedSprite2D` + `AnimalCharacter.gd`
- **Assets:** `assets/animals/mascots/{name}_frames.tres` (SpriteFrames resource)
- **Fallback source sheets:** `{name}_spritesheet.png` for asset pipeline / generator

**Required animation states:** `idle`, `happy`, `sad`, `celebrate`, `hint`, `intro`, `counting` (benny/fifi/coco), `grow_up` (**coco only**)

### 8.3 Animal display names (localization)

| Animal ID | `tr()` key |
|-----------|-----------|
| benny | `animal_bunny` |
| fifi | `animal_frog` |
| coco | `animal_cat` |
| leo | `animal_lion` |
| ellie | `animal_elephant` |
| felix | `animal_fox` |
| ollie | `animal_owl` |
| una | `animal_unicorn` |

> **Final pass fix:** Add missing keys (`animal_lion`, `animal_elephant`, `animal_fox`, `animal_owl`, `animal_unicorn`) and fix `LevelConfig.ANIMAL_DISPLAY_KEYS` — current prototype incorrectly maps leo+ to `animal_bunny`.

---

## 9. Bilingual support

### 9.1 Language selection

- Default: English
- Toggle: 🇬🇧 / 🇮🇱 on Home Screen and Settings
- Immediate effect, no restart
- Persisted: `save_data.settings.language`

### 9.2 Localization source of truth

**Final pass standard:** `locales/strings.csv` (UTF-8) → Godot `.translation` imports.

`LocaleManager.gd` may bootstrap from embedded `STRINGS` dict at runtime, but **all new/changed strings must be added to `strings.csv` first**, then synced to `LocaleManager` if still duplicated.

### 9.3 RTL rules

When `LocaleManager.is_rtl == true`:
- Root Control: `layout_direction = RTL`
- **GameScreen:** swap left/right sprite groups via `move_child`
- **LevelSelect:** `path_container.scale.x = -1`
- **Answer buttons:** symmetric — no mirror
- **Timer arc:** RTL fill direction on `TextureProgressBar` when Hebrew active

### 9.4 Complete string table (36 keys)

| Key | English | Hebrew |
|-----|---------|--------|
| `app_name` | MathAnimals | חיות המספרים |
| `home_subtitle` | Learn math with animal friends! | לומדים חשבון עם חברים! |
| `btn_play` | Play! | שחק! |
| `btn_settings` | Settings | הגדרות |
| `btn_retry` | Try Again | נסה שוב |
| `btn_next` | Next Level | שלב הבא |
| `btn_home` | Home | בית |
| `btn_skip` | Skip | דלג |
| `lbl_level` | Level %d | שלב %d |
| `lbl_stars` | Stars | כוכבים |
| `lbl_lives` | Lives | חיות |
| `lbl_pause` | Paused | מושהה |
| `btn_resume` | Resume | המשך |
| `btn_quit_level` | Quit Level | צא מהשלב |
| `q_addition` | What is %d + %d ? | כמה זה %d ועוד %d ? |
| `q_subtraction` | What is %d - %d ? | כמה זה %d פחות %d ? |
| `q_multiplication` | What is %d × %d ? | כמה זה %d כפול %d ? |
| `q_division` | What is %d ÷ %d ? | כמה זה %d חלקי %d ? |
| `q_count_add` | How many %s are there in total? | כמה %s יש בסך הכול? |
| `q_count_sub` | How many %s are left? | כמה %s נשארו? |
| `animal_bunny` | bunnies | ארנבות |
| `animal_frog` | frogs | צפרדעים |
| `animal_cat` | cats | חתולים |
| `animal_lion` | lions | אריות |
| `animal_elephant` | elephants | פילים |
| `animal_fox` | foxes | שועלים |
| `animal_owl` | owls | ינשופים |
| `animal_unicorn` | unicorns | חד-קרנים |
| `level_complete` | Amazing! Level Complete! | מדהים! סיימת את השלב! |
| `level_fail` | Oops! Let's try again! | אופס! בוא ננסה שוב! |
| `hint_text` | Try counting the animals! | נסה לספור את החיות! |
| `settings_sound` | Sound | צלילים |
| `settings_music` | Music | מוזיקה |
| `settings_timer` | Show Timer | הצג טיימר |
| `settings_language` | Language | שפה |
| `lang_en` | English | אנגלית |
| `lang_he` | Hebrew | עברית |
| `grow_up_msg` | You're so smart — now let's try bigger numbers! | כל הכבוד! עכשיו ננסה מספרים גדולים יותר! |
| `tutorial_step_1` | Hi! I'm Benny! Let's count together! | שלום! אני בני! בוא נספור ביחד! |
| `tutorial_step_2` | Count the animals! | תספור את החיות! |
| `tutorial_step_3` | Tap the right answer! | לחץ על התשובה הנכונה! |
| `back_confirm` | Quit this level? | לצאת מהשלב? |
| `save_error` | Couldn't save progress. | לא ניתן לשמור התקדמות. |

### 9.5 Audio narration

1. **Pre-recorded** `.wav` per language: `correct`, `wrong`, `level_complete`, `level_fail`, `grow_up`
2. **TTS fallback** via `DisplayServer.tts_speak` for questions and when narration files missing
3. TTS silently skipped if unavailable — game remains playable

### 9.6 Fonts (final pass — required)

Drop into `assets/fonts/` and wire in `theme.tres` + `KidUI.gd`:

| Font | Use | License |
|------|-----|---------|
| FredokaOne-Regular.ttf | EN headings | OFL |
| NunitoBold.ttf | EN body / buttons | OFL |
| SecularOne-Regular.ttf | HE primary | OFL |
| VarelaRound-Regular.ttf | HE fallback | OFL |

Fallback chain: Hebrew fonts as fallback on all theme fonts.

---

## 10. UI / UX specifications

### 10.1 Styling system — `KidUI.gd`

All screens use **`KidUI.gd`** static stylers (not raw theme alone):

| Token | Value | Use |
|-------|-------|-----|
| `PURPLE` | `#5B2C83` | Headings, button text |
| `CREAM` | `#FFF8E7` | Counting panel background |
| `SKY` | `#87CEEB` | Decorative accents |
| `SHADOW` | `#2D1B4E` | Outlines / shadows |
| Button palette | `#FFD166`, `#06D6A0`, `#118AB2`, `#EF476F` | Answer + action buttons |

Global theme: `assets/ui/theme.tres` (base); KidUI overrides per control.

### 10.2 Screen backgrounds (final pass)

| Screen | Background asset | Size |
|--------|-------------------|------|
| Main, Home, GameScreen (prototype) | `home_bg.png` | 720×1280 |
| GameScreen per level | **`bg_level_{1-10}.png`** | 720×1280 each |
| LevelSelect | Path illustration (design TBD) | 720×1280 |
| LevelComplete / LevelFail / Settings | Themed panels on `#E8F4FD` or level art | — |

> **Final pass requirement:** Wire `bg_level_{n}.png` dynamically in GameScreen based on `GameManager.current_level`.

### 10.3 Home screen

- Title: `tr("app_name")`
- Subtitle: `tr("home_subtitle")` — **must be localized** (currently hardcoded in prototype)
- Play → Level Select; Settings → Settings
- **Decorative animals:** 6 animated counting sprites (benny, fifi, coco, leo, ellie, una) — bob/wiggle loops

### 10.4 Answer buttons

- **Size:** 140×96 px (exceeds 88×88 HIG minimum)
- 4 choices: correct + 3 distractors
- **Distractors:** `correct + randi_range(-5, 5)`, clamped `[0, 110]`, no duplicates; 50-attempt safety fallback
- Colors rotate per question
- **Correct:** green `#2DC653` + CPUParticles2D sparkles
- **Wrong:** red `#FF4D4D` + rotation wiggle (±0.08 rad × 3)
- Disabled 0.6s after tap

### 10.5 Timer (levels 5–10)

- `TextureProgressBar`, radial clockwise, 64×64, bottom-right
- Respects `settings.timer_enabled`
- Color: green (>50%) → yellow (20–50%) → red (<20%)
- Timeout = wrong answer; pauses during pause menu and 0.6s feedback lock

### 10.6 Level complete screen

Buttons:
- **Next Level** — visible if stars ≥1 and level < 10
- **Try Again** — visible if stars == 0
- **Home** — always

> **Final pass:** Add Try Again button (prototype only shows Home on fail).

### 10.7 Pause menu

- Trigger: pause button (⏸) or system back
- Resume / Quit Level
- **`get_tree().paused = true`** while open
- **Final pass:** Quit Level shows confirmation dialog using `back_confirm` before leaving

---

## 11. Audio

### 11.1 Music

| Track | Levels | Format |
|-------|--------|--------|
| `track_meadow` | 1–3 | `.ogg` preferred; `.wav` accepted |
| `track_adventure` | 4–7 | same |
| `track_challenge` | 8–10 | same |

`AudioManager.play_music()` tries `.wav` then `.ogg`; loops enabled.

### 11.2 SFX inventory

All under `assets/audio/sfx/` — see v1.2.0 Section 11.1 for full list. Required: `correct`, `wrong`, `button_tap`, `sprite_tap`, `life_lost`, `level_complete`, `level_fail`, `level_unlock`, `animal_{name}_{happy|sad|count}` for benny/fifi/coco.

### 11.3 Narration

`assets/audio/narration/{en|he}/` — `correct`, `wrong`, `level_complete`, `level_fail`, `grow_up`. TTS fallback dict in `AudioManager.NARRATION_TTS`.

---

## 12. Progression & persistence

### 12.1 Save schema (`user://save_data.json`)

```json
{
  "version": 2,
  "first_launch": true,
  "player_name": "",
  "levels": {
    "1": { "unlocked": true,  "stars": 0, "best_score": 0 },
    "2": { "unlocked": false, "stars": 0, "best_score": 0 }
  },
  "total_stars": 0,
  "settings": {
    "sound_enabled": true,
    "music_enabled": true,
    "timer_enabled": true,
    "language": "en"
  }
}
```

- Missing/corrupt file → default save + optional `save_error` toast
- Save after: level complete, settings change, tutorial dismiss, language change
- Unlock: Level N+1 when Level N `stars >= 1`
- Stars only upgrade, never downgrade

---

## 13. Scenes & navigation

| Scene | File | Purpose |
|-------|------|---------|
| Main | `Main.tscn` | 2s splash → HomeScreen |
| HomeScreen | `HomeScreen.tscn` | Title, play, settings, lang, decorative animals |
| LevelSelect | `LevelSelect.tscn` | 10 level nodes, stars, lock shake |
| GameScreen | `GameScreen.tscn` | Core gameplay + tutorial overlay |
| PauseMenu | `PauseMenu.tscn` | Overlay pause |
| LevelComplete | `LevelComplete.tscn` | Stars, next/retry/home, grow_up |
| LevelFail | `LevelFail.tscn` | 0 lives — try again / home |
| Settings | `Settings.tscn` | Sound, music, timer, language |

### 13.1 Back navigation

| Screen | Back action |
|--------|--------------|
| Main / Home | OS minimize / quit |
| LevelSelect | Home |
| GameScreen | Pause menu |
| PauseMenu | Resume |
| LevelComplete / LevelFail | Level Select |
| Settings | Home |

---

## 14. Script architecture

### 14.1 Autoloads

| Singleton | File | Role |
|-----------|------|------|
| GameManager | `GameManager.gd` | Session, save, stars, lives |
| AudioManager | `AudioManager.gd` | SFX, music, TTS, narration |
| LocaleManager | `LocaleManager.gd` | Language, RTL, translations |

### 14.2 Key scripts

| Script | Role |
|--------|------|
| `LevelConfig.gd` | Level defs, music map, animal display keys |
| `QuestionGenerator.gd` | Per-level question + distractor generation |
| `KidUI.gd` | Shared UI styling |
| `GameScreen.gd` | Game loop, visuals, timer, tutorial |
| `AnswerButton.gd` | Answer chip with feedback animations |
| `CountingSprite.gd` | Tappable counting animal |
| `AnimalCharacter.gd` | Mascot animation state machine |

### 14.3 Question generator return shape

```gdscript
{
  "a": int,
  "b": int,
  "op": String,           # "+", "-", "×", "÷"
  "correct": int,
  "choices": Array[int],  # 4 shuffled
  "question_key": String,
  "visual_mode": String,  # "full", "partial", "none"
  "sprite_animal": String
}
```

### 14.4 LevelConfig (canonical)

```gdscript
const LEVELS = {
  1:  { ops: ["+"], max: 5,   time_sec: 0,  visual: "full",    animal: "benny" },
  2:  { ops: ["+"], max: 10,  time_sec: 0,  visual: "full",    animal: "benny" },
  3:  { ops: ["-"], max: 10,  time_sec: 0,  visual: "full",    animal: "fifi"  },
  4:  { ops: ["+","-"], max: 20, time_sec: 0, visual: "partial", animal: "coco" },
  5:  { ops: ["+","-"], max: 30, time_sec: 30, visual: "partial", animal: "coco" },
  6:  { ops: ["×"], max: 50,  time_sec: 30, visual: "none", animal: "leo",   mult_max: 5  },
  7:  { ops: ["×"], max: 100, time_sec: 25, visual: "none", animal: "ellie", mult_max: 10 },
  8:  { ops: ["÷"], max: 50,  time_sec: 25, visual: "none", animal: "felix", div_max: 5   },
  9:  { ops: ["÷"], max: 100, time_sec: 20, visual: "none", animal: "ollie", div_max: 10 },
  10: { ops: ["+","-","×","÷"], max: 100, time_sec: 20, visual: "none", animal: "una" },
}
```

---

## 15. Godot project settings

```ini
[application]
config/name = "MathAnimals"
config/name.he = "חיות המספרים"
run/main_scene = "res://scenes/Main.tscn"

[autoload]
GameManager = "*res://scripts/GameManager.gd"
AudioManager = "*res://scripts/AudioManager.gd"
LocaleManager = "*res://scripts/LocaleManager.gd"

[display]
window/size/viewport_width = 720
window/size/viewport_height = 1280
window/stretch/mode = "canvas_items"
window/stretch/aspect = "keep"
window/handheld/orientation = "portrait"

[gui]
theme/custom = "res://assets/ui/theme.tres"

[internationalization]
locale/locale_filter = PackedStringArray("en", "he")
locale/fallback = "en"

[rendering]
renderer/rendering_method = "mobile"
```

---

## 16. Platform export

| Platform | Requirement |
|----------|-------------|
| Android | Min SDK 24, target SDK 34, Hebrew locale in export |
| iOS | Min iOS 14, Universal, Hebrew localization, `UIRequiresFullScreen = true` |
| Both | App icon 512×512 + Android adaptive layers |
| Both | **No INTERNET permission** — fully offline |
| Both | Godot 4 official export templates |

---

## 17. File structure

```
res://
├── scenes/           All .tscn screens + components/
├── scripts/          Game logic + KidUI.gd + autoloads
├── assets/
│   ├── animals/
│   │   ├── mascots/  {name}_frames.tres, {name}_spritesheet.png
│   │   └── counting/ {name}_count.png (128×128 @2×)
│   ├── backgrounds/  home_bg.png, bg_level_{1-10}.png
│   ├── ui/           theme.tres, hearts, stars, dots, icons
│   ├── fonts/        Production font files
│   └── audio/        sfx/, music/, narration/{en,he}/
├── locales/          strings.csv → en/he translations
└── tools/            generate_assets.py (dev placeholders only)
```

---

## 18. Final resolution pass — required work

This section defines **what "final resolution" means** for the upcoming development sprint.

### 18.1 Art & assets (@ 720×1280 / 2× sprites)

- [ ] Replace all programmatic/placeholder art with final illustrations
- [x] Per-level backgrounds wired in GameScreen
- [ ] Final mascot SpriteFrames with all animation states
- [ ] Production counting sprites (benny, fifi, coco)
- [ ] App icon + splash polish
- [x] Level Select path art + mascot marker at highest unlocked level

### 18.2 Audio

- [ ] Final music tracks (`.ogg`, ~2 min loop each)
- [ ] Final SFX and bilingual narration WAVs
- [ ] Audio levels normalized (-3 dB peak recommended)

### 18.3 UI polish

- [x] Install and wire custom fonts
- [x] Localize `home_subtitle` (remove hardcoded string)
- [x] Add **Try Again** on LevelComplete when stars == 0
- [x] Add **quit confirmation** dialog in PauseMenu (`back_confirm`)
- [x] Fix `ANIMAL_DISPLAY_KEYS` + add missing animal translation keys
- [x] Timer RTL fill in Hebrew
- [x] KidUI styling on LevelComplete, LevelFail, Settings, PauseMenu, LevelSelect
- [x] Level Select scroll container (levels 8–10 reachable on all devices)

### 18.4 Code quality

- [x] Single localization source (`strings.csv` authoritative)
- [x] Remove duplicate `fail_level()` call in LevelFail if already emitted
- [x] Verify all tap targets ≥ 88×88 px
- [ ] Full playthrough QA levels 1–10 in EN + HE

### 18.5 Export & release

- [ ] Android APK/AAB test on SDK 24+ device
- [ ] iOS test on iOS 14+ device
- [ ] Store metadata (screenshots, descriptions EN/HE)

---

## 19. Out of scope (v1.0)

- Cloud save / accounts / Firebase
- Parent dashboard / AI difficulty agent (see Leah's Market PRD — separate product)
- In-app purchases, ads, analytics beyond crash-free goal
- More than 2 languages
- Multiplayer, teacher dashboard, achievements
- Animated mascot walking on level select path
- Fractions, decimals, negative numbers

---

## 20. Definition of done — release candidate

### Gameplay
- [x] 10 levels, 10 questions each, no crash
- [x] Visual counting full/partial/numeric modes
- [x] Lives, hints, timer, pause, tutorial
- [x] Per-level backgrounds
- [x] Try Again on low-star complete; quit confirm on pause

### Bilingual
- [x] Language toggle + RTL layout
- [x] All 41 strings via `tr()` including `home_subtitle` + animal names
- [x] TTS with silent fallback

### Persistence
- [x] Save/load, unlock chain, star upgrade only
- [x] Tutorial once, corrupt save recovery

### Production assets
- [ ] Final art, audio, fonts at target resolution
- [ ] No placeholder generator assets in release build

### Platform
- [ ] Android + iOS export builds verified (presets in `export_presets.cfg`; signing required)
- [ ] Offline, no secrets in repo, no network calls

---

## 21. Relationship to Leah's Market (`PRD.pdf`)

`PRD.pdf` describes **Leah's Market** — a separate cross-platform market/simulation game with:
- Open stall navigation (fruits, bakery, toys, checkout)
- AI global difficulty agent + parent weekly LLM summaries
- Firebase auth, offline queue sync, COPPA compliance
- React Native / Flutter stack

**MathAnimals is not a Leah's Market stall in v1.0.** It is a standalone Godot math game in this repository. Future integration (e.g., math as a Leah's Market learning stall) would require a separate integration PRD.

Shared product DNA (both Ortal Frenkel projects):
- Bilingual EN/HE + RTL
- Ages 4–8/10, no punitive fail states for young learners
- Hints after 2 wrong attempts
- Offline-capable, child-safe, no ads

---

## 22. Agent development guide (from `instructions.md`)

This section is the **mandatory workflow** for Cursor agents (and human developers) working on MathAnimals. It adapts every step from `instructions.md` to this Godot project.

### 22.1 Core agent rules (always apply)

1. **Ask first** — Before starting optional work (project board, Figma, flowcharts, CI), ask the user which options to use. Do not pick tools autonomously.
2. **Read this PRD** — Section 18 is the active sprint checklist; update Section 18/20 checkboxes as work progresses.
3. **Do not over-engineer** — Prefer Godot built-ins and existing scripts (`KidUI`, `GameManager`, etc.) over new infrastructure.
4. **Minimize scope** — Only implement what the PRD requires for the current task.
5. **No commits** unless the user explicitly asks.

### 22.2 Development steps — full mapping

| Step | `instructions.md` requirement | MathAnimals implementation | Status |
|------|------------------------------|----------------------------|--------|
| **1** | Read PRD and act on it | Use **this document** (`MathAnimals_PRD_FINAL.md`) as SSOT | ✅ Active |
| **1.1** | Create tasks in PM tool (Monday / ClickUp / Trello / Jira) with status **started** | Optional — mirror Section 18 checklist in chosen tool | Optional |
| **2** | Build dummy data (Supabase / Google Sheets) | **N/A** — offline game uses `user://save_data.json` (Section 12). Test with fresh/corrupt save files instead. | N/A |
| **3** | Create flowcharts (Canva / Figma / Miro) | Optional — Section 4 core loop diagram is sufficient for engineering | Optional |
| **4** | Create screens (Canva / Figma / Claude Design) | Recommended for **final art pass** (backgrounds, mascots, level select). Not Base44/Lovable — this is Godot. | Recommended |
| **5** | Build UI from screens | Implement in **Godot 4** scenes under `scenes/`. Style via `KidUI.gd` + `theme.tres`. Iterate until Section 18 complete. | 🔄 In progress |
| **6** | Build automation (Make.com / n8n) | **N/A** for gameplay — no backend. Optional: GitHub Actions for export smoke tests only. Use built-in modules; no custom over-engineering. | N/A |
| **7** | Connect UI + automation + data SSOT | **N/A** — fully local. UI ↔ `GameManager` ↔ `save_data.json` only. | N/A |
| **8** | Task status while agent works | Update PRD checkboxes: **started → in progress → testing → done / failed**. On test runs, mark **testing** and note results in PRD. On failure, notify user (Slack/Gmail if configured). | ✅ Required |
| **9** | Security practices | See Section 22.3 below | ✅ Required |
| **10** | Publish when all PRD tasks done | **Ask user before** App Store / Play Store submission. Return published URL when done. | Pending |

### 22.3 Security checklist (Step 9)

Agents must verify before marking release candidate:

- [ ] No API keys, tokens, or secrets in repo, prompts, or save files
- [ ] No network calls in production build (offline-only)
- [ ] Save JSON input validated / corrupt file handled gracefully
- [ ] No webhooks exposed (N/A unless CI added later)
- [ ] Child-safe: no external links in kid-facing screens, no ads, no PII collection
- [ ] Export settings: no unnecessary Android permissions

### 22.4 Tools & skills for this project

| Tool / skill | Use for MathAnimals | Required? |
|--------------|---------------------|-----------|
| **Godot 4.3+** | All gameplay, UI, export | ✅ Yes |
| **`instructions.md` workflow** | Agent process (this section) | ✅ Yes |
| **This PRD (`MathAnimals_PRD_FINAL.md`)** | Spec + checklist | ✅ Yes |
| **Figma** (optional) | Final screen/asset design | Optional |
| **Canva / Miro** (optional) | Flowcharts, marketing | Optional |
| **Monday / Jira / Trello** (optional) | Task tracking | Optional |
| **Make.com / n8n** | Backend automation | ❌ N/A |
| **Supabase / Google Sheets** | Dummy data / SSOT | ❌ N/A |
| **Base44 / Lovable** | Web UI builder | ❌ N/A |
| **`tools/generate_prd_pdf.py`** | Regenerate PRD PDF from markdown | Dev only |
| **`tools/generate_assets.py`** | Dev placeholders only — not for release | Dev only |

### 22.5 Task status workflow

```
[started] → agent picks task from Section 18
     ↓
[in progress] → agent actively coding / creating assets
     ↓
[testing] → agent runs Godot playtest or export smoke test; update PRD checkbox notes
     ↓
[done]  → acceptance criteria met
[failed] → blocked or regressed; notify user with reason
```

When all Section 18 items are **done** and Section 20 DoD is satisfied → proceed to Step 10 (ask to publish).

---

## 23. Approval

| Role | Status | Date |
|------|--------|------|
| Product | Final PRD for resolution pass | 2026-08-19 |
| Engineering | As-built baseline verified | 2026-08-19 |
| Design | Pending final asset delivery | — |

---

*Supersedes `MathAnimals_PRD.md` v1.2.0. Prepared for final production-resolution development in Godot 4.*
