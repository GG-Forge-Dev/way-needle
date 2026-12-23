-- Entiende lo que se escribe detrás de /way. No toca el juego.
--   42.5 61.3 [nombre]     42,5 61,3     42.5, 61.3     42,61
--   Zona 42.5 61.3 [nombre]              #1429 42.5 61.3 [nombre]
local _, ns = ...

local NUMBER = "(%d+%.?%d*)"
local PATTERN = "^(.-)%s*" .. NUMBER .. "%s+" .. NUMBER .. "%s*(.*)$"

-- Devuelve { x, y, name, zone, map } con x e y de 0 a 100, o nil.
function ns.Parse(msg)
    msg = msg:gsub("^%s*/way%s+", "") -- una línea copiada de una guía, con el /way puesto
    local map, rest = msg:match("^%s*#(%d+)%s+(.*)$")
    msg = strtrim(rest or msg)
    msg = msg:gsub("(%d),(%s)", "%1%2")
    -- La coma pegada es el decimal ("42,5 61,3"); si así no sale, separa ("42,61").
    local zone, x, y, name
    for _, comma in ipairs({ "%1.%2", "%1 %2" }) do
        zone, x, y, name = msg:gsub("(%d),(%d)", comma):match(PATTERN)
        if x then break end
    end
    x, y = tonumber(x), tonumber(y)
    if not x or not y or x > 100 or y > 100 then return nil end
    return {
        x = x,
        y = y,
        name = name ~= "" and name or nil,
        zone = zone ~= "" and zone or nil,
        map = tonumber(map),
    }
end

-- Busca una zona por nombre en la lista de mapas del juego: primero el nombre
-- exacto y, si no hay, el primero que empiece así.
function ns.FindZone(text, maps)
    text = strlower(text)
    local starts
    for _, info in ipairs(maps) do
        local name = strlower(info.name)
        if name == text then return info.mapID end
        if not starts and name:sub(1, #text) == text then starts = info.mapID end
    end
    return starts
end

-- Ángulo de la flecha (0 = de frente, positivo = a la izquierda) y distancia.
-- El juego da la posición como norte y oeste, y el rumbo desde el norte
-- girando hacia el oeste.
function ns.Heading(north, west, targetNorth, targetWest, facing)
    local dn, dw = targetNorth - north, targetWest - west
    return math.atan2(dw, dn) - facing, math.sqrt(dn * dn + dw * dw)
end
