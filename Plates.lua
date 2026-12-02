-- Free Nameplates - our plate on each of the game's nameplates.
--
-- Read in EllesmereUI's Nameplates (no code copied):
--   * NAME_PLATE_UNIT_ADDED / _REMOVED hand a unit to a nameplate (C_NamePlate.GetNamePlateForUnit); our plate is a
--     frame of our own, parented to that nameplate, and nothing is ever written onto the game's frames (our data
--     lives in our own tables, keyed by the nameplate);
--   * the game's own plate (nameplate.UnitFrame) is hidden by alpha only, kept at 0 by a post-hook on its SetAlpha
--     (the same rule as Free Bars for the game's action bars); a forbidden plate (friendly plates in instances) is
--     left to the game;
--   * health goes straight into the status bar (SetMinMaxValues / SetValue accept the game's secret values, so the
--     bar works even when a number cannot be read); texts use values only when they are readable.

local ADDON, ns = ...
local UI = LibStub("LibFreeUI-1.0")
local C = UI.C
local WHITE = "Interface\\Buttons\\WHITE8x8"

local plates = {}        -- [unit] = our plate
local byNameplate = {}   -- [game nameplate] = our plate (weak)
setmetatable(byNameplate, { __mode = "k" })
local pool = {}
local hiddenHooked = setmetatable({}, { __mode = "k" })

local function P() return ns.P() end
local function Readable(v) return v ~= nil and not ns.IsSecret(v) end
-- a yes/no from the game that may be secret: secret counts as "no" (testing a secret boolean is an error)
local function Yes(v) return Readable(v) and v and true or false end

-- ------------------------------------------------------------ pure helpers
-- threat colour from UnitThreatSituation status (0..3) and role; nil = keep the normal colour
function ns.ThreatColour(status, tank)
    if status == nil then return nil end
    if tank then
        if status == 3 then return 0.3, 0.8, 0.35 elseif status == 2 then return 1, 0.6, 0.2 else return 0.9, 0.2, 0.2 end
    end
    if status == 3 or status == 2 then return 0.9, 0.2, 0.2 elseif status == 1 then return 1, 0.6, 0.2 end
    return nil
end
-- reaction colour (1-8): hostile red, neutral yellow, friendly green
function ns.ReactionColour(r)
    if not r then return 0.6, 0.6, 0.6 end
    if r <= 3 then return 0.85, 0.22, 0.2 elseif r == 4 then return 0.9, 0.78, 0.2 end
    return 0.3, 0.75, 0.35
end

-- pure: "Defias Pillager, Van Cleef" -> set of lower-case names
function ns.NameSet(text)
    local set = {}
    for n in (text or ""):gmatch("[^,]+") do
        n = n:gsub("^%s+", ""):gsub("%s+$", ""):lower()
        if n ~= "" then set[n] = true end
    end
    return set
end
local important = {}
function ns.RebuildImportant() important = ns.NameSet(P().importantMobs) end

-- pure: is the unit in execute range? (pct readable and under the limit)
function ns.InExecute(pct, limit)
    return limit and limit > 0 and pct and pct <= limit or false
end

local function IsTank()
    local role = P().role
    if role == "TANK" then return true elseif role == "DPS" then return false end
    return UnitGroupRolesAssigned and UnitGroupRolesAssigned("player") == "TANK"
end

-- ------------------------------------------------------------ building a plate
local function Build()
    local f = CreateFrame("Frame", nil, UIParent)
    f:SetFrameStrata("BACKGROUND")
    f.health = CreateFrame("StatusBar", nil, f)
    f.health:SetStatusBarTexture(WHITE)
    f.health:SetAllPoints()
    f.bg = f.health:CreateTexture(nil, "BACKGROUND"); f.bg:SetAllPoints(); f.bg:SetColorTexture(0.06, 0.06, 0.07, 0.85)
    f.border = CreateFrame("Frame", nil, f)
    f.border:SetPoint("TOPLEFT", -1, 1); f.border:SetPoint("BOTTOMRIGHT", 1, -1)
    local function edge(p1, p2, w, h)
        local t = f.border:CreateTexture(nil, "OVERLAY"); t:SetColorTexture(0, 0, 0, 1)
        t:SetPoint(p1); t:SetPoint(p2); if w then t:SetWidth(w) else t:SetHeight(h) end
        return t
    end
    f.edges = { edge("TOPLEFT", "TOPRIGHT", nil, 1), edge("BOTTOMLEFT", "BOTTOMRIGHT", nil, 1), edge("TOPLEFT", "BOTTOMLEFT", 1), edge("TOPRIGHT", "BOTTOMRIGHT", 1) }
    f.name = f:CreateFontString(nil, "OVERLAY"); UI.SetFont(f.name, 11, "OUTLINE"); f.name:SetPoint("BOTTOM", f, "TOP", 0, 3)
    f.name:SetWordWrap(false)
    f.level = f:CreateFontString(nil, "OVERLAY"); UI.SetFont(f.level, 10, "OUTLINE"); f.level:SetPoint("LEFT", f, "RIGHT", 3, 0)
    f.pct = f.health:CreateFontString(nil, "OVERLAY"); UI.SetFont(f.pct, 9, "OUTLINE"); f.pct:SetPoint("RIGHT", -2, 0)
    f.raid = f:CreateTexture(nil, "OVERLAY"); f.raid:SetSize(18, 18); f.raid:SetPoint("RIGHT", f, "LEFT", -4, 0)
    f.raid:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcons"); f.raid:Hide()
    if ns.BuildCast then ns.BuildCast(f) end
    return f
end

local function Acquire()
    local f = table.remove(pool)
    return f or Build()
end

-- ------------------------------------------------------------ painting
local function PaintHealth(f)
    local u = f.unit
    local hp, max = UnitHealth(u), UnitHealthMax(u)
    f.health:SetMinMaxValues(0, max or 1)
    f.health:SetValue(hp or 0)
    if P().healthText then
        local pct
        if UnitHealthPercent and CurveConstants and CurveConstants.ScaleTo100 then
            local ok, v = pcall(UnitHealthPercent, u, true, CurveConstants.ScaleTo100)
            if ok then pct = v end
        end
        if pct == nil and Readable(hp) and Readable(max) and max > 0 then pct = hp / max * 100 end
        if pct ~= nil then
            if Readable(pct) then f.pct:SetText(string.format("%d%%", math.floor(pct + 0.5)))
            elseif not pcall(f.pct.SetFormattedText, f.pct, "%d%%", pct) then f.pct:SetText("") end   -- a secret value can be shown, not read
        else f.pct:SetText("") end
    else f.pct:SetText("") end
end

local function PaintColour(f)
    local u = f.unit
    local r, g, b
    if Yes(UnitIsPlayer(u)) then
        local _, class = UnitClass(u)
        local c = Readable(class) and class and RAID_CLASS_COLORS[class]
        if c then r, g, b = c.r, c.g, c.b end
    end
    if not r then
        if UnitIsTapDenied and Yes(UnitIsTapDenied(u)) then r, g, b = 0.55, 0.55, 0.55
        else r, g, b = ns.ReactionColour(UnitReaction(u, "player")) end
    end
    local name = UnitName(u)
    if Readable(name) and name and important[name:lower()] and not Yes(UnitIsPlayer(u)) then
        local c = P().importantColour or { 0.7, 0.35, 1 }
        r, g, b = c[1], c[2], c[3]
    end
    if P().threatColours and IsInGroup() and Yes(UnitAffectingCombat(u)) and not Yes(UnitIsPlayer(u)) then
        local status = UnitThreatSituation("player", u)
        if Readable(status) then
            local tr, tg, tb = ns.ThreatColour(status, IsTank())
            if tr then r, g, b = tr, tg, tb end
        end
    end
    -- execute range: the health percent, when readable, under the limit
    local limit = tonumber(P().executeAt) or 0
    if limit > 0 and not Yes(UnitIsFriend("player", u)) then
        local hp, max = UnitHealth(u), UnitHealthMax(u)
        if Readable(hp) and Readable(max) and max > 0 and ns.InExecute(hp / max * 100, limit) then
            local c = P().executeColour or { 1, 0.85, 0.2 }
            r, g, b = c[1], c[2], c[3]
        end
    end
    f.health:SetStatusBarColor(r, g, b)
end

local function PaintText(f)
    local u = f.unit
    f.name:SetText(UnitName(u) or "")       -- the game's own text, shown as it is
    if P().level then
        local lvl = UnitLevel(u)
        if Readable(lvl) then
            local c = (lvl > 0 and GetQuestDifficultyColor and GetQuestDifficultyColor(lvl)) or { r = 1, g = 0.2, b = 0.2 }
            f.level:SetText(lvl > 0 and lvl or "??"); f.level:SetTextColor(c.r, c.g, c.b)
        else f.level:SetText("") end
    else f.level:SetText("") end
    local idx = GetRaidTargetIndex(u)
    if Readable(idx) and idx and SetRaidTargetIconTexture then SetRaidTargetIconTexture(f.raid, idx); f.raid:Show() else f.raid:Hide() end
end

local function PaintTarget(f)
    local isTarget = Yes(UnitIsUnit(f.unit, "target"))
    local hasTarget = Yes(UnitExists("target"))
    local p = P()
    f:SetScale(isTarget and (tonumber(p.targetScale) or 1) or 1)
    f:SetAlpha((hasTarget and not isTarget) and (tonumber(p.otherAlpha) or 1) or 1)
    for _, e in ipairs(f.edges) do
        if isTarget then e:SetColorTexture(C.accent[1], C.accent[2], C.accent[3], 1) else e:SetColorTexture(0, 0, 0, 1) end
    end
end

local function Paint(f)
    PaintHealth(f); PaintColour(f); PaintText(f); PaintTarget(f)
    if ns.UpdateCast then ns.UpdateCast(f) end
end
ns.PaintPlate = Paint

-- ------------------------------------------------------------ the game's plate
local function HideGame(nameplate)
    local uf = nameplate.UnitFrame
    if not uf or (uf.IsForbidden and uf:IsForbidden()) then return end
    uf:SetAlpha(0)
    if not hiddenHooked[uf] then
        hiddenHooked[uf] = true
        hooksecurefunc(uf, "SetAlpha", function(self, a)
            if a ~= 0 and byNameplate[nameplate] and byNameplate[nameplate].unit then self:SetAlpha(0) end
        end)
    end
end
local function ShowGame(nameplate)
    local uf = nameplate.UnitFrame
    if uf and not (uf.IsForbidden and uf:IsForbidden()) then uf:SetAlpha(1) end
end

local function Wanted(unit)
    if not P().enabled then return false end
    if Yes(UnitIsPlayer(unit)) and Yes(UnitIsFriend("player", unit)) and not P().friendlyPlayers then return false end
    if Yes(UnitIsUnit(unit, "player")) then return false end
    return true
end

local function Added(unit)
    local nameplate = C_NamePlate.GetNamePlateForUnit(unit)
    if not nameplate or (nameplate.IsForbidden and nameplate:IsForbidden()) then return end
    if not Wanted(unit) then return end
    local f = Acquire()
    f.unit, f.nameplate = unit, nameplate
    f:SetParent(nameplate)
    f:ClearAllPoints(); f:SetPoint("CENTER", nameplate, "CENTER", 0, 0)
    f:SetSize(tonumber(P().width) or 130, tonumber(P().height) or 12)
    f:Show()
    plates[unit] = f
    byNameplate[nameplate] = f
    HideGame(nameplate)
    Paint(f)
end

local function Removed(unit)
    local f = plates[unit]
    if not f then return end
    plates[unit] = nil
    if f.nameplate then byNameplate[f.nameplate] = nil; ShowGame(f.nameplate) end
    f:Hide(); f:SetParent(UIParent); f.unit, f.nameplate = nil, nil
    if ns.StopCast then ns.StopCast(f) end
    pool[#pool + 1] = f
end

function ns.ForEachPlate(fn) for _, f in pairs(plates) do fn(f) end end
function ns.PlateFor(unit) return plates[unit] end

ns.Module("plates", function()
    if not C_NamePlate then return end
    ns.On("NAME_PLATE_UNIT_ADDED", function(_, unit) Added(unit) end)
    ns.On("NAME_PLATE_UNIT_REMOVED", function(_, unit) Removed(unit) end)
    local function ForUnit(fn) return function(_, unit) local f = unit and plates[unit]; if f then ns.Safe("paint", fn, f) end end end
    ns.On("UNIT_HEALTH", ForUnit(function(f) PaintHealth(f); if (tonumber(P().executeAt) or 0) > 0 then PaintColour(f) end end))
    ns.On("UNIT_MAXHEALTH", ForUnit(PaintHealth))
    ns.On("UNIT_NAME_UPDATE", ForUnit(PaintText))
    ns.On("UNIT_LEVEL", ForUnit(PaintText))
    ns.On("UNIT_FACTION", ForUnit(PaintColour))
    ns.On("UNIT_FLAGS", ForUnit(PaintColour))
    ns.On("UNIT_THREAT_LIST_UPDATE", ForUnit(PaintColour))
    ns.On("UNIT_THREAT_SITUATION_UPDATE", function() ns.ForEachPlate(PaintColour) end)
    ns.On("PLAYER_TARGET_CHANGED", function() ns.ForEachPlate(PaintTarget) end)
    ns.On("RAID_TARGET_UPDATE", function() ns.ForEachPlate(PaintText) end)
    ns.On("PLAYER_REGEN_ENABLED", function() ns.ForEachPlate(PaintColour) end)
    ns.RebuildImportant()
    ns.OnSetting(function()
        ns.RebuildImportant()
        for _, f in pairs(plates) do f:SetSize(tonumber(P().width) or 130, tonumber(P().height) or 12); Paint(f) end
    end)
    -- plates already on screen (a /reload)
    for _, np in ipairs(C_NamePlate.GetNamePlates() or {}) do
        local unit = np.namePlateUnitToken or (np.UnitFrame and np.UnitFrame.unit)
        if unit and not ns.IsSecret(unit) then ns.Safe("added", Added, unit) end
    end
end)
