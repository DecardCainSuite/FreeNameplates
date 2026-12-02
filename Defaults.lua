-- Free Nameplates - settings shipped with the addon (Decard's choices). Used only for a new profile.

local ADDON, ns = ...

ns.DEFAULTS = {
    enabled = true,
    width = 130, height = 12,
    targetScale = 1.15,        -- the target's plate a bit bigger
    otherAlpha = 0.75,         -- plates that are not your target (when you have one)
    healthText = true,         -- percent on the bar
    level = true,
    castBar = true,
    castHeight = 10,
    threatColours = true,      -- in a group: colour by threat (green safe, orange losing, red aggro; the reverse for tanks)
    role = "AUTO",             -- AUTO (from your spec / stance), TANK, DPS
    friendlyPlayers = false,   -- our plates on friendly players too (the game's name-only plates otherwise)
}
