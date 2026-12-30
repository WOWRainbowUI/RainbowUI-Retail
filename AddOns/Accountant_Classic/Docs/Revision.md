# Accountant Classic Revision History

## Known Issues

- Some incomes were categorized into Unknown instead of corresponding group.

## Revision History

### v2.34.00 (Dec. 30, 2026)

- New feature: Analysis window, browse earlier periods
  - Arrows next to the dates move the 7, 30, 90 or 365 day period back and forth by its own length, e.g. from 12/23 - 12/29 to 12/16 - 12/22. Every page follows. Click the dates to return to the latest period
  - Click a week or month bar on the Overview to see it day by day (a year bar is shown week by week first). The arrows then move by week, month or year, and the Back button returns to the longer period
  - Changing the number of days keeps the last day of the shown period
- Enhancement
  - Analysis window: the balance is now compared with the "Opening balance" of the period instead of "N days ago", and an earlier period shows the date of its closing balance
  - New strings translated in all supported languages

### v2.33.01 (Dec. 19, 2026)

- Enhancement
  - Analysis window: amounts now use thousand separators, following the main window's "group digits" option (on by default)
  - Analysis window: chart axis labels are slightly smaller and have more room, so large balances such as 200,000g fit
  - Analysis window: the balance and the balance it is compared with are shown on two lines, so large amounts no longer run out of space
  - Analysis window: period buttons are as wide as their captions, so long translations such as German "365 Tage" and "Gesamtzeit" no longer run into each other
  - Listed Italian among the supported languages in the TOC, Readme and CurseForge description

### v2.33.00 (Dec. 18, 2026)

- New feature: Session recovery (PR #42, by kamusis)
  - This Session totals and their zone breakdown are kept across UI reloads by default
  - In Session Recovery settings, optionally ask whether to keep the previous session when logging back in within a configurable window of 15 to 120 minutes (default 60), or disable recovery
  - Session recovery strings translated in all supported languages
- Enhancement
  - Translated the analysis window, zone breakdown and currency tracker display labels into all supported languages
  - Completed missing translations across all supported languages, including currency sources, commands and diagnostic messages
  - Restored missing character and period names in Mexican Spanish and Korean messages
- Bug fixes (PR #41, by kamusis)
  - Fixed loot money being double-counted or desynchronizing the balance when money and chat events arrive in a different order
  - Restored the Bank category on WoW Forever
  - Taxi Fares no longer remains active after a fare is recorded, preventing later transactions from being misclassified

### v2.32.00 (Dec. 15, 2026)

- New feature: Analysis window
  - Reports built from the history ledger (Accountant_ClassicHistory). Open it with the new button in the title bar of the main window, left of the close button, or with "/accountant analysis". The button is hidden while the Currency window is shown
  - Header: total incomings, outgoings and net profit / loss of the period, and the closing balance compared with the start of the period. A dropdown picks all characters or one character, removed characters included
  - Period buttons: the last 7, 30, 90 or 365 days, or all time since tracking began. Every page follows the chosen period
  - Overview: income and expense as bars and the closing balance as a curve. Up to 92 days there is one bar per day; longer periods are grouped into weeks (following the "Start of Week" option), months or years. Hover a bar for its amounts and balance; days without a record carry the last known balance
  - Categories: income and expense of each category, ranked, with the share, the number of records, the average and the largest amount in the tooltip. Warband bank transfers are listed apart and not counted as income or expense
  - Zones: income and expense of each zone, ranked, with the main categories and sub-zones of a zone in its tooltip. Money without a location (found at login, or recorded before locations were saved) is shown below the lists
  - Hours: income and expense by hour of the day, and the online time by hour with the AFK part; the tooltip also shows the income per online hour
  - New strings translated in English, Simplified Chinese and Traditional Chinese
- Enhancement
  - Wider window art: the main window, the Currency window and the analysis window are now 768 pixels wide. The extra width goes to the source and currency name columns
  - The horizontal row lines are now drawn by each window instead of being part of the background image, like the vertical column lines
  - Replaced the deprecated GetCoinTextureString with C_CurrencyInfo.GetCoinTextureString, falling back to the old global on clients without it
  - Fine-tuned the size and position of the close button
- Development
  - History: new GetBalanceSeries, GetHourlyTotals and GetFirstDay for the reports

### v2.31.01 (Dec. 02, 2026)

- Fix:
  - Corrected the path for LibCurrencyInfo include in the XML file.

### v2.31.00 (Dec. 02, 2026)

- New feature: Currency Tracker (by kamusis)
  - Tracks the income and outgoing of every currency, like Accountant Classic does for gold, with the source of each change (quest reward, vendor, loot, world quest, crafting order, ...) and for each period: This Session, Today, Prv. Day, This Week, Prv. Week, This Month, Prv. Month, This Year, Prv. Year and Total
  - Currency window: open it with the new "Currency" button in the main window, "/ct" or "/accountant currency". Pick the server, the character, the period tab and one or all currencies; hover a row for the currency details
  - Chat commands under "/ct": "/ct show <period> [id]", "/ct show-all <period>", "/ct status", discovering and tracking more currencies ("/ct discover ..."), and repair commands to reset a currency or to correct the totals against the live balance ("/ct repair ...", "/ct reset <id>"). "/ct help" lists them all
  - The live balance seen on the first login is saved as a baseline ("Baseline (Initial Balance)"), so the Total matches the game from the start
  - Near-cap warning: a short message at the top of the screen when a currency reaches 90% of its total cap; configurable with "/ct set-paras near-cap-warning"
  - Currency names and details come from LibCurrencyInfo; currencies found in game are kept account-wide in the new saved variable Accountant_Classic_CurrencyDB
  - Periods roll over together with the gold data and follow the same "Start of Week" option
  - New strings translated in English, Simplified Chinese and Traditional Chinese
- WoW Forever
  - Currency data is saved under the same "<ruleset> (<region>)" realm key and full character name ("First-Surname") as the gold data, and is merged together with it when the older realm keys are migrated (PR #28)
  - Currency records saved under the first name only (e.g. "Aru" instead of "Aru-Karu") by test builds are moved to the full character name
- ToC update to support WoW 12.1.7

### v2.30.08 (Nov. 30, 2026)
- Enhancement: Tweaking the Close button's position for mainline and forever game client
- Change: WoW Forever characters are now saved under their ruleset and region: "<ruleset> (<region>)", e.g. "PvE (US)", "RP-PvP (EU)" or "PvE (Asia)". The ruleset is named like AceDB-3.0 does on Forever: "PvE", "PvP", "RP", "RP-PvP" or "Hardcore"
  - Forever has no realm list and character names are unique per region, so the realm name is no longer needed. This also ends the different realm names on different computers (e.g. "CAMWOW TW4 Realm 1 PvE" on one PC, "Forever KR PvE" on a Mac) for the same character
  - The region stays in the key so that characters of the same name from two regions never share a record. Battle.net Asia is saved as "Asia", since KR and TW share one region and TW clients also report "KR"
  - On login, the records saved under the older keys ("CAMWOW TW4 Realm 1 PvE", "Forever KR PvE", "Forever US RP", or the empty realm of v2.30.03) are merged into the new keys, together with the zone breakdown, the history ledger and the remembered character selection. Characters whose ruleset or region cannot be read from the old key (saved under the empty realm) are moved when they log in. Beta realms are left as they are
  - Realm names with "Roleplay" / "Role Play", and Oceania realms (e.g. "OC1"), are now recognised

### v2.30.07 (Nov. 23, 2026)
- Bug Fix: 
  - PR #22 (by kamusis):
    - Fix typo in Core/Constants.lua where constants.onlineData["Bank"] was set with mixed case for Client.isRetail instead of "BANK". 
  - Issue #21 (by Ortegas007):
    - handle missing period data when computing net money
    - correct tab argument in settleTabText

### v2.30.06 (Nov. 23, 2026)

- New feature: Zone breakdown drawer (PR #16, by kamusis)
  - Left-click a category row in the main window to open a side drawer listing where that money was earned or spent, by zone, with the sub-zones in each zone's tooltip. Zones are sorted by amount and shown with the total and the number of zones
  - Clicking the category name opens the larger of Incomings / Outgoings; clicking the Incomings or Outgoings column opens that one, and the drawer has buttons to switch between them. Clicking the same row again closes the drawer
  - Follows the selected character (or all characters of the realm on the All Chars tab) and period tab; the drawer sticks to the right side of the main window, or the left side when there is no room, and closes with it
  - The zone tooltip of a row now shows a "Click to view zone breakdown" hint, and is not shown while the drawer is already open for that row
  - New strings translated in English, Simplified Chinese and Traditional Chinese
- Minimap button: the tooltip can now show the income / expense of Today, This Week or This Month instead of only This Session (issue #18)
  - New option "Income / expense period" under Minimap Button Settings (default: This Session, as before); the tooltip shows the chosen period's name above the amounts
  - Also applies to the tooltip of LDB displays such as Titan Panel or ChocolateBar
- Bug fixes
  - All Chars tab: the sortable column headers (Source / In / Out) are now aligned with their columns, use a standard highlight, and are only shown on the All Chars tab, so they can no longer be hovered or clicked by accident on the other tabs (PR #15, by kamusis)
  - WoW Forever on Battle.net Asia: a new character on a Taiwan realm (e.g. "CAMWOW TW4 Realm 1 PvE") is now joined to its saved realm even when the client reports the region as KR. An exact region match still comes first; only then is a single saved KR / TW realm of the same ruleset used (PR #17, by kamusis)
- Enhancement
  - Removed the following rows from Forever:
    - Garrison / Class Order Hall Missions
    - LFG / LFD / LFR / Scenarios
    - Bank
- Development
  - Cleaned up the file header comments (replaced the old SVN $Id$ keywords)

### v2.30.05 (Nov. 22, 2026)

- Bug fixes
  - Changing the "Start of Week" option no longer starts a new week: before, the running week of every character was moved into "Prv. Week" and "This Week" started again from zero (issue #13). The week start is now only relabelled, and the week rolls over once the week that was running has really ended
  - Repair of the weeks moved by that bug: on login the amounts are moved back from "Prv. Week" into "This Week" (zone data included). The previous week they replaced can't be recovered, so "Prv. Week" stays empty until the next week change

### v2.30.04 (Nov. 21, 2026)

- Bug fixes
  - WoW Forever: since the November 20, 2026 hotfix the game no longer tells add-ons the realm name (GetRealmName() returns an empty string), so every Forever character was saved again under an empty realm, as if it were a new character
    - The realm of the current character is now found from its earlier record: Forever names are unique per region, and when the same name is saved under more than one realm (e.g. a copy from the beta), the history GUID, region, ruleset and last session date decide
    - A character first seen after the change joins the single earlier realm of the same region and ruleset, otherwise a ruleset realm such as "Forever TW PvE"
  - Repair of the records saved under the empty realm: on login they are merged back into the character's realm, together with the zone data and the history ledger. Day / week / month / year / total amounts are added up, the newer previous period is kept, and the newer balance and session date are used
    - Other characters are repaired at the same time when their realm is certain, otherwise on their own next login; until then they are listed under "Unknown Realm"
  - History ledger on Forever: a player GUID whose realm part changed no longer counts as a different character (the realm ID is being obfuscated)

### v2.30.03 (Nov. 12, 2026)

- Bug fixes
  - Fixed a Lua error "attempt to perform boolean test on a secret boolean value" from the history module every minute: on 12.0 UnitIsAFK() can return a secret value, which is now treated as not AFK (issue #7)

### v2.30.02 (Nov. 10, 2026)

- Improvements
  - Options: the settings are now split into separate sub-pages (General and Data Display Format, Minimap Button, LDB Display, Scale and Transparency, Character Data's Removal) instead of one long page
  - Removing a character now offers three choices: remove and keep its history (default), remove together with its history, or cancel. A kept history is marked as belonging to a removed character
- Development
  - Groundwork for an upcoming feature: a new saved variable (Accountant_ClassicHistory) and the embedded library LibBabble-SubZone-3.0. The existing logs, windows and saved data are unchanged

### v2.30.01 (Nov. 07, 2026)

- New log type: Bank
  - Buying bank tabs (character and Warband bank), Classic bank bag slots and the reagent bank are logged as Bank
  - Depositing gold into or withdrawing gold from the Warband bank is logged as Bank (guild bank gold stays under Guild)
  - Detected when the bank / Warband bank is opened, including remote access, and through the bank purchase / deposit / withdraw functions
- Bug fixes
  - Money was wrongly logged as Garrison (e.g. bank tab purchases, loot on Forever): the background events GARRISON_UPDATE and GARRISON_MISSION_FINISHED no longer switch the log type; only opening a garrison / order hall table or architect does
  - Loot money messages are now parsed with the client's own coin strings (GOLD_AMOUNT / SILVER_AMOUNT / COPPER_AMOUNT), with the addon translations as a fallback
  - Loot money is no longer counted twice when the balance is already updated before the loot message arrives
  - If a loot money message cannot be parsed, the following money change is still logged as Loot
  - Events missing on a client flavour are skipped instead of raising an error
- Development
  - Added Core/Annotations.lua with type declarations for the Lua language server / WoW API extension (namespace, constants, saved variables, profile, frames, LibUIDropDownMenu); not loaded in game and excluded from the package
  - Annotated the functions in every Core file; no warnings with the WoW API extension

### v2.30.00 (Nov. 05, 2026)

- Bug fixes
  - Day / week / month / year logs now roll over without needing a /reload (dates were only read once at load time)
  - Classic: fixed GetBackpackCurrencyInfo being bound to the wrong variable
  - The character dropdown now remembers the selection by realm and character name, fixing wrong data being shown for the remembered character and the selection drifting when characters are added or removed
  - Fixed sorting the All Characters list by Updated date
  - Fixed a possible endless loop when the week start option is invalid
  - Resetting a period now also clears its zone breakdown; fixed the label for the previous year
  - Removing a character now also removes its zone data and empty realm entries
  - Prevented errors for class tokens saved by other game clients, and on clients without InterfaceOptionsFrame
  - "Reset position" of the floating money frame is now saved
  - The floating money frame now follows profile switching / copying / resetting
  - Fixed default options being shared between characters and a leaked global variable
- Improvements
  - All Characters tab: when a single realm is selected, only the character name is shown
  - All Characters tab: hovering a truncated character name shows the full realm and character name in a tooltip
  - Period tabs: the window title shows the selected character, e.g. "Accountant Classic - Character Name", since long realm names (such as Forever's) hide the character name in the dropdown
  - Period tabs: the portrait shows the class icon of the selected character, or the addon icon for "All Chars"
  - Rows are listed in a stable order
- Performance
  - The floating money frame is updated on money changes instead of every frame
  - Log rollover for all characters only runs when the day / week / month / year changes, instead of on every money change
  - Removed dead code and redundant option handling
- Code annotations and cleanup
- Changelog converted to Markdown (Docs/Revision.md)

### v2.21.03 (Oct. 15, 2026)

- ToC update to support WoW 12.1.5

### v2.21.02 (Oct. 07, 2026)

- Forever client now has its own WOW_PROJECT_ID which is WOW_PROJECT_CAMELOT
- Create centralized Client table to detect game client version and check in all relevant code sections
- Added auto-packaging for WoWInterface

### v2.21.01 (Sep. 28, 2026)

- Revised and enhanced the WoW version'd detection
- Handles the secondary name that brought in from Forever client, now we can tell the character's income properly
- Function name style change
- Prevents errors when viewing characters whose saved data lacks newer log-type or period entries

### v2.21.00 (Sep. 19, 2026)

- Improved compatibility with modern WoW APIs for option panel opening and settings categories.
- Replaced LibDialog-based confirmation popups with Blizzard's native StaticPopup flow for reset and character-removal actions.
- Fixed issues caused by removed/changed Blizzard APIs such as StaticPopup_DisplayedFrames and MAX_WATCHED_TOKENS.
- Enhanced first-run session tracking to capture the initial balance without losing the first properly identifiable money event. (thanks to kamusis)
- Improved money and currency display formatting for single-digit silver/copper and watched-currency output.
- Added sorting for the All Characters list by Character, Money, and Updated date. (thanks to kamusis)
- Added clickable sort headers to the Lua-created main UI with client-compatible sort indicators.

### v2.12.30 (Jan. 30, 2024)

- Library update: LibUIDropDownMenu

### v2.12.29 (Jan. 23, 2024)

- Library update: LibUIDropDownMenu

### v2.12.28 (Jan. 22, 2024)

- Library update: LibUIDropDownMenu

### v2.12.27 (Jan. 21, 2024)

- Toc update to support WoW 10.2.5 / 3.4.3 / 1.15.0

### v2.12.26 (Jul. 29, 2023)

- Toc update to support WoW 10.1.5 / 3.4.2

### v2.12.25 (Mar. 20, 2023)

- Toc update to support WoW 10.0.7 / 3.4.1

### v2.12.24 (Nov. 19, 2022)

- Toc update to support WoW 10.0.2

### v2.12.23 (Nov. 06, 2022)

- UI fine-tune for WOLTKC

### v2.12.22 (Nov. 05, 2022)

- Dragonflight implementation
- Toc update to support WoW 10.0.0

### v2.12.21 (Aug. 17, 2022)

- Toc update to support WoW 9.2.7
- Added support for Wrath of the Lich King Classic (WoW 3.4.0)

### v2.12.20 (Jul. 17, 2022)

- Classic ToC update to support WoW 1.14.3

### v2.12.19 (Jul. 17, 2022)

- Retail ToC update to support WoW 9.2.5
- Library update: LibUIDropDownMenu

### v2.12.18 (Mar. 23, 2022)

- BCC ToC update to support WoW 2.5.4

### v2.12.17 (Feb. 28, 2022)

- Library update: LibUIDropDownMenu

### v2.12.16 (Feb. 23, 2022)

- Toc update to support WoW 9.2.0

### v2.12.15 (Feb. 15, 2022)

- Library update: LibUIDropDownMenu

### v2.12.14 (Feb. 10, 2022)

- Library update: LibUIDropDownMenu

### v2.12.13 (Feb. 9, 2022)

- Support multiple ToC
- BCC ToC update to support WoW 2.5.3
- Classic ToC update to support WoW 1.14.2

### v2.12.12 (Jan. 27, 2022)

- ToC update to support WoW 9.1.5
- Library update: LibUIDropDownMenu

### v2.12.11 (Jun. 30, 2021)

- Library update: LibUIDropDownMenu

### v2.12.10 (Jun. 30, 2021)

- ToC update to support WoW 9.1.0

### v2.12.09 (Jun. 14, 2021)

- Library update: LibUIDropDownMenu

### v2.12.08 (May 19, 2021)

- ToC update to support WoW 9.0.5
- Support WoW Classic 2.1.5

### v2.12.07 (Nov. 22, 2020)

- Disable no-lib release as the new CurseForge seems to bring-in more torubles for users to download addon

### v2.12.06 (Nov. 22, 2020)

- ToC update to support WoW 9.0.1
- Library update:
  - LibUIDropDownMenu

### v2.12.05 (Oct. 21, 2020)

- Hard-embed LibDialog with fix for backdrop handling

### v2.12.04 (Oct. 18, 2020)

- Fixed GetBackpackCurrencyInfo issue

### v2.12.03 (Oct. 18, 2020)

- Fixed WoW version's detection

### v2.12.02 (Oct. 18, 2020)

- ToC update to support WoW 9.0.1

### v2.12.01 (Sep. 07, 2020)

- Library update:
  - LibUIDropDownMenu

### v2.12.00 (Aug. 20, 2020)

- Shadowlands support, with below changes:
  - Barber shop events
  - Gametooltip
  - GetBackpackCurrencyInfo to C_CurrencyInfo.GetBackpackCurrencyInfo
- Enhancements:
  - First time loaded won't count your current total money as your current session / day / week / month / year's earning
- Library update:
  - LibUIDropDownMenu

### v2.11.09 (Jul. 14, 2020)

- ToC update to support WoW 8.3.0

### v2.11.08 (Sep. 06, 2019)

- Fixed date foramt in Week tab

### v2.11.07 (Sep. 04, 2019)

- Added codes to detect WoW client's build version to better support both WoW 8.2 and Classic

### v2.11.06 (Sep. 03, 2019)

- ToC update to support WoW 8.2.0
- Library update: LibUIDropDownMenu

### v2.11.05 (Dec. 27, 2018)

- Library update: LibUIDropDownMenu

### v2.11.04 (Dec. 16, 2018)

- ToC update to support WoW 8.1.0

### v2.11.03 (Aug. 12, 2018)

- Library update: LibDBIcon-1.0, LibUIDropDownMenu

### v2.11.02 (Aug. 08, 2018)

- Library update: LibDBIcon-1.0
- Splitting the development-used-only lib folder and release one

### v2.11.01 (Aug. 07, 2018)

- Libraries update: Ace3

### v2.11.00 (Jul. 25, 2018)

- ToC update to support WoW 8.0.1
- Libraries update
- Replace CalendarGetMonthNames() with private month arrays
- Changed even name TRADE_CLOSE to TRADE_CLOSED

### v2.10.04 (Jun. xx, 2018)

- Fixed error loading Italian's locale file

### v2.10.03 (May. 28, 2018)

- Fixed errors while removing old character's data

### v2.10.02 (May. 22, 2018)

- Enhanced faction icon's handling

### v2.10.01 (Apr. 24, 2018)

- Library updtae: LibUIDropDownMenu

### v2.10.00 (Mar. 16, 2018)

- Sorted all characters' displaying order. It will now sort the server and the character names.
- Enable Prev. Year tab
- Adjusted option toggling settings
- New feature:
  - Now you can select to show specific server or all servers / specific faction or all factions' money summary.
- Translation update:
  - Korean (next96)

### v2.09.14 (Mar. 04, 2018)

- Lib Update:
  - LibDBIcon
  - AceConfig

### v2.09.13 (Sep. 19, 2017)

- Updated LibDialog and fixed issue in PlaySound function call

### v2.09.12 (Sep. 11, 2017)

- Fixed LibDialog's issue in PlaySound function call

### v2.09.11 (Aug. 31, 2017)

- Lib Update: LibUIDropDownMenu

### v2.09.10 (Aug. 29, 2017)

- ToC update to support WoW 7.3.0
- Lib Update: LibUIDropDownMenu, Ace3
- Added option to support in remember the last character selection from the dropdown menu
- Translation update:
  - Korean (next96)
  - Russian (BLizzatron)

### v2.09.09 (Jul. 17, 2017)

- Lib Update: LibUIDropDownMenu
- Updated PlaySound API's usage method to support both 7.2.5 and 7.3.0 of WoW clients

### v2.09.08 (Jun. 18, 2017)

- Fixed LDB text's updating issue
- Options tuning fine-tuned

### v2.09.07 (Jun. 16, 2017)

- Fixed lib loading issue

### v2.09.06 (Jun. 16, 2017)

- Fixed no-lib version's lib setting. LibDataBroker-1.1 should be embedded anyway.
- Removed LibAboutPanel.
- Re-organized option panel's layout

### v2.09.05 (Jun. 09, 2017)

- Now the floating money frame's position will be kept and will be restored
    if you temporary disabled the addon and then enabled it again
- Now the Accountant Classic's main frame's position will be kept and will be
    restored if you temporary disabled the addon and then enabled it again
- Dev: Split Money frame related codes to separated file
- Dev: Codes reorganized

### v2.09.04 (May 25, 2017)

- Lib update:
  - Replace NoTaint_UIDropDownMenu with LibUIDropDownMenu
- Enhanced dropdown menu's behavior when panel tab changed

### v2.09.03 (May 20, 2017)

- Lib update:
  - NoTaint_UIDropDown

### v2.09.02 (May 12, 2017)

- Fixed issue in localization files

### v2.09.01 (May 12, 2017)

- Enhanced character list to prevent from conflicting with WardrobeSort
- Lib update:
  - NoTaint_UIDropDown
- Translation update:
  - German (pas06)

### v2.09.00 (May 05, 2017)

- Migrate option panel to use Ace libraries.
    (Some of the previous setting might get lost and will need to be re-configured)
- Added to support LDB's display between total money, session net profit,
    day net profit, week net profit and month net profit
- Translation update:
  - Russian (Blizzatron)
  - German (pas06)

### v2.08.18 (Apr. 30, 2017)

- Fixed CursorHasItem's hooking resulting in TargetUnit throwing error.
    Now using AceHook to hook the repairing functions.

### v2.08.17 (Apr. 30, 2017)

- Translation update:
  - Russian (Blizzatron)

### v2.08.16 (Apr. 29, 2017)

- Fixed the repair single item's cost won't get categorized properly

### v2.08.15 (Apr. 17, 2017)

- Library update: NoTaint_UIDropDownMenu

### v2.08.14 (Mar. 27, 2017)

- Toc update to support WoW 7.2

### v2.08.13 (Mar. 22, 2017)

- Lib update:
  - NoTaint_UIDropDownMenu

### v2.08.12 (Mar. 21, 2017)

- Option panel tuning

### v2.08.11 (Mar. 09, 2017)

- Slightly enhanced on screen info frame's width
- Translation update:
  - Korean (next96)
  - German (pas06)

### v2.08.10 (Feb. 08, 2017)

- Updated Key Bindings' category and display names
- Supported to adjust Accountant Classic frame's scale and transparency
- Supported to adjust floating info's scale and transparency
- Fixed the loot amount is incorrectly parsed and calculated.
- Fixed the loot amount from party / raid member is incorrectly parsed and calculated.

### v2.08.09 (Jan. 12, 2017)

- Fixed issue in displaying all characters' info
- Translation update:
  - Korean (next96)

### v2.08.08 (Jan. 11, 2017)

- Added maximum lines' limitation to tooltip when hover to money gained /
    expended and the zone breakdown is showing. Currently set it to show 50
    lines at most.
- Removed external libs and set them to be hard-embedded.
- Added option to toggle the numbers' displaying format.

### v2.08.07 (Dec. 30, 2016)

- Added yearly tracking to embrace the coming new year
- Enhanced option parameter's checking

### v2.08.06 (Dec. 29, 2016)

- lib updated: NoTaint_UIDropDownMenu
- Changed week start settings' dropdown to use NoTaint_UIDropDownMenu
- Sorted the location - in/- out information
- Translation update:
  - Korean (next96)

### v2.08.05 (Dec. 25, 2016)

- Added back curseforge's keyword replacement
- Added option to toggle whether to show crose servers' info or not.
    User can decide whether they want to show all characters from all realms's
    money info or only the current server.
- Added NoTaint_UIDropDownMenu lib to prevent from UI taint issue
- Added support to track on location of each incoming / outgoing money.
- Enhanced logs' shifting when a new day / week / month arrives.
- Enhanced date info showing on Accountant Classic frame when switching to
    different characters

### v2.08.04 (Dec. 19, 2016)

- Fixed missing German title in ToC

### v2.08.03 (Dec. 18, 2016)

- Split tabs into two rows as there is not enough room for all of them to be
    properly presented

### v2.08.02 (Dec. 18, 2016)

- Localization issue fixed.

### v2.08.01 (Dec. 18, 2016)

- Re-packging to replace curseforge's localization keyword replacement to fix
    the issue of localization  missing
- Update pkgmeta for temporary resolving the external libraries' packaging issue

### v2.08.00 (Dec. 18, 2016)

- Added net profit tracking on previous day, week and month
- Detect untracked money in/out when it was managed out-side of game or when
    the addon was disable, and log it into Unknown category
- Now we used NumberFontNormal to display money rows
- Added server info in All Character tab
- Supported cross-servers' data to be displayed in All Character tab
- Now you can show all characters or specific one's incoming / outgoing in
    each expense type and in each time period

### v2.07.08 (Oct. 27, 2016)

- Toc update to support WoW 7.1.0
- Translation update:
  - French (marsgames)

### v2.07.07 (Aug. 21, 2016)

- Minor update to change the default frame coordinates
- Translation update:
  - French (gurki35)

### v2.07.06 (Aug. 07, 2016)

- Added new option to toggle LDB display. User can choose to show total
    money or current session's net money
- Added class color on Total tab
- Revamped main frame to make it wider
- Libraries update:LibDBIcon
- Translation update:
  - German (pas06)
  - Korean (next96)

### v2.07.05 (Jul. 19, 2016)

- Toc update to support WoW 7.0.3
- Change the defaule floating frame's position
- Translation update:
  - Portuguese (Canettieri)

### v2.07.04 (Jul. 10, 2016)

- Translation update:
  - German (pas06)
  - Korean (next96)
  - Portuguese (Canettieri)

### v2.07.03 (Jul. 09, 2016)

- Button name renamed
- Reduce the on-screen money frame's settext frequency
- Addon strings update
- Added date format option to be used in All Characters and Week' tabs
- Translation update:
  - German (pas06)

### v2.07.02 (Jun. 28, 2016)

- Translation update:
  - German (pas06)
  - Korean (next96)

### v2.07.01 (Jun. 20, 2016)

- Fixed wrong language declaration for zhCN

### v2.07.00 (Jun. 17, 2016)

- Updated LDB related functions to set label text and also title text to
    show real-time money
- Change LDB type to data source and revise the displaying text to be
    realtime money
- New install should now have no problem in setting up and loading the
    profile options.
- Typo of GARRISON_SHIPYARD_NPC_OPENED fixed.
- SaveData and frame names changed to use AccountantClassic to aviod from
    the confliction with the "Accountant" addon.
- Handles the confliction when "Accountant" is also enabled.
- Created function AccountantClassic_CleanUpAccountantDB() to handle
    "Accountant" DB's cleaning up

### v2.06.11 (Jun. 14, 2016)

- Enhanced the AccountFrame's showing / hiding method so that it will
    remember the position from last draging.
- Added faction icon on All Characters tab for each of the characters
   (you will need to login with each character to record the faction info)
- Formated currency strings to add leading 0
- Fixed the bug that new character's profile failed to be created

### v2.06.10 (May 28, 2016)

- Now supports to remove character in options frame

### v2.06.09 (May 27, 2016)

- Fixed Minimap button enable / disable issue

### v2.06.08 (May 25, 2016)

- Fixed the problem that option frame not open when minimap button has
    been right-clicked
- Enhanced to prevent the money frame to be draged when in combat
- Hide tooltip while draging or in combat
- Migrate locale to use AceLocale; also added other non-translated languages,
    the translation will get loaded once anyone provide translation via CurseForge
- Revised function names to use "AccountantClassic" as prefix; code files' name
    also revised to "Accountant_Classic" as prefix

### v2.6.07 (May 13, 2016)

- Corrected the language code defined in Spanish file
- Translation update:
  - deDE: pas06

### v2.6.06 (May 12, 2016)

- Added LibDiag-1.0
- Added Spanish translation (IsabelGarcia)
- Translation update
  - zhTW: gaspy10
  - deDE: pas06
  - ruRU: unw1s3

### v2.6.05 (May 9, 2016)

- Added to support guildbank's incoming / outgoing (tested, report bugs if any)
- Fixed Barber shop's tracking error
- Convert events to table and call with for loop
- Added watched token on floating money frame's tooltip
    (token's watchable setting is done via character frame -> currency tab)
- Added several toggle options

### v2.6.04 (May 6, 2016)

- Added session session income / outgoing and net profit/lost info as tooltip
    to Minimap button
- Fixed package problem, now linked proper libs in the new version

### v2.6.03 (May 6, 2016)

- Introducing ACE libs and LibDBIcon to manage minimap button
- Minimap button now can be drag directly by mouse clicking and draging
- Supports MBB (Minimap Button Bag)

### v2.6.02 (May 2, 2016)

- Updated total characters tab to show all characters' total incoming /
    outgoing and net profit.

### v2.6.01 (Apr. 27, 2016)

- Added session income / outgoing and net profit/lost info as tooltip to
    floating money frame

### v2.6.00 (Apr. 24, 2016)

- Enlarge frame to add 3 more rows
- Updated Garrison event name to fix the bug that garrison's income did not
    get categorized correctly
- Added new floating frame to show the current money
- Added monthly logs
- Change money format to use coin's symbols

### v2.5.24 (Jul. 07, 2015)

- TOC update to support WoW 6.2

### v2.5.23 (Mar. 06, 2015)

- TOC update to support WoW 6.1

### v2.5.22 (Oct. 30, 2014)

- Track on the following new spending / earning (codes by Tntdruid)
  - Gold earned from Auction House (when received money via mail)
  - Barber Shop.
    - Garrison - track gold used on building, upgrading and gold from followers
      missions.
    - Gold earned from LFD, LFR and Scenarios.
  - Gold used on Transmogrify.
  - Gold used in Void Storage.

### v2.5.21 (Oct. 18, 2014)

- TOC update to support WoW 6.0

### v2.5.20 (Jul. 20, 2014)

- Minor formating enhancement

### v2.5.19 (Nov. 01, 2013)

- TOC update to support WoW 5.4.1
- Fix the unsupport GetCVar("realmName") issue
    Thanks for W4Andy
- Fix minimap button right click won't open the Option frame

### v2.5.18 (Dec. 13, 2012)

- TOC update to support WoW 5.1

### v2.5.17 (Nov. 24, 2012)

- Fixed the Russian become the default language issue

### v2.5.16 (Nov. 20, 2012)

- Added Russian translation (Константин Гудович)

### v2.5.15 (Sep. 26, 2012)

- TOC update to support WoW 5.0

### v2.5.14 (Dec. 01, 2011)

- Packaging method update
- Fix no-lib packing issue, to hard-embed libdatabroker

### v2.5.13 (Nov. 30, 2011)

- TOC update to support WoW 4.3
- Packaging method update

### v2.5.12 (Jun. 29, 2011)

- TOC update to support WoW 4.2

### v2.5.11 (Apr. 30, 2011)

- TOC update to support WoW 4.1

### v2.5.10 (Jan. 03, 2011)

- Fix the day/week amount aren't showing correctly when you never open those
    tabs in a fresh day / weekday

### v2.5.09 (Dec. 4, 2010)

- Update LibAboutPanel version to 1.51
- Fix missing About panel
- Enlarge Accountant frame size

### v2.5.08 (Oct. 27, 2010)

- Added LibDataBroker and CallbackHandler libraries
- Added support for Titan Panel

### v2.5.07 (Oct. 20, 2010)

- Fix incorrect ending of Korean translation issue

### v2.5.06 (Oct. 19, 2010)

- Korean translation added - thanks to 막내 (maknae)
- Option button now will call InterfaceOptionsFrame

### v2.5.05 (Oct. 15, 2010)

- Fixed to support WoW 4.0
- Added option panel to WoW default addon option panel
- Added About panel

### v2.5.04 (May 30, 2010)

- Exclude the gear repair fee which was withdrew from guild bank

### v2.5.03 (Dec. 14, 2009)

- Update TOC to support WoW 3.3.0

### v2.5.02 (Aug. 22, 2009)

- Update TOC to support WoW 3.2.0

### v2.5.01 (June 06, 2009)

- Support WoW 3.1.3

### v2.42 (June 01, 2007)

- Update TOC to support WoW 2.1.0

### v2.41 (Apr. 25, 2007)

- Fixed repair not detecting problem
- Fixed the targeting error

### v2.4 (Apr. 22, 2007)

- Updated UI Version Number to support WoW 2.0.12
- Cross-server is now supported in this version
- zhTW and zhCN localizations are now added

### v2.3

- Updated UI Version Number
- Localization file included

### v2.2

- Localization file included
- Will now track share gold loot while in party.( thanks to Rophy for the awesome code.)
- cleaned up some codes

### v2.1

- Updated UI Version Number
- Localization file included
- Fixed Typos in program.

### v2.0

- Updated UI Version Number
- Localization file included
