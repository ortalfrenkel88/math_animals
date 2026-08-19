# 📱 MathAnimals — Product Requirements Document (PRD)

> ⚠️ **Superseded.** Use **[MathAnimals_PRD_FINAL.md](MathAnimals_PRD_FINAL.md)** (v2.0.0) for all final-resolution development.

> **Target Platform:** Mobile (iOS & Android)
> **Engine:** Godot 4.x
> **Audience:** Children ages 4–10
> **Languages:** English (default), Hebrew
> **Version:** 1.2.0 — Final for Development
> **Status:** ⚠️ Superseded by MathAnimals_PRD_FINAL.md

---

## 1. Product Overview

**MathAnimals** is a bilingual (English / Hebrew) mobile educational game for young children that teaches fundamental arithmetic through an engaging, animal-themed world. Kids progress through 10 levels of increasing difficulty, solving math problems (numbers 0–100) across four operations: addition, subtraction, multiplication, and division.

A core pedagogical feature in early levels is **Visual Counting Mode**: for `3 + 1`, the game displays 3 bunny sprites on the left and 1 bunny sprite on the right, separated by a `+` symbol — children count the animals to find the answer. This visual scaffold fades out gradually across levels.

All UI text, questions, and audio narration are available in both **English** and **Hebrew**, with full RTL (right-to-left) layout support for Hebrew.

---

## 2. Goals & Success Metrics

| Goal | Metric |
|------|--------|
| Teach arithmetic 0–100 | 80%+ correct answers per level before advancing |
| Keep kids engaged | Average session ≥ 5 minutes |
| Progressive difficulty | Level completion rate decreases gradually (no cliff) |
| Visual counting scaffold | Levels 1–3 always show animal sprites for each operand |
| Bilingual | 100% of UI strings translated; RTL layout verified in Hebrew |

---

## 3. Target Audience

- **Primary:** Children ages 4–10 (English and Hebrew-speaking households)
- **Secondary:** Parents, teachers (monitoring save-data progress)
- **Reading assumption:** Minimal — all instructions delivered via audio + visual cues
- **Device:** Smartphone & tablet (portrait orientation)

---

## 4. Core Gameplay Loop

```
[Home Screen]  ←→  [Language Toggle 🇬🇧 / 🇮🇱]
        ↓
[Level Select — winding path map]
        ↓
[Level starts → Tutorial overlay on Level 1 first launch]
        ↓
[Math Question Displayed]
  ├─ Levels 1–3:  Full Animal Sprite Grid  (Visual Counting)
  ├─ Levels 4–5:  Partial sprites + numeric label
  └─ Levels 6–10: Numeric question only
        ↓
[Player taps one of 4 answer buttons]
        ↓
  ┌─ Correct ─────────────────────────────────────────┐
  │  → Sparkle particles + green glow on button        │
  │  → Animal plays `happy` animation + sound          │
  │  → Short 0.6s pause → Next question               │
  └────────────────────────────────────────────────────┘
  ┌─ Wrong ────────────────────────────────────────────┐
  │  → Red shake on button + Animal plays `sad`        │
  │  → Lose 1 life ❤️                                  │
  │  → If 2nd wrong on same question → hint shown      │
  │  → If 0 lives → Level Fail scene                  │
  │  → Otherwise → Same question re-displayed          │
  └────────────────────────────────────────────────────┘
        ↓
[10 questions completed → Level Complete scene]
        ↓
[Stars awarded (1–3) → save → Unlock next level]
```

---

## 5. Game Structure

### 5.1 Level Overview

| Level | Operation(s) | Result Range | Visual Mode | Mascot |
|-------|-------------|-------------|-------------|--------|
| 1 | Addition | 0–5 | Full sprites | 🐰 Benny |
| 2 | Addition | 0–10 | Full sprites | 🐰 Benny |
| 3 | Subtraction | 0–10 | Full sprites | 🐸 Fifi |
| 4 | Addition + Subtraction | 0–20 | Partial sprites | 🐱 Coco |
| 5 | Addition + Subtraction | 0–30 | Partial sprites | 🐱 Coco |
| 6 | Multiplication ×1–5 | 0–50 | Numeric only | 🦁 Leo |
| 7 | Multiplication ×1–10 | 0–100 | Numeric only | 🐘 Ellie |
| 8 | Division ÷1–5 | 0–50 | Numeric only | 🦊 Felix |
| 9 | Division ÷1–10 | 0–100 | Numeric only | 🦉 Ollie |
| 10 | All four operations | 0–100 | Numeric only | 🦄 Una |

**"Result Range"** is the range of the **answer**, not the operands. Question generation (Section 13.1) enforces this.

### 5.2 Questions Per Level

- **10 questions** per session
- Randomly generated within level constraints; no duplicate questions in one session
- Division always produces whole-number answers (no fractions, no remainders)
- If question generation cannot produce a non-duplicate after 20 attempts, allow a duplicate silently (edge case safety valve)

### 5.3 Star Rating

Scoring is based on **correct answers out of 10**, regardless of retries on the same question.

| Stars | Condition |
|-------|-----------|
| ⭐⭐⭐ | 9–10 correct |
| ⭐⭐ | 7–8 correct |
| ⭐ | 4–6 correct |
| 🔒 Fail | ≤ 3 correct — level locked, must replay |

> "Correct" = player selected the right answer on any attempt for that question slot.
> Only the final outcome per question slot counts toward the score (not retry count).

---

## 6. Tutorial (First Launch — Level 1 Only)

Triggered when `save_data.first_launch == true`. Shown **before** the first question.

### 6.1 Tutorial Flow

```
[Step 1] Benny bounces in with `intro` animation
         Speech bubble: "Hi! I'm Benny! Let's count together!" (localized)
         → Tap anywhere to continue

[Step 2] A sample question appears: "2 + 1"
         Sprite groups shown (2 bunnies | + | 1 bunny)
         Arrow points to sprites: "Count the animals!" (localized)
         → Tap anywhere to continue

[Step 3] Arrow points to answer buttons
         "Tap the right answer!" (localized)
         → Tap anywhere to dismiss tutorial

[Step 4] Tutorial dismissed → first real question begins
```

- Tutorial is **not re-shown** unless save data is reset
- Tutorial can be **skipped** by tapping a small "Skip" button (top-right, appears after 2 seconds)
- All tutorial speech bubbles use the same localization system (`tr("tutorial_step_1")` etc.)

| Key | English | Hebrew |
|-----|---------|--------|
| `tutorial_step_1` | Hi! I'm Benny! Let's count together! | שלום! אני בני! בוא נספור ביחד! |
| `tutorial_step_2` | Count the animals! | תספור את החיות! |
| `tutorial_step_3` | Tap the right answer! | לחץ על התשובה הנכונה! |
| `tutorial_skip` | Skip | דלג |

---

## 7. Visual Counting Mode (Levels 1–5)

### 7.1 Full Visual Mode (Levels 1–3) — Layout

The sprite area occupies the **top 38% of the screen**, replacing the mascot area used in higher levels.

**Example: `3 + 1` (Addition)**
```
┌──────────────────────────────────────────┐
│                                          │
│   🐰 🐰 🐰        ➕        🐰           │
│   [left group]          [right group]    │
│                                          │
│  "How many bunnies are there in total?"  │
│                                          │
│  ┌──────┐  ┌──────┐  ┌──────┐  ┌──────┐ │
│  │  2   │  │  3   │  │  4   │  │  5   │ │
│  └──────┘  └──────┘  └──────┘  └──────┘ │
└──────────────────────────────────────────┘
```

**Example: `5 - 2` (Subtraction)**
```
┌──────────────────────────────────────────┐
│                                          │
│  🐸 🐸 🐸 🐸 🐸   ➖   🐸✗ 🐸✗          │
│  [solid group]       [faded+X group]     │
│                                          │
│  "How many frogs are left?"              │
│                                          │
│  ┌──────┐  ┌──────┐  ┌──────┐  ┌──────┐ │
│  │  2   │  │  3   │  │  4   │  │  5   │ │
│  └──────┘  └──────┘  └──────┘  └──────┘ │
└──────────────────────────────────────────┘
```

**Subtraction rendering rule:** Show `a` sprites total in left group (all solid). Show `b` sprites in right group with `modulate.a = 0.4` + a red ❌ TextureRect child overlay. The child taps a faded sprite and hears the animal sound — this reinforces "taking away."

**No separate faded asset files needed** — the faded effect is achieved purely in-engine with `modulate.a = 0.4` on the normal sprite.

### 7.2 Partial Visual Mode (Levels 4–5) — Layout

Rule: **the left operand is always shown as sprites; the right operand is always shown as a digit.** This is deterministic — no randomization of which side gets sprites.

```
┌──────────────────────────────────────────┐
│                                          │
│   🐱 🐱 🐱 🐱        ➕        7         │
│   [sprite group]             [digit]     │
│                                          │
│         "4 + 7 = ?"                      │
│                                          │
└──────────────────────────────────────────┘
```

If the left operand exceeds 10 (possible at Level 4–5), **switch to numeric only** for that question — do not attempt to render >10 sprites. `visual_mode` for that question becomes `"none"` even within Levels 4–5.

### 7.3 Sprite Grid Layout Rules

| Operand Value | Layout |
|--------------|--------|
| 1–5 | Single row |
| 6–10 | Two rows of 5 |
| > 10 | Digit only (no sprites) |

- Sprite size: 60×60px rendered (source art: 120×120px, transparent background)
- Gap between sprites: 8px
- Each sprite is a `TextureButton` node (handles tap input natively in Godot 4)
- Sprites animate with staggered pop-in: `0.05s` delay per sprite, scale from `0.0` to `1.0`
- Tapping any sprite: plays `animal_{name}_count.wav` + `wiggle` tween (scale 1.0 → 1.3 → 1.0 over 0.2s)

### 7.4 Transition to Numeric Mode

At the **Level 5 complete screen**, Coco the Cat plays the `grow_up` animation (exclusive to Coco's sprite sheet) and a localized message is shown. From Level 6 onward, the mascot is displayed in the upper area and there are no sprite counting groups.

---

## 8. Animal Characters

### 8.1 Mascot Roster

| Animal | Name | Levels | Operation(s) | Needs `grow_up` anim |
|--------|------|--------|-------------|----------------------|
| 🐰 Bunny | Benny | 1–2 | Addition | No |
| 🐸 Frog | Fifi | 3 | Subtraction | No |
| 🐱 Cat | Coco | 4–5 | Add + Subtract | **Yes** (Level 5 end only) |
| 🦁 Lion | Leo | 6 | Multiplication ×1–5 | No |
| 🐘 Elephant | Ellie | 7 | Multiplication ×1–10 | No |
| 🦊 Fox | Felix | 8 | Division ÷1–5 | No |
| 🦉 Owl | Ollie | 9 | Division ÷1–10 | No |
| 🦄 Unicorn | Una | 10 | All operations | No |

### 8.2 Animation States

All mascots require these states in their `AnimationPlayer`:

| State | Trigger | Notes |
|-------|---------|-------|
| `idle` | Default; question displayed | Gentle loop (breathing, ear twitch, etc.) |
| `happy` | Correct answer | Plays once, then returns to `idle` |
| `sad` | Wrong answer | Plays once, then returns to `idle` |
| `celebrate` | Level complete | Loops until scene transitions |
| `hint` | 2nd wrong on same question | Plays once, then returns to `idle` |
| `intro` | First visit to a level | Plays once, then `idle` |
| `counting` | Sprite tapped (Benny/Fifi/Coco only) | Plays once, then returns to current state |
| `grow_up` | **Coco only** — Level 5 end screen | Plays once, then `celebrate` |

> `grow_up` asset is only required for Coco's sprite sheet. All other animals can omit it.

### 8.3 Asset Requirements — Mascots

```
assets/animals/mascots/
  benny_spritesheet.png    ← AnimationPlayer frames for all states above
  fifi_spritesheet.png
  coco_spritesheet.png     ← Includes grow_up frames
  leo_spritesheet.png
  ellie_spritesheet.png
  felix_spritesheet.png
  ollie_spritesheet.png
  una_spritesheet.png
```

All spritesheets: transparent background, consistent canvas size per animal, recommended minimum 256×256px per frame.

### 8.4 Asset Requirements — Counting Sprites

Only Benny, Fifi, and Coco need small counting sprites (used in the sprite grid):

```
assets/animals/counting/
  benny_count.png     ← 120×120px, transparent BG, single pose
  fifi_count.png
  coco_count.png
```

Faded state is applied in-engine (`modulate.a = 0.4`). No separate faded asset files needed.

---

## 9. Bilingual Support (English & Hebrew)

### 9.1 Language Selection

- **Default:** English
- Toggle: 🇬🇧 / 🇮🇱 button, always visible top-right of Home Screen and in Settings
- Change takes effect **immediately** with no restart
- Preference saved to `save_data.settings.language`

### 9.2 RTL Layout Rules

When Hebrew is active (`LocaleManager.is_rtl == true`), each scene's `_ready()` sets `layout_direction = Control.LAYOUT_DIRECTION_RTL` on the root Control node. Godot 4 propagates RTL to children automatically.

Additional manual adjustments per scene:

| Scene | Manual RTL adjustment |
|-------|----------------------|
| `GameScreen` | Swap `LeftSpriteGroup` ↔ `RightSpriteGroup` anchor order |
| `LevelSelect` | Mirror path direction (set `scale.x = -1` on path container) |
| `HomeScreen` | Language button stays top-right (no swap — already corner-anchored) |
| Progress bar | Set fill direction to right-to-left via `TextureProgressBar.fill_mode` |

Answer buttons (2×2 grid) require **no mirroring** — layout is symmetric.

### 9.3 Localization File Structure

```
res://locales/
  strings.csv              ← Master source (UTF-8 with BOM for Hebrew)
  en.translation           ← Auto-generated by Godot
  he.translation           ← Auto-generated by Godot
```

String substitution pattern:
```gdscript
# Correct pattern in Godot 4:
label.text = tr("q_addition") % [a, b]
# tr() returns "What is %d + %d ?" and % substitutes the ints
```

### 9.4 Full Translation String Table

| Key | English | Hebrew |
|-----|---------|--------|
| `app_name` | MathAnimals | חיות המספרים |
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
| `tts_unavailable` | (no display — TTS silently skipped) | — |

### 9.5 Audio Narration Strategy

**Primary:** Use Godot 4 TTS (`DisplayServer.tts_speak(text, voice_id, volume, pitch, rate)`)
- English voice ID: first available `en-US` or `en-GB` voice from `DisplayServer.tts_get_voices()`
- Hebrew voice ID: first available `he-IL` voice
- Fallback: if TTS unavailable on device, narration is silently skipped — game remains playable

**Pre-recorded overrides** (higher quality, stored as `.wav`):
```
assets/audio/narration/en/
  correct.wav           ← "Correct! Great job!"
  wrong.wav             ← "Oops! Try again!"
  level_complete.wav    ← "Amazing! Level complete!"
  level_fail.wav        ← "Let's try again!"
  grow_up.wav           ← "You're so smart!"

assets/audio/narration/he/
  correct.wav           ← "נכון! כל הכבוד!"
  wrong.wav             ← "אופס! נסה שוב!"
  level_complete.wav    ← "מדהים! סיימת את השלב!"
  level_fail.wav        ← "בוא ננסה שוב!"
  grow_up.wav           ← "כל הכבוד!"
```

Individual question narration (e.g. "What is 3 plus 4?") uses **TTS only** — no pre-recorded per-question files.

### 9.6 Font Requirements

```
assets/fonts/
  FredokaOne-Regular.ttf      ← English headings (Google Fonts, OFL license)
  NunitoBold.ttf               ← English body / buttons
  SecularOne-Regular.ttf       ← Hebrew (Google Fonts, OFL license)
  VarelaRound-Regular.ttf      ← Hebrew fallback
```

Godot 4 font fallback chain: set `SecularOne` as fallback on all `FontFile` resources so Hebrew characters render correctly even in an English-primary label.

---

## 10. UI / UX Specifications

### 10.1 Screen — Visual Counting Mode (Levels 1–3)

```
┌─────────────────────────────┐
│  [⭐ 0]  Level 1  [❤️❤️❤️]  │  ← Header bar
│  ──────────────────────────  │
│                              │
│  🐰 🐰 🐰    ➕    🐰        │  ← Sprite area (~38% height)
│                              │
│  ──────────────────────────  │
│  "How many bunnies total?"   │  ← Localized question label
│                              │
│  ┌────────┐    ┌────────┐   │
│  │   3    │    │   4    │   │  ← Answer buttons (2×2 grid)
│  └────────┘    └────────┘   │
│  ┌────────┐    ┌────────┐   │
│  │   2    │    │   5    │   │
│  └────────┘    └────────┘   │
│                              │
│  ● ● ○ ○ ○ ○ ○ ○ ○ ○       │  ← 10-dot progress indicator
└─────────────────────────────┘
```

### 10.2 Screen — Numeric Mode (Levels 6–10)

```
┌─────────────────────────────┐
│  [⭐ 12]  Level 7  [❤️❤️❤️]  │
│                              │
│        🐘  [idle anim]       │  ← Mascot (~40% height)
│                              │
│      "What is 6 × 7 ?"       │  ← Numeric question
│                              │
│  ┌────────┐    ┌────────┐   │
│  │   40   │    │   42   │   │
│  └────────┘    └────────┘   │
│  ┌────────┐    ┌────────┐   │
│  │   36   │    │   45   │   │
│  └────────┘    └────────┘   │
│                              │
│  ● ● ● ● ● ○ ○ ○ ○ ○  ⏱20 │  ← Progress + timer
└─────────────────────────────┘
```

### 10.3 Hebrew RTL Layout Example (Level 1)

```
┌─────────────────────────────┐
│  [❤️❤️❤️]  שלב 1  [⭐ 0]   │  ← Header mirrored
│  ──────────────────────────  │
│                              │
│    🐰    ➕    🐰 🐰 🐰      │  ← Sprite sides swapped
│                              │
│  "כמה ארנבות יש בסך הכול?"  │  ← RTL, right-aligned
│                              │
│  ┌────────┐    ┌────────┐   │
│  │   3    │    │   4    │   │  ← Buttons: symmetric, no mirror
│  └────────┘    └────────┘   │
└─────────────────────────────┘
```

### 10.4 Answer Buttons

- 4 choices: one correct, three distractors
- **Distractor generation:** `correct ± rng.randi_range(1, 5)`, clamped so all choices `>= 0` and `<= 110`. Regenerate any distractor that duplicates another choice or equals the correct answer.
- Minimum tap target: **88×88px** (Apple HIG standard)
- Button colors (assigned in fixed order, rotated per question): `#FFD166`, `#06D6A0`, `#118AB2`, `#EF476F`
- Correct feedback: green glow + `CPUParticles2D` sparkle burst + `happy` animation
- Wrong feedback: `Tween` horizontal shake (±10px, 3 cycles, 0.1s each) + `sad` animation
- **Buttons disabled for 0.6s** after any tap to prevent double-taps

### 10.5 Life Lost Animation

When a life is lost: the rightmost filled ❤️ in the header plays a `Tween` scale pulse (`1.0 → 1.5 → 0.0`) over `0.4s`, then is replaced by an empty heart sprite.

### 10.6 Timer Visual (Levels 5–10)

- Node: `TextureProgressBar` with radial fill mode (`FILL_CLOCKWISE`)
- Positioned: bottom-right of screen, 64×64px
- Color transitions via `Tween`: green (`#2DC653`) → yellow (`#FFD166`) → red (`#FF4D4D`)
  - Green: 100%–50% remaining
  - Yellow: 50%–20% remaining
  - Red: 20%–0% remaining
- On timeout: counts as wrong answer, timer resets for next question

### 10.7 Color Palette

| Element | Color |
|---------|-------|
| Background | `#E8F4FD` (soft sky blue) |
| Answer button A | `#FFD166` (yellow) |
| Answer button B | `#06D6A0` (teal) |
| Answer button C | `#118AB2` (blue) |
| Answer button D | `#EF476F` (pink) |
| Correct flash | `#2DC653` |
| Wrong flash | `#FF4D4D` |
| Header bar | `#FFFFFF` + shadow |
| Progress fill | `#FFD700` (gold) |

---

## 11. Audio

### 11.1 SFX Inventory

| File | Description | Duration |
|------|-------------|----------|
| `sfx/correct.wav` | Cheerful chime | ~0.5s |
| `sfx/wrong.wav` | Low "bwong" | ~0.5s |
| `sfx/level_complete.wav` | Fanfare jingle | ~3s |
| `sfx/level_fail.wav` | Descending tone | ~1s |
| `sfx/button_tap.wav` | Soft click | ~0.1s |
| `sfx/sprite_tap.wav` | Playful boing | ~0.3s |
| `sfx/life_lost.wav` | Short "ouch" | ~0.4s |
| `sfx/level_unlock.wav` | Ding + shimmer | ~0.8s |
| `sfx/animal_benny_happy.wav` | Bunny squeak | ~0.5s |
| `sfx/animal_benny_sad.wav` | Bunny whimper | ~0.5s |
| `sfx/animal_benny_count.wav` | Short squeak | ~0.2s |
| `sfx/animal_fifi_happy.wav` | Frog ribbit | ~0.5s |
| `sfx/animal_fifi_sad.wav` | Sad ribbit | ~0.5s |
| `sfx/animal_fifi_count.wav` | Short ribbit | ~0.2s |
| `sfx/animal_coco_happy.wav` | Cat meow | ~0.5s |
| `sfx/animal_coco_sad.wav` | Sad meow | ~0.5s |
| `sfx/animal_coco_count.wav` | Short meow | ~0.2s |
| `sfx/animal_leo_happy.wav` | Lion cub roar | ~0.5s |
| `sfx/animal_leo_sad.wav` | Sad growl | ~0.5s |
| `sfx/animal_ellie_happy.wav` | Elephant trumpet | ~0.5s |
| `sfx/animal_ellie_sad.wav` | Sad trumpet | ~0.5s |
| `sfx/animal_felix_happy.wav` | Fox yip | ~0.5s |
| `sfx/animal_felix_sad.wav` | Sad yip | ~0.5s |
| `sfx/animal_ollie_happy.wav` | Owl hoot | ~0.5s |
| `sfx/animal_ollie_sad.wav` | Sad hoot | ~0.5s |
| `sfx/animal_una_happy.wav` | Magical chime | ~0.5s |
| `sfx/animal_una_sad.wav` | Soft whimper | ~0.5s |

### 11.2 Background Music

10 levels share **3 unique music tracks** (looping, ~2 min each, no lyrics):

| Track | Levels | Mood |
|-------|--------|------|
| `music/track_meadow.ogg` | 1–3 | Gentle, slow-paced, playful |
| `music/track_adventure.ogg` | 4–7 | Upbeat, slightly faster |
| `music/track_challenge.ogg` | 8–10 | Energetic, exciting |

All audio: CC0 license or original composition.

---

## 12. Progression & Persistence

### 12.1 Save Data Schema (JSON via `FileAccess`)

```json
{
  "version": 2,
  "first_launch": true,
  "player_name": "",
  "levels": {
    "1": { "unlocked": true,  "stars": 0, "best_score": 0 },
    "2": { "unlocked": false, "stars": 0, "best_score": 0 },
    "3": { "unlocked": false, "stars": 0, "best_score": 0 },
    "4": { "unlocked": false, "stars": 0, "best_score": 0 },
    "5": { "unlocked": false, "stars": 0, "best_score": 0 },
    "6": { "unlocked": false, "stars": 0, "best_score": 0 },
    "7": { "unlocked": false, "stars": 0, "best_score": 0 },
    "8": { "unlocked": false, "stars": 0, "best_score": 0 },
    "9": { "unlocked": false, "stars": 0, "best_score": 0 },
    "10": { "unlocked": false, "stars": 0, "best_score": 0 }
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

- `version` field enables future migration logic in `GameManager.load_game()`
- `first_launch` set to `false` after tutorial is dismissed
- Save path: `user://save_data.json` (Godot's user data directory, sandboxed per platform)

### 12.2 Save Error Handling

- If `save_data.json` is missing on load → create fresh default save
- If JSON is malformed / fails to parse → overwrite with default save + show `tr("save_error")` toast for 2 seconds
- Save is called after every level completion and after every settings change

### 12.3 Unlock Logic

- Level 1: always unlocked
- Level N+1 unlocks when Level N `stars >= 1`
- `best_score` records the highest correct-answer count across all attempts
- `stars` records the highest star rating earned (not recalculated each replay — only upgraded)

---

## 13. Scenes & Navigation

### 13.1 Scene List

| Scene | File | Purpose |
|-------|------|---------|
| Main | `Main.tscn` | Entry point; loads `GameManager`, `AudioManager`, `LocaleManager`; transitions to HomeScreen |
| HomeScreen | `HomeScreen.tscn` | Title, Play button, language toggle, settings icon |
| LevelSelect | `LevelSelect.tscn` | 10-level winding path; mascot walks to current level |
| GameScreen | `GameScreen.tscn` | Core gameplay; contains VisualCountingArea + NumericQuestion + AnswerGrid |
| PauseMenu | `PauseMenu.tscn` | Overlay; Resume / Quit Level buttons |
| LevelComplete | `LevelComplete.tscn` | Stars display, Next Level / Replay / Home buttons |
| LevelFail | `LevelFail.tscn` | Try Again / Home buttons |
| Settings | `Settings.tscn` | Sound, music, timer, language toggles |

### 13.2 Scene Tree — GameScreen Detail

```
GameScreen (Node2D)
├── Header (CanvasLayer)
│   ├── StarsLabel (Label)
│   ├── LevelLabel (Label)
│   └── HeartsRow (HBoxContainer)
│       └── HeartSprite × 3 (TextureRect)
├── VisualCountingArea (Control) ← visible on Levels 1–5
│   ├── LeftSpriteGroup (HBoxContainer / GridContainer)
│   │   └── CountingSprite × N (TextureButton + script)
│   ├── OperatorLabel (Label)
│   └── RightSpriteGroup (HBoxContainer / GridContainer)
│       └── CountingSprite × N (TextureButton + script)
├── MascotArea (Control) ← visible on Levels 6–10
│   └── AnimalMascot (AnimatedSprite2D + AnimalCharacter.gd)
├── QuestionLabel (Label) ← always visible
├── AnswerGrid (GridContainer, 2 cols)
│   └── AnswerButton × 4 (TextureButton + AnswerButton.gd)
├── ProgressDots (HBoxContainer)
│   └── Dot × 10 (TextureRect)
├── TimerArc (TextureProgressBar) ← visible on Levels 5–10 when timer_enabled
└── PauseButton (TextureButton) ← top-left, always visible
```

---

## 14. Script Specifications

### 14.1 `GameManager.gd` (Autoload Singleton)

```gdscript
# Registered in Project Settings > Autoload as "GameManager"
var current_level: int = 1
var score: int = 0           # correct answers this session (final per-slot)
var question_index: int = 0  # 0–9
var lives: int = 3
var save_data: Dictionary

func start_level(level: int) -> void
func submit_answer(chosen: int, correct: int) -> bool  # returns true if correct
func complete_level() -> int   # calculates and returns stars (1–3), saves
func fail_level() -> void      # called when lives reach 0
func save_game() -> void       # writes to user://save_data.json
func load_game() -> void       # reads; creates default on error
func reset_session() -> void   # resets score/lives/question_index for new attempt
func _migrate_save(data: Dictionary) -> Dictionary  # handles version upgrades
```

### 14.2 `QuestionGenerator.gd`

Return type — always a Dictionary with these keys:

```gdscript
{
  "a": int,                  # left operand
  "b": int,                  # right operand
  "op": String,              # "+", "-", "×", "÷"
  "correct": int,            # answer
  "choices": Array[int],     # 4 values, shuffled, includes correct
  "question_key": String,    # tr() key e.g. "q_addition"
  "visual_mode": String,     # "full", "partial", or "none"
  "sprite_animal": String    # animal name for sprites e.g. "benny"
}
```

**Per-level generation rules:**

| Level | Op | Constraint | Result cap |
|-------|----|-----------|------------|
| 1 | + | a,b ∈ [0,4]; a+b ≤ 5 | ≤ 5 |
| 2 | + | a,b ∈ [0,9]; a+b ≤ 10 | ≤ 10 |
| 3 | − | a ∈ [1,10], b ∈ [0,a]; a−b ≥ 0 | ≤ 10 |
| 4 | +/− | results ≤ 20; for −: a≥b; a,b ≤ 20 | ≤ 20 |
| 5 | +/− | results ≤ 30; same constraints | ≤ 30 |
| 6 | × | a ∈ [1,10], b ∈ [1,5]; product ≤ 50 | ≤ 50 |
| 7 | × | a ∈ [1,10], b ∈ [1,10]; product ≤ 100 | ≤ 100 |
| 8 | ÷ | b ∈ [1,5], c ∈ [1,10]; a = b×c; a ≤ 50 | ≤ 50 |
| 9 | ÷ | b ∈ [1,10], c ∈ [1,10]; a = b×c; a ≤ 100 | ≤ 100 |
| 10 | any | pick op randomly; apply matching Level 2/5/7/9 rules | ≤ 100 |

**visual_mode assignment in generator:**
- Level 1–3: `"full"` always
- Level 4–5: `"partial"` if left operand `a ≤ 10`, else `"none"`
- Level 6–10: `"none"` always

**Distractor generation:**
```gdscript
func _generate_distractors(correct: int) -> Array[int]:
    var result: Array[int] = []
    var attempts = 0
    while result.size() < 3 and attempts < 50:
        var d = correct + rng.randi_range(-5, 5)
        d = clamp(d, 0, 110)
        if d != correct and d not in result:
            result.append(d)
        attempts += 1
    # Safety: fill remaining with sequential fallback
    var fallback = correct + 1
    while result.size() < 3:
        if fallback != correct and fallback not in result:
            result.append(fallback)
        fallback += 1
    result.append(correct)
    result.shuffle()
    return result
```

### 14.3 `LevelConfig.gd`

```gdscript
# Accessed as LevelConfig.LEVELS[level_number]
const LEVELS: Dictionary = {
  1:  { "ops":["+"],            "max":5,   "time_sec":0,  "visual":"full",    "animal":"benny"                    },
  2:  { "ops":["+"],            "max":10,  "time_sec":0,  "visual":"full",    "animal":"benny"                    },
  3:  { "ops":["-"],            "max":10,  "time_sec":0,  "visual":"full",    "animal":"fifi"                     },
  4:  { "ops":["+","-"],        "max":20,  "time_sec":0,  "visual":"partial", "animal":"coco"                     },
  5:  { "ops":["+","-"],        "max":30,  "time_sec":30, "visual":"partial", "animal":"coco"                     },
  6:  { "ops":["×"],            "max":50,  "time_sec":30, "visual":"none",    "animal":"leo",   "mult_max":5      },
  7:  { "ops":["×"],            "max":100, "time_sec":25, "visual":"none",    "animal":"ellie", "mult_max":10     },
  8:  { "ops":["÷"],            "max":50,  "time_sec":25, "visual":"none",    "animal":"felix", "div_max":5       },
  9:  { "ops":["÷"],            "max":100, "time_sec":20, "visual":"none",    "animal":"ollie", "div_max":10      },
  10: { "ops":["+","-","×","÷"],"max":100, "time_sec":20, "visual":"none",    "animal":"una"                      }
}
```

### 14.4 `LocaleManager.gd` (Autoload Singleton)

```gdscript
# Registered in Project Settings > Autoload as "LocaleManager"
var current_language: String = "en"
var is_rtl: bool = false

signal language_changed(lang: String)

func set_language(lang: String) -> void:
    current_language = lang
    is_rtl = (lang == "he")
    TranslationServer.set_locale(lang)
    AudioManager.set_tts_language(lang)
    GameManager.save_game()
    emit_signal("language_changed", lang)
    # Note: each scene self-applies RTL in its own _ready() and by
    # connecting to language_changed signal. There is no global scene traversal.

func get_tts_locale() -> String:
    return "he-IL" if current_language == "he" else "en-US"
```

Each scene that has layout-direction-sensitive nodes connects to `LocaleManager.language_changed` and calls `_apply_rtl()` on itself.

### 14.5 `AudioManager.gd` (Autoload Singleton)

```gdscript
# Registered in Project Settings > Autoload as "AudioManager"
var tts_available: bool = false
var tts_voice_id: String = ""

func _ready() -> void:
    var voices = DisplayServer.tts_get_voices()
    tts_available = voices.size() > 0
    set_tts_language(LocaleManager.current_language)

func set_tts_language(lang: String) -> void:
    var locale = "he-IL" if lang == "he" else "en-US"
    for v in DisplayServer.tts_get_voices():
        if v["language"].begins_with(locale.left(2)):
            tts_voice_id = v["id"]
            return

func speak(text: String) -> void:
    if tts_available and GameManager.save_data.settings.get("sound_enabled", true):
        DisplayServer.tts_speak(text, tts_voice_id, 90, 1.0, 1.0)
    # Silently skipped if TTS unavailable

func play_sfx(key: String) -> void   # plays assets/audio/sfx/{key}.wav
func play_narration(key: String) -> void   # plays narration/{lang}/{key}.wav if exists, else TTS
func play_music(track_name: String) -> void
func stop_music() -> void
func play_animal_sound(animal: String, state: String) -> void
    # e.g. play_animal_sound("benny", "happy") → sfx/animal_benny_happy.wav
```

### 14.6 `AnimalCharacter.gd`

```gdscript
# Attached to AnimatedSprite2D in MascotArea
@export var animal_name: String

func play_state(state: String) -> void:
    $AnimationPlayer.play(state)

func _on_AnimationPlayer_animation_finished(anim_name: String) -> void:
    if anim_name not in ["idle", "celebrate"]:
        $AnimationPlayer.play("idle")
```

### 14.7 `CountingSprite.gd`

```gdscript
# Attached to TextureButton nodes in VisualCountingArea
@export var animal_name: String
@export var is_crossed_out: bool = false

func _ready() -> void:
    if is_crossed_out:
        modulate.a = 0.4
        var x_overlay = TextureRect.new()
        x_overlay.texture = preload("res://assets/ui/cross_overlay.png")
        x_overlay.anchor_right = 1.0
        x_overlay.anchor_bottom = 1.0
        add_child(x_overlay)

func _on_pressed() -> void:
    AudioManager.play_animal_sound(animal_name, "count")
    var tween = create_tween()
    tween.tween_property(self, "scale", Vector2(1.3, 1.3), 0.1)
    tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.1)
```

### 14.8 `AnswerButton.gd`

```gdscript
@export var value: int
signal answer_selected(value: int)

func _on_pressed() -> void:
    disabled = true   # prevent double tap
    emit_signal("answer_selected", value)

func flash_correct() -> void:
    # Green glow tween + spawn CPUParticles2D
    pass

func flash_wrong() -> void:
    # Horizontal shake tween
    var tween = create_tween()
    for i in 3:
        tween.tween_property(self, "position:x", position.x + 10, 0.05)
        tween.tween_property(self, "position:x", position.x - 10, 0.05)
    tween.tween_property(self, "position:x", position.x, 0.05)
```

---

## 15. Back Navigation & Pause

### 15.1 Back Button / Swipe Behaviour

| Screen | Back action |
|--------|------------|
| HomeScreen | Minimize app (default OS behaviour) |
| LevelSelect | Return to HomeScreen |
| GameScreen | Open PauseMenu overlay |
| PauseMenu | Resume (dismiss overlay) |
| LevelComplete | Navigate to LevelSelect |
| LevelFail | Navigate to LevelSelect |
| Settings | Return to HomeScreen |

Implemented via `_input(event)` on each scene, checking `event.is_action_pressed("ui_cancel")`.

### 15.2 Pause Menu

Triggered by: system back button during GameScreen, or the `PauseButton` (top-left corner, always visible during gameplay).

```
PauseMenu (CanvasLayer, always on top)
├── DimRect (ColorRect, full screen, #000000 at 50% alpha)
└── Panel (centered)
    ├── Label: tr("lbl_pause")
    ├── Button: tr("btn_resume")   → dismiss overlay, un-pause timer
    └── Button: tr("btn_quit_level") → confirmation dialog → LevelSelect
```

Timer is paused (`get_tree().paused = true`) while PauseMenu is open.
GameScreen and PauseMenu must be in the `process_mode = ALWAYS` group to remain responsive.

---

## 16. Level Select Screen Detail

- **"Current" mascot** on the path = mascot of the **highest unlocked level**
- Mascot is statically placed at that level's node; no walking animation required in v1.0
- Each level node shows:
  - Level number
  - Star count (0–3 gold stars, or empty outlines)
  - 🔒 icon if locked
- Tapping a locked level: plays `sfx/button_tap.wav` + gentle shake; no navigation

---

## 17. Error Handling & Edge Cases

| Scenario | Behaviour |
|----------|-----------|
| Save file missing | Create default save silently |
| Save file corrupted (JSON parse error) | Overwrite with default + show `tr("save_error")` toast 2s |
| TTS not available on device | Silently skip narration; game fully playable |
| TTS Hebrew voice not found | Fall back to any available voice or skip |
| No valid non-duplicate question after 20 tries | Allow duplicate silently |
| Distractor generation stuck in loop | Safety fallback after 50 tries (see `QuestionGenerator._generate_distractors`) |
| Timer fires while question transitioning | Ignore timer signal during 0.6s answer-feedback window |
| App backgrounded mid-level | Godot auto-pauses; timer remains paused until foreground |

---

## 18. Godot Project Settings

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

[rendering]
renderer/rendering_method = "mobile"

[internationalization]
locale/locale_filter_mode = 1
locale/locale_filter = PackedStringArray("en", "he")
locale/fallback = "en"

[input]
# Ensure ui_cancel is mapped to Android back button (default in Godot 4)
```

> **Note on autoloads:** In Godot 4, autoload scripts live in `res://scripts/`. There is no separate `autoloads/` folder. The `*` prefix in the autoload path marks them as singletons.

---

## 19. Platform Export Requirements

| Platform | Requirement |
|----------|------------|
| Android | Min SDK 24 (Android 7.0); target SDK 34 |
| Android | Add `he` to locale list in export settings |
| Android | `INTERNET` permission: NOT required (no network calls) |
| iOS | Min iOS 14; Universal (iPhone + iPad) |
| iOS | Add Hebrew locale (`he`) in Xcode project localization |
| iOS | Set `UIRequiresFullScreen = true` in export options |
| Both | App icon: 512×512px + Android adaptive (foreground/background layers) |
| Both | Splash: `Main.tscn` handles 2s animated logo before `HomeScreen` |
| Both | Godot 4 official export templates required (not custom builds) |

---

## 20. File & Asset Naming Conventions

```
res://
├── scenes/           Main.tscn, HomeScreen.tscn, LevelSelect.tscn,
│                     GameScreen.tscn, PauseMenu.tscn, LevelComplete.tscn,
│                     LevelFail.tscn, Settings.tscn
├── scripts/          GameManager.gd, QuestionGenerator.gd, LevelConfig.gd,
│                     AnimalCharacter.gd, CountingSprite.gd, AnswerButton.gd,
│                     LocaleManager.gd, AudioManager.gd
├── assets/
│   ├── animals/
│   │   ├── mascots/  {name}_spritesheet.png  (benny, fifi, coco, leo, ellie, felix, ollie, una)
│   │   └── counting/ {name}_count.png        (benny, fifi, coco only)
│   ├── backgrounds/  bg_level_{1-10}.png
│   ├── ui/           btn_answer.png, heart_full.png, heart_empty.png,
│   │                 star_full.png, star_empty.png, lock_icon.png,
│   │                 cross_overlay.png, flag_en.png, flag_he.png,
│   │                 pause_btn.png, settings_icon.png
│   ├── fonts/        FredokaOne-Regular.ttf, NunitoBold.ttf,
│   │                 SecularOne-Regular.ttf, VarelaRound-Regular.ttf
│   └── audio/
│       ├── sfx/      (see Section 11.1)
│       ├── music/    track_meadow.ogg, track_adventure.ogg, track_challenge.ogg
│       └── narration/
│           ├── en/   correct.wav, wrong.wav, level_complete.wav,
│           │         level_fail.wav, grow_up.wav
│           └── he/   correct.wav, wrong.wav, level_complete.wav,
│                     level_fail.wav, grow_up.wav
└── locales/          strings.csv, en.translation, he.translation
```

---

## 21. Out of Scope (v1.0)

- More than 2 languages
- Multiplayer
- Teacher / parental dashboard
- In-app purchases or ads
- Cloud save / accounts
- Fractions, decimals, negative numbers
- Achievements / badges
- Animated path mascot walking on Level Select

---

## 22. Definition of Done — Per Feature

**Visual Counting**
- [ ] Full sprite mode renders correct count for all operand values 1–10
- [ ] Subtraction shows faded + ❌ overlay on right-group sprites
- [ ] Partial mode always shows left operand as sprites (when ≤ 10), right as digit
- [ ] Tapping a sprite plays sound + wiggle; does not trigger answer selection
- [ ] Sprites exceeding 10 fall back to digit-only display

**Gameplay**
- [ ] 10 questions generated per session with no crash on any level
- [ ] Correct/wrong feedback animations play fully before next question
- [ ] Lives system decrements correctly; Level Fail triggers at 0 lives
- [ ] Star rating saves correctly and only upgrades (never downgrades)
- [ ] Timer counts down and triggers wrong-answer on timeout (Levels 5–10)
- [ ] Pause menu opens on back button / pause button; timer pauses correctly

**Bilingual / RTL**
- [ ] Language toggle switches all text instantly, no restart required
- [ ] All 35 translation keys display correctly in both languages
- [ ] Hebrew layout is RTL: header mirrored, sprite groups swapped, progress bar fills right-to-left
- [ ] TTS narrates questions in correct language; silently skips if unavailable
- [ ] Language preference survives app close and reopen

**Persistence**
- [ ] Save created fresh on first launch with `first_launch: true`
- [ ] Tutorial shown once on Level 1 first launch, not repeated
- [ ] Corrupted save file is overwritten gracefully without crash
- [ ] Level unlock chain works: Level N+1 unlocks after Level N ≥ 1 star

**Platform**
- [ ] Builds and runs on Android SDK 24+ without errors
- [ ] Builds and runs on iOS 14+ without errors
- [ ] All tap targets ≥ 88×88px
- [ ] No hardcoded strings — all text via `tr("KEY")`

---

*Document prepared for Cursor AI-assisted development.*
*Reviewed and finalized: May 2026 — v1.2.0*
