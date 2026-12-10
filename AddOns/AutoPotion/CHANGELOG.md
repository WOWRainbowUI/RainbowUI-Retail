# Auto Potion

## [4.2.2](https://github.com/ollidiemaus/AutoPotion/tree/4.2.2) (2026-12-09)
[Full Changelog](https://github.com/ollidiemaus/AutoPotion/compare/4.2.1...4.2.2) [Previous Releases](https://github.com/ollidiemaus/AutoPotion/releases)

- updated version  
- check.sh: check Lua syntax with Lua 5.1's luac  
    Homebrew's luac on PATH is Lua 5.5, which fails valid 5.1 (assigning a for-loop variable) and passes syntax the game rejects (goto, //, &). check.sh now takes ~/.lua51/bin/luac, or a luac on PATH that reports 5.1 as in CI, and skips the check otherwise.  
