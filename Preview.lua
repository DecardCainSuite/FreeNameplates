-- Free Nameplates - live preview in the options (0.3).
-- Four sample plates, built and styled by the same code as the plates in the world (ns.NewPlate / ns.Style), and
-- painted from sample data: every setting shows at once, without a mob in front of you.
--   1. hostile target, casting (orange border, cast bar running, your debuffs);
--   2. neutral mob in execute range (when the execute range is on);
--   3. enemy player in class colour, casting a spell that cannot be interrupted;
--   4. a mob with threat colours (as a tank: slipping; as damage: about to pull).

local ADDON, ns = ...
local UI = LibStub("LibFreeUI-1.0")
local C = UI.C

local function P() return ns.P() end

local SAMPLES = {
    { name = "Defias Pillager", level = 18, hp = 0.72, max = 1240, kind = "hostile", target = true, raid = 8,
      cast = { name = "Fireball", icon = "Interface\\Icons\\Spell_Fire_FlameBolt", t = 2.5 }, debuffs = 3 },
    { name = "Riverpaw Gnoll", level = 16, hp = 0.17, max = 980, kind = "neutral", elite = true, debuffs = 1 },
    { name = "Megas Magisos", level = 60, hp = 0.55, max = 4200, kind = "player", class = "MAGE",
      cast = { name = "Polymorph", icon = "Interface\\Icons\\Spell_Nature_Polymorph", t = 1.5, locked = true }, debuffs = 0 },
    { name = "Van Cleef", level = 20, hp = 0.94, max = 3100, kind = "threat", raid = 1, debuffs = 2 },
}

local function Colour(s)
    local p = P()
    if s.kind == "player" then
        local c = RAID_CLASS_COLORS and RAID_CLASS_COLORS[s.class]
        if c then return c.r, c.g, c.b end
        return 0.25, 0.78, 0.92
    end
    local r, g, b = ns.ReactionColour(s.kind == "neutral" and 4 or 2)
    if s.kind == "threat" and p.threatColours ~= false then
        local tank = p.role == "TANK"
        local tr, tg, tb = ns.ThreatColour(tank and 2 or 1, tank)
        if tr then r, g, b = tr, tg, tb end
    end
    local imp = ns.NameSet(p.importantMobs)
    if s.kind ~= "player" and imp[s.name:lower()] then
        local c = p.importantColour or { 0.7, 0.35, 1 }
        r, g, b = c[1], c[2], c[3]
    end
    if ns.InExecute(s.hp * 100, tonumber(p.executeAt) or 0) then
        local c = p.executeColour or { 1, 0.85, 0.2 }
        r, g, b = c[1], c[2], c[3]
    end
    return r, g, b
end

local function RaidIcon(tex, idx)
    if SetRaidTargetIconTexture then SetRaidTargetIconTexture(tex, idx); return end
    local i = idx - 1
    tex:SetTexCoord((i % 4) * 0.25, (i % 4) * 0.25 + 0.25, math.floor(i / 4) * 0.25, math.floor(i / 4) * 0.25 + 0.25)
end

function ns.PaintFake(f)
    local s, p = f.sample, P()
    f.health:SetMinMaxValues(0, s.max)
    f.health:SetValue(s.max * s.hp)
    f.health:SetStatusBarColor(Colour(s))
    local fmt = p.healthFormat or "PERCENT"
    if p.healthText == false then fmt = "NONE" end
    f.pct:SetText(ns.HealthText(fmt, math.floor(s.max * s.hp), s.max, nil))
    f.name:SetText(ns.Trim(s.name, tonumber(p.nameMax) or 0))
    local nr, ng, nb = 1, 1, 1
    if p.nameClass and s.kind == "player" then
        local c = RAID_CLASS_COLORS and RAID_CLASS_COLORS[s.class]
        if c then nr, ng, nb = c.r, c.g, c.b end
    end
    f.name:SetTextColor(nr, ng, nb)
    if p.level ~= false then
        f.level:SetText(s.level .. ((p.elite ~= false and s.elite) and "+" or ""))
        f.level:SetTextColor(1, 0.82, 0)
    else f.level:SetText("") end
    if p.raidIcon ~= false and s.raid then RaidIcon(f.raid, s.raid); f.raid:Show() else f.raid:Hide() end
    ns.PaintTargetLook(f, s.target, true)
    -- cast bar: driven by the panel's clock
    local c = f.cast
    if c then
        c.startMS = nil
        if s.cast and p.castBar ~= false then
            c:SetStatusBarColor(ns.CastColour(s.cast.locked))
            c.text:SetText(s.cast.name)
            c.icon:SetTexture(s.cast.icon)
            c:Show()
        else c:Hide() end
        ns.PlaceRaid(f)
    end
    ns.AuraSamples(f, (p.debuffs ~= false) and math.min(s.debuffs, math.floor(tonumber(p.debuffMax) or 5)) or 0)
end

-- the panel: kit = the options' kit, parent = its window; height = the panel's height
function ns.BuildPreview(kit, parent, height)
    local panel = CreateFrame("Frame", nil, parent)
    panel:SetHeight(height)
    local bg = kit:Fill(panel, C.panel, "BACKGROUND"); bg:SetAllPoints()
    local line = kit:Fill(panel, { 1, 1, 1, 0.06 }, "BORDER"); line:SetHeight(1); line:SetPoint("TOPLEFT"); line:SetPoint("TOPRIGHT")
    local cap = kit:Text(panel, 11, C.accent); cap:SetPoint("TOPLEFT", kit.PAD, -8); cap:SetText("PREVIEW")
    local hint = kit:Text(panel, 11, C.muted); hint:SetPoint("LEFT", cap, "RIGHT", 10, 0)
    hint:SetText("target casting · execute range · enemy player · threat")
    -- a darker "world" behind the plates
    local world = CreateFrame("Frame", nil, panel)
    world:SetPoint("TOPLEFT", kit.PAD, -26); world:SetPoint("BOTTOMRIGHT", -kit.PAD, 10)
    local wbg = kit:Fill(world, { 0.035, 0.037, 0.043, 1 }, "BACKGROUND"); wbg:SetAllPoints()
    world:SetClipsChildren(true)
    panel.plates = {}
    for i, s in ipairs(SAMPLES) do
        local f = ns.NewPlate(world)
        f.fake, f.sample = true, s
        f:SetFrameLevel(world:GetFrameLevel() + 2)
        panel.plates[i] = f
    end
    local function Place()
        local w = world:GetWidth() or 900
        if w < 10 then w = (parent:GetWidth() or 1000) - 2 * kit.PAD end
        local h = world:GetHeight() or (height - 36)
        if h < 10 then h = height - 36 end
        for i, f in ipairs(panel.plates) do
            f:ClearAllPoints()
            -- the plate's scale (target) multiplies its offsets: divide to keep it centred in its slot
            local sc = f:GetScale() or 1
            -- 0.5.1: 50 more on the left, for the first plate's spell and raid icons
            f:SetPoint("CENTER", world, "TOPLEFT", (50 + (w - 50) * (i - 0.5) / #panel.plates) / sc, -(h * 0.52) / sc)
        end
    end
    function panel:Refresh()
        for _, f in ipairs(panel.plates) do ns.Style(f); ns.PaintFake(f) end
        Place()
    end
    -- a running clock for the cast bars (loops)
    local clock = 0
    panel:SetScript("OnUpdate", function(_, el)
        clock = clock + el
        for _, f in ipairs(panel.plates) do
            local s, c = f.sample, f.cast
            if s.cast and c and c:IsShown() then
                local t = clock % (s.cast.t + 0.6)
                local prog = math.min(1, t / s.cast.t)
                c:SetValue(prog)
                if c.showTimer then c.timer:SetText(string.format("%.1f", math.max(0, s.cast.t - t))) end
            end
        end
    end)
    panel:SetScript("OnShow", function(self) self:Refresh() end)
    panel:SetScript("OnSizeChanged", function() Place() end)
    return panel
end
