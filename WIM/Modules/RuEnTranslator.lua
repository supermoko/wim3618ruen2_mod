--[[
    WIM - Modules\RuEnTranslator.lua
    Integración con RuEn Translator (y ElvUI) añadida a WIM 3.6.18.

    1. TRADUCIR LO QUE ESCRIBES: si RuEn Translator está instalado, cada ventana de WIM lleva
       los botones RU / EN a la derecha de su caja de texto, con el mismo comportamiento que
       en el chat normal:
           clic izquierdo = cambia tu texto por la traducción (revisas y pulsas Intro)
           clic derecho   = traduce y envía
           Mayús + clic   = deshace
       Qué botones se ven lo decide RuEn Translator (pestaña Escribir / /ret buttons).

    2. TRADUCIR LO QUE RECIBES: no necesita nada aquí. WIM ya pasa cada susurro por los
       filtros de chat del juego (WIM.honorChatFrameEventFilter) y RuEn Translator es uno de
       ellos, así que la traducción [RU>ES] / [EN>ES] / [PT>ES] llega sola a la ventana.

    3. HISTORIAL EN VENTANA APARTE: botón con icono de nota junto a RU / EN. Abre toda la
       conversación (con sus traducciones) en una ventana independiente para leerla o
       copiarla (Ctrl+A, Ctrl+C):
           - con ElvUI: en su propia ventana de historial (CopyChatFrame), la misma que abre
             el botón de copiar de los marcos de chat de ElvUI;
           - sin ElvUI: en una ventana equivalente de este módulo.
       Funciona aunque RuEn Translator no esté instalado.

    La caja de texto de WIM se estrecha lo justo para dejar sitio a los botones, sin tocar
    el agarre de redimensionar de la esquina.
]]

--imports
local WIM = WIM;
local _G = _G;
local CreateFrame = CreateFrame;
local pairs = pairs;
local ipairs = ipairs;
local type = type;
local unpack = unpack;
local table = table;
local string = string;
local math = math;

--set namespace
setfenv(1, WIM);

local RuEn = CreateModule("RuEnTranslator", true);

local MAX_LINES  = 500   -- líneas de conversación guardadas por ventana
local BTN_W      = 34    -- botones RU / EN
local HIST_W     = 24    -- botón de historial
local BTN_H      = 20    -- cabe dentro de la altura del recuadro (22 px)
local GAP        = 4
local GRIP_SPACE = 22    -- hueco a la derecha para el agarre de redimensionar

local function API()
    return _G.RuEnTranslatorAPI;
end

local function T(s) return s end   -- textos en español (el addon de origen está en español)

------------------------------------------------------------------------
-- Envío: igual que pulsar Intro en la caja de WIM (respeta susurros, Battle.net, chat...)
------------------------------------------------------------------------
local function sendMsgBox(eb)
    local handler = eb:GetScript("OnEnterPressed");
    if(handler) then handler(eb); end
end

------------------------------------------------------------------------
-- Historial de la conversación
------------------------------------------------------------------------
local function colorize(msg, r, g, b)
    if(not r) then return msg; end
    return string.format("|cff%02x%02x%02x", math.floor(r*255+0.5), math.floor(g*255+0.5), math.floor(b*255+0.5))..msg.."|r";
end

-- Quita iconos (|T...|t) que en una caja de texto salen como basura.
local function stripIcons(msg)
    msg = string.gsub(msg, "|T.-|t", "");
    msg = string.gsub(msg, "|K.-|k", "?");
    return msg;
end

local function buildConversationText(win)
    local lines = { T("== Conversación: ")..(win.theUser or "?").." ==" };
    local log = win.ruenLog;
    if(not log or #log == 0) then
        lines[2] = T("(todavía no hay mensajes en esta ventana)");
    else
        for i = 1, #log do
            local e = log[i];
            lines[#lines + 1] = colorize(stripIcons(e[1]), e[2], e[3], e[4]);
        end
    end
    return table.concat(lines, " \n");
end

-- Ventana propia (solo si no hay ElvUI): mismo concepto que CopyChatFrame de ElvUI.
local ownFrame;
local function getOwnFrame()
    if(ownFrame) then return ownFrame; end
    local f = CreateFrame("Frame", "WIM_RuEnHistoryFrame", _G.UIParent);
    ownFrame = f;
    table.insert(_G.UISpecialFrames, "WIM_RuEnHistoryFrame");
    f:SetWidth(700); f:SetHeight(220);
    f:SetPoint("BOTTOM", _G.UIParent, "BOTTOM", 0, 120);
    f:SetFrameStrata("DIALOG");
    f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1, insets = { left = 1, right = 1, top = 1, bottom = 1 } });
    f:SetBackdropColor(0.06, 0.06, 0.08, 0.92);
    f:SetBackdropBorderColor(0.4, 0.8, 1, 1);
    f:SetMovable(true); f:SetResizable(true); f:EnableMouse(true); f:SetClampedToScreen(true);
    f:SetMinResize(350, 100);
    -- igual que ElvUI: arrastrar con clic izquierdo, cambiar tamaño con clic derecho
    f:SetScript("OnMouseDown", function(self, button)
        if(button == "LeftButton") then self:StartMoving(); else self:StartSizing(); end
    end);
    f:SetScript("OnMouseUp", function(self) self:StopMovingOrSizing(); end);
    f:SetScript("OnHide", function(self) self:StopMovingOrSizing(); end);
    f:Hide();

    local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormal");
    title:SetPoint("TOPLEFT", f, "TOPLEFT", 10, -9);
    title:SetText(T("Historial de WIM  |cff888888(Ctrl+A, Ctrl+C para copiar · arrastra para mover, clic derecho para cambiar el tamaño)|r"));

    local sf = CreateFrame("ScrollFrame", "WIM_RuEnHistoryScroll", f, "UIPanelScrollFrameTemplate");
    sf:SetPoint("TOPLEFT", f, "TOPLEFT", 8, -30);
    sf:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -30, 8);

    local eb = CreateFrame("EditBox", "WIM_RuEnHistoryEditBox", f);
    eb:SetMultiLine(true);
    eb:SetMaxLetters(99999);
    eb:EnableMouse(true);
    eb:SetAutoFocus(false);
    eb:SetFontObject(_G.ChatFontNormal);
    eb:SetWidth(660); eb:SetHeight(200);
    eb:SetScript("OnEscapePressed", function() f:Hide(); end);
    sf:SetScrollChild(eb);
    sf:SetScript("OnSizeChanged", function(self) eb:SetWidth(self:GetWidth()); end);
    eb:SetScript("OnTextChanged", function(self, userInput)
        if(userInput) then return; end
        local bar = _G.WIM_RuEnHistoryScrollScrollBar;
        if(bar) then
            local _, max = bar:GetMinMaxValues();
            bar:SetValue(max);         -- al final, como ElvUI
        end
    end);
    f.editBox = eb;

    local close = CreateFrame("Button", nil, f, "UIPanelCloseButton");
    close:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, 0);
    return f;
end

-- Muestra (o cierra, si ya estaba abierta con esta misma conversación) la ventana de historial.
function RuEn:ShowConversation(win)
    if(not win) then return; end
    local text = buildConversationText(win);

    local elvFrame, elvBox = _G.CopyChatFrame, _G.CopyChatFrameEditBox;
    if(elvFrame and elvBox) then
        -- ElvUI: su ventana de historial independiente
        if(elvFrame:IsShown() and elvFrame.wimUser == win.theUser) then
            elvFrame:Hide();
            return;
        end
        elvFrame.wimUser = win.theUser;
        elvFrame:Show();
        elvBox:SetText(text);
        return;
    end

    local f = getOwnFrame();
    if(f:IsShown() and f.wimUser == win.theUser) then
        f:Hide();
        return;
    end
    f.wimUser = win.theUser;
    f:Show();
    f.editBox:SetText(text);
end

-- Guarda cada mensaje que entra en una ventana (los de historial previo incluidos).
function RuEn:OnWindowMessageAdded(win, msg, r, g, b)
    if(type(msg) ~= "string") then return; end
    if(win.ruenLogUser ~= win.theUser) then   -- ventana reciclada para otra persona
        win.ruenLog = {};
        win.ruenLogUser = win.theUser;
    end
    local log = win.ruenLog;
    log[#log + 1] = { msg, r, g, b };
    if(#log > MAX_LINES) then table.remove(log, 1); end
end

function RuEn:OnWindowDestroyed(win)
    win.ruenLog = nil;
    win.ruenLogUser = nil;
end

------------------------------------------------------------------------
-- Barra de botones de la ventana (widget "ruen_bar")
------------------------------------------------------------------------
-- Skins "WIM Classic" (y sus variantes de color): el recuadro de la caja de texto forma
-- parte de la TEXTURA de la ventana (franja inferior, de lado a lado). Para acortarlo de
-- verdad se tapa ese recuadro con el color del panel y se dibuja otro igual (mismo relleno,
-- mismo borde y esquinas), más corto. Colores medidos en Skins\Default\message_window*.tga.
local CLASSIC_COLORS = {
    ["WIM Classic"]          = { panel = { 40, 41, 36 }, fill = { 21, 21, 24 }, border = { 117, 108, 43 } },
    ["WIM Classic - Blue"]   = { panel = { 27, 27, 51 }, fill = { 12, 12, 37 }, border = {  99,  89, 59 } },
    ["WIM Classic - Red"]    = { panel = { 56, 27, 23 }, fill = { 33, 12, 14 }, border = { 135,  89, 29 } },
    ["WIM Classic - Green"]  = { panel = { 33, 49, 29 }, fill = { 16, 27, 18 }, border = { 107, 118, 35 } },
    ["WIM Classic - Yellow"] = { panel = { 54, 56, 24 }, fill = { 32, 32, 15 }, border = { 133, 125, 30 } },
};
-- Geometría del recuadro en la textura (px desde los bordes de la ventana):
local BOX_L, BOX_B, BOX_T = 15, 6, 28      -- izquierda, abajo, arriba
local BOX_EDGE_R = 9                       -- el borde derecho original está a 9 px del borde
local BAR_GAP    = 6                       -- separación entre el recuadro y los botones

local function classicColors()
    local skin = GetSelectedSkin();
    return skin and CLASSIC_COLORS[skin.title];
end

local function setColor(t, c, a)
    t:SetTexture(c[1] / 255, c[2] / 255, c[3] / 255, a or 1);
end

-- Texturas del recuadro corto (se crean una vez por ventana, sobre el fondo de la ventana).
local function getArt(win)
    if(win.ruenArt) then return win.ruenArt; end
    local parent = win.widgets.Backdrop or win;
    local art = {};
    local names = { "cover", "fill", "top", "bottom", "left", "right", "tl", "tr", "bl", "br" };
    -- Orden de dibujo FIJO (subniveles): la tapa debajo, luego el relleno y encima el borde.
    -- Si todas comparten subnivel, WoW las pinta en orden aleatorio y a veces la tapa
    -- queda encima del recuadro nuevo y lo oculta (la caja sigue funcionando, pero no se ve).
    local sublevel = { cover = 1, fill = 2 };   -- bordes y esquinas: 3
    for _, n in ipairs(names) do
        local t = parent:CreateTexture(nil, "ARTWORK");
        t:SetDrawLayer("ARTWORK", sublevel[n] or 3);
        art[n] = t;
    end
    win.ruenArt = art;
    return art;
end

local function hideArt(win)
    if(win.ruenArt) then
        for _, t in pairs(win.ruenArt) do t:Hide(); end
    end
end

-- R = desplazamiento (negativo) del borde derecho del recuadro respecto al borde derecho
-- de la ventana.
local function drawShortBox(win, R, colors)
    local art = getArt(win);
    local L, B, T = BOX_L, BOX_B, BOX_T;
    local function rect(t, x1, y1, rel2, x2, y2)
        t:ClearAllPoints();
        t:SetPoint("BOTTOMLEFT", win, x1 >= 0 and "BOTTOMLEFT" or "BOTTOMRIGHT", x1, y1);
        t:SetPoint("TOPRIGHT", win, rel2, x2, y2);
        t:Show();
    end
    -- tapa el recuadro largo de la textura
    setColor(art.cover, colors.panel);
    rect(art.cover, L, B, "BOTTOMRIGHT", -(BOX_EDGE_R - 1), T + 1);
    -- recuadro nuevo, más corto
    setColor(art.fill, colors.fill);
    rect(art.fill, L + 1, B + 1, "BOTTOMRIGHT", R - 1, T - 1);
    for _, n in ipairs({ "top", "bottom", "left", "right", "tl", "tr", "bl", "br" }) do
        setColor(art[n], colors.border);
    end
    rect(art.top,    L + 2, T - 1, "BOTTOMRIGHT", R - 2, T);
    rect(art.bottom, L + 2, B,     "BOTTOMRIGHT", R - 2, B + 1);
    rect(art.left,   L,     B + 2, "BOTTOMLEFT",  L + 1, T - 2);
    rect(art.right,  R - 1, B + 2, "BOTTOMRIGHT", R,     T - 2);
    -- esquinas redondeadas (un píxel en diagonal, como en la textura)
    rect(art.tl, L + 1, T - 2, "BOTTOMLEFT",  L + 2, T - 1);
    rect(art.bl, L + 1, B + 1, "BOTTOMLEFT",  L + 2, B + 2);
    rect(art.tr, R - 2, T - 2, "BOTTOMRIGHT", R - 1, T - 1);
    rect(art.br, R - 2, B + 1, "BOTTOMRIGHT", R - 1, B + 2);
end

-- Coloca la caja de texto, el recuadro y la barra. barWidth = 0 -> todo como en WIM original.
local function fitMsgBox(win, barWidth)
    local mb = win and win.widgets and win.widgets.msg_box;
    if(not mb) then return; end
    local skin = GetSelectedSkin().message_window.widgets.msg_box;
    if(not skin or not skin.points) then return; end
    local active = RuEn.enabled and barWidth and barWidth > 0;
    local colors = active and classicColors();
    local boxR = -(BOX_EDGE_R + barWidth + BAR_GAP);   -- borde derecho del recuadro corto

    mb:ClearAllPoints();
    for i = 1, #skin.points do
        local point, rel, relPoint, x, y = unpack(skin.points[i]);
        if(type(rel) == "string") then
            rel = (string.lower(rel) == "window") and win or win.widgets[rel] or win;
        end
        x = x or 0;
        if(active and string.find(point, "RIGHT")) then
            if(colors) then
                x = boxR - 2;                                   -- texto dentro del recuadro corto
            else
                x = math.min(x, -(GRIP_SPACE + barWidth + GAP));
            end
        end
        mb:SetPoint(point, rel, relPoint, x, y);
    end

    local bar = win.widgets.ruen_bar;
    if(colors) then
        drawShortBox(win, boxR, colors);
        if(bar) then
            -- botones alineados a la derecha, donde terminaba el recuadro original,
            -- centrados en su altura
            bar:ClearAllPoints();
            bar:SetPoint("RIGHT", win, "BOTTOMRIGHT", -BOX_EDGE_R, (BOX_B + BOX_T) / 2);
        end
    else
        hideArt(win);
        if(bar and active) then
            bar:ClearAllPoints();
            bar:SetPoint("LEFT", mb, "RIGHT", GAP, 0);       -- otros skins: junto a la caja
        end
    end
end

local function layoutBar(bar)
    local win = bar.parentWindow;
    if(not win) then return; end
    local api = API();
    local x = 0;
    for _, lang in ipairs(bar.langOrder) do
        local b = bar.buttons[lang];
        b:ClearAllPoints();
        if(api and api.ButtonShown(lang)) then
            b:SetPoint("LEFT", bar, "LEFT", x, 0);
            b:Show();
            x = x + BTN_W + GAP;
        else
            b:Hide();
        end
    end
    bar.history:ClearAllPoints();
    bar.history:SetPoint("LEFT", bar, "LEFT", x, 0);
    x = x + HIST_W;
    bar:SetWidth(x);
    bar.width = x;
    fitMsgBox(win, x);
    -- la caja vuelve a ajustarse sola si WIM reaplica el skin
    local mb = win.widgets.msg_box;
    if(mb and not mb.ruenHooked) then
        mb.ruenHooked = true;
        mb.UpdateSkin = function(self)
            local w = self.parentWindow or win;
            local rb = w.widgets and w.widgets.ruen_bar;
            fitMsgBox(w, (rb and rb:IsShown() and rb.width) or 0);
        end
    end
end

local function createBar()
    local bar = CreateFrame("Frame");
    bar:SetHeight(BTN_H);
    bar.buttons, bar.langOrder = {}, {};
    -- la posición la decide fitMsgBox (según el skin); aquí solo un punto inicial
    bar.defaultSkin = { points = { { "RIGHT", "window", "BOTTOMRIGHT", -BOX_EDGE_R, 17 } } };

    local api = API();
    if(api) then
        for _, lang in ipairs(api.LANGS) do
            bar.langOrder[#bar.langOrder + 1] = lang;
            local b = api.CreateButton(bar, lang,
                function() return bar.parentWindow and bar.parentWindow.widgets.msg_box; end,
                sendMsgBox);
            b:SetHeight(BTN_H);
            bar.buttons[lang] = b;
        end
    end

    local h = CreateFrame("Button", nil, bar);
    h:SetWidth(HIST_W); h:SetHeight(BTN_H);
    h:RegisterForClicks("LeftButtonUp");
    local icon = h:CreateTexture(nil, "ARTWORK");
    icon:SetPoint("TOPLEFT", h, "TOPLEFT", 4, -4);
    icon:SetPoint("BOTTOMRIGHT", h, "BOTTOMRIGHT", -4, 4);
    if(_G.ElvUI) then
        icon:SetTexture("Interface\\AddOns\\ElvUI\\Media\\Textures\\Copy");
    else
        icon:SetTexture("Interface\\Buttons\\UI-GuildButton-PublicNote-Up");
    end
    h.icon = icon;
    local function tip(self)
        _G.GameTooltip:SetOwner(self, "ANCHOR_TOP");
        _G.GameTooltip:SetText(T("Historial de la conversación"), 0.4, 0.8, 1);
        _G.GameTooltip:AddLine(T("Abre toda la conversación (con sus traducciones) en una ventana aparte para leerla o copiarla."), 0.9, 0.9, 0.9, true);
        if(_G.CopyChatFrame) then
            _G.GameTooltip:AddLine(T("Se muestra en la ventana de historial de ElvUI."), 0.6, 0.62, 0.68, true);
        end
        _G.GameTooltip:Show();
    end
    if(api) then
        api.StyleButton(h, nil, tip);
    else
        h:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD");
        h:SetScript("OnEnter", tip);
        h:SetScript("OnLeave", function() _G.GameTooltip:Hide(); end);
    end
    h:SetScript("OnClick", function() RuEn:ShowConversation(bar.parentWindow); end);
    bar.history = h;

    bar.Layout = layoutBar;
    bar.SetDefaults = function(self) self:Layout(); end
    bar.UpdateProps = function(self) self:Layout(); end
    bar.UpdateSkin = function(self) self:Layout(); end
    return bar;
end

local function relayoutAll()
    for bar in Widgets("ruen_bar") do
        if(bar.Layout) then bar:Layout(); end
    end
end

local callbackRegistered, announced = false, false;
function RuEn:OnEnable()
    if(not announced) then
        announced = true;
        local api = API();
        _G.DEFAULT_CHAT_FRAME:AddMessage("|cff33ccff[WIM]|r Integración RuEn activa: "
            ..(api and ("botones |cffffffffRU / EN|r (RuEn Translator v"..(api.version or "?")..")")
                    or "|cffff8800RuEn Translator no encontrado (solo botón de historial)|r")
            .." + historial"..(_G.CopyChatFrame and " en ventana de ElvUI." or " en ventana aparte."));
    end
    RegisterWidget("ruen_bar", createBar);
    local api = API();
    if(api and not callbackRegistered) then
        callbackRegistered = true;
        api.RegisterCallback(relayoutAll);   -- cambios en la pestaña Escribir de RuEn
    end
    relayoutAll();
end

function RuEn:OnDisable()
    for bar in Widgets("ruen_bar") do
        bar:Hide();
        fitMsgBox(bar.parentWindow, 0);
    end
end
