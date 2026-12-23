-- Imitación mínima del API de WoW para probar el addon fuera del juego.
-- No dibuja nada: guarda lo que el addon pide (textos, tamaños, scripts,
-- eventos) para que los tests lo comprueben. Un método que no está aquí no
-- hace nada y devuelve nil, así que el addon carga aunque use más API.
WOW = { printed = {}, timers = {}, locale = WOW_LOCALE or "enUS", now = 1700000000 }

unpack = unpack or table.unpack
tinsert, tremove = table.insert, table.remove
strlower, strupper, strfind, strsub, format = string.lower, string.upper, string.find, string.sub, string.format
function strtrim(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
function strsplit(sep, s)
    local out = {}
    for piece in (s .. sep):gmatch("(.-)" .. sep:gsub("%p", "%%%0")) do out[#out + 1] = piece end
    return unpack(out)
end
function wipe(t) for k in pairs(t) do t[k] = nil end return t end
function GetLocale() return WOW.locale end
function GetServerTime() return WOW.now end
function InCombatLockdown() return false end
BackdropTemplateMixin = {}
UISpecialFrames = {}
SlashCmdList = {}
C_Timer = {
    After = function(seconds, fn) table.insert(WOW.timers, { at = WOW.now + seconds, fn = fn }) end,
}

-- Avanza el reloj y ejecuta los temporizadores que toquen (sobre una copia de
-- la lista, porque un temporizador puede programar otro).
function WOW.advance(seconds)
    WOW.now = WOW.now + (seconds or 0)
    local due, keep = {}, {}
    for _, t in ipairs(WOW.timers) do
        if t.at <= WOW.now then due[#due + 1] = t else keep[#keep + 1] = t end
    end
    WOW.timers = keep
    for _, t in ipairs(due) do t.fn() end
end

------------------------------------------------------------------------
-- Marcos, texturas y textos
------------------------------------------------------------------------

local Object = {}
local function noop() end
-- Los métodos (empiezan por mayúscula) que no están aquí no hacen nada; los
-- campos que no existen son nil, como en una tabla normal.
local mt = { __index = function(_, k)
    return Object[k] or (type(k) == "string" and k:match("^%u") and noop) or nil
end }
local registry = {} -- evento -> marcos que lo escuchan

local function New(kind, parent)
    local o = setmetatable({ kind = kind, parent = parent, children = {}, scripts = {}, hooks = {}, shown = true,
        width = 0, height = 0, points = {}, events = {}, level = parent and (parent.level or 0) + 1 or 0 }, mt)
    if parent and parent.children then table.insert(parent.children, o) end
    return o
end

function Object:SetScript(name, fn) self.scripts[name] = fn end
function Object:GetScript(name) return self.scripts[name] end
function Object:HookScript(name, fn)
    self.hooks[name] = self.hooks[name] or {}
    table.insert(self.hooks[name], fn)
end
function Object:Fire(name, ...)
    if self.scripts[name] then self.scripts[name](self, ...) end
    for _, fn in ipairs(self.hooks[name] or {}) do fn(self, ...) end
end
function Object:Show()
    if self.shown then return end
    self.shown = true
    self:Fire("OnShow")
end
function Object:Hide()
    if not self.shown then return end
    self.shown = false
    self:Fire("OnHide")
end
function Object:SetShown(v) if v then self:Show() else self:Hide() end end
function Object:IsShown() return self.shown end
function Object:IsVisible()
    local o = self
    while o do
        if not o.shown then return false end
        o = o.parent
    end
    return true
end
function Object:SetSize(w, h)
    self.width, self.height = w, h
    self:Fire("OnSizeChanged", w, h)
end
function Object:SetWidth(w) self:SetSize(w, self.height) end
function Object:SetHeight(h) self:SetSize(self.width, h) end
function Object:GetWidth() return self.width end
function Object:GetHeight() return self.height end
function Object:GetSize() return self.width, self.height end
function Object:SetPoint(...) table.insert(self.points, { ... }) end
function Object:ClearAllPoints() self.points = {} end
function Object:GetPoint()
    local p = self.points[1] or { "CENTER" }
    return p[1], UIParent, p[1], 0, 0
end
function Object:GetParent() return self.parent end
function Object:GetFrameLevel() return self.level end
function Object:SetFrameLevel(l) self.level = l end
function Object:SetText(t) self.text = t end
function Object:GetText() return self.text end
function Object:GetStringWidth() return #(self.text or "") * 6 end
function Object:SetTexture(t) self.texture = t end
function Object:GetTexture() return self.texture end
function Object:SetChecked(v) self.checked = v and true or false end
function Object:GetChecked() return self.checked end
function Object:SetFocus() self.focused = true end
function Object:ClearFocus()
    if not self.focused then return end
    self.focused = false
    self:Fire("OnEditFocusLost")
end
function Object:HasFocus() return self.focused end
function Object:Click(button) self:Fire("OnClick", button or "LeftButton") end
function Object:CreateTexture() return New("Texture", self) end
function Object:CreateFontString() return New("FontString", self) end
function Object:CreateAnimationGroup()
    local g = New("AnimationGroup", self)
    g.CreateAnimation = function() return New("Animation", g) end
    g.Play = function() g.playing = true end
    g.Stop = function() g.playing = false end
    g.IsPlaying = function() return g.playing end
    return g
end
for _, which in ipairs({ "Normal", "Highlight", "Pushed", "Disabled" }) do
    Object["Set" .. which .. "Texture"] = function(self, t)
        self["tex" .. which] = self["tex" .. which] or New("Texture", self)
        self["tex" .. which].texture = t
    end
    Object["Get" .. which .. "Texture"] = function(self) return self["tex" .. which] end
end
function Object:RegisterEvent(e)
    self.events[e] = true
    registry[e] = registry[e] or {}
    registry[e][self] = true
end
function Object:UnregisterEvent(e)
    self.events[e] = nil
    if registry[e] then registry[e][self] = nil end
end
function Object:UnregisterAllEvents()
    for e in pairs(self.events) do self:UnregisterEvent(e) end
end
function Object:IsEventRegistered(e) return self.events[e] == true end

UIParent = New("Frame")
Minimap = New("Frame", UIParent)
GameTooltip = New("GameTooltip", UIParent)

function CreateFrame(kind, name, parent)
    local f = New(kind, parent)
    if name then _G[name] = f end
    return f
end

DEFAULT_CHAT_FRAME = { AddMessage = function(_, msg) table.insert(WOW.printed, msg) end }

------------------------------------------------------------------------
-- Ayudas para los tests
------------------------------------------------------------------------

-- Lanza un evento a todos los marcos que lo escuchan.
function WOW.fire(event, ...)
    local list = {}
    for f in pairs(registry[event] or {}) do list[#list + 1] = f end
    for _, f in ipairs(list) do
        if f.scripts.OnEvent then f.scripts.OnEvent(f, event, ...) end
    end
end

-- Ejecuta un comando de chat ("/comando", "argumentos").
function WOW.slash(command, msg)
    for key, fn in pairs(SlashCmdList) do
        local i = 1
        while _G["SLASH_" .. key .. i] do
            if _G["SLASH_" .. key .. i] == command then return fn(msg or "") end
            i = i + 1
        end
    end
    error("no hay ningún comando " .. command)
end

-- Último mensaje del chat, sin colores.
function WOW.lastPrint()
    local msg = WOW.printed[#WOW.printed]
    return msg and (msg:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))
end

-- Busca entre los descendientes de un marco (texturas y textos incluidos) el
-- primero que cumple la condición.
function WOW.find(root, test)
    for _, child in ipairs(root.children or {}) do
        if test(child) then return child end
        local found = WOW.find(child, test)
        if found then return found end
    end
end

------------------------------------------------------------------------
-- Funciones del juego que usan los addons pequeños
------------------------------------------------------------------------

WOW.clock = 1000
function GetTime() return WOW.clock end
do -- el reloj del juego avanza con los temporizadores
    local advance = WOW.advance
    function WOW.advance(seconds)
        WOW.clock = WOW.clock + seconds
        advance(seconds)
    end
end
function InCombatLockdown() return WOW.combat == true end
function IsShiftKeyDown() return WOW.shift == true end
function IsAltKeyDown() return WOW.alt == true end
function IsControlKeyDown() return WOW.ctrl == true end
function issecretvalue(v) return v == WOW.SECRET end
WOW.SECRET = setmetatable({}, { __tostring = function() error("valor secreto leído") end })
SOUNDKIT = setmetatable({}, { __index = function(_, k) return k end })
WOW.sounds = 0
function PlaySound() WOW.sounds = WOW.sounds + 1 end
WOW.loaded = {}
C_AddOns = { IsAddOnLoaded = function(name) return WOW.loaded[name] == true end }
C_CurrencyInfo = { GetCoinTextureString = function(n) return tostring(n) .. "c" end }
WOW.compartment = {}
AddonCompartmentFrame = { RegisterAddon = function(_, info) table.insert(WOW.compartment, info) end }

WOW.cvars = {}
C_CVar = {
    GetCVar = function(name) return WOW.cvars[name] end,
    SetCVar = function(name, value) WOW.cvars[name] = value end,
}

math.atan2 = math.atan2 or function(y, x) return math.atan(y, x) end
WOW.me = { north = 0, west = 0, continent = 0, facing = 0 }
function UnitPosition() local m = WOW.me if m.north then return m.north, m.west, 0, m.continent end end
function GetPlayerFacing() return WOW.me.facing end
function UnitOnTaxi() return WOW.taxi == true end
UiMapPoint = { CreateFromCoordinates = function(map, x, y) return { uiMapID = map, position = { x = x, y = y } } end }
WOW.maps = {
    [947] = { mapID = 947, name = "Azeroth", parentMapID = 0 },
    [1414] = { mapID = 1414, name = "Kalimdor", parentMapID = 947 },
    [1411] = { mapID = 1411, name = "Durotar", parentMapID = 1414 },
    [1413] = { mapID = 1413, name = "Los Baldíos", parentMapID = 1414 },
    [1429] = { mapID = 1429, name = "Bosque de Elwynn", parentMapID = 947 },
}
C_Map = {
    GetBestMapForUnit = function() if not WOW.noMap then return 1411 end end,
    GetMapInfo = function(id) return WOW.maps[id] end,
    GetMapChildrenInfo = function()
        return { WOW.maps[1414], WOW.maps[1411], WOW.maps[1413], WOW.maps[1429] }
    end,
    CanSetUserWaypointOnMap = function(map) return map ~= 1414 end,
    GetUserWaypoint = function() return WOW.waypoint end,
    SetUserWaypoint = function(p) WOW.waypoint = p WOW.fire("USER_WAYPOINT_UPDATED") end,
    ClearUserWaypoint = function() WOW.waypoint = nil WOW.fire("USER_WAYPOINT_UPDATED") end,
    -- Mapa de 1000 x 1000: arriba a la izquierda es (0, 0), así que bajar es ir al sur.
    GetWorldPosFromMapPos = function(map, p)
        return map == 1429 and 1 or 0, { GetXY = function() return -p.y * 1000, -p.x * 1000 end }
    end,
}

-- Librerías del minimapa: guardan lo registrado y si se ve.
WOW.icons = {}
do
    local libs = {
        ["LibDataBroker-1.1"] = { NewDataObject = function(_, _, object) return object end },
        ["LibDBIcon-1.0"] = {
            Register = function(_, name, object, db) WOW.icons[name] = { object = object, shown = not db.hide } end,
            Show = function(_, name) WOW.icons[name].shown = true end,
            Hide = function(_, name) WOW.icons[name].shown = false end,
        },
    }
    function LibStub(name) return libs[name] end
end
