-- Free Nameplates - ready-made looks. "freeui" = the Free UI look: thin dark bars with 1 px black borders, name above
-- in class colour, health in percent inside, a 12 px cast bar under it, your debuffs above the name.
-- Applied on a profile of its own ("Free UI") by the Free UI layout, or from the options (Profiles tab).

local ADDON, ns = ...

ns.PRESETS = {
    freeui = {
        label = "Free UI",
        values = {
            width = 150, height = 14, targetScale = 1.1, otherAlpha = 0.8,
            texture = "flat", font = "ARIALN", outline = "OUTLINE", borderSize = 1, bgAlpha = 0.9,
            name = true, nameSize = 11, namePos = "ABOVE", nameMax = 22, nameClass = true,
            healthFormat = "PERCENT", healthSize = 10, healthPos = "RIGHT",
            level = true, levelSize = 10, levelPos = "NAME", elite = true,
            raidIcon = true, raidSize = 20, raidPos = "LEFT",
            targetBorder = true, targetGlow = true, mouseover = true,
            castBar = true, castHeight = 12, castIcon = true, castName = true, castTimer = true, castGap = 2,
            castColour = { 1, 0.7, 0.2 }, castLockedColour = { 0.55, 0.55, 0.58 },
            debuffs = true, debuffWho = "mine", debuffSize = 22, debuffMax = 5, debuffPos = "ABOVE", debuffDuration = true,
            threatColours = true, executeAt = 20,
            colours = {
                hostile = { 0.78, 0.25, 0.25 }, neutral = { 0.85, 0.77, 0.36 },
                friendly = { 0.29, 0.68, 0.30 }, tapped = { 0.55, 0.55, 0.55 },
            },
        },
    },
}

-- writes a preset over the current profile (only the keys it names)
function ns.ApplyPreset(key)
    local pr = ns.PRESETS[key]
    if not pr then return false end
    local p = ns.P()
    for k, v in pairs(pr.values) do p[k] = ns.Copy(v) end
    ns.Changed()
    return true
end

-- the Free UI layout: profile "Free UI" with this look (nameplates have no place on screen)
local LFL = LibStub and LibStub("LibFreeLayout-1.0", true)
if LFL and LFL.RegisterApplier then
    LFL:RegisterApplier(ADDON, function()
        if ns.profiles then ns.profiles:Set("Free UI", ns.profiles:Current()) end
        -- 0.5.5: the font the player already uses stays (LibFreeMedia draws a missing one with Arial Narrow)
        local font = ns.P().font
        ns.ApplyPreset("freeui")
        if type(font) == "string" and font ~= "" and font ~= ns.P().font then ns.P().font = font; ns.Changed() end
    end)
end
