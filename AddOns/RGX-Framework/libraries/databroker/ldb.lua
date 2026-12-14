--=====================================================================================
-- RGX-Framework | RGXDataBroker LibDataBroker-1.1 bridge
--
-- Optional two-way bridge between the native RGX registry and the real
-- LibDataBroker-1.1 when that library is already installed through LibStub.
--
-- The framework never creates LibStub, never publishes a library ID and never
-- vendors LibDataBroker. With the library absent, loading this file is inert.
--
-- Public API (RGXDataBroker):
--   DB:EnableLDBBridge()     -- detect LDB, import/export and mirror from now on
--   DB:IsLDBBridgeActive()   -- true once the real library is bridged
--
-- Behaviour:
--   * RGX objects created before or after activation appear in LDB displays.
--   * LDB objects created before or after activation appear in the RGX registry.
--   * Attribute writes are mirrored both ways. A re-registration writes through
--     the existing object, so observers still see one identity.
--   * A name already owned by both registries before activation is never
--     bridged; the bridge leaves both objects untouched and logs once.
--=====================================================================================

local addonName, RGX = ...

local DB = RGX:GetDataBroker()
if not DB then return end

local Bridge = {
    active = false,
    lib = nil,
    origin = {},   -- name -> "rgx" | "ldb"
    skipped = {},  -- name -> true when both registries already owned the name
    busy = false,  -- loop guard for mirrored writes
}
DB._ldbBridge = Bridge

local function Debug(message)
    if type(RGX.Debug) == "function" then
        pcall(RGX.Debug, RGX, "[RGXDataBroker] " .. message)
    end
end

local function GetLDB()
    local stub = _G.LibStub
    if type(stub) ~= "table" then return nil end

    local ok, lib
    if type(stub.GetLibrary) == "function" then
        ok, lib = pcall(stub.GetLibrary, stub, "LibDataBroker-1.1", true)
    else
        ok, lib = pcall(stub, "LibDataBroker-1.1", true)
    end
    if not ok or type(lib) ~= "table" then return nil end
    if type(lib.NewDataObject) ~= "function"
        or type(lib.GetDataObjectByName) ~= "function" then
        return nil
    end
    return lib
end

-- LibDataBroker keeps attributes outside the returned proxy; its own pairs()
-- helper is the supported way to read them under Lua 5.1.
local function ReadAttributes(name)
    local lib = Bridge.lib
    if type(lib.pairs) ~= "function" then return nil end
    local attrs = {}
    local ok = pcall(function()
        for key, value in lib:pairs(name) do
            attrs[key] = value
        end
    end)
    if not ok then return nil end
    return attrs
end

local function Export(name)
    local lib = Bridge.lib
    if not lib or Bridge.busy then return false end
    if Bridge.origin[name] or Bridge.skipped[name] then return false end

    local raw = DB._raw[name]
    if type(raw) ~= "table" then return false end

    if lib:GetDataObjectByName(name) then
        -- The name is already owned by another producer; mirroring would make
        -- two unrelated objects share one global name.
        Bridge.skipped[name] = true
        Debug("LDB name already owned, not bridging: " .. tostring(name))
        return false
    end

    local attrs = {}
    for key, value in pairs(raw) do attrs[key] = value end

    -- LibDataBroker fires DataObjectCreated from inside NewDataObject. Keep the
    -- loop guard set so that announcement is not mistaken for a third-party
    -- object and imported back over the RGX original.
    Bridge.busy = true
    local ok, object = pcall(lib.NewDataObject, lib, name, attrs)
    Bridge.busy = false
    if not ok or not object then
        Debug("LDB export failed for " .. tostring(name) .. ": " .. tostring(object))
        return false
    end

    Bridge.origin[name] = "rgx"
    return true
end

local function Import(name)
    local lib = Bridge.lib
    if not lib or Bridge.busy then return false end
    if Bridge.origin[name] or Bridge.skipped[name] then return false end

    if DB:GetDataObject(name) then
        -- RGX already owns this name; do not replace or wrap it.
        Bridge.skipped[name] = true
        Debug("RGX name already owned, not bridging: " .. tostring(name))
        return false
    end

    local attrs = ReadAttributes(name)
    if not attrs then
        Debug("LDB object could not be read: " .. tostring(name))
        return false
    end

    Bridge.busy = true
    local ok, proxy = pcall(DB.NewDataObject, DB, name, attrs)
    Bridge.busy = false
    if not ok or not proxy then
        Debug("RGX import failed for " .. tostring(name) .. ": " .. tostring(proxy))
        return false
    end

    Bridge.origin[name] = "ldb"
    return true
end

local function MirrorToLDB(name, key, value)
    local lib = Bridge.lib
    local object = lib and lib:GetDataObjectByName(name)
    if not object then return end
    Bridge.busy = true
    local ok, err = pcall(function() object[key] = value end)
    Bridge.busy = false
    if not ok then
        Debug("LDB mirror failed for " .. tostring(name) .. "." .. tostring(key) .. ": " .. tostring(err))
    end
end

local function MirrorToRGX(name, key, value)
    local proxy = DB:GetDataObject(name)
    if not proxy then return end
    Bridge.busy = true
    local ok, err = pcall(function() proxy[key] = value end)
    Bridge.busy = false
    if not ok then
        Debug("RGX mirror failed for " .. tostring(name) .. "." .. tostring(key) .. ": " .. tostring(err))
    end
end

-- CallbackHandler's method-name registration calls self[method](self, ...) with
-- the Fire arguments only; the event name is not part of the payload.
function Bridge:OnLDBDataObjectCreated(name, object)
    if self.busy then return end
    Import(name)
end

function Bridge:OnLDBAttributeChanged(name, key, value, object)
    if self.busy then return end
    if not self.origin[name] then
        -- Older producers can write an object that was never announced; import
        -- it on first use instead of dropping the change.
        if not DB:GetDataObject(name) then
            Import(name)
        end
        if not self.origin[name] then return end
    end
    MirrorToRGX(name, key, value)
end

function Bridge:OnRGXAttributeChanged(name, key, value)
    if self.busy or not self.origin[name] then return end
    MirrorToLDB(name, key, value)
end

function DB:EnableLDBBridge()
    if Bridge.active then return true end

    local lib = GetLDB()
    if not lib then return false end

    if type(lib.RegisterCallback) ~= "function" then
        Debug("LDB has no callback registry; bridge not enabled")
        return false
    end

    Bridge.lib = lib
    local ok = pcall(function()
        lib.RegisterCallback(Bridge, "LibDataBroker_DataObjectCreated", "OnLDBDataObjectCreated")
        lib.RegisterCallback(Bridge, "LibDataBroker_AttributeChanged", "OnLDBAttributeChanged")
    end)
    if not ok then
        Bridge.lib = nil
        Debug("LDB callback registration failed; bridge not enabled")
        return false
    end

    Bridge.active = true

    -- Import objects that existed before the bridge.
    if type(lib.DataObjectIterator) == "function" then
        for name in lib:DataObjectIterator() do Import(name) end
    end

    -- Export objects that existed before the bridge, and keep watching.
    DB:OnNewDataObject(function(name) Export(name) end)
    DB:OnAttributeChanged(function(name, key, value)
        Bridge:OnRGXAttributeChanged(name, key, value)
    end)

    return true
end

function DB:IsLDBBridgeActive()
    return Bridge.active
end

-- If the library is already loaded, bridge immediately. Otherwise retry once
-- the UI has finished loading, when optional standalone libraries are present.
DB:EnableLDBBridge()

RGX:RegisterEvent("PLAYER_LOGIN", function()
    DB:EnableLDBBridge()
end)
