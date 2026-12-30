BBF.StatusTextLayouts = {
    player = {
        ["camelot"] = { left = 72.5, right = 191.5, health = -38.5, mana = -52.5, center = 1.5, nameY = -28, alt = -63, forever = { mana = -52 } },
        ["classic"] = { left = 108, right = 225, health = -47.5, mana = -58.5, center = 1.25, nameY = -38, alt = -70.5, altLeft = 114, altRight = 218.5, retail = { altRight = 219, altCenter = 1.25 } },
        ["noPortrait"] = { left = 67.5, right = 187, health = -12.5, mana = -27.5, center = 0.75, nameY = -1, alt = -38.5, forever = { left = 66, center = 2, alt = -39 } },
        ["pixel"] = { left = 0, right = 129.5, health = -11.5, mana = -4, center = 0.25, nameY = 1, alt = -13, forever = { mana = -4.5, center = 0.75, alt = -13.5 } },
        ["retail"] = { left = 69, right = 190.5, health = -36.5, mana = -52.5, center = 0.5, nameY = -24.5, alt = -63, forever = { left = 68.5, right = 191.5, center = 0.5, nameY = -24.5 } },
        ["symmetric"] = { left = 66.5, right = 187.5, health = -34, mana = -49.5, center = 0.5, nameY = -22, alt = -60, forever = { left = 65.5, health = -34, mana = -49.5, center = 1.25, nameY = -22, alt = -59.5 } },
        ["camelot.big"] = { health = -35, nameY = -19 },
        ["camelot.nomana"] = { health = -45, forever = { health = -44 } },
        ["camelot.xl"] = { health = -30.5, nameY = -11.5 },
        ["classic.big"] = { health = -38.5, nameY = -21, forever = { health = -39 } },
        ["classic.nomana"] = { health = -53 },
        ["retail.big"] = { health = -33, nameY = -17, forever = { left = 68.5, center = 0.5 } },
        ["retail.nomana"] = { health = -42, forever = { left = 70, right = 190.5, health = -42.5, center = 0.25, nameY = -25 } },
        ["retail.xl"] = { health = -31, nameY = -13, forever = { left = 68.5, right = 190.5, health = -30.5, center = 0.5 } },
        ["symmetric.big"] = { left = 65, health = -30, center = -0.25, nameY = -14, forever = { left = 66.5, health = -30.5, center = 0.5, nameY = -14.5 } },
        ["symmetric.xl"] = { left = 63, health = -28.5, center = 0.25, nameY = -10.5, forever = { left = 65, right = 188, health = -28.5, center = 0.25, nameY = -10.5 } },
        ["camelot.big.inside"] = { health = -40.5, nameY = -33.5 },
        ["camelot.big.nomana"] = { health = -40, nameY = -20 },
        ["camelot.xl.inside"] = { health = -40, nameY = -27.5 },
        ["camelot.xl.nomana"] = { health = -36 },
        ["classic.big.inside"] = { health = -46.5, nameY = -37.5 },
        ["classic.big.nomana"] = { health = -43.5, forever = { health = -44 } },
        ["noPortrait.big.nomana"] = { health = -17.5, forever = { health = -18 } },
        ["retail.big.inside"] = { health = -33, nameY = -16.5, forever = { health = -40, nameY = -31 } },
        ["retail.big.nomana"] = { health = -38, nameY = -16.5, forever = { left = 69, right = 190, health = -38, center = -1, nameY = -17 } },
        ["retail.xl.inside"] = { health = -40, nameY = -27, forever = { left = 67.5, health = -40.5, nameY = -27 } },
        ["retail.xl.nomana"] = { health = -36.5, nameY = -13.5, forever = { left = 69, health = -36, center = -0.25, nameY = -12.5 } },
        ["camelot.big.nomana.inside"] = { health = -46, nameY = -33.5 },
        ["camelot.xl.nomana.inside"] = { health = -42.5, nameY = -26 },
        ["retail.big.nomana.inside"] = { health = -44.5, nameY = -30.5, forever = { left = 69.5, right = 190.5, health = -43.5, center = -1, nameY = -30 } },
        ["retail.xl.nomana.inside"] = { health = -42.5, nameY = -26.5, forever = { health = -42, nameY = -26 } },
        ["noPortrait.nomana"] = { health = -12, forever = { health = -12.5 }, retail = { alt = -38 } },
        ["pixel.nomana"] = { health = -11, forever = { health = -11.5 }, retail = { alt = -3.5 } },
    },
    target = {
        ["camelot"] = { left = 5.5, right = 125, health = -38.5, mana = -52.5, center = 0.75, nameY = -28, forever = { mana = -52 } },
        ["classic"] = { left = 6.5, right = 122.5, health = -47, mana = -58.5, center = 2.25, nameY = -38, forever = { health = -47.5 } },
        ["noPortrait"] = { left = 68, right = 187, health = -12.5, mana = -27.5, center = 1, nameY = -1, forever = { left = 66 } },
        ["pixel"] = { left = 0, right = 129, health = -11.5, mana = -4, center = 0.5, nameY = 1, forever = { mana = -4.5, center = 1 } },
        ["retail"] = { left = 4, right = 125, health = -33.5, mana = -50, center = 3.5, nameY = -22, forever = { left = 2.5, right = 125.5, health = -34, mana = -49.5, center = 5, nameY = -22 } },
        ["camelot.big"] = { health = -35, nameY = -19.5 },
        ["camelot.nomana"] = { health = -45, forever = { health = -44 } },
        ["camelot.xl"] = { health = -30.5, nameY = -11.5 },
        ["classic.big"] = { health = -38.5, nameY = -21, forever = { health = -39 } },
        ["classic.nomana"] = { health = -53 },
        ["noPortrait.big"] = { health = -17.5, forever = { health = -18.5 } },
        ["retail.big"] = { health = -30, nameY = -14, forever = { left = 2.5, right = 125, health = -30.5, nameY = -14.5 } },
        ["retail.nomana"] = { health = -39, forever = { left = 4, right = 127, health = -40, nameY = -22.5 } },
        ["retail.xl"] = { health = -28, nameY = -11, forever = { left = 2.5, right = 125, health = -29, nameY = -10.5 } },
        ["camelot.big.inside"] = { health = -40.5, nameY = -33.5 },
        ["camelot.big.nomana"] = { health = -40, nameY = -20 },
        ["camelot.xl.inside"] = { health = -40, nameY = -27.5 },
        ["camelot.xl.nomana"] = { health = -36 },
        ["classic.big.inside"] = { health = -46.5, nameY = -37.5 },
        ["classic.big.nomana"] = { health = -44, nameY = -21, forever = { health = -44.5 } },
        ["retail.big.inside"] = { forever = { left = 3, health = -38, nameY = -28.5 } },
        ["retail.big.nomana"] = { health = -36, forever = { left = 3, health = -36 } },
        ["retail.xl.inside"] = { health = -37.5, nameY = -24.5, forever = { health = -38, nameY = -24.5 } },
        ["retail.xl.nomana"] = { health = -33.5, nameY = -10, forever = { left = 4, right = 126 } },
        ["noPortrait.nomana"] = { health = -12, forever = { health = -12.5 } },
        ["pixel.nomana"] = { health = -11, forever = { health = -11.5 } },
        ["retail.nomana.minus"] = { retail = { health = -29.5 } },
        ["retail.xl.minus.inside"] = { retail = { health = -37.5, nameY = -24.5 } },
    },
    tot = {
        ["camelot"] = { left = 45, right = 115, health = -24, mana = -34, center = 1, nameY = -16.5 },
        ["classic"] = { left = 43.5, right = 93.5, health = -19, mana = -28, center = 0.5, nameY = -44.5 },
        ["noPortrait"] = { left = 33, right = 96.5, health = -9, mana = -20, center = 1.25, nameY = -1, forever = { health = -9.5, center = 1.75 } },
        ["pixel"] = { left = 0, right = 64.5, health = -7.5, mana = -3.5, center = 0.25, nameY = 1, forever = { right = 65, center = 0 } },
        ["retail"] = { left = 45, right = 113.5, health = -21.5, mana = -31.5, center = 0.25, nameY = -14.5, forever = { left = 43, health = -22, mana = -35, nameY = -15 } },
        ["camelot.big"] = { health = -22.5, nameY = -13 },
        ["camelot.classicToT"] = { health = -18.5, mana = -28.5, nameY = -44.5 },
        ["camelot.nomana"] = { health = -28 },
        ["camelot.xl"] = { health = -18, nameY = -3.5 },
        ["classic.classicToT"] = { health = -19, mana = -28, nameY = -45.5 },
        ["classic.nomana"] = { health = -23 },
        ["noPortrait.nomana"] = { health = -9 },
        ["retail.big"] = { health = -23, mana = -35, forever = { left = 43.5, health = -23.5, mana = -38.5, center = 0, nameY = -14.5 } },
        ["retail.classicToT"] = { health = -18.5, mana = -28.5, nameY = -44, forever = { right = 114, center = 0, nameY = -44 } },
        ["retail.nomana"] = { left = 44, health = -25.5, forever = { left = 43.5, right = 114, health = -26 } },
        ["retail.xl"] = { left = 44, health = -18, mana = -34.5, nameY = -2.5, forever = { left = 43.5, health = -18.5, mana = -38.5, center = 0.25, nameY = -3 } },
        ["camelot.big.nomana"] = { health = -27, nameY = -13.5 },
        ["camelot.xl.inside"] = { health = -24, nameY = -17.5 },
        ["camelot.xl.nomana"] = { health = -21.5, nameY = -3 },
        ["classic.big.nomana"] = { health = -23, nameY = -43.5 },
        ["noPortrait.big.nomana"] = { health = -12.5, forever = { health = -13 } },
        ["retail.big.nomana"] = { left = 44, health = -27.5, forever = { left = 43.5, right = 113, health = -28, center = 1.25 } },
        ["retail.xl.inside"] = { health = -25, nameY = -16, forever = { right = 114, health = -24.5, nameY = -16.5 } },
        ["retail.xl.nomana"] = { health = -22.5 },
        ["camelot.nomana.classicToT"] = { health = -23, nameY = -12 },
        ["camelot.big.nomana.classicToT"] = { health = -23, nameY = -12 },
        ["camelot.xl.nomana.classicToT"] = { health = -23, nameY = -12 },
        ["camelot.xl.nomana.inside.classicToT"] = { health = -23, nameY = -12 },
    },
    pet = {
        ["camelot"] = { left = 45, right = 114, health = -23.5, mana = -33.5, center = 1.5, nameY = -16.5 },
        ["classic"] = { left = 45.5, right = 115, health = -24, mana = -33.5, center = -0.25, nameY = -19 },
        ["noPortrait"] = { left = 33, right = 94.5, health = -19.5, mana = -31.5, center = -0.25, nameY = -8, forever = { left = 34, right = 96.5, health = -9.5, mana = -20, center = 1.25, nameY = 0 } },
        ["pixel"] = { left = 0, right = 65, health = -7.5, mana = -3.5, center = 0, nameY = 1.5, forever = { center = 1.5 } },
        ["retail"] = { left = 44, right = 114, health = -22.5, mana = -31.5, center = 0.5, nameY = -15.5, forever = { left = 43, right = 113.5, health = -21.5, mana = -31, nameY = -15 } },
        ["camelot.big"] = { health = -22.5, nameY = -13.5 },
        ["camelot.nomana"] = { health = -27.5 },
        ["camelot.xl"] = { health = -17, nameY = -3.5 },
        ["classic.big"] = { health = -19, nameY = -8 },
        ["classic.nomana"] = { health = -28.5 },
        ["noPortrait.nomana"] = { health = -9.5, nameY = -0.5 },
        ["retail.big"] = { health = -23.5, mana = -35, nameY = -15, forever = { left = 43.5, right = 114, health = -23, mana = -34.5, center = -0.25 } },
        ["retail.nomana"] = { health = -26, forever = { left = 42.5, right = 113, center = -0.25 } },
        ["retail.xl"] = { health = -18.5, mana = -35, nameY = -3.5, forever = { left = 43.5, right = 114, health = -18, mana = -34.5, center = -0.75 } },
        ["camelot.big.nomana"] = { health = -26.5 },
        ["camelot.xl.inside"] = { health = -23.5, nameY = -17.5 },
        ["camelot.xl.nomana"] = { health = -22 },
        ["classic.big.nomana"] = { health = -23.5 },
        ["noPortrait.big.nomana"] = { health = -9.5, nameY = -0.5, forever = { health = -13.5 } },
        ["retail.big.nomana"] = { health = -27.5, nameY = -15, forever = { left = 42.5, right = 113, health = -27, center = -0.25, nameY = -15 } },
        ["retail.xl.inside"] = { health = -23.5, nameY = -15, forever = { left = 44.5, right = 113.5, health = -23, center = 0, nameY = -14.5 } },
        ["retail.xl.nomana"] = { health = -22.5, forever = { left = 44.5, right = 113.5, health = -22, center = 0 } },
        ["camelot.xl.nomana.inside"] = { health = -26, nameY = -15.5 },
        ["retail.xl.nomana.inside"] = { health = -27.5, nameY = -15, forever = { health = -26.5, nameY = -14.5 } },
    },
    party = {
        ["camelot"] = { left = 44, right = 115, health = -23.5, mana = -34, center = 0, nameY = -16, forever = { health = -24, nameLeft = 49, nameRight = 112 } },
        ["classic"] = { left = 64, right = 131.84, health = -27.36, mana = -34.92, center = 1.44, nameY = -23, forever = { left = 63, right = 132.84, health = -27.72, nameY = -24.5 } },
        ["noPortrait"] = { left = 40, right = 112, health = -9, mana = -20.5, center = 0.25, nameY = -1, forever = { left = 39.24, right = 112.68, health = -9.36, mana = -20.88, center = 0.18, nameY = 0.5 } },
        ["pixel"] = { left = 0, right = 99, health = -11.5, mana = -4.5, center = 0.5, nameY = 0.5, forever = { right = 100.08, health = -11.16, mana = -3.96, center = 0.36 } },
        ["retail"] = { left = 44, right = 115, health = -22, mana = -31.5, center = 0, nameY = -14.5, forever = { left = 43, health = -21.5 } },
        ["camelot.big"] = { health = -22.5, nameY = -12.5 },
        ["camelot.nomana"] = { health = -27.5 },
        ["camelot.xl"] = { health = -17.5, nameY = -2 },
        ["classic.big"] = { health = -22.32, nameY = -13 },
        ["classic.nomana"] = { health = -30.96 },
        ["noPortrait.nomana"] = { health = -9, nameY = -0.5, forever = { health = -8.64, nameY = -1.5 } },
        ["retail.big"] = { health = -24, mana = -34.5, nameY = -14, forever = { left = 43.5, health = -23.5, mana = -35, center = -0.25, nameY = -14.5 } },
        ["retail.nomana"] = { health = -26, forever = { right = 113, health = -26.5 } },
        ["retail.xl"] = { health = -18.5, mana = -34.5, nameY = -2.5, forever = { left = 44, right = 114, health = -18, mana = -35, center = -0.25 } },
        ["camelot.big.nomana"] = { health = -26.5 },
        ["camelot.xl.inside"] = { health = -23, nameY = -17 },
        ["camelot.xl.nomana"] = { health = -22 },
        ["classic.big.nomana"] = { health = -25.78, nameY = -12.5, forever = { health = -26.28 } },
        ["noPortrait.big.nomana"] = { health = -13, nameY = -1, forever = { health = -12.6, nameY = -1.5 } },
        ["retail.big.nomana"] = { right = 113.5, health = -28, nameY = -14.5, forever = { left = 43, right = 113, health = -27.5, center = 0 } },
        ["retail.xl.inside"] = { health = -24.5, nameY = -16, forever = { health = -23.5, nameY = -17 } },
        ["retail.xl.nomana"] = { right = 113, health = -23, forever = { right = 112.5, health = -22.5, center = 0.5 } },
        ["retail.xl.nomana.inside"] = { health = -28, nameY = -15, forever = { health = -27.5 } },
        ["pixel.nomana"] = { health = -11, forever = { health = -11.16 } },
    },
}

local FIELDS = { "left", "right", "health", "mana", "center", "nameY", "nameLeft", "nameRight", "alt", "altLeft", "altRight", "altCenter" }
local USER_DEFAULT = { x = 0, y = 0, center = 0, scale = 1, insetLeft = 0, insetRight = 0 }
local USER_GROUPS = { player = "Player", target = "Target", party = "Party", tot = "ToT" }
local CLIENT = BBF.isForever and "forever" or "retail"
local POINTS = { "LEFT", "CENTER", "RIGHT" }
local NAME_HEIGHT = { player = 12, target = 12, tot = 10, pet = 10, party = 10 }
local GROUP_ICON = { x = 1, y = 11 }
local GROUP_ICON_DEFAULT = { player = { "TOPLEFT", 86, -10 }, target = { "TOPRIGHT", -85, -8 } }
local LEVEL_ROOM = 25
local LEVEL_EDGE = { player = 0, target = 1.5 }
local LEVEL_EDGE_INSIDE = { player = 1, target = 0 }
local NAME_CENTER_SHIFT = -0.5
local ALIGN_PIXELS = 2
local HIDE_MANA = { Target = "hideUnitFrameTargetMana", Focus = "hideUnitFrameFocusMana" }

local state = {}
local textOwner = {}
local nameBoxes = {}
local nameOwner = {}

local function SetHiddenTextAlpha(text, alpha)
    text.bbfStatusTextHiding = true
    text:SetAlpha(alpha)
    text.bbfStatusTextHiding = nil
end

local function KeepTextHidden(text, alpha)
    if not text.bbfStatusTextHiders or text.bbfStatusTextHiding or text.bbfStatusTextForcing then return end
    text.bbfStatusTextShownAlpha = alpha
    SetHiddenTextAlpha(text, 0)
end

local function KeepColoredTextHidden(text)
    if not text.bbfStatusTextHiders then return end
    SetHiddenTextAlpha(text, 0)
end

function BBF.SetStatusTextHidden(text, owner, hidden)
    if not text then return end
    local hiders = text.bbfStatusTextHiders
    if hidden then
        if not hiders then
            hiders = {}
            text.bbfStatusTextHiders = hiders
            text.bbfStatusTextShownAlpha = text.bbfStatusTextAlpha or text:GetAlpha()
            if not text.bbfStatusTextHideHooked then
                text.bbfStatusTextHideHooked = true
                hooksecurefunc(text, "SetAlpha", KeepTextHidden)
                if text.SetTextColor then
                    hooksecurefunc(text, "SetTextColor", KeepColoredTextHidden)
                end
            end
        end
        hiders[owner] = true
        SetHiddenTextAlpha(text, 0)
    elseif hiders then
        hiders[owner] = nil
        if not next(hiders) then
            text.bbfStatusTextHiders = nil
            SetHiddenTextAlpha(text, text.bbfStatusTextShownAlpha)
        end
    end
end

local function TotUnit(frame)
    if TargetFrame and frame == TargetFrame.totFrame then return "target" end
    if FocusFrame and frame == FocusFrame.totFrame then return "focus" end
end

local function FrameInfo(frame)
    if not frame then return end
    if frame == PlayerFrame then return "player", "player", "Player" end
    if frame == TargetFrame then return "target", "target", "Target" end
    if frame == FocusFrame then return "target", "focus", "Focus" end
    local totUnit = TotUnit(frame)
    if totUnit then return "tot", totUnit, "ToT" end
    if frame == PetFrame then return "pet", "pet", "Pet" end
    if frame.PartyMemberOverlay then return "party", "party", "Party" end
end

local textSets = {}
local NO_TEXTS = {}

local function Fill(set, left, center, right, dead, unconscious)
    set.LEFT, set.CENTER, set.RIGHT, set.DEAD, set.UNCONSCIOUS = left, center, right, dead, unconscious
    return set
end

local function Texts(frame)
    local sets = textSets[frame]
    if not sets then
        sets = { {}, {} }
        textSets[frame] = sets
    end
    local health, mana = sets[1], sets[2]
    if frame == PlayerFrame then
        local manaBar = PlayerFrame_GetManaBar()
        local container = PlayerFrame_GetHealthBarContainer()
        return Fill(health, container.LeftText, container.HealthBarText, container.RightText),
            Fill(mana, manaBar.LeftText, manaBar.ManaBarText, manaBar.RightText)
    end
    if frame == TargetFrame or frame == FocusFrame then
        local main = frame.TargetFrameContent.TargetFrameContentMain
        local container, manaBar = main.HealthBarsContainer, main.ManaBar
        return Fill(health, container.LeftText, container.HealthBarText, container.RightText, container.DeadText, container.UnconsciousText),
            Fill(mana, manaBar.LeftText, manaBar.ManaBarText, manaBar.RightText)
    end
    if frame == PetFrame then
        return Fill(health, PetFrameHealthBarTextLeft, PetFrameHealthBarText, PetFrameHealthBarTextRight),
            Fill(mana, PetFrameManaBarTextLeft, PetFrameManaBarText, PetFrameManaBarTextRight)
    end
    if frame.PartyMemberOverlay then
        local container, manaBar = frame.HealthBarContainer, frame.ManaBar
        return Fill(health, container.LeftText, container.CenterText, container.RightText),
            Fill(mana, manaBar.LeftText, manaBar.CenterText, manaBar.RightText)
    end
    if TotUnit(frame) then
        local bar = frame.HealthBar
        return Fill(health, nil, nil, nil, bar and bar.DeadText, bar and bar.UnconsciousText), NO_TEXTS
    end
    return NO_TEXTS, NO_TEXTS
end

local manaOnlySet = {}
local function ManaOnlyTexts(frame)
    local bar = frame == PlayerFrame and PlayerFrame.ManaOnlyBarBBF
    if not bar then return NO_TEXTS end
    return Fill(manaOnlySet, bar.LeftText, bar.TextString, not BetterBlizzFramesDB.centerCurrentValueOnBars and bar.RightText or nil)
end

local ALT_BARS = { "AlternatePowerBar", "MonkStaggerBar", "EvokerEbonMightBar", "DemonHunterSoulFragmentsBar" }

local function AltTexts(frame)
    local sets = {}
    if frame ~= PlayerFrame then return sets end
    local bars = { PlayerFrame.AltManaBarBBF }
    for _, name in ipairs(ALT_BARS) do bars[#bars + 1] = _G[name] end
    for _, bar in pairs(bars) do
        sets[#sets + 1] = { LEFT = bar.LeftText, CENTER = bar.TextString, RIGHT = bar.RightText }
    end
    return sets
end

function BBF.StatusAltTexts(frame)
    return AltTexts(frame)
end

local function ManaBar(frame)
    if frame == PlayerFrame then return PlayerFrame_GetManaBar() end
    if frame == TargetFrame or frame == FocusFrame then return frame.TargetFrameContent.TargetFrameContentMain.ManaBar end
    if frame == PetFrame then return PetFrameManaBar end
    return frame.ManaBar
end

function BBF.StatusTexts(frame)
    if not FrameInfo(frame) then return {}, {} end
    return Texts(frame)
end

local function ManaHidden(manaBar)
    return not manaBar:IsShown() or manaBar.bbfManaHidden == true
end

local function MiniFrame(unit)
    return BBF.IsMiniFrame((unit == "player" and PlayerFrame) or (unit == "target" and TargetFrame) or (unit == "focus" and FocusFrame))
end

local function RetailArt(unit)
    if BBF.isForever then return BBF.RetailTexturesOn(unit) end
    return not BetterBlizzFramesDB.classicFrames
end

local function SymmetricPlayer()
    if BBF.isForever then return BBF.SymmetricPlayerOn() end
    local db = BetterBlizzFramesDB
    return db.symmetricPlayerFrame and not db.useMiniPlayerFrame and not db.classicFrames and true or false
end

local function NoPortraitStyle(unit)
    if BBF.HasNoPortrait(unit) then
        return BetterBlizzFramesDB.noPortraitPixelBorder and "pixel" or "noPortrait"
    end
end

local ready = false
local login = CreateFrame("Frame")
login:RegisterEvent("PLAYER_LOGIN")
login:SetScript("OnEvent", function(self)
    ready = true
    self:UnregisterAllEvents()
    BBF.RefreshStatusTexts()
end)

function BBF.StatusTextsActive(frame)
    if not ready then return false end
    local key, unit = FrameInfo(frame)
    if not key or MiniFrame(unit) then return false end
    return not BBF.ClassicStyleAddon()
end

function BBF.StatusTextSetup(frame, into)
    local key, unit, bigKey = FrameInfo(frame)
    if not key then return end
    local db = BetterBlizzFramesDB
    local style = db.classicFrames and "classic" or "camelot"
    if RetailArt(unit) then
        style = key == "player" and SymmetricPlayer() and "symmetric" or "retail"
    end
    style = NoPortraitStyle(unit) or style
    local big = BBF.BigHealthbarsOn() and db["bigHealthbar" .. bigKey]
    local xl = db["bigHealthbarExtraLarge" .. bigKey] and not db.classicFrames and style ~= "noPortrait"
    local mode = big and (xl and "xl" or "reduced") or "none"
    local manaBar = ManaBar(frame)
    local manaHidden = manaBar and ManaHidden(manaBar) or false
    local minus = key == "target" and UnitClassification(unit) == "minus"
    local keepsManaLayout = style == "camelot" or style == "classic"
        or (style == "retail" and ((minus and mode ~= "none") or not minus))
        or style == "noPortrait" or style == "pixel"
    if manaHidden and key == "target" and keepsManaLayout and not db[HIDE_MANA[bigKey]] then
        manaHidden = false
    end
    local setup = into or {}
    setup.key = key
    setup.unit = unit
    setup.style = style
    setup.mode = mode
    setup.inside = db.biggerHealthbarsNameInside and mode ~= "none" and (mode == "xl" or key == "player" or key == "target") and true or false
    setup.manaHidden = manaHidden
    setup.minus = minus
    setup.classicToT = key == "tot" and db[unit .. "ToTNameUnder"] and not NoPortraitStyle(unit) and true or false
    return setup
end

local setupScratch = {}
local function SetupOf(frame)
    local scratch = setupScratch[frame]
    if not scratch then
        scratch = {}
        setupScratch[frame] = scratch
    end
    return BBF.StatusTextSetup(frame, scratch)
end

function BBF.StatusTextKey(setup)
    local key = setup.style
    if setup.mode == "reduced" then key = key .. ".big" elseif setup.mode == "xl" then key = key .. ".xl" end
    if setup.manaHidden then key = key .. ".nomana" end
    if setup.minus then key = key .. ".minus" end
    if setup.inside then key = key .. ".inside" end
    if setup.classicToT then key = key .. ".classicToT" end
    return key
end

local function ParentKey(key)
    return key:match("^(.+)%.[^%.]+$")
end

local X_FIELDS = { left = true, right = true, center = true, nameLeft = true, nameRight = true, altLeft = true, altRight = true, altCenter = true }
local X_PER_MODIFIER = { retail = true, symmetric = true }

local BIG_FIXED_FIELDS = { mana = true, alt = true }
local BIG_MODIFIERS = { big = true, xl = true, inside = true }
local TEXTURE_MANA = { tot = true, pet = true, party = true }

local function FieldKey(key, field, fkey)
    local style = key:match("^[^%.]+")
    if X_FIELDS[field] and not X_PER_MODIFIER[style] then return style end
    if BIG_FIXED_FIELDS[field] then
        local bySize = style == "retail" and TEXTURE_MANA[fkey]
        local parts = { style }
        for part in key:gmatch("%.([^%.]+)") do
            if not BIG_MODIFIERS[part] or (bySize and part ~= "inside") then parts[#parts + 1] = part end
        end
        return table.concat(parts, ".")
    end
    return key
end

local fieldKeyCache = {}
function BBF.StatusTextFieldKey(key, field, fkey)
    local byFrame = fieldKeyCache[fkey or false]
    if not byFrame then
        byFrame = {}
        fieldKeyCache[fkey or false] = byFrame
    end
    local byField = byFrame[field]
    if not byField then
        byField = {}
        byFrame[field] = byField
    end
    local result = byField[key]
    if not result then
        result = FieldKey(key, field, fkey)
        byField[key] = result
    end
    return result
end

local function Art(frame, key, style)
    if style == "pixel" then return BBF.PixelBorderBoxes(frame) end
    local art
    if key == "pet" then
        art = PetFrameTexture
    elseif key == "party" then
        art = frame.Texture
    elseif key == "tot" then
        art = frame.FrameTexture
    elseif style == "classic" then
        art = frame.ClassicFrame and frame.ClassicFrame.Texture
    elseif style == "noPortrait" then
        art = frame.noPortraitMode and frame.noPortraitMode.Texture
    elseif frame == PlayerFrame then
        art = frame.PlayerFrameContainer.FrameTexture
    else
        art = frame.TargetFrameContainer.FrameTexture
    end
    return art, art
end

local chainCache = {}
local function Chain(k)
    local chain = chainCache[k]
    if chain then return chain end
    chain = {}
    local at = k
    while at do
        table.insert(chain, 1, at)
        at = ParentKey(at)
    end
    chainCache[k] = chain
    return chain
end

local function ResolveField(layouts, key, field, fkey)
    local value
    for _, k in ipairs(Chain(BBF.StatusTextFieldKey(key, field, fkey))) do
        local entry = layouts and layouts[k]
        if entry then
            local sub = entry[CLIENT]
            if sub and sub[field] ~= nil then
                value = sub[field]
            elseif entry[field] ~= nil then
                value = entry[field]
            end
        end
    end
    return value
end

local function ResolveKey(fkey, key)
    local layouts = BBF.StatusTextLayouts[fkey]
    local v = {}
    for _, field in ipairs(FIELDS) do
        v[field] = ResolveField(layouts, key, field, fkey)
    end
    return v
end

local resolved = {}

local function Cached(fkey, key)
    local byFrame = resolved[fkey]
    if not byFrame then
        byFrame = {}
        resolved[fkey] = byFrame
    end
    local v = byFrame[key]
    if not v then
        v = ResolveKey(fkey, key)
        byFrame[key] = v
    end
    return v
end

local PIXEL_TEXT_GAP = 1
local PIXEL_NAME_GAP = 1
local pixelResolved = {}

local function PixelResolve(frame, v)
    local g = BBF.PixelBorderGeometry(frame)
    if not g then return v end
    local p = pixelResolved[frame]
    if not p then
        p = {}
        pixelResolved[frame] = p
    end
    for _, field in ipairs(FIELDS) do p[field] = v[field] end
    p.left, p.right, p.center = PIXEL_TEXT_GAP, g.health.w - PIXEL_TEXT_GAP, 0
    p.health, p.mana = -g.health.h / 2, -g.mana.h / 2
    p.alt = g.below.y - g.mana.y - g.below.h / 2
    p.altLeft, p.altRight, p.altCenter = PIXEL_TEXT_GAP, g.mana.w - PIXEL_TEXT_GAP, 0
    local manaV = p.manaV
    if not manaV then
        manaV = {}
        p.manaV = manaV
    end
    manaV.left, manaV.right, manaV.center = p.altLeft, p.altRight, 0
    p.nameLeft, p.nameRight, p.nameY = 0, g.health.w, g.edge + PIXEL_NAME_GAP
    return p
end

local function Resolve(frame)
    local setup = SetupOf(frame)
    if not setup then return end
    local key = BBF.StatusTextKey(setup)
    local v = Cached(setup.key, key)
    if setup.style == "pixel" then v = PixelResolve(frame, v) end
    return v, key, setup
end

local userRows = {}
for fkey, group in pairs(USER_GROUPS) do
    local rows = {}
    for i, part in ipairs({ "Health", "Mana" }) do
        local prefix = "statusTextTweak" .. group .. part
        rows[i] = { keys = { prefix .. "X", prefix .. "Y", prefix .. "Center", prefix .. "Scale", prefix .. "LeftInset", prefix .. "RightInset" }, u = {} }
    end
    userRows[fkey] = rows
end

function BBF.StatusTextUser(fkey, mana)
    local rows = userRows[fkey]
    local db = BetterBlizzFramesDB
    if not rows or not db.unitFrameIconTweaks then return USER_DEFAULT end
    local row = rows[mana and 2 or 1]
    local keys, u = row.keys, row.u
    u.x, u.y, u.center, u.scale = db[keys[1]], db[keys[2]], db[keys[3]], db[keys[4]]
    u.insetLeft, u.insetRight = db[keys[5]], db[keys[6]]
    return u
end

local function PixelUnit(region)
    local scale = region:GetEffectiveScale()
    if issecretvalue(scale) or scale == 0 then return end
    return PixelUtil.GetPixelToUIUnitFactor() / scale, scale
end

local function Unsecret(...)
    for i = 1, select("#", ...) do
        local value = select(i, ...)
        if value == nil or issecretvalue(value) then return false end
    end
    return true
end

local TIE_NUDGE = 0.1

local function SnapPoint(region, point, relative, relativePoint, x, y)
    local px, scale = PixelUnit(region)
    if px then
        local ax, ay, relScale = relative:GetLeft(), relative:GetTop(), relative:GetEffectiveScale()
        if ax and ay and not (issecretvalue(ax) or issecretvalue(ay) or issecretvalue(relScale)) then
            local absX, absY = ax * relScale / scale + x, ay * relScale / scale + y
            x = x + (math.floor(absX / px + 0.5) - TIE_NUDGE) * px - absX
            y = y + (math.floor(absY / px + 0.5) - TIE_NUDGE) * px - absY
        end
    end
    region:SetPoint(point, relative, relativePoint, x, y)
    local at = region.bbfStatusTextAt
    if at then
        at[1], at[2], at[3], at[4] = point, relative, x, y
    else
        region.bbfStatusTextAt = { point, relative, x, y }
    end
    return x, y
end

local SWAPPED = { LEFT = "RIGHT", RIGHT = "LEFT" }
function BBF.StatusTextPoint(point)
    return BetterBlizzFramesDB.swapStatusBarTexts and SWAPPED[point] or point
end

local function RowX(v, place, u)
    if place == "LEFT" then return v.left + u.insetLeft + u.x end
    if place == "RIGHT" then return v.right - u.insetRight + u.x end
    return (v.left + v.right) / 2 + (v.center or 0) + u.x + u.center
end

function BBF.StatusTextAnchor(frame, mana, point)
    if not BBF.StatusTextsActive(frame) then return end
    local v, _, setup = Resolve(frame)
    local healthArt, manaArt = Art(frame, setup.key, setup.style)
    if not healthArt or v.health == nil then return end
    local u = BBF.StatusTextUser(setup.key, mana)
    local onMana = mana and not setup.manaHidden and v.mana ~= nil
    return onMana and manaArt or healthArt, RowX(onMana and v.manaV or v, point or "CENTER", u), (onMana and v.mana or v.health) + u.y, u.scale
end

local ANCHOR_TEXTS = {
    HealthBarText = "CENTER", LeftText = "LEFT", RightText = "RIGHT", DeadText = "CENTER", UnconsciousText = "CENTER",
}
local anchorSets = {}

function BBF.StatusTextAnchors(frame)
    if not BBF.StatusTextsActive(frame) then return end
    local v, _, setup = Resolve(frame)
    local art = Art(frame, setup.key, setup.style)
    if not art or v.health == nil then return end
    local u = BBF.StatusTextUser(setup.key)
    local set = anchorSets[frame]
    if not set then
        set = {}
        anchorSets[frame] = set
    end
    for name, point in pairs(ANCHOR_TEXTS) do
        local place = point == "CENTER" and point or BBF.StatusTextPoint(point)
        local anchor = set[name]
        if not anchor then
            anchor = { relativePoint = "TOPLEFT" }
            set[name] = anchor
        end
        anchor[1], anchor[2], anchor[3], anchor.relativeTo = place, RowX(v, place, u), v.health + u.y, art
    end
    return set
end

local realignPending = {}
local function QueueRealign(frame)
    if realignPending[frame] then return end
    realignPending[frame] = true
    C_Timer.After(0, function()
        realignPending[frame] = nil
        if state[frame] then BBF.ApplyStatusTexts(frame) end
    end)
end

local gridWatcher
local function WatchGrid()
    if gridWatcher then return end
    gridWatcher = CreateFrame("Frame")
    gridWatcher:RegisterEvent("UI_SCALE_CHANGED")
    gridWatcher:RegisterEvent("DISPLAY_SIZE_CHANGED")
    gridWatcher:RegisterEvent("PLAYER_ENTERING_WORLD")
    gridWatcher:SetScript("OnEvent", function()
        for frame in pairs(state) do QueueRealign(frame) end
    end)
end

local function RecheckMinus(frame)
    local s = state[frame]
    if s and BBF.StatusTextsActive(frame) and not s.minus ~= not SetupOf(frame).minus then
        BBF.ApplyStatusTexts(frame)
    end
end

local function State(frame)
    local s = state[frame]
    if s then return s end
    s = {}
    state[frame] = s
    hooksecurefunc(frame, "SetPoint", QueueRealign)
    hooksecurefunc(frame, "SetScale", QueueRealign)
    if frame == PlayerFrame then
        hooksecurefunc("PlayerFrame_UpdateArt", function() QueueRealign(PlayerFrame) end)
    end
    if frame.CheckClassification then
        hooksecurefunc(frame, "CheckClassification", RecheckMinus)
    end
    WatchGrid()
    return s
end

local function RecheckMana(manaBar)
    local owner = manaBar.bbfStatusTextOwner
    local s = owner and state[owner]
    if s and s.manaHidden ~= ManaHidden(manaBar) and BBF.StatusTextsActive(owner) then
        BBF.ApplyStatusTexts(owner)
        BBF.ApplyNameArea(owner)
    end
end

local function KeepsManaSlot(frame)
    if frame ~= TargetFrame and frame ~= FocusFrame or not frame.unit then return false end
    return UnitClassification(frame.unit) ~= "minus" or BBF.HasNoPortrait(frame.unit) and true or false
end

function BBF.UpdateManaBackground(manaBar)
    local bg = manaBar and manaBar.BBFBackground
    if not bg or not BetterBlizzFramesDB.addUnitFrameBgTexture then return end
    local shown = manaBar:IsShown() or KeepsManaSlot(manaBar.bbfBgOwner)
    bg:SetShown(shown and not manaBar.bbfManaHidden and true or false)
end

local function CopyMask(proxy, mask)
    local atlas = mask.GetAtlas and mask:GetAtlas()
    if atlas then
        proxy:SetAtlas(atlas)
    else
        proxy:SetTexture(mask:GetTexture(), "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    end
end

function BBF.ManaBackgroundMask(frame, manaBar, mask)
    if frame ~= TargetFrame and frame ~= FocusFrame then return mask end
    local proxy = mask.bbfBgProxy
    if not proxy then
        proxy = manaBar:GetParent():CreateMaskTexture()
        proxy:SetAllPoints(mask)
        mask.bbfBgProxy = proxy
        hooksecurefunc(mask, "SetTexture", function() CopyMask(proxy, mask) end)
        hooksecurefunc(mask, "SetAtlas", function() CopyMask(proxy, mask) end)
    end
    CopyMask(proxy, mask)
    return proxy
end

function BBF.ManaBackgroundParent(frame, manaBar)
    if frame ~= TargetFrame and frame ~= FocusFrame then return manaBar end
    manaBar.bbfBgOwner = frame
    if not manaBar.bbfBgWatched then
        manaBar.bbfBgWatched = true
        manaBar:HookScript("OnShow", BBF.UpdateManaBackground)
        manaBar:HookScript("OnHide", BBF.UpdateManaBackground)
        if frame.CheckClassification then
            hooksecurefunc(frame, "CheckClassification", function()
                BBF.UpdateManaBackground(manaBar)
            end)
        end
    end
    return manaBar:GetParent()
end

function BBF.SetManaBarHidden(manaBar, hidden, alphaRegion)
    if not manaBar then return end
    local region = alphaRegion or manaBar
    region:SetAlpha(hidden and 0 or 1)
    hidden = hidden and true or nil
    if manaBar.bbfManaHidden == hidden then return end
    manaBar.bbfManaHidden = hidden
    BBF.UpdateManaBackground(manaBar)
    RecheckMana(manaBar)
end

local function WatchMana(manaBar, frame)
    manaBar.bbfStatusTextOwner = frame
    if manaBar.bbfStatusTextWatched then return end
    manaBar.bbfStatusTextWatched = true
    manaBar:HookScript("OnShow", RecheckMana)
    manaBar:HookScript("OnHide", RecheckMana)
end

local watchCustomCode = false
local customCodeCanRunLater = false

local function CalledFromCustomCode()
    if not watchCustomCode then return false end
    for line in debugstack(2, 6, 0):gmatch("[^\n]+") do
        if not line:find("[C]", 1, true) and not line:find("statusTextLayout.lua", 1, true) then
            return line:find("BBF Custom Code", 1, true) ~= nil
        end
    end
    return false
end

local function ClaimText(text, ...)
    local points = text:GetNumPoints() > 1 and text.bbfCustomPoints or {}
    points[#points + 1] = { n = select("#", ...), ... }
    text.bbfCustomPoints = points
end

local function RestoreCustomPoints(text)
    local placing = text.bbfStatusTextPlacing
    text.bbfStatusTextPlacing = true
    text:ClearAllPoints()
    for _, args in ipairs(text.bbfCustomPoints) do
        text:SetPoint(unpack(args, 1, args.n))
    end
    text.bbfStatusTextPlacing = placing
end

local held = {}
function BBF.HoldStatusTexts(frame)
    held[frame] = true
end

local function HookText(text, frame)
    if not text then return end
    if textOwner[text] then
        textOwner[text] = frame
        return
    end
    textOwner[text] = frame
    hooksecurefunc(text, "SetPoint", function(self, ...)
        if self.bbfStatusTextPlacing then return end
        if CalledFromCustomCode() then
            ClaimText(self, ...)
            return
        end
        if self.bbfCustomPoints then
            RestoreCustomPoints(self)
            return
        end
        local owner = textOwner[self]
        if owner and not held[owner] and BBF.StatusTextsActive(owner) then
            BBF.ApplyStatusTexts(owner)
        end
    end)
end

local function ArtToText(text, art)
    local artScale, textScale = art:GetEffectiveScale(), text:GetEffectiveScale()
    if not Unsecret(artScale, textScale) or textScale == 0 then return 1 end
    return artScale / textScale
end

local function PlaceText(text, art, point, x, y, scale)
    if not text or text.bbfCustomPoints then return end
    local k = ArtToText(text, art)
    x, y = x * k, y * k
    text.bbfStatusTextPlacing = true
    text:ClearAllPoints()
    SnapPoint(text, point, art, "TOPLEFT", x, y)
    text.bbfStatusTextPlacing = nil
    if point ~= "CENTER" then
        text:SetJustifyH(point)
    end
    if scale ~= 1 or text.bbfStatusTextScaled then
        text:SetTextScale(scale)
        text.bbfStatusTextScaled = scale ~= 1 or nil
    end
end

local EXTRA_TEXTS = { "DEAD", "UNCONSCIOUS" }
local function PlaceRow(row, y)
    local texts, art, v, u = row.texts, row.art, row.v, row.u
    for _, point in ipairs(POINTS) do
        local text, place = texts[point], BBF.StatusTextPoint(point)
        if text and BBF.IsCenteredValueText and BBF.IsCenteredValueText(text) then
            place = "CENTER"
        end
        PlaceText(text, art, place, RowX(v, place, u), y, u.scale)
    end
    for _, extra in ipairs(EXTRA_TEXTS) do
        PlaceText(texts[extra], art, "CENTER", RowX(v, "CENTER", u), y, u.scale)
    end
    row.placedY = y
end

local function ScreenY(art, y)
    local top, scale = art:GetTop(), art:GetEffectiveScale()
    if not Unsecret(top, scale) or scale == 0 then return end
    return (top + y) * scale, scale
end

local ROW_NAMES = { "health", "mana" }

local function AlignPlayerTarget()
    local p, t = state[PlayerFrame], state[TargetFrame]
    if not (p and p.rows and t and t.rows) then return end
    local active = BBF.StatusTextsActive(PlayerFrame) and BBF.StatusTextsActive(TargetFrame)
    local limit = ALIGN_PIXELS * PixelUtil.GetPixelToUIUnitFactor()
    for _, name in ipairs(ROW_NAMES) do
        local pr, tr = p.rows[name], t.rows[name]
        local y = tr.y
        if active and pr.u.y == tr.u.y then
            local py = ScreenY(pr.art, pr.y)
            local ty, scale = ScreenY(tr.art, tr.y)
            if py and ty and math.abs(py - ty) <= limit then
                y = tr.y + (py - ty) / scale
            end
        end
        if y ~= tr.placedY then PlaceRow(tr, y) end
    end
end

local function GroupIconContext(frame)
    if frame == PlayerFrame then return PlayerFrame.PlayerFrameContent.PlayerFrameContentContextual end
    if frame == TargetFrame or frame == FocusFrame then return frame.TargetFrameContent.TargetFrameContentContextual end
end

local function PlaceGroupIcon(frame, icon, setup, v, art, retail, nameY, onName)
    if not icon then return end
    if retail and nameY then
        local y = nameY + (onName and (frame.bbfNameBaseHeight or NAME_HEIGHT[setup.key]) / 2 or GROUP_ICON.y)
        local vertical = onName and "" or "BOTTOM"
        icon:ClearAllPoints()
        if frame == PlayerFrame then
            icon:SetPoint(vertical .. "LEFT", art, "TOPLEFT", v.left - GROUP_ICON.x, y)
        else
            icon:SetPoint(vertical .. "RIGHT", art, "TOPLEFT", v.right + GROUP_ICON.x, y)
        end
        icon.bbfGroupIconArea = true
    elseif icon.bbfGroupIconArea then
        icon.bbfGroupIconArea = nil
        local default = GROUP_ICON_DEFAULT[setup.key]
        icon:ClearAllPoints()
        icon:SetPoint(default[1], default[2], default[3])
    end
end

local function PlaceGroupIcons(frame, setup, v, art)
    local context = GroupIconContext(frame)
    if not context then return end
    local retail = BBF.isForever and RetailArt(setup.unit)
    local nameY
    if retail then
        local inside = setup.inside
        setup.inside = false
        local key = BBF.StatusTextKey(setup)
        setup.inside = inside
        nameY = Cached(setup.key, key).nameY
    end
    local onName = setup.mode == "xl" or (retail and BBF.RetailNoShadowOn() or false)
    PlaceGroupIcon(frame, context.LeaderIcon, setup, v, art, retail, nameY, onName)
    PlaceGroupIcon(frame, context.GuideIcon, setup, v, art, retail, nameY, onName)
end

local function LevelText(frame)
    if frame == PlayerFrame then return PlayerLevelText end
    if frame == TargetFrame or frame == FocusFrame then return frame.TargetFrameContent.TargetFrameContentMain.LevelText end
end

function BBF.LevelOnStatusTexts(frame)
    if CLIENT ~= "retail" or not LevelText(frame) or not BBF.StatusTextsActive(frame) then return false end
    local setup = SetupOf(frame)
    return setup.style == "retail" or (setup.style == "symmetric" and setup.mode ~= "none")
end


local nameLineShift = {}
local nameLineLevels = {}
local function NameLine(frame)
    local v, setup = BBF.NameAreaResolve(frame)
    if not v then return end
    local art = Art(frame, setup.key, setup.style)
    local y = v.nameY + (frame.bbfNameBaseHeight or NAME_HEIGHT[setup.key]) / 2
    if frame == TargetFrame then
        local shift = 0
        local _, _, playerArt, playerY = NameLine(PlayerFrame)
        if playerArt then
            local py = ScreenY(playerArt, playerY)
            local ty, scale = ScreenY(art, y)
            if py and ty and math.abs(py - ty) <= ALIGN_PIXELS * PixelUtil.GetPixelToUIUnitFactor() then
                shift = (py - ty) / scale
            end
        end
        nameLineShift[frame] = shift
        y = y + shift
    end
    return v, setup, art, y
end

local function PlaceLevel(frame, v, art)
    local level = LevelText(frame)
    if not level then return end
    if not art or v.nameY == nil or not BBF.LevelOnStatusTexts(frame) then
        local default = level.bbfLevelDefault
        if level.bbfLevelArea and default then
            level.bbfLevelArea = nil
            level.bbfLevelAreaPlacing = true
            level:ClearAllPoints()
            level:SetPoint(default[1], default[2], default[3], default[4], default[5])
            level.bbfLevelAreaPlacing = nil
        end
        return
    end
    if not level.bbfLevelDefault and level:GetNumPoints() > 0 then
        local point, relativeTo, relativePoint, x, y = level:GetPoint(1)
        if not issecretvalue(x) and not issecretvalue(y) then
            level.bbfLevelDefault = { point, relativeTo, relativePoint, x - (level.bbfLevelDX or 0), y - (level.bbfShiftY or 0) - (level.bbfLevelDY or 0) }
        end
    end
    level.bbfLevelArea = true
    level.bbfShiftY = nil
    if not level.bbfLevelAreaHooked then
        level.bbfLevelAreaHooked = true
        hooksecurefunc(level, "SetPoint", function(self)
            if self.bbfLevelAreaPlacing or self.bbfLevelMoving or not self.bbfLevelArea then return end
            local current, _, setup = Resolve(frame)
            PlaceLevel(frame, current, (Art(frame, setup.key, setup.style)))
        end)
    end
    level.bbfLevelAreaPlacing = true
    level:ClearAllPoints()
    local _, setup, _, y = NameLine(frame)
    local inside = setup.inside
    if frame == PlayerFrame then
        SnapPoint(level, "RIGHT", art, "TOPLEFT", v.right - LEVEL_EDGE.player - (inside and LEVEL_EDGE_INSIDE.player or 0), y)
    else
        SnapPoint(level, "LEFT", art, "TOPLEFT", v.left + LEVEL_EDGE.target + (inside and LEVEL_EDGE_INSIDE.target or 0), y)
    end
    level.bbfLevelAreaPlacing = nil
end

local function FollowPlayerNameLine()
    local box = nameBoxes[TargetFrame]
    if not box or not box:IsShown() then return end
    local v, setup, art = NameLine(TargetFrame)
    if not v or nameLineShift[TargetFrame] == box.bbfNameLineShift then return end
    BBF.ApplyNameArea(TargetFrame)
    PlaceLevel(TargetFrame, v, art)
    local placed = nameLineLevels[TargetFrame]
    if placed then BBF.PlaceNameLineLevel(TargetFrame, placed[1], placed[2], placed[3]) end
end

local function HookTexts(texts, frame)
    for _, text in pairs(texts) do HookText(text, frame) end
end

local function FillRow(row, texts, art, v, u, y)
    row.texts, row.art, row.v, row.u, row.y = texts, art, v, u, y
    return row
end

local function ApplyStatusTexts(frame)
    local healthTexts, manaTexts = Texts(frame)
    HookTexts(healthTexts, frame)
    HookTexts(manaTexts, frame)
    if not BBF.StatusTextsActive(frame) then return false end
    local v, _, setup = Resolve(frame)
    local healthArt, manaArt = Art(frame, setup.key, setup.style)
    if not healthArt or v.health == nil then return false end
    local s = State(frame)
    local manaBar = ManaBar(frame)
    if manaBar then
        WatchMana(manaBar, frame)
        s.manaHidden = ManaHidden(manaBar)
    end
    local minusChanged = not s.minus ~= not setup.minus
    s.minus = setup.minus
    local u = BBF.StatusTextUser(setup.key)
    local manaU = BBF.StatusTextUser(setup.key, true)
    local manaRow = not setup.manaHidden and v.mana ~= nil
    local rows = s.rows
    if not rows then
        rows = { health = {}, mana = {}, manaOnly = {}, alt = {}, altV = {} }
        s.rows = rows
    end
    FillRow(rows.health, healthTexts, healthArt, v, u, v.health + u.y)
    FillRow(rows.mana, manaTexts, manaRow and manaArt or healthArt, manaRow and v.manaV or v, manaU, (manaRow and v.mana or v.health) + manaU.y)
    PlaceRow(rows.health, rows.health.y)
    PlaceRow(rows.mana, rows.mana.y)
    local manaOnlyTexts = ManaOnlyTexts(frame)
    PlaceRow(FillRow(rows.manaOnly, manaOnlyTexts, rows.mana.art, rows.mana.v, manaU, rows.mana.y), rows.mana.y)
    if v.alt ~= nil then
        local altV = rows.altV
        altV.left, altV.right, altV.center = v.altLeft or v.left, v.altRight or v.right, v.altCenter or v.center
        for _, texts in ipairs(AltTexts(frame)) do
            HookTexts(texts, frame)
            PlaceRow(FillRow(rows.alt, texts, manaArt, altV, USER_DEFAULT), v.alt)
        end
    end
    if frame == PlayerFrame or frame == TargetFrame then AlignPlayerTarget() end
    for _, point in ipairs(POINTS) do
        local text = manaTexts[point]
        if text then
            BBF.SetStatusTextHidden(text, "textArea", s.manaHidden and text:GetParent() ~= manaBar or false)
        end
        BBF.SetStatusTextHidden(manaOnlyTexts[point], "textArea", s.manaHidden)
    end
    PlaceGroupIcons(frame, setup, v, healthArt)
    PlaceLevel(frame, v, healthArt)
    if minusChanged then
        BBF.ApplyNameArea(frame)
    end
    if frame == PlayerFrame then FollowPlayerNameLine() end
    return true
end

local applyingText = {}
function BBF.ApplyStatusTexts(frame)
    if not frame then return false end
    held[frame] = nil
    if applyingText[frame] then return state[frame] ~= nil end
    applyingText[frame] = true
    local result = ApplyStatusTexts(frame)
    applyingText[frame] = nil
    return result
end

function BBF.NameAreaResolve(frame)
    if not BBF.StatusTextsActive(frame) then return end
    local v, _, setup = Resolve(frame)
    if v.nameY == nil or not Art(frame, setup.key, setup.style) then return end
    return v, setup
end

function BBF.StatusTextNameEdge(frame)
    local v, setup = BBF.NameAreaResolve(frame)
    if not v then return end
    return (Art(frame, setup.key, setup.style)), v.nameLeft or v.left, v.nameRight or v.right, v.nameY
end

function BBF.PlaceNameLineLevel(frame, level, point, x)
    local v, _, art, y = NameLine(frame)
    if not v then return end
    SnapPoint(level, point, art, "TOPLEFT", x, y)
    local placed = nameLineLevels[frame]
    if placed then
        placed[1], placed[2], placed[3] = level, point, x
    else
        nameLineLevels[frame] = { level, point, x }
    end
    return true
end

local boxPlaced = {}

function BBF.NameAreaBox(frame)
    local placed = boxPlaced[frame]
    if placed then return placed end
    local v, setup, art, y = NameLine(frame)
    local box = nameBoxes[frame]
    if not v then
        if box then box:Hide() end
        return
    end
    if not box then
        box = CreateFrame("Frame", nil, frame)
        nameBoxes[frame] = box
        frame.bbfNameBox = box
    end
    box:ClearAllPoints()
    local room = frame ~= PlayerFrame and BBF.LevelOnStatusTexts(frame) and LEVEL_ROOM or 0
    local left, right = (v.nameLeft or v.left) + room, v.nameRight or v.right
    box.bbfCenterNudge, box.bbfLevelRoom = v.center or 0, room
    SnapPoint(box, "LEFT", art, "TOPLEFT", left, y)
    SnapPoint(box, "RIGHT", art, "TOPLEFT", right, y)
    box.bbfNameLineShift = nameLineShift[frame]
    box.bbfHeight = frame.bbfNameBaseHeight or NAME_HEIGHT[setup.key]
    box:SetHeight(box.bbfHeight)
    box:Show()
    return box
end

local function NameLayoutKey(frame)
    if frame == PlayerFrame then return "player" end
    if frame == TargetFrame then return "target" end
    if frame == FocusFrame then return "focus" end
    if frame == PetFrame then return "pet" end
    local unit = TotUnit(frame)
    return unit and (unit .. "ToT")
end


local partyAlign = { Left = "LEFT", Center = "CENTER", Right = "RIGHT" }

function BBF.NameCenterNudge(box, fontString, justify)
    if justify ~= "CENTER" or not box.bbfCenterNudge then return 0, 0 end
    local boxScale, textScale = box:GetEffectiveScale(), fontString:GetEffectiveScale()
    local k = 1
    if not issecretvalue(boxScale) and not issecretvalue(textScale) and textScale ~= 0 then k = boxScale / textScale end
    local nudge = (box.bbfCenterNudge + NAME_CENTER_SHIFT) * k
    return nudge, nudge - box.bbfLevelRoom * k
end

local function PlacePartyName(name, box)
    local drag = name.bbfDragBox
    if drag then
        local inset = drag.inset * drag:GetEffectiveScale() / name:GetEffectiveScale()
        local moveScale = name.bbfMoveScale or 1
        local extraX, extraY = (drag.extraX or 0) / moveScale, (drag.extraY or 0) / moveScale
        name:ClearAllPoints()
        name:SetPoint("TOPLEFT", drag, "TOPLEFT", inset + extraX, -inset + extraY)
        name:SetPoint("BOTTOMRIGHT", drag, "BOTTOMRIGHT", -inset + extraX, inset + extraY)
        return
    end
    local db = BetterBlizzFramesDB
    local moved = db and db.moveNames
    local dx = moved and tonumber(db.moveNamePartyX) or 0
    local dy = moved and tonumber(db.moveNamePartyY) or 0
    local dw = moved and tonumber(db.moveNamePartyWidth) or 0
    local justify = (db and db.centerNames and "CENTER") or (moved and partyAlign[db.moveNamePartyAlign]) or name:GetJustifyH()
    local left = justify == "RIGHT" and dw or justify == "CENTER" and dw / 2 or 0
    local scale = BBF.GetNameMoveScale and BBF.GetNameMoveScale("moveNameParty") or 1
    local multiLine = moved and db.moveNamePartyMultiLine and true or false
    local edge = moved and db.moveNamePartyGrowDown and "TOP" or "BOTTOM"
    local boxHeight = box.bbfHeight
    if multiLine then
        local _, fontHeight = name:GetFont()
        if boxHeight and fontHeight then
            local nudge = (boxHeight - fontHeight) / 2
            dy = dy + (edge == "BOTTOM" and nudge or -nudge)
        end
    end
    local x1, y1, x2, y2 = dx - left, dy, dx + dw - left, dy
    local nudgeLeft, nudgeRight = BBF.NameCenterNudge(box, name, justify)
    x1, x2 = x1 + nudgeLeft, x2 + nudgeRight
    if BBF.SetNameMoveScale then
        BBF.SetNameMoveScale(name, scale)
    end
    if scale ~= 1 then
        local boxWidth = box:GetWidth()
        if issecretvalue(boxWidth) then boxWidth = nil end
        x1, y1, x2, y2 = BBF.ScaleNameBox(justify, boxWidth and boxWidth + dw, not multiLine and boxHeight, scale, x1, y1, x2, y2)
    end
    name:ClearAllPoints()
    name:SetWordWrap(multiLine)
    if name.SetMaxLines then
        name:SetMaxLines(multiLine and 3 or 0)
    end
    name.bbfMultiLine = multiLine or nil
    if multiLine then
        name:SetPoint(edge .. "LEFT", box, edge .. "LEFT", x1, y1)
        name:SetPoint(edge .. "RIGHT", box, edge .. "RIGHT", x2, y2)
        name:SetHeight(0)
    else
        name:SetPoint("TOPLEFT", box, "TOPLEFT", x1, y1)
        name:SetPoint("BOTTOMRIGHT", box, "BOTTOMRIGHT", x2, y2)
    end
    if name:GetJustifyH() ~= justify then
        name:SetJustifyH(justify)
        local text = name:GetText()
        name:SetText("")
        name:SetText(text)
    end
end

local function OnNameMoved(self)
    if self.bbfNameBoxPlacing then return end
    local owner = nameOwner[self]
    if owner and BBF.NameAreaResolve(owner) then
        BBF.ApplyNameArea(owner)
    end
end

local function WatchName(name, frame)
    if not name then return end
    nameOwner[name] = frame
    name.bbfNameAreaOwner = frame
    if not name.bbfNameBoxHooked then
        name.bbfNameBoxHooked = true
        hooksecurefunc(name, "SetPoint", OnNameMoved)
    end
end

local function PlacePartyNameGuarded(name, box)
    if not name then return end
    name.bbfNameBoxPlacing = true
    PlacePartyName(name, box)
    name.bbfNameBoxPlacing = nil
end

local function ApplyNameArea(frame)
    local box = BBF.NameAreaBox(frame)
    if not box then return false end
    local party = frame.PartyMemberOverlay
    if party then WatchName(frame.Name, frame) end
    WatchName(frame.bbfName, frame)
    if party then
        PlacePartyNameGuarded(frame.Name, box)
        PlacePartyNameGuarded(frame.bbfName, box)
    elseif frame.bbfName and BBF.ApplyNameLayout then
        local name = frame.bbfName
        name.bbfNameBoxPlacing = true
        boxPlaced[frame] = box
        BBF.ApplyNameLayout(NameLayoutKey(frame))
        boxPlaced[frame] = nil
        name.bbfNameBoxPlacing = nil
    end
    return true
end

local NAME_THREAT_GAP = 2
local NO_PORTRAIT_THREAT_Y = 12

local function ThreatAboveName(frame)
    if not frame.bbfName or not BBF.StatusTextsActive(frame) then return end
    local setup = SetupOf(frame)
    if setup.inside then return end
    if setup.style == "classic" and setup.mode ~= "none" then return "name" end
    if (setup.style == "noPortrait" or setup.style == "pixel") and nameBoxes[frame] then return "box" end
end

local function UpdateNameThreat(frame)
    local threat = frame.TargetFrameContent.TargetFrameContentContextual.NumericalThreat
    local mode = ThreatAboveName(frame)
    if mode == "box" then
        BBF.PinIconPoint(threat, "target", "Threat", "BOTTOM", nameBoxes[frame], "BOTTOM", 0, NO_PORTRAIT_THREAT_Y)
    elseif mode == "name" then
        BBF.PinIconPoint(threat, "target", "Threat", "BOTTOM", frame.bbfName, "TOP", 0, NAME_THREAT_GAP)
    else
        BBF.PinIconPoint(threat, "target", "Threat")
    end
end

local applyingName = {}
function BBF.ApplyNameArea(frame)
    if not frame then return false end
    if applyingName[frame] then return nameBoxes[frame] ~= nil end
    applyingName[frame] = true
    local result = ApplyNameArea(frame)
    applyingName[frame] = nil
    if frame == TargetFrame or frame == FocusFrame then
        UpdateNameThreat(frame)
    end
    return result
end

local function StatusTextFrames()
    local frames = { PlayerFrame, TargetFrame, FocusFrame, PetFrame, TargetFrame and TargetFrame.totFrame, FocusFrame and FocusFrame.totFrame }
    if PartyFrame then
        for i = 1, 4 do
            frames[#frames + 1] = PartyFrame["MemberFrame" .. i]
        end
    end
    return frames
end

function BBF.FinishCustomCodeTexts()
    watchCustomCode = customCodeCanRunLater
end

function BBF.WatchCustomCodeTexts(code)
    if not code:find("SetPoint", 1, true) then return end
    watchCustomCode = true
    customCodeCanRunLater = code:find("function", 1, true) ~= nil
    for _, frame in pairs(StatusTextFrames()) do
        if frame then
            for _, texts in ipairs({ Texts(frame) }) do
                for _, text in pairs(texts) do
                    HookText(text, frame)
                end
            end
        end
    end
end

function BBF.RefreshStatusTexts()
    for _, frame in pairs(StatusTextFrames()) do
        if frame then
            BBF.ApplyStatusTexts(frame)
            BBF.ApplyNameArea(frame)
        end
    end
    if BBF.PlaceTotStatusTexts then
        BBF.PlaceTotStatusTexts(true)
    end
    if BBF.ApplyNameLayouts then
        BBF.ApplyNameLayouts()
    end
    if BBF.UpdatePartyRoleIcons then
        BBF.UpdatePartyRoleIcons()
    end
end
