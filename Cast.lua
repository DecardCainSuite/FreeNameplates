-- Free Nameplates - cast bar under the health bar: spell name, icon, progress; grey when it cannot be interrupted.
-- Timing (read in EllesmereUI's nameplate cast code): when the client has duration objects (UnitCastingDuration and
-- StatusBar:SetTimerDuration), the game drives the bar itself, secret or not. Otherwise the start and end times of
-- UnitCastingInfo / UnitChannelInfo are used when they are readable; when they are not, no bar is shown.

local ADDON, ns = ...
local UI = LibStub("LibFreeUI-1.0")
local WHITE = "Interface\\Buttons\\WHITE8x8"
local LFM = LibStub("LibFreeMedia-1.0", true)

local function Readable(v) return v ~= nil and not ns.IsSecret(v) end

-- pure: progress 0..1 of a cast from start/end (ms) at time now (s); channel = runs backwards
function ns.CastProgress(startMS, endMS, now, channel)
    if not startMS or not endMS or endMS <= startMS then return nil end
    local p = (now * 1000 - startMS) / (endMS - startMS)
    p = math.max(0, math.min(1, p))
    return channel and (1 - p) or p
end

function ns.BuildCast(f)
    local c = CreateFrame("StatusBar", nil, f)
    c:SetStatusBarTexture(WHITE)
    c:SetHeight(10)
    c.bg = c:CreateTexture(nil, "BACKGROUND"); c.bg:SetAllPoints(); c.bg:SetColorTexture(0.06, 0.06, 0.07, 0.85)
    c.text = c:CreateFontString(nil, "OVERLAY"); UI.SetFont(c.text, 9, "OUTLINE"); c.text:SetPoint("LEFT", 2, 0); c.text:SetPoint("RIGHT", -28, 0)
    c.text:SetJustifyH("LEFT"); c.text:SetWordWrap(false)
    c.timer = c:CreateFontString(nil, "OVERLAY"); UI.SetFont(c.timer, 9, "OUTLINE"); c.timer:SetPoint("RIGHT", -2, 0)
    c.icon = c:CreateTexture(nil, "OVERLAY"); c.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    c.icon:SetPoint("TOPRIGHT", f, "TOPLEFT", -3, 0); c.icon:SetPoint("BOTTOMRIGHT", c, "BOTTOMLEFT", -3, 0)
    c:SetScript("OnUpdate", function(self)
        local now = GetTime()
        if not self.startMS then
            -- the game drives the bar (SetTimerDuration): only the timer text is ours, when the end time is readable
            if self.tEnd and self.showTimer then self.timer:SetText(ns.CastTimer(0, self.tEnd, now)) end
            return
        end
        local p = ns.CastProgress(self.startMS, self.endMS, now, self.channel)
        if p then
            self:SetValue(p)
            if self.showTimer then self.timer:SetText(ns.CastTimer(self.startMS, self.endMS, now, self.channel)) end
        else self:Hide() end
    end)
    c:SetMinMaxValues(0, 1)
    c:Hide()
    f.cast = c
end

-- pure: seconds left as "1.4" (channel: time left too)
function ns.CastTimer(startMS, endMS, now)
    if not startMS or not endMS then return "" end
    local left = endMS / 1000 - now
    if left < 0 then left = 0 end
    return string.format("%.1f", left)
end

-- look of the cast bar (shared with the preview)
function ns.StyleCast(f)
    local c = f.cast
    if not c then return end
    local p = ns.P()
    local gap, bs = tonumber(p.castGap) or 3, tonumber(p.borderSize) or 1
    c:ClearAllPoints()
    c:SetPoint("TOPLEFT", f, "BOTTOMLEFT", 0, -(gap + bs)); c:SetPoint("TOPRIGHT", f, "BOTTOMRIGHT", 0, -(gap + bs))
    c:SetHeight(tonumber(p.castHeight) or 10)
    c:SetStatusBarTexture((LFM and LFM:TexturePath(p.texture or "flat", WHITE)) or WHITE)
    c.bg:SetColorTexture(0.06, 0.06, 0.07, tonumber(p.bgAlpha) or 0.85)
    local fs = math.max(7, math.min(14, (tonumber(p.castHeight) or 10) - 1))
    if LFM then
        LFM:SetFont(c.text, p.font or "ARIALN", fs, LFM:Flags(p.outline or "OUTLINE"))
        LFM:SetFont(c.timer, p.font or "ARIALN", fs, LFM:Flags(p.outline or "OUTLINE"))
    end
    c.text:SetShown(p.castName ~= false)
    c.timer:SetShown(p.castTimer ~= false)
    c.text:SetPoint("RIGHT", c, "RIGHT", p.castTimer ~= false and -28 or -2, 0)
    c.icon:SetShown(p.castIcon ~= false)
    c.showTimer = p.castTimer ~= false
end

local function CastColour(locked)
    local p = ns.P()
    local col = locked and (p.castLockedColour or { 0.55, 0.55, 0.58 }) or (p.castColour or { 1, 0.7, 0.2 })
    return col[1], col[2], col[3]
end
ns.CastColour = CastColour

function ns.StopCast(f) if f.cast then f.cast.startMS = nil; f.cast.tEnd = nil; f.cast.timer:SetText(""); f.cast:Hide() end end

function ns.UpdateCast(f)
    local c = f.cast
    if not c then return end
    if not ns.P().castBar or not f.unit then return ns.StopCast(f) end
    local channel = false
    local name, _, tex, startMS, endMS, _, _, notInterruptible = UnitCastingInfo(f.unit)
    if not name then
        name, _, tex, startMS, endMS, _, notInterruptible = UnitChannelInfo(f.unit)
        channel = name ~= nil
    end
    if not name then return ns.StopCast(f) end
    c.text:SetText(name)
    c.icon:SetTexture(tex)
    local grey = Readable(notInterruptible) and notInterruptible
    c:SetStatusBarColor(CastColour(grey))
    if UnitCastingDuration and c.SetTimerDuration then
        local dur = channel and UnitChannelDuration and UnitChannelDuration(f.unit) or UnitCastingDuration(f.unit)
        if dur then
            c.startMS = nil
            local dir = Enum and Enum.StatusBarTimerDirection
            pcall(c.SetTimerDuration, c, dur, nil, dir and (channel and dir.RemainingTime or dir.ElapsedTime) or nil)
            -- the time left can be shown only when the end time is readable
            c.tEnd = Readable(endMS) and endMS or nil
            if not c.tEnd then c.timer:SetText("") end
            c:Show()
            return
        end
    end
    if Readable(startMS) and Readable(endMS) then
        c.startMS, c.endMS, c.channel, c.tEnd = startMS, endMS, channel, nil
        c:SetValue(ns.CastProgress(startMS, endMS, GetTime(), channel) or 0)
        c:Show()
    else
        ns.StopCast(f)
    end
end

ns.Module("cast", function()
    local function On(_, unit) local f = unit and ns.PlateFor(unit); if f then ns.Safe("cast", ns.UpdateCast, f) end end
    for _, e in ipairs({ "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_FAILED", "UNIT_SPELLCAST_INTERRUPTED",
                         "UNIT_SPELLCAST_DELAYED", "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_CHANNEL_STOP",
                         "UNIT_SPELLCAST_CHANNEL_UPDATE", "UNIT_SPELLCAST_INTERRUPTIBLE", "UNIT_SPELLCAST_NOT_INTERRUPTIBLE" }) do
        ns.On(e, On)
    end
end)
