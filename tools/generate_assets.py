#!/usr/bin/env python3
"""Generate placeholder PNG and WAV assets for MathAnimals."""

import os
import struct
import wave
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

ANIMAL_COLORS = {
    "benny": (255, 182, 193),
    "fifi": (144, 238, 144),
    "coco": (255, 165, 100),
    "leo": (255, 215, 0),
    "ellie": (169, 169, 169),
    "felix": (255, 140, 60),
    "ollie": (139, 115, 85),
    "una": (221, 160, 221),
}


def write_png(path: Path, width: int, height: int, rgba_fn):
    path.parent.mkdir(parents=True, exist_ok=True)
    raw = bytearray()
    for y in range(height):
        raw.append(0)
        for x in range(width):
            raw.extend(rgba_fn(x, y, width, height))
    compressed = zlib.compress(bytes(raw), 9)

    def chunk(tag: bytes, data: bytes) -> bytes:
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

    ihdr = struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0)
    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", compressed) + chunk(b"IEND", b"")
    path.write_bytes(png)


def circle_rgba(x, y, w, h, color, alpha=255):
    cx, cy, r = w / 2, h / 2, min(w, h) * 0.38
    if (x - cx) ** 2 + (y - cy) ** 2 <= r ** 2:
        return (*color, alpha)
    return (0, 0, 0, 0)


def solid_rgba(color, alpha=255):
    return lambda x, y, w, h: (*color, alpha)


def make_count_sprite(name: str, color):
    import math
    path = ROOT / f"assets/animals/counting/{name}_count.png"
    w, h = 120, 120
    cx, cy = w / 2, h / 2 + 6
    body_r = 38

    def ear_bunny(x, y):
        for ex, ey in ((cx - 22, cy - 42), (cx + 22, cy - 42)):
            if (x - ex) ** 2 + (y - ey) ** 2 < 14 ** 2:
                return True
        return False

    def ear_frog(x, y):
        if (x - (cx - 28)) ** 2 + (y - (cy - 30)) ** 2 < 16 ** 2:
            return True
        if (x - (cx + 28)) ** 2 + (y - (cy - 30)) ** 2 < 16 ** 2:
            return True
        return False

    def mane_lion(x, y):
        if (x - cx) ** 2 + (y - cy) ** 2 < 48 ** 2 and (x - cx) ** 2 + (y - cy) ** 2 > 34 ** 2:
            return True
        return False

    def fn(x, y, _w, _h):
        # white highlight circle behind
        if (x - cx) ** 2 + (y - cy) ** 2 < (body_r + 4) ** 2:
            base = color
            if name == "benny" and ear_bunny(x, y):
                base = tuple(min(255, c + 20) for c in color)
            elif name == "fifi" and ear_frog(x, y):
                base = tuple(max(0, c - 30) for c in color)
            elif name == "leo" and mane_lion(x, y):
                base = (255, 180, 40)
            elif (x - cx) ** 2 + (y - cy) ** 2 < body_r ** 2:
                base = color
            else:
                return (0, 0, 0, 0)
            # eyes
            if (x - (cx - 14)) ** 2 + (y - (cy - 6)) ** 2 < 7 ** 2:
                return (40, 40, 60, 255)
            if (x - (cx + 14)) ** 2 + (y - (cy - 6)) ** 2 < 7 ** 2:
                return (40, 40, 60, 255)
            # eye shine
            if (x - (cx - 12)) ** 2 + (y - (cy - 8)) ** 2 < 2 ** 2:
                return (255, 255, 255, 255)
            if (x - (cx + 16)) ** 2 + (y - (cy - 8)) ** 2 < 2 ** 2:
                return (255, 255, 255, 255)
            # nose / mouth
            if name in ("benny", "coco", "una") and (x - cx) ** 2 + (y - (cy + 10)) ** 2 < 5 ** 2:
                return (255, 140, 150, 255)
            if name == "fifi" and abs(y - (cy + 14)) < 2 and abs(x - cx) < 12:
                return (40, 80, 40, 255)
            return (*base, 255)
        return (0, 0, 0, 0)

    write_png(path, w, h, fn)


def make_mascot_sheet(name: str, color):
    path = ROOT / f"assets/animals/mascots/{name}_spritesheet.png"
    frames = 8
    fw, fh = 256, 256

    def fn(x, y, w, h):
        frame = x // fw
        tint = tuple(min(255, c + frame * 8) for c in color)
        lx = x % fw
        return circle_rgba(lx, y, fw, fh, tint)

    write_png(path, fw * frames, fh, fn)
    return fw, fh, frames


def make_home_bg():
    import math
    w, h = 720, 1280

    def fn(x, y, _w, _h):
        t = y / h
        top = (255, 183, 77)      # warm orange
        mid = (255, 142, 155)    # pink
        bot = (135, 206, 250)     # sky blue
        if t < 0.45:
            u = t / 0.45
            c = tuple(int(top[i] + (mid[i] - top[i]) * u) for i in range(3))
        else:
            u = (t - 0.45) / 0.55
            c = tuple(int(mid[i] + (bot[i] - mid[i]) * u) for i in range(3))
        # soft sun
        if (x - 580) ** 2 + (y - 180) ** 2 < 90 ** 2:
            c = (255, 240, 120)
        # fluffy clouds
        for cx, cy, r in ((160, 220, 70), (520, 300, 55), (300, 140, 45)):
            if (x - cx) ** 2 + (y - cy) ** 2 < r ** 2:
                c = tuple(min(255, v + 40) for v in c)
        # grass hills bottom
        if y > h * 0.78:
            g = 0.6 + 0.4 * math.sin(x * 0.02)
            c = (int(76 * g + 180 * (1 - g)), int(175 * g + 220 * (1 - g)), int(80 * g + 120 * (1 - g)))
        return (*c, 255)

    write_png(ROOT / "assets/backgrounds/home_bg.png", w, h, fn)


def make_ui_assets():
    ui = ROOT / "assets/ui"
    ui.mkdir(parents=True, exist_ok=True)

    write_png(ui / "heart_full.png", 64, 64, lambda x, y, w, h: circle_rgba(x, y, w, h, (239, 71, 111)))
    write_png(ui / "heart_empty.png", 64, 64, lambda x, y, w, h: circle_rgba(x, y, w, h, (200, 200, 200)))
    write_png(ui / "star_full.png", 64, 64, lambda x, y, w, h: circle_rgba(x, y, w, h, (255, 215, 0)))
    write_png(ui / "star_empty.png", 64, 64, lambda x, y, w, h: circle_rgba(x, y, w, h, (180, 180, 180)))
    write_png(ui / "lock_icon.png", 48, 48, solid_rgba((100, 100, 100)))
    write_png(ui / "cross_overlay.png", 60, 60, lambda x, y, w, h: (255, 77, 77, 255) if abs(x - y) < 3 or abs(x + y - 59) < 3 else (0, 0, 0, 0))
    write_png(ui / "dot_filled.png", 28, 28, lambda x, y, w, h: circle_rgba(x, y, w, h, (255, 200, 0)))
    write_png(ui / "dot_empty.png", 28, 28, lambda x, y, w, h: circle_rgba(x, y, w, h, (255, 255, 255)))
    write_png(ui / "flag_en.png", 64, 48, solid_rgba((30, 80, 180)))
    write_png(ui / "flag_he.png", 64, 48, solid_rgba((0, 120, 60)))
    write_png(ui / "pause_btn.png", 64, 64, solid_rgba((255, 255, 255)))
    write_png(ui / "settings_icon.png", 64, 64, solid_rgba((80, 80, 80)))
    write_png(ui / "app_icon.png", 512, 512, lambda x, y, w, h: circle_rgba(x, y, w, h, (17, 138, 178)))

    make_home_bg()

    for i in range(1, 11):
        hue = 200 + i * 5
        write_png(ROOT / f"assets/backgrounds/bg_level_{i}.png", 720, 1280, solid_rgba((232, 244, 253)))


def write_wav(path: Path, duration=0.2, freq=440):
    path.parent.mkdir(parents=True, exist_ok=True)
    sr = 22050
    nframes = int(sr * duration)
    with wave.open(str(path), "w") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(sr)
        for i in range(nframes):
            import math
            val = int(12000 * math.sin(2 * math.pi * freq * i / sr))
            wf.writeframesraw(struct.pack("<h", val))


def write_kids_music(path: Path, duration=12.0, tempo=130):
    import math
    path.parent.mkdir(parents=True, exist_ok=True)
    sr = 22050
    nframes = int(sr * duration)
    # C major pentatonic — playful nursery-style loop
    melody = [523, 587, 659, 784, 880, 784, 659, 587, 523, 659, 784, 880, 988, 880, 784, 659]
    beat = 60.0 / tempo
    note_len = beat * 0.85
    samples = [0.0] * nframes
    t = 0.0
    mi = 0
    while t < duration:
        freq = melody[mi % len(melody)]
        start = int(t * sr)
        end = min(nframes, start + int(note_len * sr))
        for i in range(start, end):
            local = (i - start) / sr
            env = min(1.0, local * 8.0) * max(0.0, 1.0 - local / note_len)
            wave_val = math.sin(2 * math.pi * freq * local)
            wave_val += 0.35 * math.sin(2 * math.pi * freq * 2 * local)
            samples[i] += wave_val * env * 0.35
        t += beat
        mi += 1
    # gentle bass
    for i in range(nframes):
        t_sec = i / sr
        bass = 0.12 * math.sin(2 * math.pi * 131 * t_sec)
        samples[i] = samples[i] * 0.75 + bass
        val = int(max(-32000, min(32000, samples[i] * 28000)))
        samples[i] = val
    with wave.open(str(path), "w") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(sr)
        for i in range(nframes):
            wf.writeframesraw(struct.pack("<h", int(samples[i])))


def make_audio():
    sfx_names = [
        "correct", "wrong", "level_complete", "level_fail", "button_tap", "sprite_tap",
        "life_lost", "level_unlock",
    ]
    animals = ["benny", "fifi", "coco", "leo", "ellie", "felix", "ollie", "una"]
    states = ["happy", "sad", "count"]
    for name in sfx_names:
        write_wav(ROOT / f"assets/audio/sfx/{name}.wav", 0.3, 660 if "correct" in name else 220)
    for animal in animals:
        for state in states:
            if state == "count" and animal not in ("benny", "fifi", "coco"):
                continue
            write_wav(ROOT / f"assets/audio/sfx/animal_{animal}_{state}.wav", 0.25, 500)
    for lang in ("en", "he"):
        for key in ("correct", "wrong", "level_complete", "level_fail", "grow_up"):
            write_wav(ROOT / f"assets/audio/narration/{lang}/{key}.wav", 0.5, 480)
    write_kids_music(ROOT / "assets/audio/music/track_meadow.wav", 16.0, 128)
    write_kids_music(ROOT / "assets/audio/music/track_adventure.wav", 14.0, 148)
    write_kids_music(ROOT / "assets/audio/music/track_challenge.wav", 12.0, 168)


def write_sprite_frames_resources():
    lines = []
    for name, color in ANIMAL_COLORS.items():
        fw, fh, frames = make_mascot_sheet(name, color)
        res_path = ROOT / f"assets/animals/mascots/{name}_frames.tres"
        # SpriteFrames as text resource
        anims = ["idle", "happy", "sad", "celebrate", "hint", "intro", "counting"]
        if name == "coco":
            anims.append("grow_up")
        tex_path = f"res://assets/animals/mascots/{name}_spritesheet.png"
        content = "[gd_resource type=\"SpriteFrames\" format=3]\n\n[resource]\nanimations = [{\n"
        anim_entries = []
        for ai, anim in enumerate(anims):
            frame_indices = [ai % frames]
            frames_str = ", ".join(f'{{\"duration\": 1.0, \"texture\": SubResource(\"AtlasTexture_%s_%d\")}}' % (name, fi) for fi in frame_indices)
            anim_entries.append(f'"name": "{anim}", "speed": 5.0, "loop": {"true" if anim == "idle" else "false"}, "frames": [{frames_str}]')
        # Simpler: use AtlasTexture subresources
        subs = []
        for fi in range(frames):
            subs.append(f'''[sub_resource type="AtlasTexture" id="AtlasTexture_{name}_{fi}"]
atlas = ExtResource("1")
region = Rect2({fi * fw}, 0, {fw}, {fh})
''')
        # Write minimal sprite frames file referencing external texture
        tres = f'''[gd_resource type="SpriteFrames" load_steps=2 format=3]

[ext_resource type="Texture2D" path="{tex_path}" id="1"]

[resource]
animations = [{{
"frames": [{{"duration": 1.0, "texture": ExtResource("1")}}],
"loop": true,
"name": &"idle",
"speed": 5.0
}}, {{
"frames": [{{"duration": 1.0, "texture": ExtResource("1")}}],
"loop": false,
"name": &"happy",
"speed": 5.0
}}, {{
"frames": [{{"duration": 1.0, "texture": ExtResource("1")}}],
"loop": false,
"name": &"sad",
"speed": 5.0
}}, {{
"frames": [{{"duration": 1.0, "texture": ExtResource("1")}}],
"loop": true,
"name": &"celebrate",
"speed": 5.0
}}, {{
"frames": [{{"duration": 1.0, "texture": ExtResource("1")}}],
"loop": false,
"name": &"hint",
"speed": 5.0
}}, {{
"frames": [{{"duration": 1.0, "texture": ExtResource("1")}}],
"loop": false,
"name": &"intro",
"speed": 5.0
}}, {{
"frames": [{{"duration": 1.0, "texture": ExtResource("1")}}],
"loop": false,
"name": &"counting",
"speed": 5.0
}}]
'''
        if name == "coco":
            tres = tres.replace('"name": &"counting"', '"name": &"counting"\n}, {\n"frames": [{"duration": 1.0, "texture": ExtResource("1")}],\n"loop": false,\n"name": &"grow_up"')
        res_path.write_text(tres)


def main():
    for name, color in ANIMAL_COLORS.items():
        make_count_sprite(name, color)
    make_ui_assets()
    make_audio()
    write_sprite_frames_resources()
    print("Assets generated.")


if __name__ == "__main__":
    main()
