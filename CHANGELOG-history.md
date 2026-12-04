# Free Nameplates — changelog

Newest first. Each release's notes come from `CHANGELOG.md` at the time it was published.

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
