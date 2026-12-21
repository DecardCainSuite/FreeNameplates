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
                     icon = MEDIA .. "icon", circle = MEDIA .. "circle", shadow = MEDIA .. "shadow", w = 820, h = 800,
                     bottom = PREVIEW_H,
                     nav = {
                         { "Plates", { { "general", "General" }, { "threat", "Threat and alerts" }, { "size", "Size" }, { "media", "Texture and font" } } },
                         { "Texts", { { "name", "Name and level" }, { "health", "Health and raid icon" } } },
                         { "Parts", { { "cast", "Cast bar" }, { "debuffs", "Debuffs" }, { "colours", "Colours" } } },
                         { false, { { "profiles", "Profiles" } } },
                     } })
-- kit.o.tabs = { { "general", "General" }, { "look", "Look" }, { "texts", "Texts" }, { "cast", "Cast bar" },
--                { "debuffs", "Debuffs" }, { "colours", "Colours" }, { "profiles", "Profiles" } }   -- 0.3: tabs; 0.4: side list

local function P() return ns.P() end
local function Get(k) return function() return P()[k] end end
local function Set(k) return function(v) P()[k] = v; ns.Changed(); kit:Refresh() end end
local function SetInt(k) return function(v) P()[k] = math.floor(v + 0.5); ns.Changed() end end
local function SetNum(k) return function(v) P()[k] = v; ns.Changed() end end

-- colours: { r, g, b } in the profile (the swatch and the colour picker are LibFreeUI's, Col:Color)
local function ColourKey(k, default)
    return function() return P()[k] or default end, function(v) P()[k] = v; ns.Changed() end
end
local function SubColour(k, default)
    return function() return (P().colours or {})[k] or default end,
           function(v) P().colours = P().colours or {}; P().colours[k] = v; ns.Changed() end
end
local POS_TEXT = { { key = "LEFT", label = "Left" }, { key = "CENTER", label = "Centre" }, { key = "RIGHT", label = "Right" } }

local preview
local function Build()
    local pages = kit:Build()

    -- preview under the pages, above the footer (the side list and the pages stop above it: o.bottom)
    preview = ns.BuildPreview(kit, kit.frame, PREVIEW_H)
    preview:SetPoint("BOTTOMLEFT", kit.frame, "BOTTOMLEFT", 0, 56)
    preview:SetPoint("BOTTOMRIGHT", kit.frame, "BOTTOMRIGHT", 0, 56)
    kit:OnRefresh(function() if preview:IsVisible() then preview:Refresh() end end)

    -- ---------------------------------------------------------------- Plates
    local c = kit:Column(pages.general)
    c:Section("Plates")
    c:Switch("Use Free Nameplates", Get("enabled"), function(v) P().enabled = v; kit:Refresh(); ns.Print("takes effect for the next plates (or /reload).") end)
    c:Switch("Friendly players too", Get("friendlyPlayers"), Set("friendlyPlayers"))
    c:Section("Target")
    c:Slider("Target scale", Get("targetScale"), SetNum("targetScale"), { lo = 1, hi = 1.6, step = 0.05, min = 0.5, max = 2 })
    c:Slider("Other plates' opacity", Get("otherAlpha"), SetNum("otherAlpha"), { lo = 0.2, hi = 1, step = 0.05, min = 0, max = 1 })
    c:Switch("Orange border on the target", Get("targetBorder"), Set("targetBorder"))
    c:Switch("Glow around the target", Get("targetGlow"), Set("targetGlow"))
    c:Switch("Highlight under the mouse", Get("mouseover"), Set("mouseover"))
    c:Hint("The game's own nameplate settings (distance, overlap, which plates show) are in Free Hub's setup wizard and the game's Interface options.", true)

    c = kit:Column(pages.threat)
    c:Section("Threat")
    c:Switch("Threat colours in a group", Get("threatColours"), Set("threatColours"))
    c:Choice("Role", { { "AUTO", "Auto" }, { "TANK", "Tank" }, { "DPS", "Damage / heal" } }, Get("role"), Set("role"))
    c:Hint("As damage or heals: orange = about to pull, red = it attacks you. As a tank: green = you hold it, orange = slipping, red = lost.")
    c:Section("Alerts")
    c:Slider("Execute range (%)", Get("executeAt"), SetInt("executeAt"), { lo = 0, hi = 40, step = 5, min = 0, max = 100 })
    c:Hint("0 = off.")
    c:Input("Important mobs", Get("importantMobs"), function(v) P().importantMobs = v or ""; ns.Changed() end)
    c:Hint("Names separated by commas (try Van Cleef: the fourth sample turns purple).")
    c:Switch("Alert when an enemy player comes near", Get("enemyAlert"), Set("enemyAlert"))
    c:Switch("Sound with the alert", function() return P().enemyAlertSound ~= false end, Set("enemyAlertSound"))
    c:Switch("Message on screen", function() return P().enemyAlertText ~= false end, Set("enemyAlertText"))
    c:Hint("Once per player per minute, from the nameplates only: the game does not report who killed you, so there is no 'killed by' alert.")

    c = kit:Column(pages.size)
    c:Section("Size")
    c:Slider("Width", Get("width"), SetInt("width"), { lo = 60, hi = 220, step = 2, min = 40, max = 400 })
    c:Slider("Height", Get("height"), SetInt("height"), { lo = 4, hi = 30, step = 1, min = 2, max = 50 })
    c:Slider("Border", Get("borderSize"), SetInt("borderSize"), { lo = 0, hi = 3, step = 1, min = 0, max = 6 })
    c:Slider("Background opacity", Get("bgAlpha"), SetNum("bgAlpha"), { lo = 0, hi = 1, step = 0.05, min = 0, max = 1 })

    c = kit:Column(pages.media)
    c:Section("Texture and font")
    c:Texture("Bar texture", Get("texture"), Set("texture"))
    c:Font("Font", Get("font"), Set("font"))
    c:Outline("Outline", Get("outline"), Set("outline"))
    c:Hint("Fonts and textures from LibSharedMedia (SharedMedia packs) show up here too.")

    -- ---------------------------------------------------------------- Texts
    c = kit:Column(pages.name)
    c:Section("Name")
    c:Switch("Show the name", Get("name"), Set("name"))
    c:Choice("Place", { { "ABOVE", "Above the bar" }, { "INSIDE", "Inside the bar" } }, Get("namePos"), Set("namePos"))
    c:Slider("Size", Get("nameSize"), SetInt("nameSize"), { lo = 7, hi = 18, step = 1, min = 6, max = 30 })
    c:Slider("Letters (0 = all)", Get("nameMax"), SetInt("nameMax"), { lo = 0, hi = 30, step = 1, min = 0, max = 60 })
    c:Switch("Players' names in class colour", Get("nameClass"), Set("nameClass"))
    c:Section("Level")
    c:Switch("Show the level", Get("level"), Set("level"))
    c:Choice("Place", { { "RIGHT", "Right of the bar" }, { "NAME", "Before the name" } }, Get("levelPos"), Set("levelPos"))
    c:Slider("Size", Get("levelSize"), SetInt("levelSize"), { lo = 7, hi = 16, step = 1, min = 6, max = 30 })
    c:Switch("\"+\" on elites and bosses", Get("elite"), Set("elite"))

    c = kit:Column(pages.health)
    c:Section("Health")
    c:Choice("Text", { { "PERCENT", "72%" }, { "VALUE", "893" }, { "BOTH", "Both" }, { "NONE", "None" } }, Get("healthFormat"),
        function(v) P().healthFormat = v; P().healthText = v ~= "NONE"; ns.Changed(); kit:Refresh() end)
    c:Dropdown("Place", function() return POS_TEXT end, Get("healthPos"), Set("healthPos"))
    c:Slider("Size", Get("healthSize"), SetInt("healthSize"), { lo = 7, hi = 16, step = 1, min = 6, max = 30 })
    c:Hint("When the game hides the exact numbers (secret values), the percent is still shown.")
    c:Section("Raid icon")
    c:Switch("Show the raid icon", Get("raidIcon"), Set("raidIcon"))
    c:Choice("Place", { { "LEFT", "Left" }, { "TOP", "Above" }, { "RIGHT", "Right" } }, Get("raidPos"), Set("raidPos"))
    c:Slider("Size", Get("raidSize"), SetInt("raidSize"), { lo = 10, hi = 32, step = 1, min = 6, max = 60 })

    -- ---------------------------------------------------------------- Parts
    c = kit:Column(pages.cast)
    c:Section("Cast bar")
    c:Switch("Show the cast bar", Get("castBar"), Set("castBar"))
    c:Slider("Height", Get("castHeight"), SetInt("castHeight"), { lo = 4, hi = 20, step = 1, min = 2, max = 30 })
    c:Slider("Gap under the health bar", Get("castGap"), SetInt("castGap"), { lo = 0, hi = 10, step = 1, min = 0, max = 30 })
    c:Switch("Spell icon", Get("castIcon"), Set("castIcon"))
    c:Switch("Spell name", Get("castName"), Set("castName"))
    c:Switch("Time left", Get("castTimer"), Set("castTimer"))
    c:Section("Colours")
    c:Color("Can be interrupted", ColourKey("castColour", { 1, 0.7, 0.2 }))
    c:Color("Cannot be interrupted", ColourKey("castLockedColour", { 0.55, 0.55, 0.58 }))
    c:Hint("In the preview, the target casts Fireball (can be interrupted) and the enemy mage casts Polymorph (cannot).")

    c = kit:Column(pages.debuffs)
    c:Section("Debuffs")
    c:Switch("Show debuffs", Get("debuffs"), Set("debuffs"))
    c:Choice("Which", { { "mine", "Mine only" }, { "all", "All" } }, Get("debuffWho"), Set("debuffWho"))
    c:Choice("Place", { { "ABOVE", "Above the name" }, { "BELOW", "Under the bars" } }, Get("debuffPos"), Set("debuffPos"))
    c:Slider("Icon size", Get("debuffSize"), SetInt("debuffSize"), { lo = 10, hi = 36, step = 1, min = 6, max = 60 })
    c:Slider("Icons at most", Get("debuffMax"), SetInt("debuffMax"), { lo = 1, hi = 8, step = 1, min = 1, max = 16 })
    c:Switch("Time left on the icons", Get("debuffDuration"), Set("debuffDuration"))
    c:Hint("On WoW Forever the game keeps aura data secret: the icons are filled by the game itself (Aura Containers), Free Nameplates only chooses which ones (yours or all), their size and their place. The preview shows sample icons.", true)

    c = kit:Column(pages.colours)
    c:Section("Reaction")
    c:Color("Hostile", SubColour("hostile", { 0.85, 0.22, 0.2 }))
    c:Color("Neutral", SubColour("neutral", { 0.9, 0.78, 0.2 }))
    c:Color("Friendly", SubColour("friendly", { 0.3, 0.75, 0.35 }))
    c:Color("Tapped by others", SubColour("tapped", { 0.55, 0.55, 0.55 }))
    c:Section("Alerts")
    c:Color("Important mobs", ColourKey("importantColour", { 0.7, 0.35, 1 }))
    c:Color("Execute range", ColourKey("executeColour", { 1, 0.85, 0.2 }))
    c:Hint("Players are always in their class colour. Threat colours (green / orange / red) win over the reaction colour in a group.")
    c:ButtonRow("Reset", { { "Default colours", function()
        local d = ns.DEFAULTS
        P().colours = ns.Copy(d.colours); P().importantColour = ns.Copy(d.importantColour); P().executeColour = ns.Copy(d.executeColour)
        P().castColour = ns.Copy(d.castColour); P().castLockedColour = ns.Copy(d.castLockedColour)
        ns.Changed(); kit:Refresh()
    end, false, 150 } })

    -- ---------------------------------------------------------------- Profiles
    c = kit:ProfilesPage(pages.profiles, { mgr = function() return ns.profiles end, title = "Free Nameplates", switched = function() ns.Changed() end })
    c:Section("Ready-made look")
    c:ButtonRow("Free UI", { { "Apply the Free UI look", function() ns.ApplyPreset("freeui"); kit:Refresh() end, false, 190 } })
    c:Hint("Thin dark bars, name above in class colour, health in percent, your debuffs above. Written over this profile: make a new profile first to keep yours.")
end

ns.OnSetting(function() if preview and preview:IsVisible() then preview:Refresh() end end)

local function DoBuild() if not kit.frame then Build() end end
kit:RegisterHub("FreeNameplates", DoBuild, function(show) if ns.ApplyMinimapVisibility then ns.ApplyMinimapVisibility(show) end end)
function ns.Toggle()
    if not ns.GetDB() then return end
    kit:Toggle("FreeNameplates", DoBuild)
    kit:Refresh()
end
