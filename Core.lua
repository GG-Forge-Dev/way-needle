-- WayNeedle: una flecha pequeña hacia el punto que el jugador pone en el mapa.
--
-- El punto es el del propio juego (Ctrl+clic en el mapa): /way solo lo coloca.
-- Por eso no hay mapas, iconos ni listas que mantener. La flecha existe y se
-- calcula únicamente mientras hay un punto puesto.
local _, ns = ...
local L = ns.L

ns.DEFAULTS = { clear = true, sound = true, locked = false }

local STEP = 0.05        -- 20 veces por segundo mientras la flecha se ve
local IDLE_STEP = 1      -- sin posición (mazmorra) u otro continente
local ARRIVE = 8         -- metros a los que se da por llegado
local AHEAD = 0.95       -- coseno a partir del cual vas de frente
local TOP_MAP = 947      -- por si el personaje no tiene mapa: Azeroth

local needle, arrow, label
local target             -- { continent, north, west, name, seen }
local wait = 0
local shownText

local function SetLabel(text)
    if text == shownText then return end
    shownText = text
    label:SetText(target.name and (target.name .. "\n" .. text) or text)
end

local function Arrive()
    if target.arrived then return end
    target.arrived = true
    ns.Print(L.ARRIVED)
    if ns.db.sound then PlaySound(SOUNDKIT.UI_MAP_WAYPOINT_SUPER_TRACK_ON) end
    if ns.db.clear then C_Map.ClearUserWaypoint() end
end

local function Point()
    local north, west, _, continent = UnitPosition("player")
    local facing = GetPlayerFacing()
    if not north or not facing or ns.Secret(north) or ns.Secret(facing) then
        arrow:Hide()
        SetLabel("")
        return IDLE_STEP
    end
    if continent ~= target.continent then
        arrow:Hide()
        SetLabel(L.FAR)
        return IDLE_STEP
    end
    local angle, distance = ns.Heading(north, west, target.north, target.west, facing)
    arrow:Show()
    arrow:SetRotation(angle)
    if math.cos(angle) > AHEAD then
        arrow:SetVertexColor(0.45, 1, 0.45)
    else
        arrow:SetVertexColor(1, 1, 1)
    end
    SetLabel(L.YARDS:format(math.floor(distance + 0.5)))
    if distance <= ARRIVE then
        -- Volando por encima no se ha llegado.
        if not UnitOnTaxi("player") then Arrive() end
    end
    return STEP
end

local function OnUpdate(_, elapsed)
    wait = wait - elapsed
    if wait > 0 then return end
    wait = Point()
end

local function CreateNeedle()
    needle = CreateFrame("Frame", nil, UIParent)
    needle:SetSize(44, 44)
    ns.Movable(needle, "needlePos", 0, 220)
    needle:SetScript("OnDragStart", function(self)
        if not ns.db.locked then self:StartMoving() end
    end)
    arrow = needle:CreateTexture(nil, "ARTWORK")
    arrow:SetAllPoints()
    arrow:SetTexture(ns.Brand.MEDIA .. "Needle")
    label = needle:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    label:SetPoint("TOP", needle, "BOTTOM", 0, -2)
    needle:SetScript("OnMouseUp", function(_, button)
        if button == "RightButton" then C_Map.ClearUserWaypoint() end
    end)
    needle:SetScript("OnUpdate", OnUpdate)
    ns.needle, ns.arrow, ns.label = needle, arrow, label
end

-- El nombre solo vale para el punto al que se le puso.
local named -- { map, x, y, name }
local function NameOf(point)
    local pos = point.position
    if named and named.map == point.uiMapID
        and math.abs(named.x - pos.x) < 0.001 and math.abs(named.y - pos.y) < 0.001 then
        return named.name
    end
end

-- El punto del juego ha cambiado: lo ha puesto o quitado /way, el mapa u otro addon.
local function Refresh()
    local point = C_Map.GetUserWaypoint()
    local continent, world
    if point then continent, world = C_Map.GetWorldPosFromMapPos(point.uiMapID, point.position) end
    if not world then
        target = nil
        if needle then needle:Hide() end
        return
    end
    if not needle then CreateNeedle() end
    local north, west = world:GetXY()
    target = { continent = continent, north = north, west = west, name = NameOf(point) }
    shownText, wait = nil, 0
    needle:Show()
end

local function AllZones()
    local map = C_Map.GetBestMapForUnit("player") or TOP_MAP
    local info = C_Map.GetMapInfo(map)
    while info and info.parentMapID and info.parentMapID > 0 do
        map = info.parentMapID
        info = C_Map.GetMapInfo(map)
    end
    return C_Map.GetMapChildrenInfo(map, nil, true) or {}
end

local function Go(msg)
    local way = ns.Parse(msg)
    if not way then return ns.Print(L.BAD) end
    local map = way.map
    if not map and way.zone then
        map = ns.FindZone(way.zone, AllZones())
        if not map then return ns.Print(L.NO_ZONE:format(way.zone)) end
    end
    map = map or C_Map.GetBestMapForUnit("player")
    if not map or not C_Map.CanSetUserWaypointOnMap(map) then return ns.Print(L.NO_PIN) end
    local x, y = way.x / 100, way.y / 100
    named = { map = map, x = x, y = y, name = way.name }
    C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(map, x, y))
    local info = C_Map.GetMapInfo(map)
    ns.Print(L.SET:format(way.name or info and info.name or "?", way.x, way.y))
end

local function Command(msg)
    msg = strtrim(msg or "")
    if msg == "" then
        ns.Toggle()
    elseif strlower(msg) == "clear" or strlower(msg) == "reset" then
        C_Map.ClearUserWaypoint()
    else
        Go(msg)
    end
end

function ns.BuildOptions(f)
    ns.Text(f, 30, L.HOW)
    ns.Check(f, 98, "CLEAR", "clear")
    ns.Check(f, 124, "SOUND", "sound")
    ns.Check(f, 150, "LOCKED", "locked")
    return 178
end

function ns.Start()
    local events = CreateFrame("Frame")
    events:SetScript("OnEvent", Refresh)
    events:RegisterEvent("USER_WAYPOINT_UPDATED")
    events:RegisterEvent("PLAYER_ENTERING_WORLD")
    ns.Slash("/wayneedle", 1, Command)
    ns.Slash("/wn", 2, Command)
    -- Con TomTom puesto, /way es suyo.
    if not C_AddOns.IsAddOnLoaded("TomTom") then ns.Slash("/way", 3, Command) end
end
