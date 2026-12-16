# WIM

## [3.20.3](https://github.com/Legacy-of-Sylvanaar/wow-instant-messenger/tree/3.20.3) (2026-12-15)
[Full Changelog](https://github.com/Legacy-of-Sylvanaar/wow-instant-messenger/compare/3.20.2...3.20.3) [Previous Releases](https://github.com/Legacy-of-Sylvanaar/wow-instant-messenger/releases)

- Merge branch 'alpha'  
- Fix: Window minimizing animation could error if destination was hidden: (Example: MinimapIcon hidden by icon manager). (Souldat)  
- Fix: Check for secrets in ProcessChatType hook. #333 (@Rambomst)  
- Fix(PlayerCache): Tooltips may contain secrets, ignore if it does.  
- Implement player caching module (#331)  
    * Create new module, PlayerCache.  
    Listen to the world around you and cache information about players. If you initiate a whisper with a cached player, the window will automatically be loaded with the last seen player info.  
    Has two TTL times:  
    - default of 60 minutes.  
    - 1 week if a whisper is opened.  
    * Ambiguate the player name when caching.  
    * Move history serializing code into `utilities.table` to be made sharable between modules.  
    * Serialize player cache data in saved variables.  