--- Kaliel's Tracker
--- Copyright (c) 2012-2026, Marouan Sabbagh <mar.sabbagh@gmail.com>
--- All Rights Reserved.
---
--- This file is part of addon Kaliel's Tracker.

---@type KT
local _, KT = ...

-- SecuredQuests is unavailable in Forever
local securedQuestsRule = Enum.GameRule.SecuredQuests
function KT.IsSecuredQuests()
    return securedQuestsRule ~= nil and C_GameRules.IsGameRuleActive(securedQuestsRule)
end