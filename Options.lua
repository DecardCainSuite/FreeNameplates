-- Free Nameplates - options window (LibFreeUI): free-standing (/fnp) or inside Free Hub.

local ADDON, ns = ...
local UI = LibStub("LibFreeUI-1.0")
local MEDIA = "Interface\\AddOns\\" .. ADDON .. "\\Media\\"

local kit = UI:New({ name = "FreeNameplatesOptions", title = "Free Nameplates", sub = "Nameplates", addon = ADDON,
                     icon = MEDIA .. "icon", circle = MEDIA .. "circle", shadow = MEDIA .. "shadow", w = 860, h = 620 })
kit.o.tabs = { { "main", "Plates" }, { "profiles", "Profiles" } }

local function P() return ns.P() end
local function Get(k) return function() return P()[k] end end
local function Set(k) return function(v) P()[k] = v; ns.Changed(); kit:Refresh() end end

local function Build()
    local pages = kit:Build()
    local LX, RX, COLW = kit.LX, kit.RX, kit.COLW
    local p = pages.main
    kit:Caption(p, "Plates", LX, 0)
    kit:SwitchRow(p, "Use Free Nameplates", LX, kit:Y(1), COLW, Get("enabled"), function(v) P().enabled = v; kit:Refresh(); ns.Print("takes effect for the next plates (or /reload).") end)
    kit:SliderRow(p, "Width", LX, kit:Y(2), COLW, Get("width"), function(v) P().width = math.floor(v); ns.Changed() end, { lo = 60, hi = 220, step = 2, min = 40, max = 400 })
    kit:SliderRow(p, "Height", LX, kit:Y(3), COLW, Get("height"), function(v) P().height = math.floor(v); ns.Changed() end, { lo = 4, hi = 30, step = 1, min = 2, max = 50 })
    kit:SliderRow(p, "Target scale", LX, kit:Y(4), COLW, Get("targetScale"), function(v) P().targetScale = v; ns.Changed() end, { lo = 1, hi = 1.6, step = 0.05, min = 0.5, max = 2 })
    kit:SliderRow(p, "Other plates' opacity", LX, kit:Y(5), COLW, Get("otherAlpha"), function(v) P().otherAlpha = v; ns.Changed() end, { lo = 0.2, hi = 1, step = 0.05, min = 0, max = 1 })
    kit:SwitchRow(p, "Friendly players too", LX, kit:Y(6), COLW, Get("friendlyPlayers"), Set("friendlyPlayers"))
    kit:SliderRow(p, "Execute range (%, 0 = off)", LX, kit:Y(7), COLW, Get("executeAt"), function(v) P().executeAt = math.floor(v); ns.Changed() end, { lo = 0, hi = 40, step = 5, min = 0, max = 100 })
    kit:Label(p, "Important mobs", LX, kit:Y(8) - 5)
    local box = kit:InputBox(p, COLW - 130)
    box:SetPoint("TOPLEFT", LX + 130, kit:Y(8)); kit:Flow(box, "TOPLEFT", LX + 130, kit:Y(8), COLW - 130)
    box:SetScript("OnEnterPressed", function(self) P().importantMobs = self:GetText() or ""; self:ClearFocus(); ns.Changed() end)
    box:SetScript("OnEditFocusLost", function(self) P().importantMobs = self:GetText() or ""; ns.Changed() end)
    kit:OnRefresh(function() if not box:HasFocus() then box:SetText(P().importantMobs or "") end end)
    kit:Hint(p, "Names separated by commas (e.g. Defias Pillager, Shaman): those plates turn purple, whatever the threat.", LX, kit:Y(9) + 4, COLW)
    kit:Caption(p, "Content", RX, 0)
    kit:SwitchRow(p, "Health percent", RX, kit:Y(1), COLW, Get("healthText"), Set("healthText"))
    kit:SwitchRow(p, "Level", RX, kit:Y(2), COLW, Get("level"), Set("level"))
    kit:SwitchRow(p, "Cast bar", RX, kit:Y(3), COLW, Get("castBar"), Set("castBar"))
    kit:SliderRow(p, "Cast bar height", RX, kit:Y(4), COLW, Get("castHeight"), function(v) P().castHeight = math.floor(v); ns.Changed() end, { lo = 4, hi = 20, step = 1, min = 2, max = 30 })
    kit:SwitchRow(p, "Threat colours in a group", RX, kit:Y(5), COLW, Get("threatColours"), Set("threatColours"))
    kit:Segmented(p, { { "AUTO", "Role: auto" }, { "TANK", "Tank" }, { "DPS", "Damage / heal" } }, RX, kit:Y(6), COLW, Get("role"), Set("role"))
    kit:Hint(p, "Threat colours: as damage or heals, orange = about to pull, red = it attacks you. As a tank, green = you hold it, orange = slipping, red = lost. The target has an orange border. The game's own nameplate settings (distance, overlap) are in Free Hub's setup wizard.", RX, kit:Y(7) + 4, COLW)

    local pp = pages.profiles
    local PM = function() return ns.profiles end
    local function items(except)
        local out, m = {}, PM()
        if not m then return out end
        for _, name in ipairs(m:List()) do if not (except and name == m:Current()) then out[#out + 1] = { key = name, label = name } end end
        return out
    end
    kit:Caption(pp, "Profile", LX, 0)
    kit:Dropdown(pp, "This character", LX, kit:Y(1), COLW, function() return items(false) end,
        function() return PM() and PM():Current() end, function(v) if PM() then PM():Set(v); ns.Changed(); kit:Refresh() end end)
    kit:Dropdown(pp, "Copy settings", LX, kit:Y(2), COLW, function() return items(true) end,
        function() return "from another profile..." end, function(v) if PM() then PM():CopyFrom(v); ns.Changed(); kit:Refresh() end end)
end

local function DoBuild() if not kit.frame then Build() end end
kit:RegisterHub("FreeNameplates", DoBuild, function(show) if ns.ApplyMinimapVisibility then ns.ApplyMinimapVisibility(show) end end)
function ns.Toggle()
    if not ns.GetDB() then return end
    kit:Toggle("FreeNameplates", DoBuild)
    kit:Refresh()
end
