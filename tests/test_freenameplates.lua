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
