# Summary

**Accountant Classic** helps you track the gold your World of Warcraft characters earn and spend, and, since version 2.31, the currencies they earn and spend as well.

It records session activity and long-term totals, helping you understand where your money comes from and where it goes. Track income and expenses from vendors, loot, quests, repairs, mail, trades, the auction house, the guild and Warband bank, and other in-game sources.

Accountant Classic supports Retail, WoW Forever, Classic Era, Burning Crusade Classic and Mists of Pandaria Classic.

## Download

*   [CurseForge](https://www.curseforge.com/wow/addons/accountant-classic)
*   [WowInterface](https://www.wowinterface.com/downloads/info17044)
*   [GitHub Releases](https://github.com/arithmandar/Accountant-Classic/releases)

## Features

*   Track gold earned and spent during each play session.
*   Keep running income and expense totals for each character.
*   Review daily, weekly, monthly, and yearly summaries, together with the previous day, week, month, and year.
*   Switch quickly between characters to review their financial history, or compare all characters on the All Chars tab.
*   Store character data separately by realm, including characters with the same name on different realms.
*   Click a category row to open the zone breakdown and see in which zones and sub-zones you earned or spent that money.
*   Open the analysis window (`/accountant analysis`) for charts and rankings of your income, expenses, and balance. Browse earlier 7, 30, 90, or 365 day periods, and click a week or month to see it day by day.
*   Track currencies with the Currency Tracker: income and outgoing by source and period, for every character.
*   Use an optional floating money frame to monitor your current money in real time.
*   Show your money or session income on the minimap button tooltip and on LDB displays such as Titan Panel or ChocolateBar.
*   Open the main window from the minimap button, the AddOn compartment, a key binding, the floating money frame, or the `/acc` command.

## Usage

Open Accountant Classic by using one of the following methods:

*   Left-click the Accountant Classic minimap button. Right-click it to open the options.
*   Type `/acc` or `/accountant` in the chat window.
*   Assign a key binding in the WoW Key Bindings settings.
*   Right-click the floating money frame, if it is enabled.

The floating money frame displays your current money while you play. Drag it with the left mouse button, and right-click it to open the Accountant Classic window.

## Currency Tracker

The Currency Tracker records every change of your currencies, such as quest rewards, vendor purchases, loot, world quests, and crafting orders, for the same periods as the gold logs: This Session, Today, This Week, This Month, This Year, the previous periods, and Total.

*   Open the currency window with the **Currency** button in the main window, `/ct`, or `/accountant currency`.
*   Choose the server, the character, the period, and one or all currencies. Hover a row for the currency details.
*   Use `/ct show <period> [id]` and `/ct show-all <period>` to print a summary in the chat window. Type `/ct help` for all commands.
*   On the first login, the current balance of each currency is saved as a baseline, so the totals match the game from the start.
*   A short warning appears when a currency reaches 90% of its total cap. Adjust it with `/ct set-paras near-cap-warning`.

## Character and Realm Data

Accountant Classic keeps financial data separate for each character and realm.

This means characters with the same name on different realms do not share records. You can switch between saved characters from the Accountant Classic interface to compare their income, expenses, and historical summaries.

On WoW Forever, the game has no realm list and character names are unique per region. Characters are therefore saved under their ruleset and region, for example "PvE (US)", "RP-PvP (EU)", or "PvE (Asia)". Records saved by earlier versions under the old Forever realm names are merged into these keys automatically when you log in.

## History

Accountant Classic is based on the original Accountant addon, written by **Sabaki** for versions 2.1–2.3 and later updated by **Shadow** and **Rophy**.

Development of Accountant Classic continued with version 2.4 in 2007. **Arith** maintained versions 2.4–2.12, with **Tntdruid** contributing Garrison, barber shop, void storage, and transmog logging.

For versions 2.13–2.14 and 2.20, **kamusis** contributed bug fixes and improvements, including sorting in the All Characters view and baseline priming to avoid first-session balance skew.

Starting with version 2.21, **Arith** resumed development from the earlier 2.12.30 work, incorporating compatibility fixes and improvements from kamusis's revisions. **kamusis** later contributed the zone breakdown drawer (2.30.06) and the Currency Tracker (2.31).

Thanks to **Losimagic**, **Shrill**, and **Fillet** for testing; **Razark** for the Atlas minimap icon code; and **Thiou**, **Snj**, and **JokerGermany** for early translations.

## Localization

Accountant Classic includes community translations for the following languages:

*   English
*   French — Thiou, Gurki35, Keltriss, Kyramyz, Marsgames 
*   German — Snj, JokerGermany, pas06, Bullseiify, SunnySunflow
*   Traditional Chinese — arith, gaspy10, RainbowUI
*   Simplified Chinese — arith, danchang
*   Korean — 막내, next96, unrealcrom96
*   Russian — Константин Гудович, ZamestoTV, Blizzatron 
*   Spanish — IsabelGarcia, unw1s3, osilvay 
*   Mexican Spanish — IsabelGarcia
*   Italian
*   Portuguese — Canettieri

The Currency Tracker and the analysis window are translated into all of these languages.

Would you like to help translate Accountant Classic, or improve an existing translation? The translations are kept in the [Locale folder](https://github.com/arithmandar/Accountant-Classic/tree/main/Locale) on GitHub, one file per language (for example `localization.deDE.lua`). `localization.enUS.lua` lists every string.

*   **If you are familiar with Git:** edit the file of your language and open a [pull request](https://github.com/arithmandar/Accountant-Classic/pulls).
*   **If you are not familiar with Git:** open an [issue](https://github.com/arithmandar/Accountant-Classic/issues/new) with your language, the English text and your translation or correction, and it will be added for you.

Please translate only the text on the right side of `=`, and keep placeholders such as `%s` and `%d`, color codes such as `|cffffffff`, and line breaks (`\n`) unchanged.

## Issues and Suggestions

Found a bug, have a compatibility issue, or would like to suggest an improvement? Please submit it through the [issue tracker](https://github.com/arithmandar/Accountant-Classic/issues).

When reporting an issue, please include:

*   Your game version and client type
*   The Accountant Classic version
*   Steps to reproduce the issue
*   Any error message produced by the game or an error-reporting addon
