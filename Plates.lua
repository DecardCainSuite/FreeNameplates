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
-- 0.3.1: a plate is recorded and the game's one hidden before anything can fail (see Added).
-- 0.3: every look setting goes through ns.Style (shared with the preview in the options, Preview.lua): the plates
-- in the options are built and painted by the same code as the ones in the world, from sample data.

local ADDON, ns = ...
local UI = LibStub("LibFreeUI-1.0")
local LFM = LibStub("LibFreeMedia-1.0", true)
local C = UI.C
local WHITE = "Interface\\Buttons\\WHITE8x8"
local MEDIA = "Interface\\AddOns\\" .. ADDON .. "\\Media\\"

local plates = {}        -- [unit] = our plate
local byNameplate = {}   -- [game nameplate] = our plate (weak)
setmetatable(byNameplate, { __mode = "k" })
local pool = {}
local hiddenHooked = setmetatable({}, { __mode = "k" })

local function P() return ns.P() end
local function Readable(v) return not ns.IsSecret(v) and v ~= nil end   -- secret test before the nil compare
-- a yes/no from the game that may be secret: secret counts as "no" (testing a secret boolean is an error)
local function Yes(v) return Readable(v) and v and true or false end
ns.Readable, ns.Yes = Readable, Yes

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
-- reaction colour (1-8): hostile, neutral, friendly (the profile's colours when there is one)
function ns.ReactionColour(r)
    local cols = ns.GetDB and ns.GetDB() and P().colours
    local function c(key, dr, dg, db)
        local v = cols and cols[key]
        if v then return v[1], v[2], v[3] end
        return dr, dg, db
    end
    if not r then return 0.6, 0.6, 0.6 end
    if r <= 3 then return c("hostile", 0.85, 0.22, 0.2) elseif r == 4 then return c("neutral", 0.9, 0.78, 0.2) end
    return c("friendly", 0.3, 0.75, 0.35)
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

-- pure: at most n letters (UTF-8 safe); n = 0 or nil = whole name
function ns.Trim(s, n)
    if not s or not n or n <= 0 then return s end
    local count, cut = 0, nil
    for pos in s:gmatch("()[^\128-\191]") do
        count = count + 1
        if count > n then cut = pos; break end
    end
    return cut and (s:sub(1, cut - 1) .. "…") or s
end

-- pure: 12345 -> "12.3k", 1234567 -> "1.2M"
function ns.Short(v)
    if not v then return "" end
    if v >= 1e6 then return string.format("%.1fM", v / 1e6) end
    if v >= 1e4 then return string.format("%.1fk", v / 1e3) end
    return tostring(math.floor(v + 0.5))
end

-- pure: health text from readable numbers (hp, max) or a percent; fmt = PERCENT | VALUE | BOTH | NONE
function ns.HealthText(fmt, hp, max, pct)
    if fmt == "NONE" then return "" end
    if not pct and hp and max and max > 0 then pct = hp / max * 100 end
    local p = pct and string.format("%d%%", math.floor(pct + 0.5)) or nil
    local v = hp and ns.Short(hp) or nil
    if fmt == "VALUE" then return v or p or "" end
    if fmt == "BOTH" then
        if v and p then return v .. " · " .. p end
        return v or p or ""
    end
    return p or ""
end

local function IsTank()
    local role = P().role
    if role == "TANK" then return true elseif role == "DPS" then return false end
    return UnitGroupRolesAssigned and UnitGroupRolesAssigned("player") == "TANK"
end

local function Font(fs, size)
    local p = P()
    if LFM then LFM:SetFont(fs, p.font or "ARIALN", size, LFM:Flags(p.outline or "OUTLINE"))
    else UI.SetFont(fs, size, "OUTLINE") end
end
local function Texture() return (LFM and LFM:TexturePath(P().texture or "flat", WHITE)) or WHITE end

-- ------------------------------------------------------------ building a plate
-- parent: UIParent (world plates, re-parented to the game's nameplate) or the preview panel
function ns.NewPlate(parent)
    local f = CreateFrame("Frame", nil, parent or UIParent)
    f:SetFrameStrata(parent and parent ~= UIParent and parent:GetFrameStrata() or "BACKGROUND")
    f.glow = f:CreateTexture(nil, "BACKGROUND", nil, -7)
    f.glow:SetTexture(MEDIA .. "shadow")
    f.glow:SetPoint("TOPLEFT", -10, 10); f.glow:SetPoint("BOTTOMRIGHT", 10, -10)
    f.glow:Hide()
    f.health = CreateFrame("StatusBar", nil, f)
    f.health:SetStatusBarTexture(WHITE)
    f.health:SetAllPoints()
    f.bg = f.health:CreateTexture(nil, "BACKGROUND"); f.bg:SetAllPoints(); f.bg:SetColorTexture(0.06, 0.06, 0.07, 0.85)
    f.hl = f.health:CreateTexture(nil, "OVERLAY", nil, 1); f.hl:SetAllPoints(); f.hl:SetColorTexture(1, 1, 1, 0.14); f.hl:Hide()
    f.border = CreateFrame("Frame", nil, f)
    local function edge()
        local t = f.border:CreateTexture(nil, "OVERLAY"); t:SetColorTexture(0, 0, 0, 1)
        return t
    end
    f.edges = { edge(), edge(), edge(), edge() }
    f.text = CreateFrame("Frame", nil, f)            -- texts above the bar's own layers
    f.text:SetAllPoints(); f.text:SetFrameLevel(f.health:GetFrameLevel() + 2)
    f.name = f.text:CreateFontString(nil, "OVERLAY"); f.name:SetWordWrap(false)
    f.level = f.text:CreateFontString(nil, "OVERLAY")
    f.pct = f.text:CreateFontString(nil, "OVERLAY")
    f.raid = f.text:CreateTexture(nil, "OVERLAY")
    f.raid:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcons"); f.raid:Hide()
    if ns.BuildCast then ns.BuildCast(f) end
    if ns.BuildAuras then ns.BuildAuras(f) end
    return f
end

-- every look setting (size, texture, fonts, places); called when a plate is shown and when a setting changes
function ns.Style(f)
    local p = P()
    local w, h = tonumber(p.width) or 130, tonumber(p.height) or 12
    f:SetSize(w, h)
    f.health:SetStatusBarTexture(Texture())
    f.bg:SetColorTexture(0.06, 0.06, 0.07, tonumber(p.bgAlpha) or 0.85)
    -- border
    local bs = tonumber(p.borderSize) or 1
    local e = f.edges
    for _, t in ipairs(e) do t:ClearAllPoints(); t:SetShown(bs > 0) end
    if bs > 0 then
        e[1]:SetPoint("TOPLEFT", f, "TOPLEFT", -bs, bs); e[1]:SetPoint("TOPRIGHT", f, "TOPRIGHT", bs, bs); e[1]:SetHeight(bs)
        e[2]:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", -bs, -bs); e[2]:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", bs, -bs); e[2]:SetHeight(bs)
        e[3]:SetPoint("TOPLEFT", f, "TOPLEFT", -bs, 0); e[3]:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", -bs, 0); e[3]:SetWidth(bs)
        e[4]:SetPoint("TOPRIGHT", f, "TOPRIGHT", bs, 0); e[4]:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", bs, 0); e[4]:SetWidth(bs)
    end
    f.glow:SetVertexColor(C.accent[1], C.accent[2], C.accent[3], 0.9)
    -- name
    Font(f.name, tonumber(p.nameSize) or 11)
    f.name:ClearAllPoints()
    if p.namePos == "INSIDE" then
        f.name:SetPoint("LEFT", f, "LEFT", 3, 0)
        f.name:SetPoint("RIGHT", f, "RIGHT", -34, 0)
        f.name:SetJustifyH("LEFT")
    else
        f.name:SetPoint("BOTTOM", f, "TOP", 0, 3 + bs)
        f.name:SetWidth(w + 40)
        f.name:SetJustifyH("CENTER")
    end
    f.name:SetShown(p.name ~= false)
    -- level
    Font(f.level, tonumber(p.levelSize) or 10)
    f.level:ClearAllPoints()
    if p.levelPos == "NAME" and p.name ~= false and p.namePos ~= "INSIDE" then
        f.level:SetPoint("BOTTOMLEFT", f, "TOPLEFT", 0, 3 + bs)
    else
        f.level:SetPoint("LEFT", f, "RIGHT", 3 + bs, 0)
    end
    f.level:SetShown(p.level ~= false)
    -- health text
    Font(f.pct, tonumber(p.healthSize) or 9)
    f.pct:ClearAllPoints()
    local hp = p.healthPos or "RIGHT"
    f.pct:SetPoint(hp, f, hp, hp == "LEFT" and 3 or (hp == "RIGHT" and -3 or 0), 0)
    f.pct:SetShown((p.healthFormat or "PERCENT") ~= "NONE" and p.healthText ~= false)
    -- raid icon
    local rs = tonumber(p.raidSize) or 18
    f.raid:SetSize(rs, rs)
    f.raid:ClearAllPoints()
    if p.raidPos == "TOP" then f.raid:SetPoint("BOTTOM", f.name, "TOP", 0, 2)
    elseif p.raidPos == "RIGHT" then f.raid:SetPoint("LEFT", f, "RIGHT", 22, 0)
    else f.raid:SetPoint("RIGHT", f, "LEFT", -4 - bs, 0) end
    if ns.StyleCast then ns.StyleCast(f) end
    if ns.StyleAuras then ns.StyleAuras(f) end
end

local function Forbidden(fr) return fr and fr.IsForbidden and fr:IsForbidden() or false end
ns.Forbidden = Forbidden
local function Acquire()
    -- 0.3.1: a pooled plate that got locked by the game (it sat on a plate that turned forbidden) is dropped
    while #pool > 0 do
        local f = table.remove(pool)
        if not Forbidden(f) then return f end
    end
    return ns.NewPlate(UIParent)
end

-- ------------------------------------------------------------ painting (world plates)
local function PaintHealth(f)
    local u = f.unit
    local hp, max = UnitHealth(u), UnitHealthMax(u)
    f.health:SetMinMaxValues(0, max or 1)
    f.health:SetValue(hp or 0)
    local fmt = P().healthFormat or "PERCENT"
    if P().healthText == false then fmt = "NONE" end
    if fmt == "NONE" then f.pct:SetText(""); return end
    local pct
    if UnitHealthPercent and CurveConstants and CurveConstants.ScaleTo100 then
        local ok, v = pcall(UnitHealthPercent, u, true, CurveConstants.ScaleTo100)
        if ok then pct = v end
    end
    local hpR = Readable(hp) and hp or nil
    local maxR = Readable(max) and max or nil
    if pct ~= nil and not Readable(pct) then
        -- a secret percent can be shown, not read
        if fmt == "PERCENT" or not hpR then
            if not pcall(f.pct.SetFormattedText, f.pct, "%d%%", pct) then f.pct:SetText("") end
            return
        end
        pct = nil
    end
    f.pct:SetText(ns.HealthText(fmt, hpR, maxR, pct))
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
        if UnitIsTapDenied and Yes(UnitIsTapDenied(u)) then
            local t = P().colours and P().colours.tapped or { 0.55, 0.55, 0.55 }
            r, g, b = t[1], t[2], t[3]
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
    -- only the setter's own colour is kept on the bar (nothing else paints it): skip the call when unchanged
    local h = f.health
    if h.paintR ~= r or h.paintG ~= g or h.paintB ~= b then
        h.paintR, h.paintG, h.paintB = r, g, b
        h:SetStatusBarColor(r, g, b)
    end
end

-- 0.5.6: the colour of a level, asked to the game for this very unit, as its own target frame does.
-- GetQuestDifficultyColor (used before) follows the quest rule: on Forever it turned grey too early.
-- When the game does not answer: the rule of its own nameplate level (Blizzard_NamePlateLevelFrame, Camelot).
function ns.LevelColour(unit, level)
    if level <= 0 then return 1, 0.2, 0.2 end
    if C_PlayerInfo and C_PlayerInfo.GetContentDifficultyCreatureForPlayer and GetDifficultyColor then
        local ok, d = pcall(C_PlayerInfo.GetContentDifficultyCreatureForPlayer, unit)
        if ok and Readable(d) and d then
            local c = GetDifficultyColor(d)
            if c then return c.r, c.g, c.b end
        end
    end
    local mine = UnitEffectiveLevel and UnitEffectiveLevel("player") or UnitLevel("player")
    local range = C_QuestLog and C_QuestLog.GetTrivialRange and C_QuestLog.GetTrivialRange()
    if QuestDifficultyColors and Readable(mine) and mine and Readable(range) and range then
        local diff = level - mine
        local c = QuestDifficultyColors[(diff < -range and "trivial") or (diff <= -3 and "standard")
            or (diff <= 2 and "difficult") or (diff <= 4 and "verydifficult") or "impossible"]
        if c then return c.r, c.g, c.b end
    end
    return 1, 0.82, 0
end

local ELITE = { elite = true, rareelite = true, worldboss = true }
local function PaintText(f)
    local u = f.unit
    local p = P()
    local name = UnitName(u)
    if Readable(name) and name then
        f.name:SetText(ns.Trim(name, tonumber(p.nameMax) or 0))
    else
        f.name:SetText(name)       -- the game's own text, shown as it is (no "or" on a possibly hidden value)
    end
    local nr, ng, nb = 1, 1, 1
    if p.nameClass and Yes(UnitIsPlayer(u)) then
        local _, class = UnitClass(u)
        local c = Readable(class) and class and RAID_CLASS_COLORS[class]
        if c then nr, ng, nb = c.r, c.g, c.b end
    end
    f.name:SetTextColor(nr, ng, nb)
    if p.level ~= false then
        local lvl = UnitLevel(u)
        if Readable(lvl) then
            local plus = ""
            if p.elite and UnitClassification then
                local cl = UnitClassification(u)
                if Readable(cl) and ELITE[cl] then plus = "+" end
            end
            f.level:SetText((lvl > 0 and lvl or "??") .. plus); f.level:SetTextColor(ns.LevelColour(u, lvl))
        else f.level:SetText("") end
    else f.level:SetText("") end
end

-- 0.5.2: the game always gives an addon the marker as a secret number: it cannot be read or compared, but it can be
-- tested for "no marker" (a plain truth test, as oUF and the game's target frame do) and handed to the texture
local function PaintRaid(f)
    local idx = P().raidIcon ~= false and GetRaidTargetIndex(f.unit)
    if idx then SetRaidTargetIconTexture(f.raid, idx); f.raid:Show() else f.raid:Hide() end
end

-- target look (also used by the preview with isTarget / hasTarget given)
function ns.PaintTargetLook(f, isTarget, hasTarget)
    local p = P()
    f:SetScale(isTarget and (tonumber(p.targetScale) or 1) or 1)
    f:SetAlpha((hasTarget and not isTarget) and (tonumber(p.otherAlpha) or 1) or 1)
    local accent = isTarget and p.targetBorder ~= false
    for _, e in ipairs(f.edges) do
        if accent then e:SetColorTexture(C.accent[1], C.accent[2], C.accent[3], 1) else e:SetColorTexture(0, 0, 0, 1) end
    end
    f.glow:SetShown(isTarget and p.targetGlow and true or false)
end
local function PaintTarget(f)
    ns.PaintTargetLook(f, Yes(UnitIsUnit(f.unit, "target")), Yes(UnitExists("target")))
end

local function PaintMouseover(f)
    f.hl:SetShown(P().mouseover ~= false and f.unit and Yes(UnitIsUnit(f.unit, "mouseover")) or false)
end

local function Paint(f)
    if f.fake then if ns.PaintFake then ns.PaintFake(f) end return end
    PaintHealth(f); PaintColour(f); PaintText(f); PaintTarget(f); PaintMouseover(f)
    ns.Safe("raid icon", PaintRaid, f)
    if ns.UpdateCast then ns.UpdateCast(f) end
    if ns.UpdateAuras then ns.UpdateAuras(f) end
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
-- takes the game's frame itself (kept on our plate at Added): reading nameplate.UnitFrame at REMOVED can find it already cleared
local function ShowGame(uf)
    if uf and not (uf.IsForbidden and uf:IsForbidden()) then uf:SetAlpha(1) end
end

local function Wanted(unit)
    if not P().enabled then return false end
    if Yes(UnitIsPlayer(unit)) and Yes(UnitIsFriend("player", unit)) and not P().friendlyPlayers then return false end
    if Yes(UnitIsUnit(unit, "player")) then return false end
    return true
end

-- 0.3.1: a plate is first recorded and the game's own plate hidden, then styled and painted, each step on its own:
-- in 0.3.0 an error in the style (a debuff button locked by the game) stopped everything before the plate was
-- recorded or the game's plate hidden: the unpainted bar showed white, the game's plate stayed visible, and the
-- lost plate stayed on the nameplate (several white bars, in front of or behind the game's plate).
local function Removed(unit)
    local f = plates[unit]
    if not f then return end
    plates[unit] = nil
    if f.nameplate then byNameplate[f.nameplate] = nil end
    ShowGame(f.gameFrame)
    f.unit, f.nameplate, f.gameFrame = nil, nil, nil
    if Forbidden(f) then return end            -- locked by the game: not reused
    f:Hide(); f:SetParent(UIParent)
    if ns.StopCast then ns.Safe("stop cast", ns.StopCast, f) end
    if ns.StopAuras then ns.Safe("stop auras", ns.StopAuras, f) end
    pool[#pool + 1] = f
end

-- Enemy player alert (off by default). Driven only by the nameplate events and unit queries: the combat log is not
-- readable by addons, so there is no "killed by" alert. One alert per player per window, keyed by GUID, or by name
-- when the GUID is hidden (secret). Old entries are dropped once the table grows.
local ALERT_WINDOW = 60
local lastAlert, alertCount = {}, 0
function ns.EnemyPlayerAlert(unit)
    local p = P()
    if not p.enemyAlert then return end
    if not (UnitIsPlayer and Yes(UnitIsPlayer(unit))) then return end
    if not (UnitIsEnemy and Yes(UnitIsEnemy("player", unit))) then return end
    local name = UnitName(unit)
    local guid = UnitGUID and UnitGUID(unit)
    local key = (Readable(guid) and guid) or (Readable(name) and name) or nil
    if not key then return end
    local now = GetTime()
    if lastAlert[key] and now - lastAlert[key] < ALERT_WINDOW then return end
    if alertCount > 200 then
        local keep, n = {}, 0
        for k, t in pairs(lastAlert) do if now - t < ALERT_WINDOW then keep[k] = t; n = n + 1 end end
        lastAlert, alertCount = keep, n
    end
    lastAlert[key] = now; alertCount = alertCount + 1
    if p.enemyAlertSound ~= false and SOUNDKIT and SOUNDKIT.RAID_WARNING and PlaySound then
        pcall(PlaySound, SOUNDKIT.RAID_WARNING)
    end
    if p.enemyAlertText ~= false then
        local who = Readable(name) and name or "An enemy player"
        local text = who .. " is nearby"
        if UIErrorsFrame and UIErrorsFrame.AddMessage then UIErrorsFrame:AddMessage(text, C.accent[1], C.accent[2], C.accent[3])
        else ns.Print(text) end
    end
end

local function Added(unit, quiet)
    if not quiet then ns.Safe("alert", ns.EnemyPlayerAlert, unit) end   -- quiet at /reload: plates already on screen
    local nameplate = C_NamePlate.GetNamePlateForUnit(unit)
    if not nameplate or Forbidden(nameplate) then return end
    if plates[unit] then Removed(unit) end          -- the token came back without a REMOVED
    local old = byNameplate[nameplate]
    if old and old.unit then Removed(old.unit) end  -- this nameplate still carried another plate
    if not Wanted(unit) then return end
    local f = Acquire()
    f.unit, f.nameplate = unit, nameplate
    plates[unit] = f
    byNameplate[nameplate] = f
    f:SetParent(nameplate)
    -- above the game's plate, in its strata (a BACKGROUND plate could end up behind it)
    f:SetFrameStrata(nameplate:GetFrameStrata())
    local uf = nameplate.UnitFrame
    f.gameFrame = uf                          -- kept, so REMOVED can show the same frame again
    local base = (uf and not Forbidden(uf) and uf:GetFrameLevel()) or nameplate:GetFrameLevel()
    f:SetFrameLevel(base + 5)
    f:ClearAllPoints(); f:SetPoint("CENTER", nameplate, "CENTER", 0, 0)
    HideGame(nameplate)
    ns.Safe("style", ns.Style, f)
    f:Show()
    ns.Safe("paint", Paint, f)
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
    -- your own level changes the colour of every level on screen (read a moment later, once the game has it)
    ns.On("PLAYER_LEVEL_UP", function()
        if C_Timer and C_Timer.After then C_Timer.After(0.5, function() ns.ForEachPlate(function(f) ns.Safe("paint", PaintText, f) end) end) end
    end)
    ns.On("UNIT_FACTION", ForUnit(PaintColour))
    ns.On("UNIT_FLAGS", ForUnit(PaintColour))
    ns.On("UNIT_THREAT_LIST_UPDATE", ForUnit(PaintColour))
    ns.On("UNIT_THREAT_SITUATION_UPDATE", function() ns.ForEachPlate(PaintColour) end)
    -- the game can settle its target state a frame after the event: a second pass on the next frame
    ns.On("PLAYER_TARGET_CHANGED", function()
        ns.ForEachPlate(PaintTarget)
        if C_Timer and C_Timer.After then C_Timer.After(0, function() ns.ForEachPlate(PaintTarget) end) end
    end)
    ns.On("RAID_TARGET_UPDATE", function() ns.ForEachPlate(function(f) ns.Safe("raid icon", PaintRaid, f) end) end)
    ns.On("PLAYER_REGEN_ENABLED", function() ns.ForEachPlate(PaintColour) end)
    -- mouseover: the event says when a new unit is under the mouse; a light check notices when it leaves
    ns.On("UPDATE_MOUSEOVER_UNIT", function() ns.ForEachPlate(PaintMouseover) end)
    if C_Timer and C_Timer.NewTicker then
        C_Timer.NewTicker(0.2, function()
            if not Yes(UnitExists("mouseover")) then for _, f in pairs(plates) do if f.hl:IsShown() then f.hl:Hide() end end end
        end)
    end
    ns.RebuildImportant()
    ns.OnSetting(function()
        ns.RebuildImportant()
        for _, f in pairs(plates) do ns.Style(f); Paint(f) end
    end)
    -- plates already on screen (a /reload)
    for _, np in ipairs(C_NamePlate.GetNamePlates() or {}) do
        local unit = np.namePlateUnitToken or (np.UnitFrame and np.UnitFrame.unit)
        if unit and not ns.IsSecret(unit) then ns.Safe("added", Added, unit, true) end
    end
end)
