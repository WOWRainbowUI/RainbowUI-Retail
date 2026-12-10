# DBM - Dungeons, Delves, & Events

## [r274](https://github.com/DeadlyBossMods/DBM-Dungeons/tree/r274) (2026-12-09)
[Full Changelog](https://github.com/DeadlyBossMods/DBM-Dungeons/compare/r273...r274) [Previous Releases](https://github.com/DeadlyBossMods/DBM-Dungeons/releases)

- nitpick, but train auto localization to actually care about placement  
- Add 4 new bosses added in todays forever build  
- Update localization.ru.lua (#684)  
- Season 2 dungeon templating prep  
- toc updates  
- scafold new content in 12.2  
- Fix CoS gossip options not being visible  
- Merge pull request #681 from Timo425:fix-herod-whirlwind  
    Herod: fix Whirlwind handler checking Enrage's spell ID  
- Herod: fix Whirlwind handler checking Enrage's spell ID  
    The Whirlwind branch tested 8269 (Enrage) instead of 8989, so Whirlwind showed  
    no warning and didn't restart its timer, while Enrage showed the Whirlwind  
    announce and restarted it. Its option check also read SpecWarn8269run, which  
    doesn't exist, so the run-away warning never showed even when enabled.  
- update pkgmeta  
