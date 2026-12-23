-- Base de los addons pequeños de GG Forge: carga, mensajes, ventana de opciones
-- y botón del minimapa. La ventana se crea al abrirla por primera vez.
local ADDON, ns = ...
local L = ns.L
local Brand = ns.Brand

function ns.Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cffe6b84d" .. ADDON .. "|r: " .. msg)
end

-- En combate y en algunas instancias el cliente da valores "secretos" que un
-- addon no puede comparar ni usar como clave. Esos datos se ignoran.
local issecretvalue = _G.issecretvalue
function ns.Secret(v)
    return issecretvalue ~= nil and issecretvalue(v)
end

-- Marco que se arrastra y recuerda su sitio en db[key].
function ns.Movable(f, key, x, y)
    local pos = ns.db[key]
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local point, _, relPoint, px, py = self:GetPoint()
        ns.db[key] = { point, relPoint, px, py }
    end)
    if pos then
        f:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4])
    else
        f:SetPoint("CENTER", UIParent, "CENTER", x or 0, y or 0)
    end
end

function ns.Box(f, alpha)
    f:SetBackdrop({
        bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 12,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    f:SetBackdropColor(0, 0, 0, alpha)
    f:SetBackdropBorderColor(0.6, 0.6, 0.6, 0.9)
end

------------------------------------------------------------------------
-- Ventana de opciones. ns.BuildOptions(f), si existe, añade lo propio del
-- addon y devuelve la altura que ocupa.
------------------------------------------------------------------------

local WIDTH = 300
local frame

-- Casilla ligada a db[key], con el texto L[text] y su explicación L[text .. "_TIP"];
-- onChange se llama después de guardar.
function ns.Check(f, y, text, key, onChange)
    local c = CreateFrame("CheckButton", nil, f, "UICheckButtonTemplate")
    c:SetSize(22, 22)
    c:SetPoint("TOPLEFT", 8, -y)
    c:SetChecked(ns.db[key])
    c:SetScript("OnClick", function(self)
        ns.db[key] = self:GetChecked() and true or false
        if onChange then onChange() end
    end)
    local label = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    label:SetPoint("LEFT", c, "RIGHT", 4, 0)
    label:SetWidth(WIDTH - 46)
    label:SetJustifyH("LEFT")
    label:SetText(L[text])
    Brand.Tip(c, L[text], L[text .. "_TIP"], label)
    return c
end

function ns.Text(f, y, text)
    local t = f:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    t:SetPoint("TOPLEFT", 12, -y)
    t:SetWidth(WIDTH - 24)
    t:SetJustifyH("LEFT")
    t:SetText(text)
    return t
end

local function CreateMainFrame()
    local name = ADDON .. "Frame"
    local f = CreateFrame("Frame", name, UIParent, "BackdropTemplate")
    f:SetFrameStrata("DIALOG")
    ns.Movable(f, "pos")
    f:SetScript("OnDragStart", f.StartMoving)
    ns.Box(f, 0.85)

    local icon = f:CreateTexture(nil, "ARTWORK")
    icon:SetTexture(Brand.MEDIA .. "Icon")
    icon:SetSize(16, 16)
    icon:SetPoint("TOPLEFT", 8, -6)
    local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("LEFT", icon, "RIGHT", 4, 0)
    title:SetText(ADDON)
    local close = CreateFrame("Button", nil, f, "UIPanelCloseButton")
    close:SetSize(20, 20)
    close:SetPoint("TOPRIGHT", 1, 1)

    local y = ns.BuildOptions(f)
    ns.Check(f, y, "BUTTON", "button", ns.ShowButton)
    f:SetSize(WIDTH, y + 56)
    Brand.AddLogo(f)
    Brand.AddCredit(f)
    tinsert(UISpecialFrames, name) -- se cierra con Escape
    f:Hide()
    return f
end

function ns.Toggle()
    frame = frame or CreateMainFrame()
    frame:SetShown(not frame:IsShown())
end

------------------------------------------------------------------------
-- Botón del minimapa (LibDBIcon, como los demás addons de GG Forge).
------------------------------------------------------------------------

local dbicon = LibStub("LibDBIcon-1.0")

local function CreateButton()
    local launcher = LibStub("LibDataBroker-1.1"):NewDataObject(ADDON, {
        type = "launcher",
        text = ADDON,
        icon = Brand.MEDIA .. "Icon",
        OnClick = ns.Toggle,
        OnTooltipShow = function(tip)
            tip:AddLine(ADDON)
            tip:AddLine(L.CLICK, 0.8, 0.8, 0.8)
            Brand.TooltipLine(tip)
        end,
    })
    ns.db.minimap.hide = not ns.db.button
    dbicon:Register(ADDON, launcher, ns.db.minimap)
end

function ns.ShowButton()
    ns.db.minimap.hide = not ns.db.button
    dbicon[ns.db.button and "Show" or "Hide"](dbicon, ADDON)
end

------------------------------------------------------------------------
-- Carga: crea las opciones guardadas y llama a ns.Start() una vez.
------------------------------------------------------------------------

-- Comando de chat. Lo que no entienda el addon abre la ventana.
function ns.Slash(command, index, handler)
    local key = strupper(ADDON)
    _G["SLASH_" .. key .. index] = command
    SlashCmdList[key] = handler
end

local loader = CreateFrame("Frame")
loader:RegisterEvent("ADDON_LOADED")
loader:SetScript("OnEvent", function(self, _, name)
    if name ~= ADDON then return end
    self:UnregisterEvent("ADDON_LOADED")
    local var = ADDON .. "DB"
    local db = _G[var] or {}
    _G[var] = db
    for k, v in pairs(ns.DEFAULTS) do
        if db[k] == nil then db[k] = v end
    end
    if db.button == nil then db.button = true end
    db.minimap = db.minimap or {}
    ns.db = db
    CreateButton()
    -- También en el menú de addons del propio juego.
    if AddonCompartmentFrame then
        AddonCompartmentFrame:RegisterAddon({
            text = ADDON,
            icon = Brand.MEDIA .. "Icon",
            notCheckable = true,
            func = ns.Toggle,
        })
    end
    ns.Start()
    if not db.greeted then
        db.greeted = true
        ns.Print(L.WELCOME)
    end
end)
