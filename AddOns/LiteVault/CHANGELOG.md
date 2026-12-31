# LiteVault Changelog

## Retail 12.1.7.4 / WoW Forever 1.60.1.3 (2026-12-30)

### Retail and WoW Forever

- Level-up emote: tells players near you, such as "Dragon reached level 14 in 32 min
  (LiteVault)". The game only allows this on a key press or a click in the world, so it
  goes out with your next one. "Enable Level-Up Emote" in Options, under Game, is on by
  default on WoW Forever and off on Retail.
- Level-up screenshot: takes a screenshot each time you level up, with the banner in it.
  Turn it off with "Enable Level-Up Screenshot" in Options, under Game.
- Level times: LiteVault now saves how long each level takes. Hover over the level on a
  character card (WoW Forever) or the portrait (Retail) to see the last ten and the
  average. Levels gained before this update are not included.
- The level-up Test button also shows you the emote, in your own chat only.
- Fixed: gold mailed between your own characters no longer counts as profit or as an
  expense. Only the postage does. Matching older mail is corrected too.

### WoW Forever

- A "!" beside the rested XP of your other characters shows when they are fully rested.

## Retail 12.1.7.3 / WoW Forever 1.60.1.2 (2026-12-28)

### Retail and WoW Forever

- Level-up banner: when your character levels up, a banner shows its portrait, name, new
  level and class artwork, how long the level took and your total time played. Gryphons
  stand beside it for the Alliance, wyverns for the Horde.
- Level-up voice: a voice of your character's race and gender congratulates you. The
  lines are the game's own.
- "Enable Level-Up Voice" in Options, under Game, turns both off. The Test button next to
  it shows the banner and plays the voice at any time.

## Retail 12.1.7.2 / WoW Forever 1.60.1.1 (2026-12-24)

LiteVault now also runs on WoW Forever. It is the same addon and the same download for
both games; each game keeps its own version number and its own saved characters.

### Retail

- Class artwork: each character card has a faint painting of its class on the right
  side, from Blizzard's talent window. Turn it off with "Enable Class Artwork" in
  Options, under Appearance.
- Race portraits: your other characters show a portrait for their race and gender
  instead of the class icon. A character LiteVault has no race for yet keeps the class
  icon until you log in to it. The character you are playing keeps its live portrait.
- Fixed: hovering over a faction card in the Factions tab now shows its tooltip.

### WoW Forever (new)

- Dashboard: a card for each character with level and XP progress, item level,
  professions, rested XP, gold and time played, with class artwork and race portraits.
  Rested XP for characters you are not playing is an estimate.
- Sort the cards by Gold, iLvl, Level or Last Active.
- The Actions button on each card holds Bags, Gear, Favorite, Ignore and Delete. In
  Manage, it holds Restore.
- Mail: an icon on the card of a character with mail.
- Calendar with holidays, daily profit and the planner.
- Profit: gold ledger, goals and top earners. The Total Gold tooltip also shows Alliance
  and Horde separately, because they cannot send each other gold.
- Raids: each character's saved bosses and when each raid resets.
- Instances: dungeon and raid history for every character, and the limit of 5 entries an
  hour for each dungeon.
- Factions: your reputations, and every character's standing with each faction.
- Legacy: challenges, rewards and the perks each character has chosen.
- Professions: skill and rank, and when crafting cooldowns are ready.
- Bags and Gear windows for every character, with a search box that finds an item in
  everyone's bags, bank and worn gear. Open a character's bank once to include it.
- Hearthstones: where each character's hearthstone goes and when it is ready.
- Update alert: a line in chat when someone in your guild or group has a newer
  LiteVault. Only the version number is shared.
- All nine languages LiteVault supports.

### Known limitations

- WoW Forever: a character appears after you log in to it once with LiteVault.

## 12.1.7.1 (2026-12-05)

Compatibility release for World of Warcraft Retail 12.1.7 (Echoes of the Worldcore).

### Compatibility

- Added interface 120107 (Retail 12.1.7) to the TOC.

### Modern style (the new look)

- LiteVault now always uses the Modern style. The old Classic look and its Options switch
  are gone; players who had picked Classic move to Modern.
- Modern replaces the beveled Blizzard borders on
  LiteVault's windows, panels, cards and buttons with thin flat edges, and turns the
  layered panel frames into a single subtle outline.
- Every border keeps its theme color, so edges stay as visible as in Classic.
- Glyph Hunter achievements list each glyph with its coordinates; click one to set a
  waypoint (TomTom if installed, otherwise the game's map pin).
- Leave No Treasure Unfound (Glory of the Midnight Delver): each Delve's Discoveries
  achievement lists its three Sturdy Chests with coordinates; click one to set a waypoint
  inside that Delve. If the game won't place a map pin there and TomTom isn't installed,
  LiteVault prints the coordinates in chat instead.
- Professions window: a dark header with the character name, a colored status (Live,
  Cached or Stale) and when it was last updated, a pill switcher for Overview / Weekly /
  Treasures and a small X. Each profession is a card: Overview shows Knowledge and
  Concentration as "640 / 1000" with a bar; Weekly lists each knowledge source with a
  "done / total" pill; Treasures lists every treasure with a Done / Not Started pill
  (click a unique treasure for a waypoint).
- Weekly treasures show the real item names (for Enchanting: Voidstorm Ashes, Lost
  Thalassian Vellum, Swirling Arcane Essence, Brimming Mana Shard) instead of the
  misleading "Catch-up Unlock" label some of them had. Every profession's treasures are
  named by the item they give, in your language, rather than by the hidden quest's title.
- The professions Overview has a Secondary Professions card with Cooking, Fishing and
  Archaeology: icon, the expansion the skill is from under the name (e.g. "Dragon Isles
  Fishing"), skill "150 / 300" and a bar. (They have no knowledge or treasures
  in Midnight, so they only appear on the Overview.)
- Its own darker color palette: a dark window with panels and cards one step lighter,
  and pills and calendar days back on the darker shade.
- Header: a darker bar inside the window with the LiteVault title at the left, the tabs
  inline after it (the open tab in white with a gold underline) and a small X to close.
- The four Sort buttons join into a single segmented control on a dark track, with the
  selected sort filled in. Manage moves to the right end of that row.
- The character list loses its box, so the cards sit directly on the window.
- Character cards are compact single panels (about a third shorter, so more fit on
  screen) with a class-colored stripe on the left:
  - portrait with play time and last-seen underneath
  - name, race and spec across the top, gold at the right
  - item level and M+ score as two labeled numbers, with the Great Vault pill beside
    them and the keystone line underneath
  - profession and upgrade-currency pills along the bottom, with Raids, Currency and
    Actions joined into one small outlined control at the right: three icon segments
    (line icons: a sword for Raids, coins for Currency and three dots for Actions) in gray that turn gold with a
    light fill on hover. Each still names itself in its tooltip and opens the same
    window or menu as before.
  Everything on the Classic card is still there. Text drops its heavy outline; the
  portrait loses its thick class-colored ring; gold shows as one clean number with
  silver and copper small underneath; the Great Vault shows as three small progress
  bars (Raid, Dungeons, World) and still opens the vault when clicked.
  Cards show the name in class color with the realm in gray beside it, one gray
  play-time line under the portrait, small uppercase labels (ITEM LEVEL, M+ SCORE,
  GREAT VAULT), and a bottom row of rounded pills for professions, upgrade currencies
  and the keystone.
- Pills everywhere (card rows, quest status) are rounded capsules.
- Manage becomes an outline-only "ghost" button that fills lightly on hover;
  the calendar's Planner, World Events and Filter become text links.
- Small details: gray version number in the header, "SORT BY" label, uppercase
  weekday and total labels, white weekly-quest title with a plain "0 / 4" count, and
  no choice arrows on the Folio nodes (clicking still opens the choices).
- The calendar gets a color legend for its event dots.
- Calendar: the month name sits on the panel between thin arrows, weekday names are
  small uppercase gray text, and days are flat cells with gray numbers and no edges
  (today and profit days keep their colored outline).
  - Events are named bars that run across the days they cover, with rounded ends only
    where an event really starts or ends (an event carried over from last month or
    into next month has a square end there). Bars break at the end of each week and
    continue on the next row.
  - Up to two events stack per day; a day with more shows "+N" in its corner.
  - Events that last the whole month show once as a strip above the weekdays, with
    their date range ("Dec 1 – Jan 26"), instead of on every day. Shorter events of
    the same type (such as the weekly Timewalking dungeon events during Turbulent
    Timeways) fold into that strip and are listed in the day details instead.
  - Events Blizzard repeats weekly under the same name are kept as separate events.
  - A one-day event is a color-only bar; its name is in that day's details line.
  - Clicking a day shows its net gold and events under the calendar, each event with
    its color square. Items flow onto new lines whole (up to three lines, then "+N").
  - Planner, World Events and Filter are text links along the bottom of the panel.
  - The right column (calendar, weekly quests, totals) runs from level with the Sort
    row down to level with the Omnium Folio strip, and the calendar keeps the same
    height every month, so nothing below it moves. In a 6-week month the day details
    get fewer lines, and if there are two month-long events, the second is listed
    in the day details instead of as a strip.
- Weekly quests: the title is at the left with the count on the right; rows lose their
  boxes and each status is a small tinted pill. Rows are 30px tall and run edge to edge
  across the panel with no divider lines between them, names flush left and pills
  flush right, and the box is exactly as tall as its rows.
- Totals show as three side-by-side numbers: Total Gold, Warband Bank and time played.
  Amounts under 1,000 gold show as whole gold with a "g" so they fit their column;
  larger ones use a short form with no "g" after it (902k, 1.25m).
- Omnium Folio nodes are round icons in a ring, gold when unlocked.
- Profit tab:
  - "Profit" and its description at the top, with WoW Tokens this month as a small
    rounded pill at the right.
  - Weekly, monthly and warband weekly profit as three flat cards: an uppercase label,
    whose profit it is, the net amount in green (gain) or red (loss), a small bar chart
    of each day's net gold (since the weekly reset, or this month), and links: Ledger
    on the character cards, History and Breakdown on the warband card. The cards
    themselves are no longer clickable; the links open the Ledger, History and
    Breakdown.
  - Warband goals with a wide rounded progress bar, "current / goal" gold, the percent
    and a rounded pill Edit or Set button that lightens on hover.
  - Top weekly and monthly earners as clean lists: rank, class stripe, name in class
    color with the realm in gray, the amount, and a bar showing each earner's share of
    the top earner's profit. Each list's header shows its total.
  - The earner lists now include every character that earned anything this week or
    month (even a single copper), best first, instead of the top five. Characters with
    no gain or a loss are left out. Long lists scroll with the mouse wheel, with a thin
    scroll bar at the right; an empty list says "No income recorded yet."
  - Warband Breakdown window:
    - Gained, Spent and Net as three tiles across the top, instead of the summary line.
    - Gained and Spent panels side by side, each with a donut chart: one solid arc per
      source sized by its share, with a small gap between sources and the total in the
      middle.
    - Under the donut, the sources as a ranked list: color dot, name, a share bar, the
      percent and the amount.
    - Hovering a source in the list, or its arc, makes the arc thicker, dims the others,
      highlights the row and shows that source's amount and percent in the middle.
    - When two sources in one chart share a color (Auction House and Black Market are
      both orange), the second gets a darker shade so their arcs stay apart.
- Factions tab:
  - "Factions" and its description at the top.
  - All nine factions as one list of flat rows on the left: a round emblem, the name,
    the renown level and progress numbers (in one left-aligned column, so the
    levels, numbers and Paragon bags line up on every row) and a progress bar in the faction's color with the numbers.
    Max renown is shown in gold; once a faction has Paragon, the bar fills with the
    Paragon progress the game reports ("Paragon 6,724 / 7,500"), in the faction's own
    color. Paragon factions show Blizzard's Paragon bag before the renown level;
    when the character you are on has a cache waiting, the bag gets Blizzard's
    green checkmark and a pulsing glow (fading in and out each second), as in the
    game's Reputation window. Clicking a faction selects it; the selected one is lighter with a gold
    stripe.
  - The selected faction's weekly quests on the right: its name with how many are
    done, then one row per quest with a status pill (Done, In Progress, Not Started,
    Locked) for this character, and under it the tracked characters who still need
    it (or that all of them are done). Silvermoon Court's Runestones warning is a soft
    red banner. Factions without weeklies say so.
  - Silvermoon Court shows a "Fortify the Runestones" row listing the four choices
    until this week's pick is turned in (it used to show nothing until then). As soon
    as one of the four Runestone quests is in the character's quest log or done this
    week, that quest is shown instead, with its real status.
  - Clicking Captain Tokka in the list opens his tracker in the same right-hand
    panel, so the faction list stays in view (there is no separate Captain Tokka
    switch). It matches the weeklies panel: "Captain Tokka" with how many artifacts
    are turned in, his reputation underneath, the one-time turn-in warning as a soft
    red banner, a TREASURES OF THE DAMNED progress bar in his color (green when all
    are done), and one flat row per artifact with a status pill: Done (turned in on
    your warband), In Progress (its quest is in this character's log) or Not Started.
    Hovering a row still shows the artifact's quest details.
- Achievements tab:
  - "Achievements" and its description at the top, with a Trackers / Meta
    Achievements switch at the right.
  - Each tracker is a flat card, two per row: the achievement's own icon in a round,
    tracker-colored ring (initials if the game has no icon),
    the name with how far along it is (or "Complete" in gold), the description, a
    progress bar with the count, and the mount reward where there is one (orange
    until earned, green once earned). Trackers not yet in the game are dimmed and
    say "Not available yet".
  - Clicking a card opens it: on the left, a link back, the tracker's name with how
    many of its achievements are complete, and its achievements as a list (each with
    a small progress bar; the selected one is lighter with a gold stripe). On the
    right, the selected achievement with its count and reward, then one row per
    criterion with a status pill (Done, In Progress, Not Started).
  - Progress is read from the game's achievement criteria. Where LiteVault has its
    own data for a criterion, the row also shows its reward with the item's icon
    (hover the icon for the item tooltip), or the count for counted criteria.
    Hovering the row shows LiteVault's notes, steps and rewards, and
    clicking sets the waypoint. A criterion that is an achievement itself opens as
    the next level, with a link back.
  - Midnight, the Highest Peaks lists LiteVault's five telescopes per zone with
    their coordinates (click for a waypoint; hover for the renown needed). Each
    telescope has a status pill. If the game lists each telescope, its own progress is
    used. If the game only counts them, LiteVault saves which telescope you are standing
    at when the count goes up (per character). A telescope it has not seen you use shows
    "Unknown" while the count says more are used, otherwise "Not Started". The panel shows LiteVault's rewards for the Highest
    Peaks, Rares, Ever-Painting and The Party Must Go On achievements.
- Options tab: the title with a gray subtitle, and the options in flat cards in two
  columns: Language and Game on the left, Appearance and Features on the right. Each
  option is a row with its description and an on/off switch; the whole row toggles it.
  Every language is a pill, the current one gold, instead of the dropdown.
- Changing the language no longer moves the header tabs back to their old positions.
- Uses WoW's own fonts and textures, plus three small line icons (sword, coins and
  three dots) for the character card's action control, which add only a few KB to the
  download.

### Dashboard

- The Omnium Folio panel moved to the full-width strip under the character list, so all
  of its nodes fit, including the two added in 12.1.7. Node spacing tightens when needed.
  In Modern the strip is exactly as wide as the character cards above it.
- Total Gold, Warband Bank and Total Time moved to the right column under the weekly
  quests box, as three rows. Clicking Total Time still cycles its format.

### Calendar

- The Turbulent Timeways event (December 1 to January 26) is now shown and filtered as a
  Timewalking event. Its calendar title does not contain the word "Timewalking", so
  LiteVault previously showed no Timewalking marker for it.

### Delves and Labyrinths (new tabs)

- The Instances window has two new tabs next to Mythic+:
  - Delves: your Restored Coffer Keys and shards, with shards earned this week out of
    the weekly cap; your Great Vault World row (unlocked slots show their tier, locked
    ones their progress, and how many more runs open the next slot); today's bountiful
    Delves; recent Delves with character, tier and time; and every character's World
    vault progress and keys, best first.
  - Labyrinths: the run in progress (current chamber or "Choose Your Path", tier and
    chambers cleared), the best run (most chambers, then highest tier), this week's
    runs and chambers, recent runs with the chambers you cleared, and each character's
    best run.
- Modern Instances and Mythic+ tabs:
  - Every tab has a title and a gray subtitle, with flat cards and small gray
    uppercase labels.
  - Instances: Current Run, Instance Cap and Performance as three cards in a row. The
    cap shows ten slot pills, gold for each run this hour and red when the cap is
    reached. Recent Runs is a ranked list (number, class-colored character, instance,
    time and gold in their own columns, with dividers), beside Legacy Raids.
  - Mythic+: the summary, Season Bests and history are stacked flat cards. The score
    sits in a rounded badge, the history filters and the Plan Rating and planner
    buttons are pills (the active filter in gold), and the rows have dividers
    instead of stripes.
- In Modern style the Instances window uses one pill-shaped switcher for Instances,
  Mythic+, Delves and Labyrinths (the open tab in gold) and a darker window shade. The
  Delves and Labyrinths tabs show a title and subtitle, with flat cards, small gray
  uppercase labels, gold tier badges and vault pills.
- Delve and Labyrinth runs are now recorded. A Delve is saved when you complete it; a
  Labyrinth is saved when you leave or end it with at least one chamber cleared. A
  chamber counts when the Labyrinth returns to "Choose Your Path". The tier comes from
  the Delve header, and run history starts with this version.
- Bountiful Delves are read from the Quel'Thalas map whenever map data updates, and the
  list is shown until the next daily reset.

### Translations

- Chinese, Korean and Russian text no longer shows as boxes when LiteVault's language is set
  to one the game client isn't in. Text whose size or outline LiteVault changes (most of the
  Modern style) now uses that language's game font.
- Russian: the "·" between race and spec (and in the calendar, Delves and renown lines)
  showed as a box, because the game's Cyrillic font has no such dot. Russian now uses a dash.
- Switching LiteVault's language no longer leaves the gold totals labels and the calendar
  event dates as boxes until the next reload.
- Translated leftover English: faction weeklies, mount labels, collected/uncollected, crests,
  runestone, WoW Token labels and "Current" in every language; and, in Chinese, Korean and
  Russian, profession names, Warband Bank, Back, Details and the /played messages.
  Achievement, quest, currency and zone names stay as the game names them.

### Fixes

- Turning on "Disable Time Played" no longer raises a Lua error ("Dialog RELOAD_UI does
  not exist"). LiteVault now uses its own reload prompt, and only asks for a reload when a
  chat window still shows /played messages.
- Labyrinths: clearing a chamber no longer ends the run ("Not in a Labyrinth" while still
  inside). Each chamber counts once, and the run is saved when you leave. The run you are
  in already counts in This Week, Best Run and Recent Runs.
- Currencies window: large amounts (Voidlight Marl in the millions) were cut off as "1572...".
  Amounts now use the same short form as gold on the dashboard: in full under 1,000, then
  "8k", "30.8k", "157k", "1.57m" (hover for the exact amount).
- The Unbinding of Kith'ix runs saved before LiteVault supported it were filed as legacy
  raids. They are now listed as current-season runs and no longer count in legacy raid gold.
- Delves: completed Delves were never saved, because the game does not report a Delve as
  complete the way LiteVault expected. A Delve now counts as completed once its last
  stage's objectives are done. The Delve you are in shows first in Recent Delves as
  "In Progress"; one you leave partway is still not saved.

### Debug

- New `/lvdelvedebug` command: a read-only dump of what the game reports about Delves
  and Labyrinths (Delve/Lair state, scenario steps, scenario widgets, Restored Coffer Keys and shards,
  the Great Vault World row, and Delve entrances in the current zone). It prints to
  chat and keeps the last five dumps in SavedVariables after a /reload.

### Smaller download

- The release is about 60% smaller (1.7 MB to 0.7 MB zipped).
- The addon icon and the achievement "Meta" frame image were resized to the size they are
  shown at. They look the same in game.
- Removed code that never ran: an old full-page Omnium Folio view that was no longer
  reachable, 20 unused functions and several unused data tables.
- Removed 127 unused text entries from all nine languages.
- The M+ planner research command (`/lvmplusplannerdebug`) is no longer part of the
  release.

### Known limitations

- Turbulent Timeways is recognized on English clients only. On other client languages it
  is marked only if its title contains that language's word for Timewalking.
- Modern Achievements shows each achievement's criteria as the game reports them.
  LiteVault adds its own extras: Dust 'Em Off lists its moth groups with a count per
  group, and clicking a moth sets a waypoint; rares show up to three reward icons and
  the achievement's shared loot; clicking a multi-step treasure opens its steps, and
  clicking a step sets a waypoint. LiteVault's rewards, notes and
  waypoints are matched to criteria by English name, so on other client languages
  the rows show the game's progress without them.

## 12.1.5.1 (2026-10-24)

Compatibility release for World of Warcraft Retail 12.1.5, with The Unbinding of Kith'ix
raid tracking, a reworked character card menu and per-character mail status.

### New raid: The Unbinding of Kith'ix

- Added The Unbinding of Kith'ix (one boss, Kith'ix) to Season 2 raid tracking: the raid
  window tab, Character / This Week / Warband rows, the roster raid badge, saved-lockout
  import, `/lvraidresync`, and the weekly reset.
- Raid Finder, Normal, Heroic and Mythic are tracked. Kith'ix Mythic uses Blizzard's
  flexible 15-25 player Mythic difficulty, which LiteVault now recognizes.
- Story Mode is not tracked: Blizzard's data gives it no saved lockout.
- Kills are matched by Blizzard's instance and encounter IDs, so they are recorded on every
  client language. The raid and boss names are shown in all nine supported languages.

### Compatibility

- Added interface 120105 (Retail 12.1.5) to the TOC.
- Replaced removed global item and money APIs with their current equivalents:
  `C_Item.GetItemCount`, `C_Item.GetItemInfo`, `C_Item.GetItemInfoInstant`,
  `C_Item.GetItemQualityColor`, `C_Item.GetDetailedItemLevelInfo`,
  `C_Item.GetItemIconByID` and `C_CurrencyInfo.GetCoinTextureString`.
- The character card right-click menu now uses the Retail `MenuUtil` context menu. The
  previous `EasyMenu` call was removed from Retail and raised an error.
- Closing the mailbox is now detected through Retail's mailbox interaction events as
  well as the older `MAIL_CLOSED` event, so the character data refresh and currency
  rescan after a mailbox visit run reliably, once per visit.
- The gold tracker no longer adds a second auction sale entry when the mailbox closes.
  Auction mail income is recorded once, when the gold arrives.
- Fixed a Lua error when the character overlay option was toggled after a gear-slot
  flyout had been opened in the same session.

### Weekly reset and Great Vault

- Character class and region are recorded before weekly reset processing runs.
- Weekly reset and the Great Vault snapshot now run before other character data is
  collected, so a later failure cannot leave weekly timestamps stale.
- The character that triggers a weekly reset always has its reset timestamp advanced.
- Character refreshes run through WoW's error handler, so a failure reports a full
  stack trace instead of silently stopping the refresh.

### Raid tracking

- The Voidspire, The Dreamrift, March on Quel'Danas, The Venomous Abyss and
  The Tidebound Grotto are now identified by their Blizzard instance IDs, so lockouts
  and kills are recognized on every client language. Name matching remains as a
  fallback.
- Removed an incorrect Sporefall identifier (a zone ID, not an instance ID). Sporefall
  continues to use name matching.
- The Tidebound Grotto now tracks Mythic and World kills. Blizzard runs it on flexible
  Mythic and World difficulties, which LiteVault previously did not display.
- Venomous Abyss saved lockouts are now matched to bosses by name in all nine supported
  languages instead of by list position. Blizzard's lockout list is not in boss order, and
  in Raid Finder it counts every encounter in the raid, so position could mark the wrong boss.
- Venomous Abyss and Tidebound Grotto kills are matched by Blizzard's encounter IDs, and
  their boss names are shown in all nine supported languages.

### Character management

- All character management is now in the character card's right-click menu:
  Favorite / Unfavorite, Ignore / Restore, Delete (still asks for confirmation) and Cancel.
- The Actions menu keeps Bags and Gear only, and its button is hidden when neither is
  available (for example in Manage mode).
- Favorite characters show a gold star next to their name.
- Race and specialization now appear on their own line under the character name and realm,
  so long names no longer push them off the card.
- Character cards show Blizzard's mail envelope (the minimap new-mail icon) in front of
  the gold amount when a character has mail: new mail reported by the game, or items left
  in the mailbox at the last visit. Hover for the inbox count and when it was last
  checked. Other characters show their last known status, which updates the next time
  they log in.

### Cleanup

- Removed unused internal functions from Achievements, Currency, Raid Lockouts,
  Profit, the main UI and the gold tracker.
- The temporary fishing diagnostic (`/lvfishdebug`) and its "Fishing diagnostic"
  keybinding are no longer part of the release.

### Packaging

- Release archives now use forward-slash paths, so they extract correctly on macOS,
  Linux and in addon managers, not only in Windows Explorer.
- Release packaging now excludes the `dist` folder, the fishing diagnostic and an
  unused image.

### Known limitations

- Labyrinth (Kindo'jan) progress is not tracked.
- Venomous Abyss kills recorded from a saved lockout before this version used list
  position and may show on the wrong boss; they are not rewritten automatically.
