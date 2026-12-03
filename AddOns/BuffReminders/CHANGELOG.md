# BuffReminders

## [v7.2.0](https://github.com/zerbiniandrea/BuffReminders/tree/v7.2.0) (2026-12-02)
[Full Changelog](https://github.com/zerbiniandrea/BuffReminders/compare/v7.1.6...v7.2.0) [Previous Releases](https://github.com/zerbiniandrea/BuffReminders/releases)

### New Features ✨

- **Appearance:** show a chain icon on the width and height link toggle
- **Expiration:** count an expiring buff's last minute in seconds
- **WoW Forever:**
  - **Tracking:** make smart mode the default and count only allies in range of your buffs

### Bug Fixes 🐛

- **Click-to-cast:** update the target name in the tooltip after each cast while you keep hovering
- **Consumables:**
  - Detect the end of a meal after a full aura update
  - Show the icon of the expiring weapon oil or stone when none is left in your bags
- **Custom-buffs:**
  - Respect a disabled bar glow mode in combat
  - Hide bar glow reminders for spells you do not know
  - Ignore every equipped copy for the in-bags item check
  - Update the item cooldown condition when the cooldown ends
  - Release removed custom and loadout icons from Masque and glows
  - Keep custom buffs without a click action unclickable while click-to-cast is off
- **Glow:** make a low healthstone count follow the expiring glow toggle
- **Layout:** rename the mover of a detached icon when its buff is renamed
- **Profiles:** show the custom buffs and loadout rules of a new profile at once
- **Retail:**
  - **Loadouts:** keep a detached loadout icon detached after an edit
- **WoW Forever:**
  - **Blessings:** keep the click pick on your own expiring blessing in raids
  - **Buffs:** react at once to member scrolls and camp buffs
  - **Click-to-cast:**
    - Cast group buffs on members out of range when one of their group is in range
    - Follow members who move in or out of range in the click target and its tooltip
  - **Soulstone:** keep the Soulstone item hidden while Soulstone shows

### Performance ⚡️

- **Appearance:** apply style, glow and layout changes without rechecking every buff
- **Custom-buffs:** keep item icons cached across bag updates
- **Druid:** cache the shapeshift form for the travel form check

### Other Changes 🔧

- 63 internal changes (code cleanup, build and docs). The full changelog lists each one.

