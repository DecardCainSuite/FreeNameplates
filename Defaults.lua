-- Free Nameplates - settings shipped with the addon (Decard's choices). Used only for a new profile.

local ADDON, ns = ...

ns.DEFAULTS = {
    enabled = true,
    width = 130, height = 12,
    targetScale = 1.15,        -- the target's plate a bit bigger
    otherAlpha = 0.75,         -- plates that are not your target (when you have one)
    healthText = true,         -- (kept for old profiles: healthFormat = NONE does the same)
    level = true,
    castBar = true,
    castHeight = 10,
    threatColours = true,      -- in a group: colour by threat (green safe, orange losing, red aggro; the reverse for tanks)
    role = "AUTO",             -- AUTO (from your group role, UnitGroupRolesAssigned), TANK, DPS
    executeAt = 20,            -- health % under which the bar turns yellow (0 = off; only when the game gives the value)
    executeColour = { 1, 0.85, 0.2 },
    importantMobs = "",       -- names, comma separated: these mobs get their own colour
    importantColour = { 0.7, 0.35, 1 },
    friendlyPlayers = false,   -- our plates on friendly players too (the game's name-only plates otherwise)
    enemyAlert = false,        -- alert when an enemy player's plate appears (once per player per minute)
    enemyAlertSound = true,    -- with the alert: a short sound
    enemyAlertText = true,     -- with the alert: a short message on screen

    -- 0.3: look
    texture = "flat",          -- LibFreeMedia texture key
    font = "ARIALN",           -- LibFreeMedia font key
    outline = "OUTLINE",
    borderSize = 1,
    bgAlpha = 0.85,
    -- name
    name = true,
    nameSize = 11,
    namePos = "ABOVE",         -- ABOVE the bar | INSIDE the bar (left)
    nameMax = 20,              -- letters (0 = no limit; only when the game gives a readable name)
    nameClass = true,          -- players' names in class colour
    -- health text
    healthFormat = "PERCENT",  -- PERCENT | VALUE | BOTH | NONE
    healthSize = 9,
    healthPos = "RIGHT",       -- LEFT | CENTER | RIGHT
    -- level
    levelSize = 10,
    levelPos = "RIGHT",        -- RIGHT of the bar | NAME (before the name)
    elite = true,              -- "+" after the level of elites
    -- raid icon
    raidIcon = true,
    raidSize = 18,
    raidPos = "LEFT",          -- LEFT | TOP | RIGHT
    -- target and mouseover
    targetBorder = true,       -- orange border on the target
    targetGlow = true,         -- soft orange glow behind the target
    mouseover = true,          -- lighter bar under the mouse
    -- cast bar
    castIcon = true,
    castName = true,
    castTimer = true,
    castGap = 3,
    castColour = { 1, 0.7, 0.2 },
    castLockedColour = { 0.55, 0.55, 0.58 },   -- cannot be interrupted
    -- debuffs (the game's Aura Containers fill them)
    debuffs = true,
    debuffWho = "mine",        -- mine | all
    debuffSize = 18,
    debuffMax = 5,
    debuffPos = "ABOVE",       -- ABOVE the name | BELOW the cast bar
    debuffDuration = true,
    -- colours
    colours = {
        hostile = { 0.85, 0.22, 0.2 },
        neutral = { 0.9, 0.78, 0.2 },
        friendly = { 0.3, 0.75, 0.35 },
        tapped = { 0.55, 0.55, 0.55 },
    },
}
