local NEW_ATLAS = "Islands-AzeriteBoss"
local DEFAULT_ATLAS = "UI-HUD-UnitFrame-Target-HighLevelTarget_Icon"
local CLASSIC_SKULL = "Interface\\TargetingFrame\\UI-TargetingFrame-Skull"

local function NewSkullSize(frame, skull)
    if frame.ClassicFrame and skull:GetParent() == frame.ClassicFrame then
        if BBF.ClassicHDTexturesActive() then return 29, 34 end
        return 29, 34, 0.5, 0.5
    end
    if frame.noPortraitMode then return 23, 25 end
    if BBF.isForever then
        if BBF.RetailTexturesOn and BBF.RetailTexturesOn(frame.unit) then return 29, 34, 0, 0.5 end
        return 29, 33, 0, 0.5
    end
    return 23, 25
end

local function ForeverDefaultSkull(frame, skull)
    if not BBF.isForever or frame.isBossFrame or frame.noPortraitMode or BBF.ClassicStyleAddon() then return false end
    return not (frame.ClassicFrame and skull:GetParent() == frame.ClassicFrame)
end

function BBF.UpdateSkullIcon(frame, defaultWidth, defaultHeight)
    local content = frame and frame.TargetFrameContent
    local skull = content and content.TargetFrameContentContextual and content.TargetFrameContentContextual.HighLevelTexture
    local levelText = content and content.TargetFrameContentMain and content.TargetFrameContentMain.LevelText
    if not skull or not levelText then return end
    if defaultWidth then
        skull.bbfDefaultWidth, skull.bbfDefaultHeight = defaultWidth, defaultHeight
    end
    local newSkull = BetterBlizzFramesDB.newSkullLevelIcon
    local width, height, xOffset, yOffset
    if newSkull then
        width, height, xOffset, yOffset = NewSkullSize(frame, skull)
    end
    local defaultLook = not newSkull and ForeverDefaultSkull(frame, skull)
    local classicSkull = not newSkull and frame.ClassicFrame and skull:GetParent() == frame.ClassicFrame
    levelText.bbfClassicSkull = nil
    skull:ClearAllPoints()
    if classicSkull then
        local hd = BBF.ClassicHDTexturesActive()
        skull.bbfX = hd and 0.5 or 0
        skull.bbfY = hd and -0.5 or 0
        levelText.bbfClassicSkull = skull
        BBF.PlaceClassicLevel(levelText)
    elseif (BBF.isForever and frame.isBossFrame) or defaultLook then
        skull:SetPoint("CENTER", content.TargetFrameContentMain.LevelBackgroundCircle, "CENTER", 0, defaultLook and -0.5 or 0)
    else
        skull:SetPoint("CENTER", levelText, "CENTER", xOffset or 0, yOffset or 0)
    end
    if newSkull then
        skull:SetAtlas(NEW_ATLAS)
        skull:SetSize(width, height)
        skull.bbfNewSkull = true
        skull.bbfClassicSkull = nil
    elseif classicSkull and not BBF.ClassicHDTexturesActive() then
        skull:SetTexture(CLASSIC_SKULL)
        skull:SetTexCoord(0, 1, 0, 1)
        skull:SetSize(18, 17)
        skull.bbfClassicSkull = true
        skull.bbfNewSkull = nil
    elseif skull.bbfNewSkull or skull.bbfClassicSkull then
        skull.bbfNewSkull = nil
        skull.bbfClassicSkull = nil
        skull:SetAtlas(DEFAULT_ATLAS, not skull.bbfDefaultWidth)
        if skull.bbfDefaultWidth then
            skull:SetSize(skull.bbfDefaultWidth, skull.bbfDefaultHeight)
        end
    end
    if classicSkull and BBF.ClassicHDTexturesActive() then
        skull:SetSize(15, 18)
    end
    if defaultLook then
        skull:SetSize(16, 20)
    end
end

function BBF.UpdateSkullIcons()
    BBF.UpdateSkullIcon(TargetFrame)
    BBF.UpdateSkullIcon(FocusFrame)
    for i = 1, MAX_BOSS_FRAMES or 5 do
        BBF.UpdateSkullIcon(_G["Boss" .. i .. "TargetFrame"])
    end
end
