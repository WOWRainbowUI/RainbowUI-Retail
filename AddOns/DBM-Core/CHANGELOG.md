# DBM - Core

## [12.1.27](https://github.com/DeadlyBossMods/DeadlyBossMods/tree/12.1.27) (2026-12-09)
[Full Changelog](https://github.com/DeadlyBossMods/DeadlyBossMods/compare/12.1.26...12.1.27) [Previous Releases](https://github.com/DeadlyBossMods/DeadlyBossMods/releases)

- push noctinaxx  
    prep new tag for forever and midnight ptr  
- blizzard added forever raid zones to data files  
- Push echo of archaedas module  
- smarter log segment opening  
- tweak forever logging filter level default  
- make rest of built in media forever/midnight timeline api compatible  
- Fix count registration on forever, as well as classic game versions  
- layout tweaks  
- make debug log filter level dynamic and not determined at logging. means now logs always log everything and filter controls what's shown, rather than filtering what's logged.  
- Debuglog Refactor to be less crappy (#2313)  
    * Debuglog Refactor to be less crappy since I misunderstanding I had on secrets and tables seems to have over complicated it for nothing  
- Push oracle update  
- Push gremellus the second  
    Vixilath too  
- Update localization.ru.lua (#2309)  
- Update koKR (#2310)  
    Co-authored-by: anon1231823 <67269448+anon1231823@users.noreply.github.com>  
- Update zhCN keystone dungeon names (#2308)  
- Scheduler Update (#2312)  
    Implement scheduler FIFO and max queue to resolve #2311 and other potential issues observed with TLBatch ordering  
- Push eccutus and kethrezar  
- do a targeted bar animation speed up on bars with shorter max duration or under 10 sec for people who disable large bars. Fixes two specific bars conditions less smooth  
- tweak one aura sound default  
- Add full fallback api and aura sound usage to Azhemoth  
- Make sure window doesn't lose focus to other windows during auto capture.  
    add sound/alert reminding user to keep cursor from log window and a 3 second delay giving enough time to do so  
- Update journal icon usage  
- also optimize screenshot quality  
- add auto screenshoting for log capture, maknig entire process automated and no longer tedius  
- apply auto scaffolding update to 12.2 raids  
- Document where/how DB2 data is passed.  
- Cleanup order, as it was triggering my OCD  
- Keystones update for S3  
- toc updates  
    update season 3 dungeon pool table  
- more scafolding  
- Fix up ulatek p1 mythic. I never did get any 3rd party logs so had to wait til I got there :\  
- fix white timer bars on 12.2 ptr  
- scafold new content in 12.2  
- DBT: Share timers to chat through a macro button on retail and Forever (#2305)  
- Core: Let addons prefix their shared timers (#2304)  
- DBT: Don't send shared timers to chat during chat lockdown (#2303)  
- Improve music shuffle so it requires all songs to play once before repeating them, like standard playlist shuffle works  
- bump alpha  
