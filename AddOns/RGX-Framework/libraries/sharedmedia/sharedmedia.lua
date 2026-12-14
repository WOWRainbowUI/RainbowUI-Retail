--=====================================================================================
-- RGX-Framework | RGXSharedMedia
-- Multi-type media registry with external-addon scanner.
-- RGX's own media registry.
--
-- Supported media types (extensible):
--   "sound"      - .ogg / .mp3 / .wav files
--   "statusbar"  - texture paths for status bars
--   "font"       - font file paths
--
-- Public API (see bottom of file for summary):
--   SM:Register(mediaType, name, path, opts)
--   SM:RegisterPack(mediaType, packName, entries)
--   SM:RegisterSoundPack(packName, entries)          -- convenience
--   SM:RegisterStatusBarPack(packName, entries)      -- convenience
--   SM:RegisterStatusBar(name, path, opts)           -- convenience
--   SM:RegisterFontPack(packName, entries)           -- convenience
--   SM:RegisterFont(name, path, opts)                -- convenience
--   SM:Fetch(mediaType, id)                          -- direct key lookup
--   SM:Find(mediaType, name)                         -- search by display name
--   SM:List(mediaType)                               -- sorted array of all entries
--   SM:ListPacks(mediaType)                          -- sorted array of pack names
--   SM:Scan()                                        -- trigger full re-scan
--   SM:QueueScan(delay)                              -- deduped delayed scan
--   SM:RegisterProvider(addonNameOrTable)            -- opt in to a foreign addon's export helpers
--=====================================================================================

local addonName, RGX = ...

local SM = {}

-- Per-type storage
-- registry[mediaType][id] = { id, name, path, packName, packId, isBridge }
SM.registry = {}

-- packs[mediaType][packId] = { name = packName, count = N }
SM.packs = {}

-- Dedup: path already seen per type
SM._seenPaths = {}

-- Scanner state
SM._pendingScan  = false
SM._pendingFullScan = false
SM._didGenericScan = false

-- AddOn folders whose sounds must NOT be bridged by the generic scan. A consumer
-- that manages its own media (registers its bundled/user sounds directly) excludes
-- its folder so the generic addon-global crawl does not re-discover and duplicate
-- those paths. Keyed by lowercased folder name. The framework's own folder is
-- always excluded.
SM.excludedFolders = SM.excludedFolders or { ["rgx-framework"] = true }

-- Explicit providers. Reading another addon's data tables is automatic, but
-- calling its public export helpers (an initializer such as ScanSoundFiles, or
-- a List/AuraSound catalog pair) is opt-in here: a scan only calls functions
-- on an AddOn the consumer registered.
SM._providerNames = SM._providerNames or {}
SM._providerTables = SM._providerTables or {}

-- ── Constants ─────────────────────────────────────────────────────────────────

local MAX_SOUNDS_PER_SCAN   = 3000
local MAX_TABLES_PER_SOURCE = 1500
local MAX_SCAN_DEPTH        = 8
local MAX_PROVIDER_TABLES   = 128

local IGNORED_GLOBALS = {
    ["_G"] = true, ["RGXFramework"] = true, ["RGXSharedMedia"] = true,
    ["math"] = true, ["string"] = true, ["table"] = true,
    ["coroutine"] = true, ["debug"] = true, ["bit"] = true,
    ["bit32"] = true, ["utf8"] = true, ["io"] = true,
    ["os"] = true, ["package"] = true,
}

-- ── Local utilities ───────────────────────────────────────────────────────────

local function SafeUnpack(t)
    return (unpack or table.unpack)(t)
end

local function NormalizePath(path)
    if type(path) ~= "string" then return nil end
    local ok, normalized = pcall(string.gsub, path, "/", "\\")
    return ok and type(normalized) == "string" and normalized or nil
end

-- FileDataIDs are assets, not filenames. Keep their type through registry,
-- dedup and playback; never turn an ID into an invented file path.
local function AssetKey(asset)
    if type(asset) == "string" then return string.lower(asset) end
    if type(asset) == "number" and asset > 0 and asset < math.huge
        and asset == math.floor(asset) then return asset end
end

local function IsAudioPath(path)
    local p = NormalizePath(path)
    if not p then return false end
    local lower = string.lower(p)
    if not string.find(lower, "interface\\addons\\", 1, true) then return false end
    return string.match(lower, "%.ogg$") or string.match(lower, "%.mp3$") or string.match(lower, "%.wav$")
end

local function ExtractAddonFolder(path)
    local p = NormalizePath(path)
    if not p then return "SharedMedia" end
    local folder = string.match(p, "[Ii]nterface\\[Aa]dd[oO]ns\\([^\\]+)")
    return (folder and folder ~= "") and folder or "SharedMedia"
end

local function FileNameFromPath(path)
    local p = NormalizePath(path) or path
    return string.match(p, "([^\\]+)%.[^%.]+$") or p
end

local function HashString(s)
    local hash = 5381
    for i = 1, #s do
        hash = (hash * 33 + string.byte(s, i)) % 4294967295
    end
    return hash
end

local function IsAddonLoaded(name)
    if type(name) ~= "string" or name == "" then return false end
    if C_AddOns and C_AddOns.IsAddOnLoaded then
        local ok, loaded = pcall(C_AddOns.IsAddOnLoaded, name)
        return ok and loaded == true
    elseif IsAddOnLoaded then
        local ok, loaded = pcall(IsAddOnLoaded, name)
        return ok and loaded == true
    end
    return false
end

local function GetAddonCount()
    if C_AddOns and C_AddOns.GetNumAddOns then return C_AddOns.GetNumAddOns() end
    if GetNumAddOns then return GetNumAddOns() end
    return 0
end

local function GetAddonMetadata(index, key)
    if C_AddOns and C_AddOns.GetAddOnMetadata then
        local ok, v = pcall(C_AddOns.GetAddOnMetadata, index, key)
        return ok and v or nil
    elseif GetAddOnMetadata then
        local ok, v = pcall(GetAddOnMetadata, index, key)
        return ok and v or nil
    end
end

local function ShouldIgnoreGlobal(name)
    if type(name) ~= "string" then return true end
    if IGNORED_GLOBALS[name] then return true end
    return string.match(name, "^C_%u")
        or string.match(name, "^Enum")
        or string.match(name, "^LE_")
        or string.match(name, "^SLASH_")
        or string.match(name, "^BINDING_")
        or string.match(name, "^CHAT_")
        or string.match(name, "^ERR_")
        or string.match(name, "^ITEM_")
end

local function IsLikelySoundContainer(name)
    if type(name) ~= "string" or name == "" then return false end
    local lower = string.lower(name)
    return string.find(lower, "sound",  1, true)
        or string.find(lower, "media",  1, true)
        or string.find(lower, "pack",   1, true)
        or string.find(lower, "audio",  1, true)
        or string.find(lower, "voice",  1, true)
        or string.find(lower, "music",  1, true)
end

local function IsLikelyMediaProvider(name)
    if type(name) ~= "string" or name == "" then return false end
    local lower = string.lower(name)
    return string.find(lower, "sharedmedia", 1, true)
        or string.find(lower, "sound",       1, true)
        or string.find(lower, "audio",       1, true)
        or string.find(lower, "voice",       1, true)
        or string.find(lower, "music",       1, true)
        or string.find(lower, "media",       1, true)
        or string.find(lower, "pack",        1, true)
end

local function ForEachSafe(tbl, fn)
    if type(tbl) ~= "table" then return end
    local key = nil
    while true do
        local ok, nextKey, nextVal = pcall(next, tbl, key)
        if not ok then return end
        if nextKey == nil then return end
        if fn(nextKey, nextVal) == false then return end
        key = nextKey
    end
end

-- ── Registry core ─────────────────────────────────────────────────────────────

local function EnsureType(self, mediaType)
    if not self.registry[mediaType]  then self.registry[mediaType]  = {} end
    if not self.packs[mediaType]     then self.packs[mediaType]     = {} end
    if not self._seenPaths[mediaType] then self._seenPaths[mediaType] = {} end
end

-- Internal: register a single entry, returns true if newly added
function SM:_Put(mediaType, id, name, path, packId, packName, isBridge, scanSource)
    EnsureType(self, mediaType)

    local lowerPath = AssetKey(path)
    if not lowerPath then return false end
    if self._seenPaths[mediaType][lowerPath] then return false end
    local entry = {
        id       = id,
        name     = name,
        path     = path,
        packId   = packId,
        packName = packName,
        isBridge = isBridge or false,
        scanSource = scanSource,
    }
    self.registry[mediaType][id] = entry
    self._seenPaths[mediaType][lowerPath] = entry

    if packId then
        self.packs[mediaType][packId] = self.packs[mediaType][packId]
            or { name = packName or packId, count = 0 }
        self.packs[mediaType][packId].count = self.packs[mediaType][packId].count + 1
    end

    return true
end

-- ── Public registration API ───────────────────────────────────────────────────

-- Register a single media entry.
-- opts: { packName, packId, isBridge }
function SM:Register(mediaType, name, path, opts)
    if type(mediaType) ~= "string" or type(name) ~= "string"
        or (type(path) ~= "string" and not (mediaType == "sound" and AssetKey(path))) then
        return false
    end

    opts = opts or {}
    local packId   = opts.packId   or opts.packName or "custom"
    local packName = opts.packName or packId
    local id = string.format("%s:%s", string.lower(packId), string.lower(name))

    return self:_Put(mediaType, id, name, path, packId, packName, opts.isBridge)
end

-- Register a batch of media entries under a named pack.
-- entries can be:
--   { name1 = path1, name2 = path2 }
--   { { name = "Bell", path = "..." }, ... }
--   { path1, path2 }   (auto-named from filename)
function SM:RegisterPack(mediaType, packName, entries)
    if type(mediaType) ~= "string" or type(packName) ~= "string" then return 0 end
    if type(entries) ~= "table" then return 0 end

    local registered = 0
    ForEachSafe(entries, function(key, value)
        local name, path

        if type(value) == "string" or (mediaType == "sound" and AssetKey(value)) then
            -- { name = path } or { [i] = path }
            path = value
            name = type(key) == "string" and key
                or (type(value) == "number" and tostring(value) or FileNameFromPath(value))
        elseif type(value) == "table" then
            -- { { name = "...", path = "..." } }
            path = value.path or value.file or value.sound
            name = value.name or (path and (type(path) == "number" and tostring(path) or FileNameFromPath(path)))
        end

        if AssetKey(path) and type(name) == "string" then
            local normalizedPath = NormalizePath(path) or path
            if self:Register(mediaType, name, normalizedPath, { packName = packName }) then
                registered = registered + 1
            end
        end
    end)

    return registered
end

-- Convenience: register a sound pack
function SM:RegisterSoundPack(packName, entries)
    return self:RegisterPack("sound", packName, entries)
end

-- Convenience: register a statusbar texture pack
function SM:RegisterStatusBarPack(packName, entries)
    return self:RegisterPack("statusbar", packName, entries)
end

-- Convenience: register a single statusbar texture.
-- Returns true if newly added, false on duplicate path.
function SM:RegisterStatusBar(name, path, opts)
    return self:Register("statusbar", name, path, opts)
end

-- Convenience: register a font pack
function SM:RegisterFontPack(packName, entries)
    return self:RegisterPack("font", packName, entries)
end

-- Convenience: register a single font.
-- Returns true if newly added, false on duplicate path.
function SM:RegisterFont(name, path, opts)
    return self:Register("font", name, path, opts)
end

-- ── Lookup API ────────────────────────────────────────────────────────────────

-- Get entry by generated id (fastest)
function SM:Fetch(mediaType, id)
    local t = self.registry[mediaType]
    return t and t[id]
end

-- Search by display name (O(n) — use for UI pickers, not hot paths)
function SM:Find(mediaType, name)
    local t = self.registry[mediaType]
    if not t then return nil end
    local lower = string.lower(name)
    for _, entry in pairs(t) do
        if string.lower(entry.name) == lower then
            return entry
        end
    end
    return nil
end

-- Returns a sorted array of all entries for a media type
-- Filter: { packId = "..." } to restrict by pack
function SM:List(mediaType, filter)
    local t = self.registry[mediaType]
    if not t then return {} end

    local result = {}
    for _, entry in pairs(t) do
        if not filter or not filter.packId or entry.packId == filter.packId then
            table.insert(result, entry)
        end
    end
    table.sort(result, function(a, b)
        local pa = string.lower(a.packName or "")
        local pb = string.lower(b.packName or "")
        if pa ~= pb then return pa < pb end
        return string.lower(a.name) < string.lower(b.name)
    end)
    return result
end

-- Returns a sorted array of pack descriptors: { id, name, count }
function SM:ListPacks(mediaType)
    local t = self.packs[mediaType]
    if not t then return {} end

    local result = {}
    for packId, packData in pairs(t) do
        table.insert(result, { id = packId, name = packData.name, count = packData.count })
    end
    table.sort(result, function(a, b)
        return string.lower(a.name) < string.lower(b.name)
    end)
    return result
end

-- Returns path string for a media entry, or nil if not found
-- SM:GetPath("sound", "mypack:bell")
function SM:GetPath(mediaType, id)
    local entry = self:Fetch(mediaType, id)
    return entry and entry.path or nil
end

-- ── Sound bridge scanner ──────────────────────────────────────────────────────

-- Register a bridge sound path (auto-detected; not persisted)
-- Register an AddOn folder whose sounds should not be bridged by the generic
-- scan. Call this before the generic scan runs (e.g. from a consumer's OnReady).
-- Idempotent. folderName is the AddOn folder name, e.g. "MyAddon".
function SM:ExcludeFolder(folderName)
    if type(folderName) ~= "string" or folderName == "" then return end
    self.excludedFolders[string.lower(folderName)] = true
end

-- Explicitly allow one AddOn's public export helpers to be called during a
-- scan. Pass the AddOn folder name or its public table. Data-only discovery of
-- installed AddOn tables stays automatic; this opt-in covers only function
-- calls into a foreign addon. Idempotent.
function SM:RegisterProvider(provider)
    if type(provider) == "string" and provider ~= "" then
        self._providerNames[string.lower(provider)] = true
        return true
    end
    if type(provider) == "table" then
        self._providerTables[provider] = true
        return true
    end
    return false
end

function SM:_IsExplicitProvider(name, root)
    if self._providerTables[root] then return true end
    return type(name) == "string" and self._providerNames[string.lower(name)] == true
end

function SM:_IsExcludedPath(lowerPath)
    for folder in pairs(self.excludedFolders) do
        if string.find(lowerPath, "interface\\addons\\" .. folder .. "\\", 1, true) then
            return true
        end
    end
    return false
end

-- The pack a found sound belongs to, following the standard sound layout (RGXSound.LAYOUT): an addon's
-- sounds\user\ folder and its <Addon>_Sounds folder are that addon's user sounds, so the player's own files are
-- listed apart from what the addon ships. Anything else is the addon folder's own pack.
function SM:PackNameForPath(path)
    local Sound = RGX and RGX.GetModule and RGX:GetModule("sound") or _G.RGXSound
    if Sound and type(Sound.LayoutGroup) == "function" then
        local addon, group = Sound:LayoutGroup(path)
        if addon and (group == "user" or group == "shared") then return addon .. " User Sounds" end
    end
    return ExtractAddonFolder(path)
end

-- Register the player's own sound files for an addon under its "<Addon> User Sounds" pack, so every addon that lists
-- shared sounds shows them. entries: like RegisterPack ({ name = path } or { { name = , path = } } or { path }).
function SM:RegisterUserSounds(addonName, entries)
    if type(addonName) ~= "string" or addonName == "" then return 0 end
    return self:RegisterPack("sound", addonName .. " User Sounds", entries)
end

function SM:_BridgePath(path, preferredPackName, preferredDisplayName, scanSource, labelPriority)
    local isFileID = type(path) == "number" and AssetKey(path) ~= nil
    if not isFileID and not IsAudioPath(path) then return false end

    local normalizedPath = isFileID and path or NormalizePath(path)
    local lowerPath = AssetKey(normalizedPath)

    -- Skip loose user-custom paths (bare Interface\AddOns\file.ogg)
    if not isFileID then
        if string.match(lowerPath, "^interface\\addons\\[^\\]+%.[^\\]+$") then return false end
        if string.match(lowerPath, "^interface\\addons\\sounds\\[^\\]+%.[^\\]+$") then return false end

        -- Skip consumer-owned folders (they manage their own media directly)
        if self:_IsExcludedPath(lowerPath) then return false end
    end

    -- A pooled external registry does not retain originating-addon provenance
    -- for client IDs. Say so instead of guessing a pack from its display name.
    local packName = preferredPackName
        or (isFileID and "External Media" or self:PackNameForPath(normalizedPath))
    local lowerPack = string.lower(packName)

    local displayName = preferredDisplayName
        or (isFileID and tostring(path) or FileNameFromPath(normalizedPath))
    local id = string.format("bridge:%s:%08x", string.gsub(lowerPack, "[^%w]", "_"),
        HashString(isFileID and ("fileid:" .. tostring(path)) or lowerPath))

    local existing = self._seenPaths.sound and self._seenPaths.sound[lowerPath]
    if type(existing) == "table" and existing.isBridge and preferredDisplayName
        and (labelPriority or 0) > (existing.labelPriority or 0) then
        -- An explicit provider label is richer than a generic filename. Keep
        -- it after full scans too, without duplicating the asset or changing a
        -- direct consumer registration. A resolved catalog also supplies its
        -- own pack identity, which a generic path crawl cannot infer.
        if preferredPackName and existing.packId ~= packName then
            self.registry.sound[existing.id] = nil
            local oldPack = self.packs.sound[existing.packId]
            if oldPack then oldPack.count = oldPack.count - 1 end
            self._seenPaths.sound[lowerPath] = nil
        else
            existing.name = preferredDisplayName
            existing.labelPriority = labelPriority
            return false
        end
    end
    local added = self:_Put("sound", id, displayName, normalizedPath, packName, packName, true, scanSource)
    if added then self.registry.sound[id].labelPriority = labelPriority end
    return added
end

-- Collect audio paths from a value recursively
local function CollectAudioPaths(value, found, visited, state, depth)
    if state.total >= MAX_SOUNDS_PER_SCAN then return end

    local vtype = type(value)

    if vtype == "string" then
        if IsAudioPath(value) then
            local p = NormalizePath(value)
            local lp = string.lower(p)
            if not found[lp] then
                found[lp] = p
                state.total = state.total + 1
            end
        end
        return
    end

    if vtype ~= "table" or depth > MAX_SCAN_DEPTH then return end
    if visited[value] then return end
    if state.tables >= (state.tableLimit or MAX_TABLES_PER_SOURCE) then return end
    if state.entryLimit and (state.entries or 0) >= state.entryLimit then return end

    visited[value] = true
    state.tables = state.tables + 1

    if state.labels then
        local asset = rawget(value, "path") or rawget(value, "file") or rawget(value, "soundFileName")
        local label = rawget(value, "name") or rawget(value, "label")
        if IsAudioPath(asset) and type(label) == "string" then
            state.labels[AssetKey(NormalizePath(asset))] = label
        end
    end

    ForEachSafe(value, function(k, v)
        if state.entryLimit and (state.entries or 0) >= state.entryLimit then return false end
        state.entries = (state.entries or 0) + 1
        if type(k) == "string" and IsAudioPath(k) then
            local p = NormalizePath(k)
            local lp = string.lower(p)
            if not found[lp] then
                found[lp] = p
                state.total = state.total + 1
            end
        end
        CollectAudioPaths(v, found, visited, state, depth + 1)
        if state.total >= MAX_SOUNDS_PER_SCAN then return false end
        if state.entryLimit and state.entries >= state.entryLimit then return false end
    end)
end

-- Bounded discovery over loaded addon roots and public export protocols, not
-- a whole-_G crawl. No pack-name allowlist and no filesystem/path guessing.
-- Reading exported data is automatic; calling a foreign addon's helper
-- functions requires SM:RegisterProvider.
local function ScanProviders(self)
    local count = 0
    local function bridge(asset, pack, label, priority)
        if count < MAX_SOUNDS_PER_SCAN and self:_BridgePath(asset, pack, label, "provider", priority) then
            count = count + 1
        end
    end

    -- Interoperate with an already-installed registry. RGX neither embeds nor
    -- requires it; reads use its public HashTable, never its private tables.
    local stub, external = _G.LibStub, nil
    if type(stub) == "table" and type(rawget(stub, "GetLibrary")) == "function" then
        local ok, lib = pcall(stub.GetLibrary, stub, "LibSharedMedia-3.0", true)
        if ok and type(lib) == "table" then external = lib end
    elseif type(stub) == "function" then
        local ok, lib = pcall(stub, "LibSharedMedia-3.0", true)
        if ok and type(lib) == "table" then external = lib end
    end
    if external and type(rawget(external, "HashTable")) == "function" then
        local ok, sounds = pcall(external.HashTable, external, "sound")
        if ok then
            local examined = 0
            ForEachSafe(sounds, function(label, asset)
                examined = examined + 1
                if type(label) == "string" then bridge(asset, nil, label, 2) end
                if examined >= MAX_SOUNDS_PER_SCAN then return false end
            end)
        end
        if self._externalMediaLibrary ~= external
            and type(rawget(external, "RegisterCallback")) == "function" then
            local registered = pcall(external.RegisterCallback, self, "LibSharedMedia_Registered",
                function(_, mediaType)
                    if mediaType == "sound" then self:QueueScan(0.05, false) end
                end)
            if registered then self._externalMediaLibrary = external end
        end
    end

    local countOK, addonCount = pcall(GetAddonCount)
    if not countOK or type(addonCount) ~= "number" then return count end
    local getInfo = C_AddOns and C_AddOns.GetAddOnInfo or GetAddOnInfo
    if type(getInfo) ~= "function" then return count end
    local roots = {}
    for index = 1, addonCount do
        local ok, info = pcall(getInfo, index)
        local name = ok and (type(info) == "table" and rawget(info, "name") or info)
        if type(name) == "string" and not ShouldIgnoreGlobal(name) and IsAddonLoaded(name) then
            local candidate = rawget(_G, name)
                or rawget(_G, string.gsub(name, "[^%w_]", "_"))
            if type(candidate) == "table" then
                roots[#roots + 1] = candidate
                -- Public export helpers are foreign function calls: only an
                -- explicitly registered provider opts into them.
                if self:_IsExplicitProvider(name, candidate) then
                    -- Some providers publish a lazy soundFiles export. Use their
                    -- public initializer instead of reconstructing their private
                    -- filenames or making the player open that addon's browser.
                    local initialize = rawget(candidate, "ScanSoundFiles")
                    local soundFiles = rawget(candidate, "soundFiles")
                    if type(initialize) == "function" and type(soundFiles) == "table" and next(soundFiles) == nil then
                        pcall(initialize, candidate)
                    end
                    -- Public catalog/resolver shape: ask for resolved file assets.
                    -- Relative/private catalog strings are deliberately not expanded.
                    local list, resolve = rawget(candidate, "List"), rawget(candidate, "AuraSound")
                    if type(list) == "function" and type(resolve) == "function" then
                        local listed, records = pcall(list, "aura")
                        if listed then
                            local examined = 0
                            ForEachSafe(records, function(_, record)
                                examined = examined + 1
                                if type(record) == "table" then
                                    local key, label = rawget(record, "key"), rawget(record, "label")
                                    if type(key) == "string" and type(label) == "string" then
                                        local resolved, asset = pcall(resolve, key)
                                        if resolved and type(asset) == "table" then
                                            bridge(rawget(asset, "soundFileName") or rawget(asset, "soundFileID"), name, label, 3)
                                        end
                                    end
                                end
                                if examined >= MAX_SOUNDS_PER_SCAN then return false end
                            end)
                        end
                    end
                end
            end
        end
    end

    -- Process declared exports first. An unrelated wide root should not use
    -- up the budget for a later provider's explicitly exported catalog.
    for _, root in ipairs(roots) do
        if count >= MAX_SOUNDS_PER_SCAN then break end
        local found, labels = {}, {}
        CollectAudioPaths(root, found, {}, {
            total = 0, tables = 0, tableLimit = MAX_PROVIDER_TABLES, labels = labels,
            entries = 0, entryLimit = MAX_SOUNDS_PER_SCAN,
        }, 0)
        for _, path in pairs(found) do
            bridge(path, nil, labels[AssetKey(path)], 1)
        end
    end
    return count
end

function SM:_ScanAddonGlobals()
    local found = {}
    local state = { total = 0, tables = 0 }

    -- Scan root tables for loaded addons by name
    if C_AddOns and C_AddOns.GetNumAddOns and C_AddOns.GetAddOnInfo then
        for i = 1, C_AddOns.GetNumAddOns() do
            local info = C_AddOns.GetAddOnInfo(i)
            local name = type(info) == "table" and info.name or info
            if type(name) == "string" then
                local candidate = _G[name]
                    or _G[string.gsub(name, "%-", "_")]
                    or _G[string.gsub(name, "[^%w_]", "_")]
                if type(candidate) == "table" then
                    state.tables = 0
                    CollectAudioPaths(candidate, found, {}, state, 0)
                    if state.total >= MAX_SOUNDS_PER_SCAN then break end
                end
            end
        end
    elseif GetNumAddOns and GetAddOnInfo then
        for i = 1, GetNumAddOns() do
            local name = GetAddOnInfo(i)
            if type(name) == "string" then
                local candidate = _G[name]
                if type(candidate) == "table" then
                    state.tables = 0
                    CollectAudioPaths(candidate, found, {}, state, 0)
                    if state.total >= MAX_SOUNDS_PER_SCAN then break end
                end
            end
        end
    end

    -- Fallback: scan globals whose names suggest sound/media containers
    if state.total < MAX_SOUNDS_PER_SCAN then
        ForEachSafe(_G, function(globalName, globalValue)
            if not ShouldIgnoreGlobal(globalName)
                and IsLikelySoundContainer(globalName)
                and type(globalValue) == "table" then
                state.tables = 0
                CollectAudioPaths(globalValue, found, {}, state, 0)
                if state.total >= MAX_SOUNDS_PER_SCAN then return false end
            end
        end)
    end

    local count = 0
    for _, p in pairs(found) do
        if self:_BridgePath(p, nil, nil, "generic") then count = count + 1 end
    end
    return count
end

-- Wipe bridge-discovered sounds and re-run scanners.
-- includeGeneric=true enables the expensive fallback scan over addon globals.
function SM:Scan(includeGeneric)
    -- Only wipe the categories this pass actually rebuilds: a light scan
    -- rebuilds nothing generic, so wiping generic-scan results there
    -- made every post-login ADDON_LOADED (any name containing "media",
    -- "pack", "sound", ...) erase the full login scan until the next full
    -- scan.
    local wipeOnLightScan = { provider = true }
    local soundReg = self.registry["sound"]
    if soundReg then
        for id, entry in pairs(soundReg) do
            if entry.isBridge
                and (includeGeneric or wipeOnLightScan[entry.scanSource]) then
                soundReg[id] = nil
                if entry.packId and self.packs["sound"] and self.packs["sound"][entry.packId] then
                    self.packs["sound"][entry.packId].count = self.packs["sound"][entry.packId].count - 1
                end
            end
        end
    end
    -- Reset path dedup for sounds so bridge re-registration works, but keep
    -- dedup state for paths still claimed by a live registry entry (e.g.
    -- paths registered directly by consumers). Real bridge ids are
    -- `bridge:<pack>:<hash>`, so the registry must be probed by path, not by
    -- a synthesized id — otherwise every key here is dropped and directly
    -- registered paths can be re-registered after any Scan. One pass builds
    -- a live-path set so the reset stays linear in registry size.
    self._seenPaths["sound"] = self._seenPaths["sound"] or {}
    local livePaths = nil
    if soundReg then
        livePaths = {}
        for _, entry in pairs(soundReg) do
            local key = AssetKey(entry.path)
            if key then livePaths[key] = true end
        end
    end
    for lp, _ in pairs(self._seenPaths["sound"]) do
        if not (livePaths and livePaths[lp]) then
            self._seenPaths["sound"][lp] = nil
        end
    end

    local found = 0
    if includeGeneric then
        found = self:_ScanAddonGlobals()
        self._didGenericScan = true
    end
    found = found + ScanProviders(self)

    RGX:Debug(string.format("[RGXSharedMedia] Scan complete — %d sound(s) found in installed addons", found))

    -- Notify consumers that the sound registry changed so they can re-import
    -- bridge entries and refresh any media pickers. Payload is the media type.
    if type(RGX.SendMessage) == "function" then
        RGX:SendMessage("RGX_SHAREDMEDIA_UPDATED", "sound")
    end
end

function SM:QueueScan(delay, includeGeneric)
  if includeGeneric then
    self._pendingFullScan = true
  end

  if self._pendingScan then return end
  self._pendingScan = true

  local function run()
    self._pendingScan = false
    local runFullScan = self._pendingFullScan == true
    self._pendingFullScan = false

    local ok, err = pcall(function()
      self:Scan(runFullScan)
    end)
    if not ok then
      RGX:Debug("[RGXSharedMedia] Scan error: " .. tostring(err))
    end
  end

  -- Prefer RGX timer API for framework budget/diagnostics
  if RGX and type(RGX.After) == "function" then
    RGX:After(delay or 0, run, "SharedMedia:QueueScan")
  elseif C_Timer and C_Timer.After then
    C_Timer.After(delay or 0, run)
  else
    run()
  end
end

-- ── Event handling ────────────────────────────────────────────────────────────

function SM:OnAddonLoaded(name)
    if type(name) == "string" then
        self:QueueScan(0.25, false)
    end
end

function SM:OnPlayerLogin()
    if RGX.isForever then self:QueueScan(0.10, false) end
    if not self._didGenericScan then
        if RGX.isForever then
            -- The generic global crawl causes a visible startup hitch on the
            -- Forever beta client; SM:Scan(true) runs it on demand.
            self._didGenericScan = true
            return
        end
        self:QueueScan(2.0, true)
    end
end

-- ── Init ──────────────────────────────────────────────────────────────────────

function SM:Init()
    RGX:RegisterEvent("ADDON_LOADED", function(_, name)
        SM:OnAddonLoaded(name)
    end)

    RGX:RegisterEvent("PLAYER_LOGIN", function()
        SM:OnPlayerLogin()
    end)

    -- Run a cheap early scan first. The slow generic global scan can wait
    -- until PLAYER_LOGIN, after the UI has settled.
    self:QueueScan(0.10, false)
end

-- ── Wire into framework ───────────────────────────────────────────────────────

_G.RGXSharedMedia = SM
RGX:RegisterModule("sharedmedia", SM, { category = "library" })
