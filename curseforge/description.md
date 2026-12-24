# Free Nameplates — CurseForge

## Fields

- **Project name:** Free Nameplates
- **Summary:** Clean nameplates: class or reaction colours, threat colours in a group, name, level, health percent, cast bar, raid icon and a clear target.
- **Main category:** Combat
- **Extra categories:** Unit Frames
- **Logo:** `images/FreeNameplates-logo-1024.png` (the 400 px version is there if needed)

## Gallery (title — description)

1. `images/fnp_1.png` — **Free Nameplates** — Nameplates you can read at a glance, in the Free suite's look.
2. `images/fnp_2.png` — **Threat at a glance** — In a group the bars tell you who the mob is after, whether you tank or not.
3. `images/fnp_3.png` — **See the cast, stop the cast** — Spell icon and name under the bar; grey when it cannot be interrupted.

The slides have dashed frames waiting for screenshots: see `curseforge/shots/README.md`, then run `python3 curseforge/build_gallery.py` from the repo root.

---

## Description (paste into the Markdown editor)

# Free Nameplates

Nameplates you can read at a glance, in the Free suite's look.

- Health in class colour (players) or reaction colour (NPCs, grey when tapped by others), name, level by difficulty, health percent, raid icon.
- **Cast bar** with icon, spell name and time left; grey when it cannot be interrupted, gone the moment the cast ends or is interrupted.
- **Your target**: orange border, a bit bigger; other plates fade a little.
- **Your debuffs** on the plates, above the name or under the bars, with their time left.
- **Threat colours** in a group, for damage dealers and healers as well as for tanks.
- **Enemy player alert** (off by default): a sound, a message on screen or both when an enemy player's nameplate appears.
- Friendly players keep the game's name-only plates unless you want ours.

Size, target scale, opacity and each element are yours to set. The game's own nameplate settings (distance, overlap) are in Free Hub's setup wizard.

Part of the **Free suite**: options open in Free Hub when it is installed.
