-- Free Nameplates - debuffs on the plates (0.3).
-- Aura data is secret on WoW Forever (1.60): addons cannot read auras. The game gives "Aura Containers" instead
-- (the same way as Free Unit Frames): the container picks the auras with a filter string ("HARMFUL|PLAYER" = mine,
-- "HARMFUL" = all), fills its own buttons and lays them out; we only choose the size, the place and the look.
-- The preview in the options cannot have real auras, so it shows sample icons (ns.AuraSamples) at the same place.

local ADDON, ns = ...
local LFM = LibStub("LibFreeMedia-1.0", true)
local WHITE = "Interface\\Buttons\\WHITE8x8"

local FLOW = AnchorUtil and AnchorUtil.FlowDirection
local SORT_METHOD = _G.AuraContainerSortMethod
local SORT_DIR = _G.AuraContainerSortDirection
local GROUP = "fnpDebuffs"

local USE = false
do
    local ok, t = pcall(CreateFrame, "AuraContainer", nil, UIParent, "CustomAuraContainerTemplate, DisableUntrustedLayoutScriptsTemplate")
    if ok and t then USE = true; t:Hide() end
end
ns.USE_AURA_CONTAINERS = USE

local function P() return ns.P() end

-- pure: filter string for "mine" / "all"
function ns.DebuffFilter(who) return who == "all" and "HARMFUL" or "HARMFUL|PLAYER" end

-- pure: where the row of icons goes. Returns point, relativePoint, x, y of the row's BOTTOMLEFT / TOPLEFT
-- pos ABOVE: over the name (or over the bar when the name is inside / off); BELOW: under the cast bar
function ns.DebuffAnchor(pos, nameAbove, nameSize, castShown, castHeight, castGap, border)
    border = border or 1
    if pos == "BELOW" then
        local y = -(border + 2)
        if castShown then y = y - (castGap or 3) - (castHeight or 10) - 2 end
        return "TOPLEFT", "BOTTOMLEFT", 0, y
    end
    local y = border + 2
    if nameAbove then y = y + (nameSize or 11) + 4 end
    return "BOTTOMLEFT", "TOPLEFT", 0, y
end

local function StyleButton(button, size, showDuration)
    if not button.fnpIcon then
        local border = button:CreateTexture(nil, "BACKGROUND", nil, -2)
        border:SetTexture(WHITE); border:SetAllPoints(); border:SetVertexColor(0, 0, 0, 1)
        local icon = button:CreateTexture(nil, "ARTWORK")
        icon:SetPoint("TOPLEFT", 1, -1); icon:SetPoint("BOTTOMRIGHT", -1, 1)
        icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        button.fnpIcon = icon
        -- an aura icon must not take the mouse, or it swallows clicks meant for the plate's target.
        -- Set once, at creation (later writes can be denied under aura secrecy), guarded.
        pcall(button.EnableMouse, button, false)
        local cd = CreateFrame("Cooldown", nil, button, "CooldownFrameTemplate")
        cd:SetAllPoints(icon)
        if cd.SetDrawEdge then cd:SetDrawEdge(false) end
        cd:SetReverse(true)
        button.fnpCooldown = cd
        local tf = CreateFrame("Frame", nil, button)
        tf:SetAllPoints(); tf:SetFrameLevel(cd:GetFrameLevel() + 1)
        local count = tf:CreateFontString(nil, "OVERLAY")
        -- a font before the game gets the string: it writes the stack count into it at once ("Font not set")
        count:SetFont("Fonts\\ARIALN.TTF", 9, "OUTLINE")
        count:SetPoint("BOTTOMRIGHT", 1, 1)
        button.fnpCount = count
        if button.SetIcon then button:SetIcon(icon) end
        if button.SetDurationCooldown then button:SetDurationCooldown(cd) end
        if button.SetApplicationCount then button:SetApplicationCount(count) end
    end
    button:SetSize(size, size)
    local fs = math.max(7, math.floor(size * 0.5))
    if LFM then LFM:SetFont(button.fnpCount, P().font or "ARIALN", fs, "OUTLINE") end
    button.fnpCooldown:SetHideCountdownNumbers(not showDuration)
    local cdText = button.fnpCooldown.GetCountdownFontString and button.fnpCooldown:GetCountdownFontString()
    if cdText and LFM then LFM:SetFont(cdText, P().font or "ARIALN", fs, "OUTLINE") end
end

-- The game denies addons any access to its aura buttons while auras are secret (combat, battlegrounds...), except
-- inside initializeFrame, where every new button is styled; IsForbidden does not tell. So a button is styled again only
-- when a setting it shows has changed, and when the game refuses, its container waits here for the restriction to end.
local owed, owedWait = {}, false

local function ButtonLook(ct) return ct.fnpSize .. "|" .. tostring(ct.fnpDuration) .. "|" .. tostring(P().font) end

-- styles one button; false when the game refuses the access (any other error is logged)
local function TryStyle(ct, button)
    local ok, err = pcall(StyleButton, button, ct.fnpSize, ct.fnpDuration)
    if not ok and tostring(err):find("forbidden object", 1, true) then return false end
    if not ok then ns.LogError("aura button", err) end
    ct.fnpButtons[button] = ButtonLook(ct)   -- also after a logged error: the same call would only fail again
    return true
end

local function RestyleButtons(ct)
    owed[ct] = nil
    local look = ButtonLook(ct)
    for button, has in pairs(ct.fnpButtons) do
        if button.IsForbidden and button:IsForbidden() then ct.fnpButtons[button] = nil
        elseif has ~= look and not TryStyle(ct, button) then owed[ct] = true; return end
    end
end

local function RetryOwed()
    if owedWait or not next(owed) then return end
    owedWait = true
    -- a moment later: the restriction event can come just before the change
    C_Timer.After(0.2, function()
        owedWait = false
        local list = {}
        for ct in pairs(owed) do list[#list + 1] = ct end
        for _, ct in ipairs(list) do ns.Safe("aura button", RestyleButtons, ct) end
    end)
end

-- holder of the row: real container (world plates) or sample icons (preview)
function ns.BuildAuras(f)
    local h = CreateFrame("Frame", nil, f)
    h:SetSize(1, 1)
    f.debuffs = h
end

local function Container(f)
    if f.fake or not USE then return nil end
    if f.debuffCt then
        if f.debuffCt.IsForbidden and f.debuffCt:IsForbidden() then return nil end   -- locked by the game
        return f.debuffCt
    end
    local ok, ct = pcall(CreateFrame, "AuraContainer", nil, f.debuffs, "CustomAuraContainerTemplate, DisableUntrustedLayoutScriptsTemplate")
    if not ok or not ct then return nil end
    ct:SetAllPoints(f.debuffs)
    pcall(ct.EnableMouse, ct, false)   -- the row never takes clicks (see StyleButton)
    ct.fnpButtons = {}
    ct:Hide()
    f.debuffCt = ct
    return ct
end

-- sample icons for the preview (no real auras there)
local SAMPLES = { "Spell_Shadow_ShadowWordPain", "Spell_Fire_Immolation", "Spell_Nature_Slow", "Ability_Warrior_Sunder",
                  "Spell_Shadow_CurseOfTounges", "Spell_Frost_FrostNova", "Spell_Nature_FaerieFire", "Spell_Shadow_AbominationExplosion" }
local SAMPLE_TIME = { "12", "8", "", "24", "3", "", "41", "6" }
function ns.AuraSamples(f, n)
    local p = P()
    local size, gap = tonumber(p.debuffSize) or 18, 2
    f.samples = f.samples or {}
    for i = 1, 8 do
        local b = f.samples[i]
        if i <= n then
            if not b then
                b = CreateFrame("Frame", nil, f.debuffs)
                local bd = b:CreateTexture(nil, "BACKGROUND"); bd:SetAllPoints(); bd:SetColorTexture(0, 0, 0, 1)
                b.icon = b:CreateTexture(nil, "ARTWORK"); b.icon:SetPoint("TOPLEFT", 1, -1); b.icon:SetPoint("BOTTOMRIGHT", -1, 1)
                b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92); b.icon:SetTexture("Interface\\Icons\\" .. SAMPLES[i])
                b.time = b:CreateFontString(nil, "OVERLAY"); b.time:SetPoint("CENTER", 0, 0)
                f.samples[i] = b
            end
            b:SetSize(size, size)
            b:ClearAllPoints(); b:SetPoint("BOTTOMLEFT", f.debuffs, "BOTTOMLEFT", (i - 1) * (size + gap), 0)
            if LFM then LFM:SetFont(b.time, p.font or "ARIALN", math.max(7, math.floor(size * 0.5)), "OUTLINE") end
            b.time:SetText(p.debuffDuration ~= false and SAMPLE_TIME[i] or "")
            b:Show()
        elseif b then b:Hide() end
    end
end

-- size and place of the row; on world plates, (re)configures the container
function ns.StyleAuras(f)
    local p = P()
    local h = f.debuffs
    if not h then return end
    local size, gap = tonumber(p.debuffSize) or 18, 2
    local max = math.max(1, math.floor(tonumber(p.debuffMax) or 5))
    local w = max * (size + gap) - gap
    h:SetSize(w, size)
    h:ClearAllPoints()
    local nameAbove = p.name ~= false and p.namePos ~= "INSIDE"
    local pt, rel, x, y = ns.DebuffAnchor(p.debuffPos, nameAbove, tonumber(p.nameSize) or 11,
        p.castBar ~= false, tonumber(p.castHeight) or 10, tonumber(p.castGap) or 3, tonumber(p.borderSize) or 1)
    h:SetPoint(pt, f, rel, x, y)
    h:SetShown(p.debuffs ~= false)
    if f.fake then return end
    local ct = Container(f)
    if not ct then return end
    ct.fnpSize, ct.fnpDuration = size, p.debuffDuration ~= false
    if ct.SetFlowLayoutAnchorPoint then ct:SetFlowLayoutAnchorPoint(pt == "TOPLEFT" and "TOPLEFT" or "BOTTOMLEFT") end
    if FLOW and ct.SetFlowLayoutGrowthDirection then
        ct:SetFlowLayoutGrowthDirection(FLOW.Right, pt == "TOPLEFT" and FLOW.Down or FLOW.Up)
    end
    if ct.SetFlowLayoutPadding then ct:SetFlowLayoutPadding(0, 0, 0, 0) end
    if ct.SetFlowLayoutMaximumLineSize then ct:SetFlowLayoutMaximumLineSize(w + gap) end
    local layout = { elementWidth = size, elementHeight = size, elementSpacing = gap, lineSpacing = gap, groupSpacing = gap }
    local filter = ns.DebuffFilter(p.debuffWho)
    local sortM = SORT_METHOD and SORT_METHOD.Default
    local sortD = SORT_DIR and SORT_DIR.Normal
    if ct.fnpKnown then
        pcall(ct.SetAuraGroupFilterString, ct, GROUP, filter)
        pcall(ct.SetAuraGroupMaxFrameCount, ct, GROUP, max)
        pcall(ct.SetAuraGroupLayout, ct, GROUP, layout)
    else
        local ok = pcall(ct.AddAuraGroup, ct, GROUP, filter, {
            initializeFrame = function(button)
                if button.IsForbidden and button:IsForbidden() then return end
                ct.fnpButtons[button] = "new"
                TryStyle(ct, button)
            end,
            maxFrameCount = max, sortMethod = sortM, sortDirection = sortD, layout = layout,
        })
        ct.fnpKnown = ok
    end
    RestyleButtons(ct)
end

function ns.UpdateAuras(f)
    if f.fake then return end
    local ct = Container(f)
    if not ct then return end
    if P().debuffs == false or not f.unit then ct:Hide(); return end
    -- unit first, then shown: the container only builds its groups while it is shown
    ct:SetUnit(f.unit)
    if ct.SetEnabled then ct:SetEnabled(true) end
    ct:Show()
    if ct.UpdateAllAuras then ct:UpdateAllAuras() end
end

function ns.StopAuras(f)
    local ct = f.debuffCt
    if ct then pcall(ct.SetUnit, ct, ""); ct:Hide() end
end

ns.Module("auras", function()
    for _, e in ipairs({ "PLAYER_REGEN_ENABLED", "PLAYER_ENTERING_WORLD", "ADDON_RESTRICTION_STATE_CHANGED" }) do ns.On(e, RetryOwed) end
end)
