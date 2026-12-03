-- Free Nameplates - options window (LibFreeUI): free-standing (/fnp) or inside Free Hub.
-- 0.3: tabs General / Look / Texts / Cast bar / Debuffs / Colours / Profiles, and a live preview under the tabs
-- (Preview.lua): every change is drawn at once on four sample plates.

local ADDON, ns = ...
local UI = LibStub("LibFreeUI-1.0")
local LFM = LibStub("LibFreeMedia-1.0", true)
local C = UI.C
local MEDIA = "Interface\\AddOns\\" .. ADDON .. "\\Media\\"
local WHITE = "Interface\\Buttons\\WHITE8x8"
local PREVIEW_H = 190

local kit = UI:New({ name = "FreeNameplatesOptions", title = "Free Nameplates", sub = "Nameplates", addon = ADDON,
                     icon = MEDIA .. "icon", circle = MEDIA .. "circle", shadow = MEDIA .. "shadow", w = 1000, h = 800 })
kit.o.tabs = { { "general", "General" }, { "look", "Look" }, { "texts", "Texts" }, { "cast", "Cast bar" },
               { "debuffs", "Debuffs" }, { "colours", "Colours" }, { "profiles", "Profiles" } }

local function P() return ns.P() end
local function Get(k) return function() return P()[k] end end
local function Set(k) return function(v) P()[k] = v; ns.Changed(); kit:Refresh() end end
local function SetInt(k) return function(v) P()[k] = math.floor(v + 0.5); ns.Changed() end end
local function SetNum(k) return function(v) P()[k] = v; ns.Changed() end end

-- colour swatch row: label, swatch on the right; click = the game's colour picker
local function OpenPicker(r, g, b, onChange)
    local cp = ColorPickerFrame
    if not cp then return end
    local function cur()
        local nr, ng, nb = cp:GetColorRGB()
        return nr, ng, nb
    end
    local function apply() onChange(cur()) end
    local function cancel(prev)
        if type(prev) == "table" then onChange(prev.r or prev[1], prev.g or prev[2], prev.b or prev[3]) else onChange(r, g, b) end
    end
    if cp.SetupColorPickerAndShow then
        cp:SetupColorPickerAndShow({ r = r, g = g, b = b, hasOpacity = false, swatchFunc = apply, cancelFunc = cancel })
    else
        cp.func, cp.cancelFunc, cp.hasOpacity, cp.previousValues = apply, cancel, false, { r, g, b }
        cp:SetColorRGB(r, g, b)
        cp:Hide(); cp:Show()
    end
    cp:SetFrameStrata("FULLSCREEN_DIALOG")
end
local function ColorRow(parent, text, x, y, width, get, set)
    kit:Label(parent, text, x, y - 5)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(64, 22)
    b:SetPoint("TOPRIGHT", parent, "TOPLEFT", x + width, y)
    kit:Flow(b, "TOPRIGHT", x + width, y, nil, true)
    local edge = kit:Fill(b, { 0, 0, 0, 1 }, "BACKGROUND"); edge:SetAllPoints()
    local sw = b:CreateTexture(nil, "ARTWORK"); sw:SetTexture(WHITE); sw:SetPoint("TOPLEFT", 1, -1); sw:SetPoint("BOTTOMRIGHT", -1, 1)
    kit:Border(b, 0.12)
    b:SetScript("OnClick", function()
        local c = get() or { 1, 1, 1 }
        OpenPicker(c[1], c[2], c[3], function(r, g, bb)
            set({ r, g, bb }); sw:SetVertexColor(r, g, bb); ns.Changed()
        end)
    end)
    kit:OnRefresh(function() local c = get() or { 1, 1, 1 }; sw:SetVertexColor(c[1], c[2], c[3]) end)
    return b
end
local function ColourKey(k, default)
    return function() return P()[k] or default end, function(v) P()[k] = v end
end
local function SubColour(k, default)
    return function() return (P().colours or {})[k] or default end,
           function(v) P().colours = P().colours or {}; P().colours[k] = v end
end

local function Textures()
    local out = {}
    if LFM then for _, t in ipairs(LFM:ListTextures()) do out[#out + 1] = { key = t.key, label = t.label } end end
    if #out == 0 then out[1] = { key = "flat", label = "Flat" } end
    return out
end
local POS_TEXT = { { key = "LEFT", label = "Left" }, { key = "CENTER", label = "Centre" }, { key = "RIGHT", label = "Right" } }

local preview
local function Build()
    local pages = kit:Build()
    local LX, RX, COLW = kit.LX, kit.RX, kit.COLW
    local Y = function(i) return kit:Y(i) end

    -- preview under the pages, above the footer
    preview = ns.BuildPreview(kit, kit.frame, PREVIEW_H)
    preview:SetPoint("BOTTOMLEFT", kit.frame, "BOTTOMLEFT", 0, 56)
    preview:SetPoint("BOTTOMRIGHT", kit.frame, "BOTTOMRIGHT", 0, 56)
    for _, page in pairs(pages) do page:SetPoint("BOTTOMRIGHT", 0, 60 + PREVIEW_H) end
    kit:OnRefresh(function() if preview:IsVisible() then preview:Refresh() end end)

    -- ---------------------------------------------------------------- General
    local p = pages.general
    kit:Caption(p, "Plates", LX, 0)
    kit:SwitchRow(p, "Use Free Nameplates", LX, Y(1), COLW, Get("enabled"), function(v) P().enabled = v; kit:Refresh(); ns.Print("takes effect for the next plates (or /reload).") end)
    kit:SwitchRow(p, "Friendly players too", LX, Y(2), COLW, Get("friendlyPlayers"), Set("friendlyPlayers"))
    kit:SliderRow(p, "Target scale", LX, Y(3), COLW, Get("targetScale"), SetNum("targetScale"), { lo = 1, hi = 1.6, step = 0.05, min = 0.5, max = 2 })
    kit:SliderRow(p, "Other plates' opacity", LX, Y(4), COLW, Get("otherAlpha"), SetNum("otherAlpha"), { lo = 0.2, hi = 1, step = 0.05, min = 0, max = 1 })
    kit:SwitchRow(p, "Orange border on the target", LX, Y(5), COLW, Get("targetBorder"), Set("targetBorder"))
    kit:SwitchRow(p, "Glow around the target", LX, Y(6), COLW, Get("targetGlow"), Set("targetGlow"))
    kit:SwitchRow(p, "Highlight under the mouse", LX, Y(7), COLW, Get("mouseover"), Set("mouseover"))
    kit:Hint(p, "The game's own nameplate settings (distance, overlap, which plates show) are in Free Hub's setup wizard and the game's Interface options.", LX, Y(8) + 4, COLW)
    kit:Caption(p, "Threat and alerts", RX, 0)
    kit:SwitchRow(p, "Threat colours in a group", RX, Y(1), COLW, Get("threatColours"), Set("threatColours"))
    kit:Segmented(p, { { "AUTO", "Role: auto" }, { "TANK", "Tank" }, { "DPS", "Damage / heal" } }, RX, Y(2), COLW, Get("role"), Set("role"))
    kit:SliderRow(p, "Execute range (%, 0 = off)", RX, Y(3), COLW, Get("executeAt"), SetInt("executeAt"), { lo = 0, hi = 40, step = 5, min = 0, max = 100 })
    kit:Label(p, "Important mobs", RX, Y(4) - 5)
    local box = kit:InputBox(p, COLW - 130)
    box:SetPoint("TOPLEFT", RX + 130, Y(4)); kit:Flow(box, "TOPLEFT", RX + 130, Y(4), COLW - 130)
    box:SetScript("OnEnterPressed", function(self) P().importantMobs = self:GetText() or ""; self:ClearFocus(); ns.Changed() end)
    box:SetScript("OnEditFocusLost", function(self) P().importantMobs = self:GetText() or ""; ns.Changed() end)
    kit:OnRefresh(function() if not box:HasFocus() then box:SetText(P().importantMobs or "") end end)
    kit:Hint(p, "Names separated by commas (try Van Cleef: the fourth sample turns purple). Threat: as damage or heals, orange = about to pull, red = it attacks you; as a tank, green = you hold it, orange = slipping, red = lost.", RX, Y(5) + 4, COLW)

    -- ---------------------------------------------------------------- Look
    p = pages.look
    kit:Caption(p, "Size", LX, 0)
    kit:SliderRow(p, "Width", LX, Y(1), COLW, Get("width"), SetInt("width"), { lo = 60, hi = 220, step = 2, min = 40, max = 400 })
    kit:SliderRow(p, "Height", LX, Y(2), COLW, Get("height"), SetInt("height"), { lo = 4, hi = 30, step = 1, min = 2, max = 50 })
    kit:SliderRow(p, "Border", LX, Y(3), COLW, Get("borderSize"), SetInt("borderSize"), { lo = 0, hi = 3, step = 1, min = 0, max = 6 })
    kit:SliderRow(p, "Background opacity", LX, Y(4), COLW, Get("bgAlpha"), SetNum("bgAlpha"), { lo = 0, hi = 1, step = 0.05, min = 0, max = 1 })
    kit:Caption(p, "Media", RX, 0)
    kit:Dropdown(p, "Bar texture", RX, Y(1), COLW, Textures, Get("texture"), Set("texture"))
    kit:FontDropdown(p, "Font", RX, Y(2), COLW, Get("font"), Set("font"))
    kit:OutlineDropdown(p, "Outline", RX, Y(3), COLW, Get("outline"), Set("outline"))
    kit:Hint(p, "Fonts and textures from LibSharedMedia (SharedMedia packs) show up here too.", RX, Y(4) + 4, COLW)

    -- ---------------------------------------------------------------- Texts
    p = pages.texts
    kit:Caption(p, "Name", LX, 0)
    kit:SwitchRow(p, "Show the name", LX, Y(1), COLW, Get("name"), Set("name"))
    kit:Segmented(p, { { "ABOVE", "Above the bar" }, { "INSIDE", "Inside the bar" } }, LX, Y(2), COLW, Get("namePos"), Set("namePos"))
    kit:SliderRow(p, "Size", LX, Y(3), COLW, Get("nameSize"), SetInt("nameSize"), { lo = 7, hi = 18, step = 1, min = 6, max = 30 })
    kit:SliderRow(p, "Letters (0 = all)", LX, Y(4), COLW, Get("nameMax"), SetInt("nameMax"), { lo = 0, hi = 30, step = 1, min = 0, max = 60 })
    kit:SwitchRow(p, "Players' names in class colour", LX, Y(5), COLW, Get("nameClass"), Set("nameClass"))
    kit:Caption(p, "Level", LX, Y(6) - 6)
    kit:SwitchRow(p, "Show the level", LX, Y(7), COLW, Get("level"), Set("level"))
    kit:Segmented(p, { { "RIGHT", "Right of the bar" }, { "NAME", "Before the name" } }, LX, Y(8), COLW, Get("levelPos"), Set("levelPos"))
    kit:SliderRow(p, "Size", LX, Y(9), COLW, Get("levelSize"), SetInt("levelSize"), { lo = 7, hi = 16, step = 1, min = 6, max = 30 })
    kit:SwitchRow(p, "\"+\" on elites and bosses", LX, Y(10), COLW, Get("elite"), Set("elite"))
    kit:Caption(p, "Health", RX, 0)
    kit:Segmented(p, { { "PERCENT", "72%" }, { "VALUE", "893" }, { "BOTH", "Both" }, { "NONE", "None" } }, RX, Y(1), COLW, Get("healthFormat"),
        function(v) P().healthFormat = v; P().healthText = v ~= "NONE"; ns.Changed(); kit:Refresh() end)
    kit:Dropdown(p, "Place", RX, Y(2), COLW, function() return POS_TEXT end, Get("healthPos"), Set("healthPos"))
    kit:SliderRow(p, "Size", RX, Y(3), COLW, Get("healthSize"), SetInt("healthSize"), { lo = 7, hi = 16, step = 1, min = 6, max = 30 })
    kit:Hint(p, "When the game hides the exact numbers (secret values), the percent is still shown.", RX, Y(4) + 4, COLW)
    kit:Caption(p, "Raid icon", RX, Y(5) - 6)
    kit:SwitchRow(p, "Show the raid icon", RX, Y(6), COLW, Get("raidIcon"), Set("raidIcon"))
    kit:Segmented(p, { { "LEFT", "Left" }, { "TOP", "Above" }, { "RIGHT", "Right" } }, RX, Y(7), COLW, Get("raidPos"), Set("raidPos"))
    kit:SliderRow(p, "Size", RX, Y(8), COLW, Get("raidSize"), SetInt("raidSize"), { lo = 10, hi = 32, step = 1, min = 6, max = 60 })

    -- ---------------------------------------------------------------- Cast bar
    p = pages.cast
    kit:Caption(p, "Cast bar", LX, 0)
    kit:SwitchRow(p, "Show the cast bar", LX, Y(1), COLW, Get("castBar"), Set("castBar"))
    kit:SliderRow(p, "Height", LX, Y(2), COLW, Get("castHeight"), SetInt("castHeight"), { lo = 4, hi = 20, step = 1, min = 2, max = 30 })
    kit:SliderRow(p, "Gap under the health bar", LX, Y(3), COLW, Get("castGap"), SetInt("castGap"), { lo = 0, hi = 10, step = 1, min = 0, max = 30 })
    kit:SwitchRow(p, "Spell icon", LX, Y(4), COLW, Get("castIcon"), Set("castIcon"))
    kit:SwitchRow(p, "Spell name", LX, Y(5), COLW, Get("castName"), Set("castName"))
    kit:SwitchRow(p, "Time left", LX, Y(6), COLW, Get("castTimer"), Set("castTimer"))
    kit:Caption(p, "Colours", RX, 0)
    ColorRow(p, "Can be interrupted", RX, Y(1), COLW, ColourKey("castColour", { 1, 0.7, 0.2 }))
    ColorRow(p, "Cannot be interrupted", RX, Y(2), COLW, ColourKey("castLockedColour", { 0.55, 0.55, 0.58 }))
    kit:Hint(p, "In the preview, the target casts Fireball (can be interrupted) and the enemy mage casts Polymorph (cannot).", RX, Y(3) + 4, COLW)

    -- ---------------------------------------------------------------- Debuffs
    p = pages.debuffs
    kit:Caption(p, "Debuffs", LX, 0)
    kit:SwitchRow(p, "Show debuffs", LX, Y(1), COLW, Get("debuffs"), Set("debuffs"))
    kit:Segmented(p, { { "mine", "Mine only" }, { "all", "All" } }, LX, Y(2), COLW, Get("debuffWho"), Set("debuffWho"))
    kit:Segmented(p, { { "ABOVE", "Above the name" }, { "BELOW", "Under the bars" } }, LX, Y(3), COLW, Get("debuffPos"), Set("debuffPos"))
    kit:SliderRow(p, "Icon size", LX, Y(4), COLW, Get("debuffSize"), SetInt("debuffSize"), { lo = 10, hi = 36, step = 1, min = 6, max = 60 })
    kit:SliderRow(p, "Icons at most", LX, Y(5), COLW, Get("debuffMax"), SetInt("debuffMax"), { lo = 1, hi = 8, step = 1, min = 1, max = 16 })
    kit:SwitchRow(p, "Time left on the icons", LX, Y(6), COLW, Get("debuffDuration"), Set("debuffDuration"))
    kit:Caption(p, "How it works", RX, 0)
    kit:Hint(p, "On WoW Forever the game keeps aura data secret: the icons are filled by the game itself (Aura Containers), Free Nameplates only chooses which ones (yours or all), their size and their place. The preview shows sample icons.", RX, Y(1) + 4, COLW)

    -- ---------------------------------------------------------------- Colours
    p = pages.colours
    kit:Caption(p, "Reaction", LX, 0)
    ColorRow(p, "Hostile", LX, Y(1), COLW, SubColour("hostile", { 0.85, 0.22, 0.2 }))
    ColorRow(p, "Neutral", LX, Y(2), COLW, SubColour("neutral", { 0.9, 0.78, 0.2 }))
    ColorRow(p, "Friendly", LX, Y(3), COLW, SubColour("friendly", { 0.3, 0.75, 0.35 }))
    ColorRow(p, "Tapped by others", LX, Y(4), COLW, SubColour("tapped", { 0.55, 0.55, 0.55 }))
    kit:Caption(p, "Alerts", RX, 0)
    ColorRow(p, "Important mobs", RX, Y(1), COLW, ColourKey("importantColour", { 0.7, 0.35, 1 }))
    ColorRow(p, "Execute range", RX, Y(2), COLW, ColourKey("executeColour", { 1, 0.85, 0.2 }))
    kit:Hint(p, "Players are always in their class colour. Threat colours (green / orange / red) win over the reaction colour in a group.", RX, Y(3) + 4, COLW)
    local reset = kit:Button(p, "Default colours", 160, false, function()
        local d = ns.DEFAULTS
        P().colours = ns.Copy(d.colours); P().importantColour = ns.Copy(d.importantColour); P().executeColour = ns.Copy(d.executeColour)
        P().castColour = ns.Copy(d.castColour); P().castLockedColour = ns.Copy(d.castLockedColour)
        ns.Changed(); kit:Refresh()
    end)
    reset:SetPoint("TOPLEFT", LX, Y(6)); kit:Flow(reset, "TOPLEFT", LX, Y(6))

    -- ---------------------------------------------------------------- Profiles
    local pp = pages.profiles
    local PM = function() return ns.profiles end
    local function items(except)
        local out, m = {}, PM()
        if not m then return out end
        for _, name in ipairs(m:List()) do if not (except and name == m:Current()) then out[#out + 1] = { key = name, label = name } end end
        return out
    end
    kit:Caption(pp, "Profile", LX, 0)
    kit:Dropdown(pp, "This character", LX, Y(1), COLW, function() return items(false) end,
        function() return PM() and PM():Current() end, function(v) if PM() then PM():Set(v); ns.Changed(); kit:Refresh() end end)
    kit:Dropdown(pp, "Copy settings", LX, Y(2), COLW, function() return items(true) end,
        function() return "from another profile..." end, function(v) if PM() then PM():CopyFrom(v); ns.Changed(); kit:Refresh() end end)
    kit:Caption(pp, "Ready-made look", RX, 0)
    local look = kit:Button(pp, "Apply the Free UI look", 200, false, function() ns.ApplyPreset("freeui"); kit:Refresh() end)
    look:SetPoint("TOPLEFT", RX, Y(1)); kit:Flow(look, "TOPLEFT", RX, Y(1))
    kit:Hint(pp, "Thin dark bars, name above in class colour, health in percent, your debuffs above. Written over this profile: make a new profile first to keep yours.", RX, Y(2), COLW)
end

ns.OnSetting(function() if preview and preview:IsVisible() then preview:Refresh() end end)

local function DoBuild() if not kit.frame then Build() end end
kit:RegisterHub("FreeNameplates", DoBuild, function(show) if ns.ApplyMinimapVisibility then ns.ApplyMinimapVisibility(show) end end)
function ns.Toggle()
    if not ns.GetDB() then return end
    kit:Toggle("FreeNameplates", DoBuild)
    kit:Refresh()
end
