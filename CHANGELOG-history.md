# Free Nameplates — changelog

Newest first. Each release's notes come from `CHANGELOG.md` at the time it was published.

## Free Nameplates 0.5.7

- **New icon**: the whole Free suite has new icons, one object per addon in the same colours, easier to tell apart in the AddOns list and in Free Hub.

## Free Nameplates 0.5.6

- **Level colour**: the level on a plate now has the same colour as in the game (grey, green, yellow, orange, red). Mobs that should be green were shown in grey.

## Free Nameplates 0.5.5

- **Free UI layout**: keeps the font you already use.
- **Drop-down lists in Free Hub**: clicking a line of an open list works again.

## Free Nameplates 0.5.4

- **Debuff icons in combat**: the addon no longer tries to resize icons the game has locked, which raised thousands of hidden errors. An icon is only restyled when one of its settings changes; a change made while the game locks them is applied when it unlocks them.

## Free Nameplates 0.5.3

- **Narrower options**: rows, tabs and the side list are tighter, so the options fit in a much smaller Free Hub window.

## Free Nameplates 0.5.2

- **Raid icon**: the raid marker (star, skull...) of a unit now shows on its nameplate. The game hides the marker's number from addons, and the plate took that for "no marker".

## Free Nameplates 0.5.1

- **Spell icon on the cast bar**: it had no width and did not show. It is now a square left of the plate, as high as the health and cast bars together (Cast bar › Spell icon turns it off).
- **Raid icon**: when it sits left of the bar, it moves aside for the spell icon while a cast shows.

## Free Nameplates 0.5.0

- **Free UI look**: the preset uses Arial Narrow, a font of the game, instead of one shipped with Free Unit Frames. Saved settings keep their font.
- **Enemy player alert** (off by default, in Threat and alerts): a short sound and/or a message on screen when an enemy player's nameplate appears, once per player per minute.
- **Aura icons no longer take the mouse**: a debuff icon on a plate no longer swallows the click meant for its target.
- **Target look settles a frame later**: the target size and border are checked once more on the next frame after a target change.

## Free Nameplates 0.4.0

- **Game plates restored**: a plate kept when it was added is restored properly, and the threat colour is only reapplied when it changes.

## Free Nameplates 0.3.2

- **Profiles under your full name**: names have a space on this server and the game gave the first name only, so two characters with the same first name (Decard Exe, Decard Cainn) shared their profile. Each character is now known by its full name and takes over the profile it had (its own copy when it was its old personal profile).
- **Windows in combat**: the options window closes when a fight starts and opens again when it ends (open in a fight, it could not be closed and Escape only emptied it).
- Shared library LibFreeLayout 3 (one switch for every Free addon's move mode).

## Free Nameplates 0.3.1

- Fix: a white bar on some plates, with the game's own plate showing in front of or behind it. When the game locked one of its debuff buttons, the plate stopped half-built; it is now always recorded, the game's plate hidden, then styled and painted.
- Plates now sit just above the game's plate in its own layer.

## Free Nameplates 0.3.0

- **Options window**: a side list of short pages (Plates, Texts, Parts, Profiles) above the live preview; one column, every control aligned, colour swatches in the same column.
- Profiles: a character whose realm the game never gives (seen on this server) keeps its own profile; the Free UI layout could land on a profile shared by such characters.
- **Free UI look**: a ready-made look (Profiles tab, or `/fnp preset freeui`), also used by the Free UI addon on a profile of its own.
- Fix: "FontString:SetText(): Font not set" when the debuff icons were first made.
- **Live preview** in the options: four sample plates (your target casting, a mob in execute range, an enemy player, a mob with threat colours) show every change at once.
- **Your debuffs** on the plates (or all debuffs): above the name or under the bars, size, how many, time left. Filled by the game's Aura Containers.
- **Look**: bar texture, font and outline (SharedMedia too), border size, background opacity, target glow, highlight under the mouse.
- **Texts**: name above or inside the bar, size, length, players in class colour; level right of the bar or before the name, "+" on elites; health as percent, value, both or none, with its place and size; raid icon place and size.
- **Cast bar**: icon, spell name and time left can each be turned off; gap under the health bar; colours for interruptible and locked casts.
- **Colours** tab: hostile, neutral, friendly, tapped, important mobs, execute range, with a reset button.
- The options are split into tabs (General, Look, Texts, Cast bar, Debuffs, Colours, Profiles).

## Free Nameplates 0.2.0

- **Execute range**: under 20% health (your choice, 0 = off) the bar turns yellow, when the game gives the value.
- **Important mobs**: write their names (comma separated) and their plates turn purple, whatever the threat: healers, casters to interrupt, the mob to kill first.

## Free Nameplates 0.1.0

First version.

- Clean nameplates in the Free suite's look: health in class colour (players) or reaction colour (NPCs, grey when tapped by others), name above, level coloured by difficulty, health percent, raid icon.
- **Cast bar** under the health bar with the spell's icon and name; grey when it cannot be interrupted.
- **Your target** stands out: orange border, a bit bigger; the other plates fade a little.
- **Threat colours** in a group: as damage or heals, orange when you are about to pull and red when it attacks you; as a tank, green while you hold it, orange when it slips, red when lost. Role from the group finder, or chosen.
- Friendly players keep the game's name-only plates unless you want ours.
- Size, target scale, opacity and every element can be set. Options in Free Hub (or `/fnp`), per-character profiles.

## Free Nameplates 0.3.1

- Fix: a white bar on some plates, with the game's own plate showing in front of or behind it. When the game locked one of its debuff buttons, the plate stopped half-built; it is now always recorded, the game's plate hidden, then styled and painted.
- Plates now sit just above the game's plate in its own layer.

## Free Nameplates 0.3.0

- **Options window**: a side list of short pages (Plates, Texts, Parts, Profiles) above the live preview; one column, every control aligned, colour swatches in the same column.
- Profiles: a character whose realm the game never gives (seen on this server) keeps its own profile; the Free UI layout could land on a profile shared by such characters.
- **Free UI look**: a ready-made look (Profiles tab, or `/fnp preset freeui`), also used by the Free UI addon on a profile of its own.
- Fix: "FontString:SetText(): Font not set" when the debuff icons were first made.
- **Live preview** in the options: four sample plates (your target casting, a mob in execute range, an enemy player, a mob with threat colours) show every change at once.
- **Your debuffs** on the plates (or all debuffs): above the name or under the bars, size, how many, time left. Filled by the game's Aura Containers.
- **Look**: bar texture, font and outline (SharedMedia too), border size, background opacity, target glow, highlight under the mouse.
- **Texts**: name above or inside the bar, size, length, players in class colour; level right of the bar or before the name, "+" on elites; health as percent, value, both or none, with its place and size; raid icon place and size.
- **Cast bar**: icon, spell name and time left can each be turned off; gap under the health bar; colours for interruptible and locked casts.
- **Colours** tab: hostile, neutral, friendly, tapped, important mobs, execute range, with a reset button.
- The options are split into tabs (General, Look, Texts, Cast bar, Debuffs, Colours, Profiles).
