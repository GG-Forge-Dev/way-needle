-- Lo común a los addons pequeños: ventana de opciones, marca y arranque.
local T = {}
local windowAtStart = _G[ADDON_NAME .. "Frame"] -- antes de cualquier test

local function Open(ns)
    local f = _G[ADDON_NAME .. "Frame"]
    if not f or not f:IsShown() then ns.Toggle() end
    return _G[ADDON_NAME .. "Frame"]
end

T["la ventana no existe hasta abrirla y se abre y cierra"] = function(ns)
    assert(windowAtStart == nil, "la ventana no debe crearse al cargar")
    local f = Open(ns)
    assert(f:IsShown())
    ns.Toggle()
    assert(not f:IsShown())
end

T["la ventana se cierra con Escape"] = function(ns)
    Open(ns)
    local n = 0
    for _, name in ipairs(UISpecialFrames) do if name == ADDON_NAME .. "Frame" then n = n + 1 end end
    assert(n == 1, "tiene que estar una vez en UISpecialFrames")
end

T["las casillas enseñan y guardan la opción"] = function(ns)
    local f = Open(ns)
    local boxes = 0
    for _, c in ipairs(f.children) do
        if c.kind == "CheckButton" then
            boxes = boxes + 1
            assert(c.checked ~= nil, "la casilla no refleja lo guardado")
        end
    end
    assert(boxes > 0, "la ventana tiene casillas")
end

T["la marca enseña la web de GG Forge para copiar"] = function(ns, WOW)
    local f = Open(ns)
    local credit = WOW.find(f, function(o)
        return o.kind == "Button" and WOW.find(o, function(c) return c.text == ns.L.DEVELOPED end)
    end)
    credit:Click()
    local box = WOW.find(f, function(o) return o.kind == "EditBox" end)
    local url = box:GetText()
    assert(url:match("^https://gg%-forge%.com/") and url:match("%?ref=" .. ADDON_NAME:lower() .. "$"), url)
end

T["tiene botón en el minimapa: abre la ventana y se puede quitar"] = function(ns, WOW)
    local icon = WOW.icons[ADDON_NAME]
    assert(icon and icon.shown, "visible al instalarlo")
    local f = Open(ns)
    icon.object.OnClick()
    assert(not f:IsShown(), "el clic la cierra")
    icon.object.OnClick()
    assert(f:IsShown(), "y la abre")
    icon.object.OnTooltipShow(GameTooltip)
    local box
    for _, c in ipairs(f.children) do if c.kind == "CheckButton" then box = c end end -- la última
    box:SetChecked(false) box:Click()
    assert(not icon.shown and ns.db.minimap.hide, "se quita y se recuerda")
    box:SetChecked(true) box:Click()
    assert(icon.shown and not ns.db.minimap.hide, "y vuelve")
end

T["sale en el menú de addons del minimapa"] = function(_, WOW)
    assert(#WOW.compartment == 1 and WOW.compartment[1].text == ADDON_NAME)
end

T["saluda una sola vez"] = function(ns, WOW)
    local n = 0
    for _, msg in ipairs(WOW.printed) do if msg:find(ns.L.WELCOME, 1, true) then n = n + 1 end end
    assert(n == 1 and ns.db.greeted, n)
end

return T
