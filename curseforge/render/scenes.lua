-- Free Nameplates: made-up units on the game's nameplates, painted by the addon's own plates; then the options.

SlashCmdList, UISpecialFrames = SlashCmdList or {}, UISpecialFrames or {}
NO_FRAME.AuraContainer = true          -- filled by the game itself: only the options' preview has sample icons
local U, ROLE = {}, "DAMAGER"
local function T(u) return U[u] end
function UnitName(u) if u == "player" then return "Decard" end return T(u) and T(u).name end
function UnitLevel(u) return u == "player" and 24 or T(u).level end
function UnitClass(u) if u == "player" then return "Hunter", "HUNTER" end return T(u).class, T(u).class end
function UnitHealth(u) return math.floor(T(u).hp * T(u).max) end
function UnitHealthMax(u) return T(u).max end
function UnitIsPlayer(u) return u == "player" or T(u) and T(u).class ~= nil or false end
function UnitIsFriend() return false end
function UnitIsEnemy() return true end
function UnitIsUnit(a, b) return a == b or b == "target" and T(a) and T(a).target or false end
function UnitExists(u) if u == "target" then for _, x in pairs(U) do if x.target then return true end end return false end return U[u] ~= nil end
function UnitReaction(u) return T(u).reaction or 2 end
function UnitClassification(u) return T(u).elite and "elite" or "normal" end
function UnitAffectingCombat() return true end
function UnitThreatSituation(_, u) return T(u).threat end
function UnitGroupRolesAssigned() return ROLE end
function GetRaidTargetIndex(u) return T(u).raid end
function UnitCastingInfo(u)
    local c = T(u).cast
    if c then return c[1], "", "Interface\\Icons\\" .. c[2], (NOW - c[3]) * 1000, (NOW - c[3] + c[4]) * 1000, false, nil, c[5] or false end
end
function UnitChannelInfo() end

local PLATES = {}
C_NamePlate = { GetNamePlateForUnit = function(u) return PLATES[u] end, GetNamePlates = function() return {} end }
-- a "world" with nameplates at the given places; the addon hears of each one as in the game
local function World(w, h, list)
    for u in pairs(PLATES) do Fire("NAME_PLATE_UNIT_REMOVED", u) end
    U, PLATES = {}, {}
    local world = CreateFrame("Frame", nil, UIParent); world:SetPoint("CENTER"); world:SetSize(w, h)
    for i, s in ipairs(list) do
        local u = "nameplate" .. i
        local np = CreateFrame("Frame", nil, world); np:SetSize(130, 40); np:SetPoint("CENTER", world, "TOPLEFT", s.x, -s.y)
        U[u], PLATES[u] = s, np
    end
    for i in ipairs(list) do Fire("NAME_PLATE_UNIT_ADDED", "nameplate" .. i) end
    Settle(); Advance(0.05)
    return world
end
local FIRE, HEAL, POLY, BOLT = "Spell_Fire_FlameBolt", "Spell_Holy_FlashHeal", "Spell_Nature_Polymorph", "Spell_Shadow_ShadowBolt"
local function Options(page) if not FreeNameplatesOptions or not FreeNameplatesOptions:IsShown() then ns.Toggle() end; Press(FreeNameplatesOptions, page); Advance(1.4); return FreeNameplatesOptions end

SCENES = {
    { "plates", function()
        return World(430, 250, {
            { x = 215, y = 125, name = "Defias Pillager", level = 25, hp = 0.72, max = 1240, target = true, raid = 8, cast = { "Fireball", FIRE, 1.6, 2.5 } },
            { x = 100, y = 45, name = "Defias Overseer", level = 27, hp = 1, max = 1480, elite = true },
            { x = 330, y = 40, name = "Riverpaw Gnoll", level = 20, hp = 0.91, max = 620, reaction = 4 },
            { x = 100, y = 205, name = "Harvest Reaper", level = 24, hp = 0.17, max = 900, raid = 1 },
            { x = 330, y = 210, name = "Corveth", level = 26, hp = 0.55, max = 1620, class = "MAGE" },
        })
    end },
    { "damage", function()
        GROUP = true
        return World(560, 60, {
            { x = 90, y = 32, name = "Moonwalker", level = 23, hp = 0.83, max = 1900, elite = true, threat = 0 },
            { x = 280, y = 32, name = "Fel Steed", level = 24, hp = 0.64, max = 2100, elite = true, threat = 1 },
            { x = 470, y = 32, name = "Haunted Servitor", level = 22, hp = 0.42, max = 1700, elite = true, threat = 3 },
        })
    end },
    { "tank", function()
        ROLE = "TANK"
        return World(560, 60, {
            { x = 90, y = 32, name = "Moonwalker", level = 23, hp = 0.83, max = 1900, elite = true, threat = 3 },
            { x = 280, y = 32, name = "Fel Steed", level = 24, hp = 0.64, max = 2100, elite = true, threat = 2 },
            { x = 470, y = 32, name = "Haunted Servitor", level = 22, hp = 0.42, max = 1700, elite = true, threat = 0 },
        })
    end },
    { "cast", function()
        GROUP, ROLE = false, "DAMAGER"
        return World(230, 170, {
            { x = 118, y = 32, name = "Defias Conjurer", level = 25, hp = 0.88, max = 1100, cast = { "Flash Heal", HEAL, 0.9, 1.5 } },
            { x = 118, y = 85, name = "Corveth", level = 26, hp = 0.55, max = 1620, class = "MAGE", cast = { "Polymorph", POLY, 0.8, 1.5, true } },
            { x = 118, y = 138, name = "Shadowsworn Adept", level = 24, hp = 0.36, max = 980, cast = { "Shadow Bolt", BOLT, 1.4, 1.7 } },
        })
    end },
    { "options", function() World(10, 10, {}); return Options("General") end },
    { "debuffs", function() return Options("Debuffs") end },
}
