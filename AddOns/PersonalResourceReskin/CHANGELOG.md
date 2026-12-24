# Personal Resource Display Reskin - Changelog

## [1.0.5] - 2026-12-22
### Added
- **Guardian Ironfur Tracker is now a tab in `/prr`** instead of a page of its own in the game's options. Also new there: *Hide When Mounted* and *Lock Bar*. The warlock *Soul Shard Bar* no longer has a second page either.
- **Brewmaster Stagger Bar page in `/prr`.** Its settings could only be changed in Edit Mode; now they are in both places, with an on / off switch, *Show Stagger Number* and X / Y position.
- **Absorb Bar page in `/prr`** (texture, colour, opacity, position). It was only in a window behind `/absorbbarconfig`.
- **Main page:** *Show Health Bar* and *Show Power Bar* (were only chat commands), *Class Resource X / Y Offset*, a font size for the health text, *Percent + Absorbs* and *Current + Absorbs* for the health text, *Percent* and *Current / Max (Percent)* for the power text.
- **Anchor to the Personal Resource Display** (health or power bar, above or below, distance) for the Guardian Ironfur bar and the Aldrachi Reaver icons, the only two that did not have it.
- **The same settings for every class bar:** *Hide When Mounted* for the Death Knight, Mage and Rogue bars; *X / Y Position* for the Death Knight, Mage, Evoker and Windwalker bars; an on / off switch for the Soul Shard Bar and the Reaver icons; *Number of Souls*, *Number of Orbs*; *Segment Texture* for the Warrior tracker.

### Fixed
- **Dragged bars jumped to another spot after a /reload** (all class bars). Their position is now saved the way it is read back.
- **Aldrachi Reaver icons:** the saved position and lock were forgotten after every /reload.
- **Windwalker bar:** using a colour picker gave an error, and *Vertical Offset* did nothing (replaced by X / Y Position).
- **Holy Power bar:** *Hide when Mounted* only worked at the moment you ticked it.
- **Death Knight rune bar:** anchoring to the power bar put it in the middle of the screen.
- **Ironfur Tracker:** the *Segment Texture* box was empty.
- **"[Soul Shard Bar] Options registered!" in chat at every login** is gone.
- **"[PPT DEBUG]" lines in chat at every login and /reload are gone.** They were leftover test messages from the power text, and "SV NOT LOADED" was a false alarm: they looked before the game had loaded your settings.
- **Vengeance souls bar on the 12.2 PTR fills again in combat.** The newest build only left a number on it. The game now fills the bar itself from your Soul Fragments buff, in your texture and colours. `/prrsouls` says how it is drawn.
- **Brewmaster orb bar gave errors in combat on the 12.2 PTR.** The orb count is hidden there and the bar refuses it; the number of orbs is now shown on the bar instead.
- **Unticking "Enable Souls Tracker" didn't hide the Vengeance souls bar.** It now stays hidden until you tick it again.

## [1.0.4] - 2026-12-17
### Fixed
- **Death Knight rune bar error spam** (`CustomDeathKnightRuneBar.lua:327: attempt to perform arithmetic on local 'start' (a nil value)`). Sometimes the game has no rune cooldown to give (around a spec change, a vehicle or a loading screen); the rune bar now skips that moment instead of erroring. It also stopped re-setting the timer font every frame (only when the bar is resized), which saves a little CPU.

## [1.0.2] - 2026-12-10
### Fixed
- **Lua error when opening the options** (`PersonalResourceReskin.lua:2019: attempt to index local 'v' (a number value)`), patch 12.1.7. Another addon (e.g. Masque, BlizzMove ...) had registered a bar texture by its file number instead of a file path, and the texture lists couldn't handle that. All texture lists (Mana Cost Prediction bar, bar textures, Warrior tracker, Vengeance souls tracker) now accept both.
### Changed
- Lists patch 12.1.7 (120107) and the 12.2 PTR (120200) in its TOC, so it isn't marked "out of date".

## [1.0.1] - 2026-11-03
### Fixed
- **Devourer Demon Hunter souls count text went back to the middle of the screen after every reload.** Its position was never saved, and when the souls bar wasn't made yet at login it fell back to the screen centre.
  - Where you drag it is now saved, measured from the souls bar (or from the screen when not attached), and put back after a reload.
  - It looks for the souls bar again for a few seconds after login / reload / spec change, and every time the bar shows.
### Added
- Devour Text options: **Attach to the souls bar** (on: moves with the bar; off: stays where you put it on the screen), **Left / right** and **Up / down** sliders, **Reset position**.
