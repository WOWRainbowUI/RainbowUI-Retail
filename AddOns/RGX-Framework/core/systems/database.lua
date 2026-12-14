--[[
RGX-Framework - Database

  RGX:DB("MyAddonDB", defaults)
      Simple flat SavedVariables. Deep-merges defaults, returns the table.

  RGX:NewDatabase("MyAddonDB", defaults, opts)
      Profile-aware database with metamethod access.

      db.enabled         → reads active profile, falls back to default
      db.enabled = false → writes to active profile
      db.global.foo      → cross-character storage
      db.char.foo        → per-character storage (keyed by "Name - Realm")
      db:CreateProfile("Tank")
      db:LoadProfile("Tank")
      db:DeleteProfile("Tank")
      db:RenameProfile("old", "new")
      db:CopyProfile("source", "target")
      db:ListProfiles()
      db:GetProfiles()           → alias for ListProfiles
      db:GetActiveProfile()      → current profile name
      db:ResetProfile("name")    → clear and re-apply defaults
      db:OnProfileChanged(fn)    → register a callback
      db:SerializeProfile("name")
      db:DeserializeProfile(str)
      db:ShowExportDialog("name")
      db:ShowImportDialog()

  RGX:OpenDB(globalName, opts)
      Same as NewDatabase but with opts.profile instead of flat defaults.
      Kept for backward compatibility.
--]]

local _, RGX = ...

-- ── Helpers ────────────────────────────────────────────────────────────────────

local PROTECTED_PROFILE = "Default"
local SERIAL_PREFIX = "RGX_DB_v1:"
local STRING_KEY_PREFIX = "RGX_DB_v2:"

-- Deep-merge: source fills in missing keys in target.
local function MergeTable(target, source)
    if type(target) ~= "table" or type(source) ~= "table" then return end
    for k, v in pairs(source) do
        if target[k] == nil then
            if type(v) == "table" then
                target[k] = {}
                MergeTable(target[k], v)
            else
                target[k] = v
            end
        elseif type(v) == "table" and type(target[k]) == "table" then
            MergeTable(target[k], v)
        end
    end
end
-- Dotted paths are strings, but legacy saves and array-style tables may store
-- the same segment as a number: the wire format has always decoded numeric
-- keys as numbers. A string segment falls back to its canonical number key
-- when the literal string key is absent; a table path keeps the caller's exact
-- keys. New dotted writes create string keys, so the saved format does not
-- silently change.
local function NumericKey(key)
    if type(key) ~= "string" then return nil end
    local number = tonumber(key)
    if number ~= nil and number > -math.huge and number < math.huge and tostring(number) == key then
        return number
    end
end

local function ResolveKey(node, key, allowNumeric)
    if allowNumeric and type(node) == "table" and type(key) == "string" and node[key] == nil then
        local numeric = NumericKey(key)
        if numeric ~= nil and node[numeric] ~= nil then return numeric end
    end
    return key
end

-- Read a nested key from a table using a dot-path string or array of keys.
local function GetPath(tbl, path, fallback)
    if not path then return tbl end
    local node = tbl
    if type(path) == "table" then
        for _, key in ipairs(path) do
            if type(node) ~= "table" then return fallback end
            node = node[key]
            if node == nil then return fallback end
        end
    elseif type(path) == "string" then
        for key in path:gmatch("[^%.]+") do
            if type(node) ~= "table" then return fallback end
            node = node[ResolveKey(node, key, true)]
            if node == nil then return fallback end
        end
    else
        return fallback
    end
    return node
end

-- Deep copy with a cycle guard, used to run a migration step away from the
-- caller's saved table.
local function DetachedCopy(value, seen)
    if type(value) ~= "table" then return value end
    seen = seen or {}
    if seen[value] then return seen[value] end
    local copy = {}
    seen[value] = copy
    for key, entry in pairs(value) do
        copy[DetachedCopy(key, seen)] = DetachedCopy(entry, seen)
    end
    return setmetatable(copy, getmetatable(value))
end

-- Move a completed step's contents back into the caller's root table. The root
-- object is never replaced, so references the caller already holds stay valid.
local function CommitContents(target, source)
    for key in pairs(target) do target[key] = nil end
    for key, value in pairs(source) do
        target[key] = value == source and target or value
    end
end

-- Write a nested key in a table. Creates intermediate tables as needed.
local function SetPath(tbl, path, value)
    if not path then return false end
    local keys, stringPath
    if type(path) == "table" then
        keys = path
    elseif type(path) == "string" then
        keys = {}
        stringPath = true
        for key in path:gmatch("[^%.]+") do
            keys[#keys + 1] = key
        end
    else
        return false
    end
    if #keys == 0 then return false end
    local node = tbl
    for i = 1, #keys - 1 do
        local key = ResolveKey(node, keys[i], stringPath)
        if type(node[key]) ~= "table" then node[key] = {} end
        node = node[key]
    end
    local key = ResolveKey(node, keys[#keys], stringPath)
    node[key] = value
    return true
end

-- ── RGX own database ───────────────────────────────────────────────────────────

function RGX:GetDB()
    return self.db
end

-- ── Simple flat DB ─────────────────────────────────────────────────────────────

function RGX:DB(name, defaults)
    _G[name] = _G[name] or {}
    local db = _G[name]
    if type(defaults) == "table" then
        self:MergeTable(db, defaults)
    end
    return db
end

function RGX:DBGet(db, path, fallback)
    return GetPath(db, path, fallback)
end

function RGX:DBSet(db, path, value)
    return SetPath(db, path, value)
end

-- ── Version migration ──────────────────────────────────────────────────────────

function RGX:MigrateDB(db, name, currentVersion, migrations)
    if type(currentVersion) ~= "number" or currentVersion < 1 then return end
    if type(migrations) ~= "table" then return end
    local stored = db._dbVersion
    if stored == nil then stored = 0 end
    if type(stored) == "string" then stored = tonumber(stored) end
    -- An unknown checkpoint is not a fresh database. Replaying migrations
    -- from zero could apply non-idempotent changes twice.
    if type(stored) ~= "number" or stored < 0 or stored % 1 ~= 0 then
        self:Error("Invalid stored DB version for " .. tostring(name) .. "; migrations skipped")
        return
    end
    if stored >= currentVersion then return end
    for v = stored + 1, currentVersion do
        local step = migrations[v]
        if type(step) == "function" then
            -- Run the step against a detached copy. A step that fails partway
            -- through would otherwise leave half of its writes in the saved
            -- table, and those writes would be visible after the retry.
            local working = DetachedCopy(db)
            local ok, err = pcall(step, working)
            if not ok then
                -- Each completed step was committed above; a failing step
                -- must not re-run earlier migrations on the next login.
                self:Error(string.format("DB migration %s v%d failed: %s", name, v, tostring(err)))
                return
            end
            working._dbVersion = v
            CommitContents(db, working)
        else
            db._dbVersion = v
        end
    end
end

-- ── Serialization (Recursive) ──────────────────────────────────────────────────

-- Escape alphabet: \ ; = { } become \\ \s \e \l \r. The backslash itself is
-- escaped first on encode and restored first on decode, so no sequence can
-- ever be mistaken for a literal character.
local function EscapeSequences(s)
    return (s:gsub("\\", "\\\\"):gsub(";", "\\s"):gsub("=", "\\e"):gsub("{", "\\l"):gsub("}", "\\r"))
end

-- Single left-to-right decode pass. Sequential gsub chains corrupted wire
-- data: the \\ pair inside a literal "BLU\\sounds" matched the \\s pattern
-- first and came back as "\\;ounds". This scanner reads \\ before anything
-- else, so every escape resolves exactly once, in order.
local function UnescapeSequences(s)
    local out = {}
    local index = 1
    local length = #s
    while index <= length do
        local char = s:sub(index, index)
        if char == "\\" then
            local nextChar = s:sub(index + 1, index + 1)
            if nextChar == "\\" then
                out[#out + 1] = "\\"
            elseif nextChar == "s" then
                out[#out + 1] = ";"
            elseif nextChar == "e" then
                out[#out + 1] = "="
            elseif nextChar == "l" then
                out[#out + 1] = "{"
            elseif nextChar == "r" then
                out[#out + 1] = "}"
            else
                -- Unknown tail (a lone backslash or a future escape):
                -- keep the backslash literally and continue after it.
                out[#out + 1] = char
                index = index + 1
            end
            index = index + 2
        else
            out[#out + 1] = char
            index = index + 1
        end
    end
    return table.concat(out)
end

local function SerializeValue(val, wire)
    local t = type(val)
    if t == "string" then
        return "S" .. EscapeSequences(val)
    elseif t == "number" then
        return "N" .. tostring(val)
    elseif t == "boolean" then
        return "B" .. (val and "1" or "0")
    elseif t == "table" then
        local parts = {}
        for k, v in pairs(val) do
            if type(k) == "string" or type(k) == "number" then
                local sv = SerializeValue(v, wire)
                if sv then
                    local key = EscapeSequences(tostring(k))
                    -- Match the v1 reader's full tonumber grammar, including
                    -- padded IDs. Literal backslashes are already doubled.
                    if type(k) == "string" and tonumber(key) ~= nil then
                        wire.prefix = STRING_KEY_PREFIX
                        key = "\\k" .. key
                    end
                    table.insert(parts, key .. "=" .. sv)
                end
            end
        end
        table.sort(parts)
        return "T{" .. table.concat(parts, ";") .. "}"
    end
end

local function DeserializeValue(str, stringKeys)
    if not str or str == "" then return nil end
    local prefix = str:sub(1, 1)
    local body = str:sub(2)

    if prefix == "S" then
        return UnescapeSequences(body)
    elseif prefix == "N" then
        return tonumber(body)
    elseif prefix == "B" then
        return body == "1"
    elseif prefix == "T" then
        if body:sub(1, 1) ~= "{" or body:sub(-1) ~= "}" then return nil end
        local t = {}
        local content = body:sub(2, -2)

        -- Very basic recursive-descent parser for our T{k=v;k=T{...}} format
        local pos = 1
        while pos <= #content do
            local eq = content:find("=", pos)
            if not eq then break end
            local k = content:sub(pos, eq - 1)
            if stringKeys and k:sub(1, 2) == "\\k" then
                k = UnescapeSequences(k:sub(3))
            else
                k = tonumber(k) or UnescapeSequences(k)
            end

            pos = eq + 1
            local valStr
            local vPrefix = content:sub(pos, pos)
            if vPrefix == "T" then
                -- Find matching }
                local level = 0
                local endPos = pos + 1
                for i = pos + 1, #content do
                    local char = content:sub(i, i)
                    if char == "{" then
                        level = level + 1
                    elseif char == "}" then
                        level = level - 1
                        if level == 0 then
                            endPos = i
                            break
                        end
                    end
                end
                valStr = content:sub(pos, endPos)
                pos = endPos + 2 -- skip ;
            else
                local nextSemi = content:find(";", pos)
                if nextSemi then
                    valStr = content:sub(pos, nextSemi - 1)
                    pos = nextSemi + 1
                else
                    valStr = content:sub(pos)
                    pos = #content + 1
                end
            end
            if valStr then
                t[k] = DeserializeValue(valStr, stringKeys)
            end
        end
        return t
    end
end

function RGX:SerializeTable(t)
    local wire = { prefix = SERIAL_PREFIX }
    local res = SerializeValue(t, wire)
    return res and (wire.prefix .. res) or ""
end

function RGX:DeserializeTable(str)
    if type(str) ~= "string" then return nil end
    if str:sub(1, #STRING_KEY_PREFIX) == STRING_KEY_PREFIX then
        return DeserializeValue(str:sub(#STRING_KEY_PREFIX + 1), true)
    end
    if str:sub(1, #SERIAL_PREFIX) == SERIAL_PREFIX then
        return DeserializeValue(str:sub(#SERIAL_PREFIX + 1), false)
    end
    return nil
end

-- ── Export / Import popups ─────────────────────────────────────────────────────

-- The popup's edit box: editBox on older clients, EditBox or GetEditBox() on clients with the newer StaticPopup.
local function PopupEditBox(popup)
    if type(popup) ~= "table" then return nil end
    if popup.editBox then return popup.editBox end
    if popup.EditBox then return popup.EditBox end
    if type(popup.GetEditBox) == "function" then return popup:GetEditBox() end
    return nil
end

-- Resolve a framework-owned string at call time. The locale library loads
-- after this file, so the lookup cannot be cached at load.
local function LocaleString(key, fallback)
    local locale = RGX.GetModule and RGX:GetModule("locale")
    local value = locale and type(locale.L) == "table" and locale.L[key]
    return value or fallback
end

function RGX:ShowExportDialog(title, data)
    if type(StaticPopupDialogs) ~= "table" or type(StaticPopup_Show) ~= "function" then return end
    StaticPopupDialogs["RGX_EXPORT"] = {
        text = title or LocaleString("DB_EXPORT_DEFAULT_TITLE", "Copy this data:"),
        button1 = _G.CLOSE or "Close",
        hasEditBox = true,
        editBoxWidth = 350,
        OnShow = function(self)
            local box = PopupEditBox(self)
            if box then
                box:SetText(data or "")
                box:HighlightText()
            end
        end,
        timeout = 0,
        whileDead = true,
        hideOnEscape = true,
    }
    StaticPopup_Show("RGX_EXPORT")
end

function RGX:ShowImportDialog(title, onImport)
    if type(onImport) ~= "function" then return end
    if type(StaticPopupDialogs) ~= "table" or type(StaticPopup_Show) ~= "function" then return end
    StaticPopupDialogs["RGX_IMPORT"] = {
        text = title or LocaleString("DB_IMPORT_DEFAULT_TITLE", "Paste data to import:"),
        button1 = LocaleString("DB_IMPORT_BUTTON", "Import"),
        button2 = _G.CANCEL or "Cancel",
        hasEditBox = true,
        editBoxWidth = 350,
        OnAccept = function(self)
            local box = PopupEditBox(self)
            if box then
                onImport(box:GetText() or "")
            end
        end,
        timeout = 0,
        whileDead = true,
        hideOnEscape = true,
    }
    StaticPopup_Show("RGX_IMPORT")
end

-- ══════════════════════════════════════════════════════════════════════════════
-- DATABASE PROXY
-- ══════════════════════════════════════════════════════════════════════════════

-- The proxy is a table with __index and __newindex metamethods.
--
-- db.key reads from:  active profile → defaults
-- db.key = v writes to the active profile
-- db.global returns the cross-character storage table
-- db.char   returns the per-character storage table (keyed by "Name - Realm")
-- db:Method() calls one of the profile management methods below
--
-- Internal fields (stored on the proxy table itself, not in the profile):
--   _raw        → the SavedVariables global table (has .profiles, .global, .char, .activeProfile)
--   _defaults   → fallback values when a key is missing from the profile
--   _charDefaults → fallback values for per-character data
--   _charKey    → current character key ("Name - Realm", or full name on Forever)
--   _callbacks       → functions registered via OnProfileChanged
--   _onSwitch        → opt-in callback from opts.onSwitch
--   _guard           → lock to prevent re-entrant notification
--   _profileIsGlobal → when true, db.global returns the active profile (for legacy addons)

local DB = {} -- method table

-- ── Internal: build "Name - Realm" character key ──────────────────────────
-- Forever has no stable realms (GetRealmName is advisory) and UnitName
-- returns firstName + surname: the full name is the unique, stable key.

local function CharKey()
    if RGX and RGX.isForever then
        local first, last = UnitName("player")
        if first and last then return first .. " " .. last end
        return first or "Unknown"
    end
    local name = UnitName("player") or "Unknown"
    local realm = GetRealmName() or "Unknown"
    return name .. " - " .. realm
end

-- ── Internal: get the active profile table ────────────────────────────────────

local function ActiveProfile(self)
    local raw = self._raw
    if type(raw) ~= "table" then return nil end
    local profiles = raw.profiles
    if type(profiles) ~= "table" then return nil end
    -- SavedVariables data can never legitimately carry a metatable. A proxied
    -- table stored as the profile store (or as a profile) loops every database
    -- access: indexing it re-enters this function through __index chains and
    -- exhausts the C stack at this exact line. Rebuild the entry as a plain
    -- table so one bad write cannot hard-crash every consumer read.
    if getmetatable(profiles) ~= nil then
        if type(RGX.Error) == "function" then
            pcall(RGX.Error, RGX, "database: profile store carried a metatable; rebuilt plain")
        end
        profiles = {}
        raw.profiles = profiles
        -- Recovery must leave a writable active profile, not just fallback
        -- reads: otherwise __newindex silently drops every later setting.
        local active = type(raw.activeProfile) == "string" and raw.activeProfile or PROTECTED_PROFILE
        raw.activeProfile = active
        local profile = {}
        profiles[active] = profile
        if type(self._defaults) == "table" then
            MergeTable(profile, self._defaults)
        end
        profile.currentProfile = active
    end
    local profile = profiles[raw.activeProfile]
    if type(profile) ~= "table" then return nil end
    if getmetatable(profile) ~= nil then
        if type(RGX.Error) == "function" then
            pcall(RGX.Error, RGX, "database: active profile carried a metatable; rebuilt plain")
        end
        profile = {}
        profiles[raw.activeProfile] = profile
        if type(self._defaults) == "table" then
            MergeTable(profile, self._defaults)
        end
    end
    return profile
end

-- ── Internal: fire all "profile switched" callbacks ────────────────────────────

local function NotifySwitch(self)
    if self._guard then return end -- prevent re-entrant calls
    self._guard = true
    local name = self._raw.activeProfile
    local profile = ActiveProfile(self)
    local function dispatch(callback)
        local ok = pcall(callback, name, profile)
        if not ok and type(RGX.Error) == "function" then
            -- Diagnostics must not throw past the notification guard either.
            pcall(RGX.Error, RGX, "Database profile callback failed")
        end
    end
    -- Snapshot observers so registration during dispatch applies next time.
    local observers = {}
    for i, callback in ipairs(self._callbacks or {}) do observers[i] = callback end
    if type(self._onSwitch) == "function" then dispatch(self._onSwitch) end
    for _, callback in ipairs(observers) do dispatch(callback) end
    self._guard = nil
end

-- ── Internal: apply defaults to a profile table ───────────────────────────────

local function FillDefaults(self, profile)
 if self._defaults then
 MergeTable(profile, self._defaults)
 end
end

-- Opt-in migration for consumers moving an existing flat settings table to
-- profiles. Keep the legacy keys recoverable; profile values are deep copies.
--
-- A plain flat table becomes the Default profile. A table that already has profiles AND flat keys was written by
-- two owners (the addon kept the player's choices flat while a profile database filled the Default profile with
-- defaults): the flat keys are the real choices, so they are applied to the active profile. Either way this runs
-- once per table, recorded by raw.flatAdopted, so edits made afterwards are never overwritten by the old keys.
local FLAT_RESERVED = { profiles = true, global = true, char = true, activeProfile = true, currentProfile = true,
    flatAdopted = true }
local function MigrateFlatProfile(raw)
    if type(raw) ~= "table" or raw.flatAdopted == true then return end
    local values = {}
    for key, value in pairs(raw) do
        if not FLAT_RESERVED[key] then values[key] = value end
    end
    local copy = {}
    MergeTable(copy, values)
    if type(raw.profiles) == "table" then
        local active = type(raw.activeProfile) == "string" and raw.activeProfile or PROTECTED_PROFILE
        local profile = raw.profiles[active]
        if type(profile) == "table" then
            for key, value in pairs(copy) do profile[key] = value end
        end
    else
        raw.profiles = { [PROTECTED_PROFILE] = copy }
        raw.activeProfile = PROTECTED_PROFILE
    end
    raw.flatAdopted = true
end

-- ── Switch to a named profile (internal, used by CRUD methods) ────────────────

local function SwitchTo(self, name)
    local raw = self._raw
    raw.activeProfile = name
    raw.profiles[name].currentProfile = name
    FillDefaults(self, raw.profiles[name])
    NotifySwitch(self)
end

-- ── Ensure the protected "Default" profile always exists ──────────────────────

local function NormalizeStores(raw)
    if type(raw.profiles) ~= "table" then raw.profiles = {} end
    if type(raw.global) ~= "table" then raw.global = {} end
    if type(raw.char) ~= "table" then raw.char = {} end
    -- Invalid entries must not remain selectable after recovering Default.
    for name, profile in pairs(raw.profiles) do
        if type(profile) ~= "table" then raw.profiles[name] = nil end
    end
end

local function EnsureDefault(self)
    local raw = self._raw
    raw.profiles = raw.profiles or {}
    if raw.profiles[PROTECTED_PROFILE] then return end
    local tpl = {}
    FillDefaults(self, tpl)
    tpl.currentProfile = PROTECTED_PROFILE
    raw.profiles[PROTECTED_PROFILE] = tpl
end

-- ── Profile CRUD methods ──────────────────────────────────────────────────────

function DB:GetProfile()
    return ActiveProfile(self)
end

function DB:GetActiveProfile()
    return self._raw.activeProfile
end

-- Consumers may declare their addon before their settings module is loaded.
-- Bind defaults to the existing owner instead of replacing the DB proxy.
function DB:RegisterDefaults(defaults)
    if type(defaults) ~= "table" then return false end
    self._defaults = defaults
    EnsureDefault(self)
    for _, profile in pairs(self._raw.profiles) do
        if type(profile) == "table" then FillDefaults(self, profile) end
    end
    NotifySwitch(self)
    return true
end

-- ── Adopt the client-loaded SavedVariables table ────────────────────────────
-- NewDatabase runs at consumer chunk load, BEFORE the client deserializes
-- SavedVariables (that happens just before ADDON_LOADED). The client then
-- REPLACES _G[globalName] with the loaded table, leaving db._raw bound to
-- the pre-load empty table: every runtime write would be lost at logout.
-- Adopt() rebinds _raw to the loaded table, restores structure, re-applies
-- fill-only defaults and fires the switch callbacks. No-op when bound.
function DB:Adopt()
    local g = _G[self._globalName]
    -- A consumer may mistakenly publish the handle/live view as SavedVariables.
    -- Neither is storage: rebinding _raw to either closes a proxy cycle before
    -- ActiveProfile can reach its nested-table guards. Restore the existing
    -- plain owner without losing saved values or changing captured views.
    if g == self or (self._globalView ~= nil and g == self._globalView) then
        _G[self._globalName] = self._raw
        return false
    end
    if type(g) == "nil" then
        -- A saved file may explicitly assign nil after pre-load construction.
        -- Reattach the initialized store so later writes reach the TOC global.
        _G[self._globalName] = self._raw
        return false
    end
    if not g or g == self._raw then return false end

    self._raw = g
    if self._legacyFlat then MigrateFlatProfile(g) end
    NormalizeStores(g)

    if type(self._globalDefaults) == "table" then
        MergeTable(g.global, self._globalDefaults)
    end
    if type(self._charDefaults) == "table" then
        local key = self._charKey
        if type(g.char[key]) ~= "table" then g.char[key] = {} end
        MergeTable(g.char[key], self._charDefaults)
    end

    EnsureDefault(self)
    local active = g.activeProfile
    if not active or not g.profiles[active] then
        active = PROTECTED_PROFILE
    end
    g.activeProfile = active
    if g.profiles[active].currentProfile == nil then
        g.profiles[active].currentProfile = active
    end
    FillDefaults(self, g.profiles[active])
    NotifySwitch(self)
    return true
end

function DB:GetChar()
    local raw = self._raw
    raw.char = raw.char or {}
    local key = self._charKey
    if type(raw.char[key]) ~= "table" then
        raw.char[key] = {}
    end
    local charData = raw.char[key]
    if self._charDefaults then
        MergeTable(charData, self._charDefaults)
    end
    return charData
end

-- Public read for the "Name - Realm" key this DB addresses. Profile UIs show
-- it instead of reaching for the private _charKey field.
function DB:GetCharKey()
    return self._charKey
end

function DB:ListProfiles()
    local names = {}
    for name in pairs(self._raw.profiles) do
        names[#names + 1] = name
    end
    table.sort(names)
    return names
end

function DB:GetProfiles()
    return self:ListProfiles()
end

function DB:CreateProfile(name)
    if not name or name == "" or name == PROTECTED_PROFILE then return false end
    self._raw.profiles = self._raw.profiles or {}
    -- Never wipe an existing profile: a duplicate create is a caller bug and
    -- must be refused, not silently reset the user's settings.
    if self._raw.profiles[name] then return false end
    local profile = {}
    FillDefaults(self, profile)
    profile.currentProfile = name
    self._raw.profiles[name] = profile
    SwitchTo(self, name)
    return true
end

function DB:LoadProfile(name)
    if not name or not self._raw.profiles[name] then return false end
    SwitchTo(self, name)
    return true
end

function DB:DeleteProfile(name)
    if not name or name == PROTECTED_PROFILE then return false end
    if not self._raw.profiles or not self._raw.profiles[name] then return false end
    self._raw.profiles[name] = nil
    if self._raw.activeProfile == name then
        -- Deleting the active profile falls back to the protected Default
        -- profile deterministically; the previous pairs() scan picked an
        -- arbitrary remaining profile.
        local fallback = PROTECTED_PROFILE
        if not self._raw.profiles[PROTECTED_PROFILE] then
            for pname in pairs(self._raw.profiles) do
                fallback = pname
                break
            end
        end
        SwitchTo(self, fallback)
    else
        NotifySwitch(self)
    end
    return true
end

function DB:RenameProfile(oldName, newName)
    if not oldName or not newName then return false end
    if oldName == PROTECTED_PROFILE or newName == PROTECTED_PROFILE then return false end
    -- Same-name rename previously deleted the profile and then threw while
    -- trying to update it; refuse before any mutation happens.
    if oldName == newName then return false end
    if not self._raw.profiles or not self._raw.profiles[oldName] then return false end
    -- Renaming onto an existing name previously overwrote the target's data
    -- silently; refuse instead.
    if self._raw.profiles[newName] then return false end
    self._raw.profiles[newName] = self._raw.profiles[oldName]
    self._raw.profiles[oldName] = nil
    if self._raw.activeProfile == oldName then
        self._raw.activeProfile = newName
        self._raw.profiles[newName].currentProfile = newName
    end
    NotifySwitch(self)
    return true
end

function DB:CopyProfile(sourceName, targetName)
    if not targetName or targetName == "" or targetName == PROTECTED_PROFILE then return false end
    sourceName = sourceName or self._raw.activeProfile
    local source = self._raw.profiles and self._raw.profiles[sourceName]
    if not source then return false end
    local rgx = _G.RGXFramework
    local copy = rgx and rgx:DeepCopy(source) or {}
    copy.currentProfile = targetName
    self._raw.profiles[targetName] = copy
    SwitchTo(self, targetName)
    return true
end

function DB:ResetProfile(name)
 name = name or self._raw.activeProfile
 local profile = self._raw.profiles and self._raw.profiles[name]
 if not profile then return false end
 for k in pairs(profile) do
 if k ~= "currentProfile" then profile[k] = nil end
 end
 FillDefaults(self, profile)
 profile.currentProfile = name
 if name == self._raw.activeProfile then
 NotifySwitch(self)
 end
 return true
 end

function DB:OnProfileChanged(callback)
    if type(callback) ~= "function" then return end
    if not self._callbacks then self._callbacks = {} end
    self._callbacks[#self._callbacks + 1] = callback
end

-- ── Path accessors (used by GetDB/SetDB backward compat) ──────────────────────

function DB:Get(path, fallback)
    return GetPath(ActiveProfile(self), path, fallback)
end

function DB:Set(path, value)
    return SetPath(ActiveProfile(self), path, value)
end

-- ── Serialization ─────────────────────────────────────────────────────────────

function DB:SerializeProfile(name)
    name = name or self._raw.activeProfile
    local profile = self._raw.profiles and self._raw.profiles[name]
    if not profile then return "" end
    return RGX:SerializeTable(profile)
end

function DB:DeserializeProfile(str)
    return RGX:DeserializeTable(str)
end

function DB:ShowExportDialog(name)
    local data = self:SerializeProfile(name)
    RGX:ShowExportDialog(LocaleString("DB_EXPORT_TITLE", "Copy profile data:"), data)
end

function DB:ShowImportDialog()
    RGX:ShowImportDialog(LocaleString("DB_IMPORT_TITLE", "Paste profile data:"), function(str)
        local profile = self:DeserializeProfile(str)
        -- Only a profile table is stored: anything else would become the active profile and break every later login.
        if type(profile) == "table" then
            local name = "Imported_" .. date("%Y%m%d_%H%M%S")
            self._raw.profiles = self._raw.profiles or {}
            self._raw.profiles[name] = profile
            self:LoadProfile(name)
        end
    end)
end

-- ── METAMETHODS ───────────────────────────────────────────────────────────────
-- These are what make db.key and db.key = v work like a regular table.

-- __index: called when you read db.something
--   1. Is "something" a method on DB?        → return the function
--   2. Is it "global"?                       → return the cross-character table
--   3. Is it an internal field?              → return it from the proxy itself
--   4. Otherwise                             → read from active profile, then defaults
DB.__index = function(self, key)
 local method = DB[key]
 if method then return method end -- step 1

 if key == "global" then -- step 2
 if self._profileIsGlobal then
 return self._globalView or ActiveProfile(self) or self._raw.global
 end
 if not self._raw.global then self._raw.global = {} end
 return self._raw.global
 end

 if key == "char" then -- step 2b
 return self:GetChar()
 end

 if key == "_raw" or key == "_defaults" or key == "_charDefaults" or key == "_charKey" or key == "_callbacks" or key == "_onSwitch" or key == "_guard" or key == "_profileIsGlobal" or key == "_legacyFlat" or key == "_globalName" or key == "_globalView" or key == "_globalDefaults" then
 return rawget(self, key) -- step 3
 end

 local profile = ActiveProfile(self) -- step 4
 if profile then
 local val = profile[key]
 if val ~= nil then return val end
 end
 return self._defaults and self._defaults[key]
 end

 -- __newindex: called when you do db.something = value
 DB.__newindex = function(self, key, value)
 if key == "global" or key == "char" then return end -- block: use db.global.key / db.char.key
 if key == "_raw" or key == "_defaults" or key == "_charDefaults" or key == "_charKey" or key == "_callbacks" or key == "_onSwitch" or key == "_guard" or key == "_profileIsGlobal" or key == "_legacyFlat" or key == "_globalName" or key == "_globalView" or key == "_globalDefaults" then
 rawset(self, key, value)
 return
 end
 local profile = ActiveProfile(self)
 if profile then
 profile[key] = value
 end
 end

-- ══════════════════════════════════════════════════════════════════════════════
-- FACTORY FUNCTIONS
-- ══════════════════════════════════════════════════════════════════════════════

-- Modern API: flat defaults, metamethod access.
--   local db = RGX:NewDatabase("MyAddonDB", { enabled = true, volume = 1.0 }, {
--       global = { installedVersion = "1.0" },
--       char   = { lastZone = nil },        -- per-character defaults
--       profileIsGlobal = true,             -- db.global → active profile (legacy compat)
--       legacyFlat = true,                  -- opt in to flat-store migration
--       onSwitch = function(name, profile) RefreshUI() end,
--   })
function RGX:NewDatabase(globalName, defaults, opts)
    opts = opts or {}

    -- Step 1: initialize the SavedVariables global
    _G[globalName] = _G[globalName] or {}
    local raw = _G[globalName]
    if opts.legacyFlat == true then MigrateFlatProfile(raw) end
    NormalizeStores(raw)

    -- Step 2: build the proxy table
    local db = setmetatable({
        _raw        = raw,
        _defaults   = defaults or {},
        _charDefaults = opts.char,
        _charKey    = CharKey(),
        _callbacks  = {},
        _onSwitch   = opts.onSwitch,
        _profileIsGlobal = opts.profileIsGlobal and true or nil,
        _legacyFlat       = opts.legacyFlat == true,
        _globalName      = globalName,
        _globalDefaults  = opts.global,    }, DB)

    -- Step 3: apply global defaults
 if type(opts.global) == "table" then
 MergeTable(raw.global, opts.global)
 end

    -- Step 3b: apply char defaults for current character
    if type(opts.char) == "table" then
        local key = db._charKey
        if type(raw.char[key]) ~= "table" then
            raw.char[key] = {}
        end
        MergeTable(raw.char[key], opts.char)
    end

    -- Step 4: ensure the Default profile exists
    EnsureDefault(db)

    -- Step 5: pick the active profile (last-used, or Default)
    local active = raw.activeProfile
    if not active or not raw.profiles[active] then
        active = PROTECTED_PROFILE
    end
    raw.activeProfile = active
    raw.profiles[active].currentProfile = active
    FillDefaults(db, raw.profiles[active])

    -- Step 6: fire the initial onSwitch callback (used by consumers for UI wiring)
    if opts.onSwitch then NotifySwitch(db) end

    -- Step 6b: profileIsGlobal consumers capture db.global once (e.g.
    -- MySettings = db.global). Return a live view proxy instead of the
    -- raw profile table so captured references keep routing to the active
    -- profile across SavedVariables adoption and profile switches.
    if db._profileIsGlobal then
        local viewMT = {}
        viewMT.__index = function(_, key)
            local profile = ActiveProfile(db)
            local val = profile and profile[key]
            if val ~= nil then return val end
            return db._defaults and db._defaults[key]
        end
        viewMT.__newindex = function(_, key, value)
            local profile = ActiveProfile(db)
            if profile then profile[key] = value end
        end
        db._globalView = setmetatable({}, viewMT)
    end

    RGX._databases = RGX._databases or {}
    RGX._databases[#RGX._databases + 1] = db

    return db
end

-- Safety net: adopt every constructed database once SavedVariables for all
-- addons are guaranteed loaded. Consumers normally adopt earlier in their
-- own ADDON_LOADED (db:Adopt()); this catches anything that did not.
function RGX:AdoptDatabases()
    local list = self._databases
    if type(list) ~= "table" then return end
    for i = 1, #list do
        local db = list[i]
        if type(db) == "table" and type(db.Adopt) == "function" then
            local ok, err = pcall(db.Adopt, db)
            if not ok then
                self:Error("DB adopt error: " .. tostring(err))
            end
        end
    end
end

-- Backward-compat wrapper: same as NewDatabase but with opts.profile/{defaults} naming.
--   local handle = RGX:OpenDB("MyAddonDB", {
--       profile  = { enabled = true },
--       global   = { installedVersion = "1.0" },
--       onSwitch = function(name, profile) end,
--   })
function RGX:OpenDB(globalName, opts)
    opts = opts or {}
    return RGX:NewDatabase(globalName, opts.profile or opts.defaults, {
        global   = opts.global,
        char     = opts.char,
        profileIsGlobal = opts.profileIsGlobal,
        legacyFlat = opts.legacyFlat,
        onSwitch = opts.onSwitch,
    })
end
