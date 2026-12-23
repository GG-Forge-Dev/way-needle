local T = {}

local function Near(a, b) return math.abs(a - b) < 1e-6 end
local function Step(ns, WOW) ns.needle:Fire("OnUpdate", 2) end
local function Go(ns, WOW, me, x, y)
    WOW.taxi, ns.db.clear, ns.db.sound = nil, true, true
    WOW.me = { north = me[1], west = me[2], continent = me[4] or 0, facing = me[3] or 0 }
    WOW.slash("/way", x .. " " .. y)
    ns.arrow.SetRotation = function(_, a) ns.angle = a end
    Step(ns, WOW)
end

T["entiende las formas habituales de escribirlo"] = function(ns)
    local cases = {
        { "42.5 61.3", 42.5, 61.3 },
        { "42,5 61,3", 42.5, 61.3 },
        { "42.5, 61.3", 42.5, 61.3 },
        { "42.5,61.3", 42.5, 61.3 },
        { "42,61", 42, 61 },
        { "42 61 Jefe malo", 42, 61, "Jefe malo" },
        { "42,5 61,3 Jefe, nivel 3", 42.5, 61.3, "Jefe, nivel 3" },
        { "Los Baldíos 42.5 61.3", 42.5, 61.3, nil, "Los Baldíos" },
        { "Durotar 42 61 Cofre", 42, 61, "Cofre", "Durotar" },
        { "#1429 42 61 Cofre", 42, 61, "Cofre", nil, 1429 },
        { "/way #1429 42.1 61.2", 42.1, 61.2, nil, nil, 1429 },
        { "0 100", 0, 100 },
    }
    for _, c in ipairs(cases) do
        local w = ns.Parse(c[1])
        assert(w, "no entiende: " .. c[1])
        assert(Near(w.x, c[2]) and Near(w.y, c[3]), c[1] .. " -> " .. w.x .. " / " .. w.y)
        assert(w.name == c[4] and w.zone == c[5] and w.map == c[6], c[1] .. " -> " .. tostring(w.name) .. tostring(w.zone))
    end
    for _, bad in ipairs({ "hola", "42", "142 61", "42 161", "" }) do
        assert(ns.Parse(bad) == nil, "debería rechazar: " .. bad)
    end
end

T["la flecha apunta bien en los cuatro sentidos"] = function(ns)
    local pi = math.pi
    -- mirando al norte: norte = de frente, oeste = a la izquierda, este = a la derecha
    local a, d = ns.Heading(0, 0, 100, 0, 0)
    assert(Near(a, 0) and Near(d, 100))
    assert(Near(ns.Heading(0, 0, 0, 100, 0), pi / 2))
    assert(Near(ns.Heading(0, 0, 0, -100, 0), -pi / 2))
    assert(Near(math.cos((ns.Heading(0, 0, -100, 0, 0))), -1))
    -- mirando al oeste, lo que está al oeste queda de frente
    assert(Near(ns.Heading(0, 0, 0, 100, pi / 2), 0))
end

T["/way pone el punto del juego y enseña distancia y nombre"] = function(ns, WOW)
    Go(ns, WOW, { -400, -500, 0 }, 50, "70 Cofre")
    assert(WOW.waypoint.uiMapID == 1411 and Near(WOW.waypoint.position.x, 0.5))
    assert(ns.needle:IsShown() and ns.arrow:IsShown())
    assert(ns.label.text == "Cofre\n" .. ns.L.YARDS:format(300), ns.label.text)
    assert(Near(math.cos(ns.angle), -1), "está al sur: detrás")
end

T["un punto puesto con Ctrl+clic en el mapa también vale, sin el nombre anterior"] = function(ns, WOW)
    Go(ns, WOW, { 0, 0 }, 50, "70 Cofre")
    C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(1411, 0.1, 0.1))
    Step(ns, WOW)
    assert(ns.needle:IsShown() and not ns.label.text:find("Cofre"), ns.label.text)
end

T["al llegar avisa una vez, suena y quita el punto"] = function(ns, WOW)
    Go(ns, WOW, { 0, 0 }, 50, 50)
    WOW.sounds, WOW.printed = 0, {}
    WOW.me.north, WOW.me.west = -497, -500
    Step(ns, WOW)
    assert(WOW.waypoint == nil and not ns.needle:IsShown())
    assert(WOW.sounds == 1 and #WOW.printed == 1)
end

T["si se elige no quitarlo, avisa una sola vez"] = function(ns, WOW)
    Go(ns, WOW, { 0, 0 }, 50, 50)
    ns.db.clear = false
    WOW.sounds, WOW.printed = 0, {}
    WOW.me.north, WOW.me.west = -497, -500
    Step(ns, WOW) Step(ns, WOW)
    assert(WOW.waypoint and WOW.sounds == 1 and #WOW.printed == 1)
end

T["volando por encima no se ha llegado"] = function(ns, WOW)
    Go(ns, WOW, { 0, 0 }, 50, 50)
    WOW.taxi = true
    WOW.me.north, WOW.me.west = -500, -500
    Step(ns, WOW)
    assert(WOW.waypoint and ns.needle:IsShown())
end

T["en una mazmorra o en otro continente la flecha no miente"] = function(ns, WOW)
    Go(ns, WOW, { 0, 0 }, 50, 50)
    WOW.me.north = nil
    Step(ns, WOW)
    assert(not ns.arrow:IsShown())
    WOW.me = { north = 0, west = 0, continent = 1, facing = 0 }
    Step(ns, WOW)
    assert(not ns.arrow:IsShown() and ns.label.text == ns.L.FAR)
    WOW.me = { north = WOW.SECRET, west = WOW.SECRET, continent = 0, facing = WOW.SECRET }
    Step(ns, WOW)
    assert(not ns.arrow:IsShown())
    WOW.me = { north = 0, west = 0, continent = 0, facing = 0 }
    Step(ns, WOW)
    assert(ns.arrow:IsShown(), "vuelve sola")
end

T["por zona: nombre exacto, empezado o con número de mapa"] = function(ns, WOW)
    WOW.slash("/way", "los baldíos 10 20")
    assert(WOW.waypoint.uiMapID == 1413)
    WOW.slash("/way", "Bosque 10 20")
    assert(WOW.waypoint.uiMapID == 1429)
    WOW.slash("/way", "#1413 10 20")
    assert(WOW.waypoint.uiMapID == 1413)
end

T["los errores se explican y no cambian el punto"] = function(ns, WOW)
    WOW.slash("/way", "10 20")
    local before = WOW.waypoint
    WOW.slash("/way", "hola")
    assert(WOW.lastPrint():find(ns.L.BAD, 1, true))
    WOW.slash("/way", "Narnia 10 20")
    assert(WOW.lastPrint():find("Narnia", 1, true))
    WOW.slash("/way", "Kalimdor 10 20")
    assert(WOW.lastPrint():find(ns.L.NO_PIN, 1, true))
    WOW.noMap = true
    WOW.slash("/way", "10 20")
    WOW.noMap = nil
    assert(WOW.lastPrint():find(ns.L.NO_PIN, 1, true))
    assert(WOW.waypoint == before)
end

T["/way clear y clic derecho lo quitan"] = function(ns, WOW)
    WOW.slash("/way", "10 20")
    WOW.slash("/way", "clear")
    assert(WOW.waypoint == nil and not ns.needle:IsShown())
    WOW.slash("/way", "10 20")
    ns.needle:Fire("OnMouseUp", "RightButton")
    assert(WOW.waypoint == nil)
end

return T
