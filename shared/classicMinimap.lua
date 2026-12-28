local ART = "Interface\\Minimap\\"
local TRACKING_BORDER = 136430
local SKIN_BASE_WIDTH = 140
local MINIMAP_NUDGE = 12
local TITLE_NUDGE = 22
local TITLE_OFFSET = 64
local TITLE_UNDER_OFFSET = 90
local COMPASS_MASK_SIZE = 172
local CLOCK_DROP = 3
local DEFAULT_Y_POS = 12
local CONTAINER_SHIFT = BBF.isForever and 0 or -13.5

local skin
local title
local headerUnderneath

local TRACKING_SPOT = { x = -75, y = 16 }
local DIEL_SPOT = { x = -50, y = 58 }
local MAIL_SPOT = { x = 77.5, y = 16.5 }
local CALENDAR_SPOT = { x = 71, y = 35 }
local CALENDAR_SIZE = 32
local CALENDAR_PAGE_SIZE = 18
local CALENDAR_PAGE_X = 0
local CALENDAR_PAGE_Y = 0

local function RimSpot(spot, angleKey)
    local angle = BetterBlizzFramesDB[angleKey]
    local radius = math.sqrt(spot.x * spot.x + spot.y * spot.y)
    if not angle then return spot.x, spot.y end
    angle = math.rad(angle)
    return radius * math.cos(angle), radius * math.sin(angle)
end

local function PlaceTracking()
    local tracking = MinimapCluster.Tracking
    if not tracking or not skin then return end
    local x, y = RimSpot(TRACKING_SPOT, "classicMinimapTrackingAngle")
    tracking:ClearAllPoints()
    tracking:SetPoint("CENTER", skin, "CENTER", x, y)
end

local function PlaceDiel()
    local diel = MinimapCluster.DielFrame
    if not diel or not skin then return end
    local scale = skin:GetScale()
    local x, y = RimSpot(DIEL_SPOT, "classicMinimapDielAngle")
    diel:ClearAllPoints()
    diel:SetPoint("CENTER", skin, "CENTER", x * scale, y * scale)
end

local function PlaceMail()
    local mail = MinimapCluster.IndicatorFrame.MailFrame
    if not skin then return end
    local x, y = RimSpot(MAIL_SPOT, "classicMinimapMailAngle")
    mail:ClearAllPoints()
    mail:SetPoint("CENTER", skin, "CENTER", x, y)
end

local function PlaceCalendar()
    if not skin then return end
    local x, y = RimSpot(CALENDAR_SPOT, "classicMinimapCalendarAngle")
    GameTimeFrame:ClearAllPoints()
    GameTimeFrame:SetPoint("CENTER", skin, "CENTER", x, y)
end

local function MakeRimDraggable(handle, angleKey, place)
    local function Drag()
        local mx, my = Minimap:GetCenter()
        local px, py = GetCursorPosition()
        local effective = Minimap:GetEffectiveScale()
        BetterBlizzFramesDB[angleKey] = math.deg(math.atan2(py / effective - my, px / effective - mx)) % 360
        place()
    end
    handle:EnableMouse(true)
    handle:RegisterForDrag("LeftButton")
    handle:HookScript("OnDragStart", function(self)
        GameTooltip_Hide()
        self:SetScript("OnUpdate", Drag)
    end)
    handle:HookScript("OnDragStop", function(self)
        self:SetScript("OnUpdate", nil)
    end)
end

local function AddTexture(parent, layer, subLevel, file, width, height, point, relativeTo, relativePoint, x, y)
    local texture = parent:CreateTexture(nil, layer, nil, subLevel)
    texture:SetTexture(file)
    if width then
        texture:SetSize(width, height)
    end
    texture:SetPoint(point, relativeTo or parent, relativePoint or point, x or 0, y or 0)
    table.insert(BBF.classicMinimapTextures, texture)
    return texture
end

local function KeepPoint(frame, point, relativeTo, relativePoint, x, y)
    frame.changing = true
    frame:ClearAllPoints()
    frame:SetPoint(point, relativeTo, relativePoint, x, y)
    frame.changing = false
    if not frame.bbfPointHooked then
        frame.bbfPointHooked = true
        hooksecurefunc(frame, "SetPoint", function(self)
            if self.changing then return end
            self.changing = true
            self:ClearAllPoints()
            self:SetPoint(unpack(self.bbfPoint))
            self.changing = false
        end)
    end
    frame.bbfPoint = { point, relativeTo, relativePoint, x, y }
end

function BBF.UpdateClassicMinimapLayout()
    if not skin or not title then return end
    local db = BetterBlizzFramesDB
    local tweaks = db.foreverMinimapTweaks
    local mapScale = tweaks and db.foreverMinimapScale or 1
    local titleScale = tweaks and db.foreverMinimapTitleScale or 1
    local halfHeight = Minimap:GetHeight() / 2
    local xPos = tweaks and db.foreverMinimapXPos or 0
    local yPos = tweaks and (db.foreverMinimapYPos or DEFAULT_Y_POS) - DEFAULT_Y_POS or 0

    Minimap:SetScale(mapScale)
    local base = Minimap.bbfBasePoint
    if base and type(base[5]) == "number" then
        Minimap.changing = true
        Minimap:ClearAllPoints()
        Minimap:SetPoint(base[1], base[2], base[3], base[4] + xPos / mapScale, base[5] + (MINIMAP_NUDGE + CONTAINER_SHIFT + yPos + halfHeight) / mapScale - halfHeight)
        Minimap.changing = false
    end

    local skinScale = Minimap:GetWidth() / SKIN_BASE_WIDTH
    local titleFrameScale = skinScale * titleScale
    title:SetScale(titleFrameScale)
    title:ClearAllPoints()
    if headerUnderneath then
        local circleY = MINIMAP_NUDGE + CONTAINER_SHIFT + halfHeight * (1 - mapScale)
        title:SetPoint("TOP", MinimapCluster.MinimapContainer, "CENTER", 0, (circleY - (TITLE_UNDER_OFFSET * skinScale + CLOCK_DROP) * mapScale) / titleFrameScale)
    else
        title:SetPoint("BOTTOM", MinimapCluster.MinimapContainer, "CENTER", 0, (TITLE_NUDGE + CONTAINER_SHIFT + TITLE_OFFSET * skinScale) / titleFrameScale)
    end

    local coords = MinimapCluster.MinimapContainer.PlayerCoords
    if coords and not TimeManagerClockTicker then
        KeepPoint(coords, "TOP", skin, "CENTER", 0, -(84 * skinScale + CLOCK_DROP) * mapScale)
    end

    BBF.UpdateMinimapTitle()
end

function BBF.ClassicMinimap()
    if not BetterBlizzFramesDB.classicMinimap or skin then return end
    if InCombatLockdown() then
        BBF.RunAfterCombat(BBF.ClassicMinimap)
        return
    end

    BBF.UpdateMinimapTweaks()

    BBF.classicMinimapTextures = {}
    skin = CreateFrame("Frame", nil, Minimap)
    skin:SetSize(192, 192)
    skin:SetPoint("CENTER", Minimap, "CENTER")
    skin:SetFrameLevel(Minimap:GetFrameLevel() + 2)

    local border = AddTexture(skin, "ARTWORK", 1, ART .. "UI-Minimap-Border", nil, nil, "TOPLEFT", skin, "TOPLEFT", -8, -24)
    border:SetPoint("BOTTOMRIGHT", skin, "BOTTOMRIGHT", -8, -24)
    border:SetTexCoord(0.25, 1, 0.125, 0.875)

    local northTag = AddTexture(skin, "OVERLAY", 0, ART .. "CompassNorthTag", 16, 16, "CENTER", skin, "CENTER", 0, 67)
    local compass = CreateFrame("Frame", nil, skin)
    compass:SetAllPoints(skin)
    compass:SetFrameLevel(skin:GetFrameLevel())
    local compassMask = compass:CreateMaskTexture()
    compassMask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    compassMask:SetSize(COMPASS_MASK_SIZE, COMPASS_MASK_SIZE)
    compassMask:SetPoint("CENTER", skin, "CENTER", -2, 0)
    MinimapCompassTexture:SetParent(compass)
    MinimapCompassTexture:ClearAllPoints()
    MinimapCompassTexture:SetPoint("CENTER", skin, "CENTER", -2, 0)
    MinimapCompassTextureUnderlay:SetParent(BBF.hiddenFrame)
    local function UpdateCompass()
        if skin.changing then return end
        skin.changing = true
        local rotated = GetCVarBool("rotateMinimap")
        local locked = MinimapCompassTexture:HasAnyForbiddenAspects(Enum.ForbiddenAspect.SetTexture)
        northTag:SetShown(not rotated)
        if not locked then
            if not compass.masked then
                compass.masked = true
                MinimapCompassTexture:AddMaskTexture(compassMask)
            end
            MinimapCompassTexture:SetTexture(ART .. "CompassRing")
            MinimapCompassTexture:SetTexCoord(0, 1, 0, 1)
            MinimapCompassTexture:SetSize(365 * 0.7, 365 * 0.7)
        end
        compass:SetShown(rotated and not locked and not IsInInstance())
        skin.changing = false
    end
    hooksecurefunc(MinimapCompassTexture, "SetAtlas", UpdateCompass)
    hooksecurefunc(MinimapCompassTexture, "SetSize", UpdateCompass)
    CVarCallbackRegistry:RegisterCallback("rotateMinimap", UpdateCompass, skin)
    skin:RegisterEvent("PLAYER_ENTERING_WORLD")
    skin:RegisterEvent("ZONE_CHANGED_NEW_AREA")
    skin:SetScript("OnEvent", UpdateCompass)
    UpdateCompass()

    title = CreateFrame("Frame", nil, MinimapCluster.MinimapContainer)
    title:SetSize(176, 28)
    title:SetFrameLevel(Minimap:GetFrameLevel() + 1)

    local header = AddTexture(title, "ARTWORK", 0, ART .. "UI-Minimap-Border", 176, 28, "BOTTOM", title, "BOTTOM", 0, 0)
    header:SetTexCoord(0.3125, 1, 0, 0.109375)
    BBF.classicMinimapHeader = header

    local function HideButtonArt(button)
        if button.StateTexture then button.StateTexture:SetParent(BBF.hiddenFrame) end
        if button.AddTexture then button.AddTexture:SetParent(BBF.hiddenFrame) end
        if button.BorderTop then button.BorderTop:SetParent(BBF.hiddenFrame) end
    end

    local zoneButton = MinimapCluster.ZoneTextButton
    zoneButton:SetParent(title)
    zoneButton:SetFrameLevel(skin:GetFrameLevel() + 3)
    HideButtonArt(zoneButton)
    MinimapZoneText:SetFontObject(GameFontNormal)
    if MinimapCluster.UpdateMinimapConfig then
        hooksecurefunc(MinimapCluster, "UpdateMinimapConfig", function()
            zoneButton:SetFrameLevel(skin:GetFrameLevel() + 3)
        end)
    end
    zoneButton:SetSize(156, 12)
    KeepPoint(zoneButton, "CENTER", header, "CENTER", 0, 0)
    headerUnderneath = MinimapCluster:GetSettingValueBool(Enum.EditModeMinimapSetting.HeaderUnderneath)
    hooksecurefunc(MinimapCluster, "SetHeaderUnderneath", function(_, underneath)
        headerUnderneath = underneath
        BBF.UpdateClassicMinimapLayout()
    end)
    MinimapZoneText:ClearAllPoints()
    MinimapZoneText:SetSize(140, 12)
    MinimapZoneText:SetPoint("CENTER", zoneButton, "CENTER", 0, 1)
    MinimapZoneText:SetJustifyH("CENTER")

    for _, zoom in ipairs({ { Minimap.ZoomIn, "In", 69, -37 }, { Minimap.ZoomOut, "Out", 43, -65 } }) do
        local button, kind = zoom[1], zoom[2]
        button:SetParent(skin)
        button:ClearAllPoints()
        button:SetSize(32, 32)
        button:SetPoint("CENTER", skin, "CENTER", zoom[3], zoom[4])
        button:SetHitRectInsets(4, 4, 2, 6)
        button:SetNormalTexture(ART .. "UI-Minimap-Zoom" .. kind .. "Button-Up")
        button:SetPushedTexture(ART .. "UI-Minimap-Zoom" .. kind .. "Button-Down")
        button:SetDisabledTexture(ART .. "UI-Minimap-Zoom" .. kind .. "Button-Disabled")
        button:SetHighlightTexture(ART .. "UI-Minimap-ZoomButton-Highlight", "ADD")
        for _, texture in ipairs({ button:GetNormalTexture(), button:GetPushedTexture(), button:GetDisabledTexture(), button:GetHighlightTexture() }) do
            texture:SetTexCoord(0, 1, 0, 1)
        end
        button:GetDisabledTexture():SetDesaturated(false)
        table.insert(BBF.classicMinimapTextures, button:GetNormalTexture())
        table.insert(BBF.classicMinimapTextures, button:GetPushedTexture())
        table.insert(BBF.classicMinimapTextures, button:GetDisabledTexture())
        button:Show()
    end
    Minimap:HookScript("OnLeave", function(self)
        self.ZoomIn:Show()
        self.ZoomOut:Show()
    end)

    local tracking = MinimapCluster.Tracking
    if tracking then
        tracking:SetParent(skin)
        tracking:ClearAllPoints()
        tracking:SetSize(32, 32)
        PlaceTracking()

        tracking.Background:SetTexture(ART .. "UI-Minimap-Background")
        tracking.Background:SetTexCoord(0, 1, 0, 1)
        tracking.Background:ClearAllPoints()
        tracking.Background:SetSize(25, 25)
        tracking.Background:SetPoint("TOPLEFT", tracking, "TOPLEFT", 2, -4)
        tracking.Background:SetVertexColor(1, 1, 1, 0.6)

        local trackingIcon = tracking:CreateTexture(nil, "ARTWORK")
        trackingIcon:SetTexture(ART .. "Tracking\\None")
        trackingIcon:SetSize(20, 20)
        trackingIcon:SetPoint("TOPLEFT", tracking, "TOPLEFT", 6, -6)

        local button = tracking.Button
        HideButtonArt(button)
        button:ClearAllPoints()
        button:SetSize(32, 32)
        button:SetPoint("TOPLEFT", tracking, "TOPLEFT")
        button:ClearNormalTexture()
        button:ClearPushedTexture()
        button:SetHighlightTexture(ART .. "UI-Minimap-ZoomButton-Highlight", "ADD")
        button:GetHighlightTexture():SetTexCoord(0, 1, 0, 1)
        AddTexture(button, "BORDER", 0, TRACKING_BORDER, 54, 54, "TOPLEFT")
        MakeRimDraggable(button, "classicMinimapTrackingAngle", PlaceTracking)
    end

    local indicators = MinimapCluster.IndicatorFrame
    indicators:SetParent(skin)
    local mail = indicators.MailFrame
    local craftingOrder = indicators.CraftingOrderFrame
    local indicatorList = {
        { mail, mail:CreateTexture(nil, "ARTWORK"), "Interface\\Icons\\INV_Letter_15", "TOPRIGHT", 94, 33 },
    }
    if craftingOrder and MiniMapCraftingOrderIcon then
        table.insert(indicatorList, { craftingOrder, MiniMapCraftingOrderIcon, "Interface\\Icons\\INV_Hammer_12", "CENTER", -76, -16 })
    end
    for _, indicator in ipairs(indicatorList) do
        local frame, icon = indicator[1], indicator[2]
        frame.ignoreInLayout = true
        frame:ClearAllPoints()
        frame:SetSize(33, 33)
        frame:SetPoint(indicator[4], skin, "CENTER", indicator[5], indicator[6])
        icon:SetTexture(indicator[3])
        icon:SetTexCoord(0.05, 0.95, 0.05, 0.95)
        icon:ClearAllPoints()
        icon:SetSize(18, 18)
        icon:SetPoint("TOPLEFT", frame, "TOPLEFT", 7, -6)
        AddTexture(frame, "OVERLAY", 0, TRACKING_BORDER, 52, 52, "TOPLEFT")
        local mask = frame:CreateMaskTexture()
        mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        mask:SetAllPoints(icon)
        icon:AddMaskTexture(mask)
        local background = frame:CreateTexture(nil, "BACKGROUND")
        background:SetTexture(ART .. "UI-Minimap-Background")
        background:SetSize(25, 25)
        background:SetPoint("CENTER", icon, "CENTER")
        background:SetVertexColor(1, 1, 1, 0.6)
    end
    PlaceMail()
    MakeRimDraggable(mail, "classicMinimapMailAngle", PlaceMail)
    MiniMapMailIcon:SetAlpha(0)
    if mail.NewMailFlipbook then mail.NewMailFlipbook:SetTexture(nil) end
    if mail.MailReminderFlipbook then mail.MailReminderFlipbook:SetTexture(nil) end
    indicators:Layout()

    local difficulty = MinimapCluster.InstanceDifficulty
    if difficulty then
        difficulty:SetParent(title)
        difficulty:SetFrameLevel(skin:GetFrameLevel() + 10)
        local function PlaceDifficulty()
            difficulty:ClearAllPoints()
            if headerUnderneath then
                difficulty:SetPoint("BOTTOMLEFT", header, "TOPLEFT", 10, -5)
            else
                difficulty:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 10, 5)
            end
            difficulty:SetFlipped(headerUnderneath)
        end
        hooksecurefunc(MinimapCluster, "SetHeaderUnderneath", PlaceDifficulty)
        PlaceDifficulty()

        for _, text in ipairs({ difficulty.Default.Text, difficulty.Guild.Instance.Text }) do
            local font, size = text:GetFont()
            text:SetFont(font, size, "OUTLINE")
        end
        function BBF.UpdateClassicMinimapDifficulty()
            local r, g, b = 0.588, 0.588, 0.6
            if BBF.MinimapBronzeTintActive and BBF.MinimapBronzeTintActive() then
                r, g, b = 0.573, 0.435, 0.216
            end
            for _, mode in ipairs({ difficulty.Default, difficulty.ChallengeMode }) do
                mode.Border:SetDesaturated(true)
                mode.Border:SetVertexColor(r, g, b, 1)
                mode.Background:SetVertexColor(0, 0, 0, 0.5)
            end
        end
        hooksecurefunc(difficulty, "SetFlipped", BBF.UpdateClassicMinimapDifficulty)
        BBF.UpdateClassicMinimapDifficulty()
    end

    local function TintCycleBorder(frame)
        for _, region in ipairs({ frame:GetRegions() }) do
            if region:IsObjectType("Texture") and region:GetAtlas() and region:GetAtlas():lower() == "ui-hud-minimap-frame-cycle" then
                region:SetDesaturated(true)
                region:SetVertexColor(1, 0.816, 0.251, 1)
            end
        end
        for _, child in ipairs({ frame:GetChildren() }) do
            TintCycleBorder(child)
        end
    end
    TintCycleBorder(Minimap)

    local coords = MinimapCluster.MinimapContainer.PlayerCoords
    local function Relayout()
        local width = Minimap:GetWidth()
        if not width or width <= 0 then return end
        local scale = width / SKIN_BASE_WIDTH
        skin:SetScale(scale)
        BBF.UpdateClassicMinimapLayout()

        local diel = MinimapCluster.DielFrame
        if diel then
            diel:SetScale(1 / scale)
            PlaceDiel()
        end

    end
    if MinimapCluster.DielFrame then
        MinimapCluster.DielFrame:SetParent(skin)
        MakeRimDraggable(MinimapCluster.DielFrame, "classicMinimapDielAngle", PlaceDiel)
        hooksecurefunc(MinimapCluster, "SetEditModeScale", Relayout)
    end
    Minimap:HookScript("OnSizeChanged", Relayout)
    Relayout()

    if Minimap:GetNumPoints() == 1 then
        Minimap.bbfBasePoint = { Minimap:GetPoint(1) }
    end
    hooksecurefunc(Minimap, "SetPoint", function(self, ...)
        if self.changing then return end
        self.bbfBasePoint = { ... }
        BBF.UpdateClassicMinimapLayout()
    end)
    BBF.UpdateClassicMinimapLayout()

    local calendar = GameTimeFrame
    local calendarFile = "Interface\\Calendar\\UI-Calendar-Button"
    local upCoords = { 0, 0.390625, 0, 0.78125 }
    local downCoords = { 0.5, 0.890625, 0, 0.78125 }
    calendar:SetParent(skin)
    calendar:SetFrameLevel(skin:GetFrameLevel() + 3)
    calendar:SetSize(CALENDAR_SIZE, CALENDAR_SIZE)
    calendar:SetHitRectInsets(5, 0, 4, 8)
    HideButtonArt(calendar)
    calendar:SetNormalTexture(calendarFile)
    calendar:GetNormalTexture():SetTexCoord(unpack(upCoords))
    calendar:SetPushedTexture(calendarFile)
    calendar:GetPushedTexture():SetTexCoord(unpack(downCoords))
    calendar:SetHighlightTexture(ART .. "UI-Minimap-ZoomButton-Highlight", "ADD")
    calendar:GetNormalTexture():SetDrawLayer("BACKGROUND")
    calendar:GetPushedTexture():SetDrawLayer("BACKGROUND")
    table.insert(BBF.classicMinimapTextures, calendar:GetNormalTexture())
    table.insert(BBF.classicMinimapTextures, calendar:GetPushedTexture())

    local page = calendar:CreateTexture(nil, "BORDER")
    page:SetTexture(calendarFile)
    page:SetAllPoints(calendar)
    page:SetTexCoord(unpack(upCoords))
    local pageMask = calendar:CreateMaskTexture()
    pageMask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    pageMask:SetSize(CALENDAR_PAGE_SIZE, CALENDAR_PAGE_SIZE)
    pageMask:SetPoint("CENTER", calendar, "CENTER", CALENDAR_PAGE_X, CALENDAR_PAGE_Y)
    page:AddMaskTexture(pageMask)
    BBF.classicCalendarPage = page
    hooksecurefunc(calendar, "OnButtonStateChanged", function(self)
        page:SetTexCoord(unpack(self:GetButtonState() == "PUSHED" and downCoords or upCoords))
    end)

    local dayFont = CreateFont("BBFClassicCalendarDayFont")
    dayFont:CopyFontObject(GameFontBlack)
    local fontPath = GameFontBlack:GetFont()
    if BetterBlizzFramesDB.changeAllFontsIngame then
        fontPath = BBF.LSM:Fetch(BBF.LSM.MediaType.FONT, BetterBlizzFramesDB.allIngameFont)
    end
    dayFont:SetFont(fontPath, 10, "OUTLINE")
    dayFont:SetTextColor(1, 1, 1)
    local day = calendar:CreateFontString(nil, "ARTWORK")
    day:SetFontObject(dayFont)
    day:SetDrawLayer("ARTWORK", -1)
    day:SetPoint("CENTER", calendar, "CENTER", -1, -1)
    calendar:SetFontString(day)
    calendar:SetPushedTextOffset(1, -1)
    local function UpdateDay()
        calendar:SetText(C_DateAndTime.GetCurrentCalendarTime().monthDay)
    end
    hooksecurefunc(calendar, "SetDate", UpdateDay)
    UpdateDay()
    PlaceCalendar()
    MakeRimDraggable(calendar, "classicMinimapCalendarAngle", PlaceCalendar)
    calendar:Show()
    BBF.UpdateMinimapCalendar()

    for _, frame in pairs({ MinimapCluster.BorderTop, AddonCompartmentFrame, BBF.isForever and ExpansionLandingPageMinimapButton or nil }) do
        frame:Hide()
        frame:HookScript("OnShow", frame.Hide)
    end
    if not BBF.isForever then
        ExpansionLandingPageMinimapButton:SetFrameLevel(skin:GetFrameLevel() + 3)
        ExpansionLandingPageMinimapButton:SetFixedFrameLevel(true)
    end

    EventUtil.ContinueOnAddOnLoaded("Blizzard_TimeManager", function()
        local clock = TimeManagerClockButton
        clock:SetParent(skin)
        clock:SetSize(60, 28)
        KeepPoint(clock, "CENTER", skin, "CENTER", 0, -74 - CLOCK_DROP * SKIN_BASE_WIDTH / Minimap:GetWidth())
        KeepPoint(TimeManagerClockTicker, "CENTER", clock, "CENTER", 3, 1.5)
        if coords then
            KeepPoint(coords, "TOP", TimeManagerClockTicker, "BOTTOM", 0, -1)
        end

        local background = clock:CreateTexture(nil, "BORDER")
        background:SetTexture("Interface\\TimeManager\\ClockBackground")
        background:SetTexCoord(0.015625, 0.8125, 0.015625, 0.390625)
        background:SetAllPoints(clock)
        table.insert(BBF.classicMinimapTextures, background)

        if BBF.isForever then
            BBF.UpdateBronzeTint()
        end
    end)
end
