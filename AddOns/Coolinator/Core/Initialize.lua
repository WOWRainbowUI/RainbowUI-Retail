---@class addonTableCoolinator
local addonTable = select(2, ...)

addonTable.CallbackRegistry = CreateFromMixins(CallbackRegistryMixin)
addonTable.CallbackRegistry:OnLoad()
addonTable.CallbackRegistry:GenerateCallbackEvents(addonTable.Constants.Events)

local hidden = CreateFrame("Frame")
hidden:Hide()
addonTable.hiddenFrame = hidden

local function ImportExisting()
  if not C_CooldownViewer then
    return
  end

  local spec = addonTable.Utilities.GetSpecID()
  local existing = addonTable.Core.GetExistingLayoutName()
  local assignments = addonTable.Config.Get(addonTable.Config.Options.DESIGN_ASSIGNMENTS)
  -- Import existing layout (if set)
  if existing and (assignments[spec] == nil or assignments[spec] == addonTable.Constants.DefaultName) then
    local designs = addonTable.Config.Get(addonTable.Config.Options.DESIGNS)[spec]
    local newName = addonTable.Locales.IMPORTED_X:format(existing)
    local new = addonTable.Core.GenerateCoolinatorLayoutFromExisting(existing)
    if not new.entries[1] or #new.entries[1].entries == 0 then
      return
    end
    designs[newName] = new
    assignments[spec] = newName

    return true
  end
  return false
end

function addonTable.Core.AutoGenerateActionBarsLayout(name)
  local spec = addonTable.Utilities.GetSpecID()
  local actionBars = addonTable.Config.Get(addonTable.Config.Options.ACTION_BARS)
  local actionBarsAssignments = addonTable.Config.Get(addonTable.Config.Options.ACTION_BARS_ASSIGNMENTS)
  if not actionBars[spec] then
    actionBars[spec] = {}
  end
  actionBars[spec][name or addonTable.Constants.DefaultName] = addonTable.Core.GenerateDefaultActionBarAuras()
  if actionBarsAssignments[spec] == nil then
    actionBarsAssignments[spec] = addonTable.Constants.DefaultName
  end
end

function addonTable.Core.AutoGenerateLayout(name)
  local spec = addonTable.Utilities.GetSpecID()
  local hudDesigns = addonTable.Config.Get(addonTable.Config.Options.DESIGNS)
  local hudAssignments = addonTable.Config.Get(addonTable.Config.Options.DESIGN_ASSIGNMENTS)
  if not hudDesigns[spec] then
    hudDesigns[spec] = {}
  end
  hudDesigns[spec][name or addonTable.Constants.DefaultName] = addonTable.Core.GenerateDefaultCDMLayout()
  if hudAssignments[spec] == nil then
    hudAssignments[spec] = addonTable.Constants.DefaultName
  end
end

function addonTable.Core.Initialize()
  addonTable.State.CDM = addonTable.Core.GetCDMOrderAurasOnly()
  addonTable.SpellEquivalence = addonTable.Core.GenerateSpellOverrides()

  addonTable.Config.InitializeData()
  addonTable.SlashCmd.Initialize()

  addonTable.Core.MigrateSettings()

  addonTable.CustomiseDialog.Initialize()
  addonTable.Designer.Initialize()

  CreateFrame("Frame", "CoolinatorPrimaryGroupAnchor")

  addonTable.State.UsingMasque = C_AddOns.IsAddOnLoaded("Masque") and addonTable.Config.Get(addonTable.Config.Options.USE_MASQUE)

  addonTable.Skins.Initialize()
end

local function TriggerUpdate()
  addonTable.CurrentNumberFont = addonTable.Core.GetFont()

  addonTable.Core.AutoGenerateLayout()
  addonTable.Core.AutoGenerateActionBarsLayout()
  addonTable.SpellEquivalence = addonTable.Core.GenerateSpellOverrides()
  ImportExisting()
  local layout = addonTable.Core.GetCurrentDesign()
  if layout then
    addonTable.Core.ApplyPresets(layout)
    addonTable.State.CDM = {auraMap = addonTable.Core.GetCDMMappingAuras()}
    addonTable.State.Bindings = addonTable.Core.StoreKeyBindings()
    addonTable.CallbackRegistry:TriggerEvent("Layout")
    addonTable.CallbackRegistry:TriggerEvent("Designer.Layout")
  end
end
addonTable.CallbackRegistry:RegisterCallback("RefreshStateChange", function(_, refreshState)
  if refreshState[addonTable.Constants.RefreshReason.Design] then
    TriggerUpdate()
  elseif refreshState[addonTable.Constants.RefreshReason.Reload] then
    addonTable.Dialogs.ShowConfirm(addonTable.Locales.SETTING_CHANGED_THAT_REQUIRES_A_RELOAD, RELOADUI, CANCEL, ReloadUI)
  end
end)

local queue = {}

local frame = CreateFrame("Frame")
frame.OnUpdate = function()
  frame:SetScript("OnUpdate", nil)
  for _, func in pairs(queue) do
    func()
  end
  queue = {}
end

local actionSlots = {}
local previousPetGUID
local firstRenderComplete = false

frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("SPELLS_CHANGED")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("UPDATE_BINDINGS")
frame:RegisterEvent("UPDATE_MACROS")
frame:RegisterEvent("GROUP_FORMED")
frame:RegisterEvent("ACTIONBAR_SLOT_CHANGED")
frame:RegisterEvent("ACTIVE_PLAYER_SPECIALIZATION_CHANGED")
frame:RegisterEvent("TRAIT_CONFIG_UPDATED")
frame:RegisterEvent("UPDATE_SHAPESHIFT_FORM")
frame:RegisterEvent("LOADING_SCREEN_ENABLED")
frame:RegisterEvent("UI_SCALE_CHANGED")
frame:RegisterEvent("PVP_MATCH_STATE_CHANGED") -- Cooldowns sometimes reset on this event (PvP Shuffle rounds)
frame:RegisterUnitEvent("UNIT_PET", "player")
if C_EventUtils.IsEventValid("ACTIVE_TALENT_GROUP_CHANGED") then
  frame:RegisterEvent("ACTIVE_TALENT_GROUP_CHANGED")
end
frame:SetScript("OnEvent", function(_, eventName, data1, data2)
  if eventName == "ADDON_LOADED" and data1 == "Coolinator" then
    addonTable.Core.Initialize()
  elseif eventName == "TRAIT_CONFIG_UPDATED" or eventName == "ACTIVE_PLAYER_SPECIALIZATION_CHANGED" or eventName == "GROUP_FORMED" or eventName == "ACTIVE_TALENT_GROUP_CHANGED" then
    queue["spec"] = function()
      TriggerUpdate()
    end
  elseif eventName == "SPELL_UPDATE_ICON" then
    queue["spell icon"] = function()
      addonTable.CallbackRegistry:TriggerEvent("Update.SpellIcons", data1)
    end
  elseif eventName == "PLAYER_ENTERING_WORLD"  then
    C_Timer.After(0, function()
      frame:RegisterUnitEvent("UNIT_INVENTORY_CHANGED", "player")
      if not data1 and not data2 then
        addonTable.CallbackRegistry:TriggerEvent("Layout")
        addonTable.CallbackRegistry:TriggerEvent("Designer.Layout")
      end
    end)
  elseif eventName == "PVP_MATCH_STATE_CHANGED" then
    addonTable.CallbackRegistry:TriggerEvent("Layout")
  elseif (eventName == "UPDATE_BINDINGS" and firstRenderComplete) or eventName == "UPDATE_SHAPESHIFT_FORM" or eventName == "UPDATE_MACROS" then
    queue["keybindings"] = function()
      addonTable.State.Bindings = addonTable.Core.StoreKeyBindings()
      addonTable.CallbackRegistry:TriggerEvent("Update.KeyBindings")
    end
  elseif eventName == "ACTIONBAR_SLOT_CHANGED" then
    local actionType, actionID, subType= GetActionInfo(data1)
    local key
    if actionType then
      key = actionType .. tostring(actionID) .. tostring(subType)
    end
    if actionSlots[data1] ~= key then
      actionSlots[data1] = key
      queue["keybindings"] = function()
        addonTable.State.Bindings = addonTable.Core.StoreKeyBindings()
        addonTable.CallbackRegistry:TriggerEvent("Update.KeyBindings")
      end
    end
  elseif eventName == "SPELLS_CHANGED" then
    queue["spells changed"] = function()
      local layout = addonTable.Core.GetCurrentDesign()
      addonTable.State.CDM = addonTable.Core.GetCDMOrderAurasOnly()
      if layout then
        addonTable.CallbackRegistry:TriggerEvent("Update.SpellsDisplay")
      end
    end
  elseif eventName == "UNIT_PET" then
    local guid = UnitGUID("pet")
    if guid ~= previousPetGUID then
      previousPetGUID = guid
      queue["pet"] = function()
        addonTable.CallbackRegistry:TriggerEvent("Layout")
      end
    end
  elseif eventName == "UNIT_INVENTORY_CHANGED" then
    queue["inventory"] = function()
      addonTable.CallbackRegistry:TriggerEvent("Layout")
      addonTable.CallbackRegistry:TriggerEvent("Designer.Layout")
    end
  elseif eventName == "LOADING_SCREEN_ENABLED" then
    frame:UnregisterEvent("UNIT_INVENTORY_CHANGED")
  elseif eventName == "UI_SCALE_CHANGED" then
    queue["scale"] = function()
      addonTable.CallbackRegistry:TriggerEvent("Layout")
    end
  end

  if next(queue) then
    frame:SetScript("OnUpdate", frame.OnUpdate)
  end
end)

EventRegistry:RegisterCallback("EditMode.Exit", function()
  queue["scale"] = function()
    addonTable.CallbackRegistry:TriggerEvent("Layout")
  end
  frame:SetScript("OnUpdate", frame.OnUpdate)
end)

EventUtil.ContinueOnPlayerLogin(function()
  addonTable.CurrentNumberFont = addonTable.Core.GetFont()
  addonTable.State.Bindings = addonTable.Core.StoreKeyBindings()

  addonTable.Core.AutoGenerateLayout()
  local layout = addonTable.Core.GetCurrentDesign()
  if layout then
    addonTable.Core.ApplyPresets(layout)
  end

  local actionBars = addonTable.Core.GetCurrentActionBars()
  if actionBars then
    for key, mapping in pairs(actionBars.mapping) do
      for _, details in pairs(mapping) do
        addonTable.Core.GeneratePresetsFromDesign({entries = {details}}, false)
        addonTable.Core.ApplyPresets({entries = {details}})
      end
    end
  end

  addonTable.Display.AbilityTracking = addonTable.Utilities.InitFrameWithMixin(UIParent, addonTable.Display.AbilityTrackingMixin)
  addonTable.Display.LayoutManager = addonTable.Utilities.InitFrameWithMixin(UIParent, addonTable.Display.LayoutManagerNextMixin)
  addonTable.Designer.LayoutManager = addonTable.Utilities.InitFrameWithMixin(UIParent, addonTable.Designer.LayoutManagerMixin)

  addonTable.Display.ActionBars = addonTable.Utilities.InitFrameWithMixin(UIParent, addonTable.Display.ActionBarsMixin)
  addonTable.Designer.ActionBarsMixin = addonTable.Utilities.InitFrameWithMixin(UIParent, addonTable.Designer.ActionBarsMixin)
end)

local startupFrame = CreateFrame("Frame")
startupFrame:RegisterEvent("VARIABLES_LOADED")
startupFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
startupFrame:RegisterEvent("COOLDOWN_VIEWER_DATA_LOADED")
startupFrame:RegisterEvent("SPELLS_CHANGED")
startupFrame:RegisterEvent("UPDATE_MACROS")
local seen = 5
startupFrame:SetScript("OnEvent", function(_, eventName)
  startupFrame:UnregisterEvent(eventName)
  seen = seen - 1
  if seen == 0 then
    if ImportExisting() then
      local layout = addonTable.Core.GetCurrentDesign()
      addonTable.Core.ApplyPresets(layout)
    end
    firstRenderComplete = true
    addonTable.State.Bindings = addonTable.Core.StoreKeyBindings()

    addonTable.Utilities.SetCVar("cooldownViewerEnabled", "0")

    addonTable.CallbackRegistry:TriggerEvent("Layout")
  end
end)

function addonTable.Core.GetCurrentDesign()
  local spec = addonTable.Utilities.GetSpecID()
  local assignment = addonTable.Config.Get(addonTable.Config.Options.DESIGN_ASSIGNMENTS)[spec]
  local designs = addonTable.Config.Get(addonTable.Config.Options.DESIGNS)
  if not designs[spec] then
    return
  end
  return designs[spec][assignment or addonTable.Constants.DefaultName]
end

function addonTable.Core.GetCurrentActionBars()
  local spec = addonTable.Utilities.GetSpecID()
  local assignment = addonTable.Config.Get(addonTable.Config.Options.ACTION_BARS_ASSIGNMENTS)[spec]
  local designs = addonTable.Config.Get(addonTable.Config.Options.ACTION_BARS)
  if not designs[spec] then
    return
  end
  return designs[spec][assignment or addonTable.Constants.DefaultName]
end

function Coolinator_AddonCompartmentCallback()
  addonTable.CustomiseDialog.Toggle()
end
