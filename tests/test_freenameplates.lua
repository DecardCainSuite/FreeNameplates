local ns = NS
local pass, fail = 0, 0
local function eq(n, g, w) if g == w then pass = pass + 1 else fail = fail + 1; io.write("FAIL " .. n .. "\n   got:  " .. tostring(g) .. "\n   want: " .. tostring(w) .. "\n") end end
NP = CreateFrame("Frame", "NP1"); NP.UnitFrame = CreateFrame("Frame", "NP1UF")
NP.UnitFrame.SetAlpha = function(self, a) self._alpha = a end
C_NamePlate = { GetNamePlateForUnit = function(u) if u == "nameplate1" then return NP end end, GetNamePlates = function() return {} end }
UnitHealth = function() return SECRET end
UnitHealthMax = function() return 1000 end
UnitIsPlayer = function() return false end
UnitIsFriend = function() return false end
UnitIsUnit = function(a, b) return a == "nameplate1" and b == "target" end
UnitExists = function() return true end
UnitIsTapDenied = function() return false end
UnitReaction = function() return 2 end
UnitAffectingCombat = function() return true end
UnitThreatSituation = function() return 3 end
UnitGroupRolesAssigned = function() return "NONE" end
UnitName = function() return "Defias Thug" end
UnitLevel = function() return 18 end
GetQuestDifficultyColor = function() return { r = 1, g = 1, b = 0 } end
GetRaidTargetIndex = function() return nil end
UnitCastingInfo = function() return nil end
UnitChannelInfo = function() return nil end
UnitHealthPercent = nil
FIRE("ADDON_LOADED", "FreeNameplates"); FIRE("PLAYER_LOGIN")
eq("no init error", #(FreeNameplatesDB.errors or {}), 0)
for _, e in ipairs(FreeNameplatesDB.errors or {}) do io.write("  init error: " .. e.where .. ": " .. e.msg .. "\n") end
local r = ns.ThreatColour(3, false); eq("dps aggro red", r, 0.9)
local r2, g2 = ns.ThreatColour(3, true); eq("tank holds green", g2, 0.8)
eq("safe dps keeps colour", ns.ThreatColour(0, false), nil)
local rr = ns.ReactionColour(2); eq("hostile red", rr, 0.85)
eq("cast progress", ns.CastProgress(1000, 3000, 2, false), 0.5)
eq("channel progress", ns.CastProgress(1000, 3000, 2.5, true), 0.25)
FIRE("NAME_PLATE_UNIT_ADDED", "nameplate1")
local f = ns.PlateFor("nameplate1")
eq("plate made", f ~= nil, true)
eq("game plate hidden", NP.UnitFrame._alpha, 0)
eq("pct empty when secret", f and f.pct._text, "")
FIRE("NAME_PLATE_UNIT_REMOVED", "nameplate1")
eq("plate released", ns.PlateFor("nameplate1"), nil)
eq("game plate back", NP.UnitFrame._alpha, 1)
eq("no runtime error", #(FreeNameplatesDB.errors or {}), 0)
for _, e in ipairs(FreeNameplatesDB.errors or {}) do io.write("  error: " .. e.where .. ": " .. e.msg .. "\n") end
io.write(string.format("%d passed, %d failed\n", pass, fail))
pass, fail = 0, 0
local set = ns.NameSet(" Defias Pillager, van Cleef ,,")
eq("name set", set["defias pillager"] and set["van cleef"], true)
eq("execute in", ns.InExecute(15, 20), true); eq("execute out", ns.InExecute(25, 20), false); eq("execute off", ns.InExecute(5, 0), false)
io.write(string.format("0.2: %d passed, %d failed\n", pass, fail))

-- 0.3: look, texts, debuffs, preview
pass, fail = 0, 0
eq("hp percent", ns.HealthText("PERCENT", 720, 1000), "72%")
eq("hp value", ns.HealthText("VALUE", 12345, 20000), "12.3k")
eq("hp both", ns.HealthText("BOTH", 893, 1240), "893 · 72%")
eq("hp none", ns.HealthText("NONE", 1, 2), "")
eq("hp pct only", ns.HealthText("VALUE", nil, nil, 40), "40%")
eq("trim", ns.Trim("Defias Pillager", 6), "Defias…")
eq("trim off", ns.Trim("Defias", 0), "Defias")
eq("trim utf8", ns.Trim("Élodie", 3), "Élo…")
eq("filter mine", ns.DebuffFilter("mine"), "HARMFUL|PLAYER")
eq("filter all", ns.DebuffFilter("all"), "HARMFUL")
local pt, rel, x, y = ns.DebuffAnchor("ABOVE", true, 11, true, 10, 3, 1)
eq("debuffs above name", pt .. rel .. y, "BOTTOMLEFTTOPLEFT18")
pt, rel, x, y = ns.DebuffAnchor("BELOW", true, 11, true, 10, 3, 1)
eq("debuffs under cast", pt .. y, "TOPLEFT-18")
eq("cast timer", ns.CastTimer(1000, 3000, 1.6), "1.4")
-- a profile from 0.2 gets every new key
local old = ns.Prepare({ width = 150, healthText = false })
eq("old keeps width", old.width, 150)
eq("old gets debuffs", old.debuffs, true)
eq("old gets colours", old.colours.hostile[1], 0.85)
-- world plate with the new settings
local p = ns.P(); p.healthFormat = "BOTH"; p.nameMax = 4; p.debuffWho = "all"
UnitHealth = function() return 500 end
FIRE("NAME_PLATE_UNIT_ADDED", "nameplate1")
local f2 = ns.PlateFor("nameplate1")
eq("both format", f2 and f2.pct._text, "500 · 50%")
eq("name trimmed", f2 and f2.name._text, "Defi…")
eq("level text", f2 and f2.level._text, "18")
FIRE("NAME_PLATE_UNIT_REMOVED", "nameplate1")
-- options with the preview
ns.Toggle()
local fakes = 0
for _, fr in ipairs(ALLFRAMES) do if fr.fake then fakes = fakes + 1 end end
eq("preview plates", fakes, 4)
for _, fr in ipairs(ALLFRAMES) do if fr.fake then ns.Style(fr); ns.PaintFake(fr) end end
for _, fr in ipairs(ALLFRAMES) do if fr.fake and fr.sample.name == "Defias Pillager" then eq("fake name", fr.name._text, "Defi…") end end
p.debuffPos = "BELOW"; p.namePos = "INSIDE"; p.castBar = false; ns.Changed()
eq("no error after options", #(FreeNameplatesDB.errors or {}), 0)
for _, e in ipairs(FreeNameplatesDB.errors or {}) do io.write("  error: " .. e.where .. ": " .. e.msg .. "\n") end
io.write(string.format("0.3: %d passed, %d failed\n", pass, fail))

-- Free UI look (0.3)
do
    local ok0, bad0 = pass, fail
    local L = LibStub("LibFreeLayout-1.0")
    L:ApplyLayout({}, {})
    eq("freeui: profile", ns.profiles and ns.profiles:Current(), "Free UI")
    eq("freeui: width", ns.P().width, 150)
    eq("freeui: font", ns.P().font, "ARIALN")
    io.write(string.format("freeui: %d passed, %d failed\n", pass - ok0, fail - bad0))
end

-- 0.3.1: a style error (a debuff button locked by the game) must not leave a white, unrecorded plate
do
    pass, fail = 0, 0
    local realStyle = ns.Style
    ns.Style = function() error("calling 'SetSize' on bad self") end
    NP.UnitFrame._alpha = 1
    FIRE("NAME_PLATE_UNIT_ADDED", "nameplate1")
    local f3 = ns.PlateFor("nameplate1")
    eq("0.3.1 plate recorded despite style error", f3 ~= nil, true)
    eq("0.3.1 game plate hidden despite style error", NP.UnitFrame._alpha, 0)
    eq("0.3.1 painted anyway", f3 and f3.level._text, "18")
    -- ADDED again without REMOVED: one plate, the old one released
    ns.Style = realStyle
    FIRE("NAME_PLATE_UNIT_ADDED", "nameplate1")
    local f4 = ns.PlateFor("nameplate1")
    eq("0.3.1 re-add gives one plate", f4 ~= nil, true)
    FIRE("NAME_PLATE_UNIT_REMOVED", "nameplate1")
    eq("0.3.1 released", ns.PlateFor("nameplate1"), nil)
    -- 0.3.4: the game's plate comes back even when the nameplate has lost its UnitFrame before REMOVED
    NP.UnitFrame._alpha = 1
    FIRE("NAME_PLATE_UNIT_ADDED", "nameplate1")
    eq("0.3.4 game plate hidden", NP.UnitFrame._alpha, 0)
    local savedUF = NP.UnitFrame
    NP.UnitFrame = nil
    FIRE("NAME_PLATE_UNIT_REMOVED", "nameplate1")
    NP.UnitFrame = savedUF
    eq("0.3.4 game plate back after UnitFrame cleared", savedUF._alpha, 1)
    -- a forbidden button is dropped, not styled
    local fb = CreateFrame("Frame"); fb.IsForbidden = function() return true end
    fb.SetSize = function() error("forbidden") end
    io.write(string.format("0.3.1: %d passed, %d failed\n", pass, fail))
end

-- 0.5.1: the spell icon is a square as high as both bars, and the raid icon makes room for it during a cast
do
    pass, fail = 0, 0
    local p = ns.P()
    p.height, p.castHeight, p.castGap, p.borderSize, p.castIcon, p.raidPos = 12, 10, 3, 1, true, "LEFT"
    local f = CreateFrame("Frame"); f.raid = f:CreateTexture()
    ns.BuildCast(f)
    local w, x
    f.cast.icon.SetWidth = function(_, v) w = v end
    f.raid.SetPoint = function(_, _, _, _, v) x = v end
    f.cast:Hide(); ns.StyleCast(f)
    eq("icon width", w, 26); eq("raid icon, no cast", x, -5)
    f.cast:Show(); ns.PlaceRaid(f)
    eq("raid icon, cast", x, -34)
    p.castIcon = false; ns.PlaceRaid(f)
    eq("raid icon, cast without icon", x, -5)
    p.castIcon = true; ns.StopCast(f)
    eq("raid icon, cast over", x, -5)
    x = nil; p.raidPos = "TOP"; ns.PlaceRaid(f)
    eq("raid icon on top is left alone", x, nil)
    io.write(string.format("0.5.1: %d passed, %d failed\n", pass, fail))
end

-- 0.5.2: a secret marker is shown, handed as it is to the game's function; no marker or option off hides the icon
do
    pass, fail = 0, 0
    local p, given = ns.P(), nil
    local index, setter = GetRaidTargetIndex, SetRaidTargetIconTexture
    local marker = SECRET
    p.raidIcon = true
    GetRaidTargetIndex = function() return marker end
    SetRaidTargetIconTexture = function(_, i) given = i end
    FIRE("NAME_PLATE_UNIT_ADDED", "nameplate1")
    local f = ns.PlateFor("nameplate1")
    eq("secret marker shown", f.raid:IsShown(), true); eq("marker handed over", given, SECRET)
    marker = nil; FIRE("RAID_TARGET_UPDATE")
    eq("marker removed", f.raid:IsShown(), false)
    marker = SECRET; FIRE("RAID_TARGET_UPDATE")
    eq("marker set on a shown plate", f.raid:IsShown(), true)
    p.raidIcon = false; FIRE("RAID_TARGET_UPDATE")
    eq("option off", f.raid:IsShown(), false)
    p.raidIcon = true
    FIRE("NAME_PLATE_UNIT_REMOVED", "nameplate1")
    GetRaidTargetIndex, SetRaidTargetIconTexture = index, setter
    io.write(string.format("0.5.2: %d passed, %d failed\n", pass, fail))
end

-- 0.5.4: aura buttons are locked while auras are secret, except inside initializeFrame, and IsForbidden says false
do
    pass, fail = 0, 0
    eq("0.5.4 containers on", ns.USE_AURA_CONTAINERS, true)
    local locked, inside, denied, button = false, false, 0, nil
    local realCreate = CreateFrame
    CreateFrame = function(kind, name, parent, ...)
        local f = realCreate(kind, name, parent, ...)
        if kind == "AuraContainer" then
            f.AddAuraGroup = function(self, key, filter, opts)
                button = realCreate("Button", nil, self)
                button.IsForbidden = function() return false end
                button.SetSize = function(b, w)
                    if locked and not inside then
                        denied = denied + 1
                        error("calling 'SetSize' on bad self (Attempt to access forbidden object from code tainted by an AddOn)")
                    end
                    b._w, b._sets = w, (b._sets or 0) + 1
                end
                inside = true; opts.initializeFrame(button); inside = false
            end
        end
        return f
    end
    FreeNameplatesDB.errors = {}
    locked = true
    local f = ns.CreatePlate and ns.CreatePlate() or nil
    if not f then
        f = realCreate("Frame"); ns.BuildAuras(f)
    end
    ns.P().debuffSize = 18
    ns.StyleAuras(f)
    eq("0.5.4 new button styled while locked", button and button._w, 18)
    for _ = 1, 20 do ns.StyleAuras(f) end
    eq("0.5.4 same settings: button left alone", denied, 0)
    eq("0.5.4 styled once", button and button._sets, 1)
    ns.P().debuffSize = 24
    ns.StyleAuras(f)
    eq("0.5.4 refused change", button and button._w, 18)
    TIMERS = {}
    locked = false
    FIRE("PLAYER_REGEN_ENABLED")
    for _, fn in ipairs(TIMERS) do fn() end
    eq("0.5.4 change applied once unlocked", button and button._w, 24)
    eq("0.5.4 nothing logged", #FreeNameplatesDB.errors, 0)
    for _, e in ipairs(FreeNameplatesDB.errors) do io.write("  error: " .. e.where .. ": " .. e.msg .. "\n") end
    CreateFrame = realCreate
    io.write(string.format("0.5.4: %d passed, %d failed\n", pass, fail))
end

-- 0.5.6: the level takes the game's colour for the unit, not the quest colour
do
    pass, fail = 0, 0
    local names = { [0] = "trivial", "standard", "difficult", "verydifficult", "impossible" }
    QuestDifficultyColors = { trivial = { r = 0.5, g = 0.5, b = 0.5 }, standard = { r = 0.25, g = 0.75, b = 0.25 },
        difficult = { r = 1, g = 0.82, b = 0 }, verydifficult = { r = 1, g = 0.5, b = 0.25 }, impossible = { r = 1, g = 0.1, b = 0.1 } }
    GetDifficultyColor = function(d) return QuestDifficultyColors[names[d]] end
    GetQuestDifficultyColor = function() return QuestDifficultyColors.trivial end
    local answer
    C_PlayerInfo = C_PlayerInfo or {}
    C_PlayerInfo.GetContentDifficultyCreatureForPlayer = function() if answer == "error" then error("no unit") end return answer end
    local function is(label, level, want)
        local r, g, b = ns.LevelColour("nameplate1", level)
        local c = QuestDifficultyColors[want]
        eq(label, r .. "/" .. g .. "/" .. b, c.r .. "/" .. c.g .. "/" .. c.b)
    end
    for d = 0, 4 do answer = d; is("0.5.6 game says " .. names[d], 53, names[d]) end
    -- on the plate itself
    answer = 1
    local lr, lg, lb
    UnitLevel = function() return 53 end
    FIRE("NAME_PLATE_UNIT_ADDED", "nameplate1")
    local f = ns.PlateFor("nameplate1")
    f.level.SetTextColor = function(_, r, g, b) lr, lg, lb = r, g, b end
    FIRE("UNIT_LEVEL", "nameplate1")
    eq("0.5.6 plate text", f.level._text:gsub("%+", ""), "53")
    eq("0.5.6 plate green", lr .. "/" .. lg .. "/" .. lb, "0.25/0.75/0.25")
    -- no usable answer: the rule of the game's own nameplate
    UnitEffectiveLevel = function() return 60 end
    C_QuestLog = C_QuestLog or {}; C_QuestLog.GetTrivialRange = function() return 8 end
    for _, a in ipairs({ "error", SECRET }) do
        answer = a
        is("0.5.6 fallback 51", 51, "trivial"); is("0.5.6 fallback 53", 53, "standard"); is("0.5.6 fallback 57", 57, "standard")
        is("0.5.6 fallback 58", 58, "difficult"); is("0.5.6 fallback 63", 63, "verydifficult"); is("0.5.6 fallback 65", 65, "impossible")
    end
    eq("0.5.6 skull", (select(2, ns.LevelColour("nameplate1", -1))), 0.2)
    eq("0.5.6 nothing logged", #FreeNameplatesDB.errors, 0)
    io.write(string.format("0.5.6: %d passed, %d failed\n", pass, fail))
end
