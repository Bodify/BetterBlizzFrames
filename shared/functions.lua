local L = BBF.L

BBF.popupBuilders = {}

local capSecrets = Enum.SecretCapability ~= nil
local colorKinds = {
    { "GetStatusBarColor", { "SetStatusBarColor" } },
    { "GetTextColor", { "SetTextColor", "SetVertexColor" } },
    { "GetVertexColor", { "SetVertexColor" } },
}

local function ColorKind(region)
    for _, kind in ipairs(colorKinds) do
        if region[kind[1]] then return kind end
    end
end

local function UsableColor(color)
    for i = 1, 4 do
        if issecretvalue(color[i]) and not hasallsecretcaps(color[i], Enum.SecretCapability.Color) then
            return false
        end
    end
    return true
end

local function RememberColor(region, r, g, b, a)
    local color = region.bbfSetColor or {}
    color[1], color[2], color[3], color[4] = r, g, b, a
    region.bbfSetColor = color
end

function BBF.ReadColor(region, orWhite)
    local kind = ColorKind(region)
    local r, g, b, a = region[kind[1]](region)
    if not capSecrets then return r, g, b, a end
    if not region.bbfColorHooked then
        region.bbfColorHooked = true
        for _, method in ipairs(kind[2]) do
            hooksecurefunc(region, method, RememberColor)
        end
    end
    if not issecretvalue(r) then return r, g, b, a end
    local color = region.bbfSetColor
    if color and UsableColor(color) then
        return color[1], color[2], color[3], color[4]
    end
    if orWhite then return 1, 1, 1, 1 end
end

function BBF.SetSecretClassIcon(texture, unit, class)
    if not (capSecrets and issecretvalue(class)) then return end
    texture:SetTexture("Interface\\AddOns\\BetterBlizzFrames\\media\\blizzTex\\classIconSheet.png")
    texture:SetSpriteSheetCell(select(2, UnitClassBase(unit)), 4, 4)
    return true
end

function BBF.AlphaFromBoolean(region, value, alphaIfTrue, alphaIfFalse)
    alphaIfTrue, alphaIfFalse = alphaIfTrue or 1, alphaIfFalse or 0
    if capSecrets and issecretvalue(value) and not hasallsecretcaps(value, Enum.SecretCapability.Toggle) then
        region:SetAlpha(alphaIfFalse)
        return
    end
    region:SetAlphaFromBoolean(value, alphaIfTrue, alphaIfFalse)
end

local atlasInfo = {}
function BBF.AtlasInfo(atlas)
    if not atlas then return end
    local info = atlasInfo[atlas]
    if info == nil then
        info = C_Texture.GetAtlasInfo(atlas) or false
        atlasInfo[atlas] = info
    end
    return info or nil
end

function BBF.KnownSpellRank(spellID, isPet)
    local spellBank = isPet and Enum.SpellBookSpellBank.Pet or Enum.SpellBookSpellBank.Player
    if C_SpellBook.IsSpellInSpellBook(spellID, spellBank, true) then return spellID end
    local name = C_Spell.GetSpellName(spellID)
    if not name then return end
    local slot, bank = C_SpellBook.FindSpellBookSlotForSpell(name)
    if slot then return C_SpellBook.GetSpellBookItemInfo(slot, bank).spellID end
end

BBF.BBG.SetPopupBranding({ title = "|A:gmchat-icon-blizz:16:16|a Better|cff00c0ffBlizz|rFrames" })

function BBF.ShowPopup(name, data)
	local config = BBF.popupBuilders[name](data)
	config.key = name
	config.data = data
	return BBF.BBG.ShowPopup(config)
end

BBF.SECOND_RESOURCE_IGNORE = {
    DRUID = "hideSecondResourceNoDruid",
    PRIEST = "hideSecondResourceNoPriest",
    SHAMAN = "hideSecondResourceNoShaman",
    MONK = "hideSecondResourceNoMonk",
    EVOKER = "hideSecondResourceNoEvoker",
    DEMONHUNTER = "hideSecondResourceNoDemonHunter",
}

function BBF.HidePlayerSecondResource()
    local db = BetterBlizzFramesDB
    if not db.hideUnitFramePlayerSecondResource then return false end
    local key = BBF.SECOND_RESOURCE_IGNORE[UnitClassBase("player")]
    return not (key and db[key])
end

function BBF.BBCCHandlesLoC()
	return C_AddOns.IsAddOnLoaded("BetterBlizzCC")
end

function BBF.RefreshLossOfControl()
	if BBF.BBCCHandlesLoC() then return end
	if BBF.LoC.Supported() then
		BBF.LoC.Refresh()
	elseif BBF.UpdateLoCFrame then
		BBF.UpdateLoCFrame()
	end
end

function BBF.LoCSettingsOpen()
	local popup = BBF.LossOfControlWindow
	return (popup and popup:IsVisible()) or (BetterBlizzFrames and BetterBlizzFrames:IsVisible()) or false
end

function BBF.ToggleLossOfControlTestMode()
	if BBF.BBCCHandlesLoC() then return end
	if BBF.LoC.Supported() then
		BBF.LoC.Test()
	elseif BBFLossOfControlFrame then
		BBF.LoC.TestOwn(BBFLossOfControlFrame, BBF.L["Label_Stunned"])
	end
end

local function UpdatePopupText()
	local db = BetterBlizzFramesDB
	local lines = {}
	if BBF.isMainline then
		lines[#lines + 1] = L["Popup_Update_Forever_Tweaks"]
		lines[#lines + 1] = L["Big_Healthbars"]
		if BBF.isForever then
			lines[#lines + 1] = L["Retail_Textures"]
		end
	end
	lines[#lines + 1] = L["Popup_Update_Move_Names"]:format(L["Move_Names"])
	lines[#lines + 1] = L["Loss_Of_Control_Tweaks"]
	for i, line in ipairs(lines) do
		lines[i] = "- |cffffd100" .. line .. "|r"
	end
	local text = "Better|cff00c0ffBlizz|rFrames " .. (BBF.VersionNumber or "") .. "\n\n" .. (BBF.isMainline and L["Popup_Update_Highlights"] or L["Popup_Update_Highlights_Classic"]) .. "\n" .. table.concat(lines, "\n")
	if BBF.locTweaksMigrated and not BBF.BBCCHandlesLoC() then
		text = text .. "\n\n" .. L["Popup_LoC_Tweaks_On"]:format(L["Loss_Of_Control_Tweaks"])
	end
	if BBF.isMainline and (db.noPortraitModes or db.noPortraitPixelBorder) and not db.classicFrames then
		text = text .. "\n\n" .. L["Popup_Update_Pixel_Border"]:format(L["Pixel_Border"], L["No_Portrait"])
	end
	return text .. "\n\n" .. L["Popup_Update_Changelog"]
end

BBF.popupBuilders["BBF_UPDATE_220"] = function()
	return {
		text = UpdatePopupText(),
		buttons = {
			{ text = OKAY },
		},
	}
end

function BBF.Update226Text()
	local db = BetterBlizzFramesDB
	local lines = {}
	if BBF.isForever and BBF.HasNoPortrait("target") then
		lines[#lines + 1] = L["Popup_NoPortrait_Combo_Row"]
	end
	if BBF.isMainline and db.noPortraitModes and db.noPortraitPixelBorder and not db.hideCombatGlow then
		lines[#lines + 1] = L["Popup_NoPortrait_Pixel_Glow"]:format(L["No_Portrait"], L["Pixel_Border"], L["Hide_Combat_Glow"], L["Hide_Options"], L["All_Frames"])
	end
	if BBF.isMainline and db.playerAuraDurationOnIcon then
		lines[#lines + 1] = L["Popup_Duration_Text_Tweaks"]:format(L["Aura_Duration_On_Icon"])
	end
	if BBF.racialIndicatorMoved then
		lines[#lines + 1] = L["Popup_Racial_Indicator_Look"]:format(L["Racial_Indicator"], L["Module_Name_Advanced"])
	end
	if #lines == 0 then return nil end
	return BBF.Update226Body(lines)
end

function BBF.Update226Body(lines)
	local version = (BBF.VersionNumber or ""):gsub("^v", "")
	local dash = "|cff00c0ff-|r "
	return L["Popup_Updated_To"]:format("Better|cff00c0ffBlizz|rFrames", "|cffffffff" .. version .. "|r")
		.. "\n\n" .. L["Popup_Update_226_Intro"] .. "\n\n" .. dash .. table.concat(lines, "\n\n" .. dash)
end

BBF.popupBuilders["BBF_UPDATE_226"] = function()
	return {
		text = BBF.Update226Text(),
		textJustify = "LEFT",
		width = 520,
		buttons = {
			{ text = OKAY },
		},
	}
end

function BBF.AddMasterNotice(window, checkbox, point, x, y, coveredText)
	local notice = CreateFrame("Frame", nil, window)
	notice:SetPoint(point, window, point, x, y)
	local icon = notice:CreateTexture(nil, "ARTWORK")
	icon:SetAtlas("services-icon-warning")
	icon:SetSize(18, 18)
	icon:SetPoint("LEFT")
	local text = notice:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	text:SetPoint("LEFT", icon, "RIGHT", 5, 0)
	text:SetText(L["Setting_Is_Off"])
	text:SetTextColor(1, 0.25, 0.25)
	local button = CreateFrame("Button", nil, notice, "UIPanelButtonTemplate")
	button:SetText(L["Turn_On"])
	button:SetSize(math.max(80, button:GetTextWidth() + 24), 22)
	button:SetPoint("LEFT", text, "RIGHT", 10, 0)
	button:SetScript("OnClick", function()
		checkbox:Click()
	end)
	notice:SetSize(33 + text:GetStringWidth() + button:GetWidth(), 24)

	local shade = CreateFrame("Frame", nil, window)
	shade:SetPoint("TOPLEFT", window, "TOPLEFT", 7, -62)
	shade:SetPoint("BOTTOMRIGHT", window, "BOTTOMRIGHT", -3, 3)
	shade:SetFrameLevel(window:GetFrameLevel() + 5)
	local shadeTexture = shade:CreateTexture(nil, "OVERLAY")
	shadeTexture:SetAllPoints()
	shadeTexture:SetColorTexture(0, 0, 0, 0.55)

	local function Refresh()
		local off = not checkbox:GetChecked()
		notice:SetShown(off)
		shade:SetShown(off)
		if coveredText then
			coveredText:SetShown(not off)
		end
	end
	window:HookScript("OnShow", Refresh)
	checkbox:HookScript("OnClick", Refresh)
	Refresh()
end

BBF.popupBuilders["BBF_DISCORD"] = function()
	return {
		text = BBF.L["Discord_Text"],
		editBox = { text = BBF.DISCORD_LINK },
	}
end

BBF.popupBuilders["BBF_CLASSIC_ORIGINAL_TEXTURES"] = function()
	return {
		text = L["Popup_Classic_Original_Textures"]:format(L["Classic_Frames_Ingame_Textures"]),
		buttons = {
			{ text = OKAY },
		},
	}
end

BBF.popupBuilders["BBF_CHANGE_ALL_TEXTURES"] = function(onAccept)
	return {
		text = L["Popup_Change_All_Textures"],
		buttons = {
			{ text = L["Yes"], onClick = onAccept },
			{ text = L["No"] },
		},
	}
end

BBF.popupBuilders["BBF_SYSTEM_MESSAGES_SPAM"] = function()
	return {
		text = L["Popup_System_Messages_Spam"]:format(L["System_Messages"]),
		buttons = {
			{
				text = YES,
				onClick = function()
					BetterBlizzFramesDB.filterSystemMessages = false
					ReloadUI()
				end,
			},
			{ text = NO },
		},
	}
end

BBF.popupBuilders["BBF_ABSORB_INDICATOR_FIXED"] = function()
	return {
		text = L["Popup_Absorb_Indicator_Fixed"]:format(L["Absorb_Indicator"]),
		buttons = {
			{
				text = L["Turn_On"],
				onClick = function()
					BetterBlizzFramesDB.absorbIndicator = true
					BBF.AbsorbCaller()
				end,
			},
			{ text = L["Turn_Off"] },
		},
	}
end

BBF.popupBuilders["BB_PRD_AURAS_CLASH"] = function()
	return {
		text = BBF.L["Popup_PRD_Auras_Clash"],
		buttons = {
			{ text = "BetterBlizzFrames", onClick = function() BBF.SetPrdAuraOwner("BBF") end },
			{ text = "BetterBlizzPlates", onClick = function() BBF.SetPrdAuraOwner("BBP") end },
		},
	}
end

function BBF.DarkModeUnitFramesOn()
	local db = BetterBlizzFramesDB
	return db.darkModeUi and db.darkModeUnitFrames and true or false
end

function BBF.ClassicStyleAddon()
	if C_AddOns.IsAddOnLoaded("ClassicFrames") or C_AddOns.IsAddOnLoaded("EasyFrames") then return true end
	if ForeverClassicUIDB then return ForeverClassicUIDB.unitFrames ~= false end
	return false
end

local classicFramesHeld

function BBF.HoldClassicFramesSetting()
	local db = BetterBlizzFramesDB
	if db.classicFrames and BBF.ClassicStyleAddon() then
		classicFramesHeld = true
		db.classicFrames = false
	end
end

local classicUIState = CreateFrame("Frame")
classicUIState:RegisterEvent("PLAYER_LOGOUT")
classicUIState:SetScript("OnEvent", function()
	if classicFramesHeld then
		BetterBlizzFramesDB.classicFrames = true
	end
	BetterBlizzFramesDB.classicUIFramesOff = nil
	BetterBlizzFramesDB.classicUIUnitFramesOff = nil
end)

function BBF.ClassicStyleAddonNote(styleWide)
	if C_AddOns.IsAddOnLoaded("ClassicFrames") then
		return styleWide and L["Tooltip_Classic_Style_Incompatible"] or L["Tooltip_Classic_Frames_Addon_Incompatible"]
	end
	if C_AddOns.IsAddOnLoaded("EasyFrames") then return L["Tooltip_EasyFrames_Incompatible"] end
	return L["Tooltip_ClassicUI_Forever_Incompatible"]
end

function BBF.PlayerLevelHideFlags()
	local db = BetterBlizzFramesDB
	if db.hideLevelText then
		return true, db.hideLevelTextAlways and true or false
	end
	local hide = db.hidePlayerLevelText and true or false
	return hide, hide
end

function BBF.PlayerLevelHidden(maxLevel)
	local hide, always = BBF.PlayerLevelHideFlags()
	return always or (hide and UnitLevel("player") == (maxLevel or GetMaxLevelForPlayerExpansion()))
end

local function BlankLevelText(text, unit, blank)
	if not text or (text.bbfLevelBlank or false) == blank then return end
	text.bbfLevelBlank = blank
	if not text.bbfLevelBlankHooked then
		text.bbfLevelBlankHooked = true
		hooksecurefunc(text, "SetText", function(self)
			if not self.bbfLevelBlank or self.bbfLevelBlanking then return end
			self.bbfLevelBlanking = true
			self:SetText("")
			self.bbfLevelBlanking = nil
		end)
	end
	if blank then
		text:SetText("")
	elseif unit and UnitExists(unit) then
		local level = UnitEffectiveLevel(unit)
		if issecretvalue(level) or level > 0 then
			text:SetText(level)
		end
	end
end

function BBF.UpdateAlwaysHiddenLevelText()
	local db = BetterBlizzFramesDB
	local blank = db.hideLevelText and db.hideLevelTextAlways and true or false
	BlankLevelText(PlayerLevelText, PlayerFrame.unit, blank)
	BlankLevelText(TargetFrame.TargetFrameContent.TargetFrameContentMain.LevelText, "target", blank)
	BlankLevelText(FocusFrame.TargetFrameContent.TargetFrameContentMain.LevelText, "focus", blank)
end

function BBF.UpdateAuraCollapseButton()
	local hide = BetterBlizzFramesDB.hideAuraCollapseButton and true or false
	local button = BuffFrame and BuffFrame.CollapseAndExpandButton
	if button then
		button:SetAlpha(hide and 0 or 1)
		button:EnableMouse(not hide)
	end
	if BBF.buffCollapseButton and BBF.RefreshAllAuraFrames then
		BBF.RefreshAllAuraFrames()
	end
end

function BBF.LegacyComboPointShown(index, count, maxPoints, showAlways, extraComboPoints)
	if BetterBlizzFramesDB.legacyComboActiveOnly then
		return count ~= nil and index <= count
	end
	if showAlways then return true end
	if not count or count <= 0 then return false end
	extraComboPoints = extraComboPoints or ((maxPoints == 6 or maxPoints == 9) and 7 or 6)
	if index >= extraComboPoints then
		return count >= index
	end
	return true
end

-- Taint/combat lockdown concerns, use own to avoid Show call especially
local FrameFadeManager = CreateFrame("Frame");
local fadeFrames = {};

function BBF.UIFrameFadeContains(frame)
	for i, fadeFrame in ipairs(fadeFrames) do
		if fadeFrame == frame then
			return true;
		end
	end
	return false;
end

function BBF.UIFrameFade_OnUpdate(self, elapsed)
	local index = 1;

	while fadeFrames[index] do
		local frame = fadeFrames[index];
		local fadeInfo = frame and frame.BBF_fadeInfo;

		if not frame or not fadeInfo then
			if frame then
				frame.BBF_fadeInfo = nil;
			end
			tDeleteItem(fadeFrames, frame);
		else
			fadeInfo.fadeTimer = (fadeInfo.fadeTimer or 0) + elapsed;

			if fadeInfo.fadeTimer < fadeInfo.timeToFade then
				if fadeInfo.mode == "IN" then
					frame:SetAlpha((fadeInfo.fadeTimer / fadeInfo.timeToFade) * (fadeInfo.endAlpha - fadeInfo.startAlpha) + fadeInfo.startAlpha);
				else -- "OUT"
					frame:SetAlpha(((fadeInfo.timeToFade - fadeInfo.fadeTimer) / fadeInfo.timeToFade) * (fadeInfo.startAlpha - fadeInfo.endAlpha) + fadeInfo.endAlpha);
				end
			else
				frame:SetAlpha(fadeInfo.endAlpha);

				if fadeInfo.fadeHoldTime and fadeInfo.fadeHoldTime > 0 then
					fadeInfo.fadeHoldTime = fadeInfo.fadeHoldTime - elapsed;
				else
					tDeleteItem(fadeFrames, frame);
					frame.BBF_fadeInfo = nil;

					local finishedFunc = fadeInfo.finishedFunc;
					if finishedFunc then
						fadeInfo.finishedFunc = nil;
						finishedFunc(fadeInfo.finishedArg1, fadeInfo.finishedArg2, fadeInfo.finishedArg3, fadeInfo.finishedArg4);
					end
				end
			end

			index = index + 1;
		end
	end

	if #fadeFrames == 0 then
		self:SetScript("OnUpdate", nil);
	end
end

function BBF.UIFrameFade(frame, fadeInfo)
	if not frame then
		return;
	end

	fadeInfo = fadeInfo or {};

	if not fadeInfo.mode then
		fadeInfo.mode = "IN";
	end

	if fadeInfo.mode == "IN" then
		if fadeInfo.startAlpha == nil then fadeInfo.startAlpha = 0 end
		if fadeInfo.endAlpha == nil then fadeInfo.endAlpha = 1 end
	elseif fadeInfo.mode == "OUT" then
		if fadeInfo.startAlpha == nil then fadeInfo.startAlpha = 1 end
		if fadeInfo.endAlpha == nil then fadeInfo.endAlpha = 0 end
	end

	frame.BBF_fadeInfo = fadeInfo;

	frame:SetAlpha(fadeInfo.startAlpha);
	--frame:Show();

	if not BBF.UIFrameFadeContains(frame) then
		tinsert(fadeFrames, frame);
	end

	FrameFadeManager:SetScript("OnUpdate", BBF.UIFrameFade_OnUpdate);
end

function BBF.UIFrameFadeIn(frame, timeToFade, startAlpha, endAlpha)
	BBF.UIFrameFade(frame, {
		mode = "IN",
		timeToFade = timeToFade,
		startAlpha = startAlpha,
		endAlpha = endAlpha,
	});
end

function BBF.UIFrameFadeOut(frame, timeToFade, startAlpha, endAlpha)
	BBF.UIFrameFade(frame, {
		mode = "OUT",
		timeToFade = timeToFade,
		startAlpha = startAlpha,
		endAlpha = endAlpha,
	});
end

function BBF.UIFrameFadeRemoveFrame(frame)
	tDeleteItem(fadeFrames, frame);
	if frame then
		frame.BBF_fadeInfo = nil;
	end
end

function BBF.UIFrameIsFading(frame)
	return frame and BBF.UIFrameFadeContains(frame) or false;
end

function BBF.CancelAllFades(frame)
	if not frame then return end
	BBF.UIFrameFadeRemoveFrame(frame)
	UIFrameFadeRemoveFrame(frame)
end

local function GetDefaultPartyFrame(i)
	local EM = EditModeManagerFrame
	if EM and EM.UseRaidStylePartyFrames and EM:UseRaidStylePartyFrames() then
		return _G["CompactPartyFrameMember" .. i] or _G["CompactRaidFrame" .. i]
	else
		if C_CVar.GetCVarBool("useCompactPartyFrames") then
			return _G["CompactPartyFrameMember" .. i] or _G["CompactRaidFrame" .. i]
		else
			local defaultPartyFrame = true
			return _G["PartyMemberFrame" .. i] or (_G["PartyFrame"] and _G["PartyFrame"]["MemberFrame" .. i]), defaultPartyFrame
		end
	end
end

function BBF.GetPartyFrameUnit(frame)
	if not frame then return end
	local unit = frame.displayedUnit or frame.unit
	if not unit and frame.GetAttribute then
		unit = frame:GetAttribute("unit")
		if unit then
			local suffix = frame:GetAttribute("unitsuffix")
			if suffix and suffix ~= "" then
				unit = unit .. suffix
			end
		end
	end
	if type(unit) ~= "string" or unit == "" then return end
	return unit
end

function BBF.InPvPInstance()
    local _, instanceType = IsInInstance()
    return instanceType == "arena" or instanceType == "pvp"
end

function BBF.SpecIconsActive()
    local db = BetterBlizzFramesDB
    return db.classPortraitsUseSpecIcons and (not db.classPortraitsUseSpecIconsPvPOnly or BBF.InPvPInstance())
end

local portraitFrames = { "PlayerFrame", "PetFrame", "TargetFrame", "TargetFrameToT", "FocusFrame", "FocusFrameToT", "PartyMemberFrame1", "PartyMemberFrame2", "PartyMemberFrame3", "PartyMemberFrame4" }

local function RefreshPortrait(frame)
    if frame and frame.unit and UnitExists(frame.unit) then
        UnitFramePortrait_Update(frame)
    end
end

function BBF.RefreshPortraits()
    for _, name in ipairs(portraitFrames) do
        RefreshPortrait(_G[name])
    end
    if PartyFrame then
        for i = 1, 4 do
            RefreshPortrait(PartyFrame["MemberFrame" .. i])
        end
    end
end

local function GetVuhDoPartyPanel()
    for p = 1, 10 do
        local panel = _G["Vd" .. p]
        if panel and panel:IsShown() then
            for b = 1, 5 do
                local button = _G["Vd" .. p .. "H" .. b]
                if not button then break end
                local unit = button:GetAttribute("unit")
                if unit == "player" or (unit and unit:match("^party%d$")) then
                    return p
                end
            end
        end
    end
end

function BBF.FindPartyFrame(i)
	if BetterBlizzFramesDB.partyCastBarForceDefaultPartyFrames then
		local defaultPartyFrame, isDefault = GetDefaultPartyFrame(i)
		return defaultPartyFrame, isDefault
    elseif C_AddOns.IsAddOnLoaded("DandersFrames") then
		local _, instanceType = IsInInstance()
    	local isInArena = instanceType == "arena"
        if isInArena then
            local arenaPartyFrame = _G["DandersArenaHeaderUnitButton" .. i]
            if arenaPartyFrame then
                return arenaPartyFrame
            end
        end
        local partyFrame = _G["DandersPartyHeaderUnitButton" .. i]
        if partyFrame then
            return partyFrame
        end
    elseif C_AddOns.IsAddOnLoaded("ElvUI") and ElvUI[1].private.unitframe.disabledBlizzardFrames.party then
        return _G["ElvUF_PartyGroup1UnitButton" .. i]
	elseif _G["ERFPartyHeader"] then
        if i == 5 then
            local euiSelfFrame = _G["ERFPartySelfButton"]
            if euiSelfFrame and euiSelfFrame:IsShown() then
                return euiSelfFrame
            end
        end
        local partyFrame = _G["ERFPartyHeader"][i] or _G["ERFPartyHeaderUnitButton" .. i]
        if partyFrame then
            return partyFrame
        end
    elseif C_AddOns.IsAddOnLoaded("Cell") then
        return _G["CellPartyFrameHeaderUnitButton" .. i]
    elseif C_AddOns.IsAddOnLoaded("Grid2") then
        for h = 1, 8 do
            local header = _G["Grid2LayoutHeader" .. h]
            if not header then break end
            if header:IsShown() then
                return _G["Grid2LayoutHeader" .. h .. "UnitButton" .. i]
            end
        end
    elseif C_AddOns.IsAddOnLoaded("VuhDo") then
        local panel = GetVuhDoPartyPanel()
        return panel and _G["Vd" .. panel .. "H" .. i]
    elseif (C_AddOns.IsAddOnLoaded("ShadowedUnitFrames") and ShadowUF and ShadowUF.db) then
        -- Checking if player is shown in party group by selecting the "Show Player in party" option
        local showPlayerInParty = ShadowUF.db.profile.units.party.showPlayer
        -- If player is shown in party, just return default SUF PartyFrames
        if showPlayerInParty then
            return _G["SUFHeaderpartyUnitButton" .. i]
        end
        -- Otherwise, there's no player frame in the SUF Partyframes group
        -- Still need to verify that playerframe exists, users can disable playerframe for party and use some other playerframe addon
        -- In which case we wouldn't be able to support it (since we don't know what they use for playerframe), but at least it wouldnt throw errors
        if (_G["SUFUnitplayer"] and i == 1) then
            return _G["SUFUnitplayer"]
        end
        -- Every other partymember will be shifted upwards by 1, SUF would basically start at frame2
        -- From testing, the sorting order doesnt matter, SUF still calls them sequentially from 1 to 4
        return _G["SUFHeaderpartyUnitButton" .. i - 1]
    else
		local defaultPartyFrame, isDefault = GetDefaultPartyFrame(i)
		return defaultPartyFrame, isDefault
    end
end

function BBF.ActionBarCDNumberSize(reset)
	if not BetterBlizzFramesDB.actionBarCDNumberSizeChange then
		if BBF.actionBarCDNumberSizeActive then
			reset = true
			BBF.actionBarCDNumberSizeActive = nil
		else
			return
		end
	end

	local cdTextSize = reset and 1 or (BetterBlizzFramesDB.actionBarCDNumberScale or 1)

	local function SetCooldownFontScale(button, size)
		if button then
			local cd = button.Cooldown or button.cooldown
			if cd then
				local r1 = cd:GetRegions()
				if r1 and r1.GetObjectType and r1:GetObjectType() == "FontString" then
					r1:SetScale(size)
				end
			end
		end
	end

	local function ApplyToAll(size)
		if C_AddOns.IsAddOnLoaded("Bartender4") then
			for i = 1, 180 do
				SetCooldownFontScale(_G["BT4Button" .. i], size)
			end
			for i = 1, 10 do
				SetCooldownFontScale(_G["BT4PetButton" .. i], size)
			end
		else
			for i = 1, 12 do
				SetCooldownFontScale(_G["ActionButton" .. i], size)
				SetCooldownFontScale(_G["MultiBarBottomLeftButton" .. i], size)
				SetCooldownFontScale(_G["MultiBarBottomRightButton" .. i], size)
				SetCooldownFontScale(_G["MultiBarRightButton" .. i], size)
				SetCooldownFontScale(_G["MultiBarLeftButton" .. i], size)
				SetCooldownFontScale(_G["MultiBar5Button" .. i], size)
				SetCooldownFontScale(_G["MultiBar6Button" .. i], size)
				SetCooldownFontScale(_G["MultiBar7Button" .. i], size)
				SetCooldownFontScale(_G["PetActionButton" .. i], size)
				SetCooldownFontScale(_G["StanceButton" .. i], size)
			end
		end
	end

	if C_AddOns.IsAddOnLoaded("Bartender4") and not BBF.actionBarCDNumberSizeActive then
		ApplyToAll(cdTextSize)
	else
		ApplyToAll(cdTextSize)
	end

	BBF.actionBarCDNumberSizeActive = BetterBlizzFramesDB.actionBarCDNumberSizeChange or nil
	if BBF.ActionBarCooldownTextColor then
		BBF.ActionBarCooldownTextColor()
	end
end

function BBF.ActionBarArtScale()
	local endCaps = MainActionBar and MainActionBar.EndCaps
	if not endCaps then return end
	if BetterBlizzFramesDB.changeActionBarArtScale then
		endCaps:SetScale(BetterBlizzFramesDB.actionBarArtScale or 1)
		BBF.actionBarArtScaleActive = true
	elseif BBF.actionBarArtScaleActive then
		endCaps:SetScale(1)
		BBF.actionBarArtScaleActive = nil
	end
end

local LSM = LibStub("LibSharedMedia-3.0")
local FontValidatorString = UIParent:CreateFontString(nil, "OVERLAY", "GameFontNormal")

local function IsFontFileValid(path)
	if type(path) ~= "string" or path == "" then
		return false
	end

	local ok = pcall(FontValidatorString.SetFont, FontValidatorString, path, 12, "")
	if not ok then
		return false
	end

	return path
end

BBF.LSM = setmetatable({}, {
	__index = function(_, k)
		if k == "Register" then
			return function(_, mediaType, key, data, langMask)
				if mediaType == "font" and not IsFontFileValid(data) then
					return false
				end
				if type(data) == "string" and not C_UIFileAsset.IsKnownFile(data) then
					return false
				end
				return LSM:Register(mediaType, key, data, langMask)
			end
		end

		return LSM[k]
	end
})

BBF.allLocales = LSM.LOCALE_BIT_western+LSM.LOCALE_BIT_ruRU+LSM.LOCALE_BIT_zhCN+LSM.LOCALE_BIT_zhTW+LSM.LOCALE_BIT_koKR

LSM:Register("statusbar", "Blizzard DF", [[Interface\TargetingFrame\UI-TargetingFrame-BarFill]])
LSM:Register("statusbar", "Blizzard Retail Bar", [[Interface\AddOns\BetterBlizzFrames\media\barTextures\BlizzardRetailBar]])
LSM:Register("statusbar", "Blizzard Retail Bar Crop", [[Interface\AddOns\BetterBlizzFrames\media\barTextures\BlizzardRetailBarCrop]])
LSM:Register("statusbar", "Blizzard Retail Bar Crop 2", [[Interface\AddOns\BetterBlizzFrames\media\barTextures\BlizzardRetailBarCrop2]])
LSM:Register("statusbar", "Blizzard Forever Bar", [[Interface\AddOns\BetterBlizzFrames\media\barTextures\BlizzardForeverBar]])
BBF.internalStatusbars = {
    ["Blizzard Retail Bar Green"] = [[Interface\AddOns\BetterBlizzFrames\media\barTextures\BlizzardRetailBarGreen]],
    ["Blizzard Retail Bar Crop Green"] = [[Interface\AddOns\BetterBlizzFrames\media\barTextures\BlizzardRetailBarCropGreen]],
    ["Blizzard Forever Bar Green"] = [[Interface\AddOns\BetterBlizzFrames\media\barTextures\BlizzardForeverBarGreen]],
}
function BBF.FetchStatusbar(name)
    return BBF.internalStatusbars[name] or LSM:Fetch(LSM.MediaType.STATUSBAR, name)
end
LSM:Register("statusbar", "Smooth", [[Interface\Addons\BetterBlizzFrames\media\barTextures\smooth]])
LSM:Register("statusbar", "Minimalist", [[Interface\Addons\BetterBlizzFrames\media\barTextures\Minimalist]])
LSM:Register("sound", "Lossa Countered", [[Interface\AddOns\BetterBlizzFrames\media\sounds\LossaCountered.ogg]])
LSM:Register("font", "PT Sans Narrow Bold", "Interface\\AddOns\\BetterBlizzFrames\\media\\fonts\\PTSansNarrow-Bold.ttf", BBF.allLocales)
LSM:Register("font", "Arial Narrow (BBF)", "Interface\\AddOns\\BetterBlizzFrames\\media\\fonts\\arialn.ttf", BBF.allLocales)
LSM:Register("font", "Expressway (BBF)", "Interface\\AddOns\\BetterBlizzFrames\\media\\fonts\\Expressway_Free.ttf", BBF.allLocales)

function BBF.AddFont(name)
	if type(name) ~= "string" then
		C_Timer.After(4, function()
			BBF.Print(L["Print_AddFont_Name_Not_String"])
		end)
		return
	end
	if name:sub(-4):lower() == ".ttf" then
		name = name:sub(1, -5)
	end
	BBF.LSM:Register("font", name, "Interface\\AddOns\\CustomMedia\\" .. name .. ".ttf", BBF.allLocales)
end

function BBF.AddTexture(name)
	if type(name) ~= "string" then
		C_Timer.After(4, function()
			BBF.Print(L["Print_AddTexture_Name_Not_String"])
		end)
		return
	end
	BBF.LSM:Register("statusbar", name, "Interface\\AddOns\\CustomMedia\\" .. name)
end

function BBF.HidePlayerFrame()
	if BetterBlizzFramesDB.playerFrameHidden then
		PlayerFrame:SetParent(BBF.hiddenFrame)
		BBF.hiddenPlayerFrame = true
	elseif BBF.hiddenPlayerFrame then
		PlayerFrame:SetParent(UIParent)
		BBF.hiddenPlayerFrame = nil
	end
end

local combatQueue = {}
local combatCheck = CreateFrame("Frame")
function BBF.UpdateFrameStyleBlockers(groups)
	local db = BetterBlizzFramesDB
	for _, group in ipairs(groups) do
		local blocker
		for _, other in ipairs(groups) do
			if other ~= group and not blocker then
				for _, entry in ipairs(other.boxes) do
					if db[entry[2]] then
						blocker = other.name
						break
					end
				end
			end
		end
		for _, entry in ipairs(group.boxes) do
			local box, key = entry[1], entry[2]
			local locked = blocker and not db[key]
			local addonLocked = not db[key] and BBF.ClassicStyleAddon()
			box:SetChecked(db[key] and true or false)
			box:SetMotionScriptsWhileDisabled(true)
			box:SetEnabled(not locked and not addonLocked)
			box:SetAlpha((locked or addonLocked) and 0.5 or 1)
			box.bbfStyleBlocker = locked and not addonLocked and blocker or nil
			box.bbfClassicStyleAddonLock = addonLocked or nil
			box.bbfClassicStyleWide = key ~= "classicFrames"
		end
	end
end

function BBF.RunAfterCombat(func)
	if not InCombatLockdown() then
		func()
		return
	end

	table.insert(combatQueue, func)

	if not combatCheck:IsEventRegistered("PLAYER_REGEN_ENABLED") then
		combatCheck:RegisterEvent("PLAYER_REGEN_ENABLED")
		combatCheck:SetScript("OnEvent", function(self, event)
			self:UnregisterEvent(event)
			local queue = combatQueue
			combatQueue = {}
			for _, queuedFunc in ipairs(queue) do
				queuedFunc()
			end
		end)
	end
end
BBF.popupBuilders["BBF_SWEEPYBOOP_CLASSCOLOR_CONFLICT"] = function()
    return {
        text = "The \"SweepyBoop\" addon has started enabling a bunch of settings by default causing a bunch of bug reports my way.\n\n|cffffd100Class Color Unit Frames|r setting is one of them and it conflicts with BetterBlizzFrames' healthbar color and texture settings.\n\nIt has been turned off. Reload to fix.",
        buttons = {
            {
                text = "Reload",
                onClick = function()
                    ReloadUI()
                end,
            },
        },
    }
end

local function CheckSweepyBoopClassColor()
    BBF.sweepyBoopCheckScheduled = false
    if BBF.sweepyBoopConflictHandled then return end
    local misc = SweepyBoop and SweepyBoop.db and SweepyBoop.db.profile and SweepyBoop.db.profile.misc
    if not misc or not misc.classColorUnitFrames then return end

    misc.classColorUnitFrames = false
    BBF.sweepyBoopConflictHandled = true
    BBF.ShowPopup("BBF_SWEEPYBOOP_CLASSCOLOR_CONFLICT")
end

function BBF.CheckSweepyBoopClassColorConflict()
    if BBF.sweepyBoopConflictHandled or BBF.sweepyBoopCheckScheduled then return end
    BBF.sweepyBoopCheckScheduled = true
    C_Timer.After(5, CheckSweepyBoopClassColor)
end

local leatrixClassColor = {
    { key = "ClassColPlayer", default = "On",
        apply = function(db) db.playerReputationColor = true db.playerReputationClassColor = true end },
    { key = "ClassColTarget", default = "On",
        apply = function(db) db.classColorTargetReputationTexture = true db.classColorFocusReputationTexture = true end },
    { key = "ClassColPlayerBorder", default = "On", mainline = true,
        apply = function(db) db.classColorFrameTexture = true end },
    { key = "ClassColTargetBorder", default = "On", mainline = true,
        apply = function(db) db.classColorFrameTexture = true end },
}

local function LeatrixOn(key, default)
    return (LeaPlusDB[key] or default) == "On"
end

local function ActiveLeatrixClassColor()
    local list = {}
    for _, entry in ipairs(leatrixClassColor) do
        if (BBF.isMainline or not entry.mainline) and LeatrixOn(entry.key, entry.default) then
            list[#list + 1] = entry
        end
    end
    return list
end

local function SwapLeatrixClassColor()
    local db = BetterBlizzFramesDB
    for _, entry in ipairs(ActiveLeatrixClassColor()) do
        entry.apply(db)
    end
    local playerHealth = LeatrixOn("ClassColPlayerHealth", "Off")
    if not db.classColorFrames and (playerHealth or LeatrixOn("ClassColTargetHealth", "Off")) then
        db.classColorFrames = true
        db.classColorFramesSkipPlayer = not playerHealth
    end
    local logout = CreateFrame("Frame")
    logout:RegisterEvent("PLAYER_LOGOUT")
    logout:SetScript("OnEvent", function()
        LeaPlusDB["ClassColFrames"] = "Off"
    end)
    ReloadUI()
end

BBF.popupBuilders["BBF_LEATRIX_CLASSCOLOR_CONFLICT"] = function()
    return {
        text = L["Popup_Leatrix_Plus_Class_Color_Conflict"],
        buttons = {
            { text = YES, onClick = SwapLeatrixClassColor },
            { text = NO },
        },
        OnCancel = function()
            BetterBlizzFramesDB.leatrixClassColorKept = true
        end,
    }
end

function BBF.CheckLeatrixClassColorConflict()
    if BetterBlizzFramesDB.leatrixClassColorKept then return end
    if not C_AddOns.IsAddOnLoaded("Leatrix_Plus") then return end
    if LeaPlusDB and LeaPlusDB["ClassColFrames"] == "On" then
        BBF.ShowPopup("BBF_LEATRIX_CLASSCOLOR_CONFLICT")
    end
end

function BBF.UnclampMinimap()
    local unclamp = BetterBlizzFramesDB.unclampMinimap
    if not unclamp and not BBF.UnclampedMinimap then return end
    if MinimapCluster then
        MinimapCluster:SetClampedToScreen(not unclamp)
    end
    if Minimap then
        Minimap:SetClampedToScreen(not unclamp)
    end
    BBF.UnclampedMinimap = unclamp and true or nil
end

local totStrataWaiter

local function SetToTStrata(tot, strata)
    tot:SetFixedFrameStrata(false)
    tot:SetFrameStrata(strata)
    tot:SetFixedFrameStrata(true)
end

function BBF.UpdateToTStrata()
    if InCombatLockdown() then
        if not totStrataWaiter then
            totStrataWaiter = CreateFrame("Frame")
            totStrataWaiter:SetScript("OnEvent", function(self)
                self:UnregisterEvent("PLAYER_REGEN_ENABLED")
                BBF.UpdateToTStrata()
            end)
        end
        totStrataWaiter:RegisterEvent("PLAYER_REGEN_ENABLED")
        return
    end
    local lower = BetterBlizzFramesDB.lowerToTStrata
    local base = BBF.isMainline and "HIGH" or "MEDIUM"
    local target = BBF.raisingTargetFrameLevel and "BACKGROUND" or lower and "LOW" or TargetFrameToT.bbfStrata or base
    SetToTStrata(TargetFrameToT, target)
    if FocusFrameToT then
        SetToTStrata(FocusFrameToT, lower and "LOW" or FocusFrameToT.bbfStrata or base)
    end
end

function BBF.ForEachCompactFrame(fn)
    for i = 1, 5 do
        local frame = _G["CompactPartyFrameMember" .. i]
        if frame then fn(frame) end
        frame = _G["CompactPartyFramePet" .. i]
        if frame then fn(frame) end
    end
    for group = 1, 8 do
        for i = 1, 5 do
            local frame = _G["CompactRaidGroup" .. group .. "Member" .. i]
            if frame then fn(frame) end
        end
    end
    local i = 1
    local frame = _G["CompactRaidFrame1"]
    while frame do
        fn(frame)
        i = i + 1
        frame = _G["CompactRaidFrame" .. i]
    end
end

function BBF.IsCompactMiniFrame(frame)
    return frame.optionTable == DefaultCompactMiniFrameOptions
end

local compactSetupCallbacks

function BBF.OnCompactFrameSetup(fn)
    if not compactSetupCallbacks then
        compactSetupCallbacks = {}
        hooksecurefunc("CompactUnitFrame_SetUpFrame", function(frame)
            if frame:IsForbidden() then return end
            local name = frame:GetName()
            if not name or not name:find("^Compact") then return end
            for i = 1, #compactSetupCallbacks do
                compactSetupCallbacks[i](frame)
            end
        end)
    end
    compactSetupCallbacks[#compactSetupCallbacks + 1] = fn
end

do
    local hooked, wasHidden

    local function ApplyCompact(frame)
        frame.aggroHighlight:SetAlpha(BetterBlizzFramesDB.hidePartyAggroHighlight and 0 or 1)
    end

    function BBF.UpdatePartyAggroHighlight()
        local hide = BetterBlizzFramesDB.hidePartyAggroHighlight
        if not hide and not wasHidden then return end
        wasHidden = hide
        if not hooked then
            hooked = true
            BBF.OnCompactFrameSetup(ApplyCompact)
            hooksecurefunc(PartyFrame, "InitializePartyMemberFrames", BBF.UpdatePartyAggroHighlight)
        end
        BBF.ForEachCompactFrame(ApplyCompact)
        for member in PartyFrame.PartyMemberFramePool:EnumerateActive() do
            member.Flash:SetAlpha(hide and 0 or 1)
        end
        if not hide and BBF.UpdateCalmerCombatGlow then
            BBF.UpdateCalmerCombatGlow()
        end
    end
end

function BBF.LayoutSettingsBoxes(titles, relativeTo, columns, rows)
    table.sort(titles, function(a, b)
        return strcmputf8i(a:GetText(), b:GetText()) < 0
    end)
    for i, title in ipairs(titles) do
        local column = (i - 1) % #columns + 1
        local row = math.floor((i - 1) / #columns) + 1
        title:SetPoint("CENTER", relativeTo, "CENTER", columns[column], rows[row])
    end
end

do
    local stack = {}
    local tracked = {}
    local GAP = 4
    local LEVEL_BASE, LEVEL_MAX = 550, 8000
    local headerLevels = { NineSlice = 100, TitleContainer = 110, CloseButton = 120, closeButton = 120 }
    local strataRank = { BACKGROUND = 1, LOW = 2, MEDIUM = 3, HIGH = 4, DIALOG = 5, FULLSCREEN = 6, FULLSCREEN_DIALOG = 7, TOOLTIP = 8 }

    local function Descendants(frame, out)
        for _, child in ipairs({ frame:GetChildren() }) do
            out[#out + 1] = child
            Descendants(child, out)
        end
        return out
    end

    local function TopLevel(frame)
        local top = frame:GetFrameLevel()
        for _, child in ipairs(Descendants(frame, {})) do
            local level = child:GetFrameLevel()
            if level > top then top = level end
        end
        return top
    end

    local function SetLevel(frame, level)
        local delta = level - frame:GetFrameLevel()
        if delta == 0 then return end
        local children = Descendants(frame, {})
        local before = {}
        for i, child in ipairs(children) do
            before[i] = child:GetFrameLevel()
        end
        frame:SetFrameLevel(level)
        for i, child in ipairs(children) do
            if child:GetFrameLevel() == before[i] then
                child:SetFrameLevel(before[i] + delta)
            end
        end
    end

    local function Remove(frame)
        for i = #stack, 1, -1 do
            if stack[i] == frame then
                table.remove(stack, i)
            end
        end
    end

    local function Repack()
        local level = LEVEL_BASE
        for _, frame in ipairs(stack) do
            SetLevel(frame, level)
            level = TopLevel(frame) + 5
        end
    end

    local function BringToFront(frame)
        Remove(frame)
        local top, strata = 0, frame:GetFrameStrata()
        for _, other in ipairs(stack) do
            if other:IsVisible() then
                local otherStrata = other:GetFrameStrata()
                if strataRank[otherStrata] < strataRank[strata] then
                    strata = otherStrata
                end
            end
        end
        if strata ~= frame:GetFrameStrata() then
            frame:SetFrameStrata(strata)
        end
        for _, other in ipairs(stack) do
            if other:IsVisible() and other:GetFrameStrata() ~= strata then
                other:SetFrameStrata(strata)
            end
        end
        frame:Raise()
        for _, other in ipairs(stack) do
            if other:IsVisible() and other:GetFrameStrata() == strata then
                local level = TopLevel(other)
                if level > top then top = level end
            end
        end
        stack[#stack + 1] = frame
        if frame:GetFrameLevel() <= top then
            if top + 5 > LEVEL_MAX then
                Repack()
            else
                SetLevel(frame, top + 5)
            end
        end
    end

    local function LastOpen(frame)
        for i = #stack, 1, -1 do
            local other = stack[i]
            if other ~= frame and other:IsVisible() then
                return other
            end
        end
    end

    local function PlaceBeside(frame, other)
        local scale = other:GetEffectiveScale() / frame:GetEffectiveScale()
        local left, right, top = other:GetLeft(), other:GetRight(), other:GetTop()
        if not (left and right and top) then return end
        local width = frame:GetWidth()
        local screen = UIParent:GetRight() * UIParent:GetEffectiveScale() / frame:GetEffectiveScale()
        local x = right * scale + GAP
        if x + width > screen and left * scale - GAP - width >= 0 then
            x = left * scale - GAP - width
        end
        frame:ClearAllPoints()
        frame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x, top * scale)
    end

    local function LowerHeader(frame)
        for key, offset in pairs(headerLevels) do
            if frame[key] then
                frame[key]:SetFrameLevel(frame:GetFrameLevel() + offset)
            end
        end
    end

    local function OnOpen(frame)
        if frame.bbPopupOpen then return end
        frame.bbPopupOpen = true
        LowerHeader(frame)
        local other = LastOpen(frame)
        if other then
            PlaceBeside(frame, other)
        end
        BringToFront(frame)
    end

    local function OnClose(frame)
        frame.bbPopupOpen = nil
        Remove(frame)
    end

    BBF.RaisePopup = BringToFront

    function BBF.TrackPopup(frame)
        if tracked[frame] then return end
        tracked[frame] = true
        frame:HookScript("OnShow", OnOpen)
        hooksecurefunc(frame, "Show", OnOpen)
        frame:HookScript("OnHide", OnClose)
        frame:HookScript("OnMouseDown", BringToFront)
        frame:HookScript("OnDragStart", BringToFront)
    end
end

do
    local HOVER_DELAY = 0.05
    local afterCombat = {}
    local preview, timer, hookedMenu, eventFrame

    local function Apply(apply)
        BBF.hoverPreviewing = true
        apply()
        BBF.hoverPreviewing = nil
    end

    local function RestoreValues()
        for _, key in ipairs(preview.keys) do
            BetterBlizzFramesDB[key] = preview.saved[key]
        end
    end

    local function CreateEventFrame()
        eventFrame = CreateFrame("Frame")
        eventFrame:SetScript("OnEvent", function(self, event)
            if event == "PLAYER_LOGOUT" then
                RestoreValues()
                return
            end
            self:UnregisterEvent(event)
            for apply in pairs(afterCombat) do
                Apply(apply)
            end
            wipe(afterCombat)
        end)
    end

    function BBF.EndHoverPreview()
        if timer then
            timer:Cancel()
            timer = nil
        end
        if not preview then return end
        local apply = preview.apply
        RestoreValues()
        preview = nil
        eventFrame:UnregisterEvent("PLAYER_LOGOUT")
        Apply(apply)
        if InCombatLockdown() then
            afterCombat[apply] = true
            eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
        end
    end

    local function StartPreview(keys, value, apply)
        if InCombatLockdown() then return end
        if preview and preview.apply ~= apply then
            BBF.EndHoverPreview()
        end
        if not preview then
            preview = { keys = keys, saved = {}, apply = apply }
            for _, key in ipairs(keys) do
                preview.saved[key] = BetterBlizzFramesDB[key]
            end
            if not eventFrame then CreateEventFrame() end
            eventFrame:RegisterEvent("PLAYER_LOGOUT")
        end
        for _, key in ipairs(keys) do
            BetterBlizzFramesDB[key] = value
        end
        Apply(apply)
    end

    local function Queue(callback)
        if timer then timer:Cancel() end
        timer = C_Timer.NewTimer(HOVER_DELAY, function()
            timer = nil
            callback()
        end)
    end

    function BBF.AddHoverPreview(rootDescription, description, keys, value, apply)
        if type(keys) == "string" then
            keys = { keys }
        end
        description:HookOnEnter(function()
            Queue(function() StartPreview(keys, value, apply) end)
        end)
        description:HookOnLeave(function()
            Queue(BBF.EndHoverPreview)
        end)
        if hookedMenu ~= rootDescription then
            hookedMenu = rootDescription
            rootDescription:AddMenuReleasedCallback(BBF.EndHoverPreview)
        end
    end
end
