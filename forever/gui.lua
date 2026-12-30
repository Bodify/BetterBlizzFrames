BetterBlizzFrames = nil
local L = BBF.L

local function MenuTitle(rootDescription, text)
    local title = rootDescription:CreateFrame()
    title:AddInitializer(function(frame)
        frame.fontString = MenuVariants.CreateFontString(frame)
        frame.fontString:SetTextToFit(text)
        frame.fontString:SetTextColor(NORMAL_FONT_COLOR:GetRGBA())
    end)
    return title
end

local function MenuDivider(rootDescription)
    local divider = rootDescription:CreateFrame()
    divider:AddInitializer(function(frame)
        frame.divider = MenuVariants.CreateDivider(frame)
    end)
    return divider
end

local function MenuSpacer(rootDescription)
    local spacer = rootDescription:CreateFrame()
    spacer:AddInitializer(function(frame)
        frame:SetHeight(10)
    end)
    return spacer
end
--local anchorPoints = {"CENTER", "TOPLEFT", "TOP", "TOPRIGHT", "LEFT", "RIGHT", "BOTTOMLEFT", "BOTTOM", "BOTTOMRIGHT"}
local anchorPoints = {"CENTER", "TOP", "LEFT", "RIGHT", "BOTTOM"}
local anchorPoints2 = {"TOP", "LEFT", "RIGHT", "BOTTOM"}
local pixelsBetweenBoxes = 6
local pixelsOnFirstBox = -1
local sliderUnderBoxX = 12
local sliderUnderBoxY = -10
local sliderUnderBox = "12, -10"

-- Font configuration for localization support
-- Custom fonts (arialn.ttf, Expressway_Free.ttf) support Latin and Cyrillic only
-- For other languages, use WoW's default font from GameFontNormal (supports all locales)
local locale = GetLocale()

-- Check if custom fonts support the current locale
local useCustomFonts = (locale == "enUS" or locale == "enGB" or
                         locale == "deDE" or locale == "esES" or locale == "esMX" or
                         locale == "frFR" or locale == "itIT" or locale == "ptBR" or locale == "ruRU")

local fontSmall, fontMedium, fontLarge

if useCustomFonts then
    -- Use custom addon fonts for Latin and Cyrillic languages
    fontSmall = "Interface\\AddOns\\BetterBlizzFrames\\media\\fonts\\arialn.ttf"
    fontMedium = "Interface\\AddOns\\BetterBlizzFrames\\media\\fonts\\arialn.ttf"
    fontLarge = "Interface\\AddOns\\BetterBlizzFrames\\media\\fonts\\Expressway_Free.ttf"
else
    -- Get game's default font path which already supports the current locale
    local gameFont = GameFontNormal:GetFont()
    fontSmall = gameFont
    fontMedium = gameFont
    fontLarge = gameFont
end

local buttonFontNormal = CreateFont("BBF_ButtonFontNormal")
buttonFontNormal:SetFont(fontSmall, 12, "")
buttonFontNormal:SetTextColor(NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b)
local buttonFontHighlight = CreateFont("BBF_ButtonFontHighlight")
buttonFontHighlight:SetFont(fontSmall, 12, "")
buttonFontHighlight:SetTextColor(1, 1, 1)
local buttonFontDisabled = CreateFont("BBF_ButtonFontDisabled")
buttonFontDisabled:SetFont(fontSmall, 12, "")
buttonFontDisabled:SetTextColor(0.5, 0.5, 0.5)

local function SetButtonFont(button)
    button:SetNormalFontObject(buttonFontNormal)
    button:SetHighlightFontObject(buttonFontHighlight)
    button:SetDisabledFontObject(buttonFontDisabled)
end

local playerClass = UnitClassBase("player")
local playerClassResourceScale = "classResource" .. playerClass .. "Scale"

BBF.squareGreenGlow = "Interface\\AddOns\\BetterBlizzFrames\\media\\blizzTex\\newplayertutorial-drag-slotgreen.png"

local checkBoxList = {}
local checkboxByOption = {}
local sliderList = {}
local dropdownList = {}
local buttonList = {}
local settingsPopups = {}
local popupOwners = {}
local settingsPopupsHooked

local function GetSearchCategory(parent)
    local category, popupFrom
    local frame = parent
    while frame and frame ~= UIParent do
        if frame.name then
            category = frame.name
            break
        end
        local owner = popupOwners[frame]
        if owner then
            popupFrom = popupFrom or owner.Text:GetText()
            frame = owner:GetParent()
        else
            frame = settingsPopups[frame] or frame:GetParent()
        end
    end
    if category == "Better|cff00c0ffBlizz|rFrames |A:gmchat-icon-blizz:16:16|a" then
        category = L["Search_Name_General"]
    end
    return category, popupFrom
end

local function SearchCategoryOf(widget)
    if widget.searchCategory then
        return widget.searchCategory
    end
    return GetSearchCategory(widget:GetParent())
end

local function HidePopupWithAnchor(popup, anchor)
    if not anchor.bbfPopups then
        anchor.bbfPopups = {}
        anchor:HookScript("OnHide", function(self)
            for other in pairs(self.bbfPopups) do
                other:Hide()
            end
        end)
    end
    anchor.bbfPopups[popup] = true
end

local function KeepPopupInSettings(popup, panel, strata, owner)
    strata = strata or "DIALOG"
    popup:SetParent(UIParent)
    if popup.Bg then
        popup.Bg:Hide()
    end
    popup:SetFrameStrata(strata)
    popup:SetFrameLevel(550)
    popup:SetToplevel(true)
    popup:HookScript("OnShow", function(self)
        self:SetFrameStrata(strata)
        BBF.RaisePopup(self)
    end)
    popup:HookScript("OnHide", function()
        panel:SetAlpha(1)
    end)
    panel:HookScript("OnHide", function()
        popup:Hide()
    end)
    if not settingsPopupsHooked then
        settingsPopupsHooked = true
        SettingsPanel:HookScript("OnHide", function()
            for other in pairs(settingsPopups) do
                other:Hide()
            end
        end)
    end
    settingsPopups[popup] = panel
    popupOwners[popup] = owner
    if owner then
        HidePopupWithAnchor(popup, owner)
    end
end

local function UpdateColorSquare(icon, r, g, b, a)
    if r and g and b then
        icon:SetColorTexture(r, g, b, a)
    end
end

local function OpenColorOptions(entryColors, func)
    local colorData = entryColors or {0, 1, 0, 1}
    local r, g, b = colorData[1] or 1, colorData[2] or 1, colorData[3] or 1
    local a = colorData[4] or 1

    local function updateColors(newR, newG, newB, newA)
        entryColors[1] = newR
        entryColors[2] = newG
        entryColors[3] = newB
        entryColors[4] = newA or 1

        if func then
            func()
        end
    end

    local function swatchFunc()
        r, g, b = ColorPickerFrame:GetColorRGB()
        updateColors(r, g, b, a)
    end

    local function opacityFunc()
        a = ColorPickerFrame:GetColorAlpha()
        updateColors(r, g, b, a)
    end

    local function cancelFunc(previousValues)
        if previousValues then
            r, g, b, a = previousValues.r, previousValues.g, previousValues.b, previousValues.a
            updateColors(r, g, b, a)
        end
    end

    ColorPickerFrame.previousValues = { r = r, g = g, b = b, a = a }

    ColorPickerFrame:SetupColorPickerAndShow({
        r = r, g = g, b = b, opacity = a, hasOpacity = true,
        swatchFunc = swatchFunc, opacityFunc = opacityFunc, cancelFunc = cancelFunc
    })
end







local LSM = LibStub("LibSharedMedia-3.0")

-- GUI font override (Misc > GUI). Walks our settings panels and applies the chosen font plus a size offset to every
-- text object, remembering each one's original font so the setting can be changed or reverted live.
local GUI_FONT_BASE_SIZE = 12 -- checkbox text size, the size the "Size" dropdown is relative to
local guiFontPanels = {}
local guiFontOriginals = setmetatable({}, { __mode = "k" })
local guiDerivedFontObjects = {}
local guiDerivedFontCount = 0
local guiFontApplied = false

local function GetGuiFontSettings()
    local db = BetterBlizzFramesDB
    if not (db and db.guiFontEnabled) then
        return nil, 0
    end
    local fontPath = db.guiFont and LSM:Fetch(LSM.MediaType.FONT, db.guiFont, true) or nil
    return fontPath, (tonumber(db.guiFontSize) or GUI_FONT_BASE_SIZE) - GUI_FONT_BASE_SIZE
end

local function ApplyGuiFontToInstance(obj, fontPath, sizeDelta)
    local original = guiFontOriginals[obj]
    if not original then
        local path, size, flags = obj:GetFont()
        if not path then return end
        original = { path, size, flags }
        guiFontOriginals[obj] = original
    end
    obj:SetFont(fontPath or original[1], math.max(original[2] + sizeDelta, 6), original[3])
end

local function GetDerivedFontObject(source, fontPath, sizeDelta)
    local key = tostring(source) .. "|" .. (fontPath or "") .. "|" .. sizeDelta
    local fontObject = guiDerivedFontObjects[key]
    if not fontObject then
        guiDerivedFontCount = guiDerivedFontCount + 1
        fontObject = CreateFont("BBF_GuiFont" .. guiDerivedFontCount)
        fontObject:CopyFontObject(source)
        local path, size, flags = source:GetFont()
        fontObject:SetFont(fontPath or path, math.max(size + sizeDelta, 6), flags)
        guiDerivedFontObjects[key] = fontObject
    end
    return fontObject
end

-- Buttons re-apply their font objects on hover/disable, so swap the font objects instead of the font string
local function ApplyGuiFontToButton(button, fontPath, sizeDelta)
    local original = guiFontOriginals[button]
    if not original then
        local normal = button:GetNormalFontObject()
        if not normal then return end
        original = { normal, button:GetHighlightFontObject(), button:GetDisabledFontObject() }
        guiFontOriginals[button] = original
    end
    local changed = fontPath or sizeDelta ~= 0
    local function Pick(source)
        return changed and GetDerivedFontObject(source, fontPath, sizeDelta) or source
    end
    button:SetNormalFontObject(Pick(original[1]))
    if original[2] then button:SetHighlightFontObject(Pick(original[2])) end
    if original[3] then button:SetDisabledFontObject(Pick(original[3])) end
end

local function WalkGuiFonts(frame, fontPath, sizeDelta)
    -- Regions first so a button's own font string is recorded before its font objects are swapped
    for _, region in ipairs({ frame:GetRegions() }) do
        if region:IsObjectType("FontString") then
            ApplyGuiFontToInstance(region, fontPath, sizeDelta)
        end
    end
    if frame:IsObjectType("EditBox") then
        ApplyGuiFontToInstance(frame, fontPath, sizeDelta)
    elseif frame:IsObjectType("Button") then
        ApplyGuiFontToButton(frame, fontPath, sizeDelta)
    end
    for _, child in ipairs({ frame:GetChildren() }) do
        WalkGuiFonts(child, fontPath, sizeDelta)
    end
end

function BBF.ApplyGuiFont()
    local fontPath, sizeDelta = GetGuiFontSettings()
    -- Leave the GUI untouched until the setting has been used this session
    if not fontPath and sizeDelta == 0 and not guiFontApplied then return end
    guiFontApplied = true
    for _, panel in ipairs(guiFontPanels) do
        WalkGuiFonts(panel, fontPath, sizeDelta)
    end
end

local function RegisterGuiFontPanel(panel)
    table.insert(guiFontPanels, panel)
    -- Re-apply when a page is shown so text created after the last pass (lists, popups) is covered too
    panel:HookScript("OnShow", function()
        BBF.ApplyGuiFont()
    end)
end

-- Our tooltips use the shared GameTooltip, so the GUI font is only applied to its lines while one of ours is showing
-- and restored as soon as it hides or gets cleared, leaving every other tooltip untouched
local guiTooltipOriginals = {}
local guiTooltipHooked = false

local function RestoreGuiTooltipFonts()
    for fontString, original in pairs(guiTooltipOriginals) do
        fontString:SetFont(original[1], original[2], original[3])
    end
    wipe(guiTooltipOriginals)
end

local function ApplyGuiFontToTooltip()
    local fontPath, sizeDelta = GetGuiFontSettings()
    if not fontPath and sizeDelta == 0 then return end
    if not guiTooltipHooked then
        GameTooltip:HookScript("OnHide", RestoreGuiTooltipFonts)
        GameTooltip:HookScript("OnTooltipCleared", RestoreGuiTooltipFonts)
        guiTooltipHooked = true
    end
    for i = 1, GameTooltip:NumLines() do
        for _, side in ipairs({ "Left", "Right" }) do
            local fontString = _G["GameTooltipText" .. side .. i]
            if fontString then
                local original = guiTooltipOriginals[fontString]
                if not original then
                    local path, size, flags = fontString:GetFont()
                    if path then
                        original = { path, size, flags }
                        guiTooltipOriginals[fontString] = original
                    end
                end
                if original then
                    BBF.SetFont(fontString, fontPath or original[1], math.max(original[2] + sizeDelta, 6), original[3])
                end
            end
        end
    end
    GameTooltip:Show() -- resize the tooltip to fit the new text size
end


local function CreateFontDropdown(name, parentFrame, defaultText, settingKey, toggleFunc, point, dropdownWidth, maxVisibleItems, labelPos, noneText)
    maxVisibleItems = maxVisibleItems or 25  -- Default to 25 visible items if not provided

    -- Create container for label and dropdown
    local container = CreateFrame("Frame", nil, parentFrame)
    container:SetSize(dropdownWidth or 155, 50)

    -- Create and position label
    local label

    -- Create the dropdown button with the new dropdown template
    local dropdown = CreateFrame("DropdownButton", nil, parentFrame, "WowStyle1DropdownTemplate")
    dropdown:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", 0, 0)
    dropdown:SetWidth(dropdownWidth or 155)
    dropdown:SetDefaultText(BetterBlizzFramesDB[settingKey] or defaultText)
    dropdown.Background:SetVertexColor(0.9,0.9,0.9)
    dropdown.Arrow:SetVertexColor(0.9,0.9,0.9)

    if labelPos == "TOP" then
        label = container:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        label:SetPoint("BOTTOM", dropdown, "TOP", 0, 3)
        label:SetText(L["Font"])
    else
        label = container:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall2")
        label:SetPoint("LEFT", container, "LEFT", -50, -12)
        label:SetText(L["Font"])
        label:SetFont(fontSmall, 13)
    end
    dropdown.LabelText = label

    -- Custom font display for the selected font
    -- dropdown.customFontText = dropdown:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    -- dropdown.customFontText:SetPoint("LEFT", dropdown, "LEFT", 8, 0)
    -- dropdown.customFontText:SetText(BetterBlizzFramesDB[settingKey] or defaultText)
    -- dropdown.customFontText:SetTextColor(1,1,1)
    -- local initialFont = LSM:Fetch(LSM.MediaType.FONT, BetterBlizzFramesDB[settingKey] or "")
    -- if initialFont then
    --     dropdown.customFontText:SetFont(initialFont, 12)
    -- end

    -- Initialize a unique font pool for this dropdown
    dropdown.fontPool = {}

    -- Fetch and sort fonts
    C_Timer.After(1, function()
        local fonts = LSM:HashTable(LSM.MediaType.FONT)
        local sortedFonts = {}
        for fontName in pairs(fonts) do
            table.insert(sortedFonts, fontName)
        end
        table.sort(sortedFonts)

        -- Define the generator function for the dropdown menu
        local function GeneratorFunction(owner, rootDescription)
            local itemHeight = 20  -- Each item's height
            local maxScrollExtent = maxVisibleItems * itemHeight
            rootDescription:SetScrollMode(maxScrollExtent)

            -- Optional "no font" entry at the top that clears the setting
            if noneText then
                local noneButton = rootDescription:CreateButton(noneText, function()
                    BBF.EndHoverPreview()
                    BetterBlizzFramesDB[settingKey] = nil
                    dropdown:SetDefaultText(noneText)
                    toggleFunc(nil)
                end)
                BBF.AddHoverPreview(rootDescription, noneButton, settingKey, nil, toggleFunc)
                MenuDivider(rootDescription)
            end

            for index, fontName in ipairs(sortedFonts) do
                local fontPath = fonts[fontName]

                -- Create each item as a button with the custom font
                local button = rootDescription:CreateButton("                                                  ", function()
                    BBF.EndHoverPreview()
                    BetterBlizzFramesDB[settingKey] = fontName
                    -- dropdown.customFontText:SetText(fontName)
                    -- dropdown.customFontText:SetFont(fontPath, 12)
                    dropdown:SetDefaultText(BetterBlizzFramesDB[settingKey] or defaultText)
                    toggleFunc(fontPath)
                end)
                BBF.AddHoverPreview(rootDescription, button, settingKey, fontName, toggleFunc)

                -- Use the pooled font string for each button
                button:AddInitializer(function(button)
                    local fontDisplay = dropdown.fontPool[index]
                    if not fontDisplay then
                        fontDisplay = dropdown:CreateFontString(nil, "BACKGROUND")
                        dropdown.fontPool[index] = fontDisplay
                    end

                    -- Attach the font display to the button and set the font
                    fontDisplay:SetParent(button)
                    fontDisplay:SetPoint("LEFT", button, "LEFT", 5, 0)
                    fontDisplay:SetFont(fontPath, 12)
                    fontDisplay:SetText(fontName)
                    fontDisplay:Show()
                end)
            end
        end

        -- Hide any unused font strings when the menu is closed
        hooksecurefunc(dropdown, "OnMenuClosed", function()
            for _, fontDisplay in pairs(dropdown.fontPool) do
                fontDisplay:Hide()
            end
        end)

        -- Set up the dropdown menu with the generator function
        dropdown:SetupMenu(GeneratorFunction)
    end)

    -- Position the container on the specified anchor point
    container:SetPoint("TOPLEFT", point.anchorFrame, "TOPLEFT", point.x, point.y)

    return dropdown, container
end

local function CreateTextureDropdown(name, parentFrame, labelText, settingKey, toggleFunc, point, dropdownWidth, maxVisibleItems, topOptions)
    maxVisibleItems = maxVisibleItems or 25  -- Default to 25 visible items if not provided

    local function SelectedText()
        local value = settingKey and BetterBlizzFramesDB[settingKey]
        for _, option in ipairs(topOptions or {}) do
            if option.value == value then return option.label end
        end
        return value or L["Select_Texture"]
    end

    -- Create container for label and dropdown
    local container = CreateFrame("Frame", nil, parentFrame)
    container:SetSize(dropdownWidth or 155, 50)

    -- -- Create and position label
    -- local label = container:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    -- label:SetPoint("BOTTOMLEFT", container, "TOPLEFT", 0, 2)
    -- label:SetText(labelText)

    -- Create the dropdown button with the new dropdown template
    local dropdown = CreateFrame("DropdownButton", nil, parentFrame, "WowStyle1DropdownTemplate")
    dropdown:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", 0, 0)
    dropdown:SetWidth(dropdownWidth or 155)
    dropdown:SetDefaultText(SelectedText())
    dropdown.Background:SetVertexColor(0.9,0.9,0.9)
    dropdown.Arrow:SetVertexColor(0.9,0.9,0.9)

    -- Initialize a unique texture pool for this dropdown
    dropdown.texturePool = {}
    dropdown.topTexturePool = {}

    -- Fetch and sort textures
    C_Timer.After(1, function()
        local textures = LSM:HashTable(LSM.MediaType.STATUSBAR)
        local sortedTextures = {}
        for textureName in pairs(textures) do
            table.insert(sortedTextures, textureName)
        end
        table.sort(sortedTextures)

        -- Get class colors table
        local classColors = RAID_CLASS_COLORS
        local classKeys = {}
        for class in pairs(classColors) do
            table.insert(classKeys, class)
        end

        -- Define the generator function for the dropdown menu
        local function GeneratorFunction(owner, rootDescription)
            local itemHeight = 20  -- Each item's height
            local maxScrollExtent = maxVisibleItems * itemHeight
            rootDescription:SetScrollMode(maxScrollExtent)
            if not settingKey then
                rootDescription:AddMenuReleasedCallback(function()
                    for _, texture in pairs(dropdown.texturePool) do
                        texture:Hide()
                    end
                end)
            end

            if topOptions then
                for index, option in ipairs(topOptions) do
                    local button = rootDescription:CreateButton(option.label, function()
                        BBF.EndHoverPreview()
                        BetterBlizzFramesDB[settingKey] = option.value
                        dropdown:SetDefaultText(option.label)
                        toggleFunc(option.value)
                    end)
                    BBF.AddHoverPreview(rootDescription, button, settingKey, option.value, toggleFunc)
                    button:AddInitializer(function(button)
                        local textureBackground = dropdown.topTexturePool[index]
                        if not textureBackground then
                            textureBackground = dropdown:CreateTexture(nil, "BACKGROUND")
                            dropdown.topTexturePool[index] = textureBackground
                        end
                        textureBackground:SetParent(button)
                        textureBackground:SetAllPoints(button)
                        if option.atlas then
                            textureBackground:SetAtlas(option.atlas)
                        else
                            textureBackground:SetTexture(option.texture)
                            textureBackground:SetTexCoord(0, 1, 0, 1)
                        end
                        textureBackground:SetDesaturated(option.desaturate and true or false)
                        textureBackground:SetVertexColor(1, 0.82, 0)
                        textureBackground:Show()
                    end)
                end
                MenuDivider(rootDescription)
                if topOptions.listTitle then
                    MenuTitle(rootDescription, topOptions.listTitle)
                end
            end

            for index, textureName in ipairs(sortedTextures) do
                local texturePath = textures[textureName]

                -- Create each item as a button with the background texture
                local button = rootDescription:CreateButton(textureName, function()
                    BBF.EndHoverPreview()
                    if not settingKey then
                        toggleFunc(textureName)
                        return
                    end
                    BetterBlizzFramesDB[settingKey] = textureName
                    dropdown:SetDefaultText(textureName)
                    toggleFunc(texturePath)
                end)
                BBF.AddHoverPreview(rootDescription, button, settingKey or dropdown.previewKeys, textureName, settingKey and toggleFunc or dropdown.previewApply)

                -- Use the pooled texture for the background on each button
                button:AddInitializer(function(button)
                    local textureBackground = dropdown.texturePool[index]
                    if not textureBackground then
                        textureBackground = dropdown:CreateTexture(nil, "BACKGROUND")
                        dropdown.texturePool[index] = textureBackground
                    end

                    -- Attach the background to the button and set the texture
                    textureBackground:SetParent(button)
                    textureBackground:SetAllPoints(button)
                    textureBackground:SetTexture(texturePath)

                    -- Pick a random class color and apply it
                    local randomClass = classKeys[math.random(#classKeys)]
                    local color = classColors[randomClass]
                    textureBackground:SetVertexColor(color.r, color.g, color.b)

                    textureBackground:Show()
                end)
            end
        end

        hooksecurefunc(dropdown, "OnMenuClosed", function()
            for _, texture in pairs(dropdown.texturePool) do
                texture:Hide()
            end
            for _, texture in pairs(dropdown.topTexturePool) do
                texture:Hide()
            end
        end)

        dropdown:SetupMenu(GeneratorFunction)
    end)

    container:SetPoint("TOPLEFT", point.anchorFrame, "TOPLEFT", point.x, point.y)

    return dropdown, container
end

local function CreateSimpleDropdown(name, parentFrame, labelText, settingKey, optionsTable, toggleFunc, point, dropdownWidth)
    dropdownWidth = dropdownWidth or 155  -- Default dropdown width if not provided

    -- Create container for label and dropdown
    local container = CreateFrame("Frame", nil, parentFrame)
    container:SetSize(dropdownWidth, 50)

    -- Function to get localized text
    local function GetLocalizedText(text)
        if text == nil and optionsTable[1] == "DEFAULT" then text = "DEFAULT" end
        if text == "DEFAULT" then return L["Default"] end
        if text == "" then return L["None"] end
        if text == "OUTLINE" then return L["Outline_Label"] end
        if text == "THICKOUTLINE" then return L["Thick_Outline"] end
        return L[text] or text
    end

    -- Create the dropdown button with the new dropdown template
    local dropdown = CreateFrame("DropdownButton", nil, parentFrame, "WowStyle1DropdownTemplate")
    dropdown:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", 0, 0)
    dropdown:SetWidth(dropdownWidth)
    dropdown:SetDefaultText(GetLocalizedText(BetterBlizzFramesDB[settingKey]) or (L["Select"].." "..labelText))
    dropdown.Background:SetVertexColor(0.9, 0.9, 0.9)
    dropdown.Arrow:SetVertexColor(0.9, 0.9, 0.9)

    -- Create and position label
    local label = container:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall2")
    label:SetPoint("LEFT", container, "LEFT", -50, -12)
    label:SetText(labelText)
    label:SetFont(fontSmall, 13)
    dropdown.LabelText = label

    -- Define the generator function for the dropdown menu
    local function GeneratorFunction(owner, rootDescription)
        local itemHeight = 20  -- Each item's height
        local maxScrollExtent = math.min(#optionsTable + (optionsTable[1] == "DEFAULT" and 1 or 0), 25) * itemHeight
        rootDescription:SetScrollMode(maxScrollExtent)

        for _, option in ipairs(optionsTable) do
            local displayText = GetLocalizedText(option)
            -- Create each item as a button
            local button = rootDescription:CreateButton(displayText, function()
                BBF.EndHoverPreview()
                if option == "DEFAULT" then
                    BetterBlizzFramesDB[settingKey] = nil
                else
                    BetterBlizzFramesDB[settingKey] = tonumber(option) or option
                end
                dropdown:SetDefaultText(displayText)
                if toggleFunc then
                    toggleFunc(option)
                end
            end)

            if settingKey:find("Font") then
                BBF.AddHoverPreview(rootDescription, button, settingKey, option ~= "DEFAULT" and (tonumber(option) or option) or nil, toggleFunc)
            end

            -- Add the text initializer for the button
            button:AddInitializer(function(button)
                --button.Text:SetText(displayText) -- 11.1 error
            end)

            if option == "DEFAULT" then
                MenuDivider(rootDescription)
            end
        end
    end

    -- Reset dropdown contents when closed
    hooksecurefunc(dropdown, "OnMenuClosed", function()
        BBF.EndHoverPreview()
        dropdown:SetDefaultText(GetLocalizedText(BetterBlizzFramesDB[settingKey]) or (L["Select"].." "..labelText))
    end)

    dropdown:SetupMenu(GeneratorFunction)
    container:SetPoint("TOPLEFT", point.anchorFrame, "TOPLEFT", point.x, point.y)

    return dropdown, container
end

local function CreateColorBox(parent, colorVar, labelText, callback)
    local function OpenColorPicker(colorType, icon)
        -- Initialize color with default RGBA if not present
        BetterBlizzFramesDB[colorType] = BetterBlizzFramesDB[colorType] or {1, 1, 1, 1}
        local r, g, b, a = unpack(BetterBlizzFramesDB[colorType])
        if not a then a = 1 end

        local function updateColors()
            BetterBlizzFramesDB[colorType] = {r, g, b, a}
            if icon then
                UpdateColorSquare(icon, r, g, b, a)
                BBF.CastbarRecolorWidgets() --temp
            end
            ColorPickerFrame.Content.ColorSwatchCurrent:SetAlpha(a)
            if callback then
                callback()
            end
        end

        local function swatchFunc()
            r, g, b = ColorPickerFrame:GetColorRGB()
            a = ColorPickerFrame:GetColorAlpha()
            updateColors()
        end

        local function opacityFunc()
            a = ColorPickerFrame:GetColorAlpha()
            updateColors()
        end

        local function cancelFunc(previousValues)
            if previousValues then
                r, g, b, a = previousValues.r, previousValues.g, previousValues.b, previousValues.a
                updateColors()
            end
        end

        -- Setup and show the color picker
        ColorPickerFrame.previousValues = {r, g, b, a}
        ColorPickerFrame:SetupColorPickerAndShow({
            r = r, g = g, b = b, opacity = a,
            hasOpacity = true,
            swatchFunc = swatchFunc,
            opacityFunc = opacityFunc,
            cancelFunc = cancelFunc,
            previousValues = {r, g, b, a},
        })
    end

    local frame = CreateFrame("Frame", nil, parent)
    frame:SetSize(55, 20)

    -- Border Frame (slightly larger to act as a border)
    local borderFrame = CreateFrame("Frame", nil, frame)
    borderFrame:SetSize(15, 15)
    borderFrame:SetPoint("LEFT", frame, "LEFT", 4, 0)

    local border = borderFrame:CreateTexture(nil, "OVERLAY", nil, 5)
    border:SetAtlas("talents-node-square-gray")
    border:SetAllPoints()

    -- Create the color texture within the border frame
    local colorTexture = borderFrame:CreateTexture(nil, "OVERLAY")
    colorTexture:SetSize(12, 12)
    colorTexture:SetPoint("CENTER", borderFrame, "CENTER", 0, 0)
    colorTexture:SetColorTexture(unpack(BetterBlizzFramesDB[colorVar] or {1, 1, 1}))

    -- Label text for the color box
    local text = frame:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    text:SetText(labelText)
    text:SetPoint("LEFT", borderFrame, "RIGHT", 3, 0)
    frame.text = text
    frame.colorTexture = colorTexture

    -- Make the frame clickable and open a color picker on click
    frame:EnableMouse(true)
    frame:SetScript("OnMouseDown", function(self, button)
        if frame:GetAlpha() == 1 then
            if button == "LeftButton" then
                OpenColorPicker(colorVar, colorTexture)
            elseif button == "RightButton" and IsShiftKeyDown() then
                local defaultColor = BBF.defaultSettings[colorVar]
                if defaultColor then
                    BetterBlizzFramesDB[colorVar] = {unpack(defaultColor)}
                    colorTexture:SetColorTexture(unpack(defaultColor))
                    if callback then
                        callback()
                    end
                end
            end
        end
    end)

    local grandparent = parent:GetParent()

    if parent:GetObjectType() == "CheckButton" and (parent:GetChecked() == false or (grandparent:GetObjectType() == "CheckButton" and grandparent:GetChecked() == false)) then
        frame:SetAlpha(0.5)
    else
        frame:SetAlpha(1)
    end

    return frame
end














BBF.popupBuilders["BBF_KICK_POPUP_SOUND_ID"] = function()
    local fileID = BetterBlizzFramesDB.kickPopupSoundFileID
    return {
        text = L["Popup_Kick_Sound_ID_Text"],
        editBox = { text = (fileID and fileID ~= 0) and tostring(fileID) or "" },
        buttons = {
            {
                text = OKAY,
                onClick = function(self)
                    local text = self:GetEditBoxText():trim()
                    local id = tonumber(text)
                    if not id or id == 0 then
                        BetterBlizzFramesDB.kickPopupSoundFileID = nil
                        if BBF.UpdateKickSoundDropdownText then
                            BBF.UpdateKickSoundDropdownText()
                        end
                    else
                        BetterBlizzFramesDB.kickPopupSoundFileID = id
                        if BBF.UpdateKickSoundDropdownText then
                            BBF.UpdateKickSoundDropdownText()
                        end
                        local channel = BetterBlizzFramesDB.kickPopupSoundChannel or "Master"
                        PlaySound(id, channel)
                    end
                end,
            },
            { text = CANCEL },
        },
    }
end

BBF.popupBuilders["BBF_CONFIRM_RELOAD"] = function()
    return {
        text = L["Popup_Reload_Required"],
        buttons = {
            {
                text = L["Yes"],
                onClick = function()
                    BetterBlizzFramesDB.reopenOptions = true
                    ReloadUI()
                end,
            },
            { text = L["No"] },
        },
    }
end

BBF.popupBuilders["BBF_SMOOTH_MANA_FEEDBACK"] = function()
    return {
        text = L["Popup_Smooth_Mana_Feedback"],
        buttons = {
            {
                text = L["Yes"],
                onClick = function()
                    BetterBlizzFramesDB.hideManaFeedback = true
                    if BBF.hideManaFeedbackCheckbox then
                        BBF.hideManaFeedbackCheckbox:SetChecked(true)
                    end
                    BBF.HideFrames()
                end,
            },
            { text = L["No"] },
        },
    }
end

BBF.popupBuilders["BBF_TOT_MESSAGE"] = function()
    return {
        text = L["Popup_ToT_Message"],
        buttons = {
            {
                text = L["Yes"],
                onClick = function()
                    BBF.ShowPopup("BBF_CONFIRM_RELOAD")
                end,
            },
            { text = L["No"] },
        },
        OnCancel = function()
            BetterBlizzFramesDB.targetToTXPos = 0
            BBF.targetToTXPos:SetValue(0)
            BetterBlizzFramesDB.focusToTXPos = 0
            BBF.focusToTXPos:SetValue(0)
            BBF.MoveToTFrames()
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end,
    }
end

BBF.popupBuilders["BBF_CONFIRM_PROFILE"] = function(data)
    return {
        text = data.text,
        buttons = {
            {
                text = L["Yes"],
                onClick = function() data.func() end,
            },
            { text = L["No"] },
        },
    }
end

BBF.popupBuilders["BBF_CONFIRM_PVP_WHITELIST"] = function()
    return {
        text = L["Popup_PVP_Whitelist"],
        buttons = {
            {
                text = L["Yes"],
                onClick = function()
                    local importString = "!BBFnQ1FSXr1DE2D8UElrxVetGmusWZDIEHiLtqPNJQao7S76FLw7elVoBiOwD5T7(2Dh8SZSm)y9TMC0MuQevkrjkfvrqhKFueuKOQb6PqnqsOrPbsqu26R6sc6sGyXDLRLlbzku(dk(((9nZB2NJND89x278((99EF)1NV)yMi)DPkqSjp65KJFpxjBkDsf6loszIfvjtz1I27KQRrmlrlST)w1cij7tTsvdtBIU92gnVHMH53mIuej71LTr0xe4GQvqzlenTgTHmyVUgX2wJ4FtPb75)QRUw)1DDx3G9CLU7EBW)ijh)p)1bMQUSK5Sm0CSHdKAs1vTR7YlUUl34bi3XH(yK6Byt1OMvnMaiTGskIPPk1eO3JkGEKtGwzPHxI7UxJQxsvVKsAthlsbo1bDJ84g4uo2R(Ia3ZoIPAfdZcQenqOQr9UyWI(I17T0LQa8cxWOjRdSSVnOBtnHZKtm84MsrIBzL4L6gtPrTSWlLrrLmK8MQfvZtxSlgWCIh8k97Tv4dEWRWoqD4aj2i)YTT9pboGt2RAnvDqHAtPf8UhWk87HKKC73txO8LupVkv3gVgdzysxGIeiR3Km1U4nUFtyBnQWPwYJ6EtM4QposChzCmRPwduABq3YwvpVT1IkBx9XLJS3Nc5(w3GEEIPoXw1q)UvgWHG6FD8C3SPLrE)DYxZ7Dxb2LL2LbSf5gRSHPULNGdpleNW27CmGJd3RHrfLTOQxWQL7pqPCSZVk0ppDztdDdqLzuL7sC(vj4Rg5d(uGSzgZWjFz8I)TiMviEucRfY1jYE3dQd6CE6GKG1LyIBusRYKkeFFlG6aCeJCSDIIusR8u9ce98(uFSDUqQt8OhepWLUrQDzQPLTHzfL(1iLUwxbGozPCVcqBJ)AUIn3Ri4rjTKmmRxMQMusb0tzSYuLTarp3TYiMg208OWWzDjzcrje9d3hdnbVmJtPvzXSSyPpCFbiVXt9PmriPUT6F)WKsQ5bOlkhccxwW0eBhFgZFoTbgxdAyagjPLfXrZMBk3XNfWHi197XoeuOsrjw2G3IDzvFbQ73ZLPb75)9V8fipa3Nz)7)eZn3Csj2(Uq3bFKOTysSl3k)mGy5ixylyu8MmZHg9rq0oUn8cBHFoF4N)xuy6Tt0zN9m3CFHeA5)(Ob6MBDmYX((YX(xEugebyMqtTAPY2liUhOro6n)SOeFtmZWAv6JyAxETke9ck9RA6JUDZpBa(un(ag07OgUETIiCOe24dclc4DpaW809QwSOdKeIzp5c)7EGqyuk3XMV35Xe8oJ(PNbwCNznulueeNwQGa6KB7DVu)meZ39sCTcimdsbfakn2OBTQgIRkh7NnccJUPQGtVl8ikZChPF2iIoExCB417g5lEXTfKx2TUbmhskndJcAow2T8Ecekh93JGDhoTrLCaPUbxTqQ(9gYXUWx1nkjNrfvxKfLHuRKRLmbmihtPt(LUfeP0PC026MH6VrITJjD1wkzMakCqhuiCNK26wqre)kVnUNk8WZR82bIH9iCpzx)2hjiTvUtWT4neteHlih)xvebrgMOrRzOr1fYVETcbq6JDeCNwJ7X9yhjOdt5Ym93iGLg3n0vyyiHrRnrkxwUJFm6FCyM9eWw9bUHNhWre7OdJ4eJcfpmb6lLsJmPFnhhD4q89J)rOoT6kgcu6utLwHe(rVTGDOTNBROmVCVfHF26diXwX6w2juV14wJZb9GhgchVWdJEYBauuG0NFCpwEHhw4giDxOwF67NQR0VrEhlLXO8SKWsIXohDi8QEN(6IHcdhyjYiX)v8DAjYEehzWE(LYYRNruS35G93InaPo6jzWDkUf0YoZ35Ga4ltJ934BYp3kwHle8bDTH(WSxyRjUZFPR8xxjlvLxmc80GCTw6pcTE3WOKsuoctgnXeFafbWx8x)vyi5uiDIs6Yyz6Cl9RlMAUT1ThrKr4Nclg5vpnE4lFaiFau5kuYwnvl1CQAnlehijmFVd(tybg9cx4YqEuOq76w2enFT0j7OdxT0mMMFpbTeWiyN7aDS6fCSeamGNgYb226278fN9kios)JdGH9ULZafTBYR)fwqWJkYfFgKSEjvQcEFdsyPeyY6fFMqo6iV1n5kRQuLC1Dnuty4FgWYHPOEQPzNjONusHA7YCR1tnDqw35IVo2QZfNHBJLZzHO23EAtv7145r)VT8LR452)vyOWBwZwTcb7MA(zDrceuarFVnl0jb(ta5jtvOkntOU9mEvfK47uLjVWcAAkJslQjwghSQyq6K7gX6YuXyCiM3WpZstyzGc5yNgtdwDzB0rttTyDeMldunTdxfcRlIqSeSNQzy9XGrgda9BwFHW9lPUSupRhOmvknh)yMEwFyOeXVo0XdXN6pScca6GW57Jh37gDFFUB8G9C5LTmVA9o1J9yhKz2ARef34XmDOwLnADgCGo5y)5FnkEO3VIV9TLCaud1zoi6dbvqcvFInApoxA7EqXOG1mfUXBwVSHwDH6BBHmUMPsmfcfBokPkMd3Z8o1rcrbgn2mOH8wa8c0GVrvNjjgRLfsa5TYpUYM(NBSyDAd7HS0k(CxxmEpJJraxS8(qbR4Zd7s8BZYqo9g8a4HKfQXMs0x8UPrELJvy1O6CekjpDck0HVFTBfwDt3WetHP(pCVQwaISvt3)PUCixTy76(erPGFkyFI(72iICNPmPGXek9scR6eGwzPBehhXHHoiGAqfqRGNh2vW6(XRqp8RG19hemt3VfquUuoMMgtWbK6(TcBB)r3fE5tAMNGZyWPzAhyLabYA3diRDeGQzFPk3(GqJu01WJ2J)4)dIysWprKcM2PzH3SkUKJEUxGz4tAHqw8v7JusZVZKZ9cbCxImk2Hu1BwCSc8HG8TaWiUBhqxR1ajgmn2Ga8hKMOZKc8kOMJd5BWm4ncUjq54R5PziFEZMzb9edRhwYJ4XrLo2Aoafte5lE8fkOjw(tIXZ9vJmpiLwn9LL)KaQ2qZhKBiU)QiQ59(FGe17cG2HfKJFM(Wfxf)EDM(eqYJSNtZWBnn0ZbWD8tzpHvzrhpXpm78vVUnx1cnS3vb4swAM2fd(GFke8fxhlZwit5i4uhPnhucqqyU)x2G1Ei8xM5Vr6wrPuxy1)x70(0ZBdoF8ARaAc5SI804CvZ5oaiUo7Pxxa276SXAS00AgKXzNddAzXN7w9pdA2)PD5La54NFdUbJibmihDU3erKCRZAIM5HGNly1LMjX8TdjeSdr(vFgtrc)9AphOmcNCq1OfDyylYrBSw8kU8(0nb))cqLiLGMKmj2))W5gzwoY2Fjm8zuqeR7omy)IB3(lfsK()(BaSn9WimLj0zBA)jBdRiiksDvlBZXU2pPMHFviDvtqFe7p9pH5Bsz4GyAPi8(IWfc5wC808aRgIJPbEUCStIfqFsOR08gLa34M4cWkIN8LMa3JVdFXlnraorRgHaMHnVjOpGIoc56w9qbGMgB2ddmSVm6gtuaQ1S1vyaeklDECEsnK5kMZh0KJoEj0RYTJMrGcb8o9JxkKGePupaElgel1rSG)upGi(ZB8GOMFi1IuL0g5n8vtWcHT3ZC9Z3b(6fbsYCYSE1qM2qJFUWtdzdJM)SOeoi00avyqRyP8)RRCLRxmVF(Zkh5z)EOOXkqSP6aFCihr8tDb8oZhnn8ZWiUDSzQd3xoOXIH9Q6NXv77nadU0KylmtZF9cSQU4QMjNU1hJ94SOpA(XrOWMD6zpEqhYmFP5RZ)sc68y7gNL6SBkNLkl)DM8eyl5E17ExHefTD0nz2KGIhs23lTiufYI)2GaUs8Xe8(8aE(IFmrmWFsmrZHHkElqzdp3xB0Easw0l(lyWjuBsfdZQLnSu9Nr2f)fbfGTRVmWqUrX5b53H0U(YTwiF)EqCYBsmJZ1wOX73ty(7RCwCdKNxklS5VjW6L0lXfVvoBy(uF4ZlAaHFkAavXQhnhqtTsvl)chvVlrSQpbL6QRCEVeK0G2IYQxRpnh9wxUmWSCS)WxJjfzmC0Y5ycC3lTIHUAEL0QM59lreiR5flXooAw289iQGxLJ3eD9X)2XrdrGJCOxhLjVcv4bPh61dY5E3sio0OK6OOmOrv)2Z3TuyQ05wPxn0ReRHuSg6SWP6xcD08y18tNeAUMTAteMb75SpXt8AWDyWE(Jp0dDqCxBI08wjof(U3A8iEs7PEQG8Ep3(rn0YNFn3J5yAlu09(dviw16Cx7Qh4aVMRrJvdV)KnCt0wFnUI6QKJ0dMxT6n4MsY9Lj18L(Y0Y9ulmdZEX3UvJDWjEVhmGCo1)ISS3PhK0rP3MJLbEEi7CSVX)ng4NudNz2yQvw8(nbosmekotNcGkyVszZMh2q1csJx)841F7CTB9ZVqIUTBhjzIf74VTBh8WAdj9h47W1wyAU357IxvVouDX3AzmhqSCSNBPOPAz9vbQld6fpTrLko6cLJ8ClnSJ7zUkMHiPL74Nk7wmbBVFMRgcM(RIDimlZQbLNLSqTMVVtynbyN4tItiFFzifPLCAwKa84WmY9YEBSDmai(QeaEhoJ(QKtJYH5bccH92gFcMkHvZVArvOW1bmHs)8FL8JpHaQN0zrqe3VFanxCHgIv7HeilLgFNp7lLrH6CXiCVoGHBJ9oC(2Uh6T1zyY7SJYqzG)IrD4ap0i5PvWeMPOK8GXK3Q(VbFBVnEiUA83KjOSxNM92SWOdLm2nFx5NEdIG9N6smuLmvvnvTXojyvANKwYp3iqstgs8g4aENDevOlyt3VgbJw)IYaQtS17gpGBSFtQ(KQlS5bKQTE3H4J11rzD73fldauarbyJiAybqJ6yvEba8)WZH5c8(AtAzidqMCK38NJipcP54(8V5ppK7Z94MOklPcQYYJEKMKfFGxaFYr6Qyqk7b84ND2Dvmmpelm790mtAVQZBoeWsHCPNQbdiVVkSVDhqZbQVTqjvB98obwE)7f18V)9Yu8n6QvxkPB4qz5VYgOeHMF(r4kHjmNcNRxJ167MDzb)YiNFs0pRFdtBV5uNYKYhqgSyi7B0VXfZY(4A8FlC3FZx9hSyiQPoXYVM1fLG9nua1U5b2aRfMS8tpdZWafk6)nZWLRF6zcJX)Zc4r2CilzkB44fpfYuwa2KB76rKLQRWF0TELe0VQTnviMSvyta)joc(AcNHL8fLxX8Vh5HddB9c)pSegoMefVQgwaGjqJCSPUJSyhLMKsgSHhWvktDhbGyfpHc6ruJdRLqzHeL4e7HHhCcg0F09nKA(Y5mm1B1G)sCC3pkkOnXCOzvH5sz7uGNN64pEiYPuUJNvSzOChVHFsTeV8ZZ8w4ZY0nQ2BxF5NpmT3F87Ya6H)ckXXalo05hOejA(U)7VpgkZM1PUEIJsTm0QTOOmiJ7e)GchREv60eW8SLYQ2unvl7)Vd!BBF"
                    local profileData, errorMessage = BBF.OldImportProfile(importString, "auraWhitelist")
                    if errorMessage then
                        BBF.Print(L["Print_Error_Importing_Whitelist"] .. " " .. tostring(errorMessage))
                        return
                    end
                    BBF.DeepMergeTables(BetterBlizzFramesDB.auraWhitelist, profileData)
                    if BBF.auraWhitelistRefresh then
                        BBF.auraWhitelistRefresh()
                    end
                    BBF.RefreshAllAuraFrames()
                    Settings.OpenToCategory(BBF.aurasCategoryID)
                end,
            },
            { text = L["No"] },
        },
    }
end

BBF.popupBuilders["BBF_CONFIRM_PVP_BLACKLIST"] = function()
    return {
        text = L["Popup_PVP_Blacklist"],
        buttons = {
            {
                text = L["Yes"],
                onClick = function()
                    local importString = "!BBF11xcCsr5zE70901mQGkYvlhXsnFs2KqmMSgtWymZndmdmoZaeDxnwt31mt5uDvDQURzO5dJlKvZHBo2OzZQBmURzZL5NMOHiRAoeeJMSX1ErmIhOYGiO4ioaciQW3)NJQ6Eq)sYVFp60V175ZX)NJ33uZ52ywRIwFNK1Lo1TFJFQZ2jlrB0ZkN9MBPqbBVm2MngguO4AlmO)iD64zFv1FVF3ZfTdKYjYpTUSdk47z56Sk7SMRW2Q4G2bPnU3LYDfOLtSXU99lAUe7IJ4hmu5AVQ0gJ3G8RJ3a6HPSCNHTY4uSKPF)MTg4xOO0Mg1204X3MoCgyqUn1UUnZTb0Yjw7kSDDnB1ol)13DpYxF39GXVLvMXUqHQ77M1(U53Z47hKXMBZ9Q9W9IEi)P3tXaRI2d4KXSDV(dl447XtGh)XKjWJ)yOrNwJyjAB7zITaZwkzxGAsQ747lBQ3X3hnzgT4ANZ2ROLRztdA5xybMTyfuCqUH796LgU3RVCI91T1Q8dWm2AaQ5CpvxTYUgO0SUz8HoEdyUWWGaNmwE8So5Cxa3gqXosJHUUfSljRNJOR5JG1C5te)P6x7jq)fqqtBYpiVFGLl301KrA6AYGbAMTpGtG18ky2uqOTR5sOn)Cwb2YI7M1f3n)(U4QSJ)cDiD5l0bnyd6yUcRHL5170Y5Y)Y70s5e3E32fcZN31XgCx3OWKDJy6MkTXo1oyNDOt)0g7w)t7Ud6eAfofY6NJodPT)vy5kRLD2P(DDg)D7Cj6FAjr)PAp3JkNJN7rrxnRoTWbnwfT7vmGpRnB2kxEBp7aErVQ7GNXGYCgod4fnQDaoeFV0gROGSMwrbscPfVmw5le6cgOSMnBxahBLWO3Lol6kEIDYFv5pDYFvW02AyaZr(fcTjET6NZ9XNwZ5(kN472K)Qkz2QJCiySZlv7PlTsp910E6RH)0S5)0JEzYF6rVmIvTt)bcSGWmox7msCY471V0KVx)utwHdKN0fwZwJWm8g)1Lln5VUCmfBeRf)rILhR)EVj5i7M4JSeh8pXTfuCMVCFNS97hKJ7L)0FN0l)P)oA)PH8(y3Uu(Iq6QjFVVuOTW0K6WFhH76WFh0SPVIaR85Xo4YYJdgstZWG9NB3wUfPDB5wkNy0wdSTxfjySchVSSGJXRQt6xft6r7zqRSys3sU(cSur9t(BP7wFlmoNDdUe)N5kcCkuCGqRGS0Mqt(5YB5Hd3cd6KN)ONrxdpdwd7dQngaFtV2ESMeUbB9VxAWw)7PDZEYd1t9JJmZEYdnK8ax3KfTKGI(OxBii3NRT5YDkynGio3(6fX52xF5eb9myy)97kt5VJVWH9D8rNFgRWkOplVSMDcPp)amr6WEyBxSjKo1tFRYEZtFR0Ey32UOjUK2W2XgTtbh0EQdt8cIQuqXblofkyNbA8u9C1vBpQQhOm82B0pxFyBXrfhE4FKmcp8pIgHk6aAb9VRtFboHYHUHyDbus9vBd6h66uyWjOpn1o(bsFTJFaPpPvhYUsXslWSrxRmdz2L)izLbnX(fzyqlN4EAlqw8U2YMZgTLrAJ20irCk2bGrV3WI2U6oBQDO7l7G2xMwLrQLHDkKXMu2lSw)hkR1)bw4n57ML0P5jIlB7lkdZ2(IqKK4Vh0g6KLzq)YXZg7NxRKQdlxmf6AqlxlVvM24HurThIAWmBPqrBSTLvSgaliG7e7JYkDP6kLSK2l0bB2iggL13yJdOl1baR9YDwLdVs7XA4HzMWu7v3q3l2qVhYEGDriZkIH1v7x4CLt1Vq5eBULvM3VaMcTIj4qPnEmDc(y8kacnflAtCwkMasC)PzvRGq83qBuHIqvGn2K9S0DOFwEPt(z5PoPtlW21m458GL0ODyJRVK0MRVeyXBhBufDS4f(fEcYc)cpbAQ767NfCvGXKN6NOOnduAW7aBh20EcTXb8iSSZCAtKDMtB0QdNU2MDz7fn3s9BVtzN53ENq2tukucmJfI1gEbFBzIDbFBwjvwlOGAyi(w03ZUauyj23n((Jin77pcnt61jNnPedCCdO7tPtEo)rzMCo)rmtAeFoSpcLR6zyYpEtYp)XBcNH96x0MTIb1DcWGeB5zKnIT8mK9gy3FOC(WMeP)FeSlYcegFpDB87HTXn3MRTvoA7OBRsYSmZ1lmKzUEUpcWVxietrZfA7Mh7yGj4kvr8Re7hDAhKXHvtGn(r09Z219Z2rxm1UcidzWCxyHQ3wtE4VR0QddWHBgnkJtbSNnOVGHX41u2QxRF2Yi2M6lmWJMQTpGNtK(MAN9S5PlOW0rlEqrbSDM2yhoYxVdhWs0qMmUw5I1rL8W3OoYq)sFl3hS6IiWtRh0pnoOhTzBBSCH9Sbgq5tQ7KSKf(jzr6yDYmpWeXZ1NpNmApFosXwVJ4G9ClAM6va4cIXLzSELdy9ehWmBkOubWOItxacmxE)rSdOMYtXN)FtMIp))gDkaM9vcmxKk)gkuWk0va1oC9CJaL3Ie7uehrJJaUFRCzD4rDuD2nkn7o9MCHobbcBxHbKKmV23ZVqw775xqnQr6eL2Rj2lskmqgWtuhWtK4GRAa7YAEdfYnzDhrAY6oseeJ6MCwzBBYzb)YcjnFLmNae8B46Kj4nCDKUCWkKZxoHPUUkbTKZ5XugRhJmpdZchhU3jBRJeuNx(Vt67Rx7BIDE6hxF3JVRAzV2HNKU0MeT(RAPTymcZBewrJXu(jISXu(jmmdFXIVLj(NkoyjtGhOu9B71PoceOQVz7I2zIy7sD3)bzl(U)d0U3cTcGnnOKlJtEIfanP(LEE83U0Zd8Ylkm7arSdg)I1iRIFXAWcNDYI31jwgE2VOzjsblAwuxt4sSi3XG6LIb(UPn2VQED)q963TNs56ZXVGdVNvZf)B5FcuiP0ty2SWOsZ((cJ9ybY3nwaRBpe8RyQMfJm0DNrqVCj)qPnxYpKgBsPt)qAZUAfSh(MvbUBosbDbB7H05UX8LDEJ5t4jG(OGmweYxsLx9pY64DKhzDG1zXIMqZoTYmOSHL24F9Rld()6xNo26Aqhlgjkz9lMTj1oVxzJFN3lmn3JTnRVt49QztIGgOypVtlplanJpStnNxv(Q58QqlbWk6Tkz9(QJimbVkjepTEkgIDm(4Oha6ITTK24X)YY06X)Yy)(YXoAxHUIGMXHlkF(HlsEX4KfI0Wwf(MgUD5BA42XATRaNCwm7DMIHQluh9xltOJ(RjXeXxusPk(NC6hUHeZOnQCKckllBXU9LL5MB1YrSvyCRku2BLGYoJUjJE0Aa8nfNqVv7LCUY5ZLCUG3dURbLBDBBfZwN8V9)roC)B)FW8UHaYbtmm5aIolb23w3GmD26gqd6imZqLmxOFqb7cd6lBjRvC8fusSI8valChBak3CemDn7sasNCYIPCqlZ(qBLreJxUtqXqzp6qpGmwh6bWyr8IaMg0ediUfyo6u7wfc3necVDGGPWG59Dud9B(HLFBZpmTsGKt(bHJgD57uqb3ojr)nOrk3sTThs(MT9qyoDgWToRmLI8fIDQf6plMrmpVTxMBlOO)BkaJT4rKxegTxETYgXlVwIrnpyocIS9xZCRN5BaLefz7L4Whq462PV(ixjFdvhXBaDeRTBRSSkasg6gzy3GaRwDdW6HoIsL6(DcNyD)oivYS(9KNzFt9ZEszr9ZEsCK3HTvEsIPvsQwSJLq2ebLmW3tggKq0QMW3k7wxJUBDnXEBA)tLH0(NswyduShS)xPnUfX5mqrVoNMzn1zmBiO4cm70Ncwe7EffVaENFl)fzsUL)sflnIyhOX6)nEqPtnEq68zXozgINOTcWkSUeFshR43rQJSjPhpYMi(li75roAwDtmYkE0dkaT0Zio9xKSIwaBPyuxJo6RjE034njJ(gVj6qRj43b0Srr9W3lREmKAh)fjib74VWcIWFmlwnxZWWJVhoGBPKDAJVPQD4BE7upr6q5TUQ9jYy8VHm5g)BG28bJSHhFW0i8hzv2A)2VlX5H9Lhw3FEyA)PvaF6)V7pgFpDo89UDY2gC03ngc8v(RKF6k)v0IaaUWsL8keDbuPKDaiOjMON01PmfxxmtXyFt5Bh7BsCtlXIu4rEaf4xL1ZAB7cf1qTDHmBCw)W(4HUUtv7Xtf94g7HCzXSkT1Bv9LCRaR3OQ2PUGIhpNvY7(392KZ87EB4aLWAKL1P2UOZn5UfyrGczKo8Hw0SWMTIzO1pJmLA9ZG(EX(d7d1nlgI8aXhlYEdFC(3bft5fAfcCuQKXxt3e(AX6rg9jK5XOpbTb2Uxwama2aG3MqXCtwbEQ7OgN0FwwqN0FgnCURq8WZShp)rmBdq7ae6qpE7MLvR)A5DhqWuOf4SHNyzVgVvkQt8wjXR3MJRNTvbs6kxEkWuP(5VKmF(5Ve(9zvXWQn0kzUCyyhhUUrbW4vv28xLyZNHI6WvJHvqy8HOXd8Vln8b(3jU4L5fWrzGxao26c8aIFbGItKUPvuVqrrb1kyIDX4Rikfxjk0uMCGCutjkF4Aj(W0Vxtjllitrr)HXH0j9HOj9uBdESB7nafjRibh(CX9qY(G7HWW1rioqGlDr(RLA0Nrp1GdxLVvMPywsyebLJ7fGYysGA0yyMqoMbL8HnxE7IHYSjP(djPZ)tFPWDN(vrWwGNUdioOS5xugUn)I02xd5aWX(lrTPInkJlsCHeu6GTBY4h5OFR0exHGCl)sPj3YVenbSZw957cfDadqOL77VY238PLr(nFAwnrGFotY6k1NueVSlujw7g3IEgCl0zWz8E6(UCG3)a6mXD(ItL5oFXPgjhuZk)0ImZk)00b4ITClvCqkMYQ4d(YmdzZXq8aECmepGhbAyfWRIcZVX53g5ZCho5nB0Ynh0ujqMafhgD6l(p2trbyIXF5Ni)6FbW53x75OZwGKdgEC0nQ3sahckXIePlK2zaJDElhPBgvI8dOCKvapemCyUclXSF93Le8876eyJkC8hkCCjW42Koy8Bd6vx6kPjOYGzSxvGzV)7SWazuhC0(zeUMuR7nKJL19gKYG2ZqqZJevBYpiimFrX5Ev26(0t(7dN8LfgVt45L)0j880(imoKrm7gYEFuXP5PF1C7aLuiaqYei8kgx603dS62bcJ6fFAInTl(0K4tZ6uBZAv21BoBE3WKCxVvxCqT0qztiXlOsgVaf4qYhHmbwIuDQdSdzzEGDqkXlqX9Qjl46CjDd8)ZtjF7)NNIKlAFapBA8wi4in7fGO42SRFQ0MD9tPZH2jvHWwb4SAl0rcvAIHMHOAzOzqWVS6hQwbFNyL(UoOmfURdsYN9KXkW1UOjhRNkaVFIXKg9eJHtRoHNPwSg1(0iV8H3QyF(dVvWV1wGFOxwZEgYHy8a()VHatgumctdUhc8pXqjrRvni3OI96gb2Rnlim7SYoFYvl6raL8uKcgQFyrseTpFEkUXditXnEaAoefA1QmyEJkGPB8bPJokm0v19gBADYVUP1roRfqwtRWTMAh66FhJr7XnYUq3QFGju0bhg4MC4xrAYHFfwKci)iGLLwa5NVLNAqj1yVM0QXETy(0RSSmYxzz6aak1hagIoUWMyKCxsJsUlIrqYdf648ovIqTXMwVUewpfMuhiow1sOM8hvSlMNYVZPVmVSu8TkwQklJBw3b38bOw0yGC(jMx6WPFzN4n1fWB(Aey8bTYxWpRSdELBwxhBgNFljeUIJpghucR8uFT7KhFqjUGvOjvGybwMxgFWPIp9OcOeqP2i5lGzeILk5LYQ)SYsz1FwWkqC5zRSkQj)X015Xit29oyiTsX8a(WwPvg7qpU3X641kfsAshdNJtOtrGf(DKS3akwrnqbJeInaelZ1x)1(uSA6RLfnBa8zwazNDEl5ejTXbVB5Rp4DtdHyttD)KuHjsMh5TejZJ8wuJ6f8DfGR282sCqqQz1xSUEVyW0SvOj5nunkq54TVOqkoEEwI2MeR)KLoC9NCmcSXoOOZASds8CPR5p(r4MakzDWdihlkwsHDzE88wJcHAnSj7GbiwbRGQ2K)jI5hqjpFTT5dNkgR)Gxb9ZFWRaqlzlTaHoWkZtM5(rLjZC)OOVND1zoS3rC4OJqPjNsGEIxqCAeuYLxkT6MusoA2oJLimn35R918jrUQ7REY4tH2fEulOCafBvnKNaaehGOXgvwMJnkL6PWcdg6uzjMy)s(qbLrFBBLTuf7tjN2Ws)oTHJWM3xaBbK(16oLFTKvHtHcOXPTq)rIZIyxqVf8SlHieTLe8ehoQ7Y2BwITlafeOJXIenkGcrTf6xeQSLnXKh(3l)YH)9L5aUNpEDN3wGau73EzCtafnbAzTPWKtAKkme14w8YYX2UvSR6Nt97SwDwvl4tEn(p90jL)0tNeltrNryqGQuk1vFMYVE1NjnnqxgYq2XH9iUAMX2skTptf3NpJomptTuflaH3(1S4M4E(NLT875FMcMh0GxGsBflkUDjAeGs4bwA(8beu2HTnxke3yRDWHr3Wi8R1DI3p3EqHOBhOHULm58kOPdDJs39QBCcZ8E9J14MAdtwMMByYuO9a6lif4P5ERMXEjL15LOi)g6F1aSEfwNdihVGIvydWuvGQ(VgV)rvY6Fu4yDX6JZKrfTWRBFY4UU9rXs59bQZ7Q2jFxogfvsSwlRmpL5inS37pHiBS)emlcfwlkF(DBxKyfsB8reL9GsQABLD4fQ)k5AVatHBx2fovDx4uX53HyoldjweGItjkchaOHcxXqKzafZDoAUteNVXUum87cy4hfiRi7Va)CKtj1vRu7gGYgacD7pmy(DOrMLWhlhFxNcP66EHiROjQ5hZRxqlNOVg)yTI)BAJ3wpMFB6yEkKJ9fhelFa22jo0uj(VL2K4)MhsxRqStizsdwdCgsImunlzpIgVLShAvpOtGl8HrIY)Kvd4tggW3mmnxyqXYNOnT2hvQYbq5d0C9zb4vEegprpuQxrY2bO47VCcNpbIosvtn)Ej7NGs5gGZyLFvvaKX(09099hzEk7GaUkl4KS1tESayvgt9revgt9rapzB(bqzwOiI(mLv5rm9V9fcFy6jZG2IJ(gxNOIeu20HH5xsglZVeTH2soI1llyQOYFkcz)4UAWACP2Sc)vaEZg88Gmi8ToOu6uVZptgW35Nrq)T73NYJwfymg3RYeDV061ggdOTZyp2mMLYKnRJsb6K)4rSC5QQk1ZjwUaL2lwIDiMFWdCxsVqGzNd9jtBCUkkPZD9K1jy3hEu55fPM5Xu1mpgHb1f66yasbQO3(uab77pf7wN31Rs0uAyMAJoUdizKSkSghrIMcOK50kjQnYptEMFeLj4i1tbqeBMk6PSAnuTfneEBztKUr425qMTR66Q9tPcnFQYj2Anj4J75SiEAbkMPnM24jvWzpjaNDpTSsmbLiWiNy3N8JJFFmoNmCYBIx1P2Yg1HEJXr2QzXSkOLNqQr6zqa(xKk(DIJ1GsBmDhwCq2GtddmaR6wDSylAKP3Ydh13jpvnS7N6)dX)0Bjs5EZ2Ue)tmE8TOrEFlBiEkL6UKXl1DXSMX1Grfq(13TKZLUxh7LIy1ecK5IWM8P)SsV(P)SKBsKIYCAcSW57xrpN)kL1mqxGS1wnMibkhOmEpmvluKy)aa1SXt81pxziw)ClNiaqSlwuCrRUK)zbYqsk6xttN0lGeGrJiHz8rJRkJh)uPTumcoKB9n5d8ZbvgIXoS0QXoCKYX6mKqRbkv5uaflRBM32oDXcpO02gfEMcCzm2OFFrz5QM)jXZjqbZdN7HEcZKXxtDQp)JGIH7Y5(8LFcrdWltH850QgxwxyDLo1U1qcUBoKqmoxtAKhzqB3CrXN6jtln6jthlRnlzZduQFPeUe1VW7EwzBQhqHK8aNjXkR7qCa(f(MRv5BUw0dNbH9nGKcOsaJwwvh8IKZuJlWmVAoaQf91uFiGpn(6IJqGwMcVq1b1NwlUsGGsBSgTsCwdvjoZSxy0qmx3kHkSvG92QGuThgRF7slx)2PTLUd944Jomz7JkCor7391I0O7JQvq2lwy7w(TApy3YrXb7MZrKNKNxCEp)fjjm)dlkzaTmhQGOYFAEXXfoXJ(VWnbuSQ7LIcjPiQnfwPXZPs1phjvpRwd9gWkWb6q7SeS1NHkrs3WcrfKXL(osJV03HkNt2kpfe3kbx)qsMoaLwXl33TOf2dz40CPzWn6f0H8fOHCknaXUmCwj1ajWTzts8dbLox5uXhXASikbHWQy(ixPxGYXVGKeWUpgHvWKspa)JjNIW6MCkOJs3tMqxb9vhsv9YrBe2WQBYIVjGgNsKr1OdokfDWPevonnKjtGDCS(x0)a39GshaTbMKQREK0Po00f(ZdnDAdHYdFCCO6IAjpqzoImhZCe0OzuvHS0bzYFf(aujmv)gAOJEJNkkStXsjgxHEWCf4Gj)CICo49RinLnLPknp5uz558QOsNwzJmFzCfA(0VcoF6ewvwyckVHR1AIzhxTbn(MP20fmbzjE33bXQkM58eBLGIdN2j7Yvq6K6coB5hVGZUmhcdao094nKAS(rvPOrjRHFc(dF57q(Wx(oyZvodtvMYerTCfVTUaEB6ZAIpToMu0KGs5eBqruOcWRmVREo8Uu5tz7kjk3H15K2ydFEPd3WNNuw37GbvvlPTgVKoOEGFWPZR3jgqNKZqzgNbBcfaGD8MNzNvejtBCB7vgLBBVL5Y4MlCpxc5QT3a6((Vt8fcuA13cv4wscSy4fI8JI5AtaZv5)l6pL8sEhbbXLaEK7PlOhqDWfMOeolqPTLWC5OkXY2lOKGN8P(5Ys6P(5u5fWyOO)ED1Sv5ZQzR0uTrkSnohFI4sMw50stt1gahT)qCSjiqysf7njTOBMu24aCCNFmzeVZpgv2tXLoQXvk(HbkLGFkT0tejzYZqhTZGuHdDa8VtX1RHIfP03Ozh)u)RYqEQ)vwnvCjggcVqZzXvls9B))l1gqG0wlRCqlOfu)8enlo1aAzUcKSYOOLQQeSmEJ)z5S(nGVV7RfVbahQGsSrRbGUpjoXGsCNlqM9tx5oiDftVbZMcDl6mS6nCt(q3c0cCZVP8H38BwMZlvwNc5dj57UdJsaVrMKkFmbbygcG9Z)ZuCWjGA3ypQ1P9SDwnmhJgAFcMPIJs5cfFMbLTjszYvxfnee4pqSW23FHs7((lS87xIuMG9ZZBksBpVPWB(WFJaRHgYMYFCRwdlGqmEaj3zGY42P4pqb3qRYZupTwFUp9pI(zBBxjTXHbci01EXYpV2lMQuiBVcvf8T6oPNvo8pPNLmx4WH3GCiv4mEgLZGQlXtlUmB7kWpRJMAR78tQmNFsm2l3rQSLMkLrW9n1XUgjSOJDn0wr1yLQoD24K81vwGxhSaBMJgglw4if5FQdO6gpWztfDOR1aH2vfrkJwwNCg3cfVZ5Se7rmxIt)9B7zUe)53Jh(hjnl9sqysB0TecrqPtrXqwGVpX1qOMZhXYM8mvXho8pn4r5ZNLE6jQkMQBsxVkSE9QWA935RWrn9oFfsRs1Hl10v6nt424ODh2xPJtbDstD0mzNukcl2KJbHsbUNASJOb58iSNQPERZr2pERZHuoB5nqiPZxYnb)bh8dkn4GFqUIub)5iu5R7KtN5f1zEXy1mNXxq(IZ4lqfpIQnjU4rQF7Rw0aS6Yj6UhlnJ4gBxcIhOsirOQqZVQkCl1g18WUr4k190QDb21SO6c81flqGIFS3aYRVkfs6tk1XfO0zQeQFZ5d1sb2dryYA2oJtLId1iHSJakM(lJQdq3jCfaE9DRmy7MTYdefS2sjEFcaZZ8FLBcOCkA0Bzq3qEq2Z6t3Z6l2RSvziD6QmiDlXPTPBBhV(P7zuC42UZZtftopsdNaxD)6mA)ygTrPMNQA(ERkERBLWBD6r15vdzV6WytO1)3ZvGbimNmHRKcicxE4UdxPsW2LW7bk5DSaq1wLXnEnTkoEnQtMrxwzIHwgDRn0KQEBkgOBJWanvgY187X3AiwUr57QFgCT0acoeIsssLKCNA9k(N1)zOlng5cqvjPk1gKsfbumcZEHa94QGTxkmvzflsuD7eHek5SfTXGshOY9hO9m2LGD)iv)3VCfaaLSqcBgfkqUmhF7Y2LNUX4rNkRLzZFowaE7phvs59vvOlRLRTQAFsAWAI0t4oX1MXU(8IoODber3o7WedBnDQhssnoOW9ug8oy5Kn)hvTF9OS9RgQaRVnxlhnXHJRSjJVBUnzc87ZQi7hrC47mEsnCNpjfUZPYy4ItWlv3UIwYFVuJVGsr1NW52x4aWdcrsD7INUGYciu2PaJC)UvvjS788LMSZZNAs705IuufliQUmR7eLzlOyXYmj9fbq2ugaqPY0BvqoEc6aRF7Bt263gzQiABpAzSyhOUNIGDAJd(vK(5GFfwXCFL4tv2CSorRX7A0WzqMDMABEaewGnmqxjEg1Dk6e9uOT1PvjGkykbDVrZPhGlQfq4klxCcUjNa18MX21AEz70VtfqhLbe6(xigismMuJtGYcxCOaIpxSDlumqly3BlLkCLcnCwrxltTPI7nxAOTTCmCyvzYHHYKBVDQSOTkgXT8G6nm7b)Qe3cDTHiuWuHyegzTm1R)jeJjV(NG2D6j0HS9Xw2Y5WHJmDITEws8M36zrt8jK7PHCGg8cukSQTzr(c0YjwlvEgXWAgtIebOLte0RDU86n(Y4hwN8d)W6OWF(EQA1enk3PdqzPAQgyL9S4kGn5DjrGf0YC2nO7oaD4rHrkeqj2Hw647GIz5PTuytIVwlYjSO7yiPehbLs4pCm3MVVz5vr5BqVzQ3qJuj9gDQjv4gVdEaf1Zb(Ku605Ca27G2(AU8VORq69l6kOiXXEwlXBpcW2w0KVSfs11P3trwEUfssd2a1KPK8lPEO8LiVyNw1hbTG9FjwZDQb3Utk56tNlQqg8lGx0lSKmKOiS()eNtkqOneO2LVgEsQx0QezOVSUH8LXjz7zkz2swXlJeB9CuobYUA0SOrlkYEPnQvuiaQGrQWi8EDxbwLuyujERlroqFRlHywrp3B8D8X4(LCLbkXSwfx)LfopxvNZb08PDGA5c)1FekR)fffgpVOW45zw9sb5OGLxLi(KLRIcOXrX4(tjkPVFkHDZoDnV9Q4MakLCdj7fY9mfn)a3c14dqL16PTqFp)ag2DVuKJHhWltXhUmGp872b5OpLtpzuuyb3pblyQqYQOdvU5mtKt4QSKs64aFCDL9X5c)Da7OmfMCORvpnUwPGJZmKReCPOGgTD1UX2FtEFFaarbJFdqJ9sZQxjY7xf0U)6iESf74XrZ44Iy25i1WpOuJwAFuzuA5DCqt)Osc1bL0njHSLsjHCL7CYcLMCUh5gVgPwCafnEMDybxfSK6ydw5nPQKfc0ulRBYo6PJt0PtQDPEQSl4PY(wMhDDjXYgU8gzaAmfn5yhkU(s2MCjYaT8XD3CAYNUcxzihEevpNKQ65KIns(EJ9EITEUk)(5w(4Y6Etu8Sj1E3GCVXaLgYg8gWfm7ZJQCmUMuy4kYKRHpKmKn8HQMbpwLaVpmPpGSpmPpqmSY9PbWAFVdRFaMId90afyrz2MB0XKaYdkRMRqbOifYEl3btaFHpm5vjnj5vrYUz077aBoH)9rRr(9rRH0YhhVoUOjYwD9s(SYfyduMHMofXqjfxrLYO6fLRQiOSU7QUlsr3U4uNH43bOewilh347Q4u)2JjUk(ThJCLaNGdvs8031kiDQJDrYhESlQmFXQOqjXmhKVpwIvNup4ILg9GlMMalZZ1gUXq22IltQuVICf7bL8ZKZwAtwX3uVuVLcq9T(m8LKf(z66Nhhx8hNO8hM)vqlNOVw8cIUeVNGyMhuAv5uDDBDHcthOuYYZKjmOGc8ECncAJtrq70R(jkOIHMAhqCThuUNRQW4QREjDbGY1pIR4BEJajUyazQ)WjjBO)WjrcyPt8nKsHdu4gaLzBsiwx41KqUSzGsZgwBhFV1A2gUrR1fqTTlb0gucIlfDEUqz5LZ5)jKLZ5)jyTeWMi(Fyc1b4camU5xDPxwxQ3vM7PExc49tZDGMsFdoL(tRDx3qUciwSpbWZSdSJaoR(voS(FpCyHf4CKwBBY9gg0YC2z8QuQJwsaFtDiX8oOusaO6YrayO5lCVQvP9wl51aFGz2f8n1ALSvNFhdVaeYdHmUoW)im780ctj3pwg(C)yYCvixwY6TYk1Zl3VsqPc7YzaO3WSnFIiAlEc5USbkznNylJDfJt3MFGMSu5zrau0Uz3EU8urgMv8vhqphi0UkWm18zKigdk1Rewm6zGGscAE6w0f7I6Nlqqf(5ciFZSOB1PK640gN6NtMyN6NJnfsXbIcq1sWhRz534OAvzF0BIorVk5evJPX(nXNLEzWefZsjaQiyNXfkwQxB1Ys61wnPGblDU28I1GhfKefxws6fdz6AzTXUfJTQEJRGUuF(csV95PxNHtlgPD1q8o2CKU6yZPmN2fmiCogn)qurY)3itklDszHZlkrlYT7VOFo5bcypY1Qeunzvvs0KXlQNLV4KO4EqWwelVYgJcDy)NjTzThEWUl5ssbkfGiXaCrtohjYAFMA8qNjjF1aheoPc9NFBbusGKd0sPtE5)tI2Ol)FcyVHDbOEuqu(rKWpdkuM0qFHEXzvnXipSy1BKhgQP6W3NpPsN6jKhEcqPIk1nCL0DWVyK71V4PORXtHwg7J)BVPynduw8JJU2eUu5PnUib3dOKvh(wqhN5akHjJusFejoMcH5ymeMQpJwif1G)gPrkwRJryTonUr8d6XhImxln5KLeFdACw4)1YLbeuSv0QTRuqkPtSV)gUPGs9w0vzzy7k5fPU6LDrqRO766MNmcx38OWXLpaY2agvfGljNJGQauIDRI614uJ9SspaknWsncAk3U6OW4CIsIjaTSCtYYQrdhC(s(URFoCsiaHkiDyqiFCC4o6IK()OlcNKuzPvv8dQFAC(raHaIcJ7WtXZIxxnR12rZu(Qy)xgXoQO1s6ibsf0YCWVO7VpF32HxNu6lJZz1EuEI9aEIr5IlIeUR8U4Ci5Qxakg)U89GlH28T8XytcRmOS(EQASC8MyLLSt5nAauAxzcXKOrx52fAC)IPsqzEeZw5R3HF)mIDPgcQFg6P6miRPsk0MqPnSBj7ZGsbunmWZSOVjvt7YA8hOHF8hComJJpxhSaRSRRVUFvJ7)Meucx6wjmNJpahrpmeDt(FN6yIvmqlZH2tY3fT4BilxedSn(6Fc5wc9exhV217ug1JvEbLUn5UqakBwniGUmcKd)s9o6l1jVX2pnz(V9tJ0xrfPpa1hQxaYTi22bfhGTdGzYZ1rCO4M0)PWjmP)tYWg(j6QmWfNfZgvBlYnweu1(rqXc9r1GoBDfqGKRbnOKbn(EizLP4cate2(gPFYqOuFYGhr1iDOlLUyx0QSchzQNtdH9Z9fq)CgTKzqFB26pNcyk38zJHDN8cNLmNVWzr3ONm29hQLk)ZkPAau6UNqxVYMSkKrtLyY5iXvhui9N4e4HDlYdfdOL56D1LV59hxmhmwJQ2BnKAVZQNC0fxkGVOGa8gFWPZvc7Tu8AgJpn5BgFA4BMBLnMMakVmom8GM9d88hqExNQzNckzqJ9LytQr4nzsQRUiPBNU2TtNweNj)36tf17JkJl(XFOGa9i7WeiF1XZ5PGwN3NVCCqxNywYsLwKzbfZH1iJN6u44KtHNzLLrdWQqU(CJVTe0B3aRqA6C4iaHcujNXkIB1Ibox7s)dc30s)dyawA6KNTCpEaLpjDYeHNA8zQd7mPL5zZ)T)f5wrdkAmFBTLRdFI3r8YfuWyT08aKewvr3RHpRaWh0Y8BEro7SovDhB6ugiqJ22R9eLKQckz7Ilbx20vunNWtMBwYSlOL5BgUK9S4QyMntiRenXXJNoELuJ7nRQtOxMRPvT6KUTYnKf0LKo1llVqrGsceng6oIwCdDZ5aGhnLVp1oKOwbkA7mBRemfNXpVtgZfdqyoz5)nnI0Abtm(uJzFsnMkdmgKb2y7fgYYkWIuVYiLsTBjrpGskqOxAlo54DhkPwXy)Awq3)uIbev7jOM7ob2C3s8baDxTEiYfXoo(S1zYSPzsA(GC27uoiN9oLckDyNHzRKnAjB67rngShymyZXwJIERTQ9bLY3eug0H(ozecnWv5p8gguwpByqAUfxG1vxxcPExfq37EzcWes5(eVndgpKgEGh6drHqcw9kqbLN(P6QxyPaTckJX1z(4ZDIAd6LclR6tEVCfal5Z63OHN93CRXAd2JI8CpNz1MIxr0JmtTl8rLpzHpkj5PVQe2XL4IAiF8paTD)PK)McKE85u5VTFTD7)deFCASxnc37nf93gv2ghs3ghI(2pj3UvRPrz1SBXDZU9qfSdxUI2w9J5(zPRHZIGYeTgAqDTS(zPBCZkEJl12KIuduogK2k2hE8oQUPEuYnAoowuQ6T7lktQghtBWXOD9Pwfatn1vmgZA)Q3MOu6REBL57bC)UwI3oDsoKtP1KQAPAezmqPeEkxEN(1IZk1ruKmhHqYm3vmOvro(h(uzX8rHJI(z5cgb)BxcpXoFn4RNpf81z((4XDRAzTvxTAOcQLz5TCCJQzbUEPswJKpbqlhxAxM9ANzqph6PAJNCD2Q4DyNTIUyzE82JuRjPtAipbvGsFV(2ifhXB67lYjZS4VsYTFwOXVQKc(1LGXdkPil2bv6bzRsT0w)S4sxde665YHFM2udlM2yBAuS2wnSaFMmH0LtooAS14ERQIs6Ha7SpECxTrrpYXsm(UWsxTLl2rppDNL2qs)(SZ2quUus(k6nL5vgUmNmc61NGcMFvzY9zLOgbkXLphHl9mvU0ZmMlTUjlHpd04Wv)6Ag7E9JWbe11jhNRM40RB8cAF)cFykImCTYPrhpDDtshJjDMXU98MINqGY59WBaFFyBnYeGXFwHO8NjiktloaSWniPUVetLPEu5XBbukp5uEzOAGpiNySQUjzQJRzSANFSEtz)X3gfXL4lTMg7OAhw8KauwDAvpIpo56toftTHVRWaUb6nj94k4SEgYbsxj)sVTMXK3U8Xf62vq5rYpiDTNIuQCGY9IDG8(x0I3a01ItGWu)LXA3bbTbgtDD57QDtbvWPW1Usbxklh86B)QI89tX5fgmh0UOJjjizpsurZWj4xkbiE9CpIEtqj9CTN1NxnxM)adm)ESc0Oumx5j7cu2yu)f1lpx13ROKNSuPaGk1Gbff4QV69jNZhvD(KUuAZQLIKfix9f3RzhRC(quMD7O26Ll(dOSkfar1PsglJEEIsNACTI0gNWTmfjznKf2QVa(Jk5whuWzEPHuTDqVdd859VCC5u4xoopmujVss8XaFQu(iBt4maLSh5KFqUGaIYJ2DQrn6oxnFn1SOBaMtCAo32JOF7Ju5jKO6QQTo9LkRU(jqD6JTkZkXSXN)259cqlF85FBL5DHrPG01vJ8YWakj9lL3c3lzkHgYAFEd9IP(g0ftDQsibyEUOlolatRpZGZ7lskiixMQ3K5oabIq)E(pmn5pahb2yB8TjVnO(wSlx7IuOsl6P4P6q2U28DdW3Bi7sujwipkVZtthW8Uk6ytFwrMi69KZrVinZ5rOAfH8jfqgZkjE2yu9ThA0Vv1Oh6POTnZtN4vLNefqPZv4)ya9kdJ5A3qLmurWHsjDQ3rUJkGIUjYV3kXMR2huEmGaLkuartWYHnH4hEZVUeivqjTNpaFAVA9ACSA6ACKKB2b0OhCak6btHUhUCXCwLSr9MZv2wHHX1Ezwa0k(p0F)E5hMuqqNLI7SKkuZKZMcqazyIeZ8nxSwIA1UORvpeUwAsrMORF7pRKGYNLwh0ZfyvzN0y8wLoCCyrn)0Ro()CKWSIE8x)iVHai6JqVvaZ84UkBdvkWHGsx)zX3GAqimrSX5QknLBs3VUj6H9B6Cq24qzECxd76MKu8aGgR5ET6njETuL1DgV3hMJgSdgPKNw1fEcRUh90oqxIepRcfcR61jzQt7bKusmnCYYV(Nz5B7)8xULBOMmbGs6vUazmFLlGyNP4YRWn8PsaHsAeZQ(XKIEbu6jaRQ6SnXVsapdk1bGrTqE9XByc3w9DiwLaL4pQ8cH2Dy(OeWymx9bjCUo0nSLua7e59rYniphmGs1oPvqF0vSEqFbBF6VLCSLMENUMzdf9Zr3qrxkhOG60hFn2aQY)xP)p2)lA25SCiyJnmQYOwG5sSxzyH5dFu94h36fxAEdBVk(UuuBnsccbfsq8lAD)HUvEpCtTzvcBZRNXzceMaUu0dK2pvM2GIHC2q(lVJDgjqj0n0MEuxRC)8m(xK4EbkgQyWzvUHnP03AJuC8L6X2PabGMY0voQw7JkpV1QDZA7Usfxu1vp7TEC5NFRhNuKsV0DCjZcxIlQvvHXdk5Ge0Y07FjvFuMvQ)6Apr1MYjoo9cvGbEGqnrB3Qwy(36Mzbi)aZvmOFoPYAOICQxFxHJQ2hCtI5VhKEiPMrdvQaN29YIZpjO41wwUVqGYrdJkwOIvlTDb6l26fqPb9072NRjdbvD)rxvNK7vE0SaLA0eHZSWqnuk)sfO1V8RtkkZLVe0CXgUL3xJA8YPcCCs7Ahk07NEMIRsjZRCrQO0f9(ikTWipftDh3Gmq3XnGMLo(Pi54EUV5j(F4EfWe)H7LsjavMO(E0(YzL2Wum5dkDiQ2xMqTeu3KLcNbuQjnmI1q2EtWtH0gfKl5iOCPUM41LkZguArYtC)(5K5bLK6fRW43QLC9VDHKY3zX)TniLseO0FRd(e(JjxRjqPRhjvIE5IlcgJM)gYh083GCfKWv6iEsOp8m14(Jupj4hc5Q9KaToWAvaHrAJ38)s6L38)Q6ajjsljSKNNjqjlO(buC4XzVN(OkAK5QKfFMRIvHw5YV0P1a5jqUPEP)b5O6LO7yZPt1W(G0dxZedS01C5YC4AUCILVsKc4oKqddl6Yg3U1hP8Dtps5Zu4QYOCv0Jd)Plr93XRQhHIu)MJjZHFZXyNbh0hQ1Qu7XgVRY09Uxe)a15sqNwAobdrn)wrraOu4v57vvLinBCH6BE6fMJVvAS4q3dcWusgHUj9D((MwEz(YatX8WKlVSaoN5YA6k3I0QRCl09bmOuCg8xl9)ri0BP82B2kmWIbatfp2)V!BBF"
                    local profileData, errorMessage = BBF.OldImportProfile(importString, "auraBlacklist")
                    if errorMessage then
                        BBF.Print(L["Print_Error_Importing_Blacklist"] .. " " .. tostring(errorMessage))
                        return
                    end
                    BBF.DeepMergeTables(BetterBlizzFramesDB.auraBlacklist, profileData)
                    if BBF.auraBlacklistRefresh then
                        BBF.auraBlacklistRefresh()
                    end
                    BBF.RefreshAllAuraFrames()
                    Settings.OpenToCategory(BBF.aurasCategoryID)
                end,
            },
            { text = L["No"] },
        },
    }
end

local AURA_RESET_EXTRA_KEYS = {
    "auraSortMethod",
    "playerAuraSortMethod",
    "prdAuraAlign",
    "auraImportantGlowColor",
    "auraWhitelistImportantGlowColor",
    "auraEnlargedGlowColor",
    "auraDefensiveGlowColor",
    "auraCCGlowColor",
    "auraPandemicGlowColor",
    "purgeTextureColorRGB",
    "auraTimerBaseColor",
    "auraToggleIconTexture",
    "toggleIconPosition",
    "hiddenIconDirection",
    "playerBuffsCollapsed",
}

local AURA_RESET_PRESERVED_KEYS = {
    playerAuraFiltering = true,
}

function BBF.ResetAuraSettings()
    local category = BBF.aurasSubCategory
    local db = BetterBlizzFramesDB

    for _, data in ipairs(checkBoxList) do
        local dbKey = data.checkbox.dbKey
        local boxCategory, popupFrom = SearchCategoryOf(data.checkbox)
        if boxCategory == category and not popupFrom and dbKey and not AURA_RESET_PRESERVED_KEYS[dbKey] then
            db[dbKey] = nil
        end
    end

    for _, data in ipairs(sliderList) do
        local sliderCategory, popupFrom = SearchCategoryOf(data.slider)
        if sliderCategory == category and not popupFrom and data.element and not AURA_RESET_PRESERVED_KEYS[data.element] then
            db[data.element] = nil
        end
    end

    for _, key in ipairs(AURA_RESET_EXTRA_KEYS) do
        if not AURA_RESET_PRESERVED_KEYS[key] then
            db[key] = nil
        end
    end

    db.reopenOptions = true
    ReloadUI()
end

BBF.popupBuilders["BBF_CONFIRM_RESET_AURA_SETTINGS"] = function()
    return {
        text = L["Popup_Confirm_Reset_Aura_Settings"],
        buttons = {
            {
                text = L["Yes"],
                onClick = function()
                    BBF.ResetAuraSettings()
                end,
            },
            { text = L["No"] },
        },
    }
end

------------------------------------------------------------
-- GUI Creation Functions
------------------------------------------------------------
local function CheckAndToggleCheckboxes(frame, alpha)
    for i = 1, frame:GetNumChildren() do
        local child = select(i, frame:GetChildren())
        if child and (child:GetObjectType() == "CheckButton" or child:GetObjectType() == "Slider" or child:GetObjectType() == "Button") then
            if frame:GetChecked() then
                child:Enable()
                child:SetAlpha(1)
            else
                child:Disable()
                child:SetAlpha(alpha or 0.5)
            end
        end

        -- Check if the child has children and if it's a CheckButton or Slider
        for j = 1, child:GetNumChildren() do
            local childOfChild = select(j, child:GetChildren())
            if childOfChild and (childOfChild:GetObjectType() == "CheckButton" or childOfChild:GetObjectType() == "Slider" or childOfChild:GetObjectType() == "Button") then
                if child.GetChecked and child:GetChecked() and frame.GetChecked and frame:GetChecked() then
                    childOfChild:Enable()
                    childOfChild:SetAlpha(1)
                else
                    childOfChild:Disable()
                    childOfChild:SetAlpha(0.5)
                end
            end
        end
    end
end

local function DisableElement(element)
    element:Disable()
    element:SetAlpha(0.5)
end

local function EnableElement(element)
    element:Enable()
    element:SetAlpha(1)
end

local function CreateBorderBox(anchor)
    local contentFrame = anchor:GetParent()
    local texture = contentFrame:CreateTexture(nil, "BACKGROUND")
    texture:SetAtlas("UI-Frame-Neutral-PortraitWiderDisable")
    texture:SetDesaturated(true)
    texture:SetRotation(math.rad(90))
    texture:SetSize(295, 163)
    texture:SetPoint("CENTER", anchor, "CENTER", 0, -95)
    return texture
end

local function FormatClassName(classTag)
    local classMap = {
        DEATHKNIGHT = L["Class_Death_Knight"],
        DEMONHUNTER = L["Class_Demon_Hunter"],
        DRUID = L["Class_Druid"],
        EVOKER = L["Class_Evoker"],
        HUNTER = L["Class_Hunter"],
        MAGE = L["Class_Mage"],
        MONK = L["Class_Monk"],
        PALADIN = L["Class_Paladin"],
        PRIEST = L["Class_Priest"],
        ROGUE = L["Class_Rogue"],
        SHAMAN = L["Class_Shaman"],
        WARLOCK = L["Class_Warlock"],
        WARRIOR = L["Class_Warrior"],
    }

    return classMap[classTag] or (classTag:sub(1, 1):upper() .. classTag:sub(2):lower())
end

--[[
-- dark grey with dark bg
border:SetBackdrop({
    bgFile = "Interface\\Buttons\\UI-SliderBar-Background",
    edgeFile = "Interface\\Buttons\\UI-SliderBar-Border",
    tile = true,
    tileEdge = true,
    tileSize = 12,
    edgeSize = 12,
    insets = { left = 5, right = 5, top = 9, bottom = 9 },
})

]]

--[[
-- clean dark fancy
border:SetBackdrop({
    bgFile = "Interface\\FriendsFrame\\UI-Toast-Background",
    edgeFile = "Interface\\FriendsFrame\\UI-Toast-Border",
    tile = true,
    tileEdge = true,
    tileSize = 12,
    edgeSize = 12,
    insets = { left = 5, right = 5, top = 5, bottom = 5 },
})

]]

-- Function to update the icon texture
local function UpdateIconTexture(editBox, textureFrame)
    local iconID = tonumber(editBox:GetText())
    if iconID then
        textureFrame:SetTexture(iconID)
    end
end

local function CreateIconChangeWindow()
    local window = CreateFrame("Frame", "IconChangeWindow", UIParent, "DefaultPanelFlatTemplate")
    window:SetSize(300, 180)
    window:SetPoint("CENTER")
    window:SetFrameStrata("FULLSCREEN_DIALOG")
    BBF.TrackPopup(window)
    window:SetFrameLevel(550)
    window:SetIgnoreParentAlpha(true)
    window:SetTitle(L["Icon"])
    window:EnableMouse(true)
    window:SetMovable(true)
    window:SetClampedToScreen(true)
    window:RegisterForDrag("LeftButton")
    window:SetScript("OnDragStart", function(self) self:StartMoving() end)
    window:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
    window:Hide()

    window.closeButton = CreateFrame("Button", nil, window, "UIPanelCloseButton")
    window.closeButton:SetFrameLevel((window.TitleContainer or window):GetFrameLevel() + 10)
    window.closeButton:SetPoint("TOPRIGHT", window, "TOPRIGHT", 0, 0)
    window.closeButton:SetScript("OnClick", function()
        window:Hide()
    end)

    window.bg = window:CreateTexture(nil, "BACKGROUND")
    window.bg:SetPoint("TOPLEFT", window, "TOPLEFT", 7, -3)
    window.bg:SetPoint("BOTTOMRIGHT", window, "BOTTOMRIGHT", -3, 3)
    window.bg:SetColorTexture(0.08, 0.08, 0.08, 1)

    -- Edit box
    local editBox = CreateFrame("EditBox", nil, window, "InputBoxTemplate")
    editBox:SetSize(150, 20)
    editBox:SetPoint("CENTER", window, "CENTER", 20, 10)

    -- Text above the icon
    local text = window:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    text:SetPoint("BOTTOM", editBox, "TOP", -10, 15)
    text:SetText(L["Enter_New_Icon_ID"])

    -- Icon texture frame
    local textureFrame = window:CreateTexture(nil, "ARTWORK")
    textureFrame:SetSize(50, 50)  -- Enlarged icon
    textureFrame:SetPoint("RIGHT", editBox, "LEFT", -10, 0)
    textureFrame:SetTexture(BetterBlizzFramesDB.auraToggleIconTexture)

    -- Text for finding icon IDs
    local findIconText = window:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    findIconText:SetPoint("CENTER", window, "CENTER", 0, -40)
    findIconText:SetText(L["Find_Icon_IDs"])

    -- OK button
    local okButton = CreateFrame("Button", nil, window, "UIPanelButtonTemplate")
    okButton:SetSize(60, 20)
    okButton:SetPoint("BOTTOM", window, "BOTTOM", 30, 10)
    okButton:SetText(L["Yes"])
    okButton:SetScript("OnClick", function()
        local newIconID = tonumber(editBox:GetText())
        if newIconID then
            BetterBlizzFramesDB.auraToggleIconTexture = newIconID
            if ToggleHiddenAurasButton then
                ToggleHiddenAurasButton.Icon:SetTexture(newIconID)
            end
        end
        window:Hide()
    end)

    local resetButton = CreateFrame("Button", nil, window, "UIPanelButtonTemplate")
    resetButton:SetSize(60, 20)
    resetButton:SetPoint("BOTTOM", window, "BOTTOM", -30, 10)
    resetButton:SetText(L["Default"])
    resetButton:SetScript("OnClick", function()
        BetterBlizzFramesDB.auraToggleIconTexture = 134430
        if ToggleHiddenAurasButton then
            ToggleHiddenAurasButton.Icon:SetTexture(134430)
        end
        textureFrame:SetTexture(134430)
        editBox:SetText(134430)
    end)

    editBox:SetScript("OnTextChanged", function()
        UpdateIconTexture(editBox, textureFrame)
    end)

    editBox:SetScript("OnEnterPressed", function()
        local newIconID = tonumber(editBox:GetText())
        if newIconID then
            BetterBlizzFramesDB.auraToggleIconTexture = newIconID
            if ToggleHiddenAurasButton then
                ToggleHiddenAurasButton.Icon:SetTexture(newIconID)
            end
        end
        window:Hide()
    end)

    editBox:SetScript("OnEscapePressed", function(self)
        self:ClearFocus()
        window:Hide()
    end)

    window.editBox = editBox
    return window
end



local function CreateBorderedFrame(point, width, height, xPos, yPos, parent)
    local border = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    border:SetBackdrop({
        bgFile = "Interface\\FriendsFrame\\UI-Toast-Background",
        edgeFile = "Interface\\FriendsFrame\\UI-Toast-Border",
        tile = true,
        tileEdge = true,
        tileSize = 10,
        edgeSize = 10,
        insets = { left = 5, right = 5, top = 5, bottom = 5 },
    })
    border:SetBackdropColor(1, 1, 1, 0.4)
    border:SetFrameLevel(1)
    border:SetSize(width, height)
    border:SetPoint("CENTER", point, "CENTER", xPos, yPos)

    return border
end

local function SliderRightClick(slider, onRightClick, holder)
    local function OnMouseDown(_, button)
        if button == "RightButton" then
            onRightClick()
        end
    end
    if not slider.SetPassThroughButtons then
        slider:HookScript("OnMouseDown", OnMouseDown)
        return
    end
    if InCombatLockdown() then
        local waiter = CreateFrame("Frame")
        waiter:RegisterEvent("PLAYER_REGEN_ENABLED")
        waiter:SetScript("OnEvent", function(self)
            self:UnregisterAllEvents()
            SliderRightClick(slider, onRightClick, holder)
        end)
        return
    end
    slider:SetPassThroughButtons("RightButton")
    if holder then
        holder:HookScript("OnMouseDown", OnMouseDown)
        if holder.Back then holder.Back:SetPassThroughButtons("RightButton") end
        if holder.Forward then holder.Forward:SetPassThroughButtons("RightButton") end
        return
    end
    slider:SetFrameLevel(slider:GetFrameLevel() + 2)
    local catcher = CreateFrame("Frame", nil, slider:GetParent())
    catcher:SetAllPoints(slider)
    catcher:SetFrameLevel(slider:GetFrameLevel() - 1)
    catcher:EnableMouse(true)
    catcher:SetScript("OnMouseDown", OnMouseDown)
    catcher:SetShown(slider:IsShown())
    slider:HookScript("OnShow", function() catcher:Show() end)
    slider:HookScript("OnHide", function() catcher:Hide() end)
end

local function CreateSlider(parent, label, minValue, maxValue, stepValue, element, axis, sliderWidth)
    local slider = CreateFrame("Slider", nil, parent, "OptionsSliderTemplate")
    slider:SetOrientation('HORIZONTAL')
    slider:SetMinMaxValues(minValue, maxValue)
    slider.bbfStep = stepValue

    slider.Text:SetFontObject(GameFontHighlightSmall)
    slider.Text:SetTextColor(1, 0.81, 0, 1)
    slider.Text:SetFont(fontSmall, 11)

    slider.Low:SetText(" ")
    slider.High:SetText(" ")

    table.insert(sliderList, {
        slider = slider,
        label = label,
        element = element
    })

    if sliderWidth then
        slider:SetWidth(sliderWidth)
    end

    local allowsNegative = axis == "X" or axis == "Y" or minValue < 0

    local function UpdateSliderRange(newValue, minValue, maxValue)
        newValue = tonumber(newValue) -- Convert newValue to a number

        if allowsNegative and (newValue < minValue or newValue > maxValue) then
            -- For X or Y axis: extend the range by ±30
            local newMinValue = math.min(newValue - 30, minValue)
            local newMaxValue = math.max(newValue + 30, maxValue)
            slider:SetMinMaxValues(newMinValue, newMaxValue)
        elseif newValue < minValue or newValue > maxValue then
            -- For other sliders: adjust the range, ensuring it never goes below a specified minimum (e.g., 0)
            local nonAxisRangeExtension = 2
            local newMinValue = math.max(newValue - nonAxisRangeExtension, 0.1)  -- Prevent going below 0.1
            local newMaxValue = math.max(newValue + nonAxisRangeExtension, maxValue)
            slider:SetMinMaxValues(newMinValue, newMaxValue)
        end
    end

    local function SetSliderValue()
        if BBF.variablesLoaded then
            local initialValue = tonumber(BetterBlizzFramesDB[element]) or 1 -- Convert to number

            if initialValue then
                local currentMin, currentMax = slider:GetMinMaxValues() -- Fetch the latest min and max values

                -- Check if the initial value is outside the current range and update range if necessary
                UpdateSliderRange(initialValue, currentMin, currentMax)

                slider:SetValue(initialValue) -- Set the initial value
                local textValue = initialValue % 1 == 0 and tostring(math.floor(initialValue)) or string.format("%.2f", initialValue)
                slider.Text:SetText(label ~= "" and (label .. ": " .. textValue) or textValue)
            end
        else
            C_Timer.After(0.1, SetSliderValue)
        end
    end

    SetSliderValue()

    if parent:GetObjectType() == "CheckButton" and parent:GetChecked() == false then
        slider:Disable()
        slider:SetAlpha(0.5)
    else
        if parent:GetObjectType() == "CheckButton" and parent:IsEnabled() then
            slider:Enable()
            slider:SetAlpha(1)
        elseif parent:GetObjectType() ~= "CheckButton" then
            slider:Enable()
            slider:SetAlpha(1)
        end
    end

    -- Create Input Box on Right Click
    local editBox = CreateFrame("EditBox", nil, slider, "InputBoxTemplate")
    editBox:SetAutoFocus(false)
    editBox:SetWidth(50) -- Set the width of the EditBox
    editBox:SetHeight(20) -- Set the height of the EditBox
    editBox:SetMultiLine(false)
    editBox:SetPoint("CENTER", slider, "CENTER", 0, 0) -- Position it to the right of the slider
    editBox:SetFrameStrata("TOOLTIP") -- Ensure it appears above other UI elements
    editBox:SetFixedFrameStrata(true)
    editBox:Hide()
    editBox:SetFontObject(GameFontHighlightSmall)

    -- Function to handle the entered value and update the slider
    local function HandleEditBoxInput()
        local inputValue = tonumber(editBox:GetText())
        if inputValue then
            -- Check if it's a non-axis slider and inputValue is <= 0
            if not allowsNegative and inputValue <= 0 then
                inputValue = 0.1  -- Set to minimum allowed value for non-axis sliders
            end
            if slider.integerOnly then
                inputValue = math.max(1, math.floor(inputValue))
            end

            local currentMin, currentMax = slider:GetMinMaxValues()
            if inputValue < currentMin or inputValue > currentMax then
                UpdateSliderRange(inputValue, currentMin, currentMax)
            end

            slider:SetValue(inputValue)
            BetterBlizzFramesDB[element] = inputValue
        end
        editBox:Hide()
    end


    editBox:SetScript("OnEnterPressed", HandleEditBoxInput)

    SliderRightClick(slider, function()
        editBox:Show()
        editBox:SetFocus()
    end)

    slider:SetScript("OnMouseWheel", function(slider, delta)
        if IsShiftKeyDown() then
            local currentVal = slider:GetValue()
            if delta > 0 then
                slider:SetValue(currentVal + stepValue)
            else
                slider:SetValue(currentVal - stepValue)
            end
        end
    end)

    slider:SetScript("OnValueChanged", function(self, value)
        if self:IsDraggingThumb() then
            local low = self:GetMinMaxValues()
            local snapped = low + math.floor((value - low) / stepValue + 0.5) * stepValue
            snapped = math.floor(snapped * 10000 + 0.5) / 10000
            if math.abs(snapped - value) > 0.0001 then
                self:SetValue(snapped)
                return
            end
            value = snapped
        end
        if not BetterBlizzFramesDB.wasOnLoadingScreen then
            local textValue = value % 1 == 0 and tostring(math.floor(value)) or string.format("%.2f", value)
            self.Text:SetText(label ~= "" and (label .. ": " .. textValue) or textValue)
            --if not BBF.checkCombatAndWarn() then
                -- Update the X or Y position based on the axis
                if axis == "X" then
                    BetterBlizzFramesDB[element .. "XPos"] = value
                elseif axis == "Y" then
                    BetterBlizzFramesDB[element .. "YPos"] = value
                elseif axis == "Alpha" then
                    BetterBlizzFramesDB[element .. "Alpha"] = value
                elseif axis == "Height" then
                    BetterBlizzFramesDB[element .. "Height"] = value
                end

                if not axis then
                    if not string.match(element, "Scale$") then
                        BetterBlizzFramesDB[element .. "Scale"] = value
                    else
                        BetterBlizzFramesDB[element] = value
                    end
                end

                local xPos = BetterBlizzFramesDB[element .. "XPos"] or 0
                local yPos = BetterBlizzFramesDB[element .. "YPos"] or 0
                local anchorPoint = BetterBlizzFramesDB[element .. "Anchor"] or "CENTER"

                --If no frames are present still adjust values
                if element == "targetToTXPos" then
                    BetterBlizzFramesDB.targetToTXPos = value
                    if not BBF.checkCombatAndWarn() then
                        BBF.MoveToTFrames()
                    end
                elseif element == "targetToTYPos" then
                    BetterBlizzFramesDB.targetToTYPos = value
                    if not BBF.checkCombatAndWarn() then
                        BBF.MoveToTFrames()
                    end
                elseif element == "targetToTScale" then
                    BetterBlizzFramesDB.targetToTScale = value
                    if not BBF.checkCombatAndWarn() then
                        BBF.MoveToTFrames()
                    end
                elseif element == "focusToTScale" then
                    BetterBlizzFramesDB.focusToTScale = value
                    if not BBF.checkCombatAndWarn() then
                        BBF.MoveToTFrames()
                    end
                elseif element == "focusToTXPos" then
                    BetterBlizzFramesDB.focusToTXPos = value
                    if not BBF.checkCombatAndWarn() then
                        BBF.MoveToTFrames()
                    end
                elseif element == "focusToTYPos" then
                    BetterBlizzFramesDB.focusToTYPos = value
                    if not BBF.checkCombatAndWarn() then
                        BBF.MoveToTFrames()
                    end
                elseif element == "partyFrameRangeAlpha" then
                    BetterBlizzFramesDB.partyFrameRangeAlpha = value
                    BBF.HookAndUpdatePartyFrameRangeAlpha(true)
                elseif element == "darkModeColor" then
                    BetterBlizzFramesDB.darkModeColor = value
                    if not BBF.checkCombatAndWarn() then
                        BBF.DarkmodeFrames()
                    end
                elseif element == "darkModeColorElite" then
                    BetterBlizzFramesDB.darkModeColorElite = value
                    if not BBF.checkCombatAndWarn() then
                        BBF.DarkmodeFrames(true)
                    end
                elseif element == "targetAndFocusAuraOffsetX" then
                    BetterBlizzFramesDB.targetAndFocusAuraOffsetX = value
                    BBF.RefreshAllAuraFrames()
                elseif element == "targetAndFocusAuraOffsetY" then
                    BetterBlizzFramesDB.targetAndFocusAuraOffsetY = value
                    BBF.RefreshAllAuraFrames()
                elseif element == "targetAndFocusAuraScale" then
                    BetterBlizzFramesDB.targetAndFocusAuraScale = value
                    BBF.RefreshAllAuraFrames()
                elseif element == "prdAuraScale" or element == "prdAuraXPos" or element == "prdAuraYPos"
                    or element == "prdAuraRowAmount" or element == "prdAuraLimit"
                    or element == "auraShortDuration" then
                    BetterBlizzFramesDB[element] = value
                    BBF.RefreshAllAuraFrames()
                elseif element == "targetAndFocusHorizontalGap" then
                    BetterBlizzFramesDB.targetAndFocusHorizontalGap = value
                    BBF.RefreshAllAuraFrames()
                elseif element == "targetAndFocusVerticalGap" then
                    BetterBlizzFramesDB.targetAndFocusVerticalGap = value
                    BBF.RefreshAllAuraFrames()
                elseif element == "selfAuraPurgeGlowAlpha" then
                    BetterBlizzFramesDB.selfAuraPurgeGlowAlpha = value
                    BBF.RefreshAllAuraFrames()
                elseif element == "auraWidthSpace" or element == "auraWidthSpaceFocus" then
                    BetterBlizzFramesDB[element] = value
                    BBF.RefreshAllAuraFrames()
                    BBF.PreviewAuraRowWidth()
                    --
                elseif element == "combatIndicatorScale" then
                    BetterBlizzFramesDB.combatIndicatorScale = value
                    BBF.CombatIndicatorCaller()
                elseif element == "combatIndicatorXPos" then
                    BetterBlizzFramesDB.combatIndicatorXPos = value
                    BBF.CombatIndicatorCaller()
                elseif element == "combatIndicatorYPos" then
                    BetterBlizzFramesDB.combatIndicatorYPos = value
                    BBF.CombatIndicatorCaller()
                elseif element == "healerIndicatorScale" then
                    BetterBlizzFramesDB.healerIndicatorScale = value
                    BBF.HealerIndicatorCaller()
                elseif element == "healerIndicatorXPos" then
                    BetterBlizzFramesDB.healerIndicatorXPos = value
                    BBF.HealerIndicatorCaller()
                elseif element == "healerIndicatorYPos" then
                    BetterBlizzFramesDB.healerIndicatorYPos = value
                    BBF.HealerIndicatorCaller()
                elseif element == "absorbIndicatorScale" then
                    BetterBlizzFramesDB.absorbIndicatorScale = value
                    BBF.AbsorbCaller()
                elseif element == "playerAbsorbXPos" then
                    BetterBlizzFramesDB.playerAbsorbXPos = value
                    BBF.AbsorbCaller()
                elseif element == "playerAbsorbYPos" then
                    BetterBlizzFramesDB.playerAbsorbYPos = value
                    BBF.AbsorbCaller()
                elseif element == "targetAbsorbXPos" then
                    BetterBlizzFramesDB.targetAbsorbXPos = value
                    BBF.AbsorbCaller()
                elseif element == "targetAbsorbYPos" then
                    BetterBlizzFramesDB.targetAbsorbYPos = value
                    BBF.AbsorbCaller()
                elseif element == "partyCastBarScale" then
                    BetterBlizzFramesDB.partyCastBarScale = value
                    BBF.UpdateCastbars()
                elseif element == "partyCastBarXPos" then
                    BetterBlizzFramesDB.partyCastBarXPos = value
                    BBF.UpdateCastbars()
                elseif element == "partyCastBarYPos" then
                    BetterBlizzFramesDB.partyCastBarYPos = value
                    BBF.UpdateCastbars()
                elseif element == "partyCastbarIconXPos" then
                    BetterBlizzFramesDB.partyCastbarIconXPos = value
                    BBF.UpdateCastbars()
                elseif element == "partyCastbarIconYPos" then
                    BetterBlizzFramesDB.partyCastbarIconYPos = value
                    BBF.UpdateCastbars()
                elseif element == "partyCastBarWidth" then
                    BetterBlizzFramesDB.partyCastBarWidth = value
                    BBF.UpdateCastbars()
                elseif element == "partyCastBarHeight" then
                    BetterBlizzFramesDB.partyCastBarHeight = value
                    BBF.UpdateCastbars()
                elseif element == "partyCastBarIconScale" then
                    BetterBlizzFramesDB.partyCastBarIconScale = value
                    BBF.UpdateCastbars()
                elseif element == "targetCastBarScale" then
                    BetterBlizzFramesDB.targetCastBarScale = value
                    BBF.ChangeCastbarSizes()
                elseif element == "targetCastBarXPos" then
                    BetterBlizzFramesDB.targetCastBarXPos = value
                    BBF.CastbarAdjustCaller("target")
                elseif element == "targetCastBarYPos" then
                    BetterBlizzFramesDB.targetCastBarYPos = value
                    BBF.CastbarAdjustCaller("target")
                elseif element == "targetCastBarWidth" then
                    BetterBlizzFramesDB.targetCastBarWidth = value
                    BBF.ChangeCastbarSizes()
                elseif element == "targetCastBarHeight" then
                    BetterBlizzFramesDB.targetCastBarHeight = value
                    BBF.ChangeCastbarSizes()
                elseif element == "targetCastBarIconScale" then
                    BetterBlizzFramesDB.targetCastBarIconScale = value
                    BBF.ChangeCastbarSizes()
                elseif element == "targetCastbarIconXPos" then
                    BetterBlizzFramesDB.targetCastbarIconXPos = value
                    BBF.ChangeCastbarSizes()
                elseif element == "targetCastbarIconYPos" then
                    BetterBlizzFramesDB.targetCastbarIconYPos = value
                    BBF.ChangeCastbarSizes()
                elseif element == "focusCastBarScale" then
                    BetterBlizzFramesDB.focusCastBarScale = value
                    BBF.ChangeCastbarSizes()
                elseif element == "focusCastBarXPos" then
                    BetterBlizzFramesDB.focusCastBarXPos = value
                    BBF.CastbarAdjustCaller("focus")
                elseif element == "focusCastBarYPos" then
                    BetterBlizzFramesDB.focusCastBarYPos = value
                    BBF.CastbarAdjustCaller("focus")
                elseif element == "focusCastBarWidth" then
                    BetterBlizzFramesDB.focusCastBarWidth = value
                    BBF.ChangeCastbarSizes()
                elseif element == "focusCastBarHeight" then
                    BetterBlizzFramesDB.focusCastBarHeight = value
                    BBF.ChangeCastbarSizes()
                elseif element == "focusCastBarIconScale" then
                    BetterBlizzFramesDB.focusCastBarIconScale = value
                    BBF.ChangeCastbarSizes()
                elseif element == "playerCastBarScale" then
                    BetterBlizzFramesDB.playerCastBarScale = value
                    BBF.ChangeCastbarSizes()
                elseif element == "focusCastbarIconXPos" then
                    BetterBlizzFramesDB.focusCastbarIconXPos = value
                    BBF.ChangeCastbarSizes()
                elseif element == "focusCastbarIconYPos" then
                    BetterBlizzFramesDB.focusCastbarIconYPos = value
                    BBF.ChangeCastbarSizes()
                elseif element == "playerCastBarIconScale" then
                    BetterBlizzFramesDB.playerCastBarIconScale = value
                    BBF.ChangeCastbarSizes()
                elseif element == "playerCastbarIconXPos" then
                    BetterBlizzFramesDB.playerCastbarIconXPos = value
                    BBF.ChangeCastbarSizes()
                elseif element == "playerCastbarIconYPos" then
                    BetterBlizzFramesDB.playerCastbarIconYPos = value
                    BBF.ChangeCastbarSizes()
                elseif element == "playerCastBarWidth" then
                    BetterBlizzFramesDB.playerCastBarWidth = value
                    BBF.ChangeCastbarSizes()
                elseif element == "playerCastBarHeight" then
                    BetterBlizzFramesDB.playerCastBarHeight = value
                    BBF.ChangeCastbarSizes()
                elseif element == "maxTargetBuffs" then
                    BetterBlizzFramesDB.maxTargetBuffs = value
                    BBF.RefreshAllAuraFrames()
                elseif element == "maxTargetDebuffs" then
                    BetterBlizzFramesDB.maxTargetDebuffs = value
                    BBF.RefreshAllAuraFrames()
                elseif element == "maxBuffFrameBuffs" then
                    BetterBlizzFramesDB.maxBuffFrameBuffs = value
                    BBF.RefreshAllAuraFrames()
                elseif element == "maxBuffFrameDebuffs" then
                    BetterBlizzFramesDB.maxBuffFrameDebuffs = value
                    BBF.RefreshAllAuraFrames()
                elseif element == "petCastBarScale" then
                    BetterBlizzFramesDB.petCastBarScale = value
                    BBF.UpdatePetCastbar()
                elseif element == "petCastBarXPos" then
                    BetterBlizzFramesDB.petCastBarXPos = value
                    BBF.UpdatePetCastbar()
                elseif element == "petCastBarYPos" then
                    BetterBlizzFramesDB.petCastBarYPos = value
                    BBF.UpdatePetCastbar()
                elseif element == "petCastBarWidth" then
                    BetterBlizzFramesDB.petCastBarWidth = value
                    BBF.UpdatePetCastbar()
                elseif element == "petCastBarHeight" then
                    BetterBlizzFramesDB.petCastBarHeight = value
                    BBF.UpdatePetCastbar()
                elseif element == "petCastBarIconScale" then
                    BetterBlizzFramesDB.petCastBarIconScale = value
                    BBF.UpdatePetCastbar()
                elseif element == "playerAuraMaxBuffsPerRow" then
                    BetterBlizzFramesDB.playerAuraMaxBuffsPerRow = value
                    BBF.RefreshAllAuraFrames()
                elseif element == "playerAuraSpacingX" then
                    BetterBlizzFramesDB.playerAuraSpacingX = value
                    BBF.RefreshAllAuraFrames()
                elseif element == "playerAuraSpacingY" then
                    BetterBlizzFramesDB.playerAuraSpacingY = value
                    BBF.RefreshAllAuraFrames()
                elseif element == "auraTypeGap" then
                    BetterBlizzFramesDB.auraTypeGap = value
                    BBF.RefreshAllAuraFrames()
                elseif element == "auraStackSize" then
                    BetterBlizzFramesDB.auraStackSize = value
                    BBF.RefreshAllAuraFrames()
                elseif element:find("^playerAuraOnIcon") then
                    BetterBlizzFramesDB[element] = value
                    BBF.RefreshAllAuraFrames()
                elseif element == "auraCdTextSize" then
                    BetterBlizzFramesDB.auraCdTextSize = value
                    BBF.RefreshAllAuraFrames()
                elseif element == "auraHighlightScale" then
                    BetterBlizzFramesDB.auraHighlightScale = value
                    BBF.RefreshAllAuraFrames()
                elseif element == "auraTimerLowThreshold" or element == "auraTimerHighThreshold" then
                    BetterBlizzFramesDB[element] = value
                    BBF.RefreshAllAuraFrames()
                elseif element == "actionBarCDTextLowThreshold" or element == "actionBarCDTextHighThreshold" then
                    BetterBlizzFramesDB[element] = value
                    BBF.ActionBarCooldownTextColor()
                elseif element == "cdFinishEffectMinDuration" or element == "cdFinishEffectScale" or element == "cdFinishEffectSpeed" or element == "cdFinishEffectLongAlertMinutes" then
                    BetterBlizzFramesDB[element] = value
                    BBF.CDFinishEffect()
                elseif element == "cdmFinishEffectMinDuration" or element == "cdmFinishEffectScale" or element == "cdmFinishEffectSpeed" or element == "cdmFinishEffectLongAlertMinutes" then
                    BetterBlizzFramesDB[element] = value
                    BBF.CDMFinishEffect()
                elseif element == "cdmCDTextLowThreshold" or element == "cdmCDTextHighThreshold" then
                    BetterBlizzFramesDB[element] = value
                    BBF.CDMCooldownTextColor()
                elseif element == "interruptIconCDTextLowThreshold" or element == "interruptIconCDTextHighThreshold" or element == "interruptIconCDTextSize" then
                    BetterBlizzFramesDB[element] = value
                    BBF.UpdateInterruptIconTimers()
                elseif element == "bigDebuffsLowThreshold" or element == "bigDebuffsHighThreshold" or element == "bigDebuffsTextScale" then
                    BetterBlizzFramesDB[element] = value
                    BBF.UpdateBigDebuffsTimers()
                elseif element == "lossOfControlTextScale" or element == "lossOfControlCountdownScale" or element == "lossOfControlTimerScale" or element == "lossOfControlSecondIconScale" or element == "lossOfControlEditModeScale" or element == "lossOfControlTimerLowThreshold" or element == "lossOfControlTimerHighThreshold" then
                    BetterBlizzFramesDB[element] = value
                    BBF.RefreshLossOfControl()
                    BBF.ToggleLossOfControlTestMode()
                elseif element == "targetAndFocusSmallAuraScale" then
                    BetterBlizzFramesDB.targetAndFocusSmallAuraScale = value
                    BBF.RefreshAllAuraFrames()
                elseif element == "enlargedAuraSize" then
                    BetterBlizzFramesDB.enlargedAuraSize = value
                    BBF.RefreshAllAuraFrames()
                elseif element == "compactedAuraSize" then
                    BetterBlizzFramesDB.compactedAuraSize = value
                    BBF.RefreshAllAuraFrames()
                elseif element == "classIndicatorScale" or element == "classIndicatorXPos" or element == "classIndicatorYPos" then
                    BetterBlizzFramesDB[element] = value
                    BBF.ClassIndicatorCaller()
                elseif element == "racialIndicatorScale" then
                    BetterBlizzFramesDB.racialIndicatorScale = value
                    BBF.RacialIndicatorCaller()
                elseif element == "racialIndicatorXPos" then
                    BetterBlizzFramesDB.racialIndicatorXPos = value
                    BBF.RacialIndicatorCaller()
                elseif element == "racialIndicatorYPos" then
                    BetterBlizzFramesDB.racialIndicatorYPos = value
                    BBF.RacialIndicatorCaller()
                elseif element == "questIndicatorScale" or element == "questIndicatorXPos" or element == "questIndicatorYPos" then
                    BetterBlizzFramesDB[element] = value
                    BBF.QuestIndicatorCaller()
                elseif element == "targetToTAdjustmentOffsetY" then
                    BetterBlizzFramesDB.targetToTAdjustmentOffsetY = value
                    BBF.CastbarAdjustCaller("target")
                elseif element == "focusToTAdjustmentOffsetY" then
                    BetterBlizzFramesDB.focusToTAdjustmentOffsetY = value
                    BBF.CastbarAdjustCaller("focus")
                elseif element == "castBarInterruptIconScale" then
                    BetterBlizzFramesDB.castBarInterruptIconScale = value
                    BBF.UpdateInterruptIconSettings()
                elseif element == "castBarInterruptIconXPos" then
                    BetterBlizzFramesDB.castBarInterruptIconXPos = value
                    BBF.UpdateInterruptIconSettings()
                elseif element == "castBarInterruptIconYPos" then
                    BetterBlizzFramesDB.castBarInterruptIconYPos = value
                    BBF.UpdateInterruptIconSettings()
                elseif element == "kickPopupScale" then
                    BetterBlizzFramesDB.kickPopupScale = value
                    BBF.UpdateKickPopupSettings()
                elseif element == "kickPopupIconScale" then
                    BetterBlizzFramesDB.kickPopupIconScale = value
                    BBF.UpdateKickPopupSettings()
                elseif element == "kickPopupXPos" then
                    BetterBlizzFramesDB.kickPopupXPos = value
                    BBF.UpdateKickPopupSettings()
                elseif element == "kickPopupYPos" then
                    BetterBlizzFramesDB.kickPopupYPos = value
                    BBF.UpdateKickPopupSettings()
                elseif element == "uiWidgetPowerBarScale" then
                    BetterBlizzFramesDB.uiWidgetPowerBarScale = value
                    BBF.ResizeUIWidgetPowerBarFrame()
                elseif element == "actionBarCDNumberScale" then
                    BetterBlizzFramesDB.actionBarCDNumberScale = value
                    BBF.ActionBarCDNumberSize()
                elseif element == "actionBarArtScale" then
                    BetterBlizzFramesDB.actionBarArtScale = value
                    BBF.ActionBarArtScale()
                elseif element == playerClassResourceScale then
                    BetterBlizzFramesDB[playerClassResourceScale] = value
                    BBF.UpdateClassComboPoints()
                    --end
                elseif element == "legacyComboScale" or element == "legacyComboXPos" or element == "legacyComboYPos" then
                    BetterBlizzFramesDB[element] = value
                    if BBF.UpdateLegacyComboPosition then
                        BBF.UpdateLegacyComboPosition()
                    end
                elseif element == "castBarTargetTextOutsideXPos" or element == "castBarTargetTextOutsideYPos"
                    or element == "castBarTargetTextOutsideSize" or element == "castBarTargetTextPlayerOutsideXPos"
                    or element == "castBarTargetTextPlayerOutsideYPos" or element == "castBarTargetTextPlayerOutsideSize" then
                    BetterBlizzFramesDB[element] = value
                    BBF.CastbarTargetTextCaller()
                elseif element:find("CastBarTimer", 1, true) then
                    BetterBlizzFramesDB[element] = value
                    BBF.CastBarTimerCaller()
                elseif element == "prdResourceXPos" or element == "prdResourceYPos" or element == "prdResourceScale" then
                    BetterBlizzFramesDB[element] = value
                    BBF.UpdatePrdResource()
                elseif element == "foreverMinimapXPos" or element == "foreverMinimapYPos" or element == "foreverMinimapScale" or element == "foreverMinimapTitleScale" then
                    BetterBlizzFramesDB[element] = value
                    BBF.UpdateMinimapTweaks()
                elseif element == "minimapClassicMailScale" then
                    BetterBlizzFramesDB[element] = value
                    BBF.PlaceMinimapMail()
                elseif element == "petHappinessScale" or element == "petHappinessXPos" or element == "petHappinessYPos" then
                    BetterBlizzFramesDB[element] = value
                    BBF.UpdatePetHappiness()
                elseif BBF.nameMoveSliders[element] then
                    BetterBlizzFramesDB[element] = value
                    BBF.RefreshNameLayouts()
                elseif element == "raidFramePixelBorderSize" then
                    BetterBlizzFramesDB[element] = value
                    BBF.UpdateRaidFramePixelBorder()
                elseif BBF.pixelBorderSliders[element] then
                    BetterBlizzFramesDB[element] = value
                    BBF.UpdatePixelBorderLayout()
                elseif element == "noPortraitAuraTargetXPos" or element == "noPortraitAuraTargetYPos" then
                    BetterBlizzFramesDB[element] = value
                    BBF.ApplyNoPortraitAuraOffset(TargetFrame)
                elseif element == "noPortraitAuraFocusXPos" or element == "noPortraitAuraFocusYPos" then
                    BetterBlizzFramesDB[element] = value
                    BBF.ApplyNoPortraitAuraOffset(FocusFrame)
                elseif element == "unitFrameNameBgAlpha" then
                    BetterBlizzFramesDB[element] = value
                    BBF.UpdateNameBgAlpha()
                elseif element == "calmerCombatGlowAlpha" then
                    BetterBlizzFramesDB[element] = value
                    BBF.UpdateCalmerCombatGlow()
                elseif element:find("^levelTweak") then
                    BetterBlizzFramesDB[element] = value
                    BBF.UpdateLevelTweaks()
                elseif element:find("^statusTextTweak") then
                    BetterBlizzFramesDB[element] = value
                    BBF.RefreshStatusTexts()
                elseif element:find("^iconTweak") then
                    BetterBlizzFramesDB[element] = value
                    BBF.UpdateIconTweaks()
                elseif element == "iconMoverGuideAlpha" then
                    BetterBlizzFramesDB[element] = nil
                    BBF.UpdateIconMoverGuideAlpha(value)
                elseif element == "moveNamesGuideAlpha" then
                    BetterBlizzFramesDB[element] = nil
                    BBF.UpdateNameMoveGuideAlpha(value)
                elseif element == "cdmCDFontX" or element == "cdmCDFontY" then
                    BetterBlizzFramesDB[element] = value
                    BBF.CDMFonts()
                end
            end
        end)

    return slider
end

local function CreateTooltip(widget, tooltipText, anchor)
    widget.tooltipTitle = tooltipText
    widget:SetScript("OnEnter", function(self)
        if GameTooltip:IsShown() then
            GameTooltip:Hide()
        end

        if anchor then
            GameTooltip:SetOwner(self, anchor)
        else
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        end
        GameTooltip:SetText(tooltipText)

        GameTooltip:Show()
        ApplyGuiFontToTooltip()
    end)

    widget:SetScript("OnLeave", function(self)
        GameTooltip:Hide()
    end)
end

local raidBgSwapHints = {
    hideOgRaidFrameBg = { other = "changePartyRaidFrameBackgroundColor", text = "Tooltip_Raid_Bg_Custom_Is_On" },
    changePartyRaidFrameBackgroundColor = { other = "hideOgRaidFrameBg", text = "Tooltip_Raid_Bg_Hide_Is_On" },
}

local function RaidBgSwapHint(key)
    local hint = raidBgSwapHints[key]
    if BetterBlizzFramesDB[key] or not BetterBlizzFramesDB[hint.other] then return end
    return "\n|cffff8000" .. L[hint.text] .. "|r"
end

local function SwapRaidBgOnShiftClick(box, otherKey)
    box:HookScript("OnClick", function(self)
        if not (self:GetChecked() and IsShiftKeyDown() and BetterBlizzFramesDB[otherKey]) then return end
        local other = checkboxByOption[otherKey]
        other:SetChecked(true)
        other:Click()
    end)
end

local function CreateTooltipTwo(widget, title, mainText, subText, anchor, cvarName, category, popupFrom)
    widget.tooltipTitle = title
    widget.tooltipMainText = mainText
    widget.tooltipSubText = subText
    widget.tooltipCVarName = cvarName
    widget:SetScript("OnEnter", function(self)
        -- Clear the tooltip before showing new information
        GameTooltip:ClearLines()
        if GameTooltip:IsShown() then
            GameTooltip:Hide()
        end
        if anchor then
            GameTooltip:SetOwner(self, anchor)
        else
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        end
        -- Set the bold title
        GameTooltip:AddLine(title, NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b)
        --GameTooltip:AddLine(" ") -- Adding an empty line as a separator
        -- Set the main text
        GameTooltip:AddLine(mainText, 1, 1, 1, true) -- true for wrap text

        if title == L["Format_Numbers"] then
            local tooltipText = "\n\n18800 K |A:glueannouncementpopup-arrow:20:20|a " .. BBF.AbbreviateValue(18800000) .. "\n|cff32f795" .. L["Right_Click_More_Settings"] .. "|r"
            GameTooltip:AddLine(tooltipText, 1, 1, 1, true)
        end

        if title == L["Druid_Energybar_Caster"] then
            local tooltipText = "\n|cff32f795" .. L["Tooltip_Druid_Energybar_Always"] .. "|r"
            if BetterBlizzFramesDB.createAltEnergyBarDruidAlways then
                tooltipText = tooltipText .. " |A:ParagonReputation_Checkmark:15:15|a"
            end
            GameTooltip:AddLine(tooltipText, 1, 1, 1, true)
        end

        if title == L["Tooltip_Class_Color_Healthbars_Title"] then
            local green = "|cff32f795"
            local babyBlue = "|cff7fc6ff"
            local reset = "|r"
            local check = " |A:ParagonReputation_Checkmark:15:15|a"

            local tooltipText = "\n"
            tooltipText = tooltipText .. green .. L["Tooltip_Class_Color_Keep_Player"] .. reset
            if BetterBlizzFramesDB.classColorFramesSkipPlayer then
                tooltipText = tooltipText .. check
            end

            tooltipText = tooltipText .. "\n\n" .. babyBlue .. L["Tooltip_Class_Color_Keep_Friendly"] .. reset
            if BetterBlizzFramesDB.classColorFramesSkipFriendly then
                tooltipText = tooltipText .. check
            end

            GameTooltip:AddLine(tooltipText, 1, 1, 1, true)
        end

        if title == L["Custom_Colors"] then
            local yellow = "|cffffff00"
            local green = "|cff32f795"
            local babyBlue = "|cff7fc6ff"
            local reset = "|r"
            local check = " |A:ParagonReputation_Checkmark:15:15|a"

            local tooltipText = "\n" .. yellow .. L["Right_Click_To_Open_Options"] .. reset
            tooltipText = tooltipText .. "\n\n" .. green .. L["Tooltip_Class_Color_Keep_Player"] .. reset
            if BetterBlizzFramesDB.classColorFramesSkipPlayer then
                tooltipText = tooltipText .. check
            end

            tooltipText = tooltipText .. "\n\n" .. babyBlue .. L["Tooltip_Class_Color_Keep_Friendly"] .. reset
            if BetterBlizzFramesDB.classColorFramesSkipFriendly then
                tooltipText = tooltipText .. check
            end

            GameTooltip:AddLine(tooltipText, 1, 1, 1, true)
        end

        if title == L["Show_Elite_Texture"] then
            local tooltipText = L["Tooltip_Elite_Texture_Dark_Mode"]
            if BetterBlizzFramesDB.playerEliteFrameDarkmode then
                tooltipText = L["Tooltip_Elite_Texture_Dark_Mode"] .. "|A:ParagonReputation_Checkmark:15:15|a"
            end
            GameTooltip:AddLine(tooltipText, 1, 1, 1, true)
        end

        if self.bbfStyleBlocker and not self.bbfClassicStyleAddonLock then
            GameTooltip:AddLine("\n|cffffaa00" .. string.format(L["Tooltip_Smaller_Level_Circle_Classic_Note"], self.bbfStyleBlocker, self.bbfStyleBlocker) .. "|r", 1, 1, 1, true)
        end

        if self.bbfClassicStyleAddonLock then
            GameTooltip:AddLine("\n|cffffaa00" .. BBF.ClassicStyleAddonNote(self.bbfClassicStyleWide) .. "|r", 1, 1, 1, true)
        end

        if title == L["Smaller_Level_Circle"] then
            local blocker = BBF.SmallerLevelCircleBlocker("player") or BBF.SmallerLevelCircleBlocker("target") or BBF.SmallerLevelCircleBlocker("focus")
            if blocker then
                GameTooltip:AddLine("\n|cffffaa00" .. string.format(L["Tooltip_Smaller_Level_Circle_Classic_Note"], L[blocker], L[blocker]) .. "|r", 1, 1, 1, true)
            end
        end

        if title == L["Tooltip_Pixel_Border_RaidFrames_Title"] then
            local green = "|cff32f795"
            local reset = "|r"
            local tooltipText = "\n" .. green .. L["Right_Click_More_Settings"] .. reset
            GameTooltip:AddLine(tooltipText, 1, 1, 1, true)
            GameTooltip:AddLine("\n" .. L["Tip_FrameSort"], 1, 1, 1, true)
        end

        if raidBgSwapHints[self.dbKey] then
            local hint = RaidBgSwapHint(self.dbKey)
            if hint then
                GameTooltip:AddLine(hint, 1, 1, 1, true)
            end
        end

        if title == L["Change_Party_Frame_Alpha"] then
            local green = "|cff32f795"
            local reset = "|r"
            local check = ""
            if BetterBlizzFramesDB.partyFrameRangeAlphaSolidBackground then
                check = " |A:ParagonReputation_Checkmark:15:15|a"
            end
            local tooltipText = "\n" .. green .. L["Tooltip_Party_Frame_Range_Alpha_Solid_Bg"] .. reset .. check
            GameTooltip:AddLine(tooltipText, 1, 1, 1, true)
        end

        if title == L["Hide_Threat_Meter"] then
            local check = BetterBlizzFramesDB.hideThreatKeepTank and " |A:ParagonReputation_Checkmark:15:15|a" or ""
            GameTooltip:AddLine("\n|cff32f795" .. L["Right_Click_Keep_Threat_Tank"] .. "|r" .. check, 1, 1, 1, true)
        end

        if title == L["Fade_Micro_Menu"] or title == L["Fade_Bags_Bar"] then
            local check = BetterBlizzFramesDB.fadeMicroMenuBagsTogether and " |A:ParagonReputation_Checkmark:15:15|a" or ""
            GameTooltip:AddLine("\n|cff32f795" .. L["Right_Click_Fade_Together"] .. "|r" .. check, 1, 1, 1, true)
        end

        if title == L["Use_Spec_Icons"] then
            local check = BetterBlizzFramesDB.classPortraitsUseSpecIconsPvPOnly and " |A:ParagonReputation_Checkmark:15:15|a" or ""
            GameTooltip:AddLine("\n|cff32f795" .. L["Right_Click_Only_In_PvP"] .. "|r" .. check, 1, 1, 1, true)
        end

        if title == L["Quick_Hide_Castbars"] then
            local green = "|cff32f795"
            local reset = "|r"
            local check = ""
            if BetterBlizzFramesDB.quickHideCastbarsAlways then
                check = " |A:ParagonReputation_Checkmark:15:15|a"
            end
            local tooltipText = "\n" .. green .. L["Right_Click_Quick_Hide_Castbars_Always"] .. reset .. check
            GameTooltip:AddLine(tooltipText, 1, 1, 1, true)
        end

        if title == L["Tooltip_Dark_Mode_Auras"] then
            local green = "|cff32f795"
            local reset = "|r"
            local check = ""
            if BetterBlizzFramesDB.removeDebuffColorBorder then
                check = " |A:ParagonReputation_Checkmark:15:15|a"
            end
            local tooltipText = "\n" .. green .. L["Tooltip_Remove_Debuff_Color_Border_Toggle"] .. reset .. check
            GameTooltip:AddLine(tooltipText, 1, 1, 1, true)
        end

        -- Set the subtext
        if subText then
            GameTooltip:AddLine("____________________________", 0.8, 0.8, 0.8, true)
            GameTooltip:AddLine(subText, 0.8, 0.80, 0.80, true)
        end
        -- Add CVar information if provided
        if cvarName then
            --GameTooltip:AddLine(" ")
            --GameTooltip:AddLine("Default Value: " .. cvarName, 0.5, 0.5, 0.5) -- grey color for subtext
            GameTooltip:AddDoubleLine(L["Tooltip_Changes_CVar"], cvarName, 0.2, 1, 0.6, 0.2, 1, 0.6)
        end
        if category then
            GameTooltip:AddLine("")
            local located = popupFrom and string.format(L["Tooltip_Setting_Located_In_Popup"], category, popupFrom) or string.format(L["Tooltip_Setting_Located_In_Section"], category)
            GameTooltip:AddLine("|A:shop-games-magnifyingglass:17:17|a " .. located, 0.4, 0.8, 1, true)
        end
        GameTooltip:Show()
        ApplyGuiFontToTooltip()
    end)
    widget:SetScript("OnLeave", function(self)
        GameTooltip:Hide()
    end)
end

local CLASS_COLORS = {
    ROGUE = "|cfffff569",
    WARRIOR = "|cffc79c6e",
    MAGE = "|cff40c7eb",
    DRUID = "|cffff7d0a",
    HUNTER = "|cffabd473",
    PRIEST = "|cffffffff",
    WARLOCK = "|cff8787ed",
    SHAMAN = "|cff0070de",
    PALADIN = "|cfff58cba",
    DEATHKNIGHT = "|cffc41f3b",
    MONK = "|cff00ff96",
    DEMONHUNTER = "|cffa330c9",
    EVOKER = "|cff33937f",
    STARTER = "|cff32cd32",
    BLITZ = "|cffff8000",
    MYTHIC = "|cff7dd1c2",
    CLASSIC = "|cffffd100",
    FOREVER = "|cffffd100",
}

local CLASS_ICONS = {
    ROGUE = "groupfinder-icon-class-rogue",
    WARRIOR = "groupfinder-icon-class-warrior",
    MAGE = "groupfinder-icon-class-mage",
    DRUID = "groupfinder-icon-class-druid",
    HUNTER = "groupfinder-icon-class-hunter",
    PRIEST = "groupfinder-icon-class-priest",
    WARLOCK = "groupfinder-icon-class-warlock",
    SHAMAN = "groupfinder-icon-class-shaman",
    PALADIN = "groupfinder-icon-class-paladin",
    DEATHKNIGHT = "groupfinder-icon-class-deathknight",
    MONK = "groupfinder-icon-class-monk",
    DEMONHUNTER = "groupfinder-icon-class-demonhunter",
    EVOKER = "groupfinder-icon-class-evoker",
    STARTER = "newplayerchat-chaticon-newcomer",
    BLITZ = "questlog-questtypeicon-pvp",
    MYTHIC = "worldquest-icon-dungeon",
    CLASSIC = "logo-wow-classic",
    FOREVER = "logo-wow-forever",
}

local function ShowProfileConfirmation(profileName, class, profileFunction, additionalNote)
    local noteText = additionalNote or ""
    local color = CLASS_COLORS[class] or "|cffffffff"
    local icon = CLASS_ICONS[class] or "groupfinder-icon-role-leader"
    local iconSize = (class == "FOREVER" or class == "CLASSIC") and 28 or 16
    local profileText = string.format("|A:%s:%d:%d|a %s%s|r", icon, iconSize, iconSize, color, string.format(L["Profile_Label"], profileName))
    local confirmationText = string.format(L["Profile_Confirmation_Text"], profileText, noteText)

    BBF.ShowPopup("BBF_CONFIRM_PROFILE", { text = confirmationText, func = profileFunction })
end

function BBF.ShowProfileLink(link)
    local box = BBF.profileLinkBox
    if not box then
        box = CreateFrame("EditBox", nil, UIParent, "InputBoxTemplate")
        box:SetSize(170, 20)
        box:SetAutoFocus(false)
        box:SetFrameStrata("FULLSCREEN_DIALOG")
        box:SetScript("OnEscapePressed", box.Hide)
        box:SetScript("OnEnterPressed", box.Hide)
        box:SetScript("OnEditFocusLost", box.Hide)
        box:SetScript("OnTextChanged", function(self, userInput)
            if userInput then
                self:SetText(self.link)
                self:HighlightText()
            end
        end)
        box:SetScript("OnKeyDown", function(self, key)
            if key == "C" and IsControlKeyDown() then
                C_Timer.After(0, function() self:Hide() end)
            end
        end)
        BBF.profileLinkBox = box
    end
    if not link then
        box:Hide()
        return
    end
    box.link = link
    box:ClearAllPoints()
    local x, y = GetCursorPosition()
    local scale = UIParent:GetEffectiveScale()
    box:SetPoint("TOP", UIParent, "BOTTOMLEFT", x / scale, y / scale - 12)
    box:SetText(link)
    box:Show()
    box:SetFocus()
    box:HighlightText()
end

local function CreateClassButton(parent, class, name, twitchName, onClickFunc, youtubeName)
    local bbfParent = parent == BetterBlizzFrames
    local coreProfile = class == "STARTER" or class == "FOREVER" or class == "CLASSIC" or name == "Bodify"
    local btnWidth, btnHeight = bbfParent and 104 or (coreProfile and 150 or 114), bbfParent and 22 or 30
    local button = CreateFrame("Button", nil, parent, "GameMenuButtonTemplate")
    button:SetSize(btnWidth, btnHeight)

    local includeProfileText = not bbfParent and coreProfile
    local color = CLASS_COLORS[class] or "|cffffffff"
    local icon = CLASS_ICONS[class] or "groupfinder-icon-role-leader"
    local iconSize = (class == "FOREVER" or class == "CLASSIC") and 28 or 16

    if name == "Bodify" then
        icon = "gmchat-icon-blizz"
    end

    button:SetText(string.format("|A:%s:%d:%d|a %s%s|r", icon, iconSize, iconSize, color, (includeProfileText and string.format(L["Profile_Label"], name) or name)))
    button:SetNormalFontObject("GameFontNormal")
    button:SetHighlightFontObject("GameFontHighlight")
    local a,b,c = button.Text:GetFont()
    button.Text:SetFont(a,b,"OUTLINE")
    local a,b,c,d,e = button.Text:GetPoint()
    if not bbfParent then
        button.Text:SetPoint("LEFT",b,"LEFT",10,e-0.6)
    end
    local ttAnchor = "ANCHOR_TOP"

    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:SetScript("OnClick", function(self, mouseButton)
        if mouseButton == "RightButton" then
            BBF.ShowProfileLink(twitchName and ("www.twitch.tv/"..twitchName) or youtubeName and ("www.youtube.com/@"..youtubeName))
        elseif onClickFunc then
            onClickFunc()
        end
    end)

    if class == "STARTER" then
        CreateTooltipTwo(button, string.format("|A:%s:%d:%d|a %s%s|r", icon, iconSize, iconSize, color, string.format(L["Profile_Label"], name)), L["Profile_Starter_Desc"], nil, ttAnchor)
    elseif class == "CLASSIC" then
        CreateTooltipTwo(button, string.format("|A:%s:%d:%d|a %s%s|r", icon, iconSize, iconSize, color, string.format(L["Profile_Label"], name)), L["Profile_Classic_Desc"], nil, ttAnchor)
    elseif class == "FOREVER" then
        CreateTooltipTwo(button, string.format("|A:%s:%d:%d|a %s%s|r", icon, iconSize, iconSize, color, string.format(L["Profile_Label"], name)), L["Profile_Forever_Desc"], nil, ttAnchor)
    elseif class == "BLITZ" then
        CreateTooltipTwo(button, string.format("|A:%s:%d:%d|a %s%s|r", icon, iconSize, iconSize, color, string.format(L["Profile_Label"], name)), L["Profile_Blitz_Desc"], nil, ttAnchor)
    elseif class == "MYTHIC" then
        CreateTooltipTwo(button, string.format("|A:%s:%d:%d|a %s%s|r", icon, iconSize, iconSize, color, string.format(L["Profile_Label"], name)), L["Profile_Mythic_Desc"], nil, ttAnchor)
    elseif name == "Bodify" then
        CreateTooltipTwo(button, string.format("|A:%s:%d:%d|a %s%s|r", icon, iconSize, iconSize, color, string.format(L["Profile_Label"], name)), L["Profile_Bodify_Forever_Desc"], nil, ttAnchor)
    else
        CreateTooltipTwo(button, string.format("|A:%s:%d:%d|a %s%s|r", icon, iconSize, iconSize, color, string.format(L["Profile_Label"], name)), string.format(L["Profile_Streamer_Desc"], name), twitchName and string.format("www.twitch.tv/%s", twitchName) or string.format("www.youtube.com/@%s", youtubeName), ttAnchor)
    end

    return button
end

local function CreateImportExportUI(parent, title, dataTable, posX, posY, tableName)
    -- Frame to hold all import/export elements
    local frame = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    frame:SetSize(210, 65) -- Adjust size as needed
    frame:SetPoint("TOPLEFT", parent, "TOPLEFT", posX, posY)
    
    -- Setting the backdrop
    frame:SetBackdrop({
        bgFile = "Interface\\ChatFrame\\ChatFrameBackground", -- More subtle background
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", -- Sleeker border
        tile = false, tileSize = 16, edgeSize = 16,
        insets = { left = 4, right = 4, top = 4, bottom = 4 }
    })
    frame:SetBackdropColor(0, 0, 0, 0.7) -- Semi-transparent black

    -- Title
    local titleText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalMed2")
    titleText:SetPoint("BOTTOM", frame, "TOP", 0, 0)
    titleText:SetText(title)

    -- Export EditBox
    local exportBox = CreateFrame("EditBox", nil, frame, "InputBoxTemplate")
    exportBox:SetSize(100, 20)
    exportBox:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -15, -10)
    exportBox:SetAutoFocus(false)
    CreateTooltipTwo(exportBox, L["Tooltip_Ctrl_C_Copy"])

    -- Import EditBox
    local importBox = CreateFrame("EditBox", nil, frame, "InputBoxTemplate")
    importBox:SetSize(100, 20)
    importBox:SetPoint("TOP", exportBox, "BOTTOM", 0, -5)
    importBox:SetAutoFocus(false)

    -- Export Button
    local exportBtn = CreateFrame("Button", nil, frame, "GameMenuButtonTemplate")
    exportBtn:SetPoint("RIGHT", exportBox, "LEFT", -10, 0)
    exportBtn:SetSize(73, 20)
    exportBtn:SetText(L["Export"])
    exportBtn:SetNormalFontObject("GameFontNormal")
    exportBtn:SetHighlightFontObject("GameFontHighlight")
    CreateTooltipTwo(exportBtn, L["Tooltip_Export_Data"], L["Tooltip_Export_Data_Desc"])

    -- Import Button
    local importBtn = CreateFrame("Button", nil, frame, "GameMenuButtonTemplate")
    importBtn:SetPoint("RIGHT", importBox, "LEFT", -10, 0)
    importBtn:SetSize(tableName ~= "fullProfile" and 52 or 73, 20)
    importBtn:SetText(L["Import"])
    importBtn:SetNormalFontObject("GameFontNormal")
    importBtn:SetHighlightFontObject("GameFontHighlight")
    CreateTooltipTwo(importBtn, L["Tooltip_Import_Data"], L["Tooltip_Import_Data_Desc"])

    -- Keep Old Checkbox
    local keepOldCheckbox
    if tableName ~= "fullProfile" then
        keepOldCheckbox = CreateFrame("CheckButton", nil, frame, "InterfaceOptionsCheckButtonTemplate")
        keepOldCheckbox:SetPoint("RIGHT", importBtn, "LEFT", 3, -1)
        keepOldCheckbox:SetChecked(true)
        CreateTooltipTwo(keepOldCheckbox, L["Tooltip_Keep_Old_Data"], L["Tooltip_Keep_Old_Data_Desc"])
    end

    -- Button scripts
    exportBtn:SetScript("OnClick", function()
        local exportString = BBF.ExportProfile(dataTable, tableName)
        exportBox:SetText(exportString)
        exportBox:SetFocus()
        exportBox:HighlightText()
    end)

    local wipeButton = exportBox:CreateTexture(nil, "OVERLAY")
    wipeButton:SetSize(14,14)
    wipeButton:SetPoint("CENTER", exportBox, "TOPRIGHT", 8,6)
    wipeButton:SetAtlas("transmog-icon-remove")
    wipeButton:Hide()

    wipeButton:SetScript("OnMouseDown", function(self, button)
        if button == "RightButton" and IsShiftKeyDown() and IsAltKeyDown() then
            if tableName == "fullProfile" then
                BetterBlizzFramesDB = {}
                BBF.UseDefaultsUntilReload(BetterBlizzFramesDB)
            else
                BetterBlizzFramesDB[tableName] = nil
            end
            ReloadUI()
        end
    end)

    local function HideWipeButton()
        if not wipeButton:IsMouseOver() then
            wipeButton:Hide()
        end
    end

    frame:HookScript("OnEnter", function()
        wipeButton:Show()
        C_Timer.After(4, HideWipeButton)
    end)
    CreateTooltipTwo(wipeButton, string.format(L["Tooltip_Delete_Data_Title"], title), string.format(L["Tooltip_Delete_Data_Desc"], title))

    wipeButton:HookScript("OnEnter", function()
        wipeButton:Show()
    end)

    wipeButton:HookScript("OnLeave", function()
        C_Timer.After(0.5, HideWipeButton)
    end)


    importBtn:SetScript("OnClick", function()
        local importString = importBox:GetText()
        local profileData, errorMessage = BBF.OldImportProfile(importString, tableName)
        if errorMessage then
            BBF.Print(string.format(L["Print_Error_Importing"], title) .. " " .. tostring(errorMessage))
        else
            if not profileData then
                BBF.Print(L["Print_Error_Importing_Generic"])
                return
            end
            if keepOldCheckbox and keepOldCheckbox:GetChecked() then
                -- Perform a deep merge if "Keep Old" is checked
                BBF.DeepMergeTables(dataTable, profileData)
            else
                -- Replace existing data with imported data
                for k in pairs(dataTable) do dataTable[k] = nil end -- Clear current table
                for k, v in pairs(profileData) do
                    dataTable[k] = v -- Populate with new data
                end
            end
            if tableName == "fullProfile" then
                BBF.UseDefaultsUntilReload(dataTable)
            end
            if tableName == "fullProfile" then
                BetterBlizzFramesDB.hideBagsBarImportCheck = true
            end
            BBF.Print(string.format(L["Print_Imported_Successfully"], title))
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)
    return frame
end

local function CreateLegacySizedDropdown(parent, width)
    local dropdown = CreateFrame("DropdownButton", nil, parent, "WowStyle1DropdownTemplate")
    local top, bottom = 1, 31 - dropdown:GetHeight()
    dropdown:SetSize(width + 50, 32)
    dropdown:SetHitRectInsets(17, 16, top, bottom)
    for _, region in ipairs({ dropdown.Background, dropdown.Arrow, dropdown.Text }) do
        local points = {}
        for i = 1, region:GetNumPoints() do
            points[i] = { region:GetPoint(i) }
        end
        region:ClearAllPoints()
        for _, p in ipairs(points) do
            local point, relativeTo, relativePoint, x, y = unpack(p)
            if relativeTo == dropdown then
                x = x + (relativePoint:find("LEFT") and 17 or relativePoint:find("RIGHT") and -16 or 0.5)
                y = y + (relativePoint:find("TOP") and -top or relativePoint:find("BOTTOM") and bottom or (bottom - top) / 2)
            end
            region:SetPoint(point, relativeTo, relativePoint, x, y)
        end
    end
    dropdown:SetMenuAnchor(AnchorUtil.CreateAnchor("TOPLEFT", dropdown, "BOTTOMLEFT", 17, bottom + 2))
    dropdown.Background:SetVertexColor(0.9, 0.9, 0.9)
    dropdown.Arrow:SetVertexColor(0.9, 0.9, 0.9)
    return dropdown
end

local function CreateAnchorDropdown(name, parent, defaultText, settingKey, toggleFunc, point)
    -- Create the dropdown frame using the library's creation function
    local dropdown = CreateLegacySizedDropdown(parent, 125)

    -- Function to get the display text based on the setting value
    local function getDisplayTextForSetting(settingValue)
        if name == "combatIndicatorDropdown" or name == "playerAbsorbAnchorDropdown" then
            if settingValue == "LEFT" then
                return L["Anchor_INNER"]
            elseif settingValue == "RIGHT" then
                return L["Anchor_OUTER"]
            end
        end
        if settingValue == "TOP" then
            return L["Anchor_TOP"]
        elseif settingValue == "BOTTOM" then
            return L["Anchor_BOTTOM"]
        elseif settingValue == "CENTER" then
            return L["Anchor_CENTER"]
        elseif settingValue == "LEFT" then
            return L["Anchor_LEFT"]
        elseif settingValue == "RIGHT" then
            return L["Anchor_RIGHT"]
        end
        return settingValue
    end

    -- Set the initial dropdown text
    dropdown:SetDefaultText(getDisplayTextForSetting(BetterBlizzFramesDB[settingKey]) or defaultText)

    local anchorPointsToUse = anchorPoints
    if name == "combatIndicatorDropdown" or name == "playerAbsorbAnchorDropdown" then
        anchorPointsToUse = anchorPoints2
    end

    -- Initialize the dropdown using the library's initialize function
    dropdown:SetupMenu(function(_, rootDescription)
        for _, anchor in ipairs(anchorPointsToUse) do
            local displayText = anchor

            -- Customize display text for specific dropdowns
            if anchor == "TOP" then
                displayText = L["Anchor_TOP"]
            elseif anchor == "BOTTOM" then
                displayText = L["Anchor_BOTTOM"]
            elseif anchor == "CENTER" then
                displayText = L["Anchor_CENTER"]
            elseif anchor == "LEFT" then
                if name == "combatIndicatorDropdown" or name == "playerAbsorbAnchorDropdown" then
                    displayText = L["Anchor_INNER"]
                else
                    displayText = L["Anchor_LEFT"]
                end
            elseif anchor == "RIGHT" then
                if name == "combatIndicatorDropdown" or name == "playerAbsorbAnchorDropdown" then
                    displayText = L["Anchor_OUTER"]
                else
                    displayText = L["Anchor_RIGHT"]
                end
            end

            rootDescription:CreateRadio(displayText, function()
                return BetterBlizzFramesDB[settingKey] == anchor
            end, function()
                if BetterBlizzFramesDB[settingKey] ~= anchor then
                    BetterBlizzFramesDB[settingKey] = anchor
                    toggleFunc(anchor)
                    BBF.MoveToTFrames()
                end
            end)
        end
    end)

    -- Position the dropdown
    dropdown:SetPoint("TOPLEFT", point.anchorFrame, "TOPLEFT", point.x, point.y)

    -- Create and set up the label
    local dropdownText = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    dropdownText:SetPoint("BOTTOM", dropdown, "TOP", 0, 3)
    dropdownText:SetText(point.label)

    -- Enable or disable the dropdown based on the parent's check state
    dropdown:SetEnabled(not (parent:GetObjectType() == "CheckButton" and parent:GetChecked() == false))

    return dropdown
end

do
    local TIMER_DEFAULTS = {
        playerCastBarTimer = { y = 0, size = 12 },
        targetCastBarTimer = { y = 0, size = 12 },
        focusCastBarTimer = { y = 0, size = 12 },
        partyCastBarTimer = { x = 3, y = 0, size = 12 },
    }
    local TIMER_TITLES = {
        playerCastBarTimer = "Player_Castbar_Timer",
        targetCastBarTimer = "Target_Castbar_Timer",
        focusCastBarTimer = "Focus_Castbar_Timer",
        partyCastBarTimer = "Party_Castbar_Timer",
    }
    local TIMER_POINTS = { "TOPLEFT", "TOP", "TOPRIGHT", "LEFT", "CENTER", "RIGHT", "BOTTOMLEFT", "BOTTOM", "BOTTOMRIGHT" }
    local popups = {}

    local function RefreshPopup(f)
        local enabled = BetterBlizzFramesDB[f.key] and true or false
        for _, dropdown in ipairs(f.dropdowns) do
            dropdown:GenerateMenu()
            dropdown:SetEnabled(enabled)
        end
        for _, slider in ipairs(f.sliders) do
            slider:SetValue(BetterBlizzFramesDB[slider.bbfElement])
            if enabled then
                EnableElement(slider)
            else
                DisableElement(slider)
            end
        end
    end

    function BBF.RefreshCastBarTimerOptions()
        for _, f in pairs(popups) do
            RefreshPopup(f)
        end
    end

    function BBF.ResetCastBarTimerPosition(key)
        local db = BetterBlizzFramesDB
        db[key .. "Anchor"] = "LEFT"
        db[key .. "RelativeAnchor"] = "RIGHT"
        db[key .. "XPos"] = TIMER_DEFAULTS[key].x or 3
        db[key .. "YPos"] = TIMER_DEFAULTS[key].y
        db[key .. "Size"] = TIMER_DEFAULTS[key].size
        BBF.RefreshCastBarTimerOptions()
        BBF.CastBarTimerCaller()
    end

    local function CreateTimerPopup(key)
        local f = CreateFrame("Frame", "BBF_" .. key .. "OptionsFrame", UIParent, "DefaultPanelFlatTemplate")
        f.key = key
        f.dropdowns, f.sliders = {}, {}
        f:SetSize(240, 340)
        f:SetPoint("CENTER")
        f:SetFrameStrata("FULLSCREEN_DIALOG")
        BBF.TrackPopup(f)
        f:SetFrameLevel(550)
        f:SetIgnoreParentAlpha(true)
        f:SetTitle(L[TIMER_TITLES[key]])

        f.closeButton = CreateFrame("Button", nil, f, "UIPanelCloseButton")
        f.closeButton:SetFrameLevel((f.TitleContainer or f):GetFrameLevel() + 10)
        f.closeButton:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, 0)
        f.closeButton:SetScript("OnClick", function()
            f:Hide()
        end)

        f.bg = f:CreateTexture(nil, "BACKGROUND")
        f.bg:SetPoint("TOPLEFT", f, "TOPLEFT", 7, -3)
        f.bg:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -3, 3)
        f.bg:SetColorTexture(0.08, 0.08, 0.08, 1)
        f:EnableMouse(true)
        f:SetMovable(true)
        f:SetClampedToScreen(true)
        f:RegisterForDrag("LeftButton")
        f:SetScript("OnDragStart", f.StartMoving)
        f:SetScript("OnDragStop", f.StopMovingOrSizing)

        local function CreateLine(text, anchor, y)
            local line = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            line:SetPoint("TOP", anchor, anchor == f and "TOP" or "BOTTOM", 0, y)
            line:SetText(text)
            return line
        end

        local function CreateRowDropdown(anchor, setupMenu)
            local dropdown = CreateLegacySizedDropdown(f, 160)
            dropdown:SetPoint("TOP", anchor, "BOTTOM", 0, -2)
            dropdown:SetupMenu(setupMenu)
            table.insert(f.dropdowns, dropdown)
            return dropdown
        end

        local function CreatePointDropdown(anchor, setting, onSelect)
            return CreateRowDropdown(anchor, function(_, rootDescription)
                for _, point in ipairs(TIMER_POINTS) do
                    rootDescription:CreateRadio(L["Timer_Point_" .. point], function()
                        return BetterBlizzFramesDB[setting] == point
                    end, function()
                        BetterBlizzFramesDB[setting] = point
                        if onSelect then
                            onSelect(point)
                        end
                        RefreshPopup(f)
                        BBF.CastBarTimerCaller()
                    end)
                end
            end)
        end

        local timerPoint = CreatePointDropdown(CreateLine(L["Timer_Anchor_Timers"], f, -36), key .. "Anchor")
        local castbarPoint = CreatePointDropdown(CreateLine(L["Timer_To_Castbars"], timerPoint.Background, -1), key .. "RelativeAnchor")

        local function CreatePopupSlider(row, label, setting, minValue, maxValue, step)
            local slider = CreateSlider(f, label, minValue, maxValue, step, setting, nil, 150)
            slider:SetPoint("TOP", castbarPoint.Background, "BOTTOM", 0, -34 - row * 37)
            slider.bbfElement = setting
            table.insert(f.sliders, slider)
        end

        CreatePopupSlider(0, L["Size"], key .. "Size", 6, 30, 1)
        CreatePopupSlider(1, L["X_Offset"], key .. "XPos", -100, 100, 0.5)
        CreatePopupSlider(2, L["Y_Offset"], key .. "YPos", -100, 100, 0.5)

        local reset = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
        reset:SetText(L["Reset"])
        reset:SetSize(80, 22)
        reset:SetPoint("BOTTOM", f, "BOTTOM", 0, 12)
        reset:SetScript("OnClick", function()
            BBF.ResetCastBarTimerPosition(key)
        end)

        return f
    end

    function BBF.OpenCastBarTimerOptions(key)
        local f = popups[key]
        if f then
            f:SetShown(not f:IsShown())
        else
            f = CreateTimerPopup(key)
            popups[key] = f
        end
        RefreshPopup(f)
    end
end

local function CreateMenuSlider(rootDescription, label, element, minValue, maxValue, stepValue, onValueChanged, tooltipTitle, tooltipText)
    local owner = {}
    local sliderEvent = MinimalSliderWithSteppersMixin.Event.OnValueChanged
    local sliderDescription = rootDescription:CreateTemplate("MinimalSliderWithSteppersTemplate")
    sliderDescription:AddInitializer(function(frame)
        frame:SetSize(180, 45)
        frame.Slider:ClearAllPoints()
        frame.Slider:SetPoint("TOPLEFT", frame, "TOPLEFT", 19, -5)
        frame.Slider:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -19, 0)
        frame.bbfMinValue, frame.bbfMaxValue = minValue, maxValue
        frame.bbfTooltipTitle, frame.bbfTooltipText = tooltipTitle, tooltipText
        frame:Init(BetterBlizzFramesDB[element] or minValue, minValue, maxValue, math.floor((maxValue - minValue) / stepValue + 0.5), {
            [MinimalSliderWithSteppersMixin.Label.Top] = function(value)
                return string.format("%s: %.2f", label, value)
            end,
        })
        frame:RegisterCallback(sliderEvent, function(_, value)
            value = math.floor(value / stepValue + 0.5) * stepValue
            BetterBlizzFramesDB[element] = value
            onValueChanged(value)
        end, owner)

        if not frame.bbfEditBox then
            local editBox = CreateFrame("EditBox", nil, frame, "InputBoxTemplate")
            editBox:SetAutoFocus(false)
            editBox:SetSize(50, 20)
            editBox:SetPoint("CENTER", frame.Slider, "CENTER")
            editBox:SetFrameLevel(frame.Slider:GetFrameLevel() + 5)
            editBox:SetFontObject(GameFontHighlightSmall)
            editBox:SetScript("OnEscapePressed", editBox.Hide)
            editBox:SetScript("OnEnterPressed", function(self)
                local value = tonumber(self:GetText())
                if value and frame.bbfMinValue then
                    frame:SetValue(math.min(math.max(value, frame.bbfMinValue), frame.bbfMaxValue))
                end
                self:Hide()
            end)
            editBox:Hide()
            frame.bbfEditBox = editBox

            SliderRightClick(frame.Slider, function()
                if frame.bbfMinValue then
                    editBox:SetText("")
                    editBox:Show()
                    editBox:SetFocus()
                end
            end, frame)
            frame.Slider:HookScript("OnEnter", function(slider)
                if not frame.bbfTooltipTitle then return end
                GameTooltip:SetOwner(slider, "ANCHOR_RIGHT")
                GameTooltip:AddLine(frame.bbfTooltipTitle, NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b)
                GameTooltip:AddLine(frame.bbfTooltipText, 1, 1, 1, true)
                GameTooltip:Show()
            end)
            frame.Slider:HookScript("OnLeave", function()
                if frame.bbfTooltipTitle then
                    GameTooltip:Hide()
                end
            end)
        end
    end)
    sliderDescription:AddResetter(function(frame)
        frame:UnregisterCallback(sliderEvent, owner)
        frame.bbfMinValue, frame.bbfMaxValue = nil, nil
        frame.bbfTooltipTitle, frame.bbfTooltipText = nil, nil
        if frame.bbfEditBox then
            frame.bbfEditBox:Hide()
        end
        frame.Slider:ClearAllPoints()
        frame.Slider:SetPoint("TOPLEFT", frame, "TOPLEFT", 19, 0)
        frame.Slider:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -19, 0)
    end)
    return sliderDescription
end

local function CreateMultiSelectDropdown(label, parent, options, width, onChange, setupTop, maxRows)
    local dropdown = CreateFrame("DropdownButton", nil, parent, "WowStyle1DropdownTemplate")
    dropdown:SetWidth(width or 120)
    dropdown.options = options

    function dropdown:ToggleOption(option)
        local proxy = option.checkbox or (option.proxy and checkboxByOption[option.key])
        if proxy then
            proxy:SetChecked(BetterBlizzFramesDB[option.key] and true or false)
            proxy:Click()
            return
        end
        local value = BetterBlizzFramesDB[option.key]
        if option.triState then
            BetterBlizzFramesDB[option.key] = (value == true and "exclude") or (value ~= "exclude")
        else
            BetterBlizzFramesDB[option.key] = not value
        end
        if option.onChange then
            option.onChange(BetterBlizzFramesDB[option.key])
        end
        if onChange then
            onChange(option.key, BetterBlizzFramesDB[option.key])
        end
    end

    function dropdown:OpenOptionColor(option, onPicked)
        local c = BetterBlizzFramesDB[option.colorKey]
        local r, g, b = c[1], c[2], c[3]
        local function Apply(nr, ng, nb)
            BetterBlizzFramesDB[option.colorKey] = { nr, ng, nb }
            if onChange then
                onChange(option.colorKey, BetterBlizzFramesDB[option.colorKey])
            end
            if onPicked then
                onPicked()
            end
        end
        ColorPickerFrame:SetupColorPickerAndShow({
            r = r, g = g, b = b,
            swatchFunc = function() Apply(ColorPickerFrame:GetColorRGB()) end,
            cancelFunc = function() Apply(r, g, b) end,
        })
    end

    local function AddCheckbox(rootDescription, option)
        if option.spacer then
            MenuSpacer(rootDescription)
            return
        end
        local function UpdateCrossTooltip(button)
            if BetterBlizzFramesDB[option.key] == "exclude" then
                GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
                GameTooltip:SetText(option.crossTooltip, 1, 1, 1, 1, true)
                GameTooltip:Show()
            elseif GameTooltip:GetOwner() == button then
                GameTooltip:Hide()
            end
        end
        local checkbox
        checkbox = rootDescription:CreateCheckbox(option.label,
            function()
                local value = BetterBlizzFramesDB[option.key]
                if option.triState then return value == true end
                return value and true or false
            end,
            function(_, inputData)
                if option.onRightClick and inputData and inputData.buttonName == "RightButton" then
                    option.onRightClick()
                    local owner = GameTooltip:GetOwner()
                    local onEnter = checkbox:GetOnEnter()
                    if owner and onEnter and GameTooltip:IsShown() then
                        onEnter(owner, checkbox)
                    end
                    return
                end
                dropdown:ToggleOption(option)
                if option.triState then
                    C_Timer.After(0, function()
                        local focus = GetMouseFoci()[1]
                        if focus then
                            UpdateCrossTooltip(focus)
                        end
                    end)
                end
            end)
        if option.triState then
            checkbox:SetOnEnter(UpdateCrossTooltip)
            checkbox:SetOnLeave(function(button)
                if GameTooltip:GetOwner() == button then
                    GameTooltip:Hide()
                end
            end)
            checkbox:AddInitializer(function(button)
                if BetterBlizzFramesDB[option.key] ~= "exclude" then return end
                local cross = button:AttachTexture()
                cross:SetTexture("Interface\\RaidFrame\\ReadyCheck-NotReady")
                cross:SetSize(14, 14)
                cross:SetPoint("CENTER", button.leftTexture1, "CENTER", 0, 0)
                local layer, sub = button.leftTexture1:GetDrawLayer()
                cross:SetDrawLayer(layer, sub + 1)
            end)
        end
        if dropdown.flashOption == option then
            BBF.FlashMenuOption(checkbox)
        end
        if option.onRightClick then
            checkbox:AddInitializer(function(button)
                button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
            end)
            checkbox:AddResetter(function(button)
                button:RegisterForClicks("LeftButtonUp")
            end)
        end
        if option.colorKey then
            checkbox:AddInitializer(function(button)
                local c = BetterBlizzFramesDB[option.colorKey]
                local edge = button:AttachTexture()
                edge:SetDrawLayer("ARTWORK", 5)
                edge:SetColorTexture(1, 1, 1)
                edge:SetSize(14, 14)
                edge:SetPoint("RIGHT", -1, 0)
                local inner = button:AttachTexture()
                inner:SetDrawLayer("ARTWORK", 6)
                inner:SetColorTexture(0, 0, 0)
                inner:SetSize(12, 12)
                inner:SetPoint("CENTER", edge)
                local fill = button:AttachTexture()
                fill:SetDrawLayer("ARTWORK", 7)
                fill:SetColorTexture(c[1], c[2], c[3])
                fill:SetSize(10, 10)
                fill:SetPoint("CENTER", edge)
                local hit = MenuTemplates.AttachBasicButton(button, 16, 16)
                hit:SetPoint("CENTER", edge)
                hit:SetScript("OnClick", function()
                    dropdown:CloseMenu()
                    dropdown:OpenOptionColor(option)
                end)
            end)
        end
        if option.enabled then
            checkbox:SetEnabled(option.enabled)
        end
        if option.tooltip then
            checkbox:SetTooltip(function(tooltip)
                GameTooltip_SetTitle(tooltip, option.tooltipTitle or option.label, NORMAL_FONT_COLOR)
                GameTooltip_AddHighlightLine(tooltip, option.tooltip, true)
                local extra = option.tooltipExtra and option.tooltipExtra()
                if extra then
                    tooltip:AddLine(extra, 1, 1, 1, true)
                end
            end)
        end
    end

    local function BuildColumns()
        local groups, current, tooTall = {}, nil, false
        for _, option in ipairs(options) do
            if option.header or not current then
                current = { header = option.header, items = {} }
                table.insert(groups, current)
            end
            if not option.header then
                table.insert(current.items, option)
                tooTall = tooTall or #current.items > maxRows
            end
        end
        if not tooTall then return end
        local columns = {}
        for _, group in ipairs(groups) do
            for i = 1, math.max(1, math.ceil(#group.items / maxRows)) do
                local column = { header = i == 1 and group.header }
                for row = 1, maxRows do
                    column[row] = group.items[(i - 1) * maxRows + row]
                end
                table.insert(columns, column)
            end
        end
        return columns
    end

    local function GenerateMenu(owner, rootDescription)
        if setupTop then
            setupTop(rootDescription)
        end
        local columns = maxRows and BuildColumns()
        if columns then
            rootDescription:SetGridMode(MenuConstants.VerticalGridDirection, #columns)
            for _, column in ipairs(columns) do
                if column.header then
                    MenuTitle(rootDescription, column.header)
                else
                    MenuSpacer(rootDescription)
                end
                for row = 1, maxRows do
                    if column[row] then
                        AddCheckbox(rootDescription, column[row])
                    else
                        MenuSpacer(rootDescription)
                    end
                end
            end
            return
        end
        for _, option in ipairs(options) do
            if option.header then
                MenuTitle(rootDescription, option.header)
            else
                AddCheckbox(rootDescription, option)
            end
        end
    end
    dropdown.menuGenerator = GenerateMenu
    dropdown:SetDefaultText(label)
    dropdown.selectionText = function() return label end
    dropdown:SetSelectionText(dropdown.selectionText)
    dropdown:SetupMenu(GenerateMenu)
    local setSelectionText = dropdown.SetSelectionText
    function dropdown:SetSelectionText(selectionText)
        self.selectionText = selectionText
        setSelectionText(self, selectionText)
        self:GenerateMenu()
    end

    table.insert(dropdownList, { dropdown = dropdown, label = label, options = options })

    return dropdown
end

local function CreateBlockedOverlay(checkbox, title, text)
    local overlay = CreateFrame("Frame", nil, checkbox:GetParent())
    overlay:SetPoint("LEFT", checkbox, "LEFT", 0, 0)
    overlay:SetSize(checkbox:GetWidth() + checkbox.Text:GetStringWidth() + 6, checkbox:GetHeight())
    overlay:SetFrameLevel(checkbox:GetFrameLevel() + 5)
    overlay:EnableMouse(true)
    CreateTooltipTwo(overlay, title, "|cffff4d4d" .. text .. "|r")
    return overlay
end

local function CreateCheckbox(option, label, parent, cvarName, extraFunc)
    local checkBox = CreateFrame("CheckButton", nil, parent, "InterfaceOptionsCheckButtonTemplate")
    checkBox.Text:SetText(label)
    checkBox:SetSize(23,23)
    checkBox.Text:SetFont(fontSmall, 12)

    checkBox.dbKey = option
    if option and not checkboxByOption[option] then
        checkboxByOption[option] = checkBox
    end

    checkBox.bbfMouseDownHandlers = {}
    local hookScript, setScript = checkBox.HookScript, checkBox.SetScript
    function checkBox:HookScript(scriptType, handler, ...)
        if scriptType == "OnMouseDown" then
            table.insert(self.bbfMouseDownHandlers, handler)
        end
        return hookScript(self, scriptType, handler, ...)
    end
    function checkBox:SetScript(scriptType, handler, ...)
        if scriptType == "OnMouseDown" then
            self.bbfMouseDownHandlers = { handler }
        end
        return setScript(self, scriptType, handler, ...)
    end

    table.insert(checkBoxList, {checkbox = checkBox, label = label})

    local function UpdateOption(value)
        if option == 'friendlyFrameClickthrough' and BBF.checkCombatAndWarn() then
            return
        end

        local function SetChecked()
            if BetterBlizzFramesDB.hasCheckedUi then
                BetterBlizzFramesDB[option] = value
                checkBox:SetChecked(value)
            else
                C_Timer.After(0.1, function()
                    SetChecked()
                end)
            end
        end
        SetChecked()

        local grandparent = parent:GetParent()

        if parent:GetObjectType() == "CheckButton" and (parent:GetChecked() == false or (grandparent:GetObjectType() == "CheckButton" and grandparent:GetChecked() == false)) then
            checkBox:Disable()
            checkBox:SetAlpha(0.5)
        else
            checkBox:Enable()
            checkBox:SetAlpha(1)
        end

        if extraFunc and not BetterBlizzFramesDB.wasOnLoadingScreen and BetterBlizzFrames.guiLoaded then
            extraFunc(option, value)
        end

        if not BetterBlizzFramesDB.wasOnLoadingScreen then
            BBF.UpdateUserTargetSettings()
        end

        if BBF.nameLayoutSettings[option] and not BetterBlizzFramesDB.wasOnLoadingScreen and BetterBlizzFrames.guiLoaded then
            BBF.RefreshNameLayouts()
        end

        if not BetterBlizzFramesDB.wasOnLoadingScreen and BetterBlizzFramesDB.playerAuraFiltering then
            BBF.RefreshAllAuraFrames()
        end
        --BBF.Print("Checkbox option '" .. option .. "' changed to:", value)
    end

    UpdateOption(BetterBlizzFramesDB[option])

    checkBox:HookScript("OnClick", function(_, _, _)
        UpdateOption(checkBox:GetChecked())
    end)

    return checkBox
end




function BBF.GetListSearchFilter(listName)
    return BBF[listName .. "SearchFilter"] or ""
end

function BBF.SetListSearchFilter(listName, text)
    BBF[listName .. "SearchFilter"] = text or ""
end

local function deleteEntry(listName, key)
    if not key then return end

    local entry = BetterBlizzFramesDB[listName][key]

    if not entry then
        if key == "example aura :3 (delete me)" then
            entry = BetterBlizzFramesDB[listName]["example"]
            key = "example"
        end
    end

    if entry then
        if entry.id then
            local spellInfo = C_Spell.GetSpellInfo(entry.id)
            local spellName = spellInfo and spellInfo.name
            local icon = spellInfo and (spellInfo.iconID or spellInfo.originalIconID)
            if spellName and icon then
                local iconString = "|T" .. icon .. ":16:16:0:0|t"
                BBF.Print(string.format(L["Print_Removed_From_List"], iconString .. " " .. spellName .. " (" .. BBF.FormatSpellIDs(entry.id, entry.ids) .. ")"))
            elseif entry.name then
                BBF.Print(string.format(L["Print_Removed_From_List"], entry.name .. " (" .. BBF.FormatSpellIDs(entry.id, entry.ids) .. ")"))
            else
                BBF.Print(string.format(L["Print_Removed_ID_Not_Found"], entry.id))
            end
        else
            BBF.Print(string.format(L["Print_Removed_From_List"], entry.name))
        end

        BetterBlizzFramesDB[listName][key] = nil
    end

    BBF.SetListSearchFilter(listName, "")

    if SettingsPanel:IsShown() then
        if BBF[listName.."Refresh"] then
            BBF[listName.."Refresh"]()
        end
    else
        BBF[listName.."DelayedUpdate"] = BBF[listName.."Refresh"]
    end

    BBF.RefreshAllAuraFrames()
end

local lists = { "auraBlacklist", "auraWhitelist" }

for _, listName in ipairs(lists) do
    -- Create static popup dialogs for duplicate confirmations
    BBF.popupBuilders["BBF_DUPLICATE_NPC_CONFIRM_" .. listName] = function() return {
        text = L["Dialog_Duplicate_Entry"],
        buttons = {
            {
                text = L["Yes"],
                onClick = function()
                    local key = BBF[listName .. "EntryToDelete"]
                    BBF[listName .. "EntryToDelete"] = nil
                    deleteEntry(listName, key)
                end,
            },
            { text = L["No"] },
        },
    } end

    -- Create static popup dialogs for delete confirmations
    BBF.popupBuilders["BBF_DELETE_NPC_CONFIRM_" .. listName] = function() return {
        text = L["Dialog_Confirm_Delete"],
        buttons = {
            {
                text = L["Yes"],
                onClick = function()
                    local key = BBF[listName .. "EntryToDelete"]
                    BBF[listName .. "EntryToDelete"] = nil
                    deleteEntry(listName, key)
                end,
            },
            { text = L["No"] },
        },
    } end
end

BBF.popupBuilders["BBF_DUPLICATE_UPDATE_OR_DELETE"] = function()
    return {
        text = L["Dialog_Duplicate_Blacklist"],
        buttons = {
            {
                text = L["Update_And_Always_Hide"],
                onClick = function()
                    BBF["auraBlacklist"](BBF.auraBlacklistEntryToDelete, "auraBlacklist", nil, true)
                end,
            },
            { text = L["Delete_From_Blacklist"] },
        },
        OnCancel = function()
            deleteEntry("auraBlacklist", BBF.auraBlacklistEntryToDelete)
        end,
    }
end


local function addOrUpdateEntry(inputText, listName, addShowMineTag, skipRefresh, color, ids)
    local name, comment = strsplit("/", inputText, 2)
    name = strtrim(name or "")
    comment = comment and strtrim(comment) or nil
    local id = ids and ids[1] or tonumber(name)
    local printMsg
    local spellName
    local icon
    local iconString

    if not id then
        local editBox = listName and BBF[listName.."EditBox"]
        if editBox then
            editBox:SetText("")
            BBF.SetListSearchFilter(listName, "")
            if BBF[listName.."Refresh"] then
                BBF[listName.."Refresh"]()
            end
        end
        if name ~= "" then
            BBF.FindSpellIDsByName(name, function(found)
                if found then
                    addOrUpdateEntry(inputText, listName, addShowMineTag, skipRefresh, color, found)
                else
                    BBF.Print(string.format(L["Print_No_Spell_Found_Name"], name))
                end
            end)
        end
        return
    end

    ids = ids and ids[2] and ids or nil
    local idText = BBF.FormatSpellIDs(id, ids)

    -- Check if there's a numeric ID within the name and clear the name if found
    if id then
        local spellInfo = C_Spell.GetSpellInfo(id)
        spellName = spellInfo and spellInfo.name
        icon = spellInfo and (spellInfo.iconID or spellInfo.originalIconID)
        name = spellName or ""

        if not spellName then
            BBF.Print(string.format(L["Print_No_Spell_Found"], id))
            return
        end

        if icon then
            iconString = "|T" .. icon .. ":16:16:0:0|t"
        else
            iconString = ""
        end

        -- Check if the spell is being added to blacklist or whitelist
        if listName == "auraBlacklist" then
            printMsg = iconString .. " " .. spellName .. " (" .. idText .. ")" .. L["Print_Added_To_Blacklist_With_Icon"]
        elseif listName == "auraWhitelist" then
            printMsg = iconString .. " " .. spellName .. " (" .. idText .. ")" .. L["Print_Added_To_Whitelist_With_Icon"]
        end
    end

    if (name ~= "" or id) then
        local key = id or string.lower(name)  -- Use id if available, otherwise use name
        local isDuplicate = false

        -- Directly check if the key already exists in the list
        if BetterBlizzFramesDB[listName][key] then
            if listName == "auraBlacklist" then
                local hasShowMineTag = BetterBlizzFramesDB[listName][key].showMine
                if addShowMineTag and not hasShowMineTag then
                    -- do nothing, adds tag
                elseif not addShowMineTag and hasShowMineTag then
                    -- do nothing, removes tag
                else
                    isDuplicate = true
                    BBF[listName .. "EntryToDelete"] = key
                    if addShowMineTag then
                        BBF.DuplicateWithTag = true
                    end
                end
            elseif listName == "auraWhitelist" then
                isDuplicate = true
                BBF[listName .. "EntryToDelete"] = key
            end
        end

        if isDuplicate then
            if BBF.DuplicateWithTag then
                BBF.ShowPopup("BBF_DUPLICATE_UPDATE_OR_DELETE")
                BBF.DuplicateWithTag = nil
            else
                BBF.ShowPopup("BBF_DUPLICATE_NPC_CONFIRM_" .. listName)
            end
        else
            -- Initialize the new entry with appropriate structure
            local newEntry = {
                name = name,
                id = id,
                ids = ids,
                comment = comment or nil,
            }

            if listName == "auraWhitelist" then
                newEntry = {name = name, id = id, ids = ids, comment = comment or nil, color = {0,1,0,1}}
            end

            -- if color then
            --     --newEntry.color = {1,0.501960813999176,0,1} -- offensive
            --     --newEntry.color = {1,0.6627451181411743,0.9450981020927429,1} -- defensive
            --     newEntry.color = {0,1,1,1} -- mobility
            --     --newEntry.color = {0,1,0,1} --muy importante
            --     newEntry.important = true
            --     newEntry.enlarged = true
            -- end

            -- If adding to auraBlacklist and addShowMineTag is true, set showMine to true
            if addShowMineTag and listName == "auraBlacklist" then
                newEntry.showMine = true
                if id then
                    printMsg = iconString .. " " .. spellName .. " (" .. idText .. ")" .. L["Print_Added_To_Blacklist_With_Tag"]
                end
            end

            -- Add the new entry to the list using key
            BetterBlizzFramesDB[listName][key] = newEntry

            BBF.SetListSearchFilter(listName, "")

            if not skipRefresh then
                if BBF[listName.."Refresh"] then
                    BBF[listName.."Refresh"]()
                end
            else
                if SettingsPanel:IsShown() then
                    if BBF[listName.."Refresh"] then
                        BBF[listName.."Refresh"]()
                    end
                else
                    BBF[listName.."DelayedUpdate"] = BBF[listName.."Refresh"]
                end
            end

            if printMsg then
                BBF.Print(printMsg)
            end

        end
    end

    BBF.RefreshAllAuraFrames()
    if BBF[listName.."EditBox"] then
        BBF[listName.."EditBox"]:SetText("")  -- Clear the EditBox
    end
end
BBF["auraBlacklist"] = addOrUpdateEntry
BBF["auraWhitelist"] = addOrUpdateEntry







function BBF.TintGlowSwatch(texture, colorKey, r, g, b)
    if not texture then return end
    local c = BetterBlizzFramesDB[colorKey]
    if type(c) == "table" and c[1] then
        texture:SetVertexColor(c[1], c[2] or 0, c[3] or 0)
    else
        texture:SetVertexColor(r, g, b)
    end
end

function BBF.UpdateEnlargedGlowSwatch(button)
    local swatch = button.checkBoxEnlarged and button.checkBoxEnlarged.swatch
    if not swatch then return end

    local data = button.npcData
    local show = (data and data.enlarged and data.important) and true or false
    swatch:SetShown(show)
    if show then
        BBF.TintGlowSwatch(swatch, "auraEnlargedGlowColor", 1, 0.5, 0)
    end
end

function BBF.UpdateOnlyMineBadge(box, on)
    if not box.onlyMineBadge then
        if not on then return end
        local badge = box:CreateTexture(nil, "OVERLAY", nil, 7)
        badge:SetAtlas("UI-HUD-UnitFrame-Player-Group-FriendOnlineIcon")
        badge:SetSize(11, 11)
        badge:SetPoint("BOTTOMRIGHT", box, "BOTTOMRIGHT", 1, 1)
        box.onlyMineBadge = badge
    end
    box.onlyMineBadge:SetShown(on and true or false)
    if GameTooltip:IsOwned(box) then box:GetScript("OnEnter")(box) end
end

function BBF.HookOnlyMineCheck(box, hint)
    box:HookScript("OnEnter", function(self)
        if not (self.onlyMineBadge and self.onlyMineBadge:IsShown()) then return end
        for i = 1, GameTooltip:NumLines() do
            local line = _G["GameTooltipTextLeft" .. i]
            local text = line:GetText()
            local _, e
            if text then _, e = text:find(hint, 1, true) end
            if e then
                line:SetText(text:sub(1, e) .. " |A:ParagonReputation_Checkmark:15:15|a" .. text:sub(e + 1))
                GameTooltip:Show()
                return
            end
        end
    end)
end

function BBF.RefreshAuraGlowSwatches()
    for _, button in ipairs(BBF.auraWhitelistTextLines or {}) do
        if button.checkBoxImportant then
            BBF.TintGlowSwatch(button.checkBoxImportant.swatch, "auraWhitelistImportantGlowColor", 0, 1, 0)
        end
        BBF.UpdateEnlargedGlowSwatch(button)
        if button.checkBoxPandemic then
            BBF.TintGlowSwatch(button.checkBoxPandemic.swatch, "auraPandemicGlowColor", 1, 0, 0)
        end
    end
    if BBF.auraImportantHeaderIcon then
        BBF.TintGlowSwatch(BBF.auraImportantHeaderIcon, "auraWhitelistImportantGlowColor", 0, 1, 0)
    end
end

function BBF.OpenAuraGlowColor(colorKey, dr, dg, db)
    local color = BetterBlizzFramesDB[colorKey]
    if type(color) ~= "table" then
        color = { dr, dg, db, 1 }
        BetterBlizzFramesDB[colorKey] = color
    end

    local r, g, b = color[1] or dr, color[2] or dg, color[3] or db
    local a = color[4] or 1

    local function Apply()
        color[1], color[2], color[3], color[4] = r, g, b, a
        BBF.RefreshAuraGlowSwatches()
        BBF.RefreshAllAuraFrames()
    end

    ColorPickerFrame.previousValues = { r = r, g = g, b = b, a = a }
    ColorPickerFrame:SetupColorPickerAndShow({
        r = r, g = g, b = b, opacity = a, hasOpacity = true,
        swatchFunc = function()
            r, g, b = ColorPickerFrame:GetColorRGB()
            Apply()
        end,
        opacityFunc = function()
            a = ColorPickerFrame:GetColorAlpha()
            Apply()
        end,
        cancelFunc = function(previousValues)
            if not previousValues then return end
            r, g, b, a = previousValues.r, previousValues.g, previousValues.b, previousValues.a
            Apply()
        end,
    })
end

local function CreateList(subPanel, listName, listData, refreshFunc, extraBoxes, width, pos)
    -- Create the scroll frame
    local scrollFrame = CreateFrame("ScrollFrame", nil, subPanel, "UIPanelScrollFrameTemplate")
    scrollFrame:SetSize(width or 322, 270)
    if not pos then
        scrollFrame:SetPoint("TOPLEFT", 10, -10)
    else
        scrollFrame:SetPoint("TOPLEFT", -48, -10)
    end

    -- Create the content frame
    local contentFrame = CreateFrame("Frame", nil, scrollFrame)
    contentFrame:SetSize(width or 322, 270)
    scrollFrame:SetScrollChild(contentFrame)

    local textLines = {}
    BBF[listName.."TextLines"] = textLines
    BBF[listName.."ExtraBoxes"] = extraBoxes
    local framePool = {}
    BBF[listName.."EntryToDelete"] = nil
    BBF.SetListSearchFilter(listName, "")

    local function GetList()
        local live = BetterBlizzFramesDB and BetterBlizzFramesDB[listName]
        if type(live) == "table" and live ~= listData then
            listData = live
        end
        return listData or {}
    end

    -- Function to update the background colors of the entries
    local function updateBackgroundColors()
        for i, button in ipairs(textLines) do
            local bg = button.bgImg
            if i % 2 == 0 then
                bg:SetColorTexture(0.3, 0.3, 0.3, 0.1)  -- Dark color for even lines
            else
                bg:SetColorTexture(0.3, 0.3, 0.3, 0.3)  -- Light color for odd lines
            end
        end
    end

    local function createOrUpdateTextLineButton(npc, index, extraBoxes)
        local button

        -- Reuse frame from the pool if available
        if framePool[index] then
            button = framePool[index]
            button:Show()
        else
            -- Create a new frame if pool is exhausted
            button = CreateFrame("Frame", nil, contentFrame)
            button:SetSize((width and width - 12) or (322 - 12), 20)
            button:SetPoint("TOPLEFT", 10, -(index - 1) * 20)

            -- Background
            local bg = button:CreateTexture(nil, "BACKGROUND")
            bg:SetAllPoints()
            button.bgImg = bg  -- Store the background texture for later updates

            -- Icon
            local iconTexture = button:CreateTexture(nil, "OVERLAY")
            iconTexture:SetSize(20, 20)  -- Same height as the button
            iconTexture:SetPoint("LEFT", button, "LEFT", 0, 0)
            button.iconTexture = iconTexture

            -- Text
            local text = button:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            text:SetPoint("LEFT", button, "LEFT", 25, 0)
            button.text = text
            text:SetFont(fontSmall, 13)

            -- Delete Button
            local deleteButton = CreateFrame("Button", nil, button, "UIPanelButtonTemplate")
            deleteButton:SetSize(20, 20)
            deleteButton:SetPoint("RIGHT", button, "RIGHT", 4, 0)
            deleteButton:SetText("X")
            deleteButton:SetScript("OnClick", function()
                local npc = button.npcData
                local key = npc and (npc.id or (type(npc.name) == "string" and npc.name ~= "" and npc.name:lower()))
                if not key then return end
                if IsShiftKeyDown() then
                    deleteEntry(listName, key)
                else
                    BBF[listName .. "EntryToDelete"] = key
                    BBF.ShowPopup("BBF_DELETE_NPC_CONFIRM_" .. listName)
                end
            end)
            button.deleteButton = deleteButton

            -- Save button to the pool
            framePool[index] = button
        end

        -- Update button's content
        button.npcData = npc
        local displayText
        if npc.id then
            local idText = npc.ids and (npc.id .. " +" .. (#npc.ids - 1)) or npc.id
            displayText = string.format("%s (%s)", (npc.name or C_Spell.GetSpellName(npc.id) or L["Name_Missing"]), idText)  -- Display as "Name (id)"
        else
            displayText = npc.name  -- Display just the name if there's no id
        end
        button.text:SetText(displayText)
        button.text:SetTextColor(1, 1, 0, 1)
        button.iconTexture:SetTexture(C_Spell.GetSpellTexture(npc.id or npc.name))

        if extraBoxes then
            if not button.checkBoxPandemic then
                local checkBoxPandemic = CreateFrame("CheckButton", nil, button, "UICheckButtonTemplate")
                checkBoxPandemic:SetSize(24, 24)
                checkBoxPandemic:SetPoint("RIGHT", button.deleteButton, "LEFT", 0, 0)
                checkBoxPandemic:SetScript("OnClick", function(self)
                    if not button.npcData then return end
                    button.npcData.pandemic = self:GetChecked() and true or nil
                    BBF.RefreshAllAuraFrames()
                end)
                local swatch = checkBoxPandemic:CreateTexture(nil, "ARTWORK", nil, 1)
                swatch:SetAtlas("newplayertutorial-drag-slotgreen")
                swatch:SetDesaturated(true)
                swatch:SetSize(27, 27)
                swatch:SetPoint("CENTER", checkBoxPandemic, "CENTER", -0.5, 0.5)
                checkBoxPandemic.swatch = swatch
                button.checkBoxPandemic = checkBoxPandemic
                CreateTooltipTwo(checkBoxPandemic, L["Pandemic_Glow"],
                    L["Tooltip_Pandemic_Glow_Entry"], nil, "ANCHOR_TOPRIGHT")
            end
            if not button.checkBoxImportant then
                local checkBoxImportant = CreateFrame("CheckButton", nil, button, "UICheckButtonTemplate")
                checkBoxImportant:SetSize(24, 24)
                checkBoxImportant:SetPoint("RIGHT", button.checkBoxPandemic, "LEFT", 0, 0)
                checkBoxImportant:SetScript("OnClick", function(self)
                    if not button.npcData then return end
                    local checked = self:GetChecked() and true or nil
                    button.npcData.important = checked
                    if not checked then
                        button.npcData.onlyImportantMine = nil
                        BBF.UpdateOnlyMineBadge(self, false)
                    end
                    if checked then
                        button.npcData.pandemic = nil
                        button.checkBoxPandemic:SetChecked(false)
                        DisableElement(button.checkBoxPandemic)
                    elseif not button.npcData.enlarged then
                        EnableElement(button.checkBoxPandemic)
                    end
                    BBF.UpdateEnlargedGlowSwatch(button)
                    BBF.RefreshAllAuraFrames()
                end)
                local swatch = checkBoxImportant:CreateTexture(nil, "ARTWORK", nil, 1)
                swatch:SetAtlas("newplayertutorial-drag-slotgreen")
                swatch:SetDesaturated(true)
                swatch:SetSize(27, 27)
                swatch:SetPoint("CENTER", checkBoxImportant, "CENTER", -0.5, 0.5)
                checkBoxImportant.swatch = swatch
                checkBoxImportant:HookScript("OnMouseDown", function(self, mouseButton)
                    if mouseButton ~= "RightButton" then return end
                    if IsShiftKeyDown() then
                        if not button.npcData then return end
                        if self:GetChecked() then
                            button.npcData.onlyImportantMine = (not button.npcData.onlyImportantMine) or nil
                        else
                            self:SetChecked(true)
                            self:GetScript("OnClick")(self)
                            button.npcData.onlyImportantMine = true
                        end
                        BBF.UpdateOnlyMineBadge(self, button.npcData.onlyImportantMine)
                        BBF.RefreshAllAuraFrames()
                    else
                        BBF.OpenAuraGlowColor("auraWhitelistImportantGlowColor", 0, 1, 0)
                    end
                end)
                button.checkBoxImportant = checkBoxImportant
                CreateTooltipTwo(checkBoxImportant, L["Important_Glow"],
                    L["Tooltip_Important_Glow_Entry"] .. "\n" .. L["Tooltip_Only_Glow_Mine"], nil, "ANCHOR_TOPRIGHT")
                BBF.HookOnlyMineCheck(checkBoxImportant, L["Tooltip_Only_Glow_Mine"])
            end
            if not button.checkBoxEnlarged then
                local checkBoxEnlarged = CreateFrame("CheckButton", nil, button, "UICheckButtonTemplate")
                checkBoxEnlarged:SetSize(24, 24)
                checkBoxEnlarged:SetPoint("RIGHT", button.checkBoxImportant, "LEFT", 0, 0)
                checkBoxEnlarged:SetScript("OnClick", function(self)
                    if not button.npcData then return end
                    local checked = self:GetChecked() and true or nil
                    button.npcData.enlarged = checked
                    if not checked then
                        button.npcData.onlyEnlargeMine = nil
                        BBF.UpdateOnlyMineBadge(self, false)
                    end
                    if checked then
                        button.npcData.pandemic = nil
                        button.checkBoxPandemic:SetChecked(false)
                        DisableElement(button.checkBoxPandemic)
                    elseif not button.npcData.important then
                        EnableElement(button.checkBoxPandemic)
                    end
                    BBF.UpdateEnlargedGlowSwatch(button)
                    BBF.RefreshAllAuraFrames()
                end)
                local swatch = checkBoxEnlarged:CreateTexture(nil, "ARTWORK", nil, 1)
                swatch:SetAtlas("newplayertutorial-drag-slotgreen")
                swatch:SetDesaturated(true)
                swatch:SetSize(27, 27)
                swatch:SetPoint("CENTER", checkBoxEnlarged, "CENTER", -0.5, 0.5)
                checkBoxEnlarged.swatch = swatch
                checkBoxEnlarged:HookScript("OnMouseDown", function(self, mouseButton)
                    if mouseButton ~= "RightButton" then return end
                    if IsShiftKeyDown() then
                        if not button.npcData then return end
                        if self:GetChecked() then
                            button.npcData.onlyEnlargeMine = (not button.npcData.onlyEnlargeMine) or nil
                        else
                            self:SetChecked(true)
                            self:GetScript("OnClick")(self)
                            button.npcData.onlyEnlargeMine = true
                        end
                        BBF.UpdateOnlyMineBadge(self, button.npcData.onlyEnlargeMine)
                        BBF.RefreshAllAuraFrames()
                    else
                        BBF.OpenAuraGlowColor("auraEnlargedGlowColor", 1, 0.5, 0)
                    end
                end)
                button.checkBoxEnlarged = checkBoxEnlarged
                CreateTooltipTwo(checkBoxEnlarged, L["Enlarged_Aura_Icon"],
                    L["Tooltip_Enlarged_Aura_Entry"] .. "\n" .. L["Tooltip_Only_Enlarge_Mine"], nil, "ANCHOR_TOPRIGHT")
                BBF.HookOnlyMineCheck(checkBoxEnlarged, L["Tooltip_Only_Enlarge_Mine"])
            end
            if not button.checkBoxOnlyMine then
                local checkBoxOnlyMine = CreateFrame("CheckButton", nil, button, "UICheckButtonTemplate")
                checkBoxOnlyMine:SetSize(24, 24)
                checkBoxOnlyMine:SetPoint("RIGHT", button.checkBoxEnlarged, "LEFT", 0, 0)
                checkBoxOnlyMine:SetScript("OnClick", function(self)
                    if not button.npcData then return end
                    button.npcData.onlyMine = self:GetChecked() and true or nil
                    BBF.RefreshAllAuraFrames()
                end)
                button.checkBoxOnlyMine = checkBoxOnlyMine
                CreateTooltipTwo(checkBoxOnlyMine, L["Only_My_Aura_Icon"], L["Tooltip_Only_My_Aura"], nil, "ANCHOR_TOPRIGHT")

                button.text:SetWidth((width or 322) - 161)
                button.text:SetWordWrap(false)
                button.text:SetJustifyH("LEFT")
            end
            button.checkBoxOnlyMine:SetChecked(button.npcData.onlyMine)

            BBF.TintGlowSwatch(button.checkBoxImportant.swatch, "auraWhitelistImportantGlowColor", 0, 1, 0)
            button.checkBoxImportant:SetChecked(button.npcData.important)
            BBF.UpdateOnlyMineBadge(button.checkBoxImportant, button.npcData.important and button.npcData.onlyImportantMine)

            BBF.UpdateEnlargedGlowSwatch(button)
            button.checkBoxEnlarged:SetChecked(button.npcData.enlarged)
            BBF.UpdateOnlyMineBadge(button.checkBoxEnlarged, button.npcData.enlarged and button.npcData.onlyEnlargeMine)

            BBF.TintGlowSwatch(button.checkBoxPandemic.swatch, "auraPandemicGlowColor", 1, 0, 0)
            button.checkBoxPandemic:SetChecked(button.npcData.pandemic)

            if button.npcData.important or button.npcData.enlarged then
                DisableElement(button.checkBoxPandemic)
            else
                EnableElement(button.checkBoxPandemic)
            end
        end

        if listName == "auraBlacklist" then
            if not button.checkBoxShowMine then
                -- Create Checkbox Only Mine if not already created
                local checkBoxShowMine = CreateFrame("CheckButton", nil, button, "UICheckButtonTemplate")
                checkBoxShowMine:SetSize(24, 24)
                checkBoxShowMine:SetPoint("RIGHT", button.deleteButton, "LEFT", 0, 0)
                CreateTooltipTwo(checkBoxShowMine, L["Show_Mine_Icon"] .. " |A:UI-HUD-UnitFrame-Player-Group-FriendOnlineIcon:22:22|a", L["Tooltip_Show_Mine"], nil, "ANCHOR_TOPRIGHT")

                -- Handler for the show mine checkbox
                checkBoxShowMine:SetScript("OnClick", function(self)
                    if not button.npcData then return end
                    button.npcData.showMine = self:GetChecked() and true or nil
                    BBF.RefreshAllAuraFrames()
                end)

                button.text:SetWidth((width or 322) - 89)
                button.text:SetWordWrap(false)
                button.text:SetJustifyH("LEFT")

                -- Save the reference to the button
                button.checkBoxShowMine = checkBoxShowMine
            end
            button.checkBoxShowMine:SetChecked(button.npcData.showMine)
        end

        if not button.idTip then
            button:SetScript("OnEnter", function(self)
                if not button.npcData.id then return end
                GameTooltip:SetOwner(self, "ANCHOR_LEFT")
                GameTooltip:SetSpellByID(button.npcData.id)
                GameTooltip:AddLine(L["Tooltip_Spell_ID"] .. button.npcData.id, 1, 1, 1)
                GameTooltip:Show()
            end)
            button:SetScript("OnLeave", function(self)
                GameTooltip:Hide()
            end)
            button.idTip = true
        end

        return button
    end
    BBF["UpdateTextLine"..listName] = createOrUpdateTextLineButton

    local editBox = CreateFrame("EditBox", nil, subPanel, "InputBoxTemplate")
    editBox:SetSize((width and width - 62) or (322 - 62), 19)
    editBox:SetPoint("TOP", scrollFrame, "BOTTOM", -15, -5)
    editBox:SetAutoFocus(false)
    BBF[listName.."EditBox"] = editBox
    if listName == "auraBlacklist" then
        CreateTooltipTwo(editBox, L["Add_Blacklist_Aura"], L["Tooltip_Add_Blacklist_Aura"], nil, "ANCHOR_TOP")
    else
        CreateTooltipTwo(editBox, L["Add_Whitelist_Aura"], L["Tooltip_Add_Whitelist_Aura"], nil, "ANCHOR_TOP")
    end

    local function cleanUpEntry(entry)
        -- Iterate through each field in the entry
        for key, value in pairs(entry) do
            if value == false then
                entry[key] = nil
            end
        end
    end

    local function GetEntryName(entry)
        local name = entry.name
        if type(name) == "string" and name ~= "" then return name end
        if entry.id then
            local resolved = C_Spell.GetSpellName(entry.id)
            if resolved and resolved ~= "" then
                entry.name = resolved
                return resolved
            end
        end
        return nil
    end

    local function getSortedNpcList()
        local sortableNpcList = {}

        -- Iterate over the structure using pairs to access all entries
        local filter = BBF.GetListSearchFilter(listName)
        local safeFilter = filter:gsub("([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1")
        for key, entry in pairs(GetList()) do
            if type(entry) == "table" then
                cleanUpEntry(entry)
                local name = GetEntryName(entry)
                if filter == "" or (name and name:lower():match(safeFilter)) or (entry.id and tostring(entry.id):match(safeFilter)) then
                    table.insert(sortableNpcList, entry)
                end
            end
        end

        -- Sort the list alphabetically by the 'name' field, and then by 'id' if the names are the same
        table.sort(sortableNpcList, function(a, b)
            local nameA = GetEntryName(a)
            local nameB = GetEntryName(b)
            if (nameA ~= nil) ~= (nameB ~= nil) then
                return nameA ~= nil
            end
            if nameA and nameB then
                nameA, nameB = nameA:lower(), nameB:lower()
                if nameA ~= nameB then
                    return nameA < nameB
                end
            end

            -- If names are the same, compare by id (sort low to high)
            local idA = tonumber(a.id) or math.huge
            local idB = tonumber(b.id) or math.huge
            return idA < idB
        end)

        return sortableNpcList
    end

    local function releaseRowsFrom(firstIndex)
        for i = firstIndex, #framePool do
            local button = framePool[i]
            if button then
                button.npcData = nil
                button:Hide()
            end
        end
    end

    local function clampScroll()
        local maxScroll = math.max(0, contentFrame:GetHeight() - scrollFrame:GetHeight())
        if scrollFrame:GetVerticalScroll() > maxScroll then
            scrollFrame:SetVerticalScroll(maxScroll)
        end
    end

    -- Function to update the list with batching logic
    local refreshGeneration = 0
    local function refreshList()
        local sortedListData = getSortedNpcList()
        local totalEntries = #sortedListData
        local batchSize = 35  -- Number of entries to process per frame
        local currentIndex = 1

        refreshGeneration = refreshGeneration + 1
        local generation = refreshGeneration
        wipe(textLines)

        local function processNextBatch()
            if generation ~= refreshGeneration then return end

            local lastIndex = math.min(currentIndex + batchSize - 1, totalEntries)
            for i = currentIndex, lastIndex do
                local npc = sortedListData[i]
                local button = createOrUpdateTextLineButton(npc, i, extraBoxes)
                textLines[i] = button
            end

            releaseRowsFrom(lastIndex + 1)

            -- Update the content frame height
            contentFrame:SetHeight(totalEntries * 20)
            updateBackgroundColors()
            clampScroll()

            -- Continue processing if there are more entries
            currentIndex = lastIndex + 1
            if currentIndex <= totalEntries then
                C_Timer.After(0.04, processNextBatch)  -- Defer to the next frame
            end
        end
        -- Start processing in the first frame
        processNextBatch()
    end

    contentFrame.refreshList = refreshList
    refreshList()
    --BBF[listName.."DelayedUpdate"] = refreshList
    BBF[listName.."Refresh"] = refreshList
    --BBF.auraWhitelist & BBF.auraBlacklist

    editBox:SetScript("OnEnterPressed", function(self)
        addOrUpdateEntry(self:GetText(), listName)
    end)

        -- Function to search and filter the list
        local function searchList(searchText)
            local text = searchText:lower()
            if BBF.GetListSearchFilter(listName) ~= text then
                BBF.SetListSearchFilter(listName, text)
                scrollFrame:SetVerticalScroll(0)
            end
            refreshList()
        end

        -- Update the list as the user types
        editBox:SetScript("OnTextChanged", function(self, userInput)
            if userInput then
                searchList(self:GetText())
            end
        end, true)

    local addButton = CreateFrame("Button", nil, subPanel, "UIPanelButtonTemplate")
    addButton:SetSize(60, 24)
    addButton:SetText(L["Add"])
    addButton:SetPoint("LEFT", editBox, "RIGHT", 10, 0)
    addButton:SetScript("OnClick", function()
        addOrUpdateEntry(editBox:GetText(), listName)
    end)
    scrollFrame:HookScript("OnShow", function()
        if BBF.auraWhitelistDelayedUpdate then
            BBF.auraWhitelistDelayedUpdate()
            BBF.auraWhitelistDelayedUpdate = nil
        end
        if BBF.auraBlacklistDelayedUpdate then
            BBF.auraBlacklistDelayedUpdate()
            BBF.auraBlacklistDelayedUpdate = nil
        end
    end)
    return scrollFrame
end

SettingsPanel:HookScript("OnShow", function()
    if BBF.auraWhitelistDelayedUpdate then
        BBF.auraWhitelistDelayedUpdate()
        BBF.auraWhitelistDelayedUpdate = nil
    end
    if BBF.auraBlacklistDelayedUpdate then
        BBF.auraBlacklistDelayedUpdate()
        BBF.auraBlacklistDelayedUpdate = nil
    end
end)

local function CreateCDManagerList(parent)
    local scrollFrame = CreateFrame("ScrollFrame", nil, parent, "UIPanelScrollFrameTemplate")
    local width, height = 450, 510
    scrollFrame:SetSize(width, height)
    scrollFrame:SetPoint("TOPLEFT", 185, -14)

    local content = CreateFrame("Frame", nil, scrollFrame)
    content:SetSize(width, height)
    scrollFrame:SetScrollChild(content)

    local spellText = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    spellText:SetPoint("BOTTOMLEFT", scrollFrame, "TOPLEFT", 10, 3)
    spellText:SetText(L["Spell"])

    local priorityText = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    priorityText:SetPoint("BOTTOMLEFT", scrollFrame, "TOP", 95, 3)
    priorityText:SetText(L["Priority"])

    local blacklistIcon = parent:CreateTexture(nil, "OVERLAY")
    blacklistIcon:SetAtlas("lootroll-toast-icon-pass-up")
    blacklistIcon:SetPoint("BOTTOM", scrollFrame, "TOPRIGHT", -29, 1)
    blacklistIcon:SetSize(22, 22)
    CreateTooltip(blacklistIcon, L["Hide_Spell_Icon"] .. " |A:lootroll-toast-icon-pass-up:22:22|a")

    local framePool = {}

    local function refreshList()
        local baseSpells = {}
        local blacklist = BetterBlizzFramesDB.cdManagerBlacklist or {}
        local priorityList = BetterBlizzFramesDB.cdManagerPriorityList or {}

        for _, id in ipairs(BBF.cooldownManagerSpells or {}) do
            baseSpells[id] = true
        end

        local fullList = {}
        for _, id in ipairs(BBF.cooldownManagerSpells or {}) do table.insert(fullList, id) end
        for idStr, _ in pairs(blacklist) do
            local id = tonumber(idStr)
            if id and not baseSpells[id] then
                table.insert(fullList, id)
            end
        end
        for idStr, _ in pairs(priorityList) do
            local id = tonumber(idStr)
            if id and not baseSpells[id] then
                table.insert(fullList, id)
            end
        end

        for i, button in ipairs(framePool) do button:Hide() end

        for i, spellID in ipairs(fullList) do
            local info = C_Spell.GetSpellInfo(spellID)
            if info then
                local name = info.name
                local icon = info.iconID or info.originalIconID
                local isCustom = not baseSpells[spellID]

                local button = framePool[i]
                if not button then
                    button = CreateFrame("Frame", nil, content)
                    button:SetSize(width - 12, 20)
                    button:SetPoint("TOPLEFT", 10, -(i - 1) * 20)

                    local bg = button:CreateTexture(nil, "BACKGROUND")
                    bg:SetAllPoints()
                    button.bg = bg

                    local iconTex = button:CreateTexture(nil, "ARTWORK")
                    iconTex:SetSize(20, 20)
                    iconTex:SetPoint("LEFT")
                    button.iconTex = iconTex

                    local label = button:CreateFontString(nil, "OVERLAY", "GameFontNormal")
                    label:SetPoint("LEFT", iconTex, "RIGHT", 5, 0)
                    button.label = label

                    local checkbox = CreateFrame("CheckButton", nil, button, "UICheckButtonTemplate")
                    checkbox:SetSize(24, 24)
                    checkbox:SetPoint("RIGHT", button, "RIGHT", -15, 0)
                    CreateTooltipTwo(checkbox, L["Hide_Spell_Icon"] .. " |A:lootroll-toast-icon-pass-up:22:22|a", L["Tooltip_Hide_Spell_Icon_CD"], nil, "ANCHOR_TOPRIGHT")
                    button.checkbox = checkbox

                    local slider = CreateFrame("Slider", nil, button, "OptionsSliderTemplate")
                    slider:SetSize(80, 16)
                    slider:SetPoint("RIGHT", checkbox, "LEFT", -20, 0)
                    slider:SetMinMaxValues(0, 20)
                    slider:SetValueStep(1)
                    slider:SetObeyStepOnDrag(true)
                    slider.Low:SetText("")
                    slider.High:SetText("")
                    CreateTooltipTwo(slider, L["Priority_Value"], L["Tooltip_Priority"], nil, "ANCHOR_TOPRIGHT")
                    button.slider = slider

                    local text = slider:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                    text:SetPoint("RIGHT", slider, "LEFT", -5, 0)
                    button.sliderText = text

                    local del = CreateFrame("Button", nil, button, "UIPanelButtonTemplate")
                    del:SetSize(18, 18)
                    del:SetText("X")
                    del:SetPoint("RIGHT", button, "RIGHT", 0, 0)
                    button.del = del
                    CreateTooltipTwo(del, L["Delete"], L["Tooltip_Delete"])

                    framePool[i] = button
                end

                button.iconTex:SetTexture(icon)
                button.label:SetText(name .. " (" .. spellID .. ")")

                local isBlacklisted = BetterBlizzFramesDB.cdManagerBlacklist[spellID]
                local priority = BetterBlizzFramesDB.cdManagerPriorityList[spellID]

                button.checkbox:SetChecked(isBlacklisted or false)
                if isBlacklisted then
                    button.slider:Disable()
                    button.slider:SetAlpha(0.3)
                else
                    button.slider:Enable()
                    button.slider:SetAlpha(1)
                end

                local value = priority or 0
                button.slider:SetValue(value)
                button.sliderText:SetText(value)
                if value == 0 then
                    button.slider:SetAlpha(0.3)
                else
                    button.slider:SetAlpha(1)
                end

                button.checkbox:SetScript("OnClick", function(self)
                    if self:GetChecked() then
                        BetterBlizzFramesDB.cdManagerBlacklist[spellID] = true
                        BetterBlizzFramesDB.cdManagerPriorityList[spellID] = nil
                    else
                        BetterBlizzFramesDB.cdManagerBlacklist[spellID] = false
                    end
                    refreshList()
                    BBF.ResetCooldownManagerIcons()
                    BBF.RefreshCooldownManagerIcons()
                end)

                button.slider:SetScript("OnValueChanged", function(self, value)
                    local v = math.floor(value + 0.5)
                    self:SetValue(v)
                    button.sliderText:SetText(v)

                    if v == 0 then
                        BetterBlizzFramesDB.cdManagerPriorityList[spellID] = nil
                        self:SetAlpha(0.3)
                    else
                        BetterBlizzFramesDB.cdManagerPriorityList[spellID] = v
                        self:SetAlpha(1)
                    end

                    BBF.RefreshCooldownManagerIcons()
                end)

                if isCustom then
                    button.del:SetScript("OnClick", function()
                        BetterBlizzFramesDB.cdManagerBlacklist[spellID] = nil
                        BetterBlizzFramesDB.cdManagerPriorityList[spellID] = nil
                        refreshList()
                        BBF.RefreshCooldownManagerIcons()
                    end)
                    button.del:Show()
                else
                    button.del:Hide()
                end

                button.bg:SetColorTexture(0.2, 0.2, 0.2, i % 2 == 0 and 0.1 or 0.3)
                button:Show()
            end
        end

        local input = CreateFrame("EditBox", nil, parent, "InputBoxTemplate")
        input:SetSize(width-50, 20)
        input:SetPoint("TOPLEFT", scrollFrame, "BOTTOMLEFT", 15, -8)
        input:SetAutoFocus(false)
        CreateTooltipTwo(input, L["Enter_Spell_ID"], L["Tooltip_Enter_Spell"], L["Tooltip_Enter_Spell_Note"], "ANCHOR_TOP")

        function BBF.AddCDManagerSpellEntry(inputText, refreshList)
            if not inputText or inputText == "" then return end

            local id = tonumber(inputText)
            local info = C_Spell.GetSpellInfo(id or inputText)

            if info and info.spellID then
                local spellID = info.spellID
                if not BetterBlizzFramesDB.cdManagerPriorityList[spellID] and not BetterBlizzFramesDB.cdManagerBlacklist[spellID] then
                    BetterBlizzFramesDB.cdManagerBlacklist[spellID] = false
                    refreshList()
                    BBF.RefreshCooldownManagerIcons()
                end
            elseif not id then -- if it's not a number and didn't resolve to a spell, treat it as a raw name
                if not BetterBlizzFramesDB.cdManagerPriorityList[inputText] and not BetterBlizzFramesDB.cdManagerBlacklist[inputText] then
                    BetterBlizzFramesDB.cdManagerBlacklist[inputText] = false
                    refreshList()
                    BBF.RefreshCooldownManagerIcons()
                end
            else
                BBF.Print(string.format(L["Print_Invalid_Spell_ID"], inputText))
            end
        end

        input:SetScript("OnEnterPressed", function(self)
            BBF.AddCDManagerSpellEntry(self:GetText(), refreshList)
            self:SetText("")
        end)

        local add = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
        add:SetSize(50, 22)
        add:SetText(L["Add"])
        add:SetPoint("LEFT", input, "RIGHT", 6, 0)

        add:SetScript("OnClick", function()
            BBF.AddCDManagerSpellEntry(input:GetText(), refreshList)
            input:SetText("")
        end)

        content:SetHeight(#fullList * 22)
    end

    scrollFrame:HookScript("OnShow", function()
        if BBF.cdManagerNeedsUpdate then
            refreshList()
        end
    end)

    scrollFrame.Refresh = refreshList
    BBF.RefreshCdManagerList = refreshList
    BBF.cdManagerScrollFrame = scrollFrame

    refreshList()
    return scrollFrame
end



local function CreateTitle(parent)
    RegisterGuiFontPanel(parent)
    local mainGuiAnchor = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    mainGuiAnchor:SetPoint("TOPLEFT", 15, -15)
    mainGuiAnchor:SetText(" ")
    local addonNameText = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    addonNameText:SetPoint("TOPLEFT", mainGuiAnchor, "TOPLEFT", -20, 47)
    addonNameText:SetText("BetterBlizzFrames")
    local addonNameIcon = parent:CreateTexture(nil, "ARTWORK")
    addonNameIcon:SetAtlas("gmchat-icon-blizz")
    addonNameIcon:SetSize(22, 22)
    addonNameIcon:SetPoint("LEFT", addonNameText, "RIGHT", -2, -1)
    local verNumber = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    verNumber:SetPoint("LEFT", addonNameText, "RIGHT", 25, 0)
    verNumber:SetText(BBF.VersionNumber)
end

local function CreateSearchFrame()
    BBF.CreateSettingsSearch({
        checkBoxes = checkBoxList,
        sliders = sliderList,
        dropdowns = dropdownList,
        buttons = buttonList,
        checkboxByOption = checkboxByOption,
        popupOwners = popupOwners,
        settingsPopups = settingsPopups,
        createTitle = CreateTitle,
        createTooltip = CreateTooltipTwo,
        font = fontSmall,
        checkboxSize = 23,
        setTooltip = function(widget, original, title, main, sub, cvarName)
            CreateTooltipTwo(widget, title, main, sub, nil, cvarName, SearchCategoryOf(original))
        end,
        setupDropdown = function(result, dropdown, label)
            result:SetDefaultText(label)
            result:SetSelectionText(dropdown.selectionText)
            result:SetupMenu(dropdown.menuGenerator)
        end,
        isOptionOn = function(_, option)
            local value = BetterBlizzFramesDB[option.key]
            if option.triState then return value == true end
            return value
        end,
        isOptionEnabled = function(option)
            return not option.enabled or option.enabled()
        end,
        optionTooltip = function(option)
            if option.triState and BetterBlizzFramesDB[option.key] == "exclude" then
                return option.crossTooltip
            end
            local extra = option.tooltipExtra and option.tooltipExtra()
            if not extra then return option.tooltip end
            return (option.tooltip or "") .. "\n" .. extra
        end,
    })
end

------------------------------------------------------------
-- GUI Panels
------------------------------------------------------------
local function guiProfiles()
    local parent = SettingsPanel
    local frame = CreateFrame("Frame", nil, BetterBlizzFrames, "SettingsFrameTemplate")
    frame.titleText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    frame.titleText:SetPoint("TOP", frame, "TOP", 1, -4)
    frame.titleText:SetText("|A:gmchat-icon-blizz:16:16|a BBF")

    frame.descriptionText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.descriptionText:SetPoint("TOP", frame, "TOP", 2, -25)
    frame.descriptionText:SetText(L["Profile_Description"])
    frame.descriptionText:SetWidth(100)

    frame.coreText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    frame.coreText:SetPoint("TOP", frame.descriptionText, "BOTTOM", 0, -3)
    frame.coreText:SetText(L["Profile_Core"])

    frame.streamerText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    frame.streamerText:SetPoint("TOP", frame.coreText, "BOTTOM", 0, -99)
    frame.streamerText:SetText(L["Profile_Streamers"])
    do
        local file = GameFontNormal:GetFont()
        frame.coreText:SetFont(file, 15, "OUTLINE")
        frame.streamerText:SetFont(file, 15, "OUTLINE")
    end
    for _, fontString in ipairs({ frame.coreText, frame.streamerText }) do
        local banner = frame:CreateTexture(nil, "ARTWORK")
        banner:SetAtlas("GarrMission_RewardsBanner-Desaturate")
        banner:SetSize(133, 47)
        banner:SetPoint("CENTER", fontString, "CENTER", 0, -3.5)
        banner:SetVertexColor(209/255, 180/255, 166/255)
    end
    for fontString, tip in pairs({ [frame.coreText] = L["Tooltip_Profile_Core"], [frame.streamerText] = L["Tooltip_Profile_Streamers"] .. "\n\n|cff808080" .. L["Tooltip_Profile_Streamers_Note"] .. "|r" }) do
        local hover = CreateFrame("Frame", nil, frame)
        hover:SetAllPoints(fontString)
        hover:EnableMouse(true)
        hover:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:AddLine(fontString:GetText(), NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b)
            GameTooltip:AddLine(tip, 1, 1, 1, true)
            GameTooltip:Show()
        end)
        hover:SetScript("OnLeave", GameTooltip_Hide)
    end

    frame.foreverText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.foreverText:SetPoint("TOP", frame.streamerText, "BOTTOM", 0, -7)
    frame.foreverText:SetText(L["Profile_Forever"])

    frame.retailText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.retailText:SetText(L["Profile_Retail"])

    for _, fontString in ipairs({ frame.foreverText, frame.retailText }) do
        fontString:SetFont(GameFontNormal:GetFont(), 11, "OUTLINE")
        fontString.line = frame:CreateTexture(nil, "ARTWORK")
        fontString.line:SetAtlas("Headhunter_LineHeader")
        fontString.line:SetSize(75, 1)
        fontString.line:SetPoint("TOP", fontString, "BOTTOM", 0, -2)
    end

    for fontString, tip in pairs({ [frame.foreverText] = L["Tooltip_Profile_Forever"], [frame.retailText] = L["Tooltip_Profile_Retail"] }) do
        local hover = CreateFrame("Frame", nil, frame)
        hover:SetAllPoints(fontString)
        hover:EnableMouse(true)
        hover:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:AddLine(fontString:GetText(), NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b)
            GameTooltip:AddLine(tip, 1, 1, 1, true)
            GameTooltip:Show()
        end)
        hover:SetScript("OnLeave", GameTooltip_Hide)
        fontString.hover = hover
    end

    frame.infoText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.infoText:SetPoint("BOTTOM", frame, "BOTTOM", 2, 50)
    frame.infoText:SetText(L["Profile_Info_Message"])
    frame.infoText:SetWidth(135)

    frame:SetSize(130, parent:GetHeight())

    local streamerCount = 0
    for _, profile in ipairs(BBF.ProfileData) do
        if not profile.core then
            streamerCount = streamerCount + 1
        end
    end
    if streamerCount >= 20 then
        frame.twoColumn = true
        frame.titleText:SetText("|A:gmchat-icon-blizz:16:16|a BetterBlizzFrames")
        frame.descriptionText:SetFontObject("GameFontNormal")
        frame.descriptionText:SetText((L["Profile_Description"]:gsub(" ", "\n", 1)))
        frame.descriptionText:SetWidth(145)
        frame.coreText:SetPoint("TOP", frame.descriptionText, "BOTTOM", 0, -8)
        frame.infoText:SetWidth(135)
        frame:SetWidth(173)
    end
    frame:SetPoint("TOPRIGHT", parent, "TOPLEFT", 7, 0)
    frame:SetFrameStrata("BACKGROUND")
    frame.ClosePanelButton:SetAlpha(0)
    frame.ClosePanelButton:HookScript("OnEnter", function(self)
        self:SetAlpha(1)
    end)
    frame.ClosePanelButton:HookScript("OnLeave", function(self)
        self:SetAlpha(0)
    end)

    local function CopyNineSliceColors(fromFrame, toFrame)
        if not (fromFrame and toFrame and fromFrame.NineSlice and toFrame.NineSlice) then
            return
        end

        local parts = {
            "TopLeftCorner", "TopRightCorner",
            "BottomLeftCorner", "BottomRightCorner",
            "TopEdge", "BottomEdge",
            "LeftEdge", "RightEdge",
            "Center",
        }

        for _, name in ipairs(parts) do
            local src = fromFrame.NineSlice[name]
            local dst = toFrame.NineSlice[name]
            if src and dst and src.GetVertexColor and dst.SetVertexColor then
                local r, g, b, a = src:GetVertexColor()
                dst:SetVertexColor(r, g, b, a)

                if src.IsDesaturated and dst.SetDesaturated then
                    dst:SetDesaturated(src:IsDesaturated())
                end
            end
        end
    end

    CopyNineSliceColors(SettingsPanel, frame)

    local plusButton = CreateFrame("Button", nil, BetterBlizzFrames)
    plusButton:SetSize(frame.ClosePanelButton:GetSize())
    plusButton:SetPoint("TOPRIGHT", parent, "TOPLEFT", 7, 0)
    plusButton:SetNormalAtlas("128-RedButton-Plus")
    plusButton:SetHighlightAtlas("128-RedButton-Plus", "ADD")
    plusButton:SetAlpha(0)
    plusButton:HookScript("OnEnter", function(self)
        self:SetAlpha(1)
    end)
    plusButton:HookScript("OnLeave", function(self)
        self:SetAlpha(0)
    end)
    plusButton:SetScript("OnClick", function(self)
        BetterBlizzFramesDB.profilesPanelClosed = false
        frame:Show()
        self:Hide()
    end)
    frame.PlusButton = plusButton

    frame.ClosePanelButton:HookScript("OnClick", function()
        BetterBlizzFramesDB.profilesPanelClosed = true
        plusButton:Show()
    end)

    if BetterBlizzFramesDB.profilesPanelClosed then
        frame:Hide()
    else
        plusButton:Hide()
    end

    BetterBlizzFrames.profilesFrame = frame
    return frame
end

function BBF.CreateNameLayoutCheckboxes(parent, anchor)
    local moveNames = CreateCheckbox("moveNames", L["Move_Names"], parent)
    moveNames:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(moveNames, L["Move_Names"], L["Tooltip_Move_Names_Desc"] .. "\n\n|cff32f795" .. L["Right_Click_More_Settings"] .. "|r")
    moveNames:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            BBF.OpenMoveNamesWindow(self)
        end
    end)
    moveNames.searchPopup = true
    moveNames.searchExtraTerms = { table.concat({ L["Player"], L["Target"], L["Focus"], L["Target_ToT"], L["Focus_ToT"], L["Pet"], L["Party"], L["Align"], L["Scale"], L["X_Offset"], L["Y_Offset"], L["Width_Adjustment"] }, " ") }
    moveNames:HookScript("OnClick", function(self)
        local window = BBF.MoveNamesWindow
        if not self:GetChecked() and (BetterBlizzFramesDB.centerNames or BetterBlizzFramesDB.mirroredNames) then
            BetterBlizzFramesDB.centerNames = false
            BetterBlizzFramesDB.mirroredNames = false
            if window then
                if window.centerNames then window.centerNames:SetChecked(false) end
                window.mirroredNames:SetChecked(false)
                window.UpdateAlignDropdowns()
            end
            BBF.RefreshNameLayouts()
        end
        BBF.ShowNameMoveBoxes(self:GetChecked() and window and window:IsShown())
    end)
    BBF.moveNamesCheckbox = moveNames

    local iconTweaks = CreateCheckbox("unitFrameIconTweaks", L["Icon_Tweaks"], parent, nil, function()
        BBF.UpdateLevelTweaks()
        BBF.UpdateIconTweaks()
        BBF.RefreshStatusTexts()
    end)
    iconTweaks:SetPoint("TOPLEFT", moveNames, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(iconTweaks, L["Icon_Tweaks"], L["Tooltip_Icon_Tweaks_Desc"] .. "\n\n|cff32f795" .. L["Right_Click_More_Settings"] .. "|r")
    iconTweaks:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            BBF.OpenIconTweaksWindow(self)
        end
    end)
    iconTweaks.searchPopup = true
    iconTweaks.searchExtraTerms = BBF.IconTweakSearchTerms()
    BBF.iconTweaksCheckbox = iconTweaks
end

function BBF.OpenMoveNamesWindow(anchor)
    local f = BBF.MoveNamesWindow
    if f and f:IsShown() then
        f:Hide()
        return
    end
    if InCombatLockdown() then
        BBF.Print(L["Print_Move_Names_Combat"])
        return
    end
    if not f then
        f = CreateFrame("Frame", "BBFMoveNamesWindow", UIParent, "DefaultPanelFlatTemplate")
        f:SetSize(832, 320)
        f:SetFrameStrata("FULLSCREEN_DIALOG")
        BBF.TrackPopup(f)
        f:SetFrameLevel(550)
        f:SetIgnoreParentAlpha(true)
        f:SetTitle(L["Move_Names"])
        f:EnableMouse(true)
        f:SetMovable(true)
        f:SetClampedToScreen(true)
        f:RegisterForDrag("LeftButton")
        f:SetScript("OnDragStart", function(self) self:StartMoving() end)
        f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)

        f.closeButton = CreateFrame("Button", nil, f, "UIPanelCloseButton")
        f.closeButton:SetFrameLevel((f.TitleContainer or f):GetFrameLevel() + 10)
        f.closeButton:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, 0)
        f.closeButton:SetScript("OnClick", function()
            f:Hide()
        end)

        f.bg = f:CreateTexture(nil, "BACKGROUND")
        f.bg:SetPoint("TOPLEFT", f, "TOPLEFT", 7, -3)
        f.bg:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -3, 3)
        f.bg:SetColorTexture(0.08, 0.08, 0.08, 1)

        local centerNames = CreateCheckbox("centerNames", L["Center_Names"], f)
        centerNames:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -28)
        CreateTooltipTwo(centerNames, L["Center_Names"], L["Tooltip_Center_Name_Desc"])

        local mirroredNames = CreateCheckbox("mirroredNames", L["Mirrored_Names"], f)
        mirroredNames:SetPoint("LEFT", centerNames.Text, "RIGHT", 10, 0)
        CreateTooltipTwo(mirroredNames, L["Mirrored_Names"], L["Tooltip_Mirrored_Names_Desc"])

        f.centerNames, f.mirroredNames = centerNames, mirroredNames

        local function RequireMoveNames(self)
            if self:GetChecked() and not BetterBlizzFramesDB.moveNames and BBF.moveNamesCheckbox then
                BBF.moveNamesCheckbox:Click()
            end
        end

        centerNames:HookScript("OnClick", function(self)
            RequireMoveNames(self)
            if self:GetChecked() and mirroredNames:GetChecked() then
                BetterBlizzFramesDB.mirroredNames = false
                mirroredNames:SetChecked(false)
                BBF.RefreshNameLayouts()
            end
            if self:GetChecked() then
                f.ResetOffsets({ "player", "target", "focus", "targetToT", "focusToT", "pet" })
            end
            f.UpdateAlignDropdowns()
        end)
        mirroredNames:HookScript("OnClick", function(self)
            RequireMoveNames(self)
            if self:GetChecked() and centerNames:GetChecked() then
                BetterBlizzFramesDB.centerNames = false
                centerNames:SetChecked(false)
                BBF.RefreshNameLayouts()
            end
            if self:GetChecked() then
                f.ResetOffsets({ "player", "target", "focus" })
            end
            f.UpdateAlignDropdowns()
        end)

        BetterBlizzFramesDB.moveNamesGuideAlpha = nil
        local guideAlpha = CreateSlider(f, L["Guide_Opacity"], 0, 1, 0.05, "moveNamesGuideAlpha", "Offset", 100)
        guideAlpha:SetPoint("TOPRIGHT", f, "TOPRIGHT", -24, -38)
        CreateTooltipTwo(guideAlpha, L["Guide_Opacity"], L["Tooltip_Guide_Opacity_Desc"])

        local rows = {
            { key = "player", label = L["Player"] },
            { key = "target", label = L["Target"] },
            { key = "focus", label = L["Focus"] },
            { key = "targetToT", label = L["Target_ToT"] },
            { key = "focusToT", label = L["Focus_ToT"] },
            { key = "pet", label = L["Pet"] },
            { key = "party", label = L["Party"] },
        }
        local alignOptions = { "Left", "Center", "Right" }
        local justifyOption = { LEFT = "Left", CENTER = "Center", RIGHT = "Right" }
        f.sliders = {}

        local function EnableMoveNames()
            if not BetterBlizzFramesDB.moveNames and BBF.moveNamesCheckbox then
                BBF.moveNamesCheckbox:Click()
            end
        end
        local function EnableOnChange(slider)
            slider:HookScript("OnValueChanged", function(_, value)
                if value ~= 0 then
                    EnableMoveNames()
                end
            end)
        end
        f.alignDropdowns = {}

        local function CurrentAlign(key, prefix)
            local value = BetterBlizzFramesDB[prefix .. "Align"]
            if not BBF.NameAlignForced(key) and justifyOption[string.upper(tostring(value))] then
                return value
            end
            return justifyOption[BBF.GetNameJustify(key) or "LEFT"] or "Left"
        end

        function f.UpdateAlignDropdowns()
            for key, dropdown in pairs(f.alignDropdowns) do
                local forced = BBF.NameAlignForced(key)
                dropdown:SetEnabled(not forced)
                dropdown:SetAlpha(forced and 0.5 or 1)
                dropdown:GenerateMenu()
            end
        end

        function f.ResetOffsets(keys)
            for _, key in ipairs(keys) do
                local row = f.sliders[key]
                if row then
                    row.X:SetValue(0)
                    row.Y:SetValue(0)
                end
            end
        end
        local yPos = -74
        for _, row in ipairs(rows) do
            local prefix = BBF.nameMovePrefix[row.key]

            local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            title:SetPoint("TOPLEFT", f, "TOPLEFT", 14, yPos - 2)
            title:SetText(row.label)

            local xSlider = CreateSlider(f, L["X_Offset"], -100, 100, 0.5, prefix .. "X", "Offset", 90)
            xSlider:SetPoint("TOPLEFT", f, "TOPLEFT", 88, yPos)
            local ySlider = CreateSlider(f, L["Y_Offset"], -100, 100, 0.5, prefix .. "Y", "Offset", 90)
            ySlider:SetPoint("TOPLEFT", f, "TOPLEFT", 188, yPos)
            local scaleSlider = CreateSlider(f, L["Scale"], 0.5, 2, 0.05, prefix .. "Scale", "Offset", 90)
            scaleSlider:SetPoint("TOPLEFT", f, "TOPLEFT", 288, yPos)
            local widthSlider = CreateSlider(f, L["Width_Adjustment"], -60, 60, 1, prefix .. "Width", "Offset", 90)
            widthSlider:SetPoint("TOPLEFT", f, "TOPLEFT", 388, yPos)
            CreateTooltipTwo(widthSlider, L["Width_Adjustment"], L["Tooltip_Width_Adjustment_Desc"])
            f.sliders[row.key] = { X = xSlider, Y = ySlider, prefix = prefix }
            EnableOnChange(xSlider)
            EnableOnChange(ySlider)
            EnableOnChange(widthSlider)
            scaleSlider:HookScript("OnValueChanged", function(_, value)
                if value ~= 1 then
                    EnableMoveNames()
                end
            end)

            local align = CreateFrame("DropdownButton", nil, f, "WowStyle1DropdownTemplate")
            align:SetPoint("BOTTOMLEFT", f, "TOPLEFT", 524, yPos - 20)
            align:SetWidth(72)
            align.Background:SetVertexColor(0.9, 0.9, 0.9)
            align.Arrow:SetVertexColor(0.9, 0.9, 0.9)
            local alignLabel = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall2")
            alignLabel:SetPoint("RIGHT", align, "LEFT", -4, 0)
            alignLabel:SetText(L["Align"])
            alignLabel:SetFont(fontSmall, 13)
            align:SetupMenu(function(_, rootDescription)
                for _, option in ipairs(alignOptions) do
                    rootDescription:CreateRadio(L[option], function()
                        return CurrentAlign(row.key, prefix) == option
                    end, function()
                        BetterBlizzFramesDB[prefix .. "Align"] = option
                        EnableMoveNames()
                        BBF.RefreshNameLayouts()
                    end)
                end
            end)
            f.alignDropdowns[row.key] = align

            local multiLine = CreateCheckbox(prefix .. "MultiLine", L["Multi_Line"], f)
            multiLine:SetPoint("TOPLEFT", f, "TOPLEFT", 602, yPos + 3)
            CreateTooltipTwo(multiLine, L["Multi_Line"], L["Tooltip_Multi_Line_Desc"])

            local growDown = CreateCheckbox(prefix .. "GrowDown", L["Grow_Down"], multiLine)
            growDown:SetPoint("LEFT", multiLine.Text, "RIGHT", 4, 0)
            CreateTooltipTwo(growDown, L["Grow_Down"], L["Tooltip_Grow_Down_Desc"])

            local function UpdateGrowDown()
                local on = multiLine:GetChecked() and true or false
                growDown:SetEnabled(on)
                growDown:SetAlpha(on and 1 or 0.5)
            end
            for _, widget in ipairs({ xSlider, ySlider, scaleSlider, widthSlider, multiLine, growDown }) do
                widget.searchContext = row.label .. " " .. L["Name"]
            end
            multiLine:HookScript("OnClick", UpdateGrowDown)
            multiLine:HookScript("OnClick", EnableMoveNames)
            growDown:HookScript("OnClick", EnableMoveNames)
            UpdateGrowDown()

            local reset = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
            reset:SetSize(48, 20)
            reset:SetPoint("TOPRIGHT", f, "TOPRIGHT", -12, yPos + 1)
            reset:SetText(L["Reset"])
            reset:SetScript("OnClick", function()
                local db = BetterBlizzFramesDB
                db[prefix .. "Align"] = "Default"
                db[prefix .. "MultiLine"] = false
                db[prefix .. "GrowDown"] = false
                multiLine:SetChecked(false)
                growDown:SetChecked(false)
                UpdateGrowDown()
                xSlider:SetValue(0)
                ySlider:SetValue(0)
                widthSlider:SetValue(0)
                scaleSlider:SetValue(1)
                BBF.RefreshNameLayouts()
                f.UpdateAlignDropdowns()
            end)

            yPos = yPos - 34
        end

        f.hint = f:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        f.hint:SetPoint("BOTTOM", f, "BOTTOM", 0, 10)
        f.hint:SetText(L["Move_Names_Hint"])

        function BBF.OnNameMoved(key)
            local row = f.sliders[key]
            if not row then return end
            for axis, slider in pairs(row) do
                if axis ~= "prefix" then
                    local value = tonumber(BetterBlizzFramesDB[row.prefix .. axis]) or 0
                    local minValue, maxValue = slider:GetMinMaxValues()
                    if value < minValue or value > maxValue then
                        slider:SetMinMaxValues(math.min(value - 30, minValue), math.max(value + 30, maxValue))
                    end
                    slider:SetValue(value)
                end
            end
        end

        f:HookScript("OnShow", function(self)
            self.UpdateAlignDropdowns()
            self:RegisterEvent("PLAYER_REGEN_DISABLED")
            BBF.ShowNameMoveBoxes(BetterBlizzFramesDB.moveNames)
        end)
        f:HookScript("OnHide", function(self)
            self:UnregisterEvent("PLAYER_REGEN_DISABLED")
            BBF.ShowNameMoveBoxes(false)
        end)
        f:SetScript("OnEvent", function(self)
            self:Hide()
        end)

        KeepPopupInSettings(f, BetterBlizzFrames, "DIALOG", anchor)
        BBF.AddMasterNotice(f, BBF.moveNamesCheckbox, "TOP", 70, -32)
        BBF.MoveNamesWindow = f
        f:Hide()
    end
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", anchor or BetterBlizzFrames, "BOTTOMLEFT", 0, -6)
    f:Show()
end

function BBF.CloseMoveNamesWindow()
    if BBF.MoveNamesWindow then
        BBF.MoveNamesWindow:Hide()
    end
end

local function CreateSettingsPopup(name, title, width, height, owner)
    local f = CreateFrame("Frame", name, UIParent, "DefaultPanelFlatTemplate")
    f:SetSize(width, math.max(height, 97))
    f:SetFrameStrata("FULLSCREEN_DIALOG")
    BBF.TrackPopup(f)
    f:SetFrameLevel(550)
    f:SetIgnoreParentAlpha(true)
    f:SetTitle(title)
    f:EnableMouse(true)
    f:SetMovable(true)
    f:SetClampedToScreen(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(self) self:StartMoving() end)
    f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)

    f.closeButton = CreateFrame("Button", nil, f, "UIPanelCloseButton")
    f.closeButton:SetFrameLevel((f.TitleContainer or f):GetFrameLevel() + 10)
    f.closeButton:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, 0)
    f.closeButton:SetScript("OnClick", function()
        f:Hide()
    end)

    f.bg = f:CreateTexture(nil, "BACKGROUND")
    f.bg:SetPoint("TOPLEFT", f, "TOPLEFT", 7, -3)
    f.bg:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -3, 3)
    f.bg:SetColorTexture(0.08, 0.08, 0.08, 1)

    KeepPopupInSettings(f, BetterBlizzFrames, "DIALOG", owner)
    f:Hide()
    return f
end

local function ShowSettingsPopup(f, anchor)
    if f:IsShown() then
        f:Hide()
        return
    end
    if anchor then
        if not popupOwners[f] and anchor:GetObjectType() == "CheckButton" then
            popupOwners[f] = anchor
        end
        HidePopupWithAnchor(f, anchor)
    end
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", anchor or BetterBlizzFrames, "BOTTOMLEFT", 0, -6)
    f:Show()
end

function BBF.CreateAuraTextWindow(showAuraCdText)
    local f = CreateSettingsPopup("BBFAuraTextWindow", L["Show_Aura_Timer_Text"], 300, 470)
    local outlineOptions = { "THICKOUTLINE", "OUTLINE", "" }

    local function CreateHeader(text, y)
        local header = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        header:SetPoint("TOPLEFT", f, "TOPLEFT", 14, y)
        header:SetText(text)
        header:SetFont(fontLarge, 14)
        header:SetTextColor(1, 1, 1)
        return header
    end

    local timerHeader = CreateHeader(L["Timer_Text"], -30)

    local onlyMine = CreateCheckbox("auraCdTextOnlyMine", L["Only_Mine"], f)
    onlyMine:SetPoint("TOPLEFT", timerHeader, "BOTTOMLEFT", -2, -1)
    CreateTooltipTwo(onlyMine, L["Aura_CD_Text_Only_Mine"], L["Tooltip_Aura_CD_Text_Only_Mine"])

    local timerColor = CreateCheckbox("auraTimerColor", L["Timer_Text_Color"], f)
    timerColor:SetPoint("LEFT", onlyMine.text, "RIGHT", 12, 0)
    CreateTooltipTwo(timerColor, L["Timer_Text_Color"], L["Tooltip_Timer_Text_Color_Desc"])
    timerColor:HookScript("OnClick", function()
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    local lowColor = CreateColorBox(f, "auraTimerLowColor", L["Timer_Low_Color"], BBF.RefreshAllAuraFrames)
    lowColor:SetPoint("TOPLEFT", onlyMine, "BOTTOMLEFT", 0, -2)

    local mediumColor = CreateColorBox(f, "auraTimerBaseColor", L["Timer_Medium_Color"], BBF.RefreshAllAuraFrames)
    mediumColor:SetPoint("LEFT", lowColor.text, "RIGHT", 10, 0)

    local highColor = CreateColorBox(f, "auraTimerHighColor", L["Timer_High_Color"], BBF.RefreshAllAuraFrames)
    highColor:SetPoint("LEFT", mediumColor.text, "RIGHT", 10, 0)

    local threshold = CreateSlider(f, L["Timer_Low_Threshold"], 1, 20, 1, "auraTimerLowThreshold", "Offset", 180)
    threshold:SetPoint("TOPLEFT", f, "TOPLEFT", 20, -110)
    threshold.integerOnly = true
    CreateTooltip(threshold, L["Tooltip_Timer_Low_Threshold"])

    local highThreshold = CreateSlider(f, L["Timer_Medium_Threshold"], 10, 120, 1, "auraTimerHighThreshold", "Offset", 180)
    highThreshold:SetPoint("TOPLEFT", threshold, "BOTTOMLEFT", 0, -26)
    highThreshold.integerOnly = true
    CreateTooltip(highThreshold, L["Tooltip_Timer_Medium_Threshold"])

    local defaultColors = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    defaultColors:SetSize(70, 22)
    defaultColors:SetPoint("LEFT", threshold, "RIGHT", 12, -21)
    defaultColors:SetText(L["Default"])
    defaultColors:SetScript("OnClick", function()
        local db, defaults = BetterBlizzFramesDB, BBF.defaultSettings
        db.auraTimerLowColor = {unpack(defaults.auraTimerLowColor)}
        db.auraTimerBaseColor = {unpack(defaults.auraTimerBaseColor)}
        db.auraTimerHighColor = {unpack(defaults.auraTimerHighColor)}
        lowColor.colorTexture:SetColorTexture(unpack(db.auraTimerLowColor))
        mediumColor.colorTexture:SetColorTexture(unpack(db.auraTimerBaseColor))
        highColor.colorTexture:SetColorTexture(unpack(db.auraTimerHighColor))
        threshold:SetValue(defaults.auraTimerLowThreshold)
        highThreshold:SetValue(defaults.auraTimerHighThreshold)
        db.auraTimerLowThreshold = defaults.auraTimerLowThreshold
        db.auraTimerHighThreshold = defaults.auraTimerHighThreshold
        BBF.RefreshAllAuraFrames()
    end)

    local timerFontOn = CreateCheckbox("auraTimerFontEnabled", L["Change_Font"], f, nil, BBF.RefreshAllAuraFrames)
    timerFontOn:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -176)
    CreateTooltipTwo(timerFontOn, L["Change_Font"], L["Tooltip_Aura_Timer_Font_Desc"])

    local timerSize = CreateSlider(f, L["Aura_CD_Text_Size"], 0.25, 1.5, 0.01, "auraCdTextSize", nil, 180)
    timerSize:SetPoint("TOPLEFT", f, "TOPLEFT", 20, -218)
    CreateTooltip(timerSize, L["Tooltip_Aura_CD_Text_Size"])

    local timerFont = CreateFontDropdown("auraTimerFont", f, L["Default"], "auraTimerFont", BBF.RefreshAllAuraFrames,
        { anchorFrame = f, x = 70, y = -221, label = L["Font"] }, nil, nil, nil, L["Default"])
    local timerOutline = CreateSimpleDropdown("FontOutlineDropdown", f, L["Outline_Label"], "auraTimerFontOutline", outlineOptions,
        BBF.RefreshAllAuraFrames, { anchorFrame = timerFont, x = 0, y = -5 }, 155)

    local stackHeader = CreateHeader(L["Stack_Text"], -316)

    local stackFontOn = CreateCheckbox("auraStackFontEnabled", L["Change_Font"], f, nil, BBF.RefreshAllAuraFrames)
    stackFontOn:SetPoint("TOPLEFT", stackHeader, "BOTTOMLEFT", -2, -1)
    CreateTooltipTwo(stackFontOn, L["Change_Font"], L["Tooltip_Aura_Stack_Font_Desc"])

    local stackSize = CreateSlider(f, L["Aura_Stack_Size"], 0.4, 2, 0.01, "auraStackSize", nil, 180)
    stackSize:SetPoint("TOPLEFT", f, "TOPLEFT", 20, -374)
    CreateTooltipTwo(stackSize, L["Aura_Stack_Size"], L["Tooltip_Aura_Stack_Size"])

    local stackFont = CreateFontDropdown("auraStackFont", f, L["Default"], "auraStackFont", BBF.RefreshAllAuraFrames,
        { anchorFrame = f, x = 70, y = -377, label = L["Font"] }, nil, nil, nil, L["Default"])
    local stackOutline = CreateSimpleDropdown("FontOutlineDropdown", f, L["Outline_Label"], "auraStackFontOutline", outlineOptions,
        BBF.RefreshAllAuraFrames, { anchorFrame = stackFont, x = 0, y = -5 }, 155)

    for _, widget in ipairs({ onlyMine, timerColor, timerFontOn, stackFontOn }) do
        widget:SetMotionScriptsWhileDisabled(true)
    end

    local function SetUsable(widget, enabled)
        if not widget.Enable then
            widget:SetAlpha(enabled and 1 or 0.5)
        elseif enabled then
            EnableElement(widget)
        else
            DisableElement(widget)
        end
    end

    local function Refresh()
        local db = BetterBlizzFramesDB
        local timerOn = db.showAuraCdText and true or false
        local colorOn = timerOn and db.auraTimerColor and true or false
        for _, widget in ipairs({ onlyMine, timerColor, timerSize, timerFontOn }) do
            SetUsable(widget, timerOn)
        end
        for _, widget in ipairs({ lowColor, mediumColor, highColor, threshold, highThreshold, defaultColors }) do
            SetUsable(widget, colorOn)
        end
        SetUsable(timerFont, timerOn and db.auraTimerFontEnabled)
        SetUsable(timerOutline, timerOn and db.auraTimerFontEnabled)
        SetUsable(stackFont, db.auraStackFontEnabled)
        SetUsable(stackOutline, db.auraStackFontEnabled)
    end

    f:HookScript("OnShow", Refresh)
    timerColor:HookScript("OnClick", Refresh)
    timerFontOn:HookScript("OnClick", Refresh)
    stackFontOn:HookScript("OnClick", Refresh)
    showAuraCdText:HookScript("OnClick", Refresh)
    showAuraCdText:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            ShowSettingsPopup(f, self)
        end
    end)
    popupOwners[f] = showAuraCdText
    for _, widget in ipairs({ threshold, highThreshold }) do
        widget.searchParentKey = "auraTimerColor"
    end
    for _, widget in ipairs({ stackFontOn, stackSize }) do
        widget.searchNoMaster = true
    end
    Refresh()
    return f
end

local function OpenCDTextWindow(windowKey, frameName, title, prefix, apply, anchor, withFont)
    local f = BBF[windowKey]
    if not f then
        f = CreateSettingsPopup(frameName, title, 300, withFont and 396 or 226)

        local milliseconds = CreateCheckbox(prefix .. "Milliseconds", L["Show_Milliseconds"], f, nil, apply)
        milliseconds:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -28)
        CreateTooltipTwo(milliseconds, L["Show_Milliseconds"], L["Tooltip_Show_Milliseconds_Desc"])

        local lowColor = CreateColorBox(f, prefix .. "LowColor", L["Timer_Low_Color"], apply)
        lowColor:SetPoint("TOPLEFT", f, "TOPLEFT", 16, -60)

        local mediumColor = CreateColorBox(f, prefix .. "BaseColor", L["Timer_Medium_Color"], apply)
        mediumColor:SetPoint("LEFT", lowColor, "RIGHT", 40, 0)

        local highColor = CreateColorBox(f, prefix .. "HighColor", L["Timer_High_Color"], apply)
        highColor:SetPoint("LEFT", mediumColor, "RIGHT", 40, 0)

        local threshold = CreateSlider(f, L["Timer_Low_Threshold"], 1, 20, 1, prefix .. "LowThreshold", "Offset", 180)
        threshold:SetPoint("TOP", f, "TOP", 0, -106)
        threshold.integerOnly = true
        CreateTooltip(threshold, L["Tooltip_Timer_Low_Threshold"])

        local highThreshold = CreateSlider(f, L["Timer_Medium_Threshold"], 10, 120, 1, prefix .. "HighThreshold", "Offset", 180)
        highThreshold:SetPoint("TOP", threshold, "BOTTOM", 0, -26)
        highThreshold.integerOnly = true
        CreateTooltip(highThreshold, L["Tooltip_Timer_Medium_Threshold"])

        local fontOn, textSize, font, outline, shadow
        if withFont then
            fontOn = CreateCheckbox(prefix .. "FontEnabled", L["Change_Font"], f, nil, apply)
            fontOn:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -186)
            CreateTooltipTwo(fontOn, L["Change_Font"], L["Tooltip_CD_Text_Font_Desc"])

            textSize = CreateSlider(f, L["Cooldown_Text_Size"], 0.5, 2, 0.05, prefix .. "Size", "Offset", 180)
            textSize:SetPoint("TOPLEFT", f, "TOPLEFT", 20, -228)
            CreateTooltip(textSize, L["Tooltip_CD_Text_Size_Desc"])

            font = CreateFontDropdown(prefix .. "Font", f, L["Default"], prefix .. "Font", apply,
                { anchorFrame = f, x = 70, y = -231 }, nil, nil, nil, L["Default"])
            outline = CreateSimpleDropdown("FontOutlineDropdown", f, L["Outline_Label"], prefix .. "FontOutline", { "THICKOUTLINE", "OUTLINE", "" },
                apply, { anchorFrame = font, x = 0, y = -5 }, 155)
            shadow = CreateCheckbox(prefix .. "FontShadow", L["Font_Shadow"], f, nil, apply)
            shadow:SetPoint("TOPLEFT", outline, "BOTTOMLEFT", -58, -2)
            CreateTooltipTwo(shadow, L["Font_Shadow"], L["Tooltip_Font_Shadow_Desc"])

            local function RefreshFont()
                local on = BetterBlizzFramesDB[prefix .. "FontEnabled"] and true or false
                font:SetAlpha(on and 1 or 0.5)
                font:SetEnabled(on)
                outline:SetAlpha(on and 1 or 0.5)
                outline:SetEnabled(on)
                shadow:SetAlpha(on and 1 or 0.5)
                shadow:SetEnabled(on)
            end
            fontOn:HookScript("OnClick", RefreshFont)
            f:HookScript("OnShow", RefreshFont)
            RefreshFont()
        end

        local defaultButton = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
        defaultButton:SetSize(80, 22)
        defaultButton:SetPoint("BOTTOM", f, "BOTTOM", 0, 14)
        defaultButton:SetText(L["Default"])
        defaultButton:SetScript("OnClick", function()
            local db, defaults = BetterBlizzFramesDB, BBF.defaultSettings
            db[prefix .. "Milliseconds"] = defaults[prefix .. "Milliseconds"]
            db[prefix .. "LowColor"] = {unpack(defaults[prefix .. "LowColor"])}
            db[prefix .. "BaseColor"] = {unpack(defaults[prefix .. "BaseColor"])}
            db[prefix .. "HighColor"] = {unpack(defaults[prefix .. "HighColor"])}
            milliseconds:SetChecked(db[prefix .. "Milliseconds"] and true or false)
            lowColor.colorTexture:SetColorTexture(unpack(db[prefix .. "LowColor"]))
            mediumColor.colorTexture:SetColorTexture(unpack(db[prefix .. "BaseColor"]))
            highColor.colorTexture:SetColorTexture(unpack(db[prefix .. "HighColor"]))
            threshold:SetValue(defaults[prefix .. "LowThreshold"])
            highThreshold:SetValue(defaults[prefix .. "HighThreshold"])
            db[prefix .. "LowThreshold"] = defaults[prefix .. "LowThreshold"]
            db[prefix .. "HighThreshold"] = defaults[prefix .. "HighThreshold"]
            if textSize then
                textSize:SetValue(defaults[prefix .. "Size"])
                db[prefix .. "Size"] = defaults[prefix .. "Size"]
            end
            apply()
        end)

        BBF[windowKey] = f
    end
    ShowSettingsPopup(f, anchor)
end

function BBF.OpenActionBarCDTextWindow(anchor)
    OpenCDTextWindow("ActionBarCDTextWindow", "BBFActionBarCDTextWindow", L["ActionBar_CD_Text_Color"], "actionBarCDText", BBF.ActionBarCooldownTextColor, anchor)
end

function BBF.OpenInterruptIconCDTextWindow(anchor)
    OpenCDTextWindow("InterruptIconCDTextWindow", "BBFInterruptIconCDTextWindow", L["Interrupt_Icon_Timer_Text"], "interruptIconCDText", BBF.UpdateInterruptIconTimers, anchor, true)
end

function BBF.OpenCDMCDTextWindow(anchor)
    OpenCDTextWindow("CDMCDTextWindow", "BBFCDMCDTextWindow", L["CDM_CD_Text_Color"], "cdmCDText", BBF.CDMCooldownTextColor, anchor)
end

function BBF.OpenActionBarRangeWindow(anchor)
    local f = BBF.ActionBarRangeWindow
    if not f then
        f = CreateSettingsPopup("BBFActionBarRangeWindow", L["Range_Color"], 240, 128)

        local iconColor = CreateColorBox(f, "actionBarRangeIconColor", L["Color"], BBF.ActionBarRangeColor)
        iconColor:SetPoint("TOPLEFT", f, "TOPLEFT", 16, -32)

        local overlayColor = CreateColorBox(f, "actionBarRangeOverlayColor", L["Color"], BBF.ActionBarRangeColor)
        overlayColor:SetPoint("TOPLEFT", f, "TOPLEFT", 16, -32)

        local desaturate = CreateCheckbox("actionBarRangeDesaturate", L["Desaturate_Icon"], f, nil, BBF.ActionBarRangeColor)
        desaturate:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -54)
        CreateTooltipTwo(desaturate, L["Desaturate_Icon"], L["Tooltip_Range_Desaturate_Desc"])

        local useOverlay = CreateCheckbox("actionBarRangeUseOverlay", L["Use_Color_Overlay"], f, nil, BBF.ActionBarRangeColor)
        useOverlay:SetPoint("TOPLEFT", desaturate, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
        CreateTooltipTwo(useOverlay, L["Use_Color_Overlay"], L["Tooltip_Use_Color_Overlay_Desc"])

        local function UpdateColorBox()
            local overlay = BetterBlizzFramesDB.actionBarRangeUseOverlay and true or false
            overlayColor:SetShown(overlay)
            iconColor:SetShown(not overlay)
        end
        useOverlay:HookScript("OnClick", UpdateColorBox)
        UpdateColorBox()

        BBF.ActionBarRangeWindow = f
    end
    ShowSettingsPopup(f, anchor)
end

function BBF.OpenCastOnMeWindow(anchor)
    local f = BBF.CastOnMeWindow
    if not f then
        f = CreateSettingsPopup("BBFCastOnMeWindow", L["Castbar_Target_Highlight"], 260, 96)

        local glowIcon = CreateCheckbox("castBarTargetHighlightGlowIcon", L["Glow_Icon"], f, nil, BBF.UpdateCastOnMeHighlight)
        glowIcon:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -38)
        CreateTooltipTwo(glowIcon, L["Glow_Icon"], L["Tooltip_Glow_Icon_Desc"])

        local useColor = CreateCheckbox("castBarTargetHighlightUseColor", L["Use_Custom_Highlight_Color"], f, nil, BBF.UpdateCastOnMeHighlight)
        useColor:SetPoint("TOPLEFT", glowIcon, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
        CreateTooltipTwo(useColor, L["Use_Custom_Highlight_Color"], L["Tooltip_Use_Custom_Highlight_Color_Desc"])

        local color = CreateColorBox(f, "castBarTargetHighlightColor", "", BBF.UpdateCastOnMeHighlight)
        color:SetWidth(22)
        color:SetPoint("LEFT", useColor.Text, "RIGHT", 0, 0)
        local function UpdateColorBox()
            color:SetAlpha(BetterBlizzFramesDB.castBarTargetHighlightUseColor and 1 or 0.5)
        end
        useColor:HookScript("OnClick", UpdateColorBox)
        UpdateColorBox()

        BBF.CastOnMeWindow = f
    end
    ShowSettingsPopup(f, anchor)
end

function BBF.OpenInterruptRangeWindow(anchor)
    local f = BBF.InterruptRangeWindow
    if not f then
        f = CreateSettingsPopup("BBFInterruptRangeWindow", L["Interrupt_Range_Color"], 240, 175)

        local own = CreateCheckbox("interruptIconRangeOwnSettings", L["Own_Settings"], f, nil, BBF.RefreshInterruptIconRange)
        own:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -30)
        CreateTooltipTwo(own, L["Own_Settings"], L["Tooltip_Interrupt_Range_Own_Desc"])

        local iconColor = CreateColorBox(f, "interruptIconRangeIconColor", L["Color"], BBF.RefreshInterruptIconRange)
        iconColor:SetPoint("TOPLEFT", own, "BOTTOMLEFT", 4, -2)

        local overlayColor = CreateColorBox(f, "interruptIconRangeOverlayColor", L["Color"], BBF.RefreshInterruptIconRange)
        overlayColor:SetPoint("TOPLEFT", own, "BOTTOMLEFT", 4, -2)

        local desaturate = CreateCheckbox("interruptIconRangeDesaturate", L["Desaturate_Icon"], f, nil, BBF.RefreshInterruptIconRange)
        desaturate:SetPoint("TOPLEFT", own, "BOTTOMLEFT", 0, -22)
        CreateTooltipTwo(desaturate, L["Desaturate_Icon"], L["Tooltip_Range_Desaturate_Desc"], L["Requires_Own_Settings"])

        local useOverlay = CreateCheckbox("interruptIconRangeUseOverlay", L["Use_Color_Overlay"], f, nil, BBF.RefreshInterruptIconRange)
        useOverlay:SetPoint("TOPLEFT", desaturate, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
        CreateTooltipTwo(useOverlay, L["Use_Color_Overlay"], L["Tooltip_Interrupt_Range_Overlay_Desc"], L["Requires_Own_Settings"])

        local rangeBorder = CreateCheckbox("interruptIconRangeBorder", L["Range_Color_Border"], f, nil, BBF.RefreshInterruptIconRange)
        rangeBorder:SetPoint("TOPLEFT", useOverlay, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
        CreateTooltipTwo(rangeBorder, L["Range_Color_Border"], L["Tooltip_Range_Color_Border_Desc"])

        local function UpdateState()
            local db = BetterBlizzFramesDB
            local overlay = db.interruptIconRangeUseOverlay and true or false
            overlayColor:SetShown(overlay)
            iconColor:SetShown(not overlay)
            local alpha = db.interruptIconRangeOwnSettings and 1 or 0.5
            for _, widget in ipairs({ iconColor, overlayColor, desaturate, useOverlay }) do
                widget:SetAlpha(alpha)
                if widget.SetEnabled then
                    widget:SetMotionScriptsWhileDisabled(true)
                    widget:SetEnabled(alpha == 1)
                end
            end
        end
        own:HookScript("OnClick", UpdateState)
        useOverlay:HookScript("OnClick", UpdateState)
        UpdateState()

        BBF.InterruptRangeWindow = f
    end
    ShowSettingsPopup(f, anchor)
end

function BBF.OpenIconTweaksWindow(anchor)
    local f = BBF.IconTweaksWindow
    if f and f:IsShown() then
        f:Hide()
        return
    end
    if InCombatLockdown() then
        BBF.Print(L["Print_Icon_Tweaks_Combat"])
        return
    end
    if not f then
        f = CreateSettingsPopup("BBFIconTweaksWindow", L["Icon_Tweaks"], 440, 320)
        local groups = {
            { key = "player", label = L["Icon_Tweaks_PlayerFrame"] },
            { key = "target", label = L["Icon_Tweaks_TargetFocusFrame"] },
            { key = "party", label = L["Icon_Tweaks_PartyFrame"], tooltip = L["Tooltip_Icon_Tweaks_Party"] },
            { key = "tot", label = L["Target_of_Target"] },
        }
        f.selected = { player = "Leader", target = "Leader", party = "Leader", tot = "StatusText" }
        f.selectedGroup = 1
        f.rows = {}
        local SLIDER_WIDTH, SLIDER_ROW, EXTRA_ROW = 92, -156, -162
        local LEVEL_ROW, LEVEL_EXTRA = SLIDER_ROW - 58, EXTRA_ROW - 58
        local COLUMN = { 22, 126, 230, 334 }
        local STATUS_ROW, STATUS_LINE, STATUS_GAP = -172, 38, 104
        local POPUP_HEIGHT, STATUS_HEIGHT = 320, 380
        local STATUS_GROUPS = { player = "Player", target = "Target", party = "Party", tot = "ToT" }
        local STATUS_AXES = {
            { "X", L["X_Offset"], -50, 50, 0.5, 0 },
            { "Y", L["Y_Offset"], -50, 50, 0.5, 0 },
            { "Center", L["Center_Nudge"], -50, 50, 0.5, 0 },
            { "Scale", L["Size"], 0.5, 2, 0.05, 1 },
            { "LeftInset", L["Left_Inset"], -50, 50, 0.5, 0 },
            { "RightInset", L["Right_Inset"], -50, 50, 0.5, 0 },
        }

        local function Divider(point, y)
            local line = f:CreateTexture(nil, "ARTWORK")
            line:SetColorTexture(1, 1, 1, 0.12)
            line:SetHeight(1)
            line:SetPoint("LEFT", f, point .. "LEFT", 16, y)
            line:SetPoint("RIGHT", f, point .. "RIGHT", -12, y)
            return line
        end

        local intro = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        intro:SetPoint("TOPLEFT", f, "TOPLEFT", 16, -30)
        intro:SetWidth(408)
        intro:SetJustifyH("LEFT")
        intro:SetText(L["Icon_Tweaks_Intro"])

        local function EnableIconTweaks()
            if f.syncing then return end
            if not BetterBlizzFramesDB.unitFrameIconTweaks and BBF.iconTweaksCheckbox then
                BBF.iconTweaksCheckbox:Click()
            end
        end

        for _, group in ipairs(groups) do
            f.rows[group.key] = {}
            for _, element in ipairs(BBF.IconTweakElements[group.key]) do
                local row = CreateFrame("Frame", nil, f)
                row:SetAllPoints()
                row:Hide()
                local context = group.label .. " " .. element.label
                function row.searchReveal()
                    f.SelectElement(group.key, element.key)
                end
                if element.statusText then
                    local prefix = "statusTextTweak" .. STATUS_GROUPS[group.key]
                    row.statusText = true
                    row.sliders = {}
                    for i, part in ipairs({ { "Health", L["Icon_Tweaks_Health"] }, { "Mana", L["Power_Mana"] } }) do
                        local y = STATUS_ROW - (i - 1) * STATUS_GAP
                        local header = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
                        header:SetPoint("TOPLEFT", f, "TOPLEFT", 16, y + 30)
                        header:SetText(part[2])
                        for j, axis in ipairs(STATUS_AXES) do
                            local slider = CreateSlider(row, axis[2], axis[3], axis[4], axis[5], prefix .. part[1] .. axis[1], "Offset", SLIDER_WIDTH)
                            slider:SetPoint("TOPLEFT", f, "TOPLEFT", COLUMN[(j - 1) % 4 + 1], y - math.floor((j - 1) / 4) * STATUS_LINE)
                            slider.searchContext = context .. " " .. part[2]
                            local default = axis[6]
                            slider:HookScript("OnValueChanged", function(_, value)
                                if value ~= default then
                                    EnableIconTweaks()
                                end
                            end)
                            row.sliders[#row.sliders + 1] = { slider = slider, default = default }
                        end
                    end
                    f.rows[group.key][element.key] = row
                elseif element.level then
                    local prefix = "levelTweak" .. (group.key == "player" and "Player" or group.key == "target" and "Target" or "Party")
                    row.TextScale = CreateSlider(row, L["Level_Text_Scale"], 0.5, 2, 0.05, prefix .. "TextScale", "Offset", SLIDER_WIDTH)
                    row.TextScale:SetPoint("TOPLEFT", f, "TOPLEFT", COLUMN[3], SLIDER_ROW)
                    row.RingScale = CreateSlider(row, L["Level_Ring_Scale"], 0.5, 2, 0.05, prefix .. "RingScale", "Offset", SLIDER_WIDTH)
                    row.RingScale:SetPoint("TOPLEFT", f, "TOPLEFT", COLUMN[4], SLIDER_ROW)
                    row.X = CreateSlider(row, L["X_Offset"], -100, 100, 0.5, prefix .. "X", "Offset", SLIDER_WIDTH)
                    row.X:SetPoint("TOPLEFT", f, "TOPLEFT", COLUMN[1], SLIDER_ROW)
                    row.Y = CreateSlider(row, L["Y_Offset"], -100, 100, 0.5, prefix .. "Y", "Offset", SLIDER_WIDTH)
                    row.Y:SetPoint("TOPLEFT", f, "TOPLEFT", COLUMN[2], SLIDER_ROW)
                    row.TextX = CreateSlider(row, "x", -1, 1, 0.1, prefix .. "TextX", "Offset", SLIDER_WIDTH)
                    row.TextX:SetPoint("TOPLEFT", f, "TOPLEFT", COLUMN[1], LEVEL_ROW)
                    row.TextY = CreateSlider(row, "y", -1, 1, 0.1, prefix .. "TextY", "Offset", SLIDER_WIDTH)
                    row.TextY:SetPoint("TOPLEFT", f, "TOPLEFT", COLUMN[2], LEVEL_ROW)
                    local nudgeLabel = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                    nudgeLabel:SetPoint("BOTTOM", f, "TOPLEFT", (COLUMN[1] + COLUMN[2] + SLIDER_WIDTH) / 2, LEVEL_ROW + 16)
                    nudgeLabel:SetText(L["Level_Text_Nudge"] .. ":")
                    CreateTooltipTwo(row.TextX, L["Level_Text_Nudge"], L["Tooltip_Level_Text_Nudge"])
                    CreateTooltipTwo(row.TextY, L["Level_Text_Nudge"], L["Tooltip_Level_Text_Nudge"])
                    row.HideRing = CreateCheckbox(prefix .. "HideRing", L["Hide_Ring"], row, nil, BBF.UpdateLevelTweaks)
                    row.HideRing:SetPoint("LEFT", row.TextY, "RIGHT", 14, 0)
                    for _, slider in ipairs({ row.X, row.Y, row.TextX, row.TextY }) do
                        slider:HookScript("OnValueChanged", function(_, value)
                            if value ~= 0 then
                                EnableIconTweaks()
                            end
                        end)
                    end
                    for _, slider in ipairs({ row.TextScale, row.RingScale }) do
                        slider:HookScript("OnValueChanged", function(_, value)
                            if value ~= 1 then
                                EnableIconTweaks()
                            end
                        end)
                    end
                    row.HideRing:HookScript("OnClick", function(self)
                        if self:GetChecked() then
                            EnableIconTweaks()
                        end
                    end)
                    for _, widget in ipairs({ row.X, row.Y, row.TextX, row.TextY, row.TextScale, row.RingScale, row.HideRing }) do
                        widget.searchContext = context
                    end
                    row.level = true
                    row.keys = { X = prefix .. "X", Y = prefix .. "Y" }
                    row.textKeys = { TextX = prefix .. "TextX", TextY = prefix .. "TextY" }
                    f.rows[group.key][element.key] = row
                else
                local xKey = BBF.IconTweakKey(group.key, element.key, "X")
                local yKey = BBF.IconTweakKey(group.key, element.key, "Y")
                local scaleKey = BBF.IconTweakKey(group.key, element.key, "Scale")
                row.X = CreateSlider(row, L["X_Offset"], -100, 100, 0.5, xKey, "Offset", SLIDER_WIDTH)
                row.X:SetPoint("TOPLEFT", f, "TOPLEFT", COLUMN[1], SLIDER_ROW)
                row.Y = CreateSlider(row, L["Y_Offset"], -100, 100, 0.5, yKey, "Offset", SLIDER_WIDTH)
                row.Y:SetPoint("TOPLEFT", f, "TOPLEFT", COLUMN[2], SLIDER_ROW)
                row.Scale = CreateSlider(row, L["Scale"], 0.5, 2, 0.05, scaleKey, "Offset", SLIDER_WIDTH)
                row.Scale:SetPoint("TOPLEFT", f, "TOPLEFT", COLUMN[3], SLIDER_ROW)
                for _, slider in ipairs({ row.X, row.Y }) do
                    slider:HookScript("OnValueChanged", function(_, value)
                        if value ~= 0 then
                            EnableIconTweaks()
                        end
                    end)
                end
                row.Scale:HookScript("OnValueChanged", function(_, value)
                    if value ~= 1 then
                        EnableIconTweaks()
                    end
                end)
                for _, slider in ipairs({ row.X, row.Y, row.Scale }) do
                    slider.searchContext = context
                end
                row.keys = { X = xKey, Y = yKey }
                f.rows[group.key][element.key] = row
                end
            end
        end

        f.levelOptions = CreateFrame("Frame", nil, f)
        f.levelOptions:SetAllPoints()
        f.levelOptions:Hide()
        local fontDropdown, fontContainer = CreateFontDropdown("levelTweakFont", f.levelOptions, L["Default"], "levelTweakFont", BBF.UpdateLevelTweaks,
            { anchorFrame = f, x = 0, y = LEVEL_EXTRA }, 120, nil, nil, L["Default"])
        local outlineDropdown, outlineContainer = CreateSimpleDropdown("FontOutlineDropdown", f.levelOptions, L["Outline_Label"], "levelTweakFontOutline", { "THICKOUTLINE", "OUTLINE", "" },
            BBF.UpdateLevelTweaks, { anchorFrame = f, x = 0, y = LEVEL_EXTRA }, 120)
        for _, pair in ipairs({ { fontDropdown, fontContainer }, { outlineDropdown, outlineContainer } }) do
            pair[1]:SetScale(0.85)
            pair[2]:SetWidth(120 * 0.85)
        end
        fontContainer:ClearAllPoints()
        fontContainer:SetPoint("TOPLEFT", f, "TOPLEFT", COLUMN[1] + fontDropdown.LabelText:GetStringWidth() + 6, LEVEL_EXTRA)
        outlineContainer:ClearAllPoints()
        outlineContainer:SetPoint("TOPLEFT", fontContainer, "TOPRIGHT", outlineDropdown.LabelText:GetStringWidth() + 22, 0)
        for _, dropdown in ipairs({ fontDropdown, outlineDropdown }) do
            dropdown.LabelText:ClearAllPoints()
            dropdown.LabelText:SetPoint("RIGHT", dropdown, "LEFT", -6, 0)
        end

        local groupLabel = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        groupLabel:SetPoint("TOPLEFT", f, "TOPLEFT", 16, -68)
        groupLabel:SetText(L["Icon_Tweaks_Select_Group"])

        local DROPDOWN_SCALE = 0.85
        local groupDropdown = CreateFrame("DropdownButton", nil, f, "WowStyle1DropdownTemplate")
        groupDropdown:SetScale(DROPDOWN_SCALE)
        groupDropdown:SetPoint("TOPLEFT", f, "TOPLEFT", 16 / DROPDOWN_SCALE, -86 / DROPDOWN_SCALE)
        groupDropdown:SetWidth(130)

        local dropdown = CreateFrame("DropdownButton", nil, f, "WowStyle1DropdownTemplate")
        dropdown:SetScale(DROPDOWN_SCALE)
        dropdown:SetPoint("LEFT", groupDropdown, "RIGHT", 6, 0)
        dropdown:SetWidth(130)
        f.dropdown = dropdown

        Divider("TOP", -128)
        Divider("BOTTOM", 32)

        local reset = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
        reset:SetSize(64, 22)
        reset:SetPoint("TOPRIGHT", f, "TOPRIGHT", -36, -98)
        reset:SetText(L["Reset"])

        BetterBlizzFramesDB.iconMoverGuideAlpha = nil
        BBF.UpdateIconMoverGuideAlpha(1)
        local guideAlpha = CreateSlider(f, L["Guide_Opacity"], 0, 1, 0.05, "iconMoverGuideAlpha", "Offset", 100)
        guideAlpha:SetPoint("TOPRIGHT", f, "TOPRIGHT", -18, -78)
        CreateTooltipTwo(guideAlpha, L["Guide_Opacity"], L["Tooltip_Guide_Opacity_Desc"])

        f.hint = f:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        f.hint:SetPoint("BOTTOM", f, "BOTTOM", 0, 13)
        f.hint:SetWidth(408)

        local function Group()
            return groups[f.selectedGroup].key
        end

        function f.ShowSelected()
            local group = Group()
            local selected = f.rows[group][f.selected[group]]
            for _, rows in pairs(f.rows) do
                for _, row in pairs(rows) do
                    row:SetShown(row == selected)
                end
            end
            f.levelOptions:SetShown(selected.level or false)
            f:SetHeight(selected.statusText and STATUS_HEIGHT or POPUP_HEIGHT)
            local need = group == "party" and L["Icon_Tweaks_Need_Party"]
            if selected.statusText then
                if group == "tot" and not BetterBlizzFramesDB.statusTextExtra then
                    need = L["Icon_Tweaks_Need_ToT_Texts"]
                end
                f.hint:SetText(need or "")
            else
                f.hint:SetText(need and need .. " " .. L["Move_Names_Hint"] or L["Move_Names_Hint"])
            end
            groupDropdown:GenerateMenu()
            dropdown:GenerateMenu()
            if selected.statusText then
                BBF.HideIconMover()
            else
                BBF.ShowIconMover(group, f.selected[group])
            end
        end

        dropdown:SetupMenu(function(_, rootDescription)
            local group = Group()
            rootDescription:SetMinimumWidth(140)
            for _, element in ipairs(BBF.IconTweakElements[group]) do
                local radio = rootDescription:CreateRadio(element.label, function()
                    return f.selected[group] == element.key
                end, function()
                    f.selected[group] = element.key
                    f.ShowSelected()
                end)
                radio:AddInitializer(function(button)
                    local icon = button:AttachTexture()
                    icon:SetSize(16, 16)
                    icon:SetPoint("RIGHT")
                    local art = BBF.IconTweakMenuIcon(element)
                    if C_Texture.GetAtlasInfo(art) then
                        icon:SetAtlas(art)
                    else
                        icon:SetTexture(art)
                    end
                end)
                radio:SetTooltip(function(tooltip)
                    GameTooltip_SetTitle(tooltip, element.label)
                    GameTooltip_AddNormalLine(tooltip, BBF.IconTweakTooltip(group, element))
                end)
            end
        end)

        reset:SetScript("OnClick", function()
            local row = f.rows[Group()][f.selected[Group()]]
            if row.statusText then
                for _, entry in ipairs(row.sliders) do
                    entry.slider:SetValue(entry.default)
                end
                return
            end
            row.X:SetValue(0)
            row.Y:SetValue(0)
            if row.level then
                row.TextScale:SetValue(1)
                row.RingScale:SetValue(1)
                row.TextX:SetValue(0)
                row.TextY:SetValue(0)
                if row.HideRing:GetChecked() then
                    row.HideRing:Click()
                end
                BBF.UpdateLevelTweaks()
            else
                row.Scale:SetValue(1)
            end
            BBF.UpdateIconTweaks()
        end)

        groupDropdown:SetupMenu(function(_, rootDescription)
            rootDescription:SetMinimumWidth(140)
            for i, group in ipairs(groups) do
                local radio = rootDescription:CreateRadio(group.label, function()
                    return f.selectedGroup == i
                end, function()
                    local current = f.selected[Group()]
                    f.selectedGroup = i
                    if f.rows[group.key][current] then
                        f.selected[group.key] = current
                    end
                    f.ShowSelected()
                end)
                if group.tooltip then
                    radio:SetTooltip(function(tooltip)
                        GameTooltip_SetTitle(tooltip, group.label)
                        GameTooltip_AddNormalLine(tooltip, group.tooltip)
                    end)
                end
            end
        end)

        function BBF.OnIconMoved(group, key)
            local row = f.rows[group][key]
            for axis, dbKey in pairs(row.keys) do
                local slider = row[axis]
                local value = BetterBlizzFramesDB[dbKey]
                local minValue, maxValue = slider:GetMinMaxValues()
                if value < minValue or value > maxValue then
                    slider:SetMinMaxValues(math.min(value - 30, minValue), math.max(value + 30, maxValue))
                end
                slider:SetValue(value)
            end
        end

        f:HookScript("OnShow", function(self)
            self:RegisterEvent("PLAYER_REGEN_DISABLED")
            self.syncing = true
            for _, rows in pairs(self.rows) do
                for _, row in pairs(rows) do
                    if row.level then
                        for axis, dbKey in pairs(row.textKeys) do
                            row[axis]:SetValue(BetterBlizzFramesDB[dbKey])
                        end
                    end
                end
            end
            self.syncing = nil
            self.ShowSelected()
        end)
        f:HookScript("OnHide", function(self)
            self:UnregisterEvent("PLAYER_REGEN_DISABLED")
            BBF.HideIconMover()
        end)
        f:SetScript("OnEvent", function(self)
            self:Hide()
        end)

        function f.SelectElement(group, key)
            for i, entry in ipairs(groups) do
                if entry.key == group then
                    f.selectedGroup = i
                end
            end
            f.selected[group] = key
            f.ShowSelected()
        end

        local sections = {}
        for _, group in ipairs(groups) do
            for _, element in ipairs(BBF.IconTweakElements[group.key]) do
                sections[#sections + 1] = {
                    title = L["Icon_Tweaks"],
                    label = BBF.IconTweakTooltip(group.key, element),
                    group = group.key == "tot" and group.label .. " " .. L["Icon_Tweaks_ToT"] or group.label,
                    name = element.label .. " " .. element.move,
                    terms = BBF.IconTweakSearchTerm(group.key, element),
                    widget = dropdown,
                    reveal = f.rows[group.key][element.key].searchReveal,
                }
            end
        end
        BBF.iconTweaksCheckbox.searchSections = sections

        BBF.AddMasterNotice(f, BBF.iconTweaksCheckbox, "TOPLEFT", 16, -31, intro)
        BBF.IconTweaksWindow = f
    end
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", anchor or BetterBlizzFrames, "BOTTOMLEFT", 0, -6)
    f:Show()
end

local function SetWidgetsEnabled(widgets, enabled)
    for _, widget in ipairs(widgets) do
        if enabled then
            EnableElement(widget)
        else
            DisableElement(widget)
        end
    end
end

local function OpenFinishEffectWindow(windowKey, title, prefix, apply, anchor)
    local f = BBF[windowKey]
    if not f then
        f = CreateSettingsPopup("BBF" .. windowKey, title, 240, 460)

        local previewBox = CreateBorderedFrame(f, 204, 104, 0, 0, f)
        previewBox:ClearAllPoints()
        previewBox:SetPoint("BOTTOM", f, "BOTTOM", 2, 14)
        previewBox:SetFrameLevel(f:GetFrameLevel() + 1)
        local previewTitle = previewBox:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        previewTitle:SetPoint("TOP", previewBox, "TOP", 0, -7)
        previewTitle:SetFont(fontSmall, 13)
        previewTitle:SetText(L["Preview"])

        local preview = CreateFrame("Button", nil, previewBox)
        preview:SetSize(30, 30)
        preview:SetPoint("BOTTOM", previewBox, "BOTTOM", 0, 28)
        preview.icon = preview:CreateTexture(nil, "ARTWORK")
        preview.icon:SetAllPoints(preview)
        preview.icon:SetTexture("Interface\\Icons\\Spell_Frost_Frost")

        local mask = preview:CreateMaskTexture()
        local border = preview:CreateTexture(nil, "OVERLAY")
        preview.bbfBorder = border
        if prefix == "cdmFinishEffect" then
            preview.bbfCDM = true
            mask:SetAtlas("UI-HUD-CoolDownManager-Mask")
            mask:SetPoint("TOPLEFT", preview.icon, "TOPLEFT", 1, -1)
            mask:SetPoint("BOTTOMRIGHT", preview.icon, "BOTTOMRIGHT", -1, 1)
            border:SetAtlas("UI-HUD-CoolDownManager-IconOverlay")
            border:SetPoint("TOPLEFT", preview, "TOPLEFT", -6, 5)
            border:SetPoint("BOTTOMRIGHT", preview, "BOTTOMRIGHT", 6, -5)
        else
            mask:SetAtlas("UI-HUD-ActionBar-IconFrame-Mask", false, nil, nil, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
            mask:SetSize(42, 42)
            mask:SetPoint("CENTER", preview.icon, "CENTER")
            border:SetAtlas("UI-HUD-ActionBar-IconFrame")
            border:SetSize(30.7, 30)
            border:SetPoint("TOPLEFT", preview, "TOPLEFT", 0, 0)
        end
        preview.icon:AddMaskTexture(mask)

        local function Preview()
            BBF.PlayFinishEffect(prefix, preview, 1, "TOOLTIP")
        end
        local function PreviewAlert()
            BBF.PlayFinishEffect(prefix, preview, 1, "TOOLTIP", "alert")
        end
        preview:SetScript("OnClick", Preview)
        CreateTooltip(preview, L["Tooltip_CD_Finish_Effect_Preview"])

        local effect = CreateLegacySizedDropdown(f, 110)
        effect:SetPoint("TOPRIGHT", f, "TOPRIGHT", -8, -30)
        local effectLabel = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        effectLabel:SetPoint("LEFT", f, "TOPLEFT", 25, -46)
        effectLabel:SetText(L["Finish_Effect_Label"])
        effectLabel:SetFont(fontSmall, 13)
        effect.LabelText = effectLabel
        effect:SetupMenu(function(_, rootDescription)
            MenuTitle(rootDescription, L["Finish_Effect_Combine"])
            for _, name in ipairs({ "pulse", "shine", "flare", "alert", "glow", "pop", "sweep", "burst", "sunburst", "bang", "heartbeat" }) do
                local option = rootDescription:CreateCheckbox(L["Finish_Effect_" .. name], function()
                    return BBF.IsFinishEffectSelected(prefix, name)
                end, function()
                    BBF.SelectFinishEffect(prefix, name, IsShiftKeyDown())
                    apply()
                    f.Sync()
                    Preview()
                end)
                if name == "alert" then
                    option:SetTooltip(function(tooltip)
                        GameTooltip_SetTitle(tooltip, L["Finish_Effect_alert"])
                        GameTooltip_AddNormalLine(tooltip, L["Tooltip_Finish_Effect_Alert"])
                    end)
                end
                option:HookOnEnter(function()
                    BBF.PlayFinishEffect(prefix, preview, 1, "TOOLTIP", name)
                end)
            end
        end)

        local minDuration = CreateSlider(f, L["Finish_Effect_Min_CD"], 2, 180, 1, prefix .. "MinDuration", "Offset", 190)
        minDuration:SetPoint("TOP", f, "TOP", 0, -88)
        CreateTooltipTwo(minDuration, L["Finish_Effect_Min_CD"], L["Tooltip_Finish_Effect_Min_CD"])
        minDuration:HookScript("OnMouseUp", Preview)

        local scale = CreateSlider(f, L["Scale"], 0.5, 2, 0.05, prefix .. "Scale", "Offset", 190)
        scale:SetPoint("TOP", f, "TOP", 0, -126)
        scale:HookScript("OnMouseUp", Preview)

        local speed = CreateSlider(f, L["Animation_Speed"], 0.2, 2, 0.05, prefix .. "Speed", "Offset", 190)
        speed:SetPoint("TOP", f, "TOP", 0, -164)
        speed:HookScript("OnMouseUp", Preview)

        local useColor = CreateCheckbox(prefix .. "UseColor", L["Finish_Effect_Use_Color"], f, nil, apply)
        useColor:SetPoint("TOPLEFT", f, "TOPLEFT", 22, -190)
        CreateTooltipTwo(useColor, L["Finish_Effect_Use_Color"], L["Tooltip_Finish_Effect_Use_Color"])

        local previewTimer
        local color = CreateColorBox(f, prefix .. "Color", "", function()
            apply()
            if previewTimer then previewTimer:Cancel() end
            previewTimer = C_Timer.NewTimer(0.3, Preview)
        end)
        color:SetWidth(22)
        color:SetPoint("LEFT", useColor.Text, "RIGHT", 0, 0)

        local solid = CreateCheckbox(prefix .. "Solid", L["Finish_Effect_Solid"], f, nil, apply)
        solid:SetPoint("TOPLEFT", f, "TOPLEFT", 22, -214)
        CreateTooltipTwo(solid, L["Finish_Effect_Solid"], L["Tooltip_Finish_Effect_Solid"])
        solid:HookScript("OnClick", Preview)

        local longAlert = CreateCheckbox(prefix .. "LongAlert", L["Finish_Effect_Long_Alert"], f, nil, apply)
        longAlert:SetPoint("TOPLEFT", f, "TOPLEFT", 22, -238)
        CreateTooltipTwo(longAlert, L["Finish_Effect_Long_Alert"], L["Tooltip_Finish_Effect_Long_Alert"])

        local longMinutes = CreateSlider(f, L["Finish_Effect_Long_Minutes"], 1, 10, 0.5, prefix .. "LongAlertMinutes", "Offset", 190)
        longMinutes:SetPoint("TOP", f, "TOP", 0, -282)
        CreateTooltipTwo(longMinutes, L["Finish_Effect_Long_Minutes"], L["Tooltip_Finish_Effect_Long_Minutes"])
        longMinutes.searchParentKey = prefix .. "LongAlert"
        longMinutes:HookScript("OnMouseUp", function(self)
            if self:IsEnabled() then PreviewAlert() end
        end)

        local share = CreateCheckbox("finishEffectShared", L["Finish_Effect_Shared"], f, nil, apply)
        share:SetPoint("TOPLEFT", f, "TOPLEFT", 22, -308)
        CreateTooltipTwo(share, L["Finish_Effect_Shared"], L["Tooltip_Finish_Effect_Shared"])
        share:HookScript("OnClick", function()
            local other = BBF[prefix == "cdFinishEffect" and "CDMFinishEffectWindow" or "CDFinishEffectWindow"]
            if other then other.Refresh() end
        end)

        function f.Sync()
            local db = BetterBlizzFramesDB
            local available = not BBF.IsFinishEffectSelected(prefix, "alert")
            SetWidgetsEnabled({ longAlert }, available)
            local colorable = BBF.IsFinishEffectColorable(prefix)
            local colored = colorable and db[prefix .. "UseColor"]
            SetWidgetsEnabled({ useColor }, colorable)
            SetWidgetsEnabled({ solid }, BBF.CanFinishEffectBeSolid(prefix))
            color:SetAlpha(colored and 1 or 0.5)
            color:EnableMouse(colored)
            SetWidgetsEnabled({ longMinutes }, available and db[prefix .. "LongAlert"])
        end

        local sliders = { MinDuration = minDuration, Scale = scale, Speed = speed, LongAlertMinutes = longMinutes }
        function f.Refresh()
            local db = BetterBlizzFramesDB
            for setting, slider in pairs(sliders) do
                local value = db[prefix .. setting]
                local low, high = slider:GetMinMaxValues()
                slider:SetMinMaxValues(math.min(low, value), math.max(high, value))
                slider:SetValue(value)
            end
            useColor:SetChecked(db[prefix .. "UseColor"])
            solid:SetChecked(db[prefix .. "Solid"])
            longAlert:SetChecked(db[prefix .. "LongAlert"])
            share:SetChecked(db.finishEffectShared)
            color.colorTexture:SetColorTexture(unpack(db[prefix .. "Color"]))
            effect:GenerateMenu()
            f.Sync()
        end
        useColor:HookScript("OnClick", function()
            f.Sync()
            Preview()
        end)
        longAlert:HookScript("OnClick", function(self)
            f.Sync()
            if self:GetChecked() then PreviewAlert() end
        end)
        f.Sync()

        BBF[windowKey] = f
    end
    ShowSettingsPopup(f, anchor)
end

function BBF.OpenCDFinishEffectWindow(anchor)
    OpenFinishEffectWindow("CDFinishEffectWindow", L["CD_Finish_Effect"], "cdFinishEffect", BBF.CDFinishEffect, anchor)
end

function BBF.OpenCDMFinishEffectWindow(anchor)
    OpenFinishEffectWindow("CDMFinishEffectWindow", L["CDM_Finish_Effect"], "cdmFinishEffect", BBF.CDMFinishEffect, anchor)
end

function BBF.OpenArenaNamesWindow(anchor)
    local f = BBF.ArenaNamesWindow
    if not f then
        f = CreateSettingsPopup("BBFArenaNamesWindow", L["Arena_Names"], 290, 112)

        local targetAndFocusArenaNames = CreateCheckbox("targetAndFocusArenaNames", L["Target_And_Focus_Arena_Names"], f)
        targetAndFocusArenaNames:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -30)
        CreateTooltipTwo(targetAndFocusArenaNames, L["Arena_Names"], L["Tooltip_Arena_Names_Target_Focus_Desc"])

        local partyArenaNames = CreateCheckbox("partyArenaNames", L["Party"], f)
        partyArenaNames:SetPoint("LEFT", targetAndFocusArenaNames.text, "RIGHT", 0, 0)
        CreateTooltipTwo(partyArenaNames, L["Arena_Names"], L["Tooltip_Party_Arena_Names_Desc"])

        local showSpecName = CreateCheckbox("showSpecName", L["Show_Spec_Name"], f)
        showSpecName:SetPoint("TOPLEFT", targetAndFocusArenaNames, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
        CreateTooltipTwo(showSpecName, L["Show_Spec_Name"], string.format(L["Tooltip_Show_Spec_Name_Desc"], (BetterBlizzFramesDB.targetAndFocusArenaNamePartyOverride and L["True"] or L["False"])))
        showSpecName:SetScript("OnMouseDown", function(self, button)
            if button == "RightButton" then
                BetterBlizzFramesDB.targetAndFocusArenaNamePartyOverride = not BetterBlizzFramesDB.targetAndFocusArenaNamePartyOverride
                local value = (BetterBlizzFramesDB.targetAndFocusArenaNamePartyOverride and L["True"] or L["False"])
                GameTooltip:ClearLines()
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:AddLine(L["Show_Spec_Name"])
                GameTooltip:AddLine(L["Tooltip_Show_Spec_Name_Tip_Prefix"] .. value .. "|r", 1, 1, 1, true)
                GameTooltip:Show()
                CreateTooltipTwo(showSpecName, L["Show_Spec_Name"], string.format(L["Tooltip_Show_Spec_Name_Desc"], value))
                BBF.AllNameChanges()
            end
        end)

        local shortArenaSpecName = CreateCheckbox("shortArenaSpecName", L["Short"], f)
        shortArenaSpecName:SetPoint("LEFT", showSpecName.Text, "RIGHT", 0, 0)
        CreateTooltip(shortArenaSpecName, BBF.ArenaEnemyNote(L["Tooltip_Short_Arena_Spec_Name"]))

        local showArenaID = CreateCheckbox("showArenaID", L["Show_Arena_ID"], f)
        showArenaID:SetPoint("TOPLEFT", showSpecName, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
        CreateTooltip(showArenaID, L["Tooltip_Show_Arena_ID"])

        function f.Sync()
            local db = BetterBlizzFramesDB
            targetAndFocusArenaNames:SetChecked(db.targetAndFocusArenaNames)
            partyArenaNames:SetChecked(db.partyArenaNames)
            SetWidgetsEnabled({ targetAndFocusArenaNames, partyArenaNames }, db.arenaNames)
            SetWidgetsEnabled({ showSpecName, shortArenaSpecName, showArenaID }, db.arenaNames and (db.targetAndFocusArenaNames or db.partyArenaNames))
        end

        local function OnSubClick()
            local db = BetterBlizzFramesDB
            if db.arenaNames and not db.targetAndFocusArenaNames and not db.partyArenaNames then
                BBF.arenaNamesCheckbox:Click()
            end
            f.Sync()
        end
        targetAndFocusArenaNames:HookScript("OnClick", OnSubClick)
        partyArenaNames:HookScript("OnClick", OnSubClick)
        f.Sync()

        BBF.ArenaNamesWindow = f
    end
    ShowSettingsPopup(f, anchor)
end

function BBF.OpenOverShieldsWindow(anchor)
    local f = BBF.OverShieldsWindow
    if not f then
        f = CreateSettingsPopup("BBFOverShieldsWindow", L["Overshields"], 250, 86)

        local unitFrames = CreateCheckbox("overShieldsUnitFrames", L["UnitFrame_Overshields"], f)
        unitFrames:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -30)
        CreateTooltipTwo(unitFrames, L["UnitFrame_Overshields"], L["Tooltip_UnitFrame_Overshields_Desc"])

        local compact = CreateCheckbox("overShieldsCompactUnitFrames", L["Compact_UnitFrames_Overshields"], f)
        compact:SetPoint("TOPLEFT", unitFrames, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
        CreateTooltipTwo(compact, L["Compact_UnitFrames_Overshields"], L["Tooltip_Compact_UnitFrames_Overshields_Desc"])

        for _, box in ipairs({ unitFrames, compact }) do
            box:HookScript("OnClick", function()
                BBF.HookOverShields()
                BBF.ShowPopup("BBF_CONFIRM_RELOAD")
            end)
        end

        function f.Sync()
            local db = BetterBlizzFramesDB
            unitFrames:SetChecked(db.overShieldsUnitFrames)
            compact:SetChecked(db.overShieldsCompactUnitFrames)
            SetWidgetsEnabled({ unitFrames, compact }, db.overShields)
        end
        f.Sync()

        BBF.OverShieldsWindow = f
    end
    ShowSettingsPopup(f, anchor)
end

function BBF.OpenPlayerDispelGlowWindow(anchor)
    local f = BBF.PlayerDispelGlowWindow
    if not f then
        f = CreateSettingsPopup("BBFPlayerDispelGlowWindow", L["Dispel_Glow"], 200, 100)

        local types = CreateMultiSelectDropdown(L["Dispel_Glow_Types"], f, {
            { key = "playerDispelGlowMine", label = L["Dispellable_By_Me"] },
            { key = "playerDispelGlowMagic", label = L["Dispel_Magic"], triState = true, crossTooltip = L["Tooltip_Dispel_Cross"]:format(L["Dispel_Magic"]) },
            { key = "playerDispelGlowCurse", label = L["Dispel_Curse"], triState = true, crossTooltip = L["Tooltip_Dispel_Cross"]:format(L["Dispel_Curse"]) },
            { key = "playerDispelGlowDisease", label = L["Dispel_Disease"], triState = true, crossTooltip = L["Tooltip_Dispel_Cross"]:format(L["Dispel_Disease"]) },
            { key = "playerDispelGlowPoison", label = L["Dispel_Poison"], triState = true, crossTooltip = L["Tooltip_Dispel_Cross"]:format(L["Dispel_Poison"]) },
            { key = "playerDispelGlowBleed", label = L["Dispel_Bleed"], triState = true, crossTooltip = L["Tooltip_Dispel_Cross"]:format(L["Dispel_Bleed"]) },
        }, 150, BBF.PlayerDispelGlowCaller)
        types:SetPoint("TOPLEFT", f, "TOPLEFT", 22, -38)
        CreateTooltipTwo(types, L["Dispel_Glow_Types"], L["Tooltip_Dispel_Glow_Types"])

        function f.Sync()
            SetWidgetsEnabled({ types }, BetterBlizzFramesDB.playerDispelGlow)
        end
        f.Sync()

        BBF.PlayerDispelGlowWindow = f
    end
    ShowSettingsPopup(f, anchor)
end

function BBF.OpenQueueTimerWindow(anchor)
    local f = BBF.QueueTimerWindow
    if not f then
        f = CreateSettingsPopup("BBFQueueTimerWindow", L["Queue_Timer"], 230, 86)

        local audio = CreateCheckbox("queueTimerAudio", L["Sound_Effect"], f)
        audio:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -30)
        CreateTooltipTwo(audio, L["Sound_Effect"], L["Tooltip_Queue_Timer_SFX_Desc"], L["Tooltip_Queue_Timer_SFX_Note"])

        local warning = CreateCheckbox("queueTimerWarning", L["Sound_Alert"], f)
        warning:SetPoint("TOPLEFT", audio, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
        CreateTooltipTwo(warning, L["Sound_Alert"], L["Tooltip_Queue_Timer_Warning_Desc"], L["Tooltip_Sound_Alert_Extra"])

        function f.Sync()
            local db = BetterBlizzFramesDB
            SetWidgetsEnabled({ audio }, db.queueTimer)
            SetWidgetsEnabled({ warning }, db.queueTimer and db.queueTimerAudio)
        end
        audio:HookScript("OnClick", f.Sync)
        f.Sync()

        BBF.QueueTimerWindow = f
    end
    ShowSettingsPopup(f, anchor)
end

function BBF.OpenFormatNumbersWindow(anchor)
    local f = BBF.FormatNumbersWindow
    if not f then
        f = CreateSettingsPopup("BBFFormatNumbersWindow", L["Format_Numbers"], 240, 84)

        local extraDecimal = CreateCheckbox("formatStatusBarTextExtraDecimals", L["Extra_Decimal"], f)
        extraDecimal:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -32)
        CreateTooltipTwo(extraDecimal, L["Extra_Decimal"], L["Tooltip_Extra_Decimal_Desc"])

        local skipBelow10k = CreateCheckbox("formatStatusBarTextSkipBelow10k", L["No_Format_Below_10k"], f)
        skipBelow10k:SetPoint("TOPLEFT", extraDecimal, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
        CreateTooltipTwo(skipBelow10k, L["No_Format_Below_10k"], L["Tooltip_No_Format_Below_10k_Desc"])

        BBF.FormatNumbersWindow = f
    end
    ShowSettingsPopup(f, anchor)
end

function BBF.OpenDurationOnIconWindow(anchor)
    local f = BBF.DurationOnIconWindow
    if not f then
        f = CreateSettingsPopup("BBFDurationOnIconWindow", L["Aura_Duration_On_Icon"], 370, 244)
        f.dropdowns, f.sliders = {}, {}
        local points = { "TOPLEFT", "TOP", "TOPRIGHT", "LEFT", "CENTER", "RIGHT", "BOTTOMLEFT", "BOTTOM", "BOTTOMRIGHT" }

        local function CreateColumn(title, prefix, x)
            local header = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            header:SetPoint("TOP", f, "TOPLEFT", x, -32)
            header:SetText(title)
            header:SetFont(fontLarge, 14)
            header:SetTextColor(1, 1, 1)

            local dropdown = CreateLegacySizedDropdown(f, 125)
            dropdown:SetPoint("TOP", header, "BOTTOM", 0, -4)
            dropdown:SetupMenu(function(_, rootDescription)
                for _, point in ipairs(points) do
                    rootDescription:CreateRadio(L["Timer_Point_" .. point], function()
                        return BetterBlizzFramesDB[prefix .. "Anchor"] == point
                    end, function()
                        BetterBlizzFramesDB[prefix .. "Anchor"] = point
                        BBF.RefreshAllAuraFrames()
                    end)
                end
            end)
            table.insert(f.dropdowns, dropdown)

            local function AddSlider(row, label, key, minValue, maxValue, step)
                local slider = CreateSlider(f, label, minValue, maxValue, step, prefix .. key, "Offset", 145)
                slider:SetPoint("TOP", f, "TOPLEFT", x, -98 - row * 37)
                slider.bbfElement = prefix .. key
                table.insert(f.sliders, slider)
            end
            AddSlider(0, L["Size"], "Size", 0.5, 2, 0.05)
            AddSlider(1, L["X_Offset"], "XPos", -30, 30, 0.5)
            AddSlider(2, L["Y_Offset"], "YPos", -30, 30, 0.5)
        end
        CreateColumn(L["Timer_Text"], "playerAuraOnIconDuration", 98)
        CreateColumn(L["Stack_Text"], "playerAuraOnIconStack", 276)

        local reset = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
        reset:SetSize(80, 22)
        reset:SetPoint("BOTTOM", f, "BOTTOM", 0, 12)
        reset:SetText(L["Reset"])
        reset:SetScript("OnClick", function()
            local db, defaults = BetterBlizzFramesDB, BBF.defaultSettings
            for _, prefix in ipairs({ "playerAuraOnIconDuration", "playerAuraOnIconStack" }) do
                db[prefix .. "Anchor"] = defaults[prefix .. "Anchor"]
            end
            for _, slider in ipairs(f.sliders) do
                db[slider.bbfElement] = defaults[slider.bbfElement]
            end
            f.Sync()
            BBF.RefreshAllAuraFrames()
        end)

        function f.Sync()
            local enabled = BetterBlizzFramesDB.playerAuraDurationOnIcon and true or false
            for _, dropdown in ipairs(f.dropdowns) do
                dropdown:GenerateMenu()
                dropdown:SetEnabled(enabled)
            end
            for _, slider in ipairs(f.sliders) do
                slider:SetValue(BetterBlizzFramesDB[slider.bbfElement])
            end
            SetWidgetsEnabled(f.sliders, enabled)
            reset:SetEnabled(enabled)
        end
        f:HookScript("OnShow", f.Sync)

        BBF.DurationOnIconWindow = f
    end
    ShowSettingsPopup(f, anchor)
end

function BBF.OpenShortDurationWindow(anchor)
    local f = BBF.ShortDurationWindow
    if not f then
        f = CreateSettingsPopup("BBFShortDurationWindow", L["Under_One_Min"], 220, 80)

        local seconds = CreateSlider(f, L["One_Min_Filter_Seconds"], 5, 61, 1, "auraShortDuration", nil, 170)
        seconds:SetPoint("TOPLEFT", f, "TOPLEFT", 25, -52)
        CreateTooltipTwo(seconds, L["One_Min_Filter_Seconds"], L["Tooltip_One_Min_Filter_Seconds"])

        BBF.ShortDurationWindow = f
    end
    ShowSettingsPopup(f, anchor)
end

function BBF.HookShortDurationBox(box)
    box:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            GameTooltip:Hide()
            BBF.OpenShortDurationWindow(self)
        end
    end)
    box.searchPopup = true
    box.searchPopupShared = true
end

function BBF.OpenBigDebuffsWindow(anchor)
    local f = BBF.BigDebuffsWindow
    if not f then
        f = CreateSettingsPopup("BBFBigDebuffsWindow", L["Enable_Big_Debuffs"], 300, 424)

        local interrupts = CreateCheckbox("bigDebuffsInterrupts", L["Big_Debuffs_Interrupts"], f, nil, BBF.UpdateBigDebuffsInterrupts)
        interrupts:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -28)

        local alwaysEnabled = CreateCheckbox("bigDebuffsAlwaysEnabled", L["Always_Enabled"], f, nil, BBF.CreateBigDebuffs)
        alwaysEnabled:SetPoint("TOPLEFT", f, "TOPLEFT", 150, -28)
        CreateTooltipTwo(alwaysEnabled, L["Always_Enabled"], L["Tooltip_Big_Debuffs_Always_Enabled"])

        local milliseconds = CreateCheckbox("bigDebuffsMilliseconds", L["Show_Milliseconds"], f, nil, BBF.UpdateBigDebuffsTimers)
        milliseconds:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -50)
        CreateTooltipTwo(milliseconds, L["Show_Milliseconds"], L["Tooltip_Show_Milliseconds_Desc"])

        local hideTimer = CreateCheckbox("bigDebuffsHideTimer", L["Hide_Timer_Text"], f, nil, BBF.UpdateBigDebuffsTimers)
        hideTimer:SetPoint("TOPLEFT", f, "TOPLEFT", 150, -50)

        local lowColor = CreateColorBox(f, "bigDebuffsLowColor", L["Timer_Low_Color"], BBF.UpdateBigDebuffsTimers)
        local frames = CreateMultiSelectDropdown(L["Big_Debuffs_Frames"], f, {
            { key = "bigDebuffsPlayer", label = L["Player"] },
            { key = "bigDebuffsTarget", label = L["Target"] },
            { key = "bigDebuffsFocus", label = L["Focus"] },
            { key = "bigDebuffsToT", label = L["Target_of_Target"] },
            { key = "bigDebuffsParty", label = L["Big_Debuffs_Default_Party"] },
            { key = "bigDebuffsPet", label = L["Pet"] },
        }, 140, BBF.UpdateBigDebuffsFrames)
        frames:SetScale(0.85)
        frames:SetPoint("TOPLEFT", f, "TOPLEFT", 18 / 0.85, -80 / 0.85)
        CreateTooltipTwo(frames, L["Big_Debuffs_Frames"], L["Tooltip_Big_Debuffs_Frames"])

        lowColor:SetPoint("TOPLEFT", f, "TOPLEFT", 16, -112)

        local mediumColor = CreateColorBox(f, "bigDebuffsBaseColor", L["Timer_Medium_Color"], BBF.UpdateBigDebuffsTimers)
        mediumColor:SetPoint("LEFT", lowColor, "RIGHT", 40, 0)

        local highColor = CreateColorBox(f, "bigDebuffsHighColor", L["Timer_High_Color"], BBF.UpdateBigDebuffsTimers)
        highColor:SetPoint("LEFT", mediumColor, "RIGHT", 40, 0)

        local threshold = CreateSlider(f, L["Timer_Low_Threshold"], 1, 20, 1, "bigDebuffsLowThreshold", "Offset", 125)
        threshold:SetPoint("TOPLEFT", f, "TOPLEFT", 18, -156)
        threshold.integerOnly = true
        CreateTooltip(threshold, L["Tooltip_Timer_Low_Threshold"])

        local highThreshold = CreateSlider(f, L["Timer_Medium_Threshold"], 10, 120, 1, "bigDebuffsHighThreshold", "Offset", 125)
        highThreshold:SetPoint("TOPLEFT", f, "TOPLEFT", 157, -156)
        highThreshold.integerOnly = true
        CreateTooltip(highThreshold, L["Tooltip_Timer_Medium_Threshold"])

        local textSize = CreateSlider(f, L["Cooldown_Text_Size"], 0.5, 2, 0.05, "bigDebuffsTextScale", "Offset", 125)
        textSize:SetPoint("TOPLEFT", f, "TOPLEFT", 18, -192)

        local fontDropdown = CreateFontDropdown("bigDebuffsFont", f, L["Default"], "bigDebuffsFont", BBF.UpdateBigDebuffsTimers,
            { anchorFrame = f, x = 157, y = -160 }, 125, nil, "TOP", L["Default"])
        fontDropdown.LabelText:SetFont(fontSmall, 12)

        local preview = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
        preview:SetSize(110, 22)
        preview:SetPoint("TOPRIGHT", f, "TOPRIGHT", -18, -80)
        local function UpdatePreviewText()
            preview:SetText(BBF.IsBigDebuffsPreviewShown() and L["Stop_Test"] or L["Test"])
        end
        preview:SetScript("OnClick", function()
            if not BBF.ToggleBigDebuffsPreview(not BBF.IsBigDebuffsPreviewShown()) and not BetterBlizzFramesDB.enableBigDebuffs then
                BBF.Print(L["Print_Big_Debuffs_Preview_Off"])
            end
            UpdatePreviewText()
        end)
        UpdatePreviewText()

        local extraBuffs = CreateCheckbox("bigDebuffsExtraBuffs", L["Add_Extra_Buffs"], f, nil, BBF.UpdateBigDebuffsSpellLists)
        extraBuffs:SetPoint("TOPLEFT", f, "TOPLEFT", 150, -28)
        CreateTooltipTwo(extraBuffs, L["Add_Extra_Buffs"], L["Tooltip_Add_Extra_Buffs"])

        local spellTitle = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        spellTitle:SetPoint("TOP", f, "TOP", 0, -220)
        spellTitle:SetText(L["Add_Spell_ID_Or_Name"])

        local spellNote = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        spellNote:SetPoint("TOP", f, "TOP", 0, -236)
        spellNote:SetWidth(270)
        spellNote:SetText(L["Big_Debuffs_Custom_Note"])

        local spellInput = CreateFrame("EditBox", nil, f, "InputBoxTemplate")
        spellInput:SetSize(200, 20)
        spellInput:SetPoint("TOP", f, "TOP", -26, -262)
        spellInput:SetAutoFocus(false)
        CreateTooltip(spellInput, L["Enter_Spell_ID_Or_Name"])

        local addButton = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
        addButton:SetSize(50, 22)
        addButton:SetPoint("LEFT", spellInput, "RIGHT", 6, 0)
        addButton:SetText(L["Add"])

        local listScroll = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
        listScroll:SetSize(250, 100)
        listScroll:SetPoint("TOPLEFT", f, "TOPLEFT", 16, -288)
        local listContent = CreateFrame("Frame", nil, listScroll)
        listContent:SetSize(250, 100)
        listScroll:SetScrollChild(listContent)

        local function SpellString(spellID, ids)
            local icon = C_Spell.GetSpellTexture(spellID)
            local name = C_Spell.GetSpellName(spellID) or ""
            if ids == nil then ids = BetterBlizzFramesDB.bigDebuffsSpellGroups[spellID] end
            return (icon and ("|T" .. icon .. ":16:16:0:0|t ") or "") .. name .. " (" .. BBF.FormatSpellIDs(spellID, ids) .. ")"
        end

        local RefreshSpellList
        local function RemoveSpell(listKey, spellID)
            BBF.Print(string.format(L["Print_Removed_From_List"], SpellString(spellID)))
            BetterBlizzFramesDB[listKey][spellID] = nil
            BetterBlizzFramesDB.bigDebuffsSpellGroups[spellID] = nil
            RefreshSpellList()
            BBF.UpdateBigDebuffsSpellLists()
        end

        local function SetBlacklisted(entry, blacklisted)
            local db = BetterBlizzFramesDB
            local spellID = entry.spellID
            if blacklisted then
                db[entry.listKey][spellID] = nil
                db.bigDebuffsBlacklist[spellID] = entry.listKey
            else
                local origin = db.bigDebuffsBlacklist[spellID]
                db.bigDebuffsBlacklist[spellID] = nil
                if type(origin) == "string" then
                    db[origin][spellID] = true
                end
            end
            RefreshSpellList()
            BBF.UpdateBigDebuffsSpellLists()
        end

        BBF.popupBuilders["BBF_BIG_DEBUFFS_DELETE_CONFIRM"] = function() return {
            text = L["Dialog_Confirm_Delete"],
            buttons = {
                {
                    text = L["Yes"],
                    onClick = function(_, data)
                        RemoveSpell(data.listKey, data.spellID)
                    end,
                },
                { text = L["No"] },
            },
        } end

        local TYPE_ORDER = { bigDebuffsCustomBuffs = 1, bigDebuffsCustomDebuffs = 2 }

        local rows = {}
        function RefreshSpellList()
            local db = BetterBlizzFramesDB
            local entries = {}
            for _, listKey in ipairs({ "bigDebuffsCustomBuffs", "bigDebuffsCustomDebuffs" }) do
                for spellID in pairs(db[listKey]) do
                    entries[#entries + 1] = { listKey = listKey, spellID = spellID, kind = listKey }
                end
            end
            for spellID, origin in pairs(db.bigDebuffsBlacklist) do
                entries[#entries + 1] = { listKey = "bigDebuffsBlacklist", spellID = spellID, kind = origin, blacklisted = true }
            end
            table.sort(entries, function(a, b)
                local oa, ob = TYPE_ORDER[a.kind] or 3, TYPE_ORDER[b.kind] or 3
                if oa ~= ob then return oa < ob end
                return a.spellID < b.spellID
            end)

            for i, entry in ipairs(entries) do
                local row = rows[i]
                if not row then
                    row = CreateFrame("Frame", nil, listContent)
                    row:SetSize(250, 20)
                    row:SetPoint("TOPLEFT", 0, -(i - 1) * 20)
                    row:EnableMouse(true)
                    row:SetScript("OnEnter", function(self)
                        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                        GameTooltip:SetSpellByID(self.spellID)
                        GameTooltip:Show()
                    end)
                    row:SetScript("OnLeave", function()
                        GameTooltip:Hide()
                    end)
                    row.bg = row:CreateTexture(nil, "BACKGROUND")
                    row.bg:SetAllPoints()
                    row.bg:SetColorTexture(0.2, 0.2, 0.2, i % 2 == 0 and 0.1 or 0.3)
                    row.icon = row:CreateTexture(nil, "ARTWORK")
                    row.icon:SetSize(18, 18)
                    row.icon:SetPoint("LEFT", 1, 0)
                    row.del = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
                    row.del:SetSize(18, 18)
                    row.del:SetText("X")
                    row.del:SetPoint("RIGHT")
                    CreateTooltipTwo(row.del, L["Delete"], L["Tooltip_Delete"])
                    row.blacklist = CreateFrame("CheckButton", nil, row, "UICheckButtonTemplate")
                    row.blacklist:SetSize(22, 22)
                    row.blacklist:SetPoint("RIGHT", row.del, "LEFT", -1, 0)
                    CreateTooltipTwo(row.blacklist, L["Blacklist"], L["Tooltip_Big_Debuffs_Blacklist_Entry"], nil, "ANCHOR_TOPRIGHT")
                    row.tag = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                    row.tag:SetPoint("RIGHT", row.blacklist, "LEFT", -2, 0)
                    row.label = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                    row.label:SetPoint("LEFT", row.icon, "RIGHT", 4, 0)
                    row.label:SetPoint("RIGHT", row.tag, "LEFT", -4, 0)
                    row.label:SetJustifyH("LEFT")
                    row.label:SetWordWrap(false)
                    rows[i] = row
                end
                local spellID = entry.spellID
                row.spellID = spellID
                row.icon:SetTexture(C_Spell.GetSpellTexture(spellID))
                row.icon:SetDesaturated(entry.blacklisted or false)
                local group = BetterBlizzFramesDB.bigDebuffsSpellGroups[spellID]
                row.label:SetText((C_Spell.GetSpellName(spellID) or "") .. " (" .. spellID .. (group and (" +" .. (#group - 1)) or "") .. ")")
                if entry.blacklisted then
                    row.label:SetTextColor(0.5, 0.5, 0.5)
                else
                    row.label:SetTextColor(1, 0.82, 0)
                end
                if entry.kind == "bigDebuffsCustomBuffs" then
                    row.tag:SetText(L["Buff"])
                    row.tag:SetTextColor(0.5, 1, 0.5)
                elseif entry.kind == "bigDebuffsCustomDebuffs" then
                    row.tag:SetText(L["Debuff"])
                    row.tag:SetTextColor(1, 0.5, 0.5)
                else
                    row.tag:SetText("")
                end
                row.blacklist:SetChecked(entry.blacklisted or false)
                row.blacklist:SetScript("OnClick", function(self)
                    SetBlacklisted(entry, self:GetChecked())
                end)
                row.del:SetScript("OnClick", function()
                    if IsShiftKeyDown() then
                        RemoveSpell(entry.listKey, spellID)
                    else
                        BBF.ShowPopup("BBF_BIG_DEBUFFS_DELETE_CONFIRM", entry)
                    end
                end)
                row:Show()
            end
            for i = #entries + 1, #rows do
                rows[i]:Hide()
            end
            listContent:SetHeight(math.max(#entries * 20, 1))
        end

        local pendingID, pendingIDs
        local function AddSpell(listKey)
            local db = BetterBlizzFramesDB
            local spellID = pendingID
            db.bigDebuffsBlacklist[spellID] = nil
            db[listKey][spellID] = true
            db.bigDebuffsSpellGroups[spellID] = pendingIDs
            BBF.Print(string.format(L["Print_Added_To_List"], SpellString(spellID)))
            RefreshSpellList()
            BBF.UpdateBigDebuffsSpellLists()
        end

        BBF.popupBuilders["BBF_BIG_DEBUFFS_ADD_SPELL"] = function(text) return {
            text = text,
            width = 380,
            buttons = {
                { text = L["Buff"], onClick = function() AddSpell("bigDebuffsCustomBuffs") end },
                { text = L["Debuff"], onClick = function() AddSpell("bigDebuffsCustomDebuffs") end },
            },
        } end

        local function ChooseSpellList(spellID, ids)
            pendingID, pendingIDs = spellID, ids
            local harmful, helpful = C_Spell.IsSpellHarmful(spellID), C_Spell.IsSpellHelpful(spellID)
            if harmful ~= helpful then
                AddSpell(harmful and "bigDebuffsCustomDebuffs" or "bigDebuffsCustomBuffs")
                return
            end
            BBF.ShowPopup("BBF_BIG_DEBUFFS_ADD_SPELL", L["Dialog_Big_Debuffs_Add_Spell"] .. "\n\n" .. SpellString(spellID, ids or false))
        end

        local function SubmitSpell()
            local text = strtrim(spellInput:GetText())
            spellInput:SetText("")
            if text == "" then
                spellInput:ClearFocus()
                return
            end
            local spellID = tonumber(text)
            if not spellID then
                spellInput:ClearFocus()
                BBF.FindSpellIDsByName(text, function(found)
                    if found then
                        ChooseSpellList(found[1], found[2] and found or nil)
                    else
                        BBF.Print(string.format(L["Print_No_Spell_Found_Name"], text))
                    end
                end)
                return
            end
            if not C_Spell.DoesSpellExist(spellID) then
                spellInput:SetFocus()
                BBF.Print(string.format(L["Print_Invalid_Spell_ID"], text))
                return
            end
            spellInput:ClearFocus()
            ChooseSpellList(spellID)
        end

        spellInput:SetScript("OnEnterPressed", SubmitSpell)
        addButton:SetScript("OnClick", SubmitSpell)
        spellInput:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

        RefreshSpellList()

        local defaultButton = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
        defaultButton:SetSize(80, 22)
        defaultButton:SetPoint("BOTTOM", f, "BOTTOM", 0, 14)
        defaultButton:SetText(L["Default"])
        CreateTooltipTwo(defaultButton, L["Default"], L["Tooltip_Big_Debuffs_Default"])
        defaultButton:SetScript("OnClick", function()
            local db, defaults = BetterBlizzFramesDB, BBF.defaultSettings
            db.bigDebuffsMilliseconds = defaults.bigDebuffsMilliseconds
            db.bigDebuffsHideTimer = defaults.bigDebuffsHideTimer
            for _, key in ipairs({ "bigDebuffsPlayer", "bigDebuffsTarget", "bigDebuffsFocus", "bigDebuffsParty", "bigDebuffsPet", "bigDebuffsToT" }) do
                db[key] = defaults[key]
            end
            db.bigDebuffsInterrupts = defaults.bigDebuffsInterrupts
            db.bigDebuffsExtraBuffs = defaults.bigDebuffsExtraBuffs
            db.bigDebuffsBaseColor = {unpack(defaults.bigDebuffsBaseColor)}
            db.bigDebuffsLowColor = {unpack(defaults.bigDebuffsLowColor)}
            db.bigDebuffsHighColor = {unpack(defaults.bigDebuffsHighColor)}
            milliseconds:SetChecked(db.bigDebuffsMilliseconds and true or false)
            hideTimer:SetChecked(db.bigDebuffsHideTimer and true or false)
            interrupts:SetChecked(db.bigDebuffsInterrupts and true or false)
            extraBuffs:SetChecked(db.bigDebuffsExtraBuffs and true or false)
            mediumColor.colorTexture:SetColorTexture(unpack(db.bigDebuffsBaseColor))
            lowColor.colorTexture:SetColorTexture(unpack(db.bigDebuffsLowColor))
            highColor.colorTexture:SetColorTexture(unpack(db.bigDebuffsHighColor))
            threshold:SetValue(defaults.bigDebuffsLowThreshold)
            highThreshold:SetValue(defaults.bigDebuffsHighThreshold)
            textSize:SetValue(defaults.bigDebuffsTextScale)
            db.bigDebuffsLowThreshold = defaults.bigDebuffsLowThreshold
            db.bigDebuffsHighThreshold = defaults.bigDebuffsHighThreshold
            db.bigDebuffsTextScale = defaults.bigDebuffsTextScale
            db.bigDebuffsFont = nil
            fontDropdown:SetDefaultText(L["Default"])
            BBF.UpdateBigDebuffsTimers()
            BBF.UpdateBigDebuffsSpellLists()
            BBF.UpdateBigDebuffsInterrupts()
            BBF.UpdateBigDebuffsFrames()
        end)

        f:HookScript("OnHide", function()
            BBF.ToggleBigDebuffsPreview(false)
            UpdatePreviewText()
        end)

        BBF.BigDebuffsWindow = f
    end
    ShowSettingsPopup(f, anchor)
end

function BBF.CreateLossOfControlWindow()
    local f = CreateSettingsPopup("BBFLossOfControlWindow", L["Loss_Of_Control_Tweaks"], 560, 0)
    local db = BetterBlizzFramesDB

    local textPosition, secondaryPosition, secondIconScale, reverseSwipe, secondIconInterrupts

    local function Refresh()
        if textPosition then
            textPosition:SetEnabled(not db.lossOfControlIconOnly)
        end
        if secondIconScale then
            secondIconScale:SetShown(db.lossOfControlShowSecondIcon ~= false)
        end
        if secondIconInterrupts then
            if db.lossOfControlShowSecondIcon ~= false then
                EnableElement(secondIconInterrupts)
            else
                DisableElement(secondIconInterrupts)
            end
        end
        if reverseSwipe then
            if db.showCooldownOnLoC ~= false then
                EnableElement(reverseSwipe)
            else
                DisableElement(reverseSwipe)
            end
        end
        BBF.RefreshLossOfControl()
        BBF.ToggleLossOfControlTestMode()
    end

    local y = -30
    local colX = 0
    local RIGHT_COLUMN = 290
    local DROPDOWN_SCALE = 0.85
    local DROPDOWN_WIDTH = 120
    local SLIDER_WIDTH = 150
    local LEFT_SLIDER_X = 60
    local RIGHT_SLIDER_X = RIGHT_COLUMN + 60
    local boxes, sliders, colorBoxes = {}, {}, {}

    local function PlaceDropdown(dropdown, x)
        dropdown:ClearAllPoints()
        dropdown:SetScale(DROPDOWN_SCALE)
        dropdown:SetPoint("TOPLEFT", f, "TOPLEFT", x / DROPDOWN_SCALE, (y - 20) / DROPDOWN_SCALE)
        dropdown.LabelText:SetFont(fontSmall, 12)
    end

    local function Header(text)
        local header = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        header:SetPoint("TOPLEFT", f, "TOPLEFT", colX + 16, y)
        header:SetText(text)
        header:SetFont(fontLarge, 14)
        header:SetTextColor(1, 1, 1)
        y = y - 18
    end

    local function Checkboxes(rows)
        for _, row in ipairs(rows) do
            local box = CreateCheckbox(row[1], row[2], f, nil, Refresh)
            box:SetPoint("TOPLEFT", f, "TOPLEFT", colX + 12, y)
            CreateTooltipTwo(box, row[2], row[3])
            boxes[row[1]] = box
            y = y - 23 + pixelsBetweenBoxes
        end
    end

    local function Slider(title, minValue, maxValue, step, setting, tooltip, x, width)
        local widget = CreateSlider(f, title, minValue, maxValue, step, setting, "Offset", width or 200)
        if x then
            widget:SetPoint("TOPLEFT", f, "TOPLEFT", x, y - 14)
        else
            widget:SetPoint("TOP", f, "TOP", 0, y - 14)
        end
        if tooltip then
            CreateTooltip(widget, tooltip)
        end
        sliders[setting] = widget
        return widget
    end

    local function Choice(x, title, setting, default, options)
        local dropdown = CreateFrame("DropdownButton", nil, f, "WowStyle1DropdownTemplate")
        dropdown:SetWidth(DROPDOWN_WIDTH)
        dropdown.Background:SetVertexColor(0.9, 0.9, 0.9)
        dropdown.Arrow:SetVertexColor(0.9, 0.9, 0.9)
        local label = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        label:SetPoint("BOTTOM", dropdown, "TOP", 0, 3)
        label:SetText(title)
        dropdown.LabelText = label
        PlaceDropdown(dropdown, x)
        dropdown:SetupMenu(function(_, rootDescription)
            for _, option in ipairs(options) do
                rootDescription:CreateRadio(option[2], function()
                    return (db[setting] or default) == option[1]
                end, function()
                    db[setting] = option[1]
                    Refresh()
                end)
            end
        end)
        return dropdown
    end

    local top = y
    Header(L["Display"])
    Checkboxes({
        { "lossOfControlIconOnly", L["Show_Icon_Only"], L["Tooltip_LoC_Icon_Only"] },
        { "hideLossOfControlFrameBg", L["Hide_CC_Background"], L["Tooltip_Hide_CC_Background"] },
        { "hideLossOfControlFrameLines", L["Hide_CC_Red_Lines"], L["Tooltip_Hide_CC_Red_Lines"] },
        { "lossOfControlInterruptsOnly", L["Interrupts_Only"], L["Tooltip_LoC_Interrupts_Only"] },
        { "lossOfControlShowSecondIcon", L["Show_Second_Icon"], L["Tooltip_LoC_Show_Second_Icon"] },
        { "lossOfControlShowSchool", L["Show_Interrupted_School"], L["Tooltip_LoC_Show_School"] },
        { "showCooldownOnLoC", L["Show_Cooldown_On_Icon"], L["Tooltip_LoC_Cooldown"] },
        { "lossOfControlRemoveRedTint", L["Remove_Red_Tint"], L["Tooltip_LoC_Remove_Red_Tint"] },
        { "lossOfControlHideEdge", L["Hide_Cooldown_Edge"], L["Tooltip_LoC_Hide_Cooldown_Edge"] },
    })
    reverseSwipe = CreateCheckbox("lossOfControlReverseSwipe", L["Reverse_Swipe"], f, nil, Refresh)
    reverseSwipe:SetPoint("LEFT", boxes.showCooldownOnLoC.Text, "RIGHT", 8, 0)
    reverseSwipe.searchParentKey = "showCooldownOnLoC"
    reverseSwipe:SetMotionScriptsWhileDisabled(true)
    CreateTooltipTwo(reverseSwipe, L["Reverse_Swipe"], L["Tooltip_LoC_Reverse_Swipe"])
    if db.showCooldownOnLoC == false then
        DisableElement(reverseSwipe)
    end
    boxes.lossOfControlReverseSwipe = reverseSwipe

    secondIconInterrupts = CreateCheckbox("lossOfControlSecondIconInterruptsOnly", L["Only_For_Interrupts"], f, nil, Refresh)
    secondIconInterrupts:SetPoint("LEFT", boxes.lossOfControlShowSecondIcon.Text, "RIGHT", 8, 0)
    secondIconInterrupts.searchParentKey = "lossOfControlShowSecondIcon"
    secondIconInterrupts:SetMotionScriptsWhileDisabled(true)
    CreateTooltipTwo(secondIconInterrupts, L["Only_For_Interrupts"], L["Tooltip_LoC_Second_Icon_Interrupts"])
    if db.lossOfControlShowSecondIcon == false then
        DisableElement(secondIconInterrupts)
    end
    boxes.lossOfControlSecondIconInterruptsOnly = secondIconInterrupts

    y = y - 2
    textPosition = Choice(26, L["Text_Position"], "lossOfControlTextPosition", "RIGHT", {
        { "LEFT", L["Left"] },
        { "RIGHT", L["Right"] },
        { "OVER", L["Top"] },
        { "UNDER", L["Bottom"] },
    })
    textPosition:SetEnabled(not db.lossOfControlIconOnly)
    secondaryPosition = Choice(142, L["Second_Icon_Position"], "lossOfControlSecondaryPosition", "LEFT", {
        { "LEFT", L["Left"] },
        { "RIGHT", L["Right"] },
        { "UP", L["Top"] },
        { "DOWN", L["Bottom"] },
    })
    y = y - 42
    secondIconScale = Slider(L["Second_Icon_Scale"], 0.3, 1.5, 0.01, "lossOfControlSecondIconScale", nil, LEFT_SLIDER_X, SLIDER_WIDTH)
    secondIconScale:SetShown(db.lossOfControlShowSecondIcon ~= false)
    y = y - 32
    db.lossOfControlEditModeScale = db.lossOfControlEditModeScale or BBF.LoC.GetScale()
    Slider(L["CC_Scale"], 0.5, 2, 0.01, "lossOfControlEditModeScale", nil, LEFT_SLIDER_X, SLIDER_WIDTH)
    y = y - 32
    Slider(L["Text_Scale"], 0.5, 3, 0.05, "lossOfControlTextScale", nil, LEFT_SLIDER_X, SLIDER_WIDTH)
    y = y - 32
    function BBF.LoCPositionChanged()
        if db.lossOfControlEditModeScale then
            sliders.lossOfControlEditModeScale:SetValue(db.lossOfControlEditModeScale)
        end
    end
    local leftY = y

    y = top
    colX = RIGHT_COLUMN
    Header(L["Timer_Text"])
    Checkboxes({
        { "lossOfControlCountdown", L["Show_Countdown_Numbers"], L["Tooltip_LoC_Countdown"] },
        { "lossOfControlTimerMilliseconds", L["Show_Milliseconds"], L["Tooltip_Show_Milliseconds_Desc"] },
        { "lossOfControlHideTimer", L["Hide_Timer_Text"], L["Tooltip_LoC_Hide_Timer"] },
        { "lossOfControlHideName", L["Hide_CC_Text"], L["Tooltip_LoC_Hide_CC_Text"] },
    })
    y = y - 2

    local textFont = CreateFontDropdown("lossOfControlFont", f, L["Default"], "lossOfControlFont", Refresh,
        { anchorFrame = f, x = 0, y = 0 }, DROPDOWN_WIDTH, nil, "TOP", L["Default"])
    textFont.LabelText:SetText(L["Text_Font"])
    PlaceDropdown(textFont, RIGHT_COLUMN + 26)
    local numberFont = CreateFontDropdown("lossOfControlNumberFont", f, L["Default"], "lossOfControlNumberFont", Refresh,
        { anchorFrame = f, x = 0, y = 0 }, DROPDOWN_WIDTH, nil, "TOP", L["Default"])
    numberFont.LabelText:SetText(L["CD_Timer_Text_Font"])
    PlaceDropdown(numberFont, RIGHT_COLUMN + 142)
    y = y - 42

    local colors = {
        { "lossOfControlTimerLowColor", L["Timer_Low_Color"], { L["Timer_Low_Threshold"], 0.5, 20, 0.1, "lossOfControlTimerLowThreshold", L["Tooltip_Timer_Low_Threshold"] } },
        { "lossOfControlTimerBaseColor", L["Timer_Medium_Color"], { L["Timer_Medium_Threshold"], 1, 60, 0.1, "lossOfControlTimerHighThreshold", L["Tooltip_Timer_Medium_Threshold"] } },
        { "lossOfControlTimerHighColor", L["Timer_High_Color"] },
    }
    for _, color in ipairs(colors) do
        local box = CreateColorBox(f, color[1], color[2], BBF.RefreshLossOfControl)
        colorBoxes[color[1]] = box
        local threshold = color[3]
        if threshold then
            box:SetPoint("TOPLEFT", f, "TOPLEFT", RIGHT_COLUMN + 16, y - 13)
            local slider = Slider(threshold[1], threshold[2], threshold[3], threshold[4], threshold[5], threshold[6], nil, 110)
            slider:ClearAllPoints()
            slider:SetPoint("LEFT", box, "LEFT", 124, 0)
            y = y - 32
        else
            box:SetPoint("TOPLEFT", f, "TOPLEFT", RIGHT_COLUMN + 16, y - 2)
            y = y - 26
        end
    end

    y = y - 4
    Slider(L["Cooldown_Text_Size"], 0.5, 3, 0.05, "lossOfControlTimerScale", nil, RIGHT_SLIDER_X, SLIDER_WIDTH)
    y = y - 32
    Slider(L["CD_Timer_Text_Size"], 0.5, 3, 0.05, "lossOfControlCountdownScale", nil, RIGHT_SLIDER_X, SLIDER_WIDTH)
    y = y - 32
    y = math.min(leftY, y) + 4
    colX = 0

    local resetKeys = {
        "lossOfControlIconOnly", "hideLossOfControlFrameBg", "hideLossOfControlFrameLines", "lossOfControlInterruptsOnly",
        "lossOfControlShowSecondIcon", "lossOfControlSecondIconInterruptsOnly", "lossOfControlShowSchool", "showCooldownOnLoC", "lossOfControlReverseSwipe", "lossOfControlRemoveRedTint", "lossOfControlHideEdge",
        "lossOfControlCountdown", "lossOfControlTimerMilliseconds", "lossOfControlHideTimer", "lossOfControlHideName",
        "lossOfControlFont", "lossOfControlNumberFont",
        "lossOfControlTimerLowColor", "lossOfControlTimerBaseColor", "lossOfControlTimerHighColor",
        "lossOfControlTimerLowThreshold", "lossOfControlTimerHighThreshold",
        "lossOfControlTextScale", "lossOfControlTimerScale", "lossOfControlCountdownScale",
        "lossOfControlTextPosition", "lossOfControlSecondaryPosition", "lossOfControlSecondIconScale",
        "lossOfControlScale", "lossOfControlXPos", "lossOfControlYPos", "lossOfControlEditModeScale",
    }
    local resetButton = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    resetButton:SetSize(80, 22)
    resetButton:SetPoint("BOTTOM", f, "BOTTOM", 0, 12)
    resetButton:SetText(L["Reset"])

    local testButton = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    testButton:SetSize(80, 22)
    testButton:SetScale(1.6)
    testButton:SetPoint("BOTTOM", resetButton, "TOP", 0, 3)
    testButton:SetText(L["Test"])
    testButton:SetScript("OnClick", BBF.ToggleLossOfControlTestMode)
    local function ResetSettings()
        local defaults = BBF.defaultSettings
        for _, key in ipairs(resetKeys) do
            local value = defaults[key]
            db[key] = type(value) == "table" and { unpack(value) } or value
        end
        for key, box in pairs(boxes) do
            box:SetChecked(db[key] and true or false)
        end
        sliders.lossOfControlEditModeScale:SetValue(BBF.LoC.GetScale())
        for key, widget in pairs(sliders) do
            if db[key] ~= nil then
                widget:SetValue(db[key])
            end
        end
        for key, box in pairs(colorBoxes) do
            box.colorTexture:SetColorTexture(unpack(db[key]))
        end
        textFont:SetDefaultText(L["Default"])
        numberFont:SetDefaultText(L["Default"])
        textPosition:GenerateMenu()
        secondaryPosition:GenerateMenu()
        Refresh()
    end
    BBF.popupBuilders["BBF_CONFIRM_RESET_LOSS_OF_CONTROL"] = function()
        return {
            text = L["Popup_Confirm_Reset_Loss_Of_Control"],
            buttons = {
                { text = L["Yes"], onClick = ResetSettings },
                { text = L["No"] },
            },
        }
    end
    resetButton:SetScript("OnClick", function()
        BBF.ShowPopup("BBF_CONFIRM_RESET_LOSS_OF_CONTROL")
    end)

    f:SetHeight(-y + 84)
    local function StopTestWhenClosed()
        if BBF.LoC.Supported() and not BBF.LoCSettingsOpen() then
            BBF.LoC.StopTest()
        end
    end
    f:HookScript("OnHide", StopTestWhenClosed)
    BetterBlizzFrames:HookScript("OnHide", StopTestWhenClosed)
    BBF.LossOfControlWindow = f
    return f
end

local function SetupLossOfControlToggle(box, window)
    if BBF.BBCCHandlesLoC() then
        box:SetMotionScriptsWhileDisabled(true)
        DisableElement(box)
        box:HookScript("OnShow", DisableElement)
        CreateTooltipTwo(box, L["Loss_Of_Control_Tweaks"], L["Tooltip_LoC_BBCC"])
        return
    end
    CreateTooltipTwo(box, L["Loss_Of_Control_Tweaks"], L["Tooltip_Loss_Of_Control_Tweaks_Desc"] .. "\n\n|cff32f795" .. L["Right_Click_More_Settings"] .. "|r")
    box:HookScript("OnClick", BBF.ToggleLossOfControlTestMode)
    box:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            ShowSettingsPopup(window, self)
        end
    end)
    popupOwners[window] = box
end

local function guiGeneralTab()
    ----------------------
    -- Main panel:
    ----------------------
    local mainGuiAnchor = BetterBlizzFrames:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    mainGuiAnchor:SetPoint("TOPLEFT", 15, -15)
    mainGuiAnchor:SetText(" ")

    BetterBlizzFrames.searchName = L["Search_Name_General"]

    local profilesFrame = guiProfiles()

    local bgImg = BetterBlizzFrames:CreateTexture(nil, "BACKGROUND")
    bgImg:SetColorTexture(0, 0, 0, 0.4)
    bgImg:SetPoint("CENTER", BetterBlizzFrames, "CENTER", -8, 4)
    bgImg:SetSize(680, 610)



    local newSearch = BetterBlizzFrames:CreateTexture(nil, "BACKGROUND")
    newSearch:SetAtlas("NewCharacter-Horde", true)
    newSearch:SetPoint("BOTTOM", BetterBlizzFrames, "TOP", -70, 2)
    CreateTooltipTwo(newSearch, L["Search"] .. " |A:shop-games-magnifyingglass:17:17|a", L["Tooltip_Search_Desc"])

    local newSearchPoint = BetterBlizzFrames:CreateTexture(nil, "BACKGROUND")
    newSearchPoint:SetAtlas("auctionhouse-icon-buyallarrow", true)
    newSearchPoint:SetPoint("LEFT", newSearch, "RIGHT", -25, 0)
    newSearchPoint:SetRotation(math.pi / 2)

    CreateSearchFrame()
    -- local addonNameText = BetterBlizzFrames:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    -- addonNameText:SetPoint("TOPLEFT", mainGuiAnchor, "TOPLEFT", -20, 47)
    -- addonNameText:SetText("BetterBlizzFrames"])
    -- local addonNameIcon = BetterBlizzFrames:CreateTexture(nil, "ARTWORK")
    -- addonNameIcon:SetAtlas("gmchat-icon-blizz")
    -- addonNameIcon:SetSize(22, 22)
    -- addonNameIcon:SetPoint("LEFT", addonNameText, "RIGHT", -2, -1)
    -- local verNumber = BetterBlizzFrames:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    -- verNumber:SetPoint("LEFT", addonNameText, "RIGHT", 25, 0)
    -- verNumber:SetText(BBF.VersionNumber)
    CreateTitle(BetterBlizzFrames)

    ----------------------
    -- General:
    ----------------------
    -- "General:" text
    local settingsText = BetterBlizzFrames:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    settingsText:SetPoint("TOPLEFT", mainGuiAnchor, "BOTTOMLEFT", 0, 30)
    settingsText:SetText(L["General_Settings"])
    settingsText:SetFont(fontLarge, 16)
    settingsText:SetTextColor(1,1,1)
    local generalSettingsIcon = BetterBlizzFrames:CreateTexture(nil, "ARTWORK")
    generalSettingsIcon:SetAtlas("optionsicon-brown")
    generalSettingsIcon:SetSize(22, 22)
    generalSettingsIcon:SetPoint("RIGHT", settingsText, "LEFT", -3, -1)


    if BetterBlizzFrames.titleText then
        BetterBlizzFrames.titleText:Hide()
        BetterBlizzFrames.loadGUI:Hide()
    end



    local hideArenaFrames = CreateCheckbox("hideArenaFrames", L["Hide_Arena_Frames"], BetterBlizzFrames, nil, BBF.HideArenaFrames)
    hideArenaFrames:SetPoint("TOPLEFT", settingsText, "BOTTOMLEFT", -24, pixelsOnFirstBox)
    hideArenaFrames:HookScript("OnClick", function(self)
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)
    CreateTooltip(hideArenaFrames, L["Tooltip_Hide_Arena_Frames"])

    local hideBossFrames = CreateCheckbox("hideBossFrames", L["Hide_Boss_Frames"], BetterBlizzFrames, nil, BBF.HideBossFramesCaller)
    hideBossFrames:SetPoint("TOPLEFT", hideArenaFrames, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hideBossFrames, L["Tooltip_Hide_Boss_Frames"])

    local hideBossFramesParty = CreateCheckbox("hideBossFramesParty", L["Party"], BetterBlizzFrames, nil, BBF.HideBossFramesCaller)
    hideBossFramesParty:SetPoint("LEFT", hideBossFrames.text, "RIGHT", 0, 0)
    hideBossFramesParty.searchParentKey = "hideBossFrames"
    CreateTooltip(hideBossFramesParty, L["Tooltip_Hide_Boss_Frames_Party"], "ANCHOR_LEFT")

    local hideBossFramesRaid = CreateCheckbox("hideBossFramesRaid", L["Raid"], BetterBlizzFrames, nil, BBF.HideBossFramesCaller)
    hideBossFramesRaid:SetPoint("LEFT", hideBossFramesParty.text, "RIGHT", 0, 0)
    hideBossFramesRaid.searchParentKey = "hideBossFrames"
    CreateTooltip(hideBossFramesRaid, L["Tooltip_Hide_Boss_Frames_Raid"], "ANCHOR_LEFT")

    hideBossFrames:HookScript("OnClick", function(self)
        if self:GetChecked() then
            BetterBlizzFramesDB.hideBossFramesParty = true
            BetterBlizzFramesDB.hideBossFramesRaid = true
            hideBossFramesParty:SetAlpha(1)
            hideBossFramesParty:Enable()
            hideBossFramesParty:SetChecked(true)
            hideBossFramesRaid:SetAlpha(1)
            hideBossFramesRaid:Enable()
            hideBossFramesRaid:SetChecked(true)
        else
            BetterBlizzFramesDB.hideBossFramesParty = false
            BetterBlizzFramesDB.hideBossFramesRaid = false
            hideBossFramesParty:SetAlpha(0)
            hideBossFramesParty:Disable()
            hideBossFramesParty:SetChecked(false)
            hideBossFramesRaid:SetAlpha(0)
            hideBossFramesRaid:Disable()
            hideBossFramesRaid:SetChecked(false)
        end
        BBF.HideBossFramesCaller()
    end)

    if not BetterBlizzFramesDB.hideBossFrames then
        hideBossFramesParty:SetAlpha(0)
        hideBossFramesParty:Disable()
        hideBossFramesRaid:SetAlpha(0)
        hideBossFramesRaid:Disable()
    end

    local playerFrameOCD = CreateCheckbox("playerFrameOCD", L["OCD_Tweaks"], BetterBlizzFrames, nil, BBF.FixStupidBlizzPTRShit)
    playerFrameOCD:SetPoint("TOPLEFT", hideBossFrames, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(playerFrameOCD, L["Tooltip_OCD_Tweaks_Retail"])

    -- local playerFrameOCDTextureBypass = CreateCheckbox("playerFrameOCDTextureBypass", L["OCD_Skip_Bars"], BetterBlizzFrames, nil, BBF.HideFrames)
    -- playerFrameOCDTextureBypass:SetPoint("LEFT", playerFrameOCD.text, "RIGHT", 0, 0)
    -- CreateTooltip(playerFrameOCDTextureBypass, L["Tooltip_OCD_Skip_Bars"])

    playerFrameOCD:HookScript("OnClick", function(self)
        BBF.AllNameChanges()
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    -- if not BetterBlizzFramesDB.playerFrameOCD then
    --     playerFrameOCDTextureBypass:Disable()
    --     playerFrameOCDTextureBypass:SetAlpha(0)
    -- end

    local lossOfControlTweaks = CreateCheckbox("enableLoCFrame", L["Loss_Of_Control_Tweaks"], BetterBlizzFrames, nil, BBF.RefreshLossOfControl)
    lossOfControlTweaks:SetPoint("TOPLEFT", playerFrameOCD, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    SetupLossOfControlToggle(lossOfControlTweaks, BBF.CreateLossOfControlWindow())

    local darkModeUi = CreateCheckbox("darkModeUi", L["Dark_Mode"], BetterBlizzFrames)
    darkModeUi:SetPoint("TOPLEFT", lossOfControlTweaks, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    darkModeUi:HookScript("OnClick", function()
        BBF.DarkmodeFrames(true)
        BBF.UpdateBronzeTint()
    end)
    CreateTooltip(darkModeUi, L["Tooltip_Dark_Mode"])

    local darkModeSliderPending
    local darkModeOptions = CreateMultiSelectDropdown(L["Dark_Mode_Options"], BetterBlizzFrames, {
        { key = "darkModeUnitFrames", label = L["Dark_Mode_UnitFrames"], tooltip = L["Tooltip_Dark_Mode_UnitFrames_Desc"], onChange = function(value)
            BBF.DarkmodeFrames(true)
            BBF.UpdateBronzeTint()
        end },
        { key = "darkModeActionBars", label = L["ActionBars"], tooltip = L["Dark_Borders_ActionBars"], onChange = function(value)
            BBF.DarkmodeFrames(true)
        end },
        { key = "darkModeCastbars", label = L["Castbars"], tooltip = L["Dark_Borders_Castbars"], onChange = function(value)
            BBF.DarkmodeFrames(true)
            BBF.UpdateBronzeTint()
        end },
        { key = "darkModeUiAura", label = L["Auras"], tooltipTitle = L["Tooltip_Dark_Mode_Auras"], tooltip = L["Tooltip_Dark_Mode_Auras_Desc"] .. "\n\n|cff808080" .. L["Tooltip_Dark_Mode_Auras_Note"] .. "|r", onChange = function(value)
            BBF.DarkmodeFrames(true)
            BBF.RefreshAllAuraFrames()
        end, tooltipExtra = function()
            local check = BetterBlizzFramesDB.removeDebuffColorBorder and " |A:ParagonReputation_Checkmark:15:15|a" or ""
            return "\n|cff32f795" .. L["Tooltip_Remove_Debuff_Color_Border_Toggle"] .. "|r" .. check
        end, onRightClick = function()
            BetterBlizzFramesDB.removeDebuffColorBorder = not BetterBlizzFramesDB.removeDebuffColorBorder or nil
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end },
        { key = "darkModeMinimap", label = L["Minimap"], tooltip = L["Dark_Mode_Minimap"], onChange = function(value)
            BBF.DarkmodeFrames(true)
        end },
        { key = "darkModeGameTooltip", label = L["Tooltip"], tooltipTitle = L["Dark_Mode_Tooltip"], tooltip = L["Tooltip_Dark_Mode_GameTooltip_Desc"], onChange = function(value)
            BBF.DarkmodeFrames(true)
        end },
        { key = "darkModeEliteTexture", label = L["Elite_Texture"], tooltipTitle = L["Dark_Mode_Elite_Texture"], tooltip = L["Tooltip_Dark_Mode_Elite_Texture_Desc"] .. "\n\n|cff32f795" .. L["Right_Click_More_Settings"] .. "|r", onChange = function(value)
            BBF.DarkmodeFrames(true)
        end, onRightClick = function()
            BBF.OpenDarkModeEliteWindow()
        end, searchPopup = true },
        { key = "darkModeObjectiveFrame", label = L["Objectives"], tooltipTitle = L["Dark_Mode_Objectives"], tooltip = L["Tooltip_Dark_Mode_Objectives_Desc"], onChange = function(value)
            BBF.DarkmodeFrames(true)
        end },
        { key = "darkModeNameplateBorder", label = L["Nameplate_Border"], tooltip = L["Dark_Mode_Nameplate_Border"], onChange = function(value)
            BBF.DarkmodeFrames(true)
        end },
    }, 170, nil, function(rootDescription)
        CreateMenuSlider(rootDescription, L["Dark_Mode_Darkness"], "darkModeColor", 0, 1, 0.01, function()
            if darkModeSliderPending then return end
            darkModeSliderPending = true
            C_Timer.After(0.1, function()
                darkModeSliderPending = nil
                if not BBF.checkCombatAndWarn() then
                    BBF.DarkmodeFrames()
                end
            end)
        end, L["Dark_Mode_Value"], L["Tooltip_Dark_Mode_Value_Desc"])
        MenuDivider(rootDescription)
    end)
    darkModeOptions.searchParentKey = "darkModeUi"
    darkModeOptions.searchExtraTerms = { L["Darkness"], L["Dark_Mode"] }
    darkModeOptions:SetPoint("LEFT", darkModeUi.text, "RIGHT", 5, 0)
    darkModeOptions:SetScale(0.7)
    CreateTooltipTwo(darkModeOptions, L["Dark_Mode_Options"], L["Tooltip_Dark_Mode_Options_Desc"])

    local function UpdateDarkModeOptionsState()
        local enabled = darkModeUi:GetChecked() and true or false
        darkModeOptions:SetEnabled(enabled)
        darkModeOptions:SetAlpha(enabled and 1 or 0.5)
    end
    darkModeUi:HookScript("OnClick", UpdateDarkModeOptionsState)

    BBF.CreateNameLayoutCheckboxes(BetterBlizzFrames, darkModeUi)
    UpdateDarkModeOptionsState()

    function BBF.OpenDarkModeEliteWindow()
        if not BBF.DarkModeEliteWindow then
            local f = CreateFrame("Frame", "BBFDarkModeEliteWindow", UIParent, "DefaultPanelFlatTemplate")
            f:SetSize(210, 140)
            f:SetPoint("TOP", darkModeOptions, "BOTTOM", 0, -20)
            f:SetFrameStrata("FULLSCREEN_DIALOG")
            BBF.TrackPopup(f)
            f:SetFrameLevel(550)
            f:SetIgnoreParentAlpha(true)
            f:SetTitle(L["Dark_Mode_Elite_Texture"])
            f:EnableMouse(true)
            f:SetMovable(true)
            f:SetClampedToScreen(true)
            f:RegisterForDrag("LeftButton")
            f:SetScript("OnDragStart", function(self) self:StartMoving() end)
            f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)

            f.closeButton = CreateFrame("Button", nil, f, "UIPanelCloseButton")
            f.closeButton:SetFrameLevel((f.TitleContainer or f):GetFrameLevel() + 10)
            f.closeButton:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, 0)
            f.closeButton:SetScript("OnClick", function()
                f:Hide()
            end)

            f.bg = f:CreateTexture(nil, "BACKGROUND")
            f.bg:SetPoint("TOPLEFT", f, "TOPLEFT", 7, -3)
            f.bg:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -3, 3)
            f.bg:SetColorTexture(0.08, 0.08, 0.08, 1)

            local desaturate = CreateCheckbox("darkModeEliteTextureDesaturated", L["Desaturate"], f)
            desaturate:SetPoint("TOPLEFT", f, "TOPLEFT", 14, -28)
            desaturate:HookScript("OnClick", function()
                BBF.DarkmodeFrames(true)
            end)

            local brightness = CreateSlider(f, L["Elite_Texture_Brightness_Tweak"], -1, 1, 0.01, "darkModeColorElite", nil, 170)
            brightness:SetPoint("TOP", f, "TOP", 2, -75)
            CreateTooltipTwo(brightness, L["Elite_Texture_Brightness_Tweak"], L["Tooltip_Elite_Texture_Brightness_Tweak"])

            local defaultButton = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
            defaultButton:SetSize(80, 22)
            defaultButton:SetText(L["Default"])
            defaultButton:SetPoint("BOTTOM", f, "BOTTOM", 0, 10)
            defaultButton:SetScript("OnClick", function()
                brightness:SetValue(0.1)
                BetterBlizzFramesDB.darkModeColorElite = 0.1
                BBF.DarkmodeFrames(true)
            end)

            f.desaturate = desaturate
            KeepPopupInSettings(f, BetterBlizzFrames)
            BBF.DarkModeEliteWindow = f
            return
        end
        local f = BBF.DarkModeEliteWindow
        if f:IsShown() then
            f:Hide()
        else
            f.desaturate:SetChecked(BetterBlizzFramesDB.darkModeEliteTextureDesaturated and true or false)
            f:Show()
        end
    end










    local playerFrameText = BetterBlizzFrames:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    playerFrameText:SetPoint("TOPLEFT", mainGuiAnchor, "BOTTOMLEFT", 0, -173)
    playerFrameText:SetText(L["Player_Frame"])
    playerFrameText:SetFont(fontLarge, 16)
    playerFrameText:SetTextColor(1,1,1)
    local playerFrameIcon = BetterBlizzFrames:CreateTexture(nil, "ARTWORK")
    playerFrameIcon:SetAtlas("groupfinder-icon-friend")
    playerFrameIcon:SetSize(28, 28)
    playerFrameIcon:SetPoint("RIGHT", playerFrameText, "LEFT", -0.5, 0)

    BetterBlizzFrames.playerFrameHidden = CreateCheckbox("playerFrameHidden", L["Hide_Frame"], BetterBlizzFrames, nil, BBF.ClickthroughFrames)
    BetterBlizzFrames.playerFrameHidden:SetPoint("TOPLEFT", playerFrameText, "BOTTOMLEFT", -24, pixelsOnFirstBox)
    CreateTooltipTwo(BetterBlizzFrames.playerFrameHidden, L["Hide_Frame"], L["Tooltip_Hide_Player_Frame"])
    BetterBlizzFrames.playerFrameHidden:HookScript("OnClick", function(self)
        BBF.HidePlayerFrame()
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local playerFrameClickthrough = CreateCheckbox("playerFrameClickthrough", L["Clickthrough"], BetterBlizzFrames, nil, BBF.ClickthroughFrames)
    playerFrameClickthrough:SetPoint("LEFT", BetterBlizzFrames.playerFrameHidden.text, "RIGHT", 5, 0)
    CreateTooltipTwo(playerFrameClickthrough, L["Clickthrough"], L["Tooltip_Clickthrough"])
    playerFrameClickthrough:HookScript("OnClick", function(self)
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local hidePlayerLevelText = CreateCheckbox("hidePlayerLevelText", L["Hide_Player_Level"], BetterBlizzFrames, nil, BBF.HideFrames)
    hidePlayerLevelText:SetPoint("TOPLEFT", BetterBlizzFrames.playerFrameHidden, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hidePlayerLevelText, L["Hide_Player_Level"], L["Tooltip_Hide_Player_Level"])
    hidePlayerLevelText:HookScript("OnClick", function()
        if BetterBlizzFramesDB.classicFrames then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local playerDispelGlow = CreateCheckbox("playerDispelGlow", L["Dispel_Glow"], BetterBlizzFrames, nil, BBF.PlayerDispelGlowCaller)
    playerDispelGlow:SetPoint("LEFT", hidePlayerLevelText.text, "RIGHT", 5, 0)
    CreateTooltipTwo(playerDispelGlow, L["Dispel_Glow"], L["Tooltip_Dispel_Glow_Desc"] .. "\n\n|cff32f795" .. L["Right_Click_More_Settings"] .. "|r")
    playerDispelGlow:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            BBF.OpenPlayerDispelGlowWindow(self)
        end
    end)
    playerDispelGlow.searchPopup = true
    playerDispelGlow:HookScript("OnClick", function()
        if BBF.PlayerDispelGlowWindow then
            BBF.PlayerDispelGlowWindow.Sync()
        end
    end)

    local playerReputationColor = CreateCheckbox("playerReputationColor", L["Add_Name_Bg_Color"], BetterBlizzFrames, nil, BBF.PlayerReputationColor)
    playerReputationColor:SetPoint("TOPLEFT", hidePlayerLevelText, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(playerReputationColor, L["Tooltip_Add_Reputation_Color"] .. " |A:UI-HUD-UnitFrame-Target-PortraitOn-Type:18:98|a")

    local playerNameBgOptions = CreateMultiSelectDropdown(L["Name_Bg_Options"], BetterBlizzFrames, {
        { key = "playerReputationClassColor", label = L["Name_Bg_Class_Color"], tooltip = L["Tooltip_Class_Color_Reputation"], onChange = BBF.PlayerReputationColor },
    }, 150)
    playerNameBgOptions.searchParentKey = "playerReputationColor"
    playerNameBgOptions.searchExtraTerms = { L["Add_Name_Bg_Color"] }
    playerNameBgOptions:SetPoint("LEFT", playerReputationColor.text, "RIGHT", 5, 0)
    playerNameBgOptions:SetScale(0.7)
    CreateTooltipTwo(playerNameBgOptions, L["Name_Bg_Options"], L["Tooltip_Name_Bg_Options_Desc"] .. " |A:UI-HUD-UnitFrame-Target-PortraitOn-Type:18:98|a")
    local function UpdatePlayerNameBgOptions()
        local enabled = BetterBlizzFramesDB.playerReputationColor and true or false
        playerNameBgOptions:SetEnabled(enabled)
        playerNameBgOptions:SetAlpha(enabled and 1 or 0.5)
    end
    playerReputationColor:HookScript("OnClick", UpdatePlayerNameBgOptions)
    UpdatePlayerNameBgOptions()

    local hidePlayerName = CreateCheckbox("hidePlayerName", L["Hide_Name"], BetterBlizzFrames, nil, BBF.UpdateNameSettings)
    hidePlayerName:SetPoint("TOPLEFT", playerReputationColor, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    hidePlayerName:HookScript("OnClick", function(self)
        -- if self:GetChecked() then
        --     PlayerFrame.name:SetAlpha(0)
        --     if PlayerFrame.bbfName then
        --         PlayerFrame.bbfName:SetAlpha(0)
        --     end
        -- else
        --     PlayerFrame.name:SetAlpha(0)
        --     if PlayerFrame.bbfName then
        --         PlayerFrame.bbfName:SetAlpha(1)
        --     else
        --         PlayerFrame.name:SetAlpha(1)
        --     end
        -- end
        BBF.SetCenteredNamesCaller()
    end)

    local showPlayerSecondName = CreateCheckbox("showPlayerSecondName", L["Show_Second_Name"], BetterBlizzFrames, nil, BBF.AllNameChanges)
    showPlayerSecondName:SetPoint("LEFT", hidePlayerName.text, "RIGHT", 0, 0)
    CreateTooltipTwo(showPlayerSecondName, L["Tooltip_Show_Second_Name_Title"], L["Tooltip_Show_Second_Name"])

    -- local hidePlayerMaxHpReduction = CreateCheckbox("hidePlayerMaxHpReduction", "Hide Reduced HP", BetterBlizzFrames, nil, BBF.HideFrames)
    -- hidePlayerMaxHpReduction:SetPoint("LEFT", hidePlayerName.text, "RIGHT", 0, 0)
    -- CreateTooltipTwo(hidePlayerMaxHpReduction, L["Hide_Reduced_HP"], L["Tooltip_Hide_Reduced_HP_Player"])

    local hidePlayerPower = CreateCheckbox("hidePlayerPower", L["Hide_Resource_Power"], BetterBlizzFrames, nil, BBF.HideFrames)
    hidePlayerPower:SetPoint("TOPLEFT", hidePlayerName, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hidePlayerPower, L["Hide_Resource_Power"], L["Tooltip_Hide_Resource_Power_Desc"])

    local classOptionsFrame
    local function OpenClassSpecificWindow()
        if not classOptionsFrame then
            classOptionsFrame = CreateFrame("Frame", "ClassOptionsFrame", UIParent, "DefaultPanelFlatTemplate")
            classOptionsFrame:SetSize(185, 252)
            classOptionsFrame:SetPoint("CENTER")
            classOptionsFrame:SetFrameStrata("FULLSCREEN_DIALOG")
            BBF.TrackPopup(classOptionsFrame)
            classOptionsFrame:SetFrameLevel(550)
            classOptionsFrame:SetIgnoreParentAlpha(true)
            classOptionsFrame:SetTitle(L["Class_Specific_Options"])
            classOptionsFrame:EnableMouse(true)
            classOptionsFrame:SetMovable(true)
            classOptionsFrame:SetClampedToScreen(true)
            classOptionsFrame:RegisterForDrag("LeftButton")
            classOptionsFrame:SetScript("OnDragStart", function(self) self:StartMoving() end)
            classOptionsFrame:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)

            classOptionsFrame.closeButton = CreateFrame("Button", nil, classOptionsFrame, "UIPanelCloseButton")
            classOptionsFrame.closeButton:SetFrameLevel((classOptionsFrame.TitleContainer or classOptionsFrame):GetFrameLevel() + 10)
            classOptionsFrame.closeButton:SetPoint("TOPRIGHT", classOptionsFrame, "TOPRIGHT", 0, 0)
            classOptionsFrame.closeButton:SetScript("OnClick", function()
                classOptionsFrame:Hide()
            end)

            classOptionsFrame.bg = classOptionsFrame:CreateTexture(nil, "BACKGROUND")
            classOptionsFrame.bg:SetPoint("TOPLEFT", classOptionsFrame, "TOPLEFT", 7, -3)
            classOptionsFrame.bg:SetPoint("BOTTOMRIGHT", classOptionsFrame, "BOTTOMRIGHT", -3, 3)
            classOptionsFrame.bg:SetColorTexture(0.08, 0.08, 0.08, 1)

            local classes = {
                { classID = 11, var = "hidePlayerPowerNoDruid", color = RAID_CLASS_COLORS["DRUID"] },
                { classID = 4, var = "hidePlayerPowerNoRogue", color = RAID_CLASS_COLORS["ROGUE"] },
                { classID = 9, var = "hidePlayerPowerNoWarlock", color = RAID_CLASS_COLORS["WARLOCK"] },
                { classID = 2, var = "hidePlayerPowerNoPaladin", color = RAID_CLASS_COLORS["PALADIN"] },
                { classID = 6, var = "hidePlayerPowerNoDeathKnight", color = RAID_CLASS_COLORS["DEATHKNIGHT"] },
                { classID = 13, var = "hidePlayerPowerNoEvoker", color = RAID_CLASS_COLORS["EVOKER"] },
                { classID = 10, var = "hidePlayerPowerNoMonk", color = RAID_CLASS_COLORS["MONK"] },
                { classID = 8, var = "hidePlayerPowerNoMage", color = RAID_CLASS_COLORS["MAGE"] },
                { classID = 7, var = "hidePlayerPowerNoShaman", color = RAID_CLASS_COLORS["SHAMAN"] },
                { classID = 3, var = "hidePlayerPowerNoHunter", color = RAID_CLASS_COLORS["HUNTER"] },
            }

            local previousCheckbox
            local shownClasses = 0
            for _, classData in ipairs(classes) do
                local localizedClassName = GetClassInfo(classData.classID)
                if localizedClassName and classData.color then
                    local classCheckbox = CreateFrame("CheckButton", nil, classOptionsFrame, "UICheckButtonTemplate")
                    classCheckbox:SetSize(24, 24)
                    classCheckbox.Text:SetText(string.format(L["Ignore_Class"], localizedClassName))

                    local r, g, b = classData.color.r, classData.color.g, classData.color.b
                    classCheckbox.Text:SetTextColor(r, g, b)

                    if not previousCheckbox then
                        classCheckbox:SetPoint("TOPLEFT", classOptionsFrame, "TOPLEFT", 10, -30)
                    else
                        classCheckbox:SetPoint("TOPLEFT", previousCheckbox, "BOTTOMLEFT", 0, 3)
                    end

                    classCheckbox:SetChecked(BetterBlizzFramesDB[classData.var])

                    classCheckbox:SetScript("OnClick", function(self)
                        BetterBlizzFramesDB[classData.var] = self:GetChecked() or nil
                        BBF.HideFrames()
                    end)

                    previousCheckbox = classCheckbox
                    shownClasses = shownClasses + 1
                end
            end
            classOptionsFrame:SetHeight(42 + 21 * shownClasses)
            classOptionsFrame:Show()
        else
            if classOptionsFrame:IsShown() then
                classOptionsFrame:Hide()
            else
                classOptionsFrame:Show()
            end
        end
    end

    hidePlayerPower:SetScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            OpenClassSpecificWindow()
        end
    end)
    hidePlayerPower.searchPopup = true

    local textures = BetterBlizzFramesDB.classicFrames and 7 or 4
    local playerEliteFrame = CreateCheckbox("playerEliteFrame", L["Elite_Texture"], BetterBlizzFrames)
    playerEliteFrame:SetPoint("LEFT", hidePlayerPower.text, "RIGHT", 5, 0)
    playerEliteFrame:HookScript("OnClick", function(self)
        BBF.PlayerElite(BetterBlizzFramesDB.playerEliteFrameMode)
    end)
    playerEliteFrame:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" and IsShiftKeyDown() then
            if not BetterBlizzFramesDB.playerEliteFrameDarkmode then
                BetterBlizzFramesDB.playerEliteFrameDarkmode = true
            else
                BetterBlizzFramesDB.playerEliteFrameDarkmode = nil
            end
            if GameTooltip:IsShown() and GameTooltip:GetOwner() == self then
                self:GetScript("OnEnter")(self)
            end
            BBF.PlayerElite(BetterBlizzFramesDB["playerEliteFrameMode"])
        elseif button == "RightButton" then
            BetterBlizzFramesDB["playerEliteFrameMode"] = BetterBlizzFramesDB["playerEliteFrameMode"] % textures + 1
            BBF.PlayerElite(BetterBlizzFramesDB["playerEliteFrameMode"])
        end
    end)
    CreateTooltipTwo(playerEliteFrame, L["Show_Elite_Texture"], string.format(L["Tooltip_Show_Elite_Texture_Desc"], textures))

    local hideResourceTooltip = CreateCheckbox("hideResourceTooltip", L["Hide_Resource_Tooltip"], BetterBlizzFrames, nil, BBF.HideClassResourceTooltip)
    hideResourceTooltip:SetPoint("TOPLEFT", hidePlayerPower, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hideResourceTooltip, L["Hide_Resource_Tooltip"], L["Tooltip_Hide_Resource_Tooltip_Desc"])

    local hideManaFeedback = CreateCheckbox("hideManaFeedback", L["Hide_Mana_Feedback"], BetterBlizzFrames, nil, BBF.HideFrames)
    BBF.hideManaFeedbackCheckbox = hideManaFeedback
    hideManaFeedback:SetPoint("TOPLEFT", hideResourceTooltip, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hideManaFeedback, L["Hide_Mana_Feedback"], L["Tooltip_Hide_Mana_Feedback_Desc"])

    local hidePlayerRestAnimation = CreateCheckbox("hidePlayerRestAnimation", L["Hide_Zzz_Rest_Animation"], BetterBlizzFrames, nil, BBF.HideFrames)
    hidePlayerRestAnimation:SetPoint("LEFT", hideManaFeedback.text, "RIGHT", 0, 2)
    CreateTooltip(hidePlayerRestAnimation, L["Tooltip_Hide_Zzz_Rest"])

    local hidePlayerCornerIcon = CreateCheckbox("hidePlayerCornerIcon", L["Hide_Corner_Icon"], BetterBlizzFrames, nil, BBF.HideFrames)
    hidePlayerCornerIcon:SetPoint("TOPLEFT", hideManaFeedback, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hidePlayerCornerIcon, L["Tooltip_Hide_Corner_Icon"] .. " |A:UI-HUD-UnitFrame-Player-PortraitOn-CornerEmbellishment:22:22|a")

    local hidePlayerHealthLossAnim = CreateCheckbox("hidePlayerHealthLossAnim", L["Hide_Health_Loss_FX"], BetterBlizzFrames, nil, BBF.HideFrames)
    hidePlayerHealthLossAnim:SetPoint("LEFT", hidePlayerCornerIcon.text, "RIGHT", 0, 0)
    CreateTooltipTwo(hidePlayerHealthLossAnim, L["Tooltip_Hide_Health_Loss_FX"], L["Tooltip_Hide_Health_Loss_FX_Desc"])

    local hidePlayerRestGlow = CreateCheckbox("hidePlayerRestGlow", L["Hide_Rest_Glow"], BetterBlizzFrames, nil, BBF.HideFrames)
    hidePlayerRestGlow:SetPoint("TOPLEFT", hidePlayerCornerIcon, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hidePlayerRestGlow, L["Tooltip_Hide_Rest_Glow"] .. " |A:UI-HUD-UnitFrame-Player-PortraitOn-Status:30:80|a")

    local hideFullPower = CreateCheckbox("hideFullPower", L["Hide_Full_Mana_FX"], BetterBlizzFrames, nil, BBF.HideFrames)
    hideFullPower:SetPoint("LEFT", hidePlayerRestGlow.text, "RIGHT", 0, 0)
    CreateTooltipTwo(hideFullPower, L["Tooltip_Hide_Full_Mana_FX"] .. " |A:FullAlert-FrameGlow:27:51|a", L["Tooltip_Hide_Full_Mana_FX_Desc"])

    local hideCombatIcon = CreateCheckbox("hideCombatIcon", L["Hide_Combat_Icon"], BetterBlizzFrames, nil, BBF.UpdatePlayerCombatIcon)
    hideCombatIcon:SetPoint("TOPLEFT", hidePlayerRestGlow, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hideCombatIcon, L["Tooltip_Hide_Combat_Icon"] .. " |A:UI-HUD-UnitFrame-Player-CombatIcon:22:22|a")

    local hideHitIndicator = CreateCheckbox("hideHitIndicator", L["Hide_Hit_Indicator"], BetterBlizzFrames, nil, BBF.HideFrames)
    hideHitIndicator:SetPoint("LEFT", hideCombatIcon.text, "RIGHT", 0, 0)
    CreateTooltipTwo(hideHitIndicator, L["Hide_Hit_Indicator"], L["Tooltip_Hide_Hit_Indicator_Desc"])

    local hideGroupIndicator = CreateCheckbox("hideGroupIndicator", L["Hide_Group_Indicator"], BetterBlizzFrames, nil, BBF.HideFrames)
    hideGroupIndicator:SetPoint("TOPLEFT", hideCombatIcon, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hideGroupIndicator, L["Tooltip_Hide_Group_Indicator"])

    local hideTotemFrame = CreateCheckbox("hideTotemFrame", L["Hide_Totem_Frame"], BetterBlizzFrames, nil, BBF.HideFrames)
    hideTotemFrame:SetPoint("LEFT", hideGroupIndicator.text, "RIGHT", 0, 0)
    CreateTooltip(hideTotemFrame, L["Tooltip_Hide_Totem_Frame"])

    local hidePlayerLeaderIcon = CreateCheckbox("hidePlayerLeaderIcon", L["Hide_Leader_Icon"], BetterBlizzFrames, nil, BBF.HideFrames)
    hidePlayerLeaderIcon:SetPoint("TOPLEFT", hideGroupIndicator, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hidePlayerLeaderIcon, L["Tooltip_Hide_Leader_Icon"] .. " |A:UI-HUD-UnitFrame-Player-Group-LeaderIcon:22:22|a")

    local hidePlayerGuideIcon = CreateCheckbox("hidePlayerGuideIcon", L["Hide_Guide_Icon"], BetterBlizzFrames, nil, BBF.HideFrames)
    hidePlayerGuideIcon:SetPoint("LEFT", hidePlayerLeaderIcon.text, "RIGHT", 0, 0)
    CreateTooltip(hidePlayerGuideIcon, L["Tooltip_Hide_Guide_Icon"] .. " |A:UI-HUD-UnitFrame-Player-Group-GuideIcon:22:22|a")

    local hidePlayerRoleIcon = CreateCheckbox("hidePlayerRoleIcon", L["Hide_Role_Icon"], BetterBlizzFrames, nil, BBF.HideFrames)
    hidePlayerRoleIcon:SetPoint("TOPLEFT", hidePlayerLeaderIcon, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hidePlayerRoleIcon, L["Tooltip_Hide_Role_Icon"] .. " |A:roleicon-tiny-dps:22:22|a")

    local hidePvpTimerText = CreateCheckbox("hidePvpTimerText", L["Hide_PvP_Timer"], BetterBlizzFrames, nil, BBF.HideFrames)
    hidePvpTimerText:SetPoint("LEFT", hidePlayerRoleIcon.text, "RIGHT", 0, 0)
    CreateTooltipTwo(hidePvpTimerText, L["Hide_PvP_Timer"], L["Tooltip_Hide_PvP_Timer_Desc"])





    local petFrameText = BetterBlizzFrames:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    petFrameText:SetPoint("TOPLEFT", mainGuiAnchor, "BOTTOMLEFT", 460, -455)
    petFrameText:SetText(L["Pet_Frame"])
    petFrameText:SetFont(fontLarge, 16)
    petFrameText:SetTextColor(1,1,1)
    local petFrameIcon = BetterBlizzFrames:CreateTexture(nil, "ARTWORK")
    petFrameIcon:SetAtlas("newplayerchat-chaticon-newcomer")
    petFrameIcon:SetSize(21, 21)
    petFrameIcon:SetPoint("RIGHT", petFrameText, "LEFT", -2, 0)

    local hidePetFrame = CreateCheckbox("hidePetFrame", L["Hide_Pet_Frame"], BetterBlizzFrames, nil, BBF.HideFrames)
    hidePetFrame:SetPoint("TOPLEFT", petFrameText, "BOTTOMLEFT", -24, pixelsOnFirstBox)
    CreateTooltipTwo(hidePetFrame, L["Hide_Pet_Frame"], L["Tooltip_Hide_Pet_Frame_Desc"])

    local petCastbar = CreateCheckbox("petCastbar", L["Pet_Castbar"], BetterBlizzFrames, nil, BBF.UpdatePetCastbar)
    petCastbar:SetPoint("TOPLEFT", hidePetFrame, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(petCastbar, L["Tooltip_Pet_Castbar"])

    local hidePetName = CreateCheckbox("hidePetName", L["Hide_Pet_Name"], BetterBlizzFrames)
    hidePetName:SetPoint("TOPLEFT", petCastbar, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    hidePetName:HookScript("OnClick", function (self)
        BBF.AllNameChanges()
    end)
    CreateTooltipTwo(hidePetName, L["Hide_Pet_Name"], L["Tooltip_Hide_Pet_Name_Desc"])

    local hidePetAuraTooltip = CreateCheckbox("hidePetAuraTooltip", L["Hide_Pet_Aura_Tooltip"], BetterBlizzFrames, nil, BBF.HideFrames)
    hidePetAuraTooltip:SetPoint("LEFT", hidePetName.text, "RIGHT", 0, 0)
    CreateTooltipTwo(hidePetAuraTooltip, L["Hide_Pet_Aura_Tooltip"], L["Tooltip_Hide_Pet_Aura_Tooltip_Desc"])

    local colorPetAfterOwner = CreateCheckbox("colorPetAfterOwner", L["Color_Pet_After_Player_Class"], BetterBlizzFrames)
    colorPetAfterOwner:SetPoint("TOPLEFT", hidePetName, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    colorPetAfterOwner:HookScript("OnClick", function (self)
        BBF.UpdateFrames()
    end)

    local hidePetText = CreateCheckbox("hidePetText", L["Hide_Pet_Statusbar_Text"], BetterBlizzFrames, nil, BBF.HideFrames)
    hidePetText:SetPoint("TOPLEFT", colorPetAfterOwner, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hidePetText, L["Hide_Pet_Statusbar_Text"], L["Tooltip_Hide_Pet_Statusbar_Text_Desc"])

    local hidePetHitIndicator = CreateCheckbox("hidePetHitIndicator", L["Hide_Pet_Hit_Indicator"], BetterBlizzFrames, nil, BBF.HideFrames)
    hidePetHitIndicator:SetPoint("TOPLEFT", hidePetText, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hidePetHitIndicator, L["Hide_Pet_Hit_Indicator"], L["Tooltip_Hide_Pet_Hit_Indicator_Desc"])

    hidePetHitIndicator.tweakHappiness = CreateCheckbox("tweakPetHappiness", L["Tweak_Happiness"], BetterBlizzFrames, nil, BBF.UpdatePetHappiness)
    hidePetHitIndicator.tweakHappiness:SetPoint("LEFT", petCastbar.text, "RIGHT", 0, 0)
    CreateTooltipTwo(hidePetHitIndicator.tweakHappiness, L["Tweak_Happiness"], L["Tooltip_Tweak_Happiness_Desc"] .. "\n\n|cff32f795" .. L["Right_Click_To_Open_Settings"] .. "|r")

    do
        local box = hidePetHitIndicator.tweakHappiness
        local f = CreateSettingsPopup("BBFPetHappinessOptionsFrame", L["Tweak_Happiness"], 220, 239)

        f.hide = CreateCheckbox("hidePetHappiness", L["Hide_Pet_Happiness"], f, nil, BBF.UpdatePetHappiness)
        f.hide:SetPoint("TOPLEFT", f, "TOPLEFT", 14, -32)
        CreateTooltipTwo(f.hide, L["Hide_Pet_Happiness"], L["Tooltip_Hide_Pet_Happiness_Desc"])

        f.minimal = CreateCheckbox("minimalPetHappiness", L["Minimal_Indicator"], f, nil, BBF.UpdatePetHappiness)
        f.minimal:SetPoint("TOPLEFT", f.hide, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
        CreateTooltipTwo(f.minimal, L["Minimal_Indicator"], L["Tooltip_Minimal_Pet_Happiness_Desc"])

        f.scale = CreateSlider(f, L["Size"], 0.5, 2, 0.01, "petHappinessScale", nil, 170)
        f.scale:SetPoint("TOP", f, "TOP", 2, -105)

        f.xPos = CreateSlider(f, L["X_Offset"], -150, 150, 1, "petHappinessXPos", "X", 170)
        f.xPos:SetPoint("TOP", f.scale, "BOTTOM", 0, -20)

        f.yPos = CreateSlider(f, L["Y_Offset"], -150, 150, 1, "petHappinessYPos", "Y", 170)
        f.yPos:SetPoint("TOP", f.xPos, "BOTTOM", 0, -20)

        f.reset = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
        f.reset:SetText(L["Reset"])
        f.reset:SetWidth(70)
        f.reset:SetPoint("TOP", f.yPos, "BOTTOM", 0, -16)
        f.reset:SetScript("OnClick", function()
            f.scale:SetMinMaxValues(0.5, 2)
            f.xPos:SetMinMaxValues(-200, 200)
            f.yPos:SetMinMaxValues(-200, 200)
            f.scale:SetValue(1)
            f.xPos:SetValue(0)
            f.yPos:SetValue(0)
        end)

        local function Refresh()
            for _, element in ipairs({ f.hide, f.minimal, f.scale, f.xPos, f.yPos, f.reset }) do
                if box:GetChecked() then
                    EnableElement(element)
                else
                    DisableElement(element)
                end
            end
        end
        f:HookScript("OnShow", Refresh)
        box:HookScript("OnClick", Refresh)
        box:HookScript("OnMouseDown", function(self, button)
            if button == "RightButton" then
                ShowSettingsPopup(f, self)
            end
        end)
        popupOwners[f] = box
    end

    local partyFrameText = BetterBlizzFrames:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    partyFrameText:SetPoint("TOPLEFT", mainGuiAnchor, "BOTTOMLEFT", 0, -423)
    partyFrameText:SetText(L["Party_Frame"])
    partyFrameText:SetFont(fontLarge, 16)
    partyFrameText:SetTextColor(1,1,1)
    local partyFrameTitleHover = CreateFrame("Frame", nil, BetterBlizzFrames)
    partyFrameTitleHover:SetAllPoints(partyFrameText)
    partyFrameTitleHover:EnableMouseMotion(true)
    CreateTooltipTwo(partyFrameTitleHover, L["Party_Frame"], L["Tip_FrameSort"])
    local partyFrameIcon = BetterBlizzFrames:CreateTexture(nil, "ARTWORK")
    partyFrameIcon:SetAtlas("groupfinder-icon-friend")
    partyFrameIcon:SetSize(25, 25)
    partyFrameIcon:SetPoint("RIGHT", partyFrameText, "LEFT", -4, -1)
    local partyFrameIcon2 = BetterBlizzFrames:CreateTexture(nil, "BORDER")
    partyFrameIcon2:SetAtlas("groupfinder-icon-friend")
    partyFrameIcon2:SetSize(20, 20)
    partyFrameIcon2:SetPoint("RIGHT", partyFrameText, "LEFT", 0, 4)

    local showPartyCastbar = CreateCheckbox("showPartyCastbar", L["Party_Castbars"], BetterBlizzFrames, nil, BBF.UpdateCastbars)
    showPartyCastbar:SetPoint("TOPLEFT", partyFrameText, "BOTTOMLEFT", -24, pixelsOnFirstBox)
    showPartyCastbar:HookScript("OnClick", function(self)
        --BBF.AbsorbCaller()
    end)
    CreateTooltip(showPartyCastbar, L["Tooltip_Party_Castbars_Desc"])

--[=[
    local sortGroup = CreateCheckbox("sortGroup", L["Sort_Group"], BetterBlizzFrames, nil, BBF.SortGroup)
    sortGroup:SetPoint("TOPLEFT", showPartyCastbar, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(sortGroup, L["Tooltip_Sort_Group"])

    local sortGroupPlayerTop = CreateCheckbox("sortGroupPlayerTop", L["Player_On_Top"], BetterBlizzFrames, nil, BBF.SortGroup)
    sortGroupPlayerTop:SetPoint("LEFT", sortGroup.text, "RIGHT", 0, 0)

    local sortGroupPlayerBottom = CreateCheckbox("sortGroupPlayerBottom", L["Player_On_Bottom"], BetterBlizzFrames, nil, BBF.SortGroup)
    sortGroupPlayerBottom:SetPoint("LEFT", sortGroupPlayerTop.text, "RIGHT", 0, 0)

    sortGroupPlayerTop:HookScript("OnClick", function(self)
        if self:GetChecked() then
            sortGroupPlayerBottom:SetChecked(false)
            BetterBlizzFramesDB.sortGroupPlayerBottom = false
        end
    end)

    sortGroupPlayerBottom:HookScript("OnClick", function(self)
        if self:GetChecked() then
            sortGroupPlayerTop:SetChecked(false)
            BetterBlizzFramesDB.sortGroupPlayerTop = false
        end
    end)

    sortGroup:HookScript("OnClick", function(self)
        if self:GetChecked() then
            sortGroupPlayerTop:Enable()
            sortGroupPlayerTop:SetAlpha(1)
            sortGroupPlayerBottom:Enable()
            sortGroupPlayerBottom:SetAlpha(1)
        else
            sortGroupPlayerTop:Disable()
            sortGroupPlayerTop:SetAlpha(0)
            sortGroupPlayerBottom:Disable()
            sortGroupPlayerBottom:SetAlpha(0)
        end
    end)
    if not BetterBlizzFramesDB.sortGroup then
        sortGroupPlayerTop:SetAlpha(0)
        sortGroupPlayerBottom:SetAlpha(0)
    end

]=]


    local hidePartyAggroHighlight
    local partyHideEntries = {}
    do
        local partyHideHolder = CreateFrame("Frame", nil, BetterBlizzFrames)
        partyHideHolder:Hide()

        local hidePartyNames = CreateCheckbox("hidePartyNames", L["Hide_Names"], partyHideHolder)
        hidePartyNames:HookScript("OnClick", function(self)
            BBF.AllNameChanges()
        end)

        local removeRealmNamesParty = CreateCheckbox("removeRealmNamesParty", L["Hide_2nd_Name"], partyHideHolder)
        CreateTooltipTwo(removeRealmNamesParty, L["Hide_2nd_Name"], L["Tooltip_Hide_2nd_Name_Party_Desc"])

        local hidePartyRoles = CreateCheckbox("hidePartyRoles", L["Hide_Role_Icons"], partyHideHolder)
        hidePartyRoles:HookScript("OnClick", function()
            BBF.PartyNameChange()
            BBF.UpdatePartyRoleIcons()
        end)
        CreateTooltip(hidePartyRoles, L["Tooltip_Hide_Party_Role_Icons"])

        hidePartyAggroHighlight = CreateCheckbox("hidePartyAggroHighlight", L["Hide_Aggro_Highlight"], partyHideHolder, nil, BBF.HideFrames)
        CreateTooltip(hidePartyAggroHighlight, L["Tooltip_Hide_Party_Aggro_Highlight"])

        local hidePartyRangeIcon = CreateCheckbox("hidePartyRangeIcon", L["Hide_Range_Icon"], partyHideHolder, nil, BBF.HideFrames)
        CreateTooltipTwo(hidePartyRangeIcon, L["Hide_Range_Icon"], L["Tooltip_Hide_Range_Icon"])

        local hideOgRaidFrameBg = CreateCheckbox("hideOgRaidFrameBg", L["Hide_Background_Texture"], partyHideHolder, nil, BBF.UpdateOgRaidFrameBg)
        CreateTooltipTwo(hideOgRaidFrameBg, L["Hide_Background_Texture"], L["Tooltip_Hide_Party_RaidFrame_Background_Desc"])
        SwapRaidBgOnShiftClick(hideOgRaidFrameBg, "changePartyRaidFrameBackgroundColor")
        hideOgRaidFrameBg.tooltipExtra = function()
            return RaidBgSwapHint("hideOgRaidFrameBg")
        end

        local hidePartyFrameTitle = CreateCheckbox("hidePartyFrameTitle", L["Hide_CompactPartyFrame_Title"], partyHideHolder, nil, BBF.HideFrames)
        CreateTooltip(hidePartyFrameTitle, L["Tooltip_Hide_CompactPartyFrame_Title"])

        local hideRaidGroupTitles = CreateCheckbox("hideRaidGroupTitles", L["Hide_RaidFrame_Titles"], partyHideHolder, nil, BBF.UpdateRaidGroupTitles)
        CreateTooltip(hideRaidGroupTitles, L["Tooltip_Hide_RaidFrame_Titles"])

        local hideRaidFrameContainerBorder = CreateCheckbox("hideRaidFrameContainerBorder", L["Hide_Container_Border"], partyHideHolder, nil, BBF.HideFrames)
        CreateTooltipTwo(hideRaidFrameContainerBorder, L["Hide_CompactRaidFrame_Container_Border"], L["Tooltip_Hide_Container_Border_Desc"])

        local hideRaidFrameManager = CreateCheckbox("hideRaidFrameManager", L["Hide_RaidFrameManager"], partyHideHolder, nil, BBF.HideFrames)
        CreateTooltip(hideRaidFrameManager, L["Tooltip_Hide_RaidFrameManager"])

        local hidePartyAuras = CreateCheckbox("hidePartyAuras", L["Hide_Party_Auras"], partyHideHolder, nil, BBF.HideFrames)
        CreateTooltipTwo(hidePartyAuras, L["Hide_Party_Auras"], L["Tooltip_Hide_Party_Auras"])

        local hidePartyBuffTooltip = CreateCheckbox("hidePartyBuffTooltip", L["Hide_Party_Buff_Tooltip"], partyHideHolder, nil, BBF.HideFrames)
        CreateTooltipTwo(hidePartyBuffTooltip, L["Hide_Party_Buff_Tooltip"], L["Tooltip_Hide_Party_Buff_Tooltip"])

        local hidePartyFramesInArena = CreateCheckbox("hidePartyFramesInArena", L["Hide_Party_in_Arena"], partyHideHolder, nil, BBF.HidePartyInArena)
        CreateTooltip(hidePartyFramesInArena, L["Tooltip_Hide_Party_in_Arena_GEX"])

        for _, box in ipairs({ hidePartyNames, removeRealmNamesParty, hidePartyRoles, hidePartyAggroHighlight, hidePartyRangeIcon, hideOgRaidFrameBg, hidePartyFrameTitle, hideRaidGroupTitles, hideRaidFrameContainerBorder, hideRaidFrameManager, hidePartyAuras, hidePartyBuffTooltip, hidePartyFramesInArena }) do
            for i = #checkBoxList, 1, -1 do
                if checkBoxList[i].checkbox == box then
                    table.remove(checkBoxList, i)
                end
            end
            local label = box.Text:GetText()
            local tooltip = box.tooltipMainText or box.tooltipTitle
            table.insert(partyHideEntries, { key = box.dbKey, checkbox = box, label = label, tooltipTitle = box.tooltipMainText and box.tooltipTitle or label, tooltip = tooltip, tooltipExtra = box.tooltipExtra })
        end
    end

    local classColorPartyNames = CreateCheckbox("classColorPartyNames", L["Color_Names"], BetterBlizzFrames, nil, BBF.AllNameChanges)
    classColorPartyNames:SetPoint("LEFT", showPartyCastbar.text, "RIGHT", 0, 0)
    CreateTooltipTwo(classColorPartyNames, L["Class_Color_Names"], L["Tooltip_Class_Color_Names_Party_Raid"])

    local raidFramePixelBorder = CreateCheckbox("raidFramePixelBorder", L["Pixel_Border"], BetterBlizzFrames)
    raidFramePixelBorder:SetPoint("TOPLEFT", showPartyCastbar, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    raidFramePixelBorder:HookScript("OnClick", function(self)
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)
    CreateTooltipTwo(raidFramePixelBorder, L["Tooltip_Pixel_Border_RaidFrames_Title"], L["Tooltip_Pixel_Border_RaidFrames_Desc"])

    do
        local pixelBorderSettings = CreateFrame("Frame", nil, BetterBlizzFrames, "DefaultPanelFlatTemplate")
        KeepPopupInSettings(pixelBorderSettings, BetterBlizzFrames, nil, raidFramePixelBorder)
        pixelBorderSettings:SetSize(230, 85)
        pixelBorderSettings:SetPoint("BOTTOMRIGHT", raidFramePixelBorder, "BOTTOMLEFT", -5, -10)
        pixelBorderSettings:SetIgnoreParentAlpha(true)
        pixelBorderSettings:Hide()
        pixelBorderSettings:SetTitle(L["Tooltip_Pixel_Border_RaidFrames_Title"])
        pixelBorderSettings:EnableMouse(true)
        pixelBorderSettings:SetMovable(true)
        pixelBorderSettings:SetClampedToScreen(true)
        pixelBorderSettings:RegisterForDrag("LeftButton")
        pixelBorderSettings:SetScript("OnDragStart", function(self) self:StartMoving() end)
        pixelBorderSettings:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)

        local pixelBorderClose = CreateFrame("Button", nil, pixelBorderSettings, "UIPanelCloseButton")
        pixelBorderClose:SetFrameLevel((pixelBorderSettings.TitleContainer or pixelBorderSettings):GetFrameLevel() + 10)
        pixelBorderClose:SetPoint("TOPRIGHT", pixelBorderSettings, "TOPRIGHT", 0, 0)
        pixelBorderClose:SetScript("OnClick", function()
            pixelBorderSettings:Hide()
        end)

        local pixelBorderBg = pixelBorderSettings:CreateTexture(nil, "BACKGROUND")
        pixelBorderBg:SetPoint("TOPLEFT", pixelBorderSettings, "TOPLEFT", 7, -3)
        pixelBorderBg:SetPoint("BOTTOMRIGHT", pixelBorderSettings, "BOTTOMRIGHT", -3, 3)
        pixelBorderBg:SetColorTexture(0.08, 0.08, 0.08, 1)

        local raidFramePixelBorderSize = CreateSlider(pixelBorderSettings, L["Border_Size"], 1, 5, 0.5, "raidFramePixelBorderSize", "Offset", 170)
        raidFramePixelBorderSize:SetPoint("TOP", pixelBorderSettings, "TOP", 2, -45)

        raidFramePixelBorder:HookScript("OnMouseDown", function(self, button)
            if button == "RightButton" then
                pixelBorderSettings:SetShown(not pixelBorderSettings:IsShown())
                BetterBlizzFrames:SetAlpha(pixelBorderSettings:IsShown() and 0.5 or 1)
            end
        end)
    end

    local newRaidFrameRoleIcons = CreateCheckbox("newRaidFrameRoleIcons", L["New_Role_Icons"], BetterBlizzFrames)
    newRaidFrameRoleIcons:SetPoint("LEFT", raidFramePixelBorder.text, "RIGHT", 0, 0)
    CreateTooltipTwo(newRaidFrameRoleIcons, L["New_Role_Icons"], L["Tooltip_New_Role_Icons_Desc"])
    newRaidFrameRoleIcons:HookScript("OnClick", function(self)
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    local betterTargetHighlight = CreateCheckbox("betterTargetHighlight", L["Better_Target_Highlight"], BetterBlizzFrames)
    betterTargetHighlight:SetPoint("TOPLEFT", raidFramePixelBorder, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(betterTargetHighlight, L["Better_Target_Highlight"], L["Tooltip_Better_Target_Highlight"])
    betterTargetHighlight:HookScript("OnClick", function(self)
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        else
            BBF.BetterTargetHighlight()
        end
    end)

    local highlightAtlasOptions = BBF.highlightAtlasOptions
    local highlightStyleLabels = {
        ["Default"] = L["Default"],
        ["Aggro"] = L["Highlight_Style_Aggro"],
        ["Thick"] = L["Thick"],
        ["2xCorners"] = L["Highlight_Style_2x_Corners"],
        ["4xCorners"] = L["Highlight_Style_4x_Corners"],
        ["Big Arrow"] = L["Highlight_Style_Big_Arrow"],
        ["Thin Glow"] = L["Highlight_Style_Thin_Glow"],
        ["Glow Mark"] = L["Highlight_Style_Glow_Mark"],
        ["Glow"] = L["Glow"],
        ["Cursor"] = L["Highlight_Style_Cursor"],
        ["Zoom"] = L["Highlight_Style_Zoom"],
    }
    local function HighlightStyleLabel(name)
        return highlightStyleLabels[name] or name
    end

    betterTargetHighlight.extendedSettings = CreateFrame("Frame", nil, BetterBlizzFrames, "DefaultPanelFlatTemplate")
    KeepPopupInSettings(betterTargetHighlight.extendedSettings, BetterBlizzFrames, nil, betterTargetHighlight)
    betterTargetHighlight.extendedSettings:SetSize(250, 195)
    betterTargetHighlight.extendedSettings:SetPoint("BOTTOMRIGHT", betterTargetHighlight, "BOTTOMLEFT", -5, -10)
    betterTargetHighlight.extendedSettings:SetFrameLevel(550)
    betterTargetHighlight.extendedSettings:SetIgnoreParentAlpha(true)
    betterTargetHighlight.extendedSettings:Hide()
    betterTargetHighlight.extendedSettings:SetTitle(L["Better_Target_Highlight_Settings"])
    betterTargetHighlight.extendedSettings:EnableMouse(true)
    betterTargetHighlight.extendedSettings:SetMovable(true)
    betterTargetHighlight.extendedSettings:SetClampedToScreen(true)
    betterTargetHighlight.extendedSettings:RegisterForDrag("LeftButton")
    betterTargetHighlight.extendedSettings:SetScript("OnDragStart", function(self) self:StartMoving() end)
    betterTargetHighlight.extendedSettings:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)

    betterTargetHighlight.closeButton = CreateFrame("Button", nil, betterTargetHighlight.extendedSettings, "UIPanelCloseButton")
    betterTargetHighlight.closeButton:SetFrameLevel((betterTargetHighlight.extendedSettings.TitleContainer or betterTargetHighlight.extendedSettings):GetFrameLevel() + 10)
    betterTargetHighlight.closeButton:SetPoint("TOPRIGHT", betterTargetHighlight.extendedSettings, "TOPRIGHT", 0, 0)
    betterTargetHighlight.closeButton:SetScript("OnClick", function()
        betterTargetHighlight.extendedSettings:Hide()
        BetterBlizzFrames:SetAlpha(1)
    end)

    betterTargetHighlight.bg = betterTargetHighlight.extendedSettings:CreateTexture(nil, "BACKGROUND")
    betterTargetHighlight.bg:SetPoint("TOPLEFT", betterTargetHighlight.extendedSettings, "TOPLEFT", 7, -3)
    betterTargetHighlight.bg:SetPoint("BOTTOMRIGHT", betterTargetHighlight.extendedSettings, "BOTTOMRIGHT", -3, 3)
    betterTargetHighlight.bg:SetColorTexture(0.08, 0.08, 0.08, 1)

    betterTargetHighlight:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            betterTargetHighlight.extendedSettings:SetShown(not betterTargetHighlight.extendedSettings:IsShown())
            BetterBlizzFrames:SetAlpha(betterTargetHighlight.extendedSettings:IsShown() and 0.5 or 1)
        end
    end)

    local thExt = betterTargetHighlight.extendedSettings

    local function GetAtlasDisplayName(atlasKey)
        for _, opt in ipairs(highlightAtlasOptions) do
            if opt.atlas == atlasKey then return HighlightStyleLabel(opt.name) end
        end
        return L["Default"]
    end

    local thDropdown = CreateFrame("DropdownButton", nil, thExt, "WowStyle1DropdownTemplate")
    thDropdown:SetPoint("TOPLEFT", thExt, "TOPLEFT", 15, -45)
    thDropdown:SetWidth(200)
    thDropdown:SetDefaultText(GetAtlasDisplayName(BetterBlizzFramesDB.betterTargetHighlightAtlas or "RaidFrame-TargetFrame"))
    thDropdown.Background:SetVertexColor(0.9, 0.9, 0.9)
    thDropdown.Arrow:SetVertexColor(0.9, 0.9, 0.9)

    local thDropdownLabel = thExt:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall2")
    thDropdownLabel:SetPoint("BOTTOM", thDropdown, "TOP", 0, 2)
    thDropdownLabel:SetText(L["Highlight_Texture"])
    thDropdownLabel:SetFont(fontSmall, 13)

    local function ThDropdownGenerator(owner, rootDescription)
        local itemHeight = 20
        local maxScrollExtent = math.min(#highlightAtlasOptions, 25) * itemHeight
        rootDescription:SetScrollMode(maxScrollExtent)

        for _, opt in ipairs(highlightAtlasOptions) do
            local button = rootDescription:CreateButton(HighlightStyleLabel(opt.name), function()
                BetterBlizzFramesDB.betterTargetHighlightAtlas = opt.atlas
                thDropdown:SetDefaultText(HighlightStyleLabel(opt.name))
                BBF.UpdateTargetHighlightSettings()
            end)

            button:SetOnEnter(function()
                BBF.PreviewTargetHighlightAtlas(opt.atlas)
            end)
        end
    end

    hooksecurefunc(thDropdown, "OnMenuClosed", function()
        thDropdown:SetDefaultText(GetAtlasDisplayName(BetterBlizzFramesDB.betterTargetHighlightAtlas or "RaidFrame-TargetFrame"))
        BBF.RevertTargetHighlightPreview()
    end)

    thDropdown:SetupMenu(ThDropdownGenerator)

    thExt.highlightColor = CreateColorBox(thExt, "betterTargetHighlightColor", L["Color"], function()
        BBF.UpdateTargetHighlightSettings()
    end)
    thExt.highlightColor:SetPoint("TOPLEFT", thDropdown, "BOTTOMLEFT", 0, -5)
    thExt.highlightColor:SetScale(1.1)

    local thDesaturate = CreateCheckbox("betterTargetHighlightDesaturate", L["Desaturate"], thExt, nil, function()
        BBF.UpdateTargetHighlightSettings()
    end)
    thDesaturate:SetPoint("LEFT", thExt.highlightColor.text, "RIGHT", 2, 0)
    CreateTooltipTwo(thDesaturate, L["Desaturate_Highlight"], L["Tooltip_Desaturate_Highlight"])

    local thTip = thExt:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall2")
    thTip:SetPoint("TOPLEFT", thExt.highlightColor, "BOTTOMLEFT", 0, -15)
    thTip:SetWidth(220)
    thTip:SetJustifyH("LEFT")
    thTip:SetText(L["Tip_Hide_Aggro_Highlight"])
    thTip:SetTextColor(0.6, 0.6, 0.6)

    local thHideAggro = CreateCheckbox("hidePartyAggroHighlight", L["Hide_Aggro_Highlight"], thExt, nil, BBF.HideFrames)
    thHideAggro:SetPoint("TOPLEFT", thTip, "BOTTOMLEFT", 0, -4)
    thHideAggro.searchNoMaster = true
    CreateTooltip(thHideAggro, L["Tooltip_Hide_Party_Aggro_Highlight"])
    thHideAggro:HookScript("OnClick", function(self)
        hidePartyAggroHighlight:SetChecked(self:GetChecked())
    end)
    hidePartyAggroHighlight:HookScript("OnClick", function(self)
        thHideAggro:SetChecked(self:GetChecked())
    end)

    local partyHideOptions = CreateMultiSelectDropdown(L["Hide_Options"], BetterBlizzFrames, partyHideEntries, 150)
    partyHideOptions:SetScale(0.7)
    partyHideOptions:SetPoint("TOPLEFT", betterTargetHighlight, "BOTTOMLEFT", 6 / 0.7, 0)
    CreateTooltipTwo(partyHideOptions, L["Hide_Options"])

    local changePartyFrameRangeAlpha = CreateCheckbox("changePartyFrameRangeAlpha", "", BetterBlizzFrames)

    local partyFrameRangeAlpha = CreateSlider(changePartyFrameRangeAlpha, L["Party_Frame_Range_Alpha"], 0, 1, 0.01, "partyFrameRangeAlpha", nil, 120)
    partyFrameRangeAlpha:SetPoint("TOPLEFT", betterTargetHighlight, "BOTTOMLEFT", 23, -31)
    CreateTooltipTwo(changePartyFrameRangeAlpha, L["Party_Frame_Range_Alpha"], L["Tooltip_Party_Frame_Range_Alpha"])

    changePartyFrameRangeAlpha:SetPoint("RIGHT", partyFrameRangeAlpha, "LEFT", 0, 0)
    CreateTooltipTwo(changePartyFrameRangeAlpha, L["Change_Party_Frame_Alpha"], L["Tooltip_Change_Party_Frame_Alpha"])
    changePartyFrameRangeAlpha:HookScript("OnClick", function(self)
        if self:GetChecked() then
            BBF.HookAndUpdatePartyFrameRangeAlpha(true)
            EnableElement(partyFrameRangeAlpha)
        else
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
            DisableElement(partyFrameRangeAlpha)
        end
    end)
    changePartyFrameRangeAlpha:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            BetterBlizzFramesDB.partyFrameRangeAlphaSolidBackground = not BetterBlizzFramesDB.partyFrameRangeAlphaSolidBackground
            if GameTooltip:IsShown() and GameTooltip:GetOwner() == self then
                self:GetScript("OnEnter")(self)
            end
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)


    local targetFrameText = BetterBlizzFrames:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    targetFrameText:SetPoint("TOPLEFT", mainGuiAnchor, "BOTTOMLEFT", 250, -197)
    targetFrameText:SetText(L["Target_Frame"])
    targetFrameText:SetFont(fontLarge, 16)
    targetFrameText:SetTextColor(1,1,1)
    local targetFrameIcon = BetterBlizzFrames:CreateTexture(nil, "ARTWORK")
    targetFrameIcon:SetAtlas("groupfinder-icon-friend")
    targetFrameIcon:SetSize(28, 28)
    targetFrameIcon:SetPoint("RIGHT", targetFrameText, "LEFT", -0.5, 0)
    targetFrameIcon:SetDesaturated(1)
    targetFrameIcon:SetVertexColor(1, 0, 0)

    local targetFrameClickthrough = CreateCheckbox("targetFrameClickthrough", L["Clickthrough"], BetterBlizzFrames, nil, BBF.ClickthroughFrames)
    targetFrameClickthrough:SetPoint("TOPLEFT", targetFrameText, "BOTTOMLEFT", -24, pixelsOnFirstBox)
    CreateTooltipTwo(targetFrameClickthrough, L["Clickthrough"], L["Tooltip_Target_Clickthrough"])
    targetFrameClickthrough:HookScript("OnClick", function(self)
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local hideTargetName = CreateCheckbox("hideTargetName", L["Hide_Names"], BetterBlizzFrames, nil, BBF.UpdateNameSettings)
    hideTargetName:SetPoint("TOPLEFT", targetFrameClickthrough, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hideTargetName, L["Tooltip_Hide_Target_Name"])
    hideTargetName:HookScript("OnClick", function(self)
        -- if self:GetChecked() then
        --     TargetFrame.name:SetAlpha(0)
        --     if TargetFrame.bbfName then
        --         TargetFrame.bbfName:SetAlpha(0)
        --     end
        -- else
        --     TargetFrame.name:SetAlpha(0)
        --     if TargetFrame.bbfName then
        --         TargetFrame.bbfName:SetAlpha(1)
        --     else
        --         TargetFrame.name:SetAlpha(1)
        --     end
        -- end
        BBF.AllNameChanges()
    end)

    -- local hideTargetMaxHpReduction = CreateCheckbox("hideTargetMaxHpReduction", "Hide Reduced HP", BetterBlizzFrames, nil, BBF.HideFrames)
    -- hideTargetMaxHpReduction:SetPoint("LEFT", hideTargetName.text, "RIGHT", 0, 0)
    -- CreateTooltipTwo(hideTargetMaxHpReduction, L["Hide_Reduced_HP"], L["Tooltip_Hide_Reduced_HP_Target"])

    local hideTargetLeaderIcon = CreateCheckbox("hideTargetLeaderIcon", L["Hide_Leader_Icon"], BetterBlizzFrames, nil, BBF.HideFrames)
    hideTargetLeaderIcon:SetPoint("TOPLEFT", hideTargetName, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hideTargetLeaderIcon, L["Tooltip_Hide_Target_Leader_Icon"] .. " |A:UI-HUD-UnitFrame-Player-Group-LeaderIcon:22:22|a")

    local function CreateNameBgOptions(unit, frame, anchor)
        local cap = unit == "target" and "Target" or "Focus"
        local hideKey = "hide" .. cap .. "ReputationColor"
        local dropdown = CreateMultiSelectDropdown(L["Name_Bg_Options"], BetterBlizzFrames, {
            { key = "classColor" .. cap .. "ReputationTexture", label = L["Name_Bg_Class_Color"], tooltip = L["Tooltip_" .. cap .. "_Reputation_Class_Color"], onChange = function(value)
                local rep = frame.TargetFrameContent.TargetFrameContentMain.ReputationColor
                if value then
                    BBF.ClassColorReputation(rep, unit)
                else
                    BBF.ResetClassColorReputation(rep, unit)
                end
            end },
            { key = hideKey, label = L["Hide_Name_Bg_Color"], tooltip = L["Tooltip_Hide_" .. cap .. "_Reputation_Color"], onChange = function()
                BBF.UpdateNameBgTextures()
                BBF.HideFrames()
            end },
        }, 150)
        dropdown:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 4 / 0.7, -2 / 0.7)
        dropdown:SetScale(0.7)
        CreateTooltipTwo(dropdown, L["Name_Bg_Options"], L["Tooltip_Name_Bg_Options_Desc"] .. " |A:UI-HUD-UnitFrame-Target-PortraitOn-Type:18:98|a")
        return dropdown
    end

    CreateNameBgOptions("target", TargetFrame, hideTargetLeaderIcon)






    local targetToTFrameText = BetterBlizzFrames:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    targetToTFrameText:SetPoint("TOPLEFT", mainGuiAnchor, "BOTTOMLEFT", 250, -308)
    targetToTFrameText:SetText(L["Target_of_Target"])
    targetToTFrameText:SetFont(fontLarge, 16)
    targetToTFrameText:SetTextColor(1,1,1)
    local targetToTFrameIcon = BetterBlizzFrames:CreateTexture(nil, "BORDER")
    targetToTFrameIcon:SetAtlas("groupfinder-icon-friend")
    targetToTFrameIcon:SetSize(28, 28)
    targetToTFrameIcon:SetPoint("RIGHT", targetToTFrameText, "LEFT", -0.5, 0)
    targetToTFrameIcon:SetDesaturated(1)
    targetToTFrameIcon:SetVertexColor(1, 0, 0)
    local targetToTFrameIcon2 = BetterBlizzFrames:CreateTexture(nil, "ARTWORK")
    targetToTFrameIcon2:SetAtlas("TargetCrosshairs")
    targetToTFrameIcon2:SetSize(28, 28)
    targetToTFrameIcon2:SetPoint("TOPLEFT", targetToTFrameIcon, "TOPLEFT", 13.5, -13)

    local targetToTNameUnder = CreateCheckbox("targetToTNameUnder", L["Classic_ToT"], BetterBlizzFrames, nil, BBF.ToTNameUnder)
    targetToTNameUnder:SetPoint("TOPLEFT", targetToTFrameText, "BOTTOMLEFT", -24, pixelsOnFirstBox)
    CreateTooltipTwo(targetToTNameUnder, L["Classic_ToT"], L["Tooltip_Classic_ToT_Desc"])

    local targetToTHideOptions = CreateMultiSelectDropdown(L["Hide_Options"], BetterBlizzFrames, {
        { key = "hideTargetToT", label = L["Hide_Frame"], tooltip = L["Tooltip_Hide_ToT_Frame"], onChange = function()
            BBF.HideFrames()
        end },
        { key = "hideTargetToTName", label = L["Hide_Names"], tooltip = L["Tooltip_Hide_ToT_Name"], onChange = function(value)
            local totFrame = TargetFrame.totFrame
            totFrame.Name:SetAlpha(0)
            if totFrame.bbfName then
                totFrame.bbfName:SetAlpha(value and 0 or 1)
            end
        end },
        { key = "hideTargetToTDebuffs", label = L["Hide_ToT_Debuffs"], tooltip = L["Tooltip_Hide_ToT_Debuffs"], onChange = function()
            BBF.HideFrames()
        end },
    }, 150)
    targetToTHideOptions:SetPoint("TOPLEFT", targetToTNameUnder, "BOTTOMLEFT", 6 / 0.7, 0)
    targetToTHideOptions:SetScale(0.7)
    CreateTooltipTwo(targetToTHideOptions, L["Hide_Options"])

    local targetToTScale = CreateSlider(BetterBlizzFrames, L["Size"], 0.6, 2.5, 0.01, "targetToTScale", nil, 120)
    targetToTScale:SetPoint("TOPLEFT", targetToTFrameText, "BOTTOMLEFT", -20, -50)
    CreateTooltip(targetToTScale, L["Tooltip_ToT_Size"])

    BBF.targetToTXPos = CreateSlider(BetterBlizzFrames, L["X_Offset"], -100, 100, 0.5, "targetToTXPos", "X", 120)
    BBF.targetToTXPos:SetPoint("TOP", targetToTScale, "BOTTOM", 0, -15)
    CreateTooltip(BBF.targetToTXPos, L["Tooltip_ToT_X_Offset"])

    local targetToTYPos = CreateSlider(BetterBlizzFrames, L["Y_Offset"], -100, 100, 0.5, "targetToTYPos", "Y", 120)
    targetToTYPos:SetPoint("TOP", BBF.targetToTXPos, "BOTTOM", 0, -15)
    CreateTooltip(targetToTYPos, L["Tooltip_ToT_Y_Offset"])




    local chatFrameText = BetterBlizzFrames:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    chatFrameText:SetPoint("TOPLEFT", mainGuiAnchor, "BOTTOMLEFT", 250, -467)
    chatFrameText:SetText(L["Chat_Frame"])
    chatFrameText:SetFont(fontLarge, 16)
    chatFrameText:SetTextColor(1,1,1)
    local chatFrameIcon = BetterBlizzFrames:CreateTexture(nil, "BORDER")
    chatFrameIcon:SetAtlas("transmog-icon-chat")
    chatFrameIcon:SetSize(18, 16)
    chatFrameIcon:SetPoint("RIGHT", chatFrameText, "LEFT", -4, 0)

    local hideChatButtons = CreateCheckbox("hideChatButtons", L["Hide_Chat_Buttons"], BetterBlizzFrames, nil, BBF.HideFrames)
    hideChatButtons:SetPoint("TOPLEFT", chatFrameText, "BOTTOMLEFT", -24, pixelsOnFirstBox)
    CreateTooltip(hideChatButtons, L["Tooltip_Hide_Chat_Buttons"])

    chatFrameText.hideChatBackground = CreateCheckbox("hideChatBackground", L["Hide_Chat_Background"], hideChatButtons, nil, BBF.HideFrames)
    chatFrameText.hideChatBackground:SetPoint("LEFT", hideChatButtons.text, "RIGHT", 0, 0)
    CreateTooltip(chatFrameText.hideChatBackground, L["Tooltip_Hide_Chat_Background"])

    hideChatButtons:HookScript("OnClick", function(self)
        if self:GetChecked() then
            EnableElement(chatFrameText.hideChatBackground)
        else
            DisableElement(chatFrameText.hideChatBackground)
        end
    end)

    local chatFrameFilters = BetterBlizzFrames:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    chatFrameFilters:SetPoint("TOPLEFT", mainGuiAnchor, "BOTTOMLEFT", 232, -507)
    chatFrameFilters:SetText(L["Filters"])
    chatFrameFilters:SetFont(fontLarge, 12)
    chatFrameFilters:SetTextColor(1,1,1)

    local filterGladiusSpam = CreateCheckbox("filterGladiusSpam", L["Gladius_Spam"], BetterBlizzFrames, nil, BBF.ChatFilterCaller)
    filterGladiusSpam:SetPoint("TOPLEFT", hideChatButtons, "BOTTOMLEFT", 0, -10)
    CreateTooltip(filterGladiusSpam, L["Tooltip_Filter_Gladius_Spam"])

    local filterNpcArenaSpam = CreateCheckbox("filterNpcArenaSpam", L["Arena_Npc_Talk"], BetterBlizzFrames, nil, BBF.ChatFilterCaller)
    filterNpcArenaSpam:SetPoint("LEFT", filterGladiusSpam.text, "RIGHT", 0, 0)
    CreateTooltip(filterNpcArenaSpam, L["Tooltip_Filter_Arena_Npc_Talk"])

    local filterTalentSpam = CreateCheckbox("filterTalentSpam", L["Talent_Spam"], BetterBlizzFrames, nil, BBF.ChatFilterCaller)
    filterTalentSpam:SetPoint("TOPLEFT", filterGladiusSpam, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(filterTalentSpam, L["Tooltip_Filter_Talent_Spam"])

    local filterEmoteSpam = CreateCheckbox("filterEmoteSpam", L["Emote_Spam"], BetterBlizzFrames, nil, BBF.ChatFilterCaller)
    filterEmoteSpam:SetPoint("TOPLEFT", filterTalentSpam, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(filterEmoteSpam, L["Tooltip_Filter_Emote_Spam"])

    local filterSystemMessages = CreateCheckbox("filterSystemMessages", L["System_Messages"], BetterBlizzFrames, nil, BBF.ChatFilterCaller)
    filterSystemMessages:SetPoint("TOPLEFT", filterNpcArenaSpam, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(filterSystemMessages, L["System_Messages"], L["Tooltip_Filter_System_Messages"])

    local filterMiscInfo = CreateCheckbox("filterMiscInfo", L["Misc_Info"], BetterBlizzFrames, nil, BBF.ChatFilterCaller)
    filterMiscInfo:SetPoint("TOPLEFT", filterSystemMessages, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(filterMiscInfo, L["Tooltip_Filter_Misc_Info"])

    local focusFrameText = BetterBlizzFrames:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    focusFrameText:SetPoint("TOPLEFT", mainGuiAnchor, "BOTTOMLEFT", 460, -199)
    focusFrameText:SetText(L["Focus_Frame"])
    focusFrameText:SetFont(fontLarge, 16)
    focusFrameText:SetTextColor(1,1,1)
    local focusFrameIcon = BetterBlizzFrames:CreateTexture(nil, "ARTWORK")
    focusFrameIcon:SetAtlas("groupfinder-icon-friend")
    focusFrameIcon:SetSize(28, 28)
    focusFrameIcon:SetPoint("RIGHT", focusFrameText, "LEFT", -0.5, 0)
    focusFrameIcon:SetDesaturated(1)
    focusFrameIcon:SetVertexColor(0, 1, 0)

    local focusFrameClickthrough = CreateCheckbox("focusFrameClickthrough", L["Clickthrough"], BetterBlizzFrames, nil, BBF.ClickthroughFrames)
    focusFrameClickthrough:SetPoint("TOPLEFT", focusFrameText, "BOTTOMLEFT", -24, pixelsOnFirstBox)
    CreateTooltipTwo(focusFrameClickthrough, L["Clickthrough"], L["Tooltip_Focus_Clickthrough"])
    focusFrameClickthrough:HookScript("OnClick", function(self)
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local hideFocusName = CreateCheckbox("hideFocusName", L["Hide_Names"], BetterBlizzFrames, nil, BBF.UpdateNameSettings)
    hideFocusName:SetPoint("TOPLEFT", focusFrameClickthrough, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hideFocusName, L["Tooltip_Hide_Focus_Name"])
    hideFocusName:HookScript("OnClick", function(self)
        -- if self:GetChecked() then
        --     FocusFrame.name:SetAlpha(0)
        --     if FocusFrame.bbfName then
        --         FocusFrame.bbfName:SetAlpha(0)
        --     end
        -- else
        --     FocusFrame.name:SetAlpha(0)
        --     if FocusFrame.bbfName then
        --         FocusFrame.bbfName:SetAlpha(1)
        --     else
        --         FocusFrame.name:SetAlpha(1)
        --     end
        -- end
        BBF.AllNameChanges()
    end)

    -- local hideFocusMaxHpReduction = CreateCheckbox("hideFocusMaxHpReduction", "Hide Reduced HP", BetterBlizzFrames, nil, BBF.HideFrames)
    -- hideFocusMaxHpReduction:SetPoint("LEFT", hideFocusName.text, "RIGHT", 0, 0)
    -- CreateTooltipTwo(hideFocusMaxHpReduction, L["Hide_Reduced_HP"], L["Tooltip_Hide_Reduced_HP_Focus"])

    local hideFocusLeaderIcon = CreateCheckbox("hideFocusLeaderIcon", L["Hide_Leader_Icon"], BetterBlizzFrames, nil, BBF.HideFrames)
    hideFocusLeaderIcon:SetPoint("TOPLEFT", hideFocusName, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hideFocusLeaderIcon, L["Tooltip_Hide_Focus_Leader_Icon"] .. " |A:UI-HUD-UnitFrame-Player-Group-LeaderIcon:22:22|a")

    CreateNameBgOptions("focus", FocusFrame, hideFocusLeaderIcon)







    local focusToTFrameText = BetterBlizzFrames:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    focusToTFrameText:SetPoint("TOPLEFT", mainGuiAnchor, "BOTTOMLEFT", 460, -307)
    focusToTFrameText:SetText(L["Focus_ToT"])
    focusToTFrameText:SetFont(fontLarge, 16)
    focusToTFrameText:SetTextColor(1,1,1)
    local focusToTFrameIcon = BetterBlizzFrames:CreateTexture(nil, "BORDER")
    focusToTFrameIcon:SetAtlas("groupfinder-icon-friend")
    focusToTFrameIcon:SetSize(28, 28)
    focusToTFrameIcon:SetPoint("RIGHT", focusToTFrameText, "LEFT", -0.5, 0)
    focusToTFrameIcon:SetDesaturated(1)
    focusToTFrameIcon:SetVertexColor(0, 1, 0)
    local focusToTFrameIcon2 = BetterBlizzFrames:CreateTexture(nil, "ARTWORK")
    focusToTFrameIcon2:SetAtlas("TargetCrosshairs")
    focusToTFrameIcon2:SetSize(28, 28)
    focusToTFrameIcon2:SetPoint("TOPLEFT", focusToTFrameIcon, "TOPLEFT", 13.5, -13)

    local focusToTNameUnder = CreateCheckbox("focusToTNameUnder", L["Classic_ToT"], BetterBlizzFrames, nil, BBF.ToTNameUnder)
    focusToTNameUnder:SetPoint("TOPLEFT", focusToTFrameText, "BOTTOMLEFT", -24, pixelsOnFirstBox)
    CreateTooltipTwo(focusToTNameUnder, L["Classic_ToT"], L["Tooltip_Classic_ToT_Desc"])

    local focusToTHideOptions = CreateMultiSelectDropdown(L["Hide_Options"], BetterBlizzFrames, {
        { key = "hideFocusToT", label = L["Hide_Frame"], tooltip = L["Tooltip_Hide_FocusToT_Frame"], onChange = function()
            BBF.HideFrames()
        end },
        { key = "hideFocusToTName", label = L["Hide_Names"], tooltip = L["Tooltip_Hide_FocusToT_Name"], onChange = function(value)
            local totFrame = FocusFrame.totFrame
            totFrame.Name:SetAlpha(0)
            if totFrame.bbfName then
                totFrame.bbfName:SetAlpha(value and 0 or 1)
            end
        end },
        { key = "hideFocusToTDebuffs", label = L["Hide_FocusToT_Debuffs"], tooltip = L["Tooltip_Hide_ToT_Debuffs"], onChange = function()
            BBF.HideFrames()
        end },
    }, 150)
    focusToTHideOptions:SetPoint("TOPLEFT", focusToTNameUnder, "BOTTOMLEFT", 6 / 0.7, 0)
    focusToTHideOptions:SetScale(0.7)
    CreateTooltipTwo(focusToTHideOptions, L["Hide_Options"])

    local focusToTScale = CreateSlider(BetterBlizzFrames, L["Size"], 0.6, 2.5, 0.01, "focusToTScale", nil, 120)
    focusToTScale:SetPoint("TOPLEFT", focusToTFrameText, "BOTTOMLEFT", -20, -50)
    CreateTooltip(focusToTScale, L["Tooltip_FocusToT_Size"])

    BBF.focusToTXPos = CreateSlider(BetterBlizzFrames, L["X_Offset"], -100, 100, 0.5, "focusToTXPos", "X", 120)
    BBF.focusToTXPos:SetPoint("TOP", focusToTScale, "BOTTOM", 0, -15)
    CreateTooltip(BBF.focusToTXPos, L["Tooltip_FocusToT_X_Offset"])

    local focusToTYPos = CreateSlider(BetterBlizzFrames, L["Y_Offset"], -100, 100, 0.5, "focusToTYPos", "Y", 120)
    focusToTYPos:SetPoint("TOP", BBF.focusToTXPos, "BOTTOM", 0, -15)
    CreateTooltip(focusToTYPos, L["Tooltip_FocusToT_Y_Offset"])





    local allFrameText = BetterBlizzFrames:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    allFrameText:SetPoint("TOPLEFT", mainGuiAnchor, "BOTTOMLEFT", 250, 30)
    allFrameText:SetText(L["All_Frames"])
    allFrameText:SetFont(fontLarge, 16)
    allFrameText:SetTextColor(1,1,1)
    local allFrameIcon = BetterBlizzFrames:CreateTexture(nil, "ARTWORK")
    allFrameIcon:SetAtlas("groupfinder-icon-friend")
    allFrameIcon:SetSize(25, 25)
    allFrameIcon:SetPoint("RIGHT", allFrameText, "LEFT", -2, -1)
    local allFrameIcon2 = BetterBlizzFrames:CreateTexture(nil, "BORDER")
    allFrameIcon2:SetAtlas("groupfinder-icon-friend")
    allFrameIcon2:SetSize(20, 20)
    allFrameIcon2:SetPoint("RIGHT", allFrameText, "LEFT", 2, 4)
    allFrameIcon2:SetDesaturated(1)
    allFrameIcon2:SetVertexColor(0, 1, 0)
    local allFrameIcon3 = BetterBlizzFrames:CreateTexture(nil, "BORDER")
    allFrameIcon3:SetAtlas("groupfinder-icon-friend")
    allFrameIcon3:SetSize(20, 20)
    allFrameIcon3:SetPoint("RIGHT", allFrameText, "LEFT", -10, 4)
    allFrameIcon3:SetDesaturated(1)
    allFrameIcon3:SetVertexColor(1, 0, 0)

    local classicFrames = CreateCheckbox("classicFrames", L["Classic_Frames"], BetterBlizzFrames)
    classicFrames:SetPoint("TOPLEFT", allFrameText, "BOTTOMLEFT", -24, pixelsOnFirstBox)
    CreateTooltipTwo(classicFrames, L["Classic_Frames"], L["Tooltip_Classic_Frames_Desc"] .. L["Tooltip_Classic_Frames_Right_Click"])
    classicFrames:HookScript("OnMouseDown", function(_, button)
        if button == "RightButton" then
            BBF.OpenClassicFramesWindow()
        end
    end)
    classicFrames.searchPopup = true

    function BBF.OpenClassicFramesWindow()
        local f = BBF.ClassicFramesWindow
        if f and f:IsShown() then
            f:Hide()
            return
        end
        if not f then
            local entries = {
                { key = "classicFramesBronzeTint", label = L["Bronze_Frames"], title = L["Extra_Bronze_Tints"], desc = L["Tooltip_Extra_Bronze_Tints_Desc"] },
                { key = "classicFramesBronzeTintUnitFrames", label = L["Dark_Mode_UnitFrames"], parent = "classicFramesBronzeTint", onChange = BBF.RefreshBronzeTint },
                { key = "classicFramesBronzeTintCastbars", label = L["Castbars"], parent = "classicFramesBronzeTint", onChange = BBF.RefreshBronzeTint },
                { key = "classicFramesBronzeTintMinimap", label = L["Minimap"], parent = "classicFramesBronzeTint", onChange = BBF.RefreshBronzeTint },
                { key = "classicFramesBronzeTintBuffs", label = L["Player_Buffs"], parent = "classicFramesBronzeTint", onChange = BBF.RefreshBronzeTint },
                { key = "classicFramesHDElite", label = L["HD_Elite_Dragons"], title = L["Classic_Frames_HD_Elite"], desc = L["Tooltip_Classic_Frames_HD_Elite_Desc"] },
                { key = "classicFramesHDTextures", label = L["HD_Textures_By_Mo"], title = L["Classic_Frames_HD_Textures"], desc = L["Tooltip_Classic_Frames_HD_Textures_Desc"] },
                { key = "bronzeEliteDragons", label = L["Bronze_Tint_Elite_Dragons"], title = L["Bronze_Tint_Elite_Dragons"], desc = L["Tooltip_Bronze_Tint_Elite_Dragons_Desc"] },
                { key = "removeBronzeTint", label = L["Remove_Bronze_Tint"], title = L["Remove_Bronze_Tint"], desc = L["Tooltip_Remove_Bronze_Tint_Desc"] },
                { key = "removeBronzeTintActionBars", label = L["ActionBars"], parent = "removeBronzeTint", onChange = function()
                    BBF.UpdateActionBarBronzeTint()
                    BBF.ShowPopup("BBF_CONFIRM_RELOAD")
                end },
                { key = "removeBronzeTintCastbars", label = L["Castbars"], parent = "removeBronzeTint", onChange = BBF.RefreshBronzeTint },
                { key = "smallerLevelCircle", label = L["Smaller_Level_Circle"], title = L["Smaller_Level_Circle"], desc = L["Tooltip_Smaller_Level_Circle_Desc"] },
            }

            f = CreateFrame("Frame", "BBFClassicFramesWindow", UIParent, "DefaultPanelFlatTemplate")
            f:SetWidth(240)
            f:SetPoint("TOPLEFT", classicFrames.Text, "TOPRIGHT", 10, 10)
            f:SetFrameStrata("FULLSCREEN_DIALOG")
            BBF.TrackPopup(f)
            f:SetFrameLevel(550)
            f:SetIgnoreParentAlpha(true)
            f:SetTitle(L["Classic_Frames"])
            f:EnableMouse(true)
            f:SetMovable(true)
            f:SetClampedToScreen(true)
            f:RegisterForDrag("LeftButton")
            f:SetScript("OnDragStart", function(self) self:StartMoving() end)
            f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)

            f.closeButton = CreateFrame("Button", nil, f, "UIPanelCloseButton")
            f.closeButton:SetFrameLevel((f.TitleContainer or f):GetFrameLevel() + 10)
            f.closeButton:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, 0)
            f.closeButton:SetScript("OnClick", function()
                f:Hide()
            end)

            f.bg = f:CreateTexture(nil, "BACKGROUND")
            f.bg:SetPoint("TOPLEFT", f, "TOPLEFT", 7, -3)
            f.bg:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -3, 3)
            f.bg:SetColorTexture(0.08, 0.08, 0.08, 1)

            f.boxes = {}
            function f.Refresh()
                local db = BetterBlizzFramesDB
                for _, box in ipairs(f.boxes) do
                    box:SetChecked(db[box.entry.key] and true or false)
                    local enabled = not box.entry.parent or db[box.entry.parent]
                    if box.original then
                        enabled = enabled and box.original:IsEnabled()
                    end
                    box:SetEnabled(enabled and true or false)
                    box:SetAlpha(enabled and 1 or 0.5)
                end
            end

            local y = -28
            for _, entry in ipairs(entries) do
                local original
                if not entry.onChange then
                    for _, data in ipairs(checkBoxList) do
                        if data.checkbox.dbKey == entry.key then
                            original = data.checkbox
                            break
                        end
                    end
                end
                if original or entry.onChange then
                    local box = CreateFrame("CheckButton", nil, f, "UICheckButtonTemplate")
                    box:SetSize(26, 26)
                    box:SetPoint("TOPLEFT", f, "TOPLEFT", entry.parent and 34 or 14, y)
                    box.Text:SetText(entry.label)
                    box.entry = entry
                    box.original = original
                    if entry.title then
                        CreateTooltipTwo(box, entry.title, entry.desc)
                    end
                    box:SetScript("OnClick", function(self)
                        if original then
                            original:Click()
                        else
                            BetterBlizzFramesDB[entry.key] = self:GetChecked() and true or false
                            entry.onChange()
                        end
                        f.Refresh()
                    end)
                    table.insert(f.boxes, box)
                    y = y - 24
                end
            end
            f:SetHeight(math.max(-y + 12, 97))

            KeepPopupInSettings(f, BetterBlizzFrames)
            BBF.ClassicFramesWindow = f
        end
        f.Refresh()
        f:Show()
    end
    classicFrames:HookScript("OnClick", function(self)
        BetterBlizzFramesDB.noPortraitModes = false
        if self:GetChecked() and C_AddOns.IsAddOnLoaded("ClassicFrames") then
            C_AddOns.DisableAddOn("ClassicFrames")
        end
        if self:GetChecked() then
            if not BBF.ClassicReloadWindow then
                local box = CreateFrame("Frame")
                box:SetSize(320, 126)
                box:Hide()
                local function SetupBoxes()
                    if not box.classicSettings then
                        BBF.ChangesOnReload = {}
                        box.cfTextures = CreateFrame("CheckButton", nil, box, "UICheckButtonTemplate")
                        box.cfTextures:SetSize(26, 26)
                        CreateTooltipTwo(box.cfTextures, L["Use_Classic_Textures"], L["Tooltip_Use_Classic_Textures_Desc"])
                        box.cfTextures.Text:SetText(L["Classic_Health_Mana_Textures"])

                        box.cfCastbars = CreateFrame("CheckButton", nil, box, "UICheckButtonTemplate")
                        box.cfCastbars:SetSize(26, 26)
                        CreateTooltipTwo(box.cfCastbars, L["Use_Classic_Castbars"], L["Tooltip_Use_Classic_Castbars_Desc"])
                        box.cfCastbars.Text:SetText(L["Castbar_Classic"])

                        box.cfComboPoints = CreateFrame("CheckButton", nil, box, "UICheckButtonTemplate")
                        box.cfComboPoints:SetSize(26, 26)
                        CreateTooltipTwo(box.cfComboPoints, L["Use_Classic_Combo_Points"], L["Tooltip_Use_Classic_Combo_Points_Desc"])
                        box.cfComboPoints.Text:SetText(L["Classic_Combo_Points"])

                        box.cfBronzeTint = CreateFrame("CheckButton", nil, box, "UICheckButtonTemplate")
                        box.cfBronzeTint:SetSize(26, 26)
                        CreateTooltipTwo(box.cfBronzeTint, L["Extra_Bronze_Tints"], L["Tooltip_Extra_Bronze_Tints_Desc"])
                        box.cfBronzeTint.Text:SetText(L["Bronze_Frames"])

                        box.cfHDElite = CreateFrame("CheckButton", nil, box, "UICheckButtonTemplate")
                        box.cfHDElite:SetSize(26, 26)
                        CreateTooltipTwo(box.cfHDElite, L["Classic_Frames_HD_Elite"], L["Tooltip_Classic_Frames_HD_Elite_Desc"])
                        box.cfHDElite.Text:SetText(L["HD_Elite_Dragons"])

                        box.cfHDTextures = CreateFrame("CheckButton", nil, box, "UICheckButtonTemplate")
                        box.cfHDTextures:SetSize(26, 26)
                        CreateTooltipTwo(box.cfHDTextures, L["Classic_Frames_HD_Textures"], L["Tooltip_Classic_Frames_HD_Textures_Desc"])
                        box.cfHDTextures.Text:SetText(L["HD_Textures_By_Mo"])

                        box.cfGrayActionBars = CreateFrame("CheckButton", nil, box, "UICheckButtonTemplate")
                        box.cfGrayActionBars:SetSize(26, 26)
                        CreateTooltipTwo(box.cfGrayActionBars, L["Remove_Bronze_Tint"], L["Tooltip_Remove_Bronze_Tint_Desc"])
                        box.cfGrayActionBars.Text:SetText(L["Gray_ActionBars"])

                        box.cfPvpIcon = CreateFrame("CheckButton", nil, box, "UICheckButtonTemplate")
                        box.cfPvpIcon:SetSize(26, 26)
                        CreateTooltipTwo(box.cfPvpIcon, L["Classic_PvP_Icon"], L["Tooltip_Classic_PvP_Icon_Desc"])
                        box.cfPvpIcon.Text:SetText(L["Classic_PvP_Icon"])

                        local firstClick = BetterBlizzFramesDB.classicFramesClicked == nil
                        BetterBlizzFramesDB.classicFramesClicked = true

                        box.cfCastbars:SetChecked((firstClick and true) or BetterBlizzFramesDB.classicCastbars or false)
                        box.cfComboPoints:SetChecked(BetterBlizzFramesDB.enableLegacyComboPoints and true or false)
                        box.cfTextures:SetChecked(BetterBlizzFramesDB.changeUnitFrameHealthbarTexture or false)
                        box.cfBronzeTint:SetChecked(BetterBlizzFramesDB.classicFramesBronzeTint or false)
                        box.cfHDElite:SetChecked(BetterBlizzFramesDB.classicFramesHDElite or false)
                        box.cfHDTextures:SetChecked(BetterBlizzFramesDB.classicFramesHDTextures or false)
                        box.cfGrayActionBars:SetChecked((BetterBlizzFramesDB.removeBronzeTint and BetterBlizzFramesDB.removeBronzeTintActionBars) or false)
                        box.cfPvpIcon:SetChecked(firstClick or BetterBlizzFramesDB.classicPvpIcon or false)

                        box.classicSettings = true
                    end

                    local function CheckBoxes()
                        local castbarsEnabled = box.cfCastbars:GetChecked()
                        if castbarsEnabled then
                            BBF.ChangesOnReload["classicCastbarsParty"] = castbarsEnabled
                            BBF.ChangesOnReload["classicCastbarsPlayer"] = castbarsEnabled
                            BBF.ChangesOnReload["classicCastbarsPlayerBorder"] = castbarsEnabled
                            BBF.ChangesOnReload["classicCastbars"] = castbarsEnabled
                            BBF.ChangesOnReload["classicCastbarsParty"] = castbarsEnabled
                            BBF.ChangesOnReload["targetToTXPos"] = -1
                            BBF.ChangesOnReload["targetToTYPos"] = 17
                            BBF.ChangesOnReload["focusToTXPos"] = -1
                            BBF.ChangesOnReload["focusToTYPos"] = 17
                            BBF.ChangesOnReload["targetToTScale"] = 0.97
                            BBF.ChangesOnReload["focusToTScale"] = 0.97
                            BBF.ChangesOnReload["targetCastBarXPos"] = 5
                            BBF.ChangesOnReload["focusCastBarXPos"] = 5
                            BBF.ChangesOnReload["targetCastBarWidth"] = 143
                            BBF.ChangesOnReload["focusCastBarWidth"] = 143
                            BBF.ChangesOnReload["playerCastBarWidth"] = 205
                            BBF.ChangesOnReload["playerCastBarHeight"] = 12.5
                        end

                        local comboPointsEnabled = box.cfComboPoints:GetChecked()
                        BBF.ChangesOnReload["comboPointLocation"] = comboPointsEnabled and "1" or nil
                        BBF.ChangesOnReload["enableLegacyComboPoints"] = comboPointsEnabled and true or false
                        BBF.ChangesOnReload["legacyCombosTurnedOff"] = comboPointsEnabled and nil or true
                        BBF.ChangesOnReload["foreverComboPoints"] = (not comboPointsEnabled and BetterBlizzFramesDB.foreverComboPoints) and true or false

                        local statusBarsEnabled = box.cfTextures:GetChecked()
                        BBF.ChangesOnReload["changeUnitFrameHealthbarTexture"] = statusBarsEnabled or false
                        BBF.ChangesOnReload["changeUnitFrameManabarTexture"] = statusBarsEnabled or false
                        BBF.ChangesOnReload["unitFrameHealthbarTexture"] = statusBarsEnabled and "Blizzard" or nil
                        BBF.ChangesOnReload["unitFrameManabarTexture"] = statusBarsEnabled and "Blizzard" or nil
                        BBF.ChangesOnReload["hidePlayerHealthLossAnim"] = statusBarsEnabled and true or nil

                        BBF.ChangesOnReload["classicFramesBronzeTint"] = box.cfBronzeTint:GetChecked() or false
                        BBF.ChangesOnReload["classicFramesHDElite"] = box.cfHDElite:GetChecked() or false
                        BBF.ChangesOnReload["classicFramesHDTextures"] = box.cfHDTextures:GetChecked() or false
                        local grayActionBars = box.cfGrayActionBars:GetChecked() and true or false
                        if grayActionBars then
                            BBF.ChangesOnReload["removeBronzeTint"] = true
                            BBF.ChangesOnReload["removeBronzeTintActionBars"] = true
                        else
                            BBF.ChangesOnReload["removeBronzeTint"] = BetterBlizzFramesDB.removeBronzeTint and BetterBlizzFramesDB.removeBronzeTintCastbars or false
                            BBF.ChangesOnReload["removeBronzeTintActionBars"] = false
                        end
                        BBF.ChangesOnReload["classicPvpIcon"] = box.cfPvpIcon:GetChecked() or false
                    end
                    CheckBoxes()

                    box.cfCastbars:SetScript("OnClick", function()
                        CheckBoxes()
                    end)
                    box.cfComboPoints:SetScript("OnClick", function()
                        CheckBoxes()
                    end)
                    box.cfTextures:SetScript("OnClick", function()
                        CheckBoxes()
                    end)
                    box.cfBronzeTint:SetScript("OnClick", function()
                        CheckBoxes()
                    end)
                    box.cfHDElite:SetScript("OnClick", function()
                        CheckBoxes()
                    end)
                    box.cfHDTextures:SetScript("OnClick", function()
                        CheckBoxes()
                    end)
                    box.cfGrayActionBars:SetScript("OnClick", function()
                        CheckBoxes()
                    end)
                    box.cfPvpIcon:SetScript("OnClick", function()
                        CheckBoxes()
                    end)
                    box.cfCastbars:SetPoint("TOPLEFT", box, "TOPLEFT", 0, 0)
                    box.cfComboPoints:SetPoint("TOPLEFT", box.cfCastbars, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
                    box.cfTextures:SetPoint("TOPLEFT", box.cfComboPoints, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
                    box.cfBronzeTint:SetPoint("TOPLEFT", box.cfTextures, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
                    box.cfHDElite:SetPoint("TOPLEFT", box.cfBronzeTint, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
                    box.cfGrayActionBars:SetPoint("TOPLEFT", box.cfHDElite, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
                    box.cfHDTextures:SetPoint("LEFT", box.cfHDElite.Text, "RIGHT", 10, 0)
                    box.cfPvpIcon:SetPoint("LEFT", box.cfGrayActionBars.Text, "RIGHT", 10, 0)
                end
                BBF.popupBuilders["BBF_CLASSIC_RELOAD"] = function()
                    local statusText = classicFrames:GetChecked() and ("|cff00ff00"..L["True"].."|r") or ("|cffff0000"..L["False"].."|r")
                    SetupBoxes()
                    return {
                        text = string.format(L["Popup_Classic_Frames_Turn"], statusText),
                        width = 380,
                        content = box,
                        buttons = {
                            {
                                text = L["Reload_UI"],
                                onClick = function()
                                    BetterBlizzFramesDB.reopenOptions = true
                                    if BBF.ChangesOnReload then
                                        for key, value in pairs(BBF.ChangesOnReload) do
                                            BetterBlizzFramesDB[key] = value
                                            if key == "comboPointLocation" and value ~= nil and not InCombatLockdown() then
                                                C_CVar.SetCVar("comboPointLocation", value)
                                            end
                                        end
                                    end
                                    C_AddOns.DisableAddOn("ClassicFrames")
                                    ReloadUI()
                                end,
                            },
                            { text = L["No"] },
                        },
                    }
                end
                BBF.ClassicReloadWindow = true
            end
            BBF.ShowPopup("BBF_CLASSIC_RELOAD")
        else
            local db = BetterBlizzFramesDB
            db.classicCastbarsParty = false
            db.classicCastbarsPlayer = false
            db.classicCastbarsPlayerBorder = false
            db.classicCastbars = false
            db.classicCastbarsParty = false
            db.changeUnitFrameHealthbarTexture = false
            db.changeUnitFrameManabarTexture = false
            db.comboPointLocation = nil
            db.targetToTXPos = -1
            db.targetToTYPos = 17
            db.focusToTXPos = -1
            db.focusToTYPos = 17
            db.targetToTScale = 0.97
            db.focusToTScale = 0.97
            db.targetCastBarXPos = 5
            db.focusCastBarXPos = 5
            db.targetCastBarWidth = 143
            db.focusCastBarWidth = 143
            db.playerCastBarWidth = 205
            db.playerCastBarHeight = 12.5
            db.hidePlayerHealthLossAnim = nil
            if not InCombatLockdown() then
                C_CVar.SetCVar("comboPointLocation", "2")
            end
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local noPortraitModes = CreateCheckbox("noPortraitModes", L["No_Portrait"], BetterBlizzFrames)
    noPortraitModes:SetPoint("LEFT", classicFrames.text, "RIGHT", 0, 0)
    CreateTooltipTwo(noPortraitModes, L["No_Portrait"], L["Tooltip_No_Portrait_Desc"] .. "\n\n|cff32f795" .. L["Right_Click_More_Settings"] .. "|r")

    local noPortraitPixelBorder = CreateCheckbox("noPortraitPixelBorder", L["NP_PixelBorder"], BetterBlizzFrames)
    noPortraitPixelBorder:SetPoint("BOTTOMLEFT", noPortraitModes, "TOPRIGHT", -14, -5)
    CreateTooltipTwo(noPortraitPixelBorder, L["No_Portrait_PixelBorder"], L["Tooltip_No_Portrait_PixelBorder_Desc"] .. "\n\n|cff32f795" .. L["Right_Click_More_Settings"] .. "|r")
    noPortraitPixelBorder:HookScript("OnClick", function(self)
        if self:GetChecked() then
            BetterBlizzFramesDB.classicFrames = false
            BetterBlizzFramesDB.noPortraitModes = true
            noPortraitModes:SetChecked(true)
        end
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    noPortraitModes:HookScript("OnClick", function(self)
        if self:GetChecked() then
            BetterBlizzFramesDB.classicFrames = false
        else
            BetterBlizzFramesDB.noPortraitPixelBorder = false
            noPortraitPixelBorder:SetChecked(false)
        end
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    local noPortraitOptionsFrame
    local function OpenNoPortraitOptionsWindow()
        if not noPortraitOptionsFrame then
            noPortraitOptionsFrame = CreateFrame("Frame", "NoPortraitOptionsFrame", UIParent, "DefaultPanelFlatTemplate")
            noPortraitOptionsFrame:SetSize(185, 155)
            noPortraitOptionsFrame:SetPoint("TOP", noPortraitModes, "BOTTOM", 0, -20)
            noPortraitOptionsFrame:SetFrameStrata("FULLSCREEN_DIALOG")
            BBF.TrackPopup(noPortraitOptionsFrame)
            noPortraitOptionsFrame:SetFrameLevel(550)
            noPortraitOptionsFrame:SetIgnoreParentAlpha(true)
            noPortraitOptionsFrame:SetTitle(L["No_Portrait_Options"])
            noPortraitOptionsFrame:EnableMouse(true)
            noPortraitOptionsFrame:SetMovable(true)
            noPortraitOptionsFrame:SetClampedToScreen(true)
            noPortraitOptionsFrame:RegisterForDrag("LeftButton")
            noPortraitOptionsFrame:SetScript("OnDragStart", function(self) self:StartMoving() end)
            noPortraitOptionsFrame:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)

            noPortraitOptionsFrame.closeButton = CreateFrame("Button", nil, noPortraitOptionsFrame, "UIPanelCloseButton")
            noPortraitOptionsFrame.closeButton:SetFrameLevel((noPortraitOptionsFrame.TitleContainer or noPortraitOptionsFrame):GetFrameLevel() + 10)
            noPortraitOptionsFrame.closeButton:SetPoint("TOPRIGHT", noPortraitOptionsFrame, "TOPRIGHT", 0, 0)
            noPortraitOptionsFrame.closeButton:SetScript("OnClick", function()
                noPortraitOptionsFrame:Hide()
            end)

            noPortraitOptionsFrame.bg = noPortraitOptionsFrame:CreateTexture(nil, "BACKGROUND")
            noPortraitOptionsFrame.bg:SetPoint("TOPLEFT", noPortraitOptionsFrame, "TOPLEFT", 7, -3)
            noPortraitOptionsFrame.bg:SetPoint("BOTTOMRIGHT", noPortraitOptionsFrame, "BOTTOMRIGHT", -3, 3)
            noPortraitOptionsFrame.bg:SetColorTexture(0.08, 0.08, 0.08, 1)

            local unitOptions = {
                { key = "noPortraitPlayer", label = L["Player"] },
                { key = "noPortraitTarget", label = L["Target"] },
                { key = "noPortraitFocus", label = L["Focus"] },
                { key = "noPortraitPet", label = L["Pet"] },
                { key = "noPortraitParty", label = L["Party"] },
            }

            local unitLabel = noPortraitOptionsFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
            unitLabel:SetPoint("TOPLEFT", noPortraitOptionsFrame, "TOPLEFT", 18, -58)
            unitLabel:SetText(L["No_Portrait_For"])

            local unitDropdown = CreateFrame("DropdownButton", nil, noPortraitOptionsFrame, "WowStyle1DropdownTemplate")
            unitDropdown:SetWidth(115)
            unitDropdown:SetPoint("LEFT", unitLabel, "RIGHT", 6, 0)
            unitDropdown:SetSelectionText(function()
                local picked = {}
                for _, option in ipairs(unitOptions) do
                    if BetterBlizzFramesDB[option.key] then
                        picked[#picked + 1] = option.label
                    end
                end
                if #picked == #unitOptions then return L["All"] end
                if #picked == 0 then return L["None"] end
                return table.concat(picked, ", ")
            end)
            unitDropdown:SetupMenu(function(_, rootDescription)
                for _, option in ipairs(unitOptions) do
                    rootDescription:CreateCheckbox(option.label, function()
                        return BetterBlizzFramesDB[option.key] and true or false
                    end, function()
                        BetterBlizzFramesDB[option.key] = not BetterBlizzFramesDB[option.key]
                        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
                    end)
                end
            end)
            noPortraitOptionsFrame.unitDropdown = unitDropdown

            if not BetterBlizzFramesDB.noPortraitPixelBorder then
                local foreverBorders = CreateFrame("CheckButton", nil, noPortraitOptionsFrame, "UICheckButtonTemplate")
                foreverBorders:SetSize(24, 24)
                foreverBorders:SetPoint("TOPLEFT", noPortraitOptionsFrame, "TOPLEFT", 14, -82)
                foreverBorders.Text:SetText(L["Forever_Borders"])
                CreateTooltipTwo(foreverBorders, L["Forever_Borders"], L["Tooltip_Forever_Borders"])
                foreverBorders:SetChecked(BetterBlizzFramesDB.noPortraitForeverBorders)
                foreverBorders:SetScript("OnClick", function(self)
                    BetterBlizzFramesDB.noPortraitForeverBorders = self:GetChecked()
                    BBF.ShowPopup("BBF_CONFIRM_RELOAD")
                end)
                noPortraitOptionsFrame.foreverBorders = foreverBorders
            end

            local f = noPortraitOptionsFrame
            local LEFT_X, RIGHT_X = 125, 375
            local function Header(text, x, y)
                local header = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
                header:SetPoint("TOPLEFT", f, "TOPLEFT", x, y)
                header:SetText(text)
                header:SetFont(fontLarge, 14)
                header:SetTextColor(1, 1, 1)
                return header
            end
            local function Divider(x)
                local line = f:CreateTexture(nil, "ARTWORK")
                line:SetColorTexture(1, 1, 1, 0.12)
                line:SetWidth(1)
                line:SetPoint("TOP", f, "TOPLEFT", x, -32)
                line:SetPoint("BOTTOM", f, "BOTTOMLEFT", x, 14)
            end
            local function ResetButton(x, y, onClick)
                local button = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
                button:SetText(L["Reset"])
                button:SetSize(80, 22)
                button:SetPoint("TOP", f, "TOPLEFT", x, y)
                button:SetScript("OnClick", onClick)
                return button
            end

            Header(L["Search_Name_General"], 14, -30)

            local leftSliders = {}
            local contentY = pixel and -76 or -106
            local auraTopY = contentY - 18
            do
                local borderSize = CreateSlider(f, L["Border_Size"], 1, 5, 1, "pixelBorderSize", "Offset", 190)
                borderSize:SetPoint("TOP", f, "TOPLEFT", LEFT_X, contentY - 34)
                leftSliders[#leftSliders + 1] = { borderSize, 1 }
                auraTopY = contentY - 68
            end

            local auraHeader = Header(L["Default_Auras"], 14, auraTopY)
            local auraRows = {
                { "noPortraitAuraTargetXPos", L["Target"] .. " X" },
                { "noPortraitAuraTargetYPos", L["Target"] .. " Y" },
                { "noPortraitAuraFocusXPos", L["Focus"] .. " X" },
                { "noPortraitAuraFocusYPos", L["Focus"] .. " Y" },
            }
            local auraSliders = {}
            local function ShowAuraNote(owner)
                if not BetterBlizzFramesDB.playerAuraFiltering then return end
                GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
                GameTooltip_SetTitle(GameTooltip, L["Default_Auras"])
                GameTooltip:AddLine(string.format(L["Tooltip_Default_Aura_Positions_Locked"], L["Module_Name_Auras"]), 1, 0.67, 0, true)
                GameTooltip:Show()
            end
            local auraHeaderHit = CreateFrame("Frame", nil, f)
            auraHeaderHit:SetAllPoints(auraHeader)
            auraHeaderHit:SetScript("OnEnter", ShowAuraNote)
            auraHeaderHit:SetScript("OnLeave", GameTooltip_Hide)
            local lastAuraY
            for row, info in ipairs(auraRows) do
                local slider = CreateSlider(f, info[2], -100, 100, 0.5, info[1], "Offset", 190)
                lastAuraY = auraTopY - 34 - (row - 1) * 37
                slider:SetPoint("TOP", f, "TOPLEFT", LEFT_X, lastAuraY)
                if slider.SetMotionScriptsWhileDisabled then slider:SetMotionScriptsWhileDisabled(true) end
                slider:HookScript("OnEnter", ShowAuraNote)
                slider:HookScript("OnLeave", GameTooltip_Hide)
                auraSliders[#auraSliders + 1] = slider
                leftSliders[#leftSliders + 1] = { slider, 0 }
            end
            local function UpdateAuraLock()
                local db = BetterBlizzFramesDB
                local locked = (db.noPortraitSkipAuraAdjust or db.playerAuraFiltering) and true or false
                auraHeader:SetAlpha(locked and 0.5 or 1)
                for _, slider in ipairs(auraSliders) do
                    if locked then slider:Disable() else slider:Enable() end
                    slider:SetAlpha(locked and 0.5 or 1)
                    slider.bbfLocked = locked
                end
            end
            UpdateAuraLock()
            f:HookScript("OnShow", UpdateAuraLock)
            local leftResetY = lastAuraY - 34
            ResetButton(LEFT_X, leftResetY, function()
                for _, entry in ipairs(leftSliders) do
                    if not entry[1].bbfLocked then
                        entry[1]:SetValue(entry[2])
                    end
                end
            end)
            local height = -leftResetY + 22 + 16

            do
                Divider(250)
                Header(L["Pixel_Border"], 262, -30)

                local groups = {
                    { key = "Main", label = L["Pixel_Border_Main"] },
                    { key = "ToT", label = L["Target_of_Target"] },
                    { key = "Pet", label = L["Pet"] },
                    { key = "Party", label = L["Party"] },
                }
                local selected = "Main"
                local sets = {}
                local separateCheckbox
                local RefreshHideMana

                local function Separate()
                    return BetterBlizzFramesDB["pixelBorder" .. selected .. "SeparateWidth"] and true or false
                end

                local function ShowSet()
                    local separate = Separate()
                    for key, set in pairs(sets) do
                        for _, slider in ipairs(set) do
                            local shown = key == selected
                            if slider.bbfLinkedOnly then shown = shown and not separate end
                            if slider.bbfSeparateOnly then shown = shown and separate end
                            slider:SetShown(shown)
                        end
                    end
                    separateCheckbox:SetChecked(separate)
                    if RefreshHideMana then RefreshHideMana() end
                end

                local groupDropdown = CreateLegacySizedDropdown(f, 150)
                groupDropdown:SetPoint("TOP", f, "TOPLEFT", RIGHT_X, -50)
                groupDropdown:SetupMenu(function(_, rootDescription)
                    for _, group in ipairs(groups) do
                        rootDescription:CreateRadio(group.label, function()
                            return selected == group.key
                        end, function()
                            selected = group.key
                            ShowSet()
                        end)
                    end
                end)

                separateCheckbox = CreateFrame("CheckButton", nil, f, "UICheckButtonTemplate")
                separateCheckbox:SetSize(24, 24)
                separateCheckbox:SetPoint("TOPLEFT", groupDropdown, "BOTTOMLEFT", 12, -2)
                separateCheckbox.Text:SetText(L["Separate_Width"])
                separateCheckbox:SetScript("OnClick", function(self)
                    BetterBlizzFramesDB["pixelBorder" .. selected .. "SeparateWidth"] = self:GetChecked() and true or false
                    ShowSet()
                    BBF.UpdatePixelBorderLayout()
                end)

                local hideManaRows = {
                    { "hideUnitFramePlayerMana", L["Player"], "Hide_Player_Mana", "Tooltip_Hide_Player_Manabar_Desc" },
                    { "hideUnitFrameTargetMana", L["Target"], "Hide_Target_Mana", "Tooltip_Hide_Target_Manabar_Desc" },
                    { "hideUnitFrameFocusMana", L["Focus"], "Hide_Focus_Mana", "Tooltip_Hide_Focus_Manabar_Desc" },
                    { "hideUnitFrameTotMana", L["Target_of_Target"], "Hide_ToT_Mana", "Tooltip_Hide_ToT_Mana" },
                    { "hideUnitFramePetMana", L["Pet"], "Hide_Pet_Mana", "Tooltip_Hide_Pet_Mana" },
                    { "hideDefaultPartyFramesMana", L["Party"], "Hide_Party_Mana", "Tooltip_Hide_Default_PartyFrames_Mana_Desc" },
                }
                local hideManaLabel = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
                hideManaLabel:SetPoint("TOPLEFT", separateCheckbox, "BOTTOMLEFT", 4, -6)
                hideManaLabel:SetText(L["Hide_Mana_On"])
                local hideManaDropdown = CreateFrame("DropdownButton", nil, f, "WowStyle1DropdownTemplate")
                hideManaDropdown:SetWidth(115)
                hideManaDropdown:SetScale(0.7)
                hideManaDropdown:SetPoint("LEFT", hideManaLabel, "RIGHT", 5, 0)
                hideManaDropdown:SetSelectionText(function()
                    local picked = {}
                    for _, row in ipairs(hideManaRows) do
                        if BetterBlizzFramesDB[row[1]] then
                            picked[#picked + 1] = row[2]
                        end
                    end
                    if #picked == #hideManaRows then return L["All"] end
                    if #picked == 0 then return L["None"] end
                    return table.concat(picked, ", ")
                end)
                hideManaDropdown:SetupMenu(function(_, rootDescription)
                    for _, row in ipairs(hideManaRows) do
                        local checkbox = rootDescription:CreateCheckbox(row[2], function()
                            return BetterBlizzFramesDB[row[1]] and true or false
                        end, function()
                            local real = checkboxByOption[row[1]]
                            if real then
                                real:SetChecked(BetterBlizzFramesDB[row[1]] and true or false)
                                real:Click()
                            else
                                BetterBlizzFramesDB[row[1]] = not BetterBlizzFramesDB[row[1]]
                            end
                        end)
                        checkbox:SetTooltip(function(tooltip)
                            GameTooltip_SetTitle(tooltip, L[row[3]], NORMAL_FONT_COLOR)
                            GameTooltip_AddHighlightLine(tooltip, L[row[4]], true)
                        end)
                    end
                end)
                RefreshHideMana = function()
                    hideManaDropdown:GenerateMenu()
                end
                f:HookScript("OnShow", RefreshHideMana)
                local sliderTop = -76

                local sliderRows = {
                    { "HealthWidth", L["Width"], 30, 200, linkedOnly = true },
                    { "HealthWidth", L["Health_Width"], 30, 200, separateOnly = true },
                    { "HealthHeight", L["Health_Height"], 4, 40 },
                    { "ManaHeight", L["Mana_Height"], 2, 30 },
                    { "ManaX", L["Mana_X"], -50, 50 },
                    { "ManaY", L["Mana_Y"], -50, 50 },
                    { "ManaWidth", L["Mana_Width"], 30, 200, separateOnly = true },
                }
                local rowOf = { HealthWidth = 1, HealthHeight = 2, ManaHeight = 3, ManaX = 4, ManaY = 5, ManaWidth = 6 }
                for _, group in ipairs(groups) do
                    sets[group.key] = {}
                    for _, info in ipairs(sliderRows) do
                        local slider = CreateSlider(f, info[2], info[3], info[4], 0.5, "pixelBorder" .. group.key .. info[1], "Offset", 190)
                        slider:SetPoint("TOP", groupDropdown, "BOTTOM", 0, sliderTop - (rowOf[info[1]] - 1) * 37)
                        slider.bbfPixelKey = info[1]
                        slider.bbfLinkedOnly = info.linkedOnly
                        slider.bbfSeparateOnly = info.separateOnly
                        table.insert(sets[group.key], slider)
                    end
                end

                ShowSet()

                local rightResetY = -50 - 32 + sliderTop - 5 * 37 - 34
                ResetButton(RIGHT_X, rightResetY, function()
                    local defaults = BBF.PixelBorderDefaults[selected]
                    BetterBlizzFramesDB["pixelBorder" .. selected .. "SeparateWidth"] = defaults.SeparateWidth
                    for _, slider in ipairs(sets[selected]) do
                        local key = slider.bbfPixelKey
                        if key then
                            slider:SetValue(defaults[key])
                        end
                    end
                    ShowSet()
                    BBF.UpdatePixelBorderLayout()
                end)
                f:SetSize(500, math.max(height, -rightResetY + 22 + 16))
            end
            noPortraitOptionsFrame:Show()
        else
            if noPortraitOptionsFrame:IsShown() then
                noPortraitOptionsFrame:Hide()
            else
                noPortraitOptionsFrame.unitDropdown:GenerateMenu()
                if noPortraitOptionsFrame.foreverBorders then
                    noPortraitOptionsFrame.foreverBorders:SetChecked(BetterBlizzFramesDB.noPortraitForeverBorders)
                end
                noPortraitOptionsFrame:Show()
            end
        end
    end

    noPortraitModes:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            OpenNoPortraitOptionsWindow()
        end
    end)
    noPortraitModes.searchPopup = true

    noPortraitPixelBorder:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            OpenNoPortraitOptionsWindow()
        end
    end)
    noPortraitPixelBorder.searchPopup = true

    local bbfBigHealthbars = CreateCheckbox("bigHealthbars", L["Big_Healthbars"], BetterBlizzFrames, nil, function()
        BBF.UpdateBigPlayerHealthbar()
        BBF.UpdateBigHealthbars()
        BBF.UpdateTotFrameTexture()
        BBF.UpdatePetFrameTexture()
        BBF.UpdateDefaultPetBars()
        BBF.UpdateClassicHiddenMana()
        BBF.ApplyNameLayouts()
        local db = BetterBlizzFramesDB
        if not db.classicFrames and not db.changeUnitFrameHealthbarTexture then
            if db.bigHealthbars then
                BBF.UpdateCustomTextures()
            else
                BBF.ShowPopup("BBF_CONFIRM_RELOAD")
            end
        end
        if (db.noPortraitModes or db.classicFrames) and (db.bigHealthbarToT or db.bigHealthbarParty) then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)
    bbfBigHealthbars:SetPoint("TOPLEFT", classicFrames, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(bbfBigHealthbars, L["Big_Healthbars"], L["Tooltip_Big_Healthbars_Desc"])

    local function UpdateNameInside()
        if not BetterBlizzFramesDB.bigHealthbars then return end
        BBF.UpdateBigPlayerHealthbar()
        BBF.HealthbarMirrors()
        BBF.PlaceTotStatusTexts()
        BBF.PlacePetHealthTexts()
        BBF.RefreshNameLayouts()
        BBF.RefreshStatusTexts()
    end

    local bigHealthbarFrames = {
        { key = "Player", label = L["Player"], mana = { "hideUnitFramePlayerMana", "Hide_PlayerFrame_Mana", "Tooltip_Hide_Player_Manabar_Desc" } },
        { key = "Target", label = L["Target"], mana = { "hideUnitFrameTargetMana", "Hide_TargetFrame_Mana", "Tooltip_Hide_Target_Manabar_Desc" } },
        { key = "Focus", label = L["Focus"], mana = { "hideUnitFrameFocusMana", "Hide_FocusFrame_Mana", "Tooltip_Hide_Focus_Manabar_Desc" } },
        { key = "ToT", label = L["Target_of_Target"], mana = { "hideUnitFrameTotMana", "Hide_ToT_Mana", "Tooltip_Hide_ToT_Mana" } },
        { key = "Party", label = L["Party"], mana = { "hideDefaultPartyFramesMana", "Hide_Default_PartyFrames_Mana", "Tooltip_Hide_Default_PartyFrames_Mana_Desc" } },
        { key = "Pet", label = L["Pet"], mana = { "hideUnitFramePetMana", "Hide_PetFrame_Mana", "Tooltip_Hide_Pet_Mana" } },
    }
    local noPortraitUnit = { Player = "player", Target = "target", Focus = "focus", ToT = "target", Pet = "pet" }
    local function NoPortraitLocksExtraLarge(key)
        local db = BetterBlizzFramesDB
        if db.classicFrames or db.noPortraitPixelBorder then return false end
        if key == "Party" then return BBF.HasNoPortrait("party") and true or false end
        if key == "ToT" then return BBF.HasNoPortrait("target") or BBF.HasNoPortrait("focus") end
        return BBF.HasNoPortrait(noPortraitUnit[key]) and true or false
    end
    local bigHealthbarOptions = {}
    for _, frame in ipairs(bigHealthbarFrames) do
        local frameKey = "bigHealthbar" .. frame.key
        table.insert(bigHealthbarOptions, { key = frameKey, label = frame.label })
        table.insert(bigHealthbarOptions, {
            key = "bigHealthbarExtraLarge" .. frame.key,
            searchParentKey = frameKey,
            label = L["Extra_Large"],
            tooltipTitle = frame.label .. ": " .. L["Extra_Large"],
            tooltip = L["Tooltip_Big_Healthbar_Extra_Large"],
            tooltipExtra = function()
                local db = BetterBlizzFramesDB
                local setting = (db.classicFrames and L["Classic_Frames"])
                    or (NoPortraitLocksExtraLarge(frame.key) and L["No_Portrait"])
                if not setting then return end
                return "\n|cffffaa00" .. string.format(L["Tooltip_Smaller_Level_Circle_Classic_Note"], setting, setting) .. "|r"
            end,
            enabled = function()
                local db = BetterBlizzFramesDB
                if db.classicFrames then return false end
                if NoPortraitLocksExtraLarge(frame.key) then return false end
                return db[frameKey] and true or false
            end,
        })
        table.insert(bigHealthbarOptions, { key = frame.mana[1], label = L["Hide_Mana"], tooltipTitle = L[frame.mana[2]], tooltip = L[frame.mana[3]], proxy = true })
    end
    for _ = 1, 3 do
        table.insert(bigHealthbarOptions, { spacer = true })
    end
    table.insert(bigHealthbarOptions, { key = "biggerHealthbarsNameInside", label = L["Name_Inside"], tooltip = L["Tooltip_Name_Inside_Desc"], onChange = UpdateNameInside })

    bbfBigHealthbars.frameOptions = CreateMultiSelectDropdown(L["Big_Healthbar_Options"], BetterBlizzFrames, bigHealthbarOptions, 115, function(key, value)
        local db = BetterBlizzFramesDB
        if key == "biggerHealthbarsNameInside" then return end
        if key:find("^bigHealthbarExtraLarge") then
            if not db.bigHealthbars then return end
            if InCombatLockdown() then
                BBF.ShowPopup("BBF_CONFIRM_RELOAD")
                return
            end
            BBF.UpdateBigPlayerHealthbar()
            BBF.HealthbarMirrors()
            BBF.UpdateTotFrameTexture()
            BBF.UpdatePetFrameTexture()
            BBF.UpdateDefaultPetBars()
            BBF.RefreshNameLayouts()
            return
        end
        if key == "bigHealthbarPlayer" then
            BBF.UpdateBigPlayerHealthbar()
        elseif key == "bigHealthbarToT" or key == "bigHealthbarParty" then
            BBF.UpdateTotFrameTexture()
        elseif key == "bigHealthbarPet" then
            BBF.UpdatePetFrameTexture()
            BBF.UpdateDefaultPetBars()
            BBF.UpdateClassicHiddenMana()
            BBF.UpdateNoPortraitManaVisibility()
        else
            BBF.UpdateBigHealthbars()
        end
        if db.bigHealthbars and not db.classicFrames and not db.changeUnitFrameHealthbarTexture then
            if value then
                BBF.UpdateCustomTextures()
            else
                BBF.ShowPopup("BBF_CONFIRM_RELOAD")
            end
        end
        if db.bigHealthbars and (key == "bigHealthbarToT" or key == "bigHealthbarParty") and (db.noPortraitModes or db.classicFrames) then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
        BBF.RefreshNameLayouts()
    end, function(rootDescription)
        rootDescription:SetGridMode(MenuConstants.HorizontalGridDirection, 3, 0)
    end)
    bbfBigHealthbars.frameOptions.searchParentKey = "bigHealthbars"
    bbfBigHealthbars.frameOptions.searchExtraTerms = { L["Big_Healthbars"] }
    bbfBigHealthbars.frameOptions:SetPoint("LEFT", bbfBigHealthbars.text, "RIGHT", 5, 0)
    bbfBigHealthbars.frameOptions:SetScale(0.7)
    CreateTooltipTwo(bbfBigHealthbars.frameOptions, L["Big_Healthbar_Options"], L["Tooltip_Big_Healthbar_Frames"])

    bbfBigHealthbars.UpdateFrameOptions = function()
        local enabled = bbfBigHealthbars:GetChecked() and bbfBigHealthbars:IsEnabled() and true or false
        bbfBigHealthbars.frameOptions:SetEnabled(enabled)
        bbfBigHealthbars.frameOptions:SetAlpha(enabled and 1 or 0.5)
    end
    bbfBigHealthbars:HookScript("OnClick", bbfBigHealthbars.UpdateFrameOptions)
    bbfBigHealthbars.UpdateFrameOptions()

    local bigHealthbarLock = CreateFrame("Frame", nil, bbfBigHealthbars)
    bigHealthbarLock:SetPoint("TOPLEFT", bbfBigHealthbars, "TOPLEFT")
    bigHealthbarLock:SetPoint("BOTTOMRIGHT", bbfBigHealthbars.Text, "BOTTOMRIGHT")
    bigHealthbarLock:SetFrameLevel(bbfBigHealthbars:GetFrameLevel() + 5)
    bigHealthbarLock:EnableMouse(true)
    bigHealthbarLock:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip_SetTitle(GameTooltip, L["Big_Healthbars"], NORMAL_FONT_COLOR)
        GameTooltip:AddLine("|cffffaa00" .. (BBF.ClassicStyleAddon() and BBF.ClassicStyleAddonNote() or L["Tooltip_Big_Healthbar_Pixel_Border_Locked"]) .. "|r", 1, 1, 1, true)
        GameTooltip:Show()
    end)
    bigHealthbarLock:SetScript("OnLeave", GameTooltip_Hide)
    bbfBigHealthbars.UpdatePixelBorderLock = function()
        local locked = (BetterBlizzFramesDB.noPortraitPixelBorder or BBF.ClassicStyleAddon()) and true or false
        bbfBigHealthbars:SetEnabled(not locked)
        bbfBigHealthbars:SetAlpha(locked and 0.5 or 1)
        bigHealthbarLock:SetShown(locked)
        bbfBigHealthbars.UpdateFrameOptions()
    end
    noPortraitPixelBorder:HookScript("OnClick", bbfBigHealthbars.UpdatePixelBorderLock)
    noPortraitModes:HookScript("OnClick", bbfBigHealthbars.UpdatePixelBorderLock)
    bbfBigHealthbars.UpdatePixelBorderLock()

    local removeNameBorder = CreateCheckbox("removeNameBorder", L["Remove_Name_Border"], BetterBlizzFrames, nil, BBF.UpdateNameBorder)
    removeNameBorder:SetPoint("TOPLEFT", bbfBigHealthbars, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(removeNameBorder, L["Remove_Name_Border"], L["Tooltip_Remove_Name_Border_Desc"] .. "\n\n|cff32f795" .. L["Right_Click_To_Open_Options"] .. "|r", L["Tooltip_Remove_Name_Border_Style_Note"])
    removeNameBorder:SetMotionScriptsWhileDisabled(true)

    local nameBorderPopup = CreateSettingsPopup("BBFRemoveNameBorderWindow", L["Remove_Name_Border"], 200, 86)
    removeNameBorder:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            ShowSettingsPopup(nameBorderPopup, self)
        end
    end)
    popupOwners[nameBorderPopup] = removeNameBorder

    removeNameBorder.frameOptions = CreateMultiSelectDropdown(L["Remove_Name_Border_Frames"], nameBorderPopup, {
        { key = "removeNameBorderPlayer", label = L["Player"] },
        { key = "removeNameBorderTarget", label = L["Target"] },
        { key = "removeNameBorderFocus", label = L["Focus"] },
        { key = "removeNameBorderToT", label = L["Target_of_Target"] },
        { key = "removeNameBorderParty", label = L["Party"] },
        { key = "removeNameBorderPet", label = L["Pet"] },
    }, 160, function()
        BBF.UpdateNameBorder()
    end)
    removeNameBorder.frameOptions.searchParentKey = "removeNameBorder"
    removeNameBorder.frameOptions.searchExtraTerms = { L["Remove_Name_Border"] }
    removeNameBorder.frameOptions:SetPoint("TOP", nameBorderPopup, "TOP", 2, -36)
    CreateTooltipTwo(removeNameBorder.frameOptions, L["Remove_Name_Border_Frames"], L["Tooltip_Remove_Name_Border_Frames"])

    removeNameBorder.UpdateFrameOptions = function()
        local enabled = removeNameBorder:GetChecked() and removeNameBorder:IsEnabled() and true or false
        removeNameBorder.frameOptions:SetEnabled(enabled)
        removeNameBorder.frameOptions:SetAlpha(enabled and 1 or 0.5)
    end
    removeNameBorder:HookScript("OnClick", removeNameBorder.UpdateFrameOptions)
    removeNameBorder.UpdateFrameOptions()

    ;(function()
        local retailTextures = CreateCheckbox("retailTextures", L["Retail_Textures"], BetterBlizzFrames)
        retailTextures:SetPoint("TOPLEFT", classicFrames, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
        bbfBigHealthbars:ClearAllPoints()
        bbfBigHealthbars:SetPoint("TOPLEFT", retailTextures, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
        CreateTooltipTwo(retailTextures, L["Retail_Textures"], L["Tooltip_Retail_Textures_Desc"])
        retailTextures.searchExtraTerms = { L["Symmetrical_PlayerFrame"], L["Mirror_TargetFrame"], L["Prepatch_Textures"], "bronze" }
        retailTextures:SetMotionScriptsWhileDisabled(true)

        local styleGroups = {
            { name = L["Classic_Frames"], boxes = { { classicFrames, "classicFrames" } } },
            { name = L["No_Portrait"], boxes = { { noPortraitModes, "noPortraitModes" }, { noPortraitPixelBorder, "noPortraitPixelBorder" } } },
            { name = L["Retail_Textures"], boxes = { { retailTextures, "retailTextures" } } },
        }

        local function UpdateBlockers()
            local db = BetterBlizzFramesDB
            BBF.UpdateFrameStyleBlockers(styleGroups)
            if db.classicFrames or db.noPortraitModes or db.noPortraitPixelBorder then
                DisableElement(removeNameBorder)
            else
                EnableElement(removeNameBorder)
            end
            removeNameBorder.UpdateFrameOptions()
            local enabled = db.retailTextures and not db.classicFrames and not BBF.ClassicStyleAddon() and true or false
            retailTextures.textureOptions:SetEnabled(enabled)
            retailTextures.textureOptions:SetAlpha(enabled and 1 or 0.5)
        end

        retailTextures.textureOptions = CreateMultiSelectDropdown(L["Texture_Options"], BetterBlizzFrames, {
            { key = "symmetricPlayerFrame", label = L["Symmetrical_PlayerFrame"], tooltip = L["Tooltip_Symmetrical_PlayerFrame_Desc"], onChange = function()
                BBF.ShowPopup("BBF_CONFIRM_RELOAD")
            end },
            { key = "retailTexturesPrepatch", label = L["Prepatch_Textures"], tooltip = L["Tooltip_Prepatch_Textures_Desc"], onChange = function()
                BBF.RefreshRetailArt()
            end },
            { key = "hideUnitFrameShadow", label = L["Hide_Shadow"], tooltip = L["Tooltip_Hide_Shadow_Desc"], onChange = function()
                BBF.RefreshRetailArt()
            end },
        }, 130)
        retailTextures.textureOptions.searchParentKey = "retailTextures"
        retailTextures.textureOptions.searchExtraTerms = { L["Retail_Textures"] }
        retailTextures.textureOptions:SetPoint("LEFT", retailTextures.text, "RIGHT", 5, 0)
        retailTextures.textureOptions:SetScale(0.7)

        retailTextures:HookScript("OnClick", function(self)
            if self:GetChecked() then
                BBF.ApplyRetailTextures()
            else
                BBF.ShowPopup("BBF_CONFIRM_RELOAD")
            end
            UpdateBlockers()
        end)
        classicFrames:HookScript("OnClick", UpdateBlockers)
        noPortraitModes:HookScript("OnClick", UpdateBlockers)
        noPortraitPixelBorder:HookScript("OnClick", UpdateBlockers)
        UpdateBlockers()
    end)()

    local classColorFrames = CreateCheckbox("classColorFrames", L["Class_Color_Health"], BetterBlizzFrames)
    classColorFrames:SetPoint("TOPLEFT", removeNameBorder, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    classColorFrames:HookScript("OnClick", function(self)
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        else
            BBF.FixHealthConflictsOnToggle()
        end
    end)

    classColorFrames:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            if IsShiftKeyDown() and not IsControlKeyDown() then
                if not BetterBlizzFramesDB.classColorFramesSkipFriendly then
                    BetterBlizzFramesDB.classColorFramesSkipFriendly = true
                else
                    BetterBlizzFramesDB.classColorFramesSkipFriendly = nil
                end
            elseif IsControlKeyDown() and not IsShiftKeyDown() then
                if not BetterBlizzFramesDB.classColorFramesSkipPlayer then
                    BetterBlizzFramesDB.classColorFramesSkipPlayer = true
                else
                    BetterBlizzFramesDB.classColorFramesSkipPlayer = nil
                end
            end
            if BetterBlizzFramesDB.classColorFramesSkipPlayer then
                if PlayerFrame and PlayerFrame.healthbar then
                    BBF.ShowHealthGreen(PlayerFrame.healthbar)
                end
                if CfPlayerFrame and CfPlayerFrame.HealthBar then
                    BBF.updateFrameColorToggleVer(CfPlayerFrame.HealthBar, "player")
                end
            else
                if PlayerFrame and PlayerFrame.healthbar then
                    BBF.updateFrameColorToggleVer(PlayerFrame.healthbar, "player")
                end
                if CfPlayerFrame and CfPlayerFrame.HealthBar then
                    BBF.updateFrameColorToggleVer(CfPlayerFrame.HealthBar, "player")
                end
            end
            if GameTooltip:IsShown() and GameTooltip:GetOwner() == self then
                self:GetScript("OnEnter")(self)
            end
            BBF.UpdateFrames()
        end
    end)

    classColorFrames:HookScript("OnClick", function (self)
        local function UpdateCVar()
            if not InCombatLockdown() then
                if BetterBlizzFramesDB.classColorFrames then
                    SetCVar("raidFramesDisplayClassColor", 1)
                end
            else
                C_Timer.After(1, function()
                    UpdateCVar()
                end)
            end
        end
        UpdateCVar()
        BBF.UpdateFrames()
    end)
    CreateTooltipTwo(classColorFrames, L["Tooltip_Class_Color_Healthbars_Title"], L["Tooltip_Class_Color_Frames_Desc"])

    local customHealthbarColors = CreateCheckbox("customHealthbarColors", L["Custom_Color_Health_Mana"], BetterBlizzFrames)
    customHealthbarColors:SetPoint("TOPLEFT", classColorFrames, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(customHealthbarColors, L["Custom_Colors"], L["Tooltip_Custom_Colors_Desc"])
    customHealthbarColors:HookScript("OnClick", function(self)
        BBF.UpdateFrames()
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        else
            BBF.FixHealthConflictsOnToggle()
        end
    end)

    customHealthbarColors.extendedSettings = CreateFrame("Frame", nil, BetterBlizzFrames, "DefaultPanelFlatTemplate")
    KeepPopupInSettings(customHealthbarColors.extendedSettings, BetterBlizzFrames, nil, customHealthbarColors)
    customHealthbarColors.extendedSettings:SetSize(345, 560)
    customHealthbarColors.extendedSettings:SetPoint("TOPLEFT", classColorFrames, "BOTTOMLEFT", 0, -10)
    customHealthbarColors.extendedSettings:SetFrameLevel(550)
    customHealthbarColors.extendedSettings:SetIgnoreParentAlpha(true)
    customHealthbarColors.extendedSettings:Hide()
    customHealthbarColors.extendedSettings:SetTitle(L["Custom_Health_Colors"])
    customHealthbarColors.extendedSettings:EnableMouse(true)
    customHealthbarColors.extendedSettings:SetMovable(true)
    customHealthbarColors.extendedSettings:SetClampedToScreen(true)
    customHealthbarColors.extendedSettings:RegisterForDrag("LeftButton")
    customHealthbarColors.extendedSettings:SetScript("OnDragStart", function(self) self:StartMoving() end)
    customHealthbarColors.extendedSettings:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)

    customHealthbarColors.closeButton = CreateFrame("Button", nil, customHealthbarColors.extendedSettings, "UIPanelCloseButton")
    customHealthbarColors.closeButton:SetFrameLevel((customHealthbarColors.extendedSettings.TitleContainer or customHealthbarColors.extendedSettings):GetFrameLevel() + 10)
    customHealthbarColors.closeButton:SetPoint("TOPRIGHT", customHealthbarColors.extendedSettings, "TOPRIGHT", 0, 0)
    customHealthbarColors.closeButton:SetScript("OnClick", function()
        customHealthbarColors.extendedSettings:Hide()
        BetterBlizzFrames:SetAlpha(1)
    end)

    customHealthbarColors.bg = customHealthbarColors.extendedSettings:CreateTexture(nil, "BACKGROUND")
    customHealthbarColors.bg:SetPoint("TOPLEFT", customHealthbarColors.extendedSettings, "TOPLEFT", 7, -3)
    customHealthbarColors.bg:SetPoint("BOTTOMRIGHT", customHealthbarColors.extendedSettings, "BOTTOMRIGHT", -3, 3)
    customHealthbarColors.bg:SetColorTexture(0.08, 0.08, 0.08, 1)

    customHealthbarColors:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            if IsShiftKeyDown() and not IsControlKeyDown() then
                if not BetterBlizzFramesDB.classColorFramesSkipFriendly then
                    BetterBlizzFramesDB.classColorFramesSkipFriendly = true
                else
                    BetterBlizzFramesDB.classColorFramesSkipFriendly = nil
                end
                BBF.UpdateFrames()
            elseif IsControlKeyDown() and not IsShiftKeyDown() then
                if not BetterBlizzFramesDB.classColorFramesSkipPlayer then
                    BetterBlizzFramesDB.classColorFramesSkipPlayer = true
                else
                    BetterBlizzFramesDB.classColorFramesSkipPlayer = nil
                end
                if BetterBlizzFramesDB.classColorFramesSkipPlayer then
                    if PlayerFrame and PlayerFrame.healthbar then
                        BBF.ShowHealthGreen(PlayerFrame.healthbar)
                    end
                    if CfPlayerFrame and CfPlayerFrame.HealthBar then
                        BBF.updateFrameColorToggleVer(CfPlayerFrame.HealthBar, "player")
                    end
                else
                    if PlayerFrame and PlayerFrame.healthbar then
                        BBF.updateFrameColorToggleVer(PlayerFrame.healthbar, "player")
                    end
                    if CfPlayerFrame and CfPlayerFrame.HealthBar then
                        BBF.updateFrameColorToggleVer(CfPlayerFrame.HealthBar, "player")
                    end
                end
            elseif not IsShiftKeyDown() and not IsControlKeyDown() then
                customHealthbarColors.extendedSettings:SetShown(not customHealthbarColors.extendedSettings:IsShown())
                BetterBlizzFrames:SetAlpha(customHealthbarColors.extendedSettings:IsShown() and 0.5 or 1)
            end
        end
    end)

    local clrFx = customHealthbarColors.extendedSettings
    clrFx.customColorsHeader = clrFx:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    clrFx.customColorsHeader:SetPoint("TOPLEFT", clrFx, "TOPLEFT", 11, -28)
    clrFx.customColorsHeader:SetText(L["Custom_Colors"])
    clrFx.customColorsHeader:SetFont(fontLarge, 14)
    clrFx.customColorsHeader:SetTextColor(1, 1, 1)

    clrFx.customColorsUnitFrames = CreateCheckbox("customColorsUnitFrames", L["Enable_On_UnitFrames"], clrFx)
    clrFx.customColorsUnitFrames:SetPoint("TOPLEFT", clrFx.customColorsHeader, "BOTTOMLEFT", 0, -1)
    CreateTooltipTwo(clrFx.customColorsUnitFrames, L["Enable_On_UnitFrames"], L["Tooltip_Enable_On_UnitFrames_Desc"])
    clrFx.customColorsUnitFrames:HookScript("OnClick", function(self)
        BBF.UpdateFrames()
    end)

    clrFx.customColorsUnitFramesNames = CreateCheckbox("customColorsUnitFramesNames", L["Enable_On_UnitFrames_Names"], clrFx)
    clrFx.customColorsUnitFramesNames:SetPoint("LEFT", clrFx.customColorsUnitFrames.text, "RIGHT", 2, 0)
    CreateTooltipTwo(clrFx.customColorsUnitFramesNames, L["Enable_On_UnitFrames_Names"], L["Tooltip_Enable_On_UnitFrames_Names_Desc"])
    clrFx.customColorsUnitFramesNames:HookScript("OnClick", function(self)
        BBF.UpdateFrames()
        BBF.AllNameChanges()
    end)

    clrFx.customColorsRaidFrames = CreateCheckbox("customColorsRaidFrames", L["Enable_On_Raid_Party_Frames"], clrFx)
    clrFx.customColorsRaidFrames:SetPoint("TOPLEFT", clrFx.customColorsUnitFrames, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(clrFx.customColorsRaidFrames, L["Enable_On_Raid_Party_Frames"], L["Tooltip_Enable_On_Raid_Party_Frames_Desc"])
    clrFx.customColorsRaidFrames:HookScript("OnClick", function(self)
        BBF.UpdateFrames()
    end)

    clrFx.customColorsRaidFramesNames = CreateCheckbox("customColorsRaidFramesNames", L["Enable_On_Raid_Party_Names"], clrFx)
    clrFx.customColorsRaidFramesNames:SetPoint("LEFT", clrFx.customColorsRaidFrames.text, "RIGHT", 2, 0)
    CreateTooltipTwo(clrFx.customColorsRaidFramesNames, L["Enable_On_Raid_Party_Names"], L["Tooltip_Enable_On_Raid_Party_Names_Desc"])
    clrFx.customColorsRaidFramesNames:HookScript("OnClick", function(self)
        BBF.UpdateFrames()
        BBF.AllNameChanges()
    end)

    clrFx.reactionColorsSeparator = clrFx:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    clrFx.reactionColorsSeparator:SetPoint("TOPLEFT", clrFx.customColorsRaidFrames, "BOTTOMLEFT", 0, -2)
    clrFx.reactionColorsSeparator:SetText(L["Reaction_Colors"])
    clrFx.reactionColorsSeparator:SetFont(fontLarge, 14)
    clrFx.reactionColorsSeparator:SetTextColor(1, 1, 1)

    clrFx.enemyHealthColor = CreateColorBox(clrFx, "enemyHealthColor", L["Enemy"], function() BBF.UpdateFrames() end)
    clrFx.enemyHealthColor:SetPoint("TOPLEFT", clrFx.reactionColorsSeparator, "BOTTOMLEFT", 0, -1)
    CreateTooltipTwo(clrFx.enemyHealthColor, L["Enemy_Health_Color"], L["Tooltip_Color_Picker_Desc"])

    clrFx.friendlyHealthColor = CreateColorBox(clrFx, "friendlyHealthColor", L["Friendly"], function() BBF.UpdateFrames() end)
    clrFx.friendlyHealthColor:SetPoint("LEFT", clrFx.enemyHealthColor.text, "RIGHT", 0, 0)
    CreateTooltipTwo(clrFx.friendlyHealthColor, L["Friendly_Health_Color"], L["Tooltip_Color_Picker_Desc"])

    clrFx.neutralHealthColor = CreateColorBox(clrFx, "neutralHealthColor", L["Neutral"], function() BBF.UpdateFrames() end)
    clrFx.neutralHealthColor:SetPoint("LEFT", clrFx.friendlyHealthColor.text, "RIGHT", 0, 0)
    CreateTooltipTwo(clrFx.neutralHealthColor, L["Neutral_Health_Color"], L["Tooltip_Color_Picker_Desc"])

    clrFx.classColorsSeparator = clrFx:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    clrFx.classColorsSeparator:SetPoint("TOPLEFT", clrFx.enemyHealthColor, "BOTTOMLEFT", 0, -3)
    clrFx.classColorsSeparator:SetText(L["Class_Colors"])
    clrFx.classColorsSeparator:SetFont(fontLarge, 14)
    clrFx.classColorsSeparator:SetTextColor(1, 1, 1)

    clrFx.overrideClassColors = CreateCheckbox("overrideClassColors", L["Override_Class_Colors"], clrFx)
    clrFx.overrideClassColors:SetPoint("TOPLEFT", clrFx.classColorsSeparator, "BOTTOMLEFT", 0, -1)
    CreateTooltipTwo(clrFx.overrideClassColors, L["Override_Class_Colors"], L["Tooltip_Override_Class_Colors_Desc"].."\n\n|cffffaa00"..string.format(L["Tooltip_Class_Colors_Restricted_Note"], L["Use_One_Color"]).."|r")

    clrFx.useOneClassColor = CreateCheckbox("useOneClassColor", L["Use_One_Color"], clrFx)
    clrFx.useOneClassColor:SetPoint("TOPLEFT", clrFx.overrideClassColors, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(clrFx.useOneClassColor, L["Use_One_Color_For_All_Classes"], L["Tooltip_Use_One_Color_For_All_Classes_Desc"])
    clrFx.useOneClassColor:HookScript("OnClick", function(self)
        local enabled = not self:GetChecked()
        if self:GetChecked() then
            clrFx.singleClassColor:SetAlpha(1)
        else
            clrFx.singleClassColor:SetAlpha(0.5)
        end
        for _, classData in ipairs(customHealthbarColors.classColorBoxes) do
            if enabled then
                classData.colorBox:SetAlpha(1)
            else
                classData.colorBox:SetAlpha(0.5)
            end
        end
        BBF.UpdateFrames()
    end)

    clrFx.singleClassColor = CreateColorBox(clrFx, "singleClassColor", L["All_Classes"], function() BBF.UpdateFrames() end)
    clrFx.singleClassColor:SetPoint("LEFT", clrFx.useOneClassColor.Text, "RIGHT", 4, 0)
    CreateTooltipTwo(clrFx.singleClassColor, L["Single_Class_Color"], L["Tooltip_Color_Picker_Desc"])

    if not BetterBlizzFramesDB.useOneClassColor then
        clrFx.singleClassColor:SetAlpha(0.5)
    end

    customHealthbarColors.classColorBoxes = {}

    do
        local classes = {}
        for classID = 1, GetNumClasses() do
            local _, classTag = GetClassInfo(classID)
            if classTag then
                table.insert(classes, {key = classTag, name = FormatClassName(classTag)})
            end
        end

        table.sort(classes, function(a, b) return a.name < b.name end)

        local rowAnchors = {}
        local thirdCount = math.ceil(#classes / 3)

        for i, classData in ipairs(classes) do
            local classColor = CreateColorBox(clrFx, "classColor"..classData.key, classData.name, function() BBF.UpdateFrames() end)
            local row = (i <= thirdCount and 1) or (i <= thirdCount * 2 and 2) or 3

            if rowAnchors[row] then
                classColor:SetPoint("TOPLEFT", rowAnchors[row], "BOTTOMLEFT", 0, 1)
            else
                classColor:SetPoint("TOPLEFT", clrFx.useOneClassColor, "BOTTOMLEFT", (row - 1) * 105, 1)
            end
            rowAnchors[row] = classColor

            CreateTooltipTwo(classColor, string.format(L["Class_Color_Title"], classData.name), L["Tooltip_Color_Picker_Desc"])
            table.insert(customHealthbarColors.classColorBoxes, {colorBox = classColor, class = classData.key})
        end

        clrFx.lastClassColorRow = rowAnchors[1]
    end

    if BBF.SupportsHiddenClassTint() then
        clrFx.tintHiddenClassColors = CreateCheckbox("tintHiddenClassColors", L["Tint_Hidden_Classes"], clrFx)
        clrFx.tintHiddenClassColors:SetPoint("TOPLEFT", clrFx.lastClassColorRow, "BOTTOMLEFT", 0, -1)
        clrFx.tintHiddenClassColors:SetMotionScriptsWhileDisabled(true)
        CreateTooltipTwo(clrFx.tintHiddenClassColors, L["Tint_Hidden_Classes"], L["Tooltip_Tint_Hidden_Classes_Desc"])

        clrFx.hiddenClassColorTint = CreateColorBox(clrFx, "hiddenClassColorTint", "", function() BBF.UpdateFrames() end)
        clrFx.hiddenClassColorTint:SetPoint("LEFT", clrFx.tintHiddenClassColors.Text, "RIGHT", 4, 0)
        CreateTooltipTwo(clrFx.hiddenClassColorTint, L["Tint_Hidden_Classes"], L["Tooltip_Color_Picker_Desc"])

        clrFx.alwaysTintClassColors = CreateCheckbox("alwaysTintClassColors", L["Always_Use_Tint"], clrFx)
        clrFx.alwaysTintClassColors:SetPoint("TOPLEFT", clrFx.tintHiddenClassColors, "BOTTOMLEFT", 15, pixelsBetweenBoxes)
        clrFx.alwaysTintClassColors:SetMotionScriptsWhileDisabled(true)
        CreateTooltipTwo(clrFx.alwaysTintClassColors, L["Always_Use_Tint"], L["Tooltip_Always_Use_Tint_Desc"])

        clrFx.UpdateHiddenTintState = function()
            local active = BetterBlizzFramesDB.overrideClassColors and not BetterBlizzFramesDB.useOneClassColor
            local tintOn = active and BetterBlizzFramesDB.tintHiddenClassColors
            clrFx.tintHiddenClassColors:SetEnabled(active and true or false)
            clrFx.tintHiddenClassColors:SetAlpha(active and 1 or 0.5)
            clrFx.hiddenClassColorTint:SetAlpha(tintOn and 1 or 0.5)
            clrFx.alwaysTintClassColors:SetEnabled(tintOn and true or false)
            clrFx.alwaysTintClassColors:SetAlpha(tintOn and 1 or 0.5)
            if active then
                local boxAlpha = (tintOn and BetterBlizzFramesDB.alwaysTintClassColors) and 0.5 or 1
                for _, classData in ipairs(customHealthbarColors.classColorBoxes) do
                    classData.colorBox:SetAlpha(boxAlpha)
                end
            end
        end
        clrFx.tintHiddenClassColors:HookScript("OnClick", function()
            clrFx.UpdateHiddenTintState()
            BBF.UpdateFrames()
        end)
        clrFx.alwaysTintClassColors:HookScript("OnClick", function()
            clrFx.UpdateHiddenTintState()
            BBF.UpdateFrames()
        end)
        clrFx.useOneClassColor:HookScript("OnClick", clrFx.UpdateHiddenTintState)
        clrFx.overrideClassColors:HookScript("OnClick", clrFx.UpdateHiddenTintState)
        clrFx:HookScript("OnShow", clrFx.UpdateHiddenTintState)
        clrFx.UpdateHiddenTintState()

        clrFx.lastClassColorRow = clrFx.alwaysTintClassColors
        clrFx.lastClassColorRowX = -15
        clrFx:SetHeight(604)
    end

    if not BetterBlizzFramesDB.overrideClassColors then
        clrFx.useOneClassColor:Disable()
        clrFx.useOneClassColor:SetAlpha(0.5)
        clrFx.singleClassColor:SetAlpha(0.5)
        for _, classData in ipairs(customHealthbarColors.classColorBoxes) do
            classData.colorBox:SetAlpha(0.5)
        end
    else
        if BetterBlizzFramesDB.useOneClassColor then
            clrFx.singleClassColor:SetAlpha(1)
            for _, classData in ipairs(customHealthbarColors.classColorBoxes) do
                classData.colorBox:SetAlpha(0.5)
            end
        else
            clrFx.singleClassColor:SetAlpha(0.5)
            for _, classData in ipairs(customHealthbarColors.classColorBoxes) do
                classData.colorBox:SetAlpha(1)
            end
        end
    end

    clrFx.useOneClassColor:HookScript("OnShow", function(self)
        local enabled = not BetterBlizzFramesDB.useOneClassColor
        local classColorsEnabled = BetterBlizzFramesDB.overrideClassColors
        for _, classData in ipairs(customHealthbarColors.classColorBoxes) do
            if classColorsEnabled and enabled then
                classData.colorBox:SetAlpha(1)
            else
                classData.colorBox:SetAlpha(0.5)
            end
        end
        if clrFx.UpdateHiddenTintState then
            clrFx.UpdateHiddenTintState()
        end
    end)
    if clrFx.UpdateHiddenTintState then
        clrFx.UpdateHiddenTintState()
    end
    
    clrFx.powerColorsSeparator = clrFx:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    clrFx.powerColorsSeparator:SetPoint("TOPLEFT", clrFx.lastClassColorRow or clrFx.useOneClassColor, "BOTTOMLEFT", clrFx.lastClassColorRowX or 0, -3)
    clrFx.powerColorsSeparator:SetText(L["Power_Colors"])
    clrFx.powerColorsSeparator:SetFont(fontLarge, 14)
    clrFx.powerColorsSeparator:SetTextColor(1, 1, 1)

    clrFx.customPowerColors = CreateCheckbox("customPowerColors", L["Enable_Power_Colors"], clrFx)
    clrFx.customPowerColors:SetPoint("TOPLEFT", clrFx.powerColorsSeparator, "BOTTOMLEFT", 0, -1)
    CreateTooltipTwo(clrFx.customPowerColors, L["Enable_Power_Colors"], L["Tooltip_Enable_Power_Colors_Desc"])

    clrFx.useOnePowerColor = CreateCheckbox("useOnePowerColor", L["Use_One_Color"], clrFx)
    clrFx.useOnePowerColor:SetPoint("TOPLEFT", clrFx.customPowerColors, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(clrFx.useOnePowerColor, L["Use_One_Color_For_All_Powers"], L["Tooltip_Use_One_Color_For_All_Powers_Desc"])
    clrFx.useOnePowerColor:HookScript("OnClick", function(self)
        local enabled = not self:GetChecked()
        if self:GetChecked() then
            clrFx.singlePowerColor:SetAlpha(1)
        else
            clrFx.singlePowerColor:SetAlpha(0.5)
        end
        for _, powerData in ipairs(customHealthbarColors.powerColorBoxes) do
            if enabled then
                powerData.colorBox:SetAlpha(1)
            else
                powerData.colorBox:SetAlpha(0.5)
            end
        end
        if BetterBlizzFramesDB.useOnePowerColor and not BetterBlizzFramesDB.changeUnitFrameManabarTexture and BetterBlizzFramesDB.useOnePowerColor and BetterBlizzFramesDB.customPowerColors then
            clrFx.singlePowerColorNote:Show()
        else
            clrFx.singlePowerColorNote:Hide()
        end
        BBF.UpdateFrames()
    end)

    clrFx.singlePowerColor = CreateColorBox(clrFx, "singlePowerColor", L["All_Powers"], function() BBF.UpdateFrames() end)
    clrFx.singlePowerColor:SetPoint("LEFT", clrFx.useOnePowerColor.Text, "RIGHT", 4, 0)
    CreateTooltipTwo(clrFx.singlePowerColor, L["Single_Power_Color"], L["Tooltip_Color_Picker_Desc"])

    clrFx.singlePowerColorNote = clrFx:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    clrFx.singlePowerColorNote:SetPoint("LEFT", clrFx.singlePowerColor.text, "RIGHT", 2, 1)
    clrFx.singlePowerColorNote:SetText("|cffff0000Note!|r")
    clrFx.singlePowerColorNote:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(L["Texture_Change_Recommended"], 1, 1, 1, 1, true)
        GameTooltip:AddLine(L["Tooltip_Texture_Change_Recommended_Desc"], nil, nil, nil, true)
        GameTooltip:Show()
    end)
    clrFx.singlePowerColorNote:SetScript("OnLeave", function(self)
        GameTooltip:Hide()
    end)
    if BetterBlizzFramesDB.useOnePowerColor and not BetterBlizzFramesDB.changeUnitFrameManabarTexture and BetterBlizzFramesDB.useOnePowerColor and BetterBlizzFramesDB.customPowerColors then
        clrFx.singlePowerColorNote:Show()
    else
        clrFx.singlePowerColorNote:Hide()
    end

    if not BetterBlizzFramesDB.useOnePowerColor then
        clrFx.singlePowerColor:SetAlpha(0.5)
    end


    local powerColors = {
        {key = "MANA", name = L["Power_Mana"]},
        {key = "RAGE", name = L["Power_Rage"]},
        {key = "FOCUS", name = L["Power_Focus"]},
        {key = "ENERGY", name = L["Power_Energy"]},
        {key = "RUNIC_POWER", name = L["Power_Runic_Power"]},
        {key = "LUNAR_POWER", name = L["Power_Lunar_Power"]},
        {key = "MAELSTROM", name = L["Power_Maelstrom"]},
        {key = "INSANITY", name = L["Power_Insanity"]},
        {key = "CHI", name = L["Power_Chi"]},
        {key = "FURY", name = L["Power_Fury"]},
        {key = "EBON_MIGHT", name = L["Power_Ebon_Might"]},
        {key = "STAGGER", name = L["Power_Stagger"]},
        {key = "SOUL_FRAGMENTS", name = L["Power_Soul_Fragments"]},
    }

    customHealthbarColors.powerColorBoxes = {}
    local lastPowerColorRow1
    local lastPowerColorRow2
    local lastPowerColorRow3
    local thirdCount = 4
    
    for i, powerData in ipairs(powerColors) do
        local powerColor = CreateColorBox(clrFx, "powerColor"..powerData.key, powerData.name, function() BBF.UpdateFrames() end)

        if i <= thirdCount then
            if i == 1 then
                powerColor:SetPoint("TOPLEFT", clrFx.useOnePowerColor, "BOTTOMLEFT", 0, 1)
            else
                powerColor:SetPoint("TOPLEFT", lastPowerColorRow1, "BOTTOMLEFT", 0, 1)
            end
            lastPowerColorRow1 = powerColor
        elseif i <= thirdCount * 2 then
            if i == thirdCount + 1 then
                powerColor:SetPoint("TOPLEFT", clrFx.useOnePowerColor, "BOTTOMLEFT", 105, 1)
            else
                powerColor:SetPoint("TOPLEFT", lastPowerColorRow2, "BOTTOMLEFT", 0, 1)
            end
            lastPowerColorRow2 = powerColor
        else
            if i == thirdCount * 2 + 1 then
                powerColor:SetPoint("TOPLEFT", clrFx.useOnePowerColor, "BOTTOMLEFT", 210, 1)
            else
                powerColor:SetPoint("TOPLEFT", lastPowerColorRow3, "BOTTOMLEFT", 0, 1)
            end
            lastPowerColorRow3 = powerColor
        end
        
        CreateTooltipTwo(powerColor, string.format(L["Power_Color_Title"], powerData.name), L["Tooltip_Color_Picker_Desc"])
        table.insert(customHealthbarColors.powerColorBoxes, {colorBox = powerColor, power = powerData.key})
    end
    
    if not BetterBlizzFramesDB.customPowerColors then
        clrFx.useOnePowerColor:Disable()
        clrFx.useOnePowerColor:SetAlpha(0.5)
        clrFx.singlePowerColor:SetAlpha(0.5)
        for _, powerData in ipairs(customHealthbarColors.powerColorBoxes) do
            powerData.colorBox:SetAlpha(0.5)
        end
    else
        if BetterBlizzFramesDB.useOnePowerColor then
            clrFx.singlePowerColor:SetAlpha(1)
            for _, powerData in ipairs(customHealthbarColors.powerColorBoxes) do
                powerData.colorBox:SetAlpha(0.5)
            end
        else
            clrFx.singlePowerColor:SetAlpha(0.5)
            for _, powerData in ipairs(customHealthbarColors.powerColorBoxes) do
                powerData.colorBox:SetAlpha(1)
            end
        end
    end

    clrFx.useOnePowerColor:HookScript("OnShow", function(self)
        local enabled = not BetterBlizzFramesDB.useOnePowerColor
        local powerColorsEnabled = BetterBlizzFramesDB.customPowerColors
        for _, powerData in ipairs(customHealthbarColors.powerColorBoxes) do
            if powerColorsEnabled and enabled then
                powerData.colorBox:SetAlpha(1)
            else
                powerData.colorBox:SetAlpha(0.5)
            end
        end
    end)
    
    clrFx.customPowerColors:HookScript("OnShow", function(self)
        local enabled = BetterBlizzFramesDB.customPowerColors
        if enabled then
            clrFx.useOnePowerColor:Enable()
            clrFx.useOnePowerColor:SetAlpha(1)
            clrFx.singlePowerColor:SetAlpha(BetterBlizzFramesDB.useOnePowerColor and 1 or 0.5)
            for _, powerData in ipairs(customHealthbarColors.powerColorBoxes) do
                powerData.colorBox:SetAlpha(BetterBlizzFramesDB.useOnePowerColor and 0.5 or 1)
            end
        else
            clrFx.useOnePowerColor:Disable()
            clrFx.useOnePowerColor:SetAlpha(0.5)
            clrFx.singlePowerColor:SetAlpha(0.5)
            for _, powerData in ipairs(customHealthbarColors.powerColorBoxes) do
                powerData.colorBox:SetAlpha(0.5)
            end
        end
    end)
    
    clrFx.customPowerColors:HookScript("OnClick", function(self)
        local enabled = self:GetChecked()
        if enabled then
            clrFx.useOnePowerColor:Enable()
            clrFx.useOnePowerColor:SetAlpha(1)
            clrFx.singlePowerColor:SetAlpha(BetterBlizzFramesDB.useOnePowerColor and 1 or 0.5)
            for _, powerData in ipairs(customHealthbarColors.powerColorBoxes) do
                powerData.colorBox:SetAlpha(BetterBlizzFramesDB.useOnePowerColor and 0.5 or 1)
            end
        else
            clrFx.useOnePowerColor:Disable()
            clrFx.useOnePowerColor:SetAlpha(0.5)
            clrFx.singlePowerColor:SetAlpha(0.5)
            for _, powerData in ipairs(customHealthbarColors.powerColorBoxes) do
                powerData.colorBox:SetAlpha(0.5)
            end
        end
        if BetterBlizzFramesDB.useOnePowerColor and not BetterBlizzFramesDB.changeUnitFrameManabarTexture and BetterBlizzFramesDB.useOnePowerColor and BetterBlizzFramesDB.customPowerColors then
            clrFx.singlePowerColorNote:Show()
        else
            clrFx.singlePowerColorNote:Hide()
        end
        BBF.UpdateFrames()
    end)

    clrFx.backgroundColorsSeparator = clrFx:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    clrFx.backgroundColorsSeparator:SetPoint("TOPLEFT", lastPowerColorRow1 or clrFx.useOnePowerColor, "BOTTOMLEFT", 0, -3)
    clrFx.backgroundColorsSeparator:SetText(L["Background_Colors"])
    clrFx.backgroundColorsSeparator:SetFont(fontLarge, 14)
    clrFx.backgroundColorsSeparator:SetTextColor(1, 1, 1)

    clrFx.addUnitFrameBgTexture = CreateCheckbox("addUnitFrameBgTexture", L["Change_UnitFrame_Background_Color"], clrFx)
    clrFx.addUnitFrameBgTexture:SetPoint("TOPLEFT", clrFx.backgroundColorsSeparator, "BOTTOMLEFT", 0, -1)
    CreateTooltipTwo(clrFx.addUnitFrameBgTexture, L["Change_UnitFrame_Background_Color"], L["Tooltip_Change_UnitFrame_Background_Color_Desc"])

    clrFx.unitFrameBgTextureColor = CreateColorBox(clrFx, "unitFrameBgTextureColor", L["Health_BG"], function() BBF.UnitFrameBackgroundTexture() end)
    clrFx.unitFrameBgTextureColor:SetPoint("TOPLEFT", clrFx.addUnitFrameBgTexture, "BOTTOMLEFT", 16, 5)
    CreateTooltipTwo(clrFx.unitFrameBgTextureColor, L["Health_Bar_Background_Color"], L["Tooltip_Color_Picker_Desc"])

    clrFx.unitFrameBgTextureManaColor = CreateColorBox(clrFx, "unitFrameBgTextureManaColor", L["Mana_BG"], function() BBF.UnitFrameBackgroundTexture() end)
    clrFx.unitFrameBgTextureManaColor:SetPoint("LEFT", clrFx.unitFrameBgTextureColor.text, "RIGHT", 4, 0)
    CreateTooltipTwo(clrFx.unitFrameBgTextureManaColor, L["Mana_Bar_Background_Color"], L["Tooltip_Color_Picker_Desc"])

    clrFx.unitFrameBgTexture = CreateTextureDropdown(
        "unitFrameBgTexture",
        clrFx,
        L["Select_Texture"],
        "unitFrameBgTexture",
        function(arg1)
            BBF.UpdateCustomTextures()
            BBF.UnitFrameBackgroundTexture()
        end,
        { anchorFrame = clrFx.unitFrameBgTextureColor, x = 2, y = 4, label = L["Texture"] }
    )

    clrFx.changePartyRaidFrameBackgroundColor = CreateCheckbox("changePartyRaidFrameBackgroundColor", L["Change_Party_RaidFrame_Background_Color"], clrFx)
    clrFx.changePartyRaidFrameBackgroundColor:SetPoint("TOPLEFT", clrFx.unitFrameBgTextureColor, "BOTTOMLEFT", -16, pixelsBetweenBoxes-31)
    CreateTooltipTwo(clrFx.changePartyRaidFrameBackgroundColor, L["Change_Party_RaidFrame_Background_Color"], L["Tooltip_Change_Party_RaidFrame_Background_Color_Desc"])

    clrFx.partyRaidFrameBackgroundHealthColor = CreateColorBox(clrFx, "partyRaidFrameBackgroundHealthColor", L["Health_BG"], function() BBF.SetCompactUnitFramesBackground() end)
    clrFx.partyRaidFrameBackgroundHealthColor:SetPoint("TOPLEFT", clrFx.changePartyRaidFrameBackgroundColor, "BOTTOMLEFT", 16, 5)
    CreateTooltipTwo(clrFx.partyRaidFrameBackgroundHealthColor, L["Party_Raid_Health_Bar_Background_Color"], L["Tooltip_Color_Picker_Desc"])

    clrFx.partyRaidFrameBackgroundManaColor = CreateColorBox(clrFx, "partyRaidFrameBackgroundManaColor", L["Mana_BG"], function() BBF.SetCompactUnitFramesBackground() end)
    clrFx.partyRaidFrameBackgroundManaColor:SetPoint("LEFT", clrFx.partyRaidFrameBackgroundHealthColor.text, "RIGHT", 4, 0)
    CreateTooltipTwo(clrFx.partyRaidFrameBackgroundManaColor, L["Party_Raid_Mana_Bar_Background_Color"], L["Tooltip_Color_Picker_Desc"])

    clrFx.raidFrameBgTexture = CreateTextureDropdown(
        "raidFrameBgTexture",
        clrFx,
        L["Select_Texture"],
        "raidFrameBgTexture",
        function(arg1)
            BBF.UpdateCustomTextures()
            BBF.SetCompactUnitFramesBackground()
        end,
        { anchorFrame = clrFx.partyRaidFrameBackgroundHealthColor, x = 2, y = 4, label = L["Texture"] }
    )

    clrFx.addUnitFrameBgTexture:HookScript("OnClick", function(self)
        if self:GetChecked() then
            clrFx.unitFrameBgTextureColor:SetAlpha(1)
            clrFx.unitFrameBgTextureManaColor:SetAlpha(1)
            clrFx.unitFrameBgTexture:SetEnabled(true)
        else
            clrFx.unitFrameBgTextureColor:SetAlpha(0.5)
            clrFx.unitFrameBgTextureManaColor:SetAlpha(0.5)
            clrFx.unitFrameBgTexture:SetEnabled(false)
        end
        BBF.UnitFrameBackgroundTexture()
        BBF.UpdateCustomTextures()

        if BBF.changeUnitFrameBackgroundColorTexture then
            BBF.changeUnitFrameBackgroundColorTexture:SetChecked(self:GetChecked())
            if BBF.unitFrameBgTextureDropdown then
                BBF.unitFrameBgTextureDropdown:SetEnabled(self:GetChecked())
            end
        end
    end)
    BBF.addUnitFrameBgTexture = clrFx.addUnitFrameBgTexture

    SwapRaidBgOnShiftClick(clrFx.changePartyRaidFrameBackgroundColor, "hideOgRaidFrameBg")
    clrFx.changePartyRaidFrameBackgroundColor:HookScript("OnClick", function(self)
        if self:GetChecked() then
            clrFx.partyRaidFrameBackgroundHealthColor:SetAlpha(1)
            clrFx.partyRaidFrameBackgroundManaColor:SetAlpha(1)
            clrFx.raidFrameBgTexture:SetEnabled(true)
        else
            clrFx.partyRaidFrameBackgroundHealthColor:SetAlpha(0.5)
            clrFx.partyRaidFrameBackgroundManaColor:SetAlpha(0.5)
            clrFx.raidFrameBgTexture:SetEnabled(false)
        end
        BBF.SetCompactUnitFramesBackground()
        BBF.UpdateOgRaidFrameBg()
        BBF.UpdateFrames()
        BBF.UpdateCustomTextures()

        if BBF.changePartyRaidFrameBackgroundColorTexture then
            BBF.changePartyRaidFrameBackgroundColorTexture:SetChecked(self:GetChecked())
            if BBF.raidFrameBgTextureDropdown then
                BBF.raidFrameBgTextureDropdown:SetEnabled(self:GetChecked())
            end
        end
    end)
    BBF.changePartyRaidFrameBackgroundColor = clrFx.changePartyRaidFrameBackgroundColor

    clrFx.overrideClassColors:HookScript("OnClick", function(self)
        local enabled = self:GetChecked()
        if enabled then
            clrFx.useOneClassColor:Enable()
            clrFx.useOneClassColor:SetAlpha(1)
            clrFx.singleClassColor:SetAlpha(BetterBlizzFramesDB.useOneClassColor and 1 or 0.5)
            for _, classData in ipairs(customHealthbarColors.classColorBoxes) do
                classData.colorBox:SetAlpha(BetterBlizzFramesDB.useOneClassColor and 0.5 or 1)
            end
        else
            clrFx.useOneClassColor:Disable()
            clrFx.useOneClassColor:SetAlpha(0.5)
            clrFx.singleClassColor:SetAlpha(0.5)
            for _, classData in ipairs(customHealthbarColors.classColorBoxes) do
                classData.colorBox:SetAlpha(0.5)
            end
        end
        if clrFx.UpdateHiddenTintState then
            clrFx.UpdateHiddenTintState()
        end
        BBF.UpdateFrames()
    end)
    
    clrFx.overrideClassColors:HookScript("OnShow", function(self)
        local enabled = BetterBlizzFramesDB.overrideClassColors
        if enabled then
            clrFx.useOneClassColor:Enable()
            clrFx.useOneClassColor:SetAlpha(1)
            clrFx.singleClassColor:SetAlpha(BetterBlizzFramesDB.useOneClassColor and 1 or 0.5)
            for _, classData in ipairs(customHealthbarColors.classColorBoxes) do
                classData.colorBox:SetAlpha(BetterBlizzFramesDB.useOneClassColor and 0.5 or 1)
            end
        else
            clrFx.useOneClassColor:Disable()
            clrFx.useOneClassColor:SetAlpha(0.5)
            clrFx.singleClassColor:SetAlpha(0.5)
            for _, classData in ipairs(customHealthbarColors.classColorBoxes) do
                classData.colorBox:SetAlpha(0.5)
            end
        end
        if clrFx.UpdateHiddenTintState then
            clrFx.UpdateHiddenTintState()
        end
    end)

    local classColorTargetNames = CreateCheckbox("classColorTargetNames", L["Class_Color_Names"], BetterBlizzFrames)
    classColorTargetNames:SetPoint("TOPLEFT", customHealthbarColors, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(classColorTargetNames, L["Class_Color_Names"], L["Tooltip_Class_Color_Names_Desc"])

    local classColorLevelText = CreateCheckbox("classColorLevelText", L["Level"], classColorTargetNames)
    classColorLevelText:SetPoint("LEFT", classColorTargetNames.text, "RIGHT", 0, 0)
    CreateTooltip(classColorLevelText, L["Tooltip_Level"])

    classColorTargetNames:HookScript("OnClick", function(self)
        BBF.AllNameChanges()
        if self:GetChecked() then
            classColorLevelText:Enable()
            classColorLevelText:SetAlpha(1)
        else
            classColorLevelText:Disable()
            classColorLevelText:SetAlpha(0)
        end
    end)
    if not BetterBlizzFramesDB.classColorTargetNames then
        classColorLevelText:SetAlpha(0)
    end

    local classColorFrameTexture = CreateCheckbox("classColorFrameTexture", L["Class_Color_FrameTexture"], BetterBlizzFrames)
    classColorFrameTexture:SetPoint("TOPLEFT", classColorTargetNames, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    classColorFrameTexture:HookScript("OnClick", function(self)
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        else
            BBF.HookFrameTextureColor()
        end
    end)
    CreateTooltipTwo(classColorFrameTexture, L["Class_Color_FrameTexture"], L["Tooltip_Class_Color_FrameTexture_Desc"])



    local hideOptionsHolder = CreateFrame("Frame", nil, BetterBlizzFrames)
    hideOptionsHolder:Hide()

    local removeRealmNames = CreateCheckbox("removeRealmNames", L["Hide_2nd_Name"], hideOptionsHolder)
    removeRealmNames:SetPoint("TOPLEFT", classColorFrameTexture, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(removeRealmNames, L["Hide_2nd_Name"], L["Tooltip_Hide_2nd_Name_Desc"])
    removeRealmNames.searchExtraTerms = { "Hide 2nd Name", "Hide Second Name" }

    local formatStatusBarText = CreateCheckbox("formatStatusBarText", L["Format_Numbers"], BetterBlizzFrames, nil, BBF.HookStatusBarText)
    formatStatusBarText:SetPoint("TOPLEFT", classColorFrameTexture, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(formatStatusBarText, L["Format_Numbers"], L["Tooltip_Format_Numbers_Desc"])
    formatStatusBarText:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            BBF.OpenFormatNumbersWindow(self)
        end
    end)
    formatStatusBarText.searchPopup = true

    local singleValueStatusBarText = CreateCheckbox("singleValueStatusBarText", L["No_Max"], formatStatusBarText)
    singleValueStatusBarText:SetPoint("LEFT", formatStatusBarText.text, "RIGHT", 0, 0)
    CreateTooltipTwo(singleValueStatusBarText, L["No_Max_Value"], L["Tooltip_No_Max_Value_Desc"])
    singleValueStatusBarText:HookScript("OnClick", function()
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    formatStatusBarText:HookScript("OnClick", function(self)
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        CheckAndToggleCheckboxes(self)
    end)

    local hidePrestigeBadge = CreateCheckbox("hidePrestigeBadge", L["Hide_Prestige_PvP_Icon"], hideOptionsHolder, nil, BBF.HideFrames)
    hidePrestigeBadge:SetPoint("TOPLEFT", formatStatusBarText, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hidePrestigeBadge, L["Hide_Prestige_Honor_Badge_PvP_Icon"], L["Tooltip_Hide_Prestige_Badge_Desc"])

    local hideCombatGlow = CreateCheckbox("hideCombatGlow", L["Hide_Combat_Glow"], hideOptionsHolder, nil, BBF.HideFrames)
    hideCombatGlow:SetPoint("TOPLEFT", hidePrestigeBadge, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hideCombatGlow, L["Tooltip_Hide_Combat_Glow"] .. " |A:UI-HUD-UnitFrame-Player-PortraitOn-InCombat:30:80|a")

    local hideLevelText = CreateCheckbox("hideLevelText", L["Hide_Max_Level_Text"], hideOptionsHolder, nil, BBF.HideFrames)
    hideLevelText:SetPoint("TOPLEFT", hideCombatGlow, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hideLevelText, L["Tooltip_Hide_Max_Level_Text"])
    hideLevelText:HookScript("OnClick", function()
        if BetterBlizzFramesDB.classicFrames then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local hideLevelTextAlways = CreateCheckbox("hideLevelTextAlways", L["Always"], hideOptionsHolder, nil, BBF.HideFrames)
    hideLevelText:HookScript("OnClick", function() BBF.UpdatePartyLevelRings() end)
    hideLevelTextAlways:HookScript("OnClick", function() BBF.UpdatePartyLevelRings() end)
    hideLevelTextAlways:SetPoint("LEFT", hideLevelText.Text, "RIGHT", 0, 0)
    CreateTooltip(hideLevelTextAlways, L["Tooltip_Always"])
    hideLevelTextAlways:HookScript("OnClick", function()
        if BetterBlizzFramesDB.classicFrames then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    hideLevelText:HookScript("OnClick", function(self)
        if self:GetChecked() then
            hideLevelTextAlways:Enable()
            hideLevelTextAlways:Show()
        else
            hideLevelTextAlways:Disable()
            hideLevelTextAlways:Hide()
        end
    end)

    if not BetterBlizzFramesDB.hideLevelText then
        hideLevelTextAlways:Hide()
        hideLevelTextAlways:Disable()
    end

    -- local hidePvpIcon = CreateCheckbox("hidePvpIcon", "Hide PvP Icon", BetterBlizzFrames, nil, BBF.HideFrames)
    -- hidePvpIcon:SetPoint("TOPLEFT", hideLevelText, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    -- CreateTooltip(hidePvpIcon, L["Hide_Prestige_PvP_Icon"])

    local hideRareDragonTexture = CreateCheckbox("hideRareDragonTexture", L["Hide_Dragon"], hideOptionsHolder, nil, BBF.HideFrames)
    hideRareDragonTexture:SetPoint("TOPLEFT", hideLevelText, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hideRareDragonTexture, L["Tooltip_Hide_Dragon"] .. " |A:UI-HUD-UnitFrame-Target-PortraitOn-Boss-Gold:38:28|a")
    hideRareDragonTexture:HookScript("OnClick", function()
        if BetterBlizzFramesDB.classicFrames then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local hideThreatOnFrame = CreateCheckbox("hideThreatOnFrame", L["Hide_Threat"], hideOptionsHolder, nil, BBF.HideFrames)
    hideThreatOnFrame:SetPoint("LEFT", hideRareDragonTexture.Text, "RIGHT", 0, 0)
    CreateTooltipTwo(hideThreatOnFrame, L["Hide_Threat_Meter"], L["Tooltip_Hide_Threat_Meter_Desc"])
    hideThreatOnFrame:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            BetterBlizzFramesDB.hideThreatKeepTank = not BetterBlizzFramesDB.hideThreatKeepTank
            BBF.UpdateThreatMeterVisibility()
            if GameTooltip:IsShown() and GameTooltip:GetOwner() == self then
                self:GetScript("OnEnter")(self)
            end
        end
    end)

    local hideOptionsEntries = {}
    for _, box in ipairs({ removeRealmNames, hidePrestigeBadge, hideCombatGlow, hideLevelText, hideLevelTextAlways, hideRareDragonTexture, hideThreatOnFrame }) do
        for i = #checkBoxList, 1, -1 do
            if checkBoxList[i].checkbox == box then
                table.remove(checkBoxList, i)
            end
        end
        local label = box.Text:GetText()
        local tooltip = box.tooltipMainText or box.tooltipTitle
        if box.tooltipSubText then
            tooltip = tooltip .. "\n\n" .. box.tooltipSubText
        end
        local entry = { key = box.dbKey, checkbox = box, label = label, tooltipTitle = box.tooltipMainText and box.tooltipTitle or label, tooltip = tooltip }
        if #box.bbfMouseDownHandlers > 0 then
            entry.onRightClick = function()
                for _, handler in ipairs(box.bbfMouseDownHandlers) do
                    handler(box, "RightButton")
                end
            end
        end
        if box == hideLevelTextAlways then
            entry.label = "    " .. label
            entry.enabled = function() return BetterBlizzFramesDB.hideLevelText and true or false end
            entry.searchParentKey = "hideLevelText"
        end
        if box == hideThreatOnFrame then
            entry.tooltipExtra = function()
                local check = BetterBlizzFramesDB.hideThreatKeepTank and " |A:ParagonReputation_Checkmark:15:15|a" or ""
                return "\n|cff32f795" .. L["Right_Click_Keep_Threat_Tank"] .. "|r" .. check
            end
        end
        table.insert(hideOptionsEntries, entry)
    end
    local hideOptions = CreateMultiSelectDropdown(L["Hide_Options"], BetterBlizzFrames, hideOptionsEntries, 150)
    hideOptions:SetScale(0.7)
    CreateTooltipTwo(hideOptions, L["Hide_Options"])

    local classPortraitsUseSpecIcons = CreateCheckbox("classPortraitsUseSpecIcons", L["Use_Spec_Icons"], BetterBlizzFrames, nil, BBF.SpecPortraits)
    classPortraitsUseSpecIcons:SetPoint("TOPLEFT", formatStatusBarText, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(classPortraitsUseSpecIcons, L["Use_Spec_Icons"], L["Tooltip_Use_Spec_Icons"])
    classPortraitsUseSpecIcons:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            BetterBlizzFramesDB.classPortraitsUseSpecIconsPvPOnly = not BetterBlizzFramesDB.classPortraitsUseSpecIconsPvPOnly or nil
            BBF.RefreshPortraits()
            if GameTooltip:IsShown() and GameTooltip:GetOwner() == self then
                self:GetScript("OnEnter")(self)
            end
        end
    end)
    classPortraitsUseSpecIcons:HookScript("OnClick", function(self)
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local classPortraitsUseSpecIconsSkipSelf = CreateCheckbox("classPortraitsUseSpecIconsSkipSelf", L["Skip_Self"], BetterBlizzFrames, nil, BBF.SpecPortraits)
    classPortraitsUseSpecIconsSkipSelf:SetPoint("LEFT", classPortraitsUseSpecIcons.Text, "RIGHT", 0, 0)
    classPortraitsUseSpecIconsSkipSelf.searchParentKey = "classPortraitsUseSpecIcons"
    CreateTooltipTwo(classPortraitsUseSpecIconsSkipSelf, L["Use_spec_icons_Skip_Self"], L["Tooltip_Skip_Self_Spec_Icon_Desc"])

    classPortraitsUseSpecIcons:HookScript("OnClick", function(self)
        if self:GetChecked() then
            classPortraitsUseSpecIconsSkipSelf:Enable()
            classPortraitsUseSpecIconsSkipSelf:Show()
        else
            classPortraitsUseSpecIconsSkipSelf:Disable()
            classPortraitsUseSpecIconsSkipSelf:Hide()
        end
    end)

    if not BetterBlizzFramesDB.classPortraitsUseSpecIcons then
        classPortraitsUseSpecIconsSkipSelf:Hide()
        classPortraitsUseSpecIconsSkipSelf:Disable()
    end

    hideOptions:SetPoint("TOPLEFT", classPortraitsUseSpecIcons, "BOTTOMLEFT", 6 / 0.7, 0)

    local extraFeaturesText = BetterBlizzFrames:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    extraFeaturesText:SetPoint("TOPLEFT", mainGuiAnchor, "BOTTOMLEFT", 460, 30)
    extraFeaturesText:SetText(L["Extra_Features"])
    extraFeaturesText:SetFont(fontLarge, 16)
    extraFeaturesText:SetTextColor(1,1,1)
    local extraFeaturesIcon = BetterBlizzFrames:CreateTexture(nil, "ARTWORK")
    extraFeaturesIcon:SetAtlas("Campaign-QuestLog-LoreBook")
    extraFeaturesIcon:SetSize(24, 24)
    extraFeaturesIcon:SetPoint("RIGHT", extraFeaturesText, "LEFT", -1, 0)

    local arenaNames = CreateCheckbox("arenaNames", L["Arena_Names"], BetterBlizzFrames)
    arenaNames:SetPoint("TOPLEFT", extraFeaturesText, "BOTTOMLEFT", -24, pixelsOnFirstBox)
    CreateTooltipTwo(arenaNames, L["Arena_Names"], L["Change_player_names_into_spec"] .. "\n\n|cff32f795" .. L["Right_Click_More_Settings"] .. "|r", nil, "ANCHOR_LEFT")
    arenaNames:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            BBF.OpenArenaNamesWindow(self)
        end
    end)
    arenaNames.searchPopup = true
    arenaNames:HookScript("OnClick", function(self)
        local db = BetterBlizzFramesDB
        if self:GetChecked() and not db.targetAndFocusArenaNames and not db.partyArenaNames then
            db.targetAndFocusArenaNames = true
            db.partyArenaNames = true
        end
        BBF.UpdateUserTargetSettings()
        if BBF.ArenaNamesWindow then
            BBF.ArenaNamesWindow.Sync()
        end
    end)
    BBF.arenaNamesCheckbox = arenaNames

    local combatIndicator = CreateCheckbox("combatIndicator", L["Combat_Indicator"], BetterBlizzFrames)
    combatIndicator:SetPoint("TOPLEFT", arenaNames, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    combatIndicator:HookScript("OnClick", function()
        BBF.CombatIndicatorCaller()
    end)
    CreateTooltipTwo(combatIndicator, L["Combat_Indicator"], L["Tooltip_Combat_Indicator_Desc"])

    local healerIndicator = CreateCheckbox("healerIndicator", L["Healer_Indicator"], BetterBlizzFrames)
    healerIndicator:SetPoint("TOPLEFT", combatIndicator, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    healerIndicator:HookScript("OnClick", function(self)
        BBF.HealerIndicatorCaller()
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)
    CreateTooltipTwo(healerIndicator, L["Healer_Indicator"], L["Tooltip_Healer_Indicator_Desc"])

    local absorbIndicator = CreateCheckbox("absorbIndicator", L["Absorb_Indicator"], BetterBlizzFrames, nil, BBF.AbsorbCaller)
    absorbIndicator:SetPoint("TOPLEFT", healerIndicator, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    absorbIndicator:HookScript("OnClick", function()
        BBF.AbsorbCaller()
    end)
    CreateTooltipTwo(absorbIndicator, L["Absorb_Indicator"], L["Tooltip_Absorb_Indicator_Desc"])

    local racialIndicator = CreateCheckbox("racialIndicator", L["Racial_Indicator"], BetterBlizzFrames, nil, BBF.RacialIndicatorCaller)
    racialIndicator:SetPoint("TOPLEFT", absorbIndicator, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    racialIndicator:HookScript("OnClick", function()
        BBF.RacialIndicatorCaller()
    end)
    CreateTooltipTwo(racialIndicator, L["Racial_Indicator"], L["Tooltip_Racial_Indicator_Desc"])

    local classIndicator = CreateCheckbox("classIndicator", L["Class_Indicator"], BetterBlizzFrames, nil, BBF.ClassIndicatorCaller)
    classIndicator:SetPoint("TOPLEFT", racialIndicator, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(classIndicator, L["Class_Indicator"], L["Tooltip_Class_Indicator_Desc"])

    local overShields = CreateCheckbox("overShields", L["Overshields"], BetterBlizzFrames)
    overShields:SetPoint("TOPLEFT", classIndicator, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(overShields, L["Overshields"], L["Tooltip_Overshields_Desc"] .. "\n\n|cff32f795" .. L["Right_Click_More_Settings"] .. "|r", nil, "ANCHOR_LEFT")
    overShields:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            BBF.OpenOverShieldsWindow(self)
        end
    end)
    overShields.searchPopup = true
    overShields:HookScript("OnClick", function(self)
        local db = BetterBlizzFramesDB
        if self:GetChecked() and not db.overShieldsUnitFrames and not db.overShieldsCompactUnitFrames then
            db.overShieldsUnitFrames = true
            db.overShieldsCompactUnitFrames = true
        end
        if self:GetChecked() then
            BBF.HookOverShields()
        end
        if BBF.OverShieldsWindow then
            BBF.OverShieldsWindow.Sync()
        end
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    local queueTimer = CreateCheckbox("queueTimer", L["Queue_Timer"], BetterBlizzFrames)
    queueTimer:SetPoint("TOPLEFT", overShields, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(queueTimer, L["Queue_Timer"], L["Tooltip_Queue_Timer_Desc"] .. "\n\n|cff32f795" .. L["Right_Click_More_Settings"] .. "|r", nil, "ANCHOR_LEFT")
    queueTimer:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            BBF.OpenQueueTimerWindow(self)
        end
    end)
    queueTimer.searchPopup = true

    queueTimer:HookScript("OnClick", function(self)
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        if BBF.QueueTimerWindow then
            BBF.QueueTimerWindow.Sync()
        end
        if self:GetChecked() then
            BBF.SBUncheck()
            if C_AddOns.IsAddOnLoaded("SafeQueue") then
                C_AddOns.DisableAddOn("SafeQueue")
            end
        end
    end)

    local enableBigDebuffs = CreateCheckbox("enableBigDebuffs", L["Enable_Big_Debuffs"], BetterBlizzFrames, nil, function()
        BBF.CreateBigDebuffs()
    end)
    enableBigDebuffs:SetPoint("TOPLEFT", queueTimer, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(enableBigDebuffs, L["Enable_Big_Debuffs"], L["Tooltip_Big_Debuffs_Desc"] .. "\n\n|cff32f795" .. L["Right_Click_More_Settings"] .. "|r", nil, "ANCHOR_LEFT")
    enableBigDebuffs:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            BBF.OpenBigDebuffsWindow(self)
        end
    end)
    enableBigDebuffs.searchPopup = true

    BetterBlizzFrames.kickPopupEnabled = CreateCheckbox("kickPopupEnabled", L["Kick_Popup"], BetterBlizzFrames, nil, function()
        BBF.ToggleKickPopup()
        if BetterBlizzFramesDB.kickPopupEnabled then
            BBF.TestKickPopup(true)
            C_Timer.After(2.5, function()
                if not BetterBlizzFramesDB.kickPopupTestMode and BBF.kickPopupFrame and BBF.kickPopupFrame:IsShown() then
                    BBF.kickPopupFrame.fadeOut:Play()
                end
            end)
        end
    end)
    BetterBlizzFrames.kickPopupEnabled:SetPoint("TOPLEFT", enableBigDebuffs, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(BetterBlizzFrames.kickPopupEnabled, L["Kick_Popup"], L["Tooltip_Kick_Popup_Desc"], nil, "ANCHOR_LEFT")

    local questIndicator = CreateCheckbox("questIndicator", L["Quest_Indicator"], BetterBlizzFrames, nil, BBF.QuestIndicatorCaller)
    questIndicator:SetPoint("TOPLEFT", BetterBlizzFrames.kickPopupEnabled, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(questIndicator, L["Quest_Indicator"], L["Tooltip_Quest_Indicator_Desc"], nil, "ANCHOR_LEFT")

    local btnGap = -2
    local lastCoreButton = profilesFrame.coreText
    local foreverSection = { header = profilesFrame.foreverText }
    local retailSection = { header = profilesFrame.retailText }
    foreverSection.last = foreverSection.header
    retailSection.last = retailSection.header
    local profileButtons = {}

    for _, profile in ipairs(BBF.ProfileData) do
        local additionalNote = profile.name == "Starter" and ("|cff808080"..L["Profile_Reset_Hint"].."|r\n\n") or nil
        local button = CreateClassButton(BetterBlizzFrames, profile.class, (profile.name == "Starter" and L["Starter"] or profile.name), profile.twitchName, function()
            ShowProfileConfirmation((profile.name == "Starter" and L["Starter"] or profile.name), profile.class, function() BBF.ApplyProfile(profile.name) end, additionalNote)
        end, profile.youtubeName)
        table.insert(profileButtons, button)
        if profilesFrame.twoColumn then
            button:SetScale(0.85)
        end
        if profile.core then
            button:SetScale(0.95)
            button:SetWidth(125)
            button:SetPoint("TOP", lastCoreButton, "BOTTOM", 0, lastCoreButton == profilesFrame.coreText and -11 or btnGap)
            lastCoreButton = button
        else
            local section = profile.forever and foreverSection or retailSection
            local last = section.last
            local first = last == section.header
            if profilesFrame.twoColumn then
                button:SetSize(92, 24)
                button:SetText((CLASS_COLORS[profile.class] or "|cffffffff")..profile.name.."|r")
                if not first and not last.rowPartner then
                    button:SetPoint("LEFT", last, "RIGHT", 1, 0)
                    last.rowPartner = button
                else
                    button:SetPoint("TOPRIGHT", last, first and "BOTTOM" or "BOTTOMRIGHT", 0, first and -6 or -1)
                    section.last = button
                end
            else
                button:SetPoint("TOP", last, "BOTTOM", 0, first and -6 or btnGap)
                section.last = button
            end
        end
    end

    if profilesFrame.twoColumn then
        profilesFrame.streamerText:ClearAllPoints()
        profilesFrame.streamerText:SetPoint("TOP", lastCoreButton, "BOTTOM", 0, -12)
    end
    profilesFrame.retailText:ClearAllPoints()
    if foreverSection.last == foreverSection.header then
        profilesFrame.foreverText:Hide()
        profilesFrame.foreverText.hover:Hide()
        profilesFrame.foreverText.line:Hide()
        profilesFrame.retailText:SetPoint("TOP", profilesFrame.streamerText, "BOTTOM", 0, -3)
    else
        profilesFrame.retailText:SetPoint("TOP", foreverSection.last, profilesFrame.twoColumn and "BOTTOMRIGHT" or "BOTTOM", 0, -6)
    end

    local resetBBFButton = CreateFrame("Button", nil, BetterBlizzFrames, "UIPanelButtonTemplate")
    resetBBFButton:SetText(L["Full_Reset"])
    resetBBFButton:SetWidth(104)
    resetBBFButton:SetPoint("BOTTOM", profilesFrame, "BOTTOM", 2, 15)
    resetBBFButton:SetScript("OnClick", function()
        BBF.ShowPopup("CONFIRM_RESET_BETTERBLIZZFRAMESDB")
    end)
    CreateTooltip(resetBBFButton, L["Tooltip_Full_Reset"], "ANCHOR_TOP")
    table.insert(buttonList, { button = resetBBFButton, label = L["Full_Reset"] })
    table.insert(profileButtons, resetBBFButton)
    profilesFrame.infoText:ClearAllPoints()
    profilesFrame.infoText:SetPoint("BOTTOM", resetBBFButton, "TOP", 0, 6)

    profilesFrame:HookScript("OnShow", function()
        for _, button in ipairs(profileButtons) do
            button:Show()
        end
    end)
    profilesFrame:HookScript("OnHide", function()
        for _, button in ipairs(profileButtons) do
            button:Hide()
        end
    end)

    if BetterBlizzFramesDB.profilesPanelClosed then
        profilesFrame:Hide()
        for _, button in ipairs(profileButtons) do
            button:Hide()
        end
    end




    ----------------------
    -- Reload etc
    ----------------------
    local reloadUiButton = CreateFrame("Button", nil, BetterBlizzFrames, "UIPanelButtonTemplate")
    reloadUiButton:SetText(L["Reload_UI"])
    reloadUiButton:SetWidth(96)
    reloadUiButton:SetPoint("RIGHT", SettingsPanel.CloseButton, "LEFT", -3, 0)
    reloadUiButton:SetScript("OnClick", function()
        BetterBlizzFramesDB.reopenOptions = true
        ReloadUI()
    end)

    -- if not SettingsPanel.CloseButton.origPoint then
    --     SettingsPanel.CloseButton.origPoint, SettingsPanel.CloseButton.origRel, SettingsPanel.CloseButton.origAnchor, SettingsPanel.CloseButton.origX, SettingsPanel.CloseButton.origY = SettingsPanel.CloseButton:GetPoint()
    -- end
    -- SettingsPanel.CloseButton:ClearAllPoints()
    -- SettingsPanel.CloseButton:SetPoint("TOPRIGHT", BetterBlizzFrames, "BOTTOMRIGHT", 6, -41)
    -- BetterBlizzFrames:HookScript("OnShow", function()
    --     SettingsPanel.CloseButton:ClearAllPoints()
    --     SettingsPanel.CloseButton:SetPoint("TOPRIGHT", BetterBlizzFrames, "BOTTOMRIGHT", 6, -41)
    -- end)
    -- BetterBlizzFrames:HookScript("OnHide", function()
    --     if BetterBlizzPlates and BetterBlizzPlates:IsShown() then return end
    --     SettingsPanel.CloseButton:ClearAllPoints()
    --     SettingsPanel.CloseButton:SetPoint(SettingsPanel.CloseButton.origPoint, SettingsPanel.CloseButton.origRel, SettingsPanel.CloseButton.origAnchor, SettingsPanel.CloseButton.origX, SettingsPanel.CloseButton.origY)
    -- end)
end

local function guiCastbars()

    ----------------------
    -- Advanced settings
    ----------------------
    local firstLineX = 53
    local firstLineY = -65
    local secondLineX = 222
    local secondLineY = -360
    local thirdLineX = 391
    local thirdLineY = -655
    local fourthLineX = 560

    local BetterBlizzFramesCastbars = CreateFrame("Frame")
    BetterBlizzFramesCastbars.name = L["Castbars"]
    BetterBlizzFramesCastbars.parent = BetterBlizzFrames.name
    --InterfaceOptions_AddCategory(BetterBlizzFramesCastbars)
    local castbarsSubCategory = Settings.RegisterCanvasLayoutSubcategory(BBF.category, BetterBlizzFramesCastbars, BetterBlizzFramesCastbars.name)
    CreateTitle(BetterBlizzFramesCastbars)

    local bgImg = BetterBlizzFramesCastbars:CreateTexture(nil, "BACKGROUND")
    bgImg:SetColorTexture(0, 0, 0, 0.4)
    bgImg:SetPoint("CENTER", BetterBlizzFramesCastbars, "CENTER", -8, 4)
    bgImg:SetSize(680, 610)

    local scrollFrame = CreateFrame("ScrollFrame", nil, BetterBlizzFramesCastbars, "UIPanelScrollFrameTemplate")
    scrollFrame:SetSize(700, 612)
    scrollFrame:SetPoint("CENTER", BetterBlizzFramesCastbars, "CENTER", -20, 3)

    local contentFrame = CreateFrame("Frame", nil, scrollFrame)
    contentFrame.name = BetterBlizzFramesCastbars.name
    contentFrame:SetSize(680, 520)
    scrollFrame:SetScrollChild(contentFrame)

    local mainGuiAnchor2 = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    mainGuiAnchor2:SetPoint("TOPLEFT", 55, 20)
    mainGuiAnchor2:SetText(" ")

   ----------------------
    -- Party Castbars
    ----------------------
    local anchorSubPartyCastbar = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    anchorSubPartyCastbar:SetPoint("CENTER", mainGuiAnchor2, "CENTER", secondLineX, firstLineY)
    anchorSubPartyCastbar:SetText(L["Party_Castbars"])

    local partyCastbarBorder = CreateBorderedFrame(anchorSubPartyCastbar, 157, 386, 0, -145, contentFrame)

    local partyCastbars = contentFrame:CreateTexture(nil, "ARTWORK")
    partyCastbars:SetAtlas("ui-castingbar-filling-channel")
    partyCastbars:SetSize(110, 13)
    partyCastbars:SetPoint("BOTTOM", anchorSubPartyCastbar, "TOP", -1, 10)

    local partyCastBarScale = CreateSlider(contentFrame, L["Size"], 0.5, 1.9, 0.01, "partyCastBarScale")
    partyCastBarScale:SetPoint("TOP", anchorSubPartyCastbar, "BOTTOM", 0, -15)

    local partyCastBarXPos = CreateSlider(contentFrame, L["X_Offset"], -200, 200, 1, "partyCastBarXPos", "X")
    partyCastBarXPos:SetPoint("TOP", partyCastBarScale, "BOTTOM", 0, -15)

    local partyCastBarYPos = CreateSlider(contentFrame, L["Y_Offset"], -200, 200, 1, "partyCastBarYPos", "Y")
    partyCastBarYPos:SetPoint("TOP", partyCastBarXPos, "BOTTOM", 0, -15)

    local partyCastBarWidth = CreateSlider(contentFrame, L["Width"], 20, 200, 1, "partyCastBarWidth")
    partyCastBarWidth:SetPoint("TOP", partyCastBarYPos, "BOTTOM", 0, -15)

    local partyCastBarHeight = CreateSlider(contentFrame, L["Height"], 5, 30, 1, "partyCastBarHeight")
    partyCastBarHeight:SetPoint("TOP", partyCastBarWidth, "BOTTOM", 0, -15)

    local partyCastBarIconScale = CreateSlider(contentFrame, L["Icon_Size"], 0.4, 2, 0.01, "partyCastBarIconScale")
    partyCastBarIconScale:SetPoint("TOP", partyCastBarHeight, "BOTTOM", 0, -15)

    local partyCastbarIconXPos = CreateSlider(contentFrame, L["Icon_X_Offset"], -50, 50, 1, "partyCastbarIconXPos")
    partyCastbarIconXPos:SetPoint("TOP", partyCastBarIconScale, "BOTTOM", 0, -15)

    local partyCastbarIconYPos = CreateSlider(contentFrame, L["Icon_Y_Offset"], -50, 50, 1, "partyCastbarIconYPos")
    partyCastbarIconYPos:SetPoint("TOP", partyCastbarIconXPos, "BOTTOM", 0, -15)

    local partyCastbarSelf = CreateCheckbox("partyCastbarSelf", L["Self"], contentFrame, nil, BBF.partyCastBarTestMode)
    partyCastbarSelf:SetPoint("TOPLEFT", partyCastbarIconYPos, "BOTTOMLEFT", 10, -4)
    CreateTooltip(partyCastbarSelf, L["Tooltip_Show_Party_Castbar"])

    local partyCastBarTimer = CreateCheckbox("partyCastBarTimer", L["Timer"], contentFrame, nil, BBF.partyCastBarTestMode)
    partyCastBarTimer:SetPoint("LEFT", partyCastbarSelf.Text, "RIGHT", 10, 0)
    CreateTooltipTwo(partyCastBarTimer, L["Timer"], L["Tooltip_Castbar_Timer"] .. "\n\n|cff32f795" .. L["Right_Click_To_Open_Options"] .. "|r")
    partyCastBarTimer:HookScript("OnMouseDown", function(_, button)
        if button == "RightButton" then
            GameTooltip:Hide()
            BBF.OpenCastBarTimerOptions("partyCastBarTimer")
        end
    end)
    partyCastBarTimer.searchPopup = true
    partyCastBarTimer:HookScript("OnClick", BBF.RefreshCastBarTimerOptions)


    local showPartyCastBarIcon = CreateCheckbox("showPartyCastBarIcon", L["Icon"], contentFrame, nil, BBF.partyCastBarTestMode)
    showPartyCastBarIcon:SetPoint("TOPLEFT", partyCastbarSelf, "BOTTOMLEFT", 0, pixelsBetweenBoxes)

    anchorSubPartyCastbar.classicCastbarsParty = CreateCheckbox("classicCastbarsParty", L["Castbar_Classic"], contentFrame, nil, BBF.partyCastBarTestMode)
    anchorSubPartyCastbar.classicCastbarsParty:SetPoint("TOPLEFT", showPartyCastBarIcon, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(anchorSubPartyCastbar.classicCastbarsParty, L["Castbar_Classic"], L["Tooltip_Castbar_Classic_Party_Desc"])

    anchorSubPartyCastbar.classicCastbarsParty:HookScript("OnClick", function(self)
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local partyCastBarForceDefaultPartyFrames = CreateCheckbox("partyCastBarForceDefaultPartyFrames", L["Party_Castbar_Force_Default_Frames"], contentFrame)
    partyCastBarForceDefaultPartyFrames:SetPoint("TOPLEFT", anchorSubPartyCastbar.classicCastbarsParty, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(partyCastBarForceDefaultPartyFrames, L["Tooltip_Party_Castbar_Force_Default_Frames_Title"], L["Tooltip_Party_Castbar_Force_Default_Frames_Desc"])

    local resetPartyCastbar = CreateFrame("Button", nil, contentFrame, "UIPanelButtonTemplate")
    resetPartyCastbar:SetText(L["Reset"])
    resetPartyCastbar:SetWidth(70)
    resetPartyCastbar:SetPoint("TOP", partyCastbarBorder, "BOTTOM", 0, -2)
    resetPartyCastbar:SetScript("OnClick", function()
        partyCastBarScale:SetMinMaxValues(0.5, 1.9)
        partyCastBarXPos:SetMinMaxValues(-200, 200)
        partyCastBarYPos:SetMinMaxValues(-200, 200)
        partyCastBarWidth:SetMinMaxValues(20, 200)
        partyCastBarHeight:SetMinMaxValues(5, 30)
        partyCastBarIconScale:SetMinMaxValues(0.4, 2)
        partyCastbarIconXPos:SetMinMaxValues(-50, 50)
        partyCastbarIconYPos:SetMinMaxValues(-50, 50)
        partyCastBarScale:SetValue(1)
        partyCastBarIconScale:SetValue(1)
        partyCastBarXPos:SetValue(0)
        partyCastBarYPos:SetValue(0)
        partyCastbarIconXPos:SetValue(0)
        partyCastbarIconYPos:SetValue(0)
        partyCastBarWidth:SetValue(100)
        partyCastBarHeight:SetValue(12)
        partyCastBarTimer:SetChecked(false)
        BetterBlizzFramesDB.partyCastBarTimer = false
        BBF.CastBarTimerCaller()
    end)


   ----------------------
    -- Target Castbar
    ----------------------
    local anchorSubTargetCastbar = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    anchorSubTargetCastbar:SetPoint("CENTER", mainGuiAnchor2, "CENTER", thirdLineX, firstLineY)
    anchorSubTargetCastbar:SetText(L["Target_Castbar"])

    local targetCastbarBorder = CreateBorderedFrame(anchorSubTargetCastbar, 157, 386, 0, -145, contentFrame)

    local targetCastBar = contentFrame:CreateTexture(nil, "ARTWORK")
    targetCastBar:SetAtlas("ui-castingbar-tier1-empower-2x")
    targetCastBar:SetSize(110, 13)
    targetCastBar:SetPoint("BOTTOM", anchorSubTargetCastbar, "TOP", -1, 10)

    local targetCastBarScale = CreateSlider(contentFrame, L["Size"], 0.1, 1.9, 0.01, "targetCastBarScale")
    targetCastBarScale:SetPoint("TOP", anchorSubTargetCastbar, "BOTTOM", 0, -15)

    local targetCastBarXPos = CreateSlider(contentFrame, L["X_Offset"], -130, 130, 1, "targetCastBarXPos", "X")
    targetCastBarXPos:SetPoint("TOP", targetCastBarScale, "BOTTOM", 0, -15)

    local targetCastBarYPos = CreateSlider(contentFrame, L["Y_Offset"], -130, 130, 1, "targetCastBarYPos", "Y")
    targetCastBarYPos:SetPoint("TOP", targetCastBarXPos, "BOTTOM", 0, -15)

    local targetCastBarWidth = CreateSlider(contentFrame, L["Width"], 60, 220, 1, "targetCastBarWidth")
    targetCastBarWidth:SetPoint("TOP", targetCastBarYPos, "BOTTOM", 0, -15)

    local targetCastBarHeight = CreateSlider(contentFrame, L["Height"], 5, 30, 1, "targetCastBarHeight")
    targetCastBarHeight:SetPoint("TOP", targetCastBarWidth, "BOTTOM", 0, -15)

    local targetCastBarIconScale = CreateSlider(contentFrame, L["Icon_Size"], 0.4, 2, 0.01, "targetCastBarIconScale")
    targetCastBarIconScale:SetPoint("TOP", targetCastBarHeight, "BOTTOM", 0, -15)

    local targetCastbarIconXPos = CreateSlider(contentFrame, L["Icon_X_Offset"], -160, 160, 1, "targetCastbarIconXPos", "X")
    targetCastbarIconXPos:SetPoint("TOP", targetCastBarIconScale, "BOTTOM", 0, -15)

    local targetCastbarIconYPos = CreateSlider(contentFrame, L["Icon_Y_Offset"], -160, 160, 1, "targetCastbarIconYPos", "Y")
    targetCastbarIconYPos:SetPoint("TOP", targetCastbarIconXPos, "BOTTOM", 0, -15)

    local targetStaticCastbar = CreateCheckbox("targetStaticCastbar", L["Static"], contentFrame)
    targetStaticCastbar:SetPoint("TOPLEFT", targetCastbarIconYPos, "BOTTOMLEFT", 10, -4)
    CreateTooltip(targetStaticCastbar, L["Tooltip_Castbar_Static"])

    local targetCastBarTimer = CreateCheckbox("targetCastBarTimer", L["Timer"], contentFrame, nil, BBF.CastBarTimerCaller)
    targetCastBarTimer:SetPoint("LEFT", targetStaticCastbar.Text, "RIGHT", 10, 0)
    CreateTooltipTwo(targetCastBarTimer, L["Timer"], L["Tooltip_Castbar_Timer"] .. "\n\n|cff32f795" .. L["Right_Click_To_Open_Options"] .. "|r")
    targetCastBarTimer:HookScript("OnMouseDown", function(_, button)
        if button == "RightButton" then
            GameTooltip:Hide()
            BBF.OpenCastBarTimerOptions("targetCastBarTimer")
        end
    end)
    targetCastBarTimer.searchPopup = true
    targetCastBarTimer:HookScript("OnClick", BBF.RefreshCastBarTimerOptions)

    local targetToTCastbarAdjustment = CreateCheckbox("targetToTCastbarAdjustment", L["ToT_Offset"], contentFrame)
    targetToTCastbarAdjustment:SetPoint("TOPLEFT", targetStaticCastbar, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(targetToTCastbarAdjustment, L["Enable_ToT_Offset"], L["Tooltip_Castbar_ToT_Offset_Desc"])

    local targetToTAdjustmentOffsetY = CreateSlider(targetToTCastbarAdjustment, L["extra"], -20, 50, 1, "targetToTAdjustmentOffsetY", "Y", 55)
    targetToTAdjustmentOffsetY:SetPoint("LEFT", targetToTCastbarAdjustment.text, "RIGHT", 2, -5)
    CreateTooltipTwo(targetToTAdjustmentOffsetY, L["Tooltip_ToT_Adjustment_Offset_Y"], L["Tooltip_Castbar_ToT_Extra_Desc"])

    targetToTCastbarAdjustment:HookScript("OnClick", function(self)
        if self:GetChecked() then
            targetToTAdjustmentOffsetY:Enable()
            targetToTAdjustmentOffsetY:SetAlpha(1)
        else
            targetToTAdjustmentOffsetY:Disable()
            targetToTAdjustmentOffsetY:SetAlpha(0.5)
        end
        BBF.CastbarAdjustCaller("target")
    end)

    local targetDetachCastbar = CreateCheckbox("targetDetachCastbar", L["Castbar_Detach"], contentFrame)
    targetDetachCastbar:SetPoint("TOPLEFT", targetToTCastbarAdjustment, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    targetDetachCastbar:HookScript("OnClick", function(self)
        if self:GetChecked() then
            targetCastBarXPos:SetMinMaxValues(-900, 900)
            targetCastBarXPos:SetValue(0)
            targetCastBarYPos:SetMinMaxValues(-900, 900)
            targetCastBarYPos:SetValue(0)
            targetToTCastbarAdjustment:Disable()
            targetToTCastbarAdjustment:SetAlpha(0.5)
            targetToTAdjustmentOffsetY:Disable()
            targetToTAdjustmentOffsetY:SetAlpha(0.5)
            targetStaticCastbar:SetChecked(false)
            BetterBlizzFramesDB.targetStaticCastbar = false
        else
            targetCastBarXPos:SetMinMaxValues(-130, 130)
            targetCastBarXPos:SetValue(0)
            targetCastBarYPos:SetMinMaxValues(-130, 130)
            targetCastBarYPos:SetValue(0)
            targetToTCastbarAdjustment:Enable()
            targetToTCastbarAdjustment:SetAlpha(1)
            targetToTAdjustmentOffsetY:Enable()
            targetToTAdjustmentOffsetY:SetAlpha(1)
        end
        BBF.HideUnitCastbar("target")
        BBF.ChangeCastbarSizes()
        BBF.CastbarAdjustCaller("target")
    end)
    CreateTooltip(targetDetachCastbar, L["Tooltip_Detach_Castbar"])

    if BetterBlizzFramesDB.targetDetachCastbar then
        targetCastBarXPos:SetMinMaxValues(-900, 900)
        targetCastBarYPos:SetMinMaxValues(-900, 900)
        targetToTCastbarAdjustment:Disable()
        targetToTCastbarAdjustment:SetAlpha(0.5)
        targetToTAdjustmentOffsetY:Disable()
        targetToTAdjustmentOffsetY:SetAlpha(0.5)
        targetStaticCastbar:SetChecked(false)
        BetterBlizzFramesDB.targetStaticCastbar = false
    end
    targetStaticCastbar:HookScript("OnClick", function(self)
        if self:GetChecked() then
            targetToTCastbarAdjustment:Disable()
            targetToTCastbarAdjustment:SetAlpha(0.5)
            targetToTAdjustmentOffsetY:Disable()
            targetToTAdjustmentOffsetY:SetAlpha(0.5)
            targetDetachCastbar:SetChecked(false)
            BetterBlizzFramesDB.targetDetachCastbar = false
        else
            targetToTCastbarAdjustment:Enable()
            targetToTCastbarAdjustment:SetAlpha(1)
            targetToTAdjustmentOffsetY:Enable()
            targetToTAdjustmentOffsetY:SetAlpha(1)
        end
        BBF.HideUnitCastbar("target")
        BBF.CastbarAdjustCaller("target")
    end)
    if BetterBlizzFramesDB.targetStaticCastbar then
        targetToTCastbarAdjustment:Disable()
        targetToTCastbarAdjustment:SetAlpha(0.5)
        targetToTAdjustmentOffsetY:Disable()
        targetToTAdjustmentOffsetY:SetAlpha(0.5)
        targetDetachCastbar:SetChecked(false)
        BetterBlizzFramesDB.targetDetachCastbar = false
    end

    local hideTargetCastbar = CreateCheckbox("hideTargetCastbar", L["Hide_Bar"], contentFrame, nil, BBF.ChangeCastbarSizes)
    hideTargetCastbar:SetPoint("TOPLEFT", targetDetachCastbar, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hideTargetCastbar, L["Hide_Bar"], L["Hide_Target_Castbar"])

    local hideTargetCastbarIcon = CreateCheckbox("hideTargetCastbarIcon", L["Hide_Icon"], contentFrame, nil, BBF.ChangeCastbarSizes)
    hideTargetCastbarIcon:SetPoint("LEFT", hideTargetCastbar.text, "RIGHT", 0, 0)
    CreateTooltipTwo(hideTargetCastbarIcon, L["Hide_Icon"], L["Hide_Target_Castbar_Icon"])

    local resetTargetCastbar = CreateFrame("Button", nil, contentFrame, "UIPanelButtonTemplate")
    resetTargetCastbar:SetText(L["Reset"])
    resetTargetCastbar:SetWidth(70)
    resetTargetCastbar:SetPoint("TOP", targetCastbarBorder, "BOTTOM", 0, -2)
    resetTargetCastbar:SetScript("OnClick", function()
        targetCastBarScale:SetMinMaxValues(0.1, 1.9)
        targetCastBarXPos:SetMinMaxValues(-130, 130)
        targetCastBarYPos:SetMinMaxValues(-130, 130)
        targetCastBarWidth:SetMinMaxValues(60, 220)
        targetCastBarHeight:SetMinMaxValues(5, 30)
        targetCastBarIconScale:SetMinMaxValues(0.4, 2)
        targetCastbarIconXPos:SetMinMaxValues(-160, 160)
        targetCastbarIconYPos:SetMinMaxValues(-160, 160)
        targetToTAdjustmentOffsetY:SetMinMaxValues(-20, 50)
        targetCastBarScale:SetValue(1)
        targetCastBarIconScale:SetValue(1)
        targetCastBarXPos:SetValue(0)
        targetCastBarYPos:SetValue(0)
        targetCastbarIconXPos:SetValue(0)
        targetCastbarIconYPos:SetValue(0)
        targetCastBarWidth:SetValue(150)
        targetCastBarHeight:SetValue(10)
        targetCastBarTimer:SetChecked(false)
        BetterBlizzFramesDB.targetCastBarTimer = false
        targetStaticCastbar:SetChecked(false)
        BetterBlizzFramesDB.targetStaticCastbar = false
        targetDetachCastbar:SetChecked(false)
        BetterBlizzFramesDB.targetDetachCastbar = false
        targetToTCastbarAdjustment:Enable()
        targetToTCastbarAdjustment:SetAlpha(1)
        targetToTCastbarAdjustment:SetChecked(true)
        targetToTAdjustmentOffsetY:Enable()
        targetToTAdjustmentOffsetY:SetValue(0)
        BetterBlizzFramesDB.targetToTCastbarAdjustment = true
        BBF.HideUnitCastbar("target")
        BBF.CastBarTimerCaller()
        BBF.ChangeCastbarSizes()
    end)


    ----------------------
    -- Pet Castbars
    ----------------------
    local anchorSubPetCastbar = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    anchorSubPetCastbar:SetPoint("CENTER", mainGuiAnchor2, "CENTER", firstLineX, secondLineY - 75)
    anchorSubPetCastbar:SetText(L["Pet_Castbar"])

    local petCastbarBorder = CreateBorderedFrame(anchorSubPetCastbar, 157, 320, 0, -122, contentFrame)

    local petCastbars = contentFrame:CreateTexture(nil, "ARTWORK")
    petCastbars:SetAtlas("ui-castingbar-filling-channel")
    petCastbars:SetDesaturated(true)
    petCastbars:SetVertexColor(1, 0.25, 0.98)
    petCastbars:SetSize(110, 13)
    petCastbars:SetPoint("BOTTOM", anchorSubPetCastbar, "TOP", -1, 10)

    local petCastBarScale = CreateSlider(contentFrame, L["Size"], 0.5, 1.9, 0.01, "petCastBarScale")
    petCastBarScale:SetPoint("TOP", anchorSubPetCastbar, "BOTTOM", 0, -15)

    local petCastBarXPos = CreateSlider(contentFrame, L["X_Offset"], -200, 200, 1, "petCastBarXPos", "X")
    petCastBarXPos:SetPoint("TOP", petCastBarScale, "BOTTOM", 0, -15)

    local petCastBarYPos = CreateSlider(contentFrame, L["Y_Offset"], -200, 200, 1, "petCastBarYPos", "Y")
    petCastBarYPos:SetPoint("TOP", petCastBarXPos, "BOTTOM", 0, -15)

    local petCastBarWidth = CreateSlider(contentFrame, L["Width"], 20, 200, 1, "petCastBarWidth")
    petCastBarWidth:SetPoint("TOP", petCastBarYPos, "BOTTOM", 0, -15)

    local petCastBarHeight = CreateSlider(contentFrame, L["Height"], 5, 30, 1, "petCastBarHeight")
    petCastBarHeight:SetPoint("TOP", petCastBarWidth, "BOTTOM", 0, -15)

    local petCastBarIconScale = CreateSlider(contentFrame, L["Icon_Size"], 0.4, 2, 0.01, "petCastBarIconScale")
    petCastBarIconScale:SetPoint("TOP", petCastBarHeight, "BOTTOM", 0, -15)


    local petCastBarTimer = CreateCheckbox("petCastBarTimer", L["Timer"], contentFrame, nil, BBF.petCastBarTestMode)
    petCastBarTimer:SetPoint("TOPLEFT", petCastBarIconScale, "BOTTOMLEFT", 10, -4)
    CreateTooltip(petCastBarTimer, L["Tooltip_Castbar_Timer"])

    local showPetCastBarIcon = CreateCheckbox("showPetCastBarIcon", L["Icon"], contentFrame, nil, BBF.petCastBarTestMode)
    showPetCastBarIcon:SetPoint("TOPLEFT", petCastBarTimer, "BOTTOMLEFT", 0, pixelsBetweenBoxes)

    local petDetachCastbar = CreateCheckbox("petDetachCastbar", L["Castbar_Detach"], contentFrame, nil, BBF.petCastBarTestMode)
    petDetachCastbar:SetPoint("TOPLEFT", showPetCastBarIcon, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    petDetachCastbar:HookScript("OnClick", function(self)
        if self:GetChecked() then
            petCastBarXPos:SetMinMaxValues(-900, 900)
            petCastBarXPos:SetValue(0)
            petCastBarYPos:SetMinMaxValues(-900, 900)
            petCastBarYPos:SetValue(0)
        else
            petCastBarXPos:SetMinMaxValues(-130, 130)
            petCastBarXPos:SetValue(0)
            petCastBarYPos:SetMinMaxValues(-130, 130)
            petCastBarYPos:SetValue(0)
        end
        BBF.petCastBarTestMode()
        BBF.ChangeCastbarSizes()
    end)
    CreateTooltip(petDetachCastbar, L["Tooltip_Detach_Castbar"])

    if BetterBlizzFramesDB.petDetachCastbar then
        petCastBarXPos:SetMinMaxValues(-900, 900)
        petCastBarYPos:SetMinMaxValues(-900, 900)
    end

    local resetpetCastbar = CreateFrame("Button", nil, contentFrame, "UIPanelButtonTemplate")
    resetpetCastbar:SetText(L["Reset"])
    resetpetCastbar:SetWidth(70)
    resetpetCastbar:SetPoint("TOP", petCastbarBorder, "BOTTOM", 0, -2)
    resetpetCastbar:SetScript("OnClick", function()
        petCastBarScale:SetMinMaxValues(0.5, 1.9)
        petCastBarXPos:SetMinMaxValues(-200, 200)
        petCastBarYPos:SetMinMaxValues(-200, 200)
        petCastBarWidth:SetMinMaxValues(20, 200)
        petCastBarHeight:SetMinMaxValues(5, 30)
        petCastBarIconScale:SetMinMaxValues(0.4, 2)
        petCastBarScale:SetValue(1)
        petCastBarIconScale:SetValue(1)
        petCastBarXPos:SetValue(0)
        petCastBarYPos:SetValue(0)
        petCastBarWidth:SetValue(103)
        petCastBarHeight:SetValue(10)
        petCastBarTimer:SetChecked(false)
        petDetachCastbar:SetChecked(false)
        BetterBlizzFramesDB.petDetachCastbar = false
        BetterBlizzFramesDB.petCastBarTimer = false
        BBF.UpdatePetCastbar()
        BBF.CastBarTimerCaller()
        BBF.ChangeCastbarSizes()
    end)

   ----------------------
    -- Focus Castbar
    ----------------------
    local anchorSubFocusCastbar = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    anchorSubFocusCastbar:SetPoint("CENTER", mainGuiAnchor2, "CENTER", fourthLineX, firstLineY)
    anchorSubFocusCastbar:SetText(L["Focus_Castbar"])

    local focusCastbarBorder = CreateBorderedFrame(anchorSubFocusCastbar, 157, 386, 0, -145, contentFrame)

    local focusCastBar = contentFrame:CreateTexture(nil, "ARTWORK")
    focusCastBar:SetAtlas("ui-castingbar-full-applyingcrafting")
    focusCastBar:SetSize(110, 16)
    focusCastBar:SetPoint("BOTTOM", anchorSubFocusCastbar, "TOP", -1, 8.5)

    local focusCastBarScale = CreateSlider(contentFrame, L["Size"], 0.1, 1.9, 0.01, "focusCastBarScale")
    focusCastBarScale:SetPoint("TOP", anchorSubFocusCastbar, "BOTTOM", 0, -15)

    local focusCastBarXPos = CreateSlider(contentFrame, L["X_Offset"], -130, 130, 1, "focusCastBarXPos", "X")
    focusCastBarXPos:SetPoint("TOP", focusCastBarScale, "BOTTOM", 0, -15)

    local focusCastBarYPos = CreateSlider(contentFrame, L["Y_Offset"], -130, 130, 1, "focusCastBarYPos", "Y")
    focusCastBarYPos:SetPoint("TOP", focusCastBarXPos, "BOTTOM", 0, -15)

    local focusCastBarWidth = CreateSlider(contentFrame, L["Width"], 60, 220, 1, "focusCastBarWidth")
    focusCastBarWidth:SetPoint("TOP", focusCastBarYPos, "BOTTOM", 0, -15)

    local focusCastBarHeight = CreateSlider(contentFrame, L["Height"], 5, 30, 1, "focusCastBarHeight")
    focusCastBarHeight:SetPoint("TOP", focusCastBarWidth, "BOTTOM", 0, -15)

    local focusCastBarIconScale = CreateSlider(contentFrame, L["Icon_Size"], 0.4, 2, 0.01, "focusCastBarIconScale")
    focusCastBarIconScale:SetPoint("TOP", focusCastBarHeight, "BOTTOM", 0, -15)

    local focusCastbarIconXPos = CreateSlider(contentFrame, L["Icon_X_Offset"], -160, 160, 1, "focusCastbarIconXPos", "X")
    focusCastbarIconXPos:SetPoint("TOP", focusCastBarIconScale, "BOTTOM", 0, -15)

    local focusCastbarIconYPos = CreateSlider(contentFrame, L["Icon_Y_Offset"], -160, 160, 1, "focusCastbarIconYPos", "Y")
    focusCastbarIconYPos:SetPoint("TOP", focusCastbarIconXPos, "BOTTOM", 0, -15)

    local focusStaticCastbar = CreateCheckbox("focusStaticCastbar", L["Static"], contentFrame)
    focusStaticCastbar:SetPoint("TOPLEFT", focusCastbarIconYPos, "BOTTOMLEFT", 10, -4)
    CreateTooltip(focusStaticCastbar, L["Tooltip_Castbar_Static"])

    local focusCastBarTimer = CreateCheckbox("focusCastBarTimer", L["Timer"], contentFrame, nil, BBF.CastBarTimerCaller)
    focusCastBarTimer:SetPoint("LEFT", focusStaticCastbar.Text, "RIGHT", 10, 0)
    CreateTooltipTwo(focusCastBarTimer, L["Timer"], L["Tooltip_Castbar_Timer"] .. "\n\n|cff32f795" .. L["Right_Click_To_Open_Options"] .. "|r")
    focusCastBarTimer:HookScript("OnMouseDown", function(_, button)
        if button == "RightButton" then
            GameTooltip:Hide()
            BBF.OpenCastBarTimerOptions("focusCastBarTimer")
        end
    end)
    focusCastBarTimer.searchPopup = true
    focusCastBarTimer:HookScript("OnClick", BBF.RefreshCastBarTimerOptions)

    local focusToTCastbarAdjustment = CreateCheckbox("focusToTCastbarAdjustment", L["ToT_Offset"], contentFrame)
    focusToTCastbarAdjustment:SetPoint("TOPLEFT", focusStaticCastbar, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(focusToTCastbarAdjustment, L["Enable_ToT_Offset"], L["Tooltip_Castbar_ToT_Offset_Focus_Desc"])

    local focusToTAdjustmentOffsetY = CreateSlider(focusToTCastbarAdjustment, L["extra"], -20, 50, 1, "focusToTAdjustmentOffsetY", "Y", 55)
    focusToTAdjustmentOffsetY:SetPoint("LEFT", focusToTCastbarAdjustment.text, "RIGHT", 2, -5)
    CreateTooltipTwo(focusToTAdjustmentOffsetY, L["Tooltip_ToT_Adjustment_Offset_Y"], L["Tooltip_Castbar_ToT_Extra_Desc"])

    focusToTCastbarAdjustment:HookScript("OnClick", function(self)
        if self:GetChecked() then
            focusToTAdjustmentOffsetY:Enable()
            focusToTAdjustmentOffsetY:SetAlpha(1)
        else
            focusToTAdjustmentOffsetY:Disable()
            focusToTAdjustmentOffsetY:SetAlpha(0.5)
        end
        BBF.CastbarAdjustCaller("focus")
    end)

    local focusDetachCastbar = CreateCheckbox("focusDetachCastbar", L["Castbar_Detach"], contentFrame)
    focusDetachCastbar:SetPoint("TOPLEFT", focusToTCastbarAdjustment, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    focusDetachCastbar:HookScript("OnClick", function(self)
        if self:GetChecked() then
            focusCastBarXPos:SetMinMaxValues(-900, 900)
            focusCastBarXPos:SetValue(0)
            focusCastBarYPos:SetMinMaxValues(-900, 900)
            focusCastBarYPos:SetValue(0)
            focusToTCastbarAdjustment:Disable()
            focusToTCastbarAdjustment:SetAlpha(0.5)
            focusToTAdjustmentOffsetY:Disable()
            focusToTAdjustmentOffsetY:SetAlpha(0.5)
            focusStaticCastbar:SetChecked(false)
            BetterBlizzFramesDB.focusStaticCastbar = false
        else
            focusCastBarXPos:SetMinMaxValues(-130, 130)
            focusCastBarXPos:SetValue(0)
            focusCastBarYPos:SetMinMaxValues(-130, 130)
            focusCastBarYPos:SetValue(0)
            focusToTCastbarAdjustment:Enable()
            focusToTCastbarAdjustment:SetAlpha(1)
            focusToTAdjustmentOffsetY:Enable()
            focusToTAdjustmentOffsetY:SetAlpha(1)
        end
        BBF.HideUnitCastbar("focus")
        BBF.ChangeCastbarSizes()
        BBF.CastbarAdjustCaller("focus")
    end)
    CreateTooltip(focusDetachCastbar, L["Tooltip_Detach_Castbar"])

    if BetterBlizzFramesDB.focusDetachCastbar then
        focusCastBarXPos:SetMinMaxValues(-900, 900)
        focusCastBarYPos:SetMinMaxValues(-900, 900)
        focusToTCastbarAdjustment:Disable()
        focusToTCastbarAdjustment:SetAlpha(0.5)
        focusToTAdjustmentOffsetY:Disable()
        focusToTAdjustmentOffsetY:SetAlpha(0.5)
        focusStaticCastbar:SetChecked(false)
        BetterBlizzFramesDB.focusStaticCastbar = false
    end
    focusStaticCastbar:HookScript("OnClick", function(self)
        if self:GetChecked() then
            focusToTCastbarAdjustment:Disable()
            focusToTCastbarAdjustment:SetAlpha(0.5)
            focusToTAdjustmentOffsetY:Disable()
            focusToTAdjustmentOffsetY:SetAlpha(0.5)
            focusDetachCastbar:SetChecked(false)
            BetterBlizzFramesDB.focusDetachCastbar = false
        else
            focusToTCastbarAdjustment:Enable()
            focusToTCastbarAdjustment:SetAlpha(1)
            focusToTAdjustmentOffsetY:Enable()
            focusToTAdjustmentOffsetY:SetAlpha(1)
        end
        BBF.HideUnitCastbar("focus")
        BBF.CastbarAdjustCaller("focus")
    end)
    if BetterBlizzFramesDB.focusStaticCastbar then
        focusToTCastbarAdjustment:Disable()
        focusToTCastbarAdjustment:SetAlpha(0.5)
        focusToTAdjustmentOffsetY:Disable()
        focusToTAdjustmentOffsetY:SetAlpha(0.5)
        focusDetachCastbar:SetChecked(false)
        BetterBlizzFramesDB.focusDetachCastbar = false
    end

    local hideFocusCastbar = CreateCheckbox("hideFocusCastbar", L["Hide_Bar"], contentFrame, nil, BBF.ChangeCastbarSizes)
    hideFocusCastbar:SetPoint("TOPLEFT", focusDetachCastbar, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hideFocusCastbar, L["Hide_Bar"], L["Tooltip_Hide_Focus_Castbar"])

    local hideFocusCastbarIcon = CreateCheckbox("hideFocusCastbarIcon", L["Hide_Icon"], contentFrame, nil, BBF.ChangeCastbarSizes)
    hideFocusCastbarIcon:SetPoint("LEFT", hideFocusCastbar.text, "RIGHT", 0, 0)
    CreateTooltipTwo(hideFocusCastbarIcon, L["Hide_Icon"], L["Tooltip_Hide_Focus_Castbar_Icon"])

    local resetFocusCastbar = CreateFrame("Button", nil, contentFrame, "UIPanelButtonTemplate")
    resetFocusCastbar:SetText(L["Reset"])
    resetFocusCastbar:SetWidth(70)
    resetFocusCastbar:SetPoint("TOP", focusCastbarBorder, "BOTTOM", 0, -2)
    resetFocusCastbar:SetScript("OnClick", function()
        focusCastBarScale:SetMinMaxValues(0.1, 1.9)
        focusCastBarXPos:SetMinMaxValues(-130, 130)
        focusCastBarYPos:SetMinMaxValues(-130, 130)
        focusCastBarWidth:SetMinMaxValues(60, 220)
        focusCastBarHeight:SetMinMaxValues(5, 30)
        focusCastBarIconScale:SetMinMaxValues(0.4, 2)
        focusCastbarIconXPos:SetMinMaxValues(-160, 160)
        focusCastbarIconYPos:SetMinMaxValues(-160, 160)
        focusToTAdjustmentOffsetY:SetMinMaxValues(-20, 50)
        focusCastBarScale:SetValue(1)
        focusCastBarIconScale:SetValue(1)
        focusCastBarXPos:SetValue(0)
        focusCastBarYPos:SetValue(0)
        focusCastbarIconXPos:SetValue(0)
        focusCastbarIconYPos:SetValue(0)
        focusCastBarWidth:SetValue(150)
        focusCastBarHeight:SetValue(10)
        focusCastBarTimer:SetChecked(false)
        BetterBlizzFramesDB.focusCastBarTimer = false
        focusStaticCastbar:SetChecked(false)
        BetterBlizzFramesDB.focusStaticCastbar = false
        focusDetachCastbar:SetChecked(false)
        BetterBlizzFramesDB.focusDetachCastbar = false
        focusToTCastbarAdjustment:Enable()
        focusToTCastbarAdjustment:SetAlpha(1)
        focusToTCastbarAdjustment:SetChecked(true)
        focusToTAdjustmentOffsetY:Enable()
        focusToTAdjustmentOffsetY:SetValue(0)
        BetterBlizzFramesDB.focusToTCastbarAdjustment = true
        BBF.HideUnitCastbar("focus")
        BBF.CastBarTimerCaller()
        BBF.ChangeCastbarSizes()
    end)


   ----------------------
    -- Player Castbar
    ----------------------
    local anchorSubPlayerCastbar = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    anchorSubPlayerCastbar:SetPoint("CENTER", mainGuiAnchor2, "CENTER", firstLineX, firstLineY)
    anchorSubPlayerCastbar:SetText(L["Player_Castbar"])

    local playerCastbarBorder = CreateBorderedFrame(anchorSubPlayerCastbar, 157, 350, 0, -127, contentFrame)

    local playerCastBar = contentFrame:CreateTexture(nil, "ARTWORK")
    playerCastBar:SetAtlas("ui-castingbar-filling-standard")
    playerCastBar:SetSize(110, 13)
    playerCastBar:SetPoint("BOTTOM", anchorSubPlayerCastbar, "TOP", -1, 10)


    local playerCastBarScale = CreateSlider(contentFrame, L["Size"], 0.1, 1.9, 0.01, "playerCastBarScale")
    playerCastBarScale:SetPoint("TOP", anchorSubPlayerCastbar, "BOTTOM", 0, -15)

    local playerCastbarIconXPos = CreateSlider(contentFrame, L["Icon_X_Offset"], -200, 200, 1, "playerCastbarIconXPos", "X")
    playerCastbarIconXPos:SetPoint("TOP", playerCastBarScale, "BOTTOM", 0, -15)

    local playerCastbarIconYPos = CreateSlider(contentFrame, L["Icon_Y_Offset"], -200, 200, 1, "playerCastbarIconYPos", "Y")
    playerCastbarIconYPos:SetPoint("TOP", playerCastbarIconXPos, "BOTTOM", 0, -15)

    local playerCastBarIconScale = CreateSlider(contentFrame, L["Icon_Size"], 0.4, 2, 0.01, "playerCastBarIconScale")
    playerCastBarIconScale:SetPoint("TOP", playerCastbarIconYPos, "BOTTOM", 0, -15)

    local playerCastBarWidth = CreateSlider(contentFrame, L["Width"], 60, 230, 1, "playerCastBarWidth")
    --playerCastBarWidth:SetPoint("TOP", playerCastBarYPos, "BOTTOM", 0, -15)
    playerCastBarWidth:SetPoint("TOP", playerCastBarIconScale, "BOTTOM", 0, -15)

    local playerCastBarHeight = CreateSlider(contentFrame, L["Height"], 5, 30, 1, "playerCastBarHeight")
    playerCastBarHeight:SetPoint("TOP", playerCastBarWidth, "BOTTOM", 0, -15)

    local playerCastBarShowIcon = CreateCheckbox("playerCastBarShowIcon", L["Icon"], contentFrame, nil, BBF.ShowPlayerCastBarIcon)
    playerCastBarShowIcon:SetPoint("TOPLEFT", playerCastBarHeight, "BOTTOMLEFT", 10, -4)
    CreateTooltip(playerCastBarShowIcon, L["Tooltip_Player_Castbar_Icon"])

    local playerCastBarTimer = CreateCheckbox("playerCastBarTimer", L["Timer"], contentFrame, nil, BBF.CastBarTimerCaller)
    playerCastBarTimer:SetPoint("LEFT", playerCastBarShowIcon.Text, "RIGHT", 7, 0)
    CreateTooltipTwo(playerCastBarTimer, L["Timer"], L["Tooltip_Castbar_Timer"] .. "\n\n|cff32f795" .. L["Right_Click_To_Open_Options"] .. "|r")
    playerCastBarTimer:HookScript("OnMouseDown", function(_, button)
        if button == "RightButton" then
            GameTooltip:Hide()
            BBF.OpenCastBarTimerOptions("playerCastBarTimer")
        end
    end)
    playerCastBarTimer.searchPopup = true
    playerCastBarTimer:HookScript("OnClick", BBF.RefreshCastBarTimerOptions)

    local playerCastBarNoTextBorder = CreateCheckbox("playerCastBarNoTextBorder", L["Player_Castbar_Simple"], contentFrame, nil, BBF.ChangeCastbarSizes)
    --playerStaticCastbar:SetPoint("TOPLEFT", playerCastBarIconScale, "BOTTOMLEFT", 10, -4)
    playerCastBarNoTextBorder:SetPoint("TOPLEFT", playerCastBarShowIcon, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(playerCastBarNoTextBorder, L["Player_Castbar_Simple"], L["Tooltip_Player_Castbar_Simple_Desc"])

    local classicCastbarsPlayer = CreateCheckbox("classicCastbarsPlayer", L["Classic_Castbar"], contentFrame, nil, BBF.ChangeCastbarSizes)
    classicCastbarsPlayer:SetPoint("TOPLEFT", playerCastBarNoTextBorder, "BOTTOMLEFT", -15, pixelsBetweenBoxes)
    CreateTooltipTwo(classicCastbarsPlayer, L["Classic_Castbar"], L["Tooltip_Classic_Castbar_Desc"])

    local hidePlayerCastbar = CreateCheckbox("hidePlayerCastbar", L["Hide_Bar"], contentFrame, nil, BBF.ChangeCastbarSizes)
    hidePlayerCastbar:SetPoint("TOPLEFT", classicCastbarsPlayer, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hidePlayerCastbar, L["Hide_Bar"], L["Hide_Player_Castbar"])

    local hidePlayerCastbarIcon = CreateCheckbox("hidePlayerCastbarIcon", L["Hide_Icon"], contentFrame, nil, BBF.ChangeCastbarSizes)
    hidePlayerCastbarIcon:SetPoint("LEFT", hidePlayerCastbar.text, "RIGHT", 0, 0)
    CreateTooltipTwo(hidePlayerCastbarIcon, L["Hide_Icon"], L["Hide_Player_Castbar_Icon"])
    hidePlayerCastbar:HookScript("OnClick", function(self)
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local classicCastbarsPlayerBorder = CreateCheckbox("classicCastbarsPlayerBorder", L["Border"], classicCastbarsPlayer, nil, BBF.ChangeCastbarSizes)
    classicCastbarsPlayerBorder:SetPoint("LEFT", classicCastbarsPlayer.text, "RIGHT", 0, 0)
    CreateTooltipTwo(classicCastbarsPlayerBorder, L["Classic_Border"], L["Tooltip_Classic_Border_Desc"])

    classicCastbarsPlayer:HookScript("OnClick", function(self)
        CheckAndToggleCheckboxes(self)
        if self:GetChecked() then
            BetterBlizzFramesDB.castbarPixelBorder = nil
        end
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    local resetPlayerCastbar = CreateFrame("Button", nil, contentFrame, "UIPanelButtonTemplate")
    resetPlayerCastbar:SetText(L["Reset"])
    resetPlayerCastbar:SetWidth(70)
    resetPlayerCastbar:SetPoint("TOP", playerCastbarBorder, "BOTTOM", 0, -2)
    resetPlayerCastbar:SetScript("OnClick", function()
        playerCastBarScale:SetMinMaxValues(0.1, 1.9)
        playerCastbarIconXPos:SetMinMaxValues(-200, 200)
        playerCastbarIconYPos:SetMinMaxValues(-200, 200)
        playerCastBarIconScale:SetMinMaxValues(0.4, 2)
        playerCastBarWidth:SetMinMaxValues(60, 230)
        playerCastBarHeight:SetMinMaxValues(5, 30)
        playerCastbarIconXPos:SetValue(0)
        playerCastbarIconYPos:SetValue(0)
        playerCastBarScale:SetValue(1)
        playerCastBarIconScale:SetValue(1)
        playerCastBarWidth:SetValue(208)
        playerCastBarHeight:SetValue(11)
        playerCastBarShowIcon:SetChecked(false)
        playerCastBarTimer:SetChecked(false)
        BetterBlizzFramesDB.playerCastBarShowIcon = false
        BetterBlizzFramesDB.playerCastBarTimer = false
        BetterBlizzFramesDB.playerStaticCastbar = false
        BBF.ResetCastBarTimerPosition("playerCastBarTimer")
        --PlayerCastingBarFrame.showShield = false
        BBF.CastBarTimerCaller()
        BBF.ShowPlayerCastBarIcon()
        BBF.ChangeCastbarSizes()
    end)

    local function UpdateColorSquare(icon, r, g, b, a)
        if r and g and b and a then
            icon:SetVertexColor(r, g, b, a)
        else
            icon:SetVertexColor(r, g, b)
        end
    end

    local function OpenColorPicker(colorType, icon)
        -- Ensure originalColorData has four elements, defaulting alpha (a) to 1 if not present
        local originalColorData = BetterBlizzFramesDB[colorType] or {1, 1, 1, 1}
        if #originalColorData == 3 then
            table.insert(originalColorData, 1) -- Add default alpha value if not present
        end
        local r, g, b, a = unpack(originalColorData)

        local function updateColors()
            UpdateColorSquare(icon, r, g, b, a)
            ColorPickerFrame.Content.ColorSwatchCurrent:SetAlpha(a)
            BBF.UpdateInterruptColorSettings()
        end

        local function swatchFunc()
            r, g, b = ColorPickerFrame:GetColorRGB()
            BetterBlizzFramesDB[colorType] = {r, g, b, a}
            updateColors()
        end

        local function opacityFunc()
            a = ColorPickerFrame:GetColorAlpha()
            BetterBlizzFramesDB[colorType] = {r, g, b, a}
            updateColors()
        end

        local function cancelFunc()
            r, g, b, a = unpack(originalColorData)
            BetterBlizzFramesDB[colorType] = {r, g, b, a}
            updateColors()
        end

        ColorPickerFrame:SetupColorPickerAndShow({
            r = r, g = g, b = b, opacity = a, hasOpacity = true,
            swatchFunc = swatchFunc, opacityFunc = opacityFunc, cancelFunc = cancelFunc
        })
    end



    local castBarRecolorInterrupt = CreateCheckbox("castBarRecolorInterrupt", L["Interrupt_CD_Color"], contentFrame, nil, BBF.UpdateInterruptColorSettings)
    castBarRecolorInterrupt:SetPoint("LEFT", contentFrame, "TOPRIGHT", -455, -449)
    CreateTooltipTwo(castBarRecolorInterrupt, L["Interrupt_CD_Color"], L["Tooltip_Interrupt_CD_Color_Desc"])

    local castBarInterruptIconEnabled = CreateCheckbox("castBarInterruptIconEnabled", L["Interrupt_CD_Icon"], contentFrame, nil, BBF.UpdateInterruptIconSettings)
    castBarInterruptIconEnabled:SetPoint("BOTTOMLEFT", castBarRecolorInterrupt, "TOPLEFT", 0, -pixelsBetweenBoxes)
    CreateTooltipTwo(castBarInterruptIconEnabled, L["Interrupt_CD_Icon"], L["Tooltip_Interrupt_CD_Icon_Desc"], L["Tooltip_Interrupt_CD_Icon_Extra"])

    local castBarNoInterruptColor = CreateFrame("Button", nil, castBarRecolorInterrupt, "UIPanelButtonTemplate")
    castBarNoInterruptColor:SetText(L["Interrupt_On_CD"])
    castBarNoInterruptColor:SetPoint("TOPLEFT", castBarRecolorInterrupt, "BOTTOMRIGHT", -35, 3)
    castBarNoInterruptColor:SetSize(139, 20)
    CreateTooltip(castBarNoInterruptColor, L["Tooltip_Interrupt_On_CD"])
    local castBarNoInterruptColorIcon = contentFrame:CreateTexture(nil, "ARTWORK")
    castBarNoInterruptColorIcon:SetAtlas("newplayertutorial-icon-key")
    castBarNoInterruptColorIcon:SetSize(18, 17)
    castBarNoInterruptColorIcon:SetPoint("LEFT", castBarNoInterruptColor, "RIGHT", 0, -1)
    UpdateColorSquare(castBarNoInterruptColorIcon, unpack(BetterBlizzFramesDB["castBarNoInterruptColor"] or {1, 1, 1}))
    castBarNoInterruptColor:SetScript("OnClick", function()
        OpenColorPicker("castBarNoInterruptColor", castBarNoInterruptColorIcon)
    end)

    local castbarTestButton = CreateFrame("Button", nil, contentFrame, "GameMenuButtonTemplate")
    castbarTestButton:SetSize(132, 30)
    castbarTestButton:SetNormalFontObject("GameFontNormal")
    castbarTestButton:SetHighlightFontObject("GameFontHighlight")
    castbarTestButton:SetPoint("LEFT", castBarNoInterruptColorIcon, "RIGHT", 50, 1)
    local function UpdateCastbarTestButtonText()
        castbarTestButton:SetText(BBF.castbarTestMode and L["Stop_Test"] or L["Test_Castbars"])
    end
    castbarTestButton:SetScript("OnClick", function()
        BBF.ToggleAllCastbarTests()
        UpdateCastbarTestButtonText()
    end)
    castbarTestButton:HookScript("OnShow", UpdateCastbarTestButtonText)
    UpdateCastbarTestButtonText()
    CreateTooltipTwo(castbarTestButton, L["Test_Castbars"], L["Tooltip_Test_Castbars_Desc"], L["Tooltip_Test_Castbars_Note"])
    table.insert(buttonList, { button = castbarTestButton, label = L["Test_Castbars"] })

    local castBarDelayedInterruptColor = CreateFrame("Button", nil, castBarRecolorInterrupt, "UIPanelButtonTemplate")
    castBarDelayedInterruptColor:SetText(L["Interrupt_CD_Soon"])
    castBarDelayedInterruptColor:SetPoint("TOPLEFT", castBarNoInterruptColor, "BOTTOMLEFT", 0, -5)
    castBarDelayedInterruptColor:SetSize(139, 20)
    CreateTooltip(castBarDelayedInterruptColor, L["Tooltip_Interrupt_CD_Soon"])
    local castBarDelayedInterruptColorIcon = contentFrame:CreateTexture(nil, "ARTWORK")
    castBarDelayedInterruptColorIcon:SetAtlas("newplayertutorial-icon-key")
    castBarDelayedInterruptColorIcon:SetSize(18, 17)
    castBarDelayedInterruptColorIcon:SetPoint("LEFT", castBarDelayedInterruptColor, "RIGHT", 0, -1)
    UpdateColorSquare(castBarDelayedInterruptColorIcon, unpack(BetterBlizzFramesDB["castBarDelayedInterruptColor"] or {1, 1, 1}))
    castBarDelayedInterruptColor:SetScript("OnClick", function()
        OpenColorPicker("castBarDelayedInterruptColor", castBarDelayedInterruptColorIcon)
    end)


    -- Wrapped: extraFunc is called as (option, value), and CastbarAdjustCaller's first arg is a key.
    local buffsOnTopReverseCastbarMovement = CreateCheckbox("buffsOnTopReverseCastbarMovement", L["Buffs_On_Top_Reverse"], contentFrame, nil, function() BBF.CastbarAdjustCaller() end)
    buffsOnTopReverseCastbarMovement:SetPoint("LEFT", contentFrame, "TOPRIGHT", -470, -517)
    CreateTooltipTwo(buffsOnTopReverseCastbarMovement, L["Buffs_On_Top_Reverse"], L["Tooltip_Buffs_On_Top_Reverse_Desc"])

    local quickHideCastbars = CreateCheckbox("quickHideCastbars", L["Quick_Hide_Castbars"], contentFrame)
    quickHideCastbars:SetPoint("TOPLEFT", buffsOnTopReverseCastbarMovement, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(quickHideCastbars, L["Quick_Hide_Castbars"], L["Tooltip_Quick_Hide_Castbars_Desc"])
    quickHideCastbars:HookScript("OnClick", function()
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)
    quickHideCastbars:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            if not BetterBlizzFramesDB.quickHideCastbarsAlways then
                BetterBlizzFramesDB.quickHideCastbarsAlways = true
            else
                BetterBlizzFramesDB.quickHideCastbarsAlways = nil
            end
            if GameTooltip:IsShown() and GameTooltip:GetOwner() == self then
                self:GetScript("OnEnter")(self)
            end
        end
    end)

    local castBarTargetText = CreateCheckbox("castBarTargetText", L["Castbar_Target_Text"], contentFrame)
    castBarTargetText:SetPoint("LEFT", quickHideCastbars.text, "RIGHT", 0, 0)
    CreateTooltipTwo(castBarTargetText, L["Castbar_Target_Text"], L["Tooltip_Castbar_Target_Text_Desc"] .. "\n\n|cff32f795" .. L["Right_Click_To_Open_Options"] .. "|r")
    castBarTargetText:HookScript("OnClick", function()
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    local castBarTargetTextOptionsFrame
    local function OpenCastbarTargetTextOptions()
        if not castBarTargetTextOptionsFrame then
            castBarTargetTextOptionsFrame = CreateFrame("Frame", "BBFCastbarTargetTextOptionsFrame", UIParent, "DefaultPanelFlatTemplate")
            castBarTargetTextOptionsFrame:SetSize(410, 300)
            castBarTargetTextOptionsFrame:SetPoint("CENTER")
            castBarTargetTextOptionsFrame:SetFrameStrata("FULLSCREEN_DIALOG")
            BBF.TrackPopup(castBarTargetTextOptionsFrame)
            castBarTargetTextOptionsFrame:SetFrameLevel(550)
            castBarTargetTextOptionsFrame:SetIgnoreParentAlpha(true)
            castBarTargetTextOptionsFrame:SetTitle(L["Castbar_Target_Text_Options"])
            castBarTargetTextOptionsFrame:EnableMouse(true)
            castBarTargetTextOptionsFrame:SetMovable(true)
            castBarTargetTextOptionsFrame:SetClampedToScreen(true)
            castBarTargetTextOptionsFrame:RegisterForDrag("LeftButton")
            castBarTargetTextOptionsFrame:SetScript("OnDragStart", function(self) self:StartMoving() end)
            castBarTargetTextOptionsFrame:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)

            castBarTargetTextOptionsFrame.closeButton = CreateFrame("Button", nil, castBarTargetTextOptionsFrame, "UIPanelCloseButton")
            castBarTargetTextOptionsFrame.closeButton:SetFrameLevel((castBarTargetTextOptionsFrame.TitleContainer or castBarTargetTextOptionsFrame):GetFrameLevel() + 10)
            castBarTargetTextOptionsFrame.closeButton:SetPoint("TOPRIGHT", castBarTargetTextOptionsFrame, "TOPRIGHT", 0, 0)
            castBarTargetTextOptionsFrame.closeButton:SetScript("OnClick", function()
                castBarTargetTextOptionsFrame:Hide()
            end)

            castBarTargetTextOptionsFrame.bg = castBarTargetTextOptionsFrame:CreateTexture(nil, "BACKGROUND")
            castBarTargetTextOptionsFrame.bg:SetPoint("TOPLEFT", castBarTargetTextOptionsFrame, "TOPLEFT", 7, -3)
            castBarTargetTextOptionsFrame.bg:SetPoint("BOTTOMRIGHT", castBarTargetTextOptionsFrame, "BOTTOMRIGHT", -3, 3)
            castBarTargetTextOptionsFrame.bg:SetColorTexture(0.08, 0.08, 0.08, 1)

            local hideOnNpcs = CreateCheckbox("castBarTargetTextHideOnNpcs", L["Castbar_Target_Text_Hide_Npcs"], castBarTargetTextOptionsFrame, nil, BBF.CastbarTargetTextCaller)
            CreateTooltipTwo(hideOnNpcs, L["Castbar_Target_Text_Hide_Npcs"], L["Tooltip_Castbar_Target_Text_Hide_Npcs_Desc"])

            local showOnPlayer = CreateCheckbox("castBarTargetTextPlayer", L["Castbar_Target_Text_Player"], castBarTargetTextOptionsFrame, nil, BBF.CastbarTargetTextCaller)

            local divider = castBarTargetTextOptionsFrame:CreateTexture(nil, "ARTWORK")
            divider:SetColorTexture(1, 1, 1, 0.12)
            divider:SetWidth(1)
            divider:SetPoint("TOP", castBarTargetTextOptionsFrame, "TOP", 2, -32)
            divider:SetPoint("BOTTOM", castBarTargetTextOptionsFrame, "BOTTOM", 2, 14)

            local function CreateTargetTextColumn(x, header, toggle, key, dropdownName)
                local title = castBarTargetTextOptionsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
                title:SetPoint("TOPLEFT", castBarTargetTextOptionsFrame, "TOPLEFT", x + 4, -34)
                title:SetText(header)

                toggle:SetPoint("TOPLEFT", title, "BOTTOMLEFT", -4, -6)

                local outside = CreateCheckbox(key, L["Castbar_Target_Text_Outside"], castBarTargetTextOptionsFrame, nil, BBF.CastbarTargetTextCaller)
                outside:SetPoint("TOPLEFT", toggle, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
                CreateTooltipTwo(outside, L["Castbar_Target_Text_Outside"], L["Tooltip_Castbar_Target_Text_Outside_Desc"])

                local xPos = CreateSlider(castBarTargetTextOptionsFrame, L["X_Offset"], -100, 100, 1, key .. "XPos", "X", 150)
                xPos:SetPoint("TOPLEFT", outside, "BOTTOMLEFT", 12, -14)

                local yPos = CreateSlider(castBarTargetTextOptionsFrame, L["Y_Offset"], -100, 100, 1, key .. "YPos", "Y", 150)
                yPos:SetPoint("TOPLEFT", xPos, "BOTTOMLEFT", 0, -17)

                local size = CreateSlider(castBarTargetTextOptionsFrame, L["Size"], 6, 30, 1, key .. "Size", nil, 150)
                size:SetPoint("TOPLEFT", yPos, "BOTTOMLEFT", 0, -17)

                local anchor = CreateAnchorDropdown(
                    dropdownName,
                    castBarTargetTextOptionsFrame,
                    L["Select_Anchor_Point"],
                    key .. "Anchor",
                    function()
                        BBF.CastbarTargetTextCaller()
                    end,
                    { anchorFrame = size, x = -16, y = -40, label = L["Anchor"] }
                )

                return { outside = outside, xPos = xPos, yPos = yPos, size = size, anchor = anchor }
            end

            local targetColumn = CreateTargetTextColumn(10, L["Target_And_Focus_Arena_Names"], hideOnNpcs, "castBarTargetTextOutside", "castBarTargetTextAnchorDropdown")
            local playerColumn = CreateTargetTextColumn(212, L["Player"], showOnPlayer, "castBarTargetTextPlayerOutside", "castBarTargetTextPlayerAnchorDropdown")

            local function SetColumnEnabled(column, columnOn)
                if columnOn then
                    EnableElement(column.outside)
                else
                    DisableElement(column.outside)
                end
                local slidersOn = columnOn and column.outside:GetChecked()
                for _, slider in ipairs({ column.xPos, column.yPos, column.size }) do
                    if slidersOn then
                        EnableElement(slider)
                    else
                        DisableElement(slider)
                    end
                end
                column.anchor:SetEnabled(slidersOn and true or false)
            end

            local function UpdateTargetTextOptions()
                SetColumnEnabled(targetColumn, true)
                SetColumnEnabled(playerColumn, showOnPlayer:GetChecked())
            end

            UpdateTargetTextOptions()
            targetColumn.outside:HookScript("OnClick", UpdateTargetTextOptions)
            playerColumn.outside:HookScript("OnClick", UpdateTargetTextOptions)
            showOnPlayer:HookScript("OnClick", UpdateTargetTextOptions)

            castBarTargetTextOptionsFrame:Show()
        else
            castBarTargetTextOptionsFrame:SetShown(not castBarTargetTextOptionsFrame:IsShown())
        end
    end

    castBarTargetText:SetScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            GameTooltip:Hide()
            OpenCastbarTargetTextOptions()
        end
    end)
    castBarTargetText.searchPopup = true

    local castBarTargetHighlight = CreateCheckbox("castBarTargetHighlight", L["Castbar_Target_Highlight"], contentFrame)
    castBarTargetHighlight:SetPoint("LEFT", castBarTargetText.text, "RIGHT", 0, 0)
    CreateTooltipTwo(castBarTargetHighlight, L["Castbar_Target_Highlight"], L["Tooltip_Castbar_Target_Highlight_Desc"])
    castBarTargetHighlight:HookScript("OnClick", function()
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)
    castBarTargetHighlight:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            GameTooltip:Hide()
            BBF.OpenCastOnMeWindow(self)
        end
    end)
    castBarTargetHighlight.searchPopup = true

    local classicCastbars = CreateCheckbox("classicCastbars", L["Castbar_Classic"], contentFrame, nil, BBF.ChangeCastbarSizes)
    classicCastbars:SetPoint("TOPLEFT", quickHideCastbars, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(classicCastbars, L["Castbar_Classic"], L["Tooltip_Castbar_Classic_Target_Focus_Desc"])
    classicCastbars:HookScript("OnClick", function(self)
        if self:GetChecked() then
            BetterBlizzFramesDB.castbarPixelBorder = nil
        end
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    local classicCastbarsModernSpark = CreateCheckbox("classicCastbarsModernSpark", L["Modern_Spark"], contentFrame, nil, BBF.ChangeCastbarSizes)
    classicCastbarsModernSpark:SetPoint("LEFT", classicCastbars.text, "RIGHT", 0, 0)
    classicCastbarsModernSpark.searchParentKey = "classicCastbars"
    CreateTooltipTwo(classicCastbarsModernSpark, L["Modern_Spark"], L["Tooltip_Modern_Spark_Desc"])
    classicCastbarsModernSpark:HookScript("OnClick", function(self)
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    local unitframeCastBarNoTextBorder = CreateCheckbox("unitframeCastBarNoTextBorder", L["UnitFrame_Simple_Castbars"], contentFrame, nil, BBF.ChangeCastbarSizes)
    unitframeCastBarNoTextBorder:SetPoint("TOPLEFT", classicCastbars, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(unitframeCastBarNoTextBorder, L["UnitFrame_Simple_Castbars"], L["Tooltip_UnitFrame_Simple_Castbars_Desc"])
    unitframeCastBarNoTextBorder:HookScript("OnClick", function()
        if classicCastbars:GetChecked() then
            BetterBlizzFrames.classicCastbars = nil
            classicCastbars:SetChecked(false)
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
        if anchorSubPartyCastbar.classicCastbarsParty:GetChecked() then
            anchorSubPartyCastbar.classicCastbarsParty:SetChecked(false)
            BetterBlizzFrames.classicCastbarsParty = nil
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    classicCastbars:HookScript("OnClick", function(self)
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
            DisableElement(classicCastbarsModernSpark)
        else
            EnableElement(classicCastbarsModernSpark)
        end
        if unitframeCastBarNoTextBorder:GetChecked() then
            BetterBlizzFrames.unitframeCastBarNoTextBorder = nil
            unitframeCastBarNoTextBorder:SetChecked(false)
        end
    end)

    if not BetterBlizzFramesDB.classicCastbars then
        DisableElement(classicCastbarsModernSpark)
    end

    local recolorCastbars = CreateCheckbox("recolorCastbars", L["Recolor_Castbars"], contentFrame)
    recolorCastbars:SetPoint("TOPLEFT", unitframeCastBarNoTextBorder, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(recolorCastbars, L["Recolor_Castbars"], L["Tooltip_Recolor_Castbars_Desc"])

    local castbarCastColor = CreateColorBox(recolorCastbars, "castbarCastColor", L["Cast"], function() BBF.CastbarColorHooks() end)
    castbarCastColor:SetPoint("LEFT", recolorCastbars.text, "RIGHT", 0, 0)

    local castbarChannelColor = CreateColorBox(recolorCastbars, "castbarChannelColor", L["Channel"], function() BBF.CastbarColorHooks() end)
    castbarChannelColor:SetPoint("LEFT", castbarCastColor.text, "RIGHT", 0, 0)

    local castbarUninterruptableColor = CreateColorBox(recolorCastbars, "castbarUninterruptableColor", L["Uninterruptable"], function() BBF.CastbarColorHooks() end)
    castbarUninterruptableColor:SetPoint("LEFT", castbarChannelColor.text, "RIGHT", 0, 0)

    recolorCastbars:HookScript("OnClick", function(self)
        local enable = self:GetChecked() and 1 or 0.5
        castbarCastColor:SetAlpha(enable)
        castbarChannelColor:SetAlpha(enable)
        castbarUninterruptableColor:SetAlpha(enable)
        BBF.CastbarRecolorWidgets()
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    local raiseTargetCastbarStrata = CreateCheckbox("raiseTargetCastbarStrata", L["Raise_Castbar_Stratas"], contentFrame, nil, BBF.RaiseTargetCastbarStratas)
    raiseTargetCastbarStrata:SetPoint("TOPLEFT", recolorCastbars, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(raiseTargetCastbarStrata, L["Raise_Castbar_Stratas"], L["Tooltip_Raise_Castbar_Strata_Desc"])

    local stopCastbarShake = CreateCheckbox("stopCastbarShake", L["Stop_Castbar_Shake"], contentFrame, nil, BBF.CastbarShakeAnimationCancel)
    stopCastbarShake:SetPoint("LEFT", raiseTargetCastbarStrata.text, "RIGHT", 0, 0)
    CreateTooltipTwo(stopCastbarShake, L["Stop_Castbar_Shake"], L["Tooltip_Stop_Castbar_Shake_Desc"])

    local hideCastFinishSparkles = CreateCheckbox("hideCastFinishSparkles", L["Hide_Cast_Finish_Sparkles"], contentFrame, nil, BBF.HideCastFinishSparkles)
    hideCastFinishSparkles:SetPoint("LEFT", stopCastbarShake.text, "RIGHT", 0, 0)
    CreateTooltipTwo(hideCastFinishSparkles, L["Hide_Cast_Finish_Sparkles"], L["Tooltip_Hide_Cast_Finish_Sparkles_Desc"])
    BBF.hideCastFinishSparklesBox = hideCastFinishSparkles

    local hideCastbarTextBorder = CreateCheckbox("hideCastbarTextBorder", L["Hide_Castbar_Text_Background"], contentFrame, nil, function()
        BBF.ChangeCastbarSizes()
        BBF.UpdateCastbars()
        BBF.UpdatePetCastbar()
    end)
    hideCastbarTextBorder:SetPoint("TOPLEFT", raiseTargetCastbarStrata, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hideCastbarTextBorder, L["Hide_Castbar_Text_Background"], L["Tooltip_Hide_Castbar_Text_Background_Desc"])

    local castbarPixelBorderIcons = CreateCheckbox("castbarPixelBorderIcons", L["Pixel_Border_Cast_Icons"], contentFrame, nil, BBF.CastbarIconPixelBorders)
    castbarPixelBorderIcons:SetPoint("LEFT", hideCastbarTextBorder.text, "RIGHT", 0, 0)
    CreateTooltipTwo(castbarPixelBorderIcons, L["Pixel_Border_Cast_Icons"], L["Tooltip_Pixel_Border_Cast_Icons_Desc"])

    local hideInterruptedBy = CreateCheckbox("hideInterruptedBy", L["Hide_Who_Interrupted"], contentFrame, nil, BBF.HideInterruptedBy)
    hideInterruptedBy:SetPoint("LEFT", castbarPixelBorderIcons.text, "RIGHT", 0, 0)
    CreateTooltipTwo(hideInterruptedBy, L["Hide_Who_Interrupted"], L["Tooltip_Hide_Who_Interrupted_Desc"])

    local castbarPixelBorder = CreateCheckbox("castbarPixelBorder", L["Pixel_Border_Castbars"], contentFrame, nil, BBF.ChangeCastbarSizes)
    castbarPixelBorder:SetPoint("TOPLEFT", hideCastbarTextBorder, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(castbarPixelBorder, L["Pixel_Border_Castbars"], L["Tooltip_Pixel_Border_Castbars_Desc"])

    local castbarPixelBorderTextInside = CreateCheckbox("castbarPixelBorderTextInside", L["Pixel_Border_Castbars_Text_Inside"], castbarPixelBorder, nil, BBF.ChangeCastbarSizes)
    castbarPixelBorderTextInside:SetPoint("LEFT", castbarPixelBorder.text, "RIGHT", 0, 0)
    CreateTooltipTwo(castbarPixelBorderTextInside, L["Pixel_Border_Castbars_Text_Inside"], L["Tooltip_Pixel_Border_Castbars_Text_Inside_Desc"])

    castbarPixelBorder:HookScript("OnClick", function(self)
        if self:GetChecked() then
            BetterBlizzFramesDB.classicCastbars = nil
            BetterBlizzFramesDB.classicCastbarsPlayer = nil
            BetterBlizzFramesDB.hideCastbarTextBorder = true
            hideCastbarTextBorder:SetChecked(true)
            BetterBlizzFramesDB.castbarPixelBorderIcons = true
            castbarPixelBorderIcons:SetChecked(true)
            BBF.CastbarIconPixelBorders()
            BBF.EnableHideCastFinishSparkles()
        end
        EnableElement(castbarPixelBorderTextInside)
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    BetterBlizzFramesCastbars.rightClickTip = BetterBlizzFramesCastbars:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    BetterBlizzFramesCastbars.rightClickTip:SetPoint("BOTTOMLEFT", bgImg, "BOTTOM", -231, -36)
    BetterBlizzFramesCastbars.rightClickTip:SetText("|A:smallquestbang:20:20|a" .. L["Right_Click_Slider_Tip"])
end

local function guiForever()
    local guiForever = CreateFrame("Frame")
    guiForever.name = "FOREVER"
    guiForever.parent = BetterBlizzFrames.name
    local guiForeverCategory = Settings.RegisterCanvasLayoutSubcategory(BBF.category, guiForever, guiForever.name)
    BBF.guiForever = guiForever.name
    BBF.category.guiForeverCategory = guiForeverCategory.ID
    CreateTitle(guiForever)

    local bgImg = guiForever:CreateTexture(nil, "BACKGROUND")
    bgImg:SetColorTexture(0, 0, 0, 0.4)
    bgImg:SetPoint("CENTER", guiForever, "CENTER", -8, 4)
    bgImg:SetSize(680, 610)

    local headerText = guiForever:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
    headerText:SetPoint("TOP", guiForever, "TOP", -8, -100)
    headerText:SetText("|cffffd100" .. L["Forever_In_Development"] .. "|r")

    local bodyText = guiForever:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
    bodyText:SetPoint("TOP", headerText, "BOTTOM", 0, -20)
    bodyText:SetWidth(500)
    bodyText:SetJustifyH("CENTER")
    bodyText:SetSpacing(6)
    bodyText:SetText(L["Forever_In_Development_Desc"])

    local discordLinkEditBox = CreateFrame("EditBox", nil, guiForever, "InputBoxTemplate")
    discordLinkEditBox:SetPoint("TOP", bodyText, "BOTTOM", 0, -30)
    discordLinkEditBox:SetSize(180, 20)
    discordLinkEditBox:SetAutoFocus(false)
    discordLinkEditBox:SetFontObject("ChatFontNormal")
    discordLinkEditBox:SetText(BBF.DISCORD_LINK)
    discordLinkEditBox:SetCursorPosition(0)
    discordLinkEditBox:ClearFocus()
    discordLinkEditBox:SetScript("OnEscapePressed", function(self)
        self:ClearFocus()
    end)
    discordLinkEditBox:SetScript("OnTextChanged", function(self)
        self:SetText(BBF.DISCORD_LINK)
    end)
    discordLinkEditBox:SetScript("OnCursorChanged", function() end)
    discordLinkEditBox:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
    discordLinkEditBox:SetScript("OnMouseUp", function(self)
        if not self:IsMouseOver() then
            self:ClearFocus()
        end
    end)
end

local function CreateFeatureToggle(owner, isEnabled, toggle)
    local button = CreateFrame("Button", nil, owner:GetParent())
    button:SetSize(35, 35)
    button:SetPoint("CENTER", owner, "CENTER", -65, 29)
    button:SetFrameLevel(10)
    button.icon = button:CreateTexture(nil, "ARTWORK")
    button.icon:SetAllPoints()

    function button:Refresh()
        local enabled = isEnabled() and true or false
        self.icon:SetAtlas(enabled and "PlayerFriend" or "PlayerEnemy")
        self.icon:SetDesaturated(not enabled)
        if GameTooltip:IsOwned(self) then
            self:GetScript("OnEnter")(self)
        end
    end

    button:SetScript("OnClick", function(self)
        toggle()
        self:Refresh()
    end)
    button:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip_SetTitle(GameTooltip, isEnabled() and L["Feature_Enabled_Click_To_Disable"] or L["Feature_Disabled_Click_To_Enable"], HIGHLIGHT_FONT_COLOR, true)
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", GameTooltip_Hide)
    button:Refresh()
    return button
end

local function guiPositionAndScale()

    ----------------------
    -- Advanced settings
    ----------------------
    local firstLineX = 53
    local firstLineY = -65
    local secondLineX = 222
    local secondLineY = -385
    local thirdLineX = 391
    local thirdLineY = -655
    local fourthLineX = 560

    local BetterBlizzFramesSubPanel = CreateFrame("Frame")
    BetterBlizzFramesSubPanel.name = L["Module_Name_Advanced"]
    BetterBlizzFramesSubPanel.parent = BetterBlizzFrames.name
    --InterfaceOptions_AddCategory(BetterBlizzFramesSubPanel)
    local advancedSubCategory = Settings.RegisterCanvasLayoutSubcategory(BBF.category, BetterBlizzFramesSubPanel, BetterBlizzFramesSubPanel.name)
    BBF.category.AdvancedSettings = BetterBlizzFramesSubPanel.name
    CreateTitle(BetterBlizzFramesSubPanel)

    local bgImg = BetterBlizzFramesSubPanel:CreateTexture(nil, "BACKGROUND")
    bgImg:SetColorTexture(0, 0, 0, 0.4)
    bgImg:SetPoint("CENTER", BetterBlizzFramesSubPanel, "CENTER", -8, 4)
    bgImg:SetSize(680, 610)





    local scrollFrame = CreateFrame("ScrollFrame", nil, BetterBlizzFramesSubPanel, "UIPanelScrollFrameTemplate")
    scrollFrame:SetSize(700, 612)
    scrollFrame:SetPoint("CENTER", BetterBlizzFramesSubPanel, "CENTER", -20, 3)

    local contentFrame = CreateFrame("Frame", nil, scrollFrame)
    contentFrame.name = BetterBlizzFramesSubPanel.name
    contentFrame:SetSize(680, 640)
    scrollFrame:SetScrollChild(contentFrame)

    local mainGuiAnchor2 = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    mainGuiAnchor2:SetPoint("TOPLEFT", 55, 20)
    mainGuiAnchor2:SetText(" ")

 --[[
    ----------------------
    -- Focus Target
    ----------------------
    local anchorFocusTarget = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    anchorFocusTarget:SetPoint("CENTER", mainGuiAnchor2, "CENTER", secondLineX, firstLineY)
    anchorFocusTarget:SetText(L["Focus_ToT"])

    CreateBorderBox(anchorFocusTarget)

    local focusTargetFrameIcon = contentFrame:CreateTexture(nil, "ARTWORK")
    focusTargetFrameIcon:SetAtlas("greencross")
    focusTargetFrameIcon:SetSize(32, 32)
    focusTargetFrameIcon:SetPoint("BOTTOM", anchorFocusTarget, "TOP", 0, 0)
    focusTargetFrameIcon:SetTexCoord(0.1953125, 0.8046875, 0.1953125, 0.8046875)

    local focusToTScale = CreateSlider(contentFrame, L["Size"], 0.1, 1.9, 0.1, "focusToTScale")
    focusToTScale:SetPoint("TOP", anchorFocusTarget, "BOTTOM", 0, -15)

    local focusToTXPos = CreateSlider(contentFrame, L["X_Offset"], -100, 100, 0.5, "focusToTXPos", "X")
    focusToTXPos:SetPoint("TOP", focusToTScale, "BOTTOM", 0, -15)

    local focusToTYPos = CreateSlider(contentFrame, L["Y_Offset"], -100, 100, 0.5, "focusToTYPos", "Y")
    focusToTYPos:SetPoint("TOP", focusToTXPos, "BOTTOM", 0, -15)

    local focusToTDropdown = CreateAnchorDropdown(
        "focusToTDropdown",
        contentFrame,
        L["Select_Anchor_Point"],
        "focusToTAnchor",
        function(arg1) 
            BBF.MoveToTFrames()
        end,
        { anchorFrame = focusToTYPos, x = -16, y = -35, label = L["Anchor"] }
    )

    local combatIndicatorEnemyOnly = CreateCheckbox("combatIndicatorEnemyOnly", L["Enemies_Only"], contentFrame)
    combatIndicatorEnemyOnly:SetPoint("TOPLEFT", focusToTDropdown, "BOTTOMLEFT", 16, pixelsBetweenBoxes)
 
 ]]
 


 --[[
    ----------------------
    -- Pet Frame
    ----------------------
    local anchorPetFrame = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    anchorPetFrame:SetPoint("CENTER", mainGuiAnchor2, "CENTER", thirdLineX, firstLineY)
    anchorPetFrame:SetText(L["Pet_Frame"])

    CreateBorderBox(anchorPetFrame)

    local partyFrameIcon = contentFrame:CreateTexture(nil, "ARTWORK")
    partyFrameIcon:SetAtlas("greencross")
    partyFrameIcon:SetSize(32, 32)
    partyFrameIcon:SetPoint("BOTTOM", anchorPetFrame, "TOP", 0, 0)
    partyFrameIcon:SetTexCoord(0.1953125, 0.8046875, 0.1953125, 0.8046875)

    local petFrameScale = CreateSlider(contentFrame, L["Size"], 0.1, 1.9, 0.1, "petFrameScale")
    petFrameScale:SetPoint("TOP", anchorPetFrame, "BOTTOM", 0, -15)

    local petFrameXPos = CreateSlider(contentFrame, L["X_Offset"], -100, 100, 1, "petFrameXPos", "X")
    petFrameXPos:SetPoint("TOP", petFrameScale, "BOTTOM", 0, -15)

    local petFrameYPos = CreateSlider(contentFrame, L["Y_Offset"], -100, 100, 1, "petFrameYPos", "Y")
    petFrameYPos:SetPoint("TOP", petFrameXPos, "BOTTOM", 0, -15)

    local petFrameDropdown = CreateAnchorDropdown(
        "petFrameDropdown",
        contentFrame,
        L["Select_Anchor_Point"],
        "petFrameAnchor",
        function(arg1) 
            BBF.MoveToTFrames()
        end,
        { anchorFrame = petFrameYPos, x = -16, y = -35, label = L["Anchor"] }
    )
 
 ]]
 



   ----------------------
    -- Absorb Indicator
    ----------------------
    local anchorSubAbsorb = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    anchorSubAbsorb:SetText(L["Absorb_Indicator"])

    --CreateBorderBox(anchorSubAbsorb)
    CreateBorderedFrame(anchorSubAbsorb, 165, 313, 0, -108, contentFrame)

    local absorbIndicator = contentFrame:CreateTexture(nil, "ARTWORK")
    absorbIndicator:SetAtlas("ParagonReputation_Glow")
    absorbIndicator:SetSize(56, 56)
    absorbIndicator:SetPoint("BOTTOM", anchorSubAbsorb, "TOP", -1, -10)
    CreateTooltip(absorbIndicator, L["Tooltip_Absorb_Indicator"])

    local absorbIndicatorScale = CreateSlider(contentFrame, L["Size"], 0.1, 1.9, 0.01, "absorbIndicatorScale")
    absorbIndicatorScale:SetPoint("TOP", anchorSubAbsorb, "BOTTOM", 0, -15)

    local absorbIndicatorXPos = CreateSlider(contentFrame, L["X_Offset"], -100, 100, 1, "playerAbsorbXPos", "X")
    absorbIndicatorXPos:SetPoint("TOP", absorbIndicatorScale, "BOTTOM", 0, -15)

    local absorbIndicatorYPos = CreateSlider(contentFrame, L["Y_Offset"], -100, 100, 1, "playerAbsorbYPos", "Y")
    absorbIndicatorYPos:SetPoint("TOP", absorbIndicatorXPos, "BOTTOM", 0, -15)

    local playerAbsorbAnchorDropdown = CreateAnchorDropdown(
        "playerAbsorbAnchorDropdown",
        contentFrame,
        L["Select_Anchor_Point"],
        "playerAbsorbAnchor",
        function(arg1)
        BBF.AbsorbCaller()
    end,
        { anchorFrame = absorbIndicatorYPos, x = -16, y = -35, label = L["Anchor"] }
    )

    local absorbIndicatorTestMode = CreateCheckbox("absorbIndicatorTestMode", L["Test"], contentFrame, nil, BBF.AbsorbCaller)
    absorbIndicatorTestMode:SetPoint("TOPLEFT", playerAbsorbAnchorDropdown, "BOTTOMLEFT", 10, pixelsBetweenBoxes)
    CreateTooltipTwo(absorbIndicatorTestMode, L["Absorb_Indicator"])
    absorbIndicatorTestMode.searchExtraTerms = { L["Absorb_Indicator"] }

    local absorbIndicatorFlipIconText = CreateCheckbox("absorbIndicatorFlipIconText", L["Flip_Icon_Text"], contentFrame, nil, BBF.AbsorbCaller)
    absorbIndicatorFlipIconText:SetPoint("LEFT", absorbIndicatorTestMode.text, "RIGHT", 5, 0)




--[[
    local absorbIndicatorEnemyOnly = CreateCheckbox("absorbIndicatorEnemyOnly", L["Enemy_Only"], contentFrame)
    absorbIndicatorEnemyOnly:SetPoint("TOPLEFT", absorbIndicatorTestMode, "BOTTOMLEFT", 0, pixelsBetweenBoxes)

    local absorbIndicatorOnPlayersOnly = CreateCheckbox("absorbIndicatorOnPlayersOnly", L["Players_Only"], contentFrame)
    absorbIndicatorOnPlayersOnly:SetPoint("TOPLEFT", absorbIndicatorEnemyOnly, "BOTTOMLEFT", 0, pixelsBetweenBoxes)

]]


    --
    local playerAbsorbAmount = CreateCheckbox("playerAbsorbAmount", L["Player"], contentFrame, nil, BBF.AbsorbCaller)
    playerAbsorbAmount:SetPoint("TOPLEFT", absorbIndicatorTestMode, "BOTTOMLEFT", -5, -14)
    CreateTooltip(playerAbsorbAmount, L["Tooltip_Absorb_Show_Player"])

    local playerAbsorbIcon = CreateCheckbox("playerAbsorbIcon", L["Icon"], contentFrame, nil, BBF.AbsorbCaller)
    playerAbsorbIcon:SetPoint("TOPLEFT", playerAbsorbAmount, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(playerAbsorbIcon, L["Tooltip_Absorb_Icon"])

    local targetAbsorbAmount = CreateCheckbox("targetAbsorbAmount", L["Target"], contentFrame, nil, BBF.AbsorbCaller)
    targetAbsorbAmount:SetPoint("LEFT", playerAbsorbAmount, "RIGHT", math.max(playerAbsorbAmount.Text:GetStringWidth(), playerAbsorbIcon.Text:GetStringWidth()), 1)
    CreateTooltip(targetAbsorbAmount, L["Tooltip_Absorb_Show_Target"])

    local targetAbsorbIcon = CreateCheckbox("targetAbsorbIcon", L["Icon"], contentFrame, nil, BBF.AbsorbCaller)
    targetAbsorbIcon:SetPoint("TOPLEFT", targetAbsorbAmount, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(targetAbsorbIcon, L["Tooltip_Absorb_Icon"])

    local focusAbsorbAmount = CreateCheckbox("focusAbsorbAmount", L["Focus"], contentFrame, nil, BBF.AbsorbCaller)
    focusAbsorbAmount:SetPoint("LEFT", targetAbsorbAmount, "RIGHT", math.max(targetAbsorbAmount.Text:GetStringWidth(), targetAbsorbIcon.Text:GetStringWidth()), 1)
    CreateTooltip(focusAbsorbAmount, L["Tooltip_Absorb_Show_Focus"])

    local focusAbsorbIcon = CreateCheckbox("focusAbsorbIcon", L["Icon"], contentFrame, nil, BBF.AbsorbCaller)
    focusAbsorbIcon:SetPoint("TOPLEFT", focusAbsorbAmount, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(focusAbsorbIcon, L["Tooltip_Absorb_Icon"])










    --------------------------
    -- Combat indicator
    ----------------------
    local anchorSubOutOfCombat = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    anchorSubOutOfCombat:SetText(L["Combat_Indicator"])

    --CreateBorderBox(anchorSubOutOfCombat)
    CreateBorderedFrame(anchorSubOutOfCombat, 165, 313, 0, -108, contentFrame)

    local combatIconSub = contentFrame:CreateTexture(nil, "ARTWORK")
    combatIconSub:SetTexture("Interface\\Icons\\ABILITY_DUALWIELD")
    combatIconSub:SetSize(34, 34)
    combatIconSub:SetPoint("BOTTOM", anchorSubOutOfCombat, "TOP", 0, 1)
    CreateTooltip(combatIconSub, L["Tooltip_Combat_Indicator"])

    local combatIndicatorScale = CreateSlider(contentFrame, L["Size"], 0.1, 1.9, 0.01, "combatIndicatorScale")
    combatIndicatorScale:SetPoint("TOP", anchorSubOutOfCombat, "BOTTOM", 0, -15)

    local combatIndicatorXPos = CreateSlider(contentFrame, L["X_Offset"], -50, 50, 1, "combatIndicatorXPos", "X")
    combatIndicatorXPos:SetPoint("TOP", combatIndicatorScale, "BOTTOM", 0, -15)

    local combatIndicatorYPos = CreateSlider(contentFrame, L["Y_Offset"], -50, 50, 1, "combatIndicatorYPos", "Y")
    combatIndicatorYPos:SetPoint("TOP", combatIndicatorXPos, "BOTTOM", 0, -15)

    local combatIndicatorDropdown = CreateAnchorDropdown(
        "combatIndicatorDropdown",
        contentFrame,
        L["Select_Anchor_Point"],
        "combatIndicatorAnchor",
        function(arg1)
            BBF.CombatIndicatorCaller()
        end,
        { anchorFrame = combatIndicatorYPos, x = -16, y = -35, label = L["Anchor"] }
    )

    local combatIndicatorArenaOnly = CreateCheckbox("combatIndicatorArenaOnly", L["Arena_Only"], contentFrame)
    combatIndicatorArenaOnly:SetPoint("TOPLEFT", combatIndicatorDropdown, "BOTTOMLEFT", 5, pixelsBetweenBoxes)
    combatIndicatorArenaOnly:HookScript("OnClick", function(self)
        BBF.CombatIndicatorCaller()
    end)
    CreateTooltip(combatIndicatorArenaOnly, L["Tooltip_Arena_Only"])

    local combatIndicatorShowSap = CreateCheckbox("combatIndicatorShowSap", L["No_Combat"], contentFrame)
    combatIndicatorShowSap:SetPoint("TOPLEFT", combatIndicatorArenaOnly, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    combatIndicatorShowSap:HookScript("OnClick", function(self)
        BBF.CombatIndicatorCaller()
    end)
    CreateTooltip(combatIndicatorShowSap, L["Tooltip_No_Combat"])

    local combatIndicatorShowSwords = CreateCheckbox("combatIndicatorShowSwords", L["In_Combat"], contentFrame)
    combatIndicatorShowSwords:SetPoint("LEFT", combatIndicatorShowSap.Text, "RIGHT", 5, 0)
    combatIndicatorShowSwords:HookScript("OnClick", function(self)
        BBF.CombatIndicatorCaller()
    end)
    CreateTooltip(combatIndicatorShowSwords, L["Tooltip_In_Combat"])

    local combatIndicatorPlayersOnly = CreateCheckbox("combatIndicatorPlayersOnly", L["Players_Only"], contentFrame)
    combatIndicatorPlayersOnly:SetPoint("LEFT", combatIndicatorArenaOnly.Text, "RIGHT", 5, 0)
    combatIndicatorPlayersOnly:HookScript("OnClick", function(self)
        BBF.CombatIndicatorCaller()
    end)
    CreateTooltip(combatIndicatorPlayersOnly, L["Tooltip_Players_Only"])

    local combatIndicatorRound = CreateCheckbox("combatIndicatorRound", L["Round_Icon"], contentFrame)
    combatIndicatorRound:SetPoint("TOPLEFT", combatIndicatorShowSap, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    combatIndicatorRound:HookScript("OnClick", function(self)
        BBF.CombatIndicatorCaller()
    end)
    CreateTooltip(combatIndicatorRound, L["Tooltip_Combat_Round_Icon"])

    local combatIndicatorHumanoidOnly = CreateCheckbox("combatIndicatorHumanoidOnly", L["Humanoids_Only"], contentFrame)
    combatIndicatorHumanoidOnly:SetPoint("TOPLEFT", combatIndicatorRound, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(combatIndicatorHumanoidOnly, L["Tooltip_Humanoids_Only"])

    local combatIndicatorCampfire = CreateCheckbox("combatIndicatorCampfire", L["Combat_OOC"], combatIndicatorHumanoidOnly)
    combatIndicatorCampfire:SetPoint("LEFT", combatIndicatorHumanoidOnly.Text, "RIGHT", 5, 0)
    combatIndicatorCampfire:SetMotionScriptsWhileDisabled(true)
    combatIndicatorCampfire:HookScript("OnClick", function(self)
        BBF.CombatIndicatorCaller()
    end)
    CreateTooltipTwo(combatIndicatorCampfire, L["Show_Out_Of_Combat"], L["Tooltip_Combat_Campfire"], L["Tooltip_Needs_Humanoids_Only"])

    combatIndicatorHumanoidOnly:HookScript("OnClick", function(self)
        CheckAndToggleCheckboxes(self)
        BBF.CombatIndicatorCaller()
    end)

    local playerCombatIndicator = CreateCheckbox("playerCombatIndicator", L["Player"], contentFrame)
    playerCombatIndicator:SetPoint("TOPLEFT", combatIndicatorHumanoidOnly, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    playerCombatIndicator:HookScript("OnClick", function(self)
        BBF.CombatIndicatorCaller()
    end)

    local targetCombatIndicator = CreateCheckbox("targetCombatIndicator", L["Target"], contentFrame)
    targetCombatIndicator:SetPoint("LEFT", playerCombatIndicator.Text, "RIGHT", 0, 0)
    targetCombatIndicator:HookScript("OnClick", function(self)
        BBF.CombatIndicatorCaller()
    end)

    local focusCombatIndicator = CreateCheckbox("focusCombatIndicator", L["Focus"], contentFrame)
    focusCombatIndicator:SetPoint("LEFT", targetCombatIndicator.Text, "RIGHT", 0, 0)
    focusCombatIndicator:HookScript("OnClick", function(self)
        BBF.CombatIndicatorCaller()
    end)


    --------------------------
    -- Healer Indicator
    ----------------------
    local anchorSubHealerIndicator = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    anchorSubHealerIndicator:SetText(L["Healer_Indicator"])

    --CreateBorderBox(anchorSubHealerIndicator)
    CreateBorderedFrame(anchorSubHealerIndicator, 165, 313, 0, -108, contentFrame)

    local healerIconSub = contentFrame:CreateTexture(nil, "ARTWORK")
    healerIconSub:SetAtlas("bags-icon-addslots")
    healerIconSub:SetSize(34, 34)
    healerIconSub:SetPoint("BOTTOM", anchorSubHealerIndicator, "TOP", 0, 1)
    CreateTooltip(healerIconSub, L["Tooltip_Healer_Indicator"])

    local healerIndicatorScale = CreateSlider(contentFrame, L["Size"], 0.8, 2.5, 0.01, "healerIndicatorScale")
    healerIndicatorScale:SetPoint("TOP", anchorSubHealerIndicator, "BOTTOM", 0, -15)

    local healerIndicatorXPos = CreateSlider(contentFrame, L["X_Offset"], -50, 50, 1, "healerIndicatorXPos", "X")
    healerIndicatorXPos:SetPoint("TOP", healerIndicatorScale, "BOTTOM", 0, -15)

    local healerIndicatorYPos = CreateSlider(contentFrame, L["Y_Offset"], -50, 50, 1, "healerIndicatorYPos", "Y")
    healerIndicatorYPos:SetPoint("TOP", healerIndicatorXPos, "BOTTOM", 0, -15)

    local healerIndicatorDropdown = CreateAnchorDropdown(
        "healerIndicatorDropdown",
        contentFrame,
        L["Select_Anchor_Point"],
        "healerIndicatorAnchor",
        function(arg1)
            BBF.HealerIndicatorCaller()
        end,
        { anchorFrame = healerIndicatorYPos, x = -16, y = -35, label = L["Anchor"] }
    )

    local healerIndicatorIcon = CreateCheckbox("healerIndicatorIcon", L["Icon"], contentFrame)
    healerIndicatorIcon:SetPoint("TOPLEFT", healerIndicatorDropdown, "BOTTOMLEFT", 24, pixelsBetweenBoxes)
    healerIndicatorIcon:HookScript("OnClick", function(self)
        if self:GetChecked() and not BetterBlizzFramesDB.healerIndicator then
            BetterBlizzFramesDB.healerIndicator = true
        end
        BBF.HealerIndicatorCaller()
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)
    CreateTooltip(healerIndicatorIcon, L["Tooltip_Healer_Icon_Show"])

    local healerIndicatorPortrait = CreateCheckbox("healerIndicatorPortrait", L["Portrait"], contentFrame)
    healerIndicatorPortrait:SetPoint("LEFT", healerIndicatorIcon.Text, "RIGHT", 5, 0)
    healerIndicatorPortrait:HookScript("OnClick", function(self)
        if self:GetChecked() and not BetterBlizzFramesDB.healerIndicator then
            BetterBlizzFramesDB.healerIndicator = true
        end
        BBF.HealerIndicatorCaller()
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)
    CreateTooltip(healerIndicatorPortrait, L["Tooltip_Healer_Portrait_Change"])



    --------------------------
    -- Racial indicator
    ----------------------
    local anchorSubracialIndicator = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    anchorSubracialIndicator:SetText(L["Racial_Indicator"])

    --CreateBorderBox(anchorSubracialIndicator)
    CreateBorderedFrame(anchorSubracialIndicator, 165, 313, 0, -108, contentFrame)

    local racialIndicatorIcon = contentFrame:CreateTexture(nil, "ARTWORK")
    racialIndicatorIcon:SetTexture("Interface\\Icons\\ability_ambush")
    racialIndicatorIcon:SetSize(34, 34)
    racialIndicatorIcon:SetPoint("BOTTOM", anchorSubracialIndicator, "TOP", 0, 1)
    CreateTooltip(racialIndicatorIcon, L["Tooltip_Racial_Indicator_Enable"])

    local racialIndicatorScale = CreateSlider(contentFrame, L["Size"], 0.1, 1.9, 0.01, "racialIndicatorScale")
    racialIndicatorScale:SetPoint("TOP", anchorSubracialIndicator, "BOTTOM", 0, -15)

    local racialIndicatorXPos = CreateSlider(contentFrame, L["X_Offset"], -50, 50, 1, "racialIndicatorXPos", "X")
    racialIndicatorXPos:SetPoint("TOP", racialIndicatorScale, "BOTTOM", 0, -15)

    local racialIndicatorYPos = CreateSlider(contentFrame, L["Y_Offset"], -50, 50, 1, "racialIndicatorYPos", "Y")
    racialIndicatorYPos:SetPoint("TOP", racialIndicatorXPos, "BOTTOM", 0, -15)

    local racialIndicatorRaces = CreateMultiSelectDropdown(L["Races_Shown"], contentFrame, BBF.racialIndicatorRaces, 125, BBF.RacialIndicatorCaller, nil, 8)
    racialIndicatorRaces:SetPoint("TOP", racialIndicatorYPos, "BOTTOM", 0, -10)
    racialIndicatorRaces.searchParentKey = "racialIndicator"

    local racialIndicatorNpcTypes = CreateMultiSelectDropdown(L["NPCs_Shown"], contentFrame, BBF.racialIndicatorNpcTypes, 125, BBF.RacialIndicatorCaller)
    racialIndicatorNpcTypes:SetPoint("TOP", racialIndicatorRaces, "BOTTOM", 0, -4)
    racialIndicatorNpcTypes.searchParentKey = "racialIndicator"

    local targetRacialIndicator = CreateCheckbox("targetRacialIndicator", L["Target"], contentFrame)
    targetRacialIndicator:SetPoint("TOPLEFT", racialIndicatorYPos, "BOTTOMLEFT", 5, -76)
    targetRacialIndicator:HookScript("OnClick", function(self)
        BBF.RacialIndicatorCaller()
    end)
    CreateTooltip(targetRacialIndicator, L["Tooltip_Target"])

    local focusRacialIndicator = CreateCheckbox("focusRacialIndicator", L["Focus"], contentFrame)
    focusRacialIndicator:SetPoint("LEFT", targetRacialIndicator.Text, "RIGHT", 12, 0)
    focusRacialIndicator:HookScript("OnClick", function(self)
        BBF.RacialIndicatorCaller()
    end)
    CreateTooltip(focusRacialIndicator, L["Tooltip_Focus"])

    local racialIndicatorRaceIcons = CreateCheckbox("racialIndicatorRaceIcons", L["Race_Icon"], contentFrame)
    racialIndicatorRaceIcons:SetPoint("TOPLEFT", targetRacialIndicator, "BOTTOMLEFT", 12, pixelsBetweenBoxes)
    racialIndicatorRaceIcons:HookScript("OnClick", function(self)
        BBF.RacialIndicatorCaller()
    end)
    CreateTooltip(racialIndicatorRaceIcons, L["Tooltip_Race_Icon"])

    local racialIndicatorNpcs = CreateCheckbox("racialIndicatorNpcs", L["NPCs"], contentFrame)
    racialIndicatorNpcs:SetPoint("TOPLEFT", racialIndicatorRaceIcons, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    racialIndicatorNpcs:HookScript("OnClick", function(self)
        BBF.RacialIndicatorCaller()
    end)
    CreateTooltip(racialIndicatorNpcs, L["Tooltip_Racial_Indicator_Npcs"])

    ----------------------
    -- Castbar Interrupt Icon
    ----------------------
    local anchorSubInterruptIcon = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    anchorSubInterruptIcon:SetText(L["Interrupt_Icon_AS"])

    --CreateBorderBox(anchorSubInterruptIcon)
    CreateBorderedFrame(anchorSubInterruptIcon, 165, 313, 0, -108, contentFrame)

    local castBarInterruptIcon = contentFrame:CreateTexture(nil, "ARTWORK")
    castBarInterruptIcon:SetTexture("Interface\\Icons\\ability_kick")
    castBarInterruptIcon:SetSize(34, 34)
    castBarInterruptIcon:SetPoint("BOTTOM", anchorSubInterruptIcon, "TOP", 0, 0)
    CreateTooltip(castBarInterruptIcon, L["Show_Interrupt_Icon_Next_Castbar"])

    local castBarInterruptIconScale = CreateSlider(contentFrame, L["Size"], 0.1, 1.9, 0.01, "castBarInterruptIconScale")
    castBarInterruptIconScale:SetPoint("TOP", anchorSubInterruptIcon, "BOTTOM", 0, -15)

    local castBarInterruptIconXPos = CreateSlider(contentFrame, L["X_Offset"], -100, 100, 1, "castBarInterruptIconXPos", "X")
    castBarInterruptIconXPos:SetPoint("TOP", castBarInterruptIconScale, "BOTTOM", 0, -15)

    local castBarInterruptIconYPos = CreateSlider(contentFrame, L["Y_Offset"], -100, 100, 1, "castBarInterruptIconYPos", "Y")
    castBarInterruptIconYPos:SetPoint("TOP", castBarInterruptIconXPos, "BOTTOM", 0, -15)

    local castBarInterruptIconAnchorDropdown = CreateAnchorDropdown(
        "castBarInterruptIconAnchorDropdown",
        contentFrame,
        L["Select_Anchor_Point"],
        "castBarInterruptIconAnchor",
        function(arg1)
        BBF.UpdateInterruptIconSettings()
    end,
        { anchorFrame = castBarInterruptIconYPos, x = -16, y = -35, label = L["Anchor"] }
    )

    local castBarInterruptIconTarget = CreateCheckbox("castBarInterruptIconTarget", L["Target"], contentFrame, nil, BBF.UpdateInterruptIconSettings)
    castBarInterruptIconTarget:SetPoint("TOPLEFT", castBarInterruptIconAnchorDropdown, "BOTTOMLEFT", 24, pixelsBetweenBoxes)
    CreateTooltipTwo(castBarInterruptIconTarget, L["Show_On_Target"])

    local castBarInterruptIconFocus = CreateCheckbox("castBarInterruptIconFocus", L["Focus"], contentFrame, nil, BBF.UpdateInterruptIconSettings)
    castBarInterruptIconFocus:SetPoint("LEFT", castBarInterruptIconTarget.text, "RIGHT", 5, 0)
    CreateTooltipTwo(castBarInterruptIconFocus, L["Show_On_Focus"])

    local castBarInterruptIconShowActiveOnly = CreateCheckbox("castBarInterruptIconShowActiveOnly", L["Tooltip_Only_Show_If_Available_Desc"], contentFrame, nil, BBF.UpdateInterruptIconSettings)
    castBarInterruptIconShowActiveOnly:SetPoint("TOPLEFT", castBarInterruptIconTarget, "BOTTOMLEFT", -17, pixelsBetweenBoxes)
    CreateTooltipTwo(castBarInterruptIconShowActiveOnly, L["Tooltip_Only_Show_If_Available_Desc"], L["Tooltip_Only_Show_Available"])

    local interruptIconBorder = CreateCheckbox("interruptIconBorder", L["Border_Status_Color"], contentFrame, nil, BBF.UpdateInterruptIconSettings)
    interruptIconBorder:SetPoint("TOPLEFT", castBarInterruptIconShowActiveOnly, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(interruptIconBorder, L["Border_Status_Color"], L["Tooltip_Interrupt_Icon_Border_Desc"])

    local interruptIconRangeColor = CreateCheckbox("interruptIconRangeColor", L["Interrupt_Range_Color"], contentFrame, nil, BBF.RefreshInterruptIconRange)
    interruptIconRangeColor:SetPoint("TOPLEFT", interruptIconBorder, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(interruptIconRangeColor, L["Interrupt_Range_Color"], L["Tooltip_Interrupt_Range_Color_Desc"] .. "\n\n|cff32f795" .. L["Right_Click_More_Settings"] .. "|r")
    interruptIconRangeColor:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            BBF.OpenInterruptRangeWindow(self)
        end
    end)
    interruptIconRangeColor.searchPopup = true

    local interruptIconCDText = CreateCheckbox("interruptIconCDText", L["Custom_Timer_Text"], contentFrame, nil, BBF.UpdateInterruptIconTimers)
    interruptIconCDText:SetPoint("TOPLEFT", interruptIconRangeColor, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(interruptIconCDText, L["Custom_Timer_Text"], L["Tooltip_Interrupt_Icon_CD_Text_Desc"] .. "\n\n|cff32f795" .. L["Right_Click_More_Settings"] .. "|r")
    interruptIconCDText:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            BBF.OpenInterruptIconCDTextWindow(self)
        end
    end)
    interruptIconCDText.searchPopup = true

    ----------------------
    -- Kick Popup
    ----------------------
    local anchorSubKickPopup = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    anchorSubKickPopup:SetText(L["Kick_Popup"])

    CreateBorderedFrame(anchorSubKickPopup, 165, 313, 0, -108, contentFrame)

    local kickPopupIcon = contentFrame:CreateTexture(nil, "ARTWORK")
    kickPopupIcon:SetTexture("Interface\\Icons\\ability_kick")
    kickPopupIcon:SetSize(34, 34)
    kickPopupIcon:SetPoint("BOTTOM", anchorSubKickPopup, "TOP", 0, 0)
    CreateTooltip(kickPopupIcon, L["Tooltip_Kick_Popup_Desc"])

    local kickPopupScale = CreateSlider(contentFrame, L["Size"], 0.5, 2, 0.01, "kickPopupScale", nil, 72)
    kickPopupScale:SetPoint("TOP", anchorSubKickPopup, "BOTTOM", -35, -15)

    local kickPopupIconScale = CreateSlider(contentFrame, L["Icon"], 0.5, 2.5, 0.01, "kickPopupIconScale", nil, 72)
    kickPopupIconScale:SetPoint("LEFT", kickPopupScale, "RIGHT", 0, 0)

    local kickPopupXPos = CreateSlider(contentFrame, L["X_Offset"], -500, 500, 1, "kickPopupXPos", "X")
    kickPopupXPos:SetPoint("TOP", kickPopupScale, "BOTTOM", 35, -15)

    local kickPopupYPos = CreateSlider(contentFrame, L["Y_Offset"], -500, 500, 1, "kickPopupYPos", "Y")
    kickPopupYPos:SetPoint("TOP", kickPopupXPos, "BOTTOM", 0, -15)

    local kickPopupFontDropdown = CreateFontDropdown(
        "kickPopupFont",
        contentFrame,
        L["Default"],
        "kickPopupFont",
        function(fontPath)
            BBF.UpdateKickPopupFont()
        end,
        { anchorFrame = kickPopupYPos, x = -12, y = -13, label = L["Font"] },
        100,
        nil,
        "TOP",
        L["Default"]
    )

    local kickPopupFontOutline = CreateCheckbox("kickPopupFontOutline", L["Outline_Label"], contentFrame)
    kickPopupFontOutline:SetPoint("LEFT", kickPopupFontDropdown, "RIGHT", -2, 8)
    kickPopupFontOutline:SetScript("OnMouseDown", function(self, button)
        if button == "RightButton" and self:GetChecked() then
            local current = BetterBlizzFramesDB.kickPopupFontOutline
            if current == "THICKOUTLINE" then
                BetterBlizzFramesDB.kickPopupFontOutline = "OUTLINE"
            else
                BetterBlizzFramesDB.kickPopupFontOutline = "THICKOUTLINE"
            end
            BBF.UpdateKickPopupFont()
        end
    end)
    kickPopupFontOutline:HookScript("OnClick", function()
        BBF.UpdateKickPopupFont()
    end)
    CreateTooltip(kickPopupFontOutline, L["Tooltip_Outline_Toggle"])

    local kickPopupFontShadow = CreateCheckbox("kickPopupFontShadow", L["Shadow"], contentFrame, nil, function()
        BBF.UpdateKickPopupFont()
    end)
    kickPopupFontShadow:SetPoint("TOPLEFT", kickPopupFontOutline, "BOTTOMLEFT", 0, pixelsBetweenBoxes)

    local kickPopupTestMode = CreateCheckbox("kickPopupTestMode", L["Test"], contentFrame, nil, function()
        BBF.TestKickPopup(BetterBlizzFramesDB.kickPopupTestMode)
    end)
    kickPopupTestMode:SetPoint("TOPLEFT", kickPopupFontDropdown, "BOTTOMLEFT", 26, -2)
    CreateTooltipTwo(kickPopupTestMode, L["Kick_Popup"])
    kickPopupTestMode.searchExtraTerms = { L["Kick_Popup"] }

    local kickPopupTextColor = CreateColorBox(contentFrame, "kickPopupTextColor", L["Kick_Popup_Text_Color"], function()
        BBF.UpdateKickPopupFont()
    end)
    kickPopupTextColor:SetPoint("LEFT", kickPopupTestMode.text, "RIGHT", 2, 0)

    local kickPopupPlaySound = CreateCheckbox("kickPopupPlaySound", L["Kick_Popup_Play_Sound"], contentFrame)
    kickPopupPlaySound:SetPoint("TOPLEFT", kickPopupTestMode, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(kickPopupPlaySound, L["Tooltip_Kick_Popup_Play_Sound_Desc"])
    kickPopupPlaySound:HookScript("OnClick", function(self)
        if self:GetChecked() then
            local channel = BetterBlizzFramesDB.kickPopupSoundChannel or "Master"
            local soundName = BetterBlizzFramesDB.kickPopupSoundName
            if soundName then
                local path = LSM:Fetch(LSM.MediaType.SOUND, soundName)
                if path then PlaySoundFile(path, channel) end
            end
        end
    end)

    local kickPopupSauce = CreateCheckbox("kickPopupSauce", L["Kick_Popup_Sauce"], contentFrame)
    kickPopupSauce:SetPoint("LEFT", kickPopupPlaySound.text, "RIGHT", 2, 0)
    CreateTooltipTwo(kickPopupSauce, L["Kick_Popup_Add_Sauce"], L["Tooltip_Kick_Popup_Sauce_Desc"])
    kickPopupSauce:HookScript("OnClick", function()
        if BetterBlizzFramesDB.kickPopupTestMode then
            BBF.TestKickPopup(true)
        end
    end)

    local kickPopupSoundNameDropdown = CreateLegacySizedDropdown(contentFrame, 65)
    BBF.kickPopupSoundNameDropdown = kickPopupSoundNameDropdown
    function BBF.UpdateKickSoundDropdownText()
        local fileID = BetterBlizzFramesDB.kickPopupSoundFileID
        if fileID and fileID ~= 0 then
            kickPopupSoundNameDropdown:SetDefaultText("ID: " .. fileID)
        else
            kickPopupSoundNameDropdown:SetDefaultText(BetterBlizzFramesDB.kickPopupSoundName or "Lossa Countered")
        end
        kickPopupSoundNameDropdown:GenerateMenu()
    end
    kickPopupSoundNameDropdown:SetupMenu(function(_, rootDescription)
        rootDescription:SetScrollMode(20 * 20)
        local sounds = LSM:HashTable(LSM.MediaType.SOUND)
        local sorted = {}
        for name in pairs(sounds) do
            table.insert(sorted, name)
        end
        table.sort(sorted)
        for _, soundName in ipairs(sorted) do
            rootDescription:CreateRadio(soundName, function()
                local fileID = BetterBlizzFramesDB.kickPopupSoundFileID
                return not (fileID and fileID ~= 0) and BetterBlizzFramesDB.kickPopupSoundName == soundName
            end, function()
                BetterBlizzFramesDB.kickPopupSoundName = soundName
                BetterBlizzFramesDB.kickPopupSoundFileID = nil
                BBF.UpdateKickSoundDropdownText()
                local channel = BetterBlizzFramesDB.kickPopupSoundChannel or "Master"
                local path = LSM:Fetch(LSM.MediaType.SOUND, soundName)
                if path then PlaySoundFile(path, channel) end
            end)
        end
    end)
    BBF.UpdateKickSoundDropdownText()
    kickPopupSoundNameDropdown:SetPoint("TOPLEFT", kickPopupPlaySound, "BOTTOMLEFT", -42, -14)

    local kickPopupSoundNameLabel = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    kickPopupSoundNameLabel:SetPoint("BOTTOM", kickPopupSoundNameDropdown, "TOP", 0, 3)
    kickPopupSoundNameLabel:SetText(L["Kick_Popup_Sound"])

    local kickPopupSoundRightClick = CreateFrame("Button", nil, kickPopupSoundNameDropdown)
    kickPopupSoundRightClick:SetPoint("TOPLEFT", kickPopupSoundNameDropdown, "TOPLEFT", 17, -1)
    kickPopupSoundRightClick:SetPoint("BOTTOMRIGHT", kickPopupSoundNameDropdown, "BOTTOMRIGHT", -16, 32 - kickPopupSoundNameDropdown:GetHeight())
    kickPopupSoundRightClick:SetFrameLevel(kickPopupSoundNameDropdown:GetFrameLevel() + 5)
    kickPopupSoundRightClick:RegisterForClicks("RightButtonUp")
    kickPopupSoundRightClick:SetPassThroughButtons("LeftButton")
    kickPopupSoundRightClick:SetPropagateMouseMotion(true)
    kickPopupSoundRightClick:SetScript("OnClick", function()
        BBF.ShowPopup("BBF_KICK_POPUP_SOUND_ID")
    end)
    CreateTooltip(kickPopupSoundRightClick, L["Tooltip_Kick_Sound_ID_Right_Click"])

    local soundChannelLabels = {
        Master = L["Sound_Channel_Master"],
        SFX = L["SFX"],
        Music = L["Sound_Channel_Music"],
        Ambience = L["Sound_Channel_Ambience"],
        Dialog = L["Sound_Channel_Dialog"],
    }

    local kickPopupSoundChannelDropdown = CreateLegacySizedDropdown(contentFrame, 65)
    kickPopupSoundChannelDropdown:SetupMenu(function(_, rootDescription)
        for _, ch in ipairs({ "Master", "SFX", "Music", "Ambience", "Dialog" }) do
            rootDescription:CreateRadio(soundChannelLabels[ch] or ch, function()
                return (BetterBlizzFramesDB.kickPopupSoundChannel or "Master") == ch
            end, function()
                BetterBlizzFramesDB.kickPopupSoundChannel = ch
            end)
        end
    end)
    kickPopupSoundChannelDropdown:SetPoint("LEFT", kickPopupSoundNameDropdown, "RIGHT", -35, 0)

    local kickPopupSoundChannelLabel = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    kickPopupSoundChannelLabel:SetPoint("BOTTOM", kickPopupSoundChannelDropdown, "TOP", 0, 3)
    kickPopupSoundChannelLabel:SetText(L["Kick_Popup_Output"])

    local function UpdateKickSoundDropdownState()
        if BetterBlizzFramesDB.kickPopupPlaySound then
            kickPopupSoundNameDropdown:SetEnabled(true)
            kickPopupSoundChannelDropdown:SetEnabled(true)
            kickPopupSoundNameDropdown:SetAlpha(1)
            kickPopupSoundChannelDropdown:SetAlpha(1)
            kickPopupSoundNameLabel:SetAlpha(1)
            kickPopupSoundChannelLabel:SetAlpha(1)
        else
            kickPopupSoundNameDropdown:SetEnabled(false)
            kickPopupSoundChannelDropdown:SetEnabled(false)
            kickPopupSoundNameDropdown:SetAlpha(0.5)
            kickPopupSoundChannelDropdown:SetAlpha(0.5)
            kickPopupSoundNameLabel:SetAlpha(0.5)
            kickPopupSoundChannelLabel:SetAlpha(0.5)
        end
    end

    kickPopupPlaySound:HookScript("OnClick", function()
        UpdateKickSoundDropdownState()
    end)

    UpdateKickSoundDropdownState()

    ----------------------
    -- Quest Indicator
    ----------------------
    local anchorSubQuestIndicator = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    anchorSubQuestIndicator:SetText(L["Quest_Indicator"])

    CreateBorderedFrame(anchorSubQuestIndicator, 165, 313, 0, -108, contentFrame)

    local questIndicatorIcon = contentFrame:CreateTexture(nil, "ARTWORK")
    questIndicatorIcon:SetAtlas("QuestNormal")
    questIndicatorIcon:SetSize(34, 34)
    questIndicatorIcon:SetPoint("BOTTOM", anchorSubQuestIndicator, "TOP", 0, 1)
    CreateTooltip(questIndicatorIcon, L["Tooltip_Quest_Indicator"])

    local questIndicatorScale = CreateSlider(contentFrame, L["Size"], 0.1, 1.9, 0.01, "questIndicatorScale")
    questIndicatorScale:SetPoint("TOP", anchorSubQuestIndicator, "BOTTOM", 0, -15)

    local questIndicatorXPos = CreateSlider(contentFrame, L["X_Offset"], -50, 50, 1, "questIndicatorXPos", "X")
    questIndicatorXPos:SetPoint("TOP", questIndicatorScale, "BOTTOM", 0, -15)

    local questIndicatorYPos = CreateSlider(contentFrame, L["Y_Offset"], -50, 50, 1, "questIndicatorYPos", "Y")
    questIndicatorYPos:SetPoint("TOP", questIndicatorXPos, "BOTTOM", 0, -15)

    local questIndicatorTestMode = CreateCheckbox("questIndicatorTestMode", L["Test"], contentFrame, nil, BBF.QuestIndicatorCaller)
    questIndicatorTestMode:SetPoint("TOPLEFT", questIndicatorYPos, "BOTTOMLEFT", 10, -4)
    CreateTooltipTwo(questIndicatorTestMode, L["Quest_Indicator"])
    questIndicatorTestMode.searchExtraTerms = { L["Quest_Indicator"] }

    ----------------------
    -- Class Indicator
    ----------------------
    local anchorSubClassIndicator = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    anchorSubClassIndicator:SetText(L["Class_Indicator"])
    CreateBorderedFrame(anchorSubClassIndicator, 165, 313, 0, -108, contentFrame)

    do
        local icon = contentFrame:CreateTexture(nil, "ARTWORK")
        BBF.SetClassIndicatorIcon(icon, "player")
        icon:SetSize(34, 34)
        icon:SetPoint("BOTTOM", anchorSubClassIndicator, "TOP", 0, 1)
        CreateTooltip(icon, L["Tooltip_Class_Indicator_Enable"])

        local scale = CreateSlider(contentFrame, L["Size"], 0.1, 1.9, 0.01, "classIndicatorScale")
        scale:SetPoint("TOP", anchorSubClassIndicator, "BOTTOM", 0, -15)

        local xPos = CreateSlider(contentFrame, L["X_Offset"], -50, 50, 1, "classIndicatorXPos", "X")
        xPos:SetPoint("TOP", scale, "BOTTOM", 0, -15)

        local yPos = CreateSlider(contentFrame, L["Y_Offset"], -50, 50, 1, "classIndicatorYPos", "Y")
        yPos:SetPoint("TOP", xPos, "BOTTOM", 0, -15)

        local target = CreateCheckbox("targetClassIndicator", L["Target"], contentFrame, nil, BBF.ClassIndicatorCaller)
        target:SetPoint("TOPLEFT", yPos, "BOTTOMLEFT", 5, -4)
        CreateTooltip(target, L["Tooltip_Target"])

        local focus = CreateCheckbox("focusClassIndicator", L["Focus"], contentFrame, nil, BBF.ClassIndicatorCaller)
        focus:SetPoint("LEFT", target.Text, "RIGHT", 12, 0)
        CreateTooltip(focus, L["Tooltip_Focus"])

        local classColorBorder = CreateCheckbox("classIndicatorClassColorBorder", L["Class_Color_Border"], contentFrame, nil, BBF.ClassIndicatorCaller)
        classColorBorder:SetPoint("TOPLEFT", target, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
        CreateTooltip(classColorBorder, L["Class_Color_Border"])
    end

    BBF.LayoutSettingsBoxes({
        anchorSubAbsorb,
        anchorSubOutOfCombat,
        anchorSubHealerIndicator,
        anchorSubracialIndicator,
        anchorSubInterruptIcon,
        anchorSubKickPopup,
        anchorSubQuestIndicator,
        anchorSubClassIndicator,
    }, mainGuiAnchor2, { firstLineX, secondLineX, thirdLineX, fourthLineX }, { firstLineY, secondLineY })

    local reloadUiButton2 = CreateFrame("Button", nil, BetterBlizzFramesSubPanel, "UIPanelButtonTemplate")
    reloadUiButton2:SetText(L["Reload_UI"])
    reloadUiButton2:SetWidth(85)
    reloadUiButton2:SetPoint("TOP", BetterBlizzFramesSubPanel, "BOTTOMRIGHT", -140, -9)
    reloadUiButton2:SetScript("OnClick", function()
        BetterBlizzFramesDB.reopenOptions = true
        ReloadUI()
    end)

    local resetBBFButton = CreateFrame("Button", nil, BetterBlizzFramesSubPanel, "UIPanelButtonTemplate")
    resetBBFButton:SetText(L["Reset_BetterBlizzFrames"])
    resetBBFButton:SetWidth(165)
    resetBBFButton:SetPoint("RIGHT", reloadUiButton2, "LEFT", -533, 0)
    resetBBFButton:SetScript("OnClick", function()
        BBF.ShowPopup("CONFIRM_RESET_BETTERBLIZZFRAMESDB")
    end)
    CreateTooltip(resetBBFButton, L["Tooltip_Full_Reset"])

    BetterBlizzFramesSubPanel.rightClickTip = BetterBlizzFramesSubPanel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    BetterBlizzFramesSubPanel.rightClickTip:SetPoint("RIGHT", reloadUiButton2, "LEFT", -80, -2)
    BetterBlizzFramesSubPanel.rightClickTip:SetText("|A:smallquestbang:20:20|a" .. L["Right_Click_Slider_Tip"])
    do
        local ft = { toggles = {} }
        function ft.CheckboxToggle(option)
            return function() return BetterBlizzFramesDB[option] end, function()
                local checkbox = checkboxByOption[option]
                if checkbox then
                    checkbox:Click()
                end
            end
        end
        table.insert(ft.toggles, CreateFeatureToggle(anchorSubAbsorb, ft.CheckboxToggle("absorbIndicator")))
        anchorSubAbsorb.featureOption = "absorbIndicator"
        table.insert(ft.toggles, CreateFeatureToggle(anchorSubOutOfCombat, ft.CheckboxToggle("combatIndicator")))
        anchorSubOutOfCombat.featureOption = "combatIndicator"
        table.insert(ft.toggles, CreateFeatureToggle(anchorSubHealerIndicator, ft.CheckboxToggle("healerIndicator")))
        anchorSubHealerIndicator.featureOption = "healerIndicator"
        table.insert(ft.toggles, CreateFeatureToggle(anchorSubracialIndicator, ft.CheckboxToggle("racialIndicator")))
        anchorSubracialIndicator.featureOption = "racialIndicator"
        table.insert(ft.toggles, CreateFeatureToggle(anchorSubClassIndicator, ft.CheckboxToggle("classIndicator")))
        anchorSubClassIndicator.featureOption = "classIndicator"
        table.insert(ft.toggles, CreateFeatureToggle(anchorSubInterruptIcon, ft.CheckboxToggle("castBarInterruptIconEnabled")))
        anchorSubInterruptIcon.featureOption = "castBarInterruptIconEnabled"
        table.insert(ft.toggles, CreateFeatureToggle(anchorSubKickPopup, ft.CheckboxToggle("kickPopupEnabled")))
        anchorSubKickPopup.featureOption = "kickPopupEnabled"
        table.insert(ft.toggles, CreateFeatureToggle(anchorSubQuestIndicator, ft.CheckboxToggle("questIndicator")))
        anchorSubQuestIndicator.featureOption = "questIndicator"

        function ft.Refresh()
            for _, toggle in ipairs(ft.toggles) do
                toggle:Refresh()
            end
        end
        BetterBlizzFramesSubPanel:HookScript("OnShow", ft.Refresh)
        hooksecurefunc(SettingsPanel, "DisplayLayout", function()
            if BetterBlizzFramesSubPanel:IsVisible() then
                ft.Refresh()
            end
        end)
    end
end

local function guiFrameLook()
    ----------------------
    -- Font & Texture
    ----------------------
    local guiFrameLook = CreateFrame("Frame")
    guiFrameLook.name = L["Module_Name_Font_Texture"]
    guiFrameLook.parent = BetterBlizzFrames.name
    --InterfaceOptions_AddCategory(guiFrameAuras)
    local aurasSubCategory = Settings.RegisterCanvasLayoutSubcategory(BBF.category, guiFrameLook, guiFrameLook.name)
    CreateTitle(guiFrameLook)

    local bgImg = guiFrameLook:CreateTexture(nil, "BACKGROUND")
    bgImg:SetColorTexture(0, 0, 0, 0.4)
    bgImg:SetPoint("CENTER", guiFrameLook, "CENTER", -8, 4)
    bgImg:SetSize(680, 610)

    local scrollFrame = CreateFrame("ScrollFrame", nil, guiFrameLook, "UIPanelScrollFrameTemplate")
    scrollFrame:SetSize(700, 612)
    scrollFrame:SetPoint("CENTER", guiFrameLook, "CENTER", -20, 3)

    local contentFrame = CreateFrame("Frame", nil, scrollFrame)
    contentFrame.name = guiFrameLook.name
    contentFrame:SetSize(680, 600)
    scrollFrame:SetScrollChild(contentFrame)

    local function CreateSectionHeader(text, atlas, iconWidth, iconHeight, relativeTo, relativePoint, x, y)
        local header = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        header:SetPoint("TOPLEFT", relativeTo, relativePoint, x, y)
        header:SetText(text)
        header:SetFont(fontLarge, 16)
        header:SetTextColor(1, 1, 1)
        local icon = contentFrame:CreateTexture(nil, "ARTWORK")
        icon:SetAtlas(atlas)
        icon:SetSize(iconWidth, iconHeight)
        icon:SetPoint("RIGHT", header, "LEFT", -3, -1)
        return header
    end

    local rightClickHint = "\n\n|cff32f795" .. L["Right_Click_More_Settings"] .. "|r"

    local fontSizeOptions = { "DEFAULT" }
    for i = 6, 24 do
        table.insert(fontSizeOptions, tostring(i))
    end
    local outlineOptions = { "DEFAULT", "THICKOUTLINE", "OUTLINE", "" }

    local function SetWidgetEnabled(widget, enabled)
        widget:SetAlpha(enabled and 1 or 0.5)
        if widget.LabelText then
            widget.LabelText:SetAlpha(enabled and 1 or 0.5)
        end
        if widget:GetObjectType() ~= "Frame" then
            widget:SetEnabled(enabled)
        end
    end

    local function AddPopup(checkbox, key)
        local f = CreateSettingsPopup("BBFFontTexture" .. key .. "Window", checkbox.Text:GetText(), 260, 97, checkbox)
        f:SetWidth(Clamp(f:GetTitleText():GetUnboundedStringWidth() + 60, 260, 340))
        f.y = -32
        f.widgets = {}
        function f.Add(widget, requires)
            widget.bbfRequires = type(requires) == "function" and requires or nil
            table.insert(f.widgets, widget)
            return widget
        end
        function f.Refresh()
            local on = checkbox:GetChecked() and true or false
            for _, widget in ipairs(f.widgets) do
                SetWidgetEnabled(widget, on and (not widget.bbfRequires or widget.bbfRequires()) and true or false)
            end
        end
        function f.Finish()
            f:SetHeight(math.max(97, 12 - f.y))
            f.Refresh()
        end
        f:HookScript("OnShow", f.Refresh)
        checkbox:HookScript("OnClick", f.Refresh)
        checkbox:HookScript("OnMouseDown", function(self, button)
            if button == "RightButton" and self:IsEnabled() then
                ShowSettingsPopup(f, self)
            end
        end)
        f.Refresh()
        return f
    end

    local function FitWidth(f, width)
        f:SetWidth(math.max(f:GetWidth(), width))
    end

    local function PlaceRight(f, dropdown, second)
        if second then
            second:ClearAllPoints()
            second:SetPoint("RIGHT", f, "TOPRIGHT", -20, f.y - 14)
        end
        dropdown:ClearAllPoints()
        dropdown:SetPoint("RIGHT", second or f, second and "LEFT" or "TOPRIGHT", second and 0 or -20, second and 0 or f.y - 14)
        f.y = f.y - 30
    end

    local function AddRow(f, text, dropdown, second)
        local label = dropdown.LabelText or f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        dropdown.LabelText = label
        label:SetFont(fontSmall, 13)
        label:SetText(string.format(L["Label_Colon"], text))
        label:ClearAllPoints()
        label:SetPoint("LEFT", f, "TOPLEFT", 25, f.y - 14)
        PlaceRight(f, dropdown, second)
        FitWidth(f, label:GetStringWidth() + 210)
    end

    local function AddCheck(f, checkbox, beside)
        checkbox:SetPoint("TOPLEFT", f, "TOPLEFT", 21, f.y)
        local width = checkbox.Text:GetStringWidth() + 64
        if beside then
            beside:SetPoint("LEFT", checkbox.Text, "RIGHT", 2, 0)
            width = width + beside:GetWidth() + (beside:GetObjectType() == "CheckButton" and beside.Text:GetStringWidth() or 0)
        end
        FitWidth(f, width)
        f.y = f.y - 24
    end

    local function AddCheckRow(f, checkbox, dropdown, swatch)
        checkbox:SetPoint("LEFT", f, "TOPLEFT", 21, f.y - 14)
        local width = checkbox.Text:GetStringWidth() + dropdown:GetWidth() + 74
        if swatch then
            swatch:SetWidth(22)
            swatch:SetPoint("LEFT", checkbox.Text, "RIGHT", 0, 0)
            width = width + 22
        end
        PlaceRight(f, dropdown)
        FitWidth(f, width)
    end

    local function AddHeader(f, text)
        if f.y < -32 then
            f.y = f.y - 8
        end
        local header = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        header:SetPoint("TOPLEFT", f, "TOPLEFT", 25, f.y - 2)
        header:SetFont(fontLarge, 14)
        header:SetTextColor(1, 1, 1)
        header:SetText(text)
        f.y = f.y - 20
    end

    local function AddColors(f, first, second)
        first:SetPoint("TOPLEFT", f, "TOPLEFT", 21, f.y - 2)
        second:SetPoint("LEFT", first.text, "RIGHT", 14, 0)
        FitWidth(f, first.text:GetStringWidth() + second.text:GetStringWidth() + 103)
        f.y = f.y - 24
    end

    local function AddFontRows(f, prefix, func, outlineTwin, sizeTwin)
        local font = f.Add(CreateFontDropdown(prefix .. "Font", f, L["Default"], prefix .. "Font", func,
            { anchorFrame = f, x = 0, y = 0, label = L["Font"] }, nil, nil, nil, L["Default"]))
        AddRow(f, L["Font"], font)
        local function AddPair(name, text, suffix, options, twin)
            local dropdown = f.Add(CreateSimpleDropdown(name, f, text, prefix .. suffix, options, func, { anchorFrame = f, x = 0, y = 0 }, twin and 77.5 or 155))
            local second = twin and f.Add(CreateSimpleDropdown(name, f, "", twin, options, func, { anchorFrame = f, x = 0, y = 0 }, 77.5))
            AddRow(f, text, dropdown, second)
            return dropdown, second
        end
        local outline, secondOutline = AddPair("FontOutlineDropdown", L["Outline_Label"], "FontOutline", outlineOptions, outlineTwin)
        local size, secondSize = AddPair("FontSizeDropdown", L["Size"], "FontSize", fontSizeOptions, sizeTwin)
        return outline, secondOutline, size, secondSize
    end

    local textureDropdowns = {}

    local function AddTextureDropdown(f, settingKey, func, requires, topOptions)
        local dropdown = CreateTextureDropdown(settingKey, f, L["Select_Texture"], settingKey, func,
            { anchorFrame = f, x = 0, y = 0, label = L["Texture"] }, nil, nil, topOptions)
        textureDropdowns[settingKey] = f.Add(dropdown, requires)
        return dropdown
    end

    local function AddTextureRow(f, settingKey, func, text, requires, topOptions)
        local dropdown = AddTextureDropdown(f, settingKey, func, requires, topOptions)
        AddRow(f, text or L["Texture"], dropdown)
        return dropdown
    end

    local function AddSingleTexture(f, settingKey, func)
        f.y = -44
        AddTextureRow(f, settingKey, func)
        f.Finish()
    end

    local function ReloadWhenOff(self)
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end

    local function AddShadowBox(f, key, func)
        local shadow = f.Add(CreateCheckbox(key, L["Font_Shadow"], f, nil, func or BBF.SetCustomFonts))
        AddCheck(f, shadow)
        CreateTooltipTwo(shadow, L["Font_Shadow"], L["Tooltip_Font_Shadow_Desc"])
        return shadow
    end

    ----------------------
    -- Fonts
    ----------------------
    local fontsText = CreateSectionHeader(L["Fonts"], "transmog-icon-chat", 20, 20, contentFrame, "TOPLEFT", 57, -7)

    local changeUnitFrameFont = CreateCheckbox("changeUnitFrameFont", L["Tooltip_Change_UnitFrame_Font_Desc"], contentFrame)
    changeUnitFrameFont:SetPoint("TOPLEFT", fontsText, "BOTTOMLEFT", -24, pixelsOnFirstBox)
    CreateTooltipTwo(changeUnitFrameFont, L["Tooltip_Change_UnitFrame_Font_Desc"], L["Tooltip_Change_UnitFrame_Font_Etc_Desc"] .. rightClickHint)
    changeUnitFrameFont:HookScript("OnClick", function(self)
        BBF.SetCustomFonts()
        ReloadWhenOff(self)
    end)
    do
        local f = AddPopup(changeUnitFrameFont, "UnitFrameFont")
        AddFontRows(f, "unitFrame", BBF.SetCustomFonts)
        local color = f.Add(CreateCheckbox("unitFrameFontColor", L["FontTexture_Color_Text"], f))
        CreateTooltipTwo(color, L["FontTexture_Color_Text"], L["Tooltip_UnitFrame_Font_Color_Desc"])
        color:HookScript("OnClick", function()
            BBF.FontColors()
            f.Refresh()
        end)
        local levelFont = f.Add(CreateCheckbox("changeUnitFrameFontLevel", L["Tooltip_Change_UnitFrame_Level_Font_Desc"], f))
        CreateTooltipTwo(levelFont, L["Tooltip_Change_UnitFrame_Level_Font_Desc"], L["Tooltip_Change_UnitFrame_Level_Font_Etc_Desc"])
        levelFont:HookScript("OnClick", function(self)
            BBF.SetCustomFonts()
            ReloadWhenOff(self)
        end)
        local colorLvl = f.Add(CreateCheckbox("unitFrameFontColorLvl", L["Color"], f))
        CreateTooltipTwo(colorLvl, L["Color"], L["Tooltip_Level_Font_Color_Desc"])
        colorLvl:HookScript("OnClick", function()
            BBF.FontColors()
            f.Refresh()
        end)
        local swatch = f.Add(CreateColorBox(f, "unitFrameFontColorRGB", "", BBF.FontColors), function() return color:GetChecked() or colorLvl:GetChecked() end)
        local keepDifficulty = f.Add(CreateCheckbox("unitFrameFontColorLvlDifficulty", L["FontTexture_Keep_Difficulty_Colors"], f), function() return colorLvl:GetChecked() end)
        swatch:SetWidth(22)
        AddCheck(f, color, swatch)
        AddShadowBox(f, "unitFrameFontShadow")
        AddHeader(f, L["FontTexture_Level_Text_Header"])
        AddCheck(f, levelFont)
        AddCheck(f, colorLvl, keepDifficulty)
        CreateTooltipTwo(keepDifficulty, L["FontTexture_Keep_Difficulty_Colors"], L["Tooltip_Keep_Difficulty_Colors_Desc"])
        keepDifficulty:HookScript("OnClick", function() BBF.FontColors() end)
        local levelNote = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        levelNote:SetPoint("TOPLEFT", f, "TOPLEFT", 25, f.y - 4)
        levelNote:SetJustifyH("LEFT")
        levelNote:SetText(string.format(L["FontTexture_Level_Text_Note"], L["Icon_Tweaks"]))
        local iconTweaks = f.Add(CreateCheckbox("unitFrameIconTweaks", L["Icon_Tweaks"], f, nil, function()
            BBF.UpdateLevelTweaks()
            BBF.UpdateIconTweaks()
            BBF.RefreshStatusTexts()
        end))
        FitWidth(f, iconTweaks.Text:GetStringWidth() + 64)
        levelNote:SetWidth(f:GetWidth() - 50)
        f.y = f.y - levelNote:GetStringHeight() - 8
        AddCheck(f, iconTweaks)
        CreateTooltipTwo(iconTweaks, L["Icon_Tweaks"], L["Tooltip_Icon_Tweaks_Desc"])
        iconTweaks:HookScript("OnClick", function(self)
            BBF.iconTweaksCheckbox:SetChecked(self:GetChecked())
            f.Refresh()
        end)
        local nudgeSliders = {}
        for i, group in ipairs({ { "Player", L["Icon_Tweaks_PlayerFrame"] }, { "Target", L["Icon_Tweaks_TargetFocusFrame"] } }) do
            local header = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            header:SetPoint("TOP", f, "TOP", 0, f.y - 4)
            header:SetText(group[2] .. " " .. L["Level_Text_Nudge"] .. ":")
            FitWidth(f, header:GetStringWidth() + 40)
            for j, axis in ipairs({ "X", "Y" }) do
                local key = "levelTweak" .. group[1] .. "Text" .. axis
                local slider = f.Add(CreateSlider(f, axis:lower(), -1, 1, 0.1, key, "Offset", 92), function() return iconTweaks:GetChecked() end)
                slider:SetPoint("TOP", f, "TOP", j == 1 and -57 or 57, f.y - 33)
                nudgeSliders[slider] = key
            end
            f.y = f.y - 52
        end
        for i = #checkBoxList, 1, -1 do
            if checkBoxList[i].checkbox == iconTweaks then
                table.remove(checkBoxList, i)
            end
        end
        for i = #sliderList, 1, -1 do
            if nudgeSliders[sliderList[i].slider] then
                table.remove(sliderList, i)
            end
        end
        f:HookScript("OnShow", function()
            iconTweaks:SetChecked(BetterBlizzFramesDB.unitFrameIconTweaks)
            for slider, key in pairs(nudgeSliders) do
                slider:SetValue(BetterBlizzFramesDB[key])
            end
            f.Refresh()
        end)
        f.Finish()
    end

    local changeUnitFrameValueFont = CreateCheckbox("changeUnitFrameValueFont", L["Tooltip_Change_UnitFrame_Number_Font_Desc"], contentFrame)
    changeUnitFrameValueFont:SetPoint("TOPLEFT", changeUnitFrameFont, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(changeUnitFrameValueFont, L["Tooltip_Change_UnitFrame_Number_Font_Desc"], L["Tooltip_Change_UnitFrame_Number_Font_Etc_Desc"] .. rightClickHint)
    changeUnitFrameValueFont:HookScript("OnClick", function(self)
        BBF.SetCustomFonts()
        ReloadWhenOff(self)
    end)
    do
        local f = AddPopup(changeUnitFrameValueFont, "UnitFrameValueFont")
        AddFontRows(f, "unitFrameValue", BBF.SetCustomFonts)
        local color = f.Add(CreateCheckbox("unitFrameValueFontColor", L["Color"], f))
        CreateTooltipTwo(color, L["UnitFrame_Numbers_Font_Color"], L["Tooltip_UnitFrame_Numbers_Font_Color_Desc"])
        color:HookScript("OnClick", function() BBF.FontColors() end)
        color:SetScript("OnMouseDown", function(self, button)
            if button == "RightButton" then
                OpenColorOptions(BetterBlizzFramesDB.unitFrameValueFontColorRGB, BBF.FontColors)
            end
        end)
        AddCheck(f, color)
        AddShadowBox(f, "unitFrameValueFontShadow")
        f.Finish()
    end

    local changePartyFrameFont = CreateCheckbox("changePartyFrameFont", L["Change_Party_Font"], contentFrame)
    changePartyFrameFont:SetPoint("TOPLEFT", changeUnitFrameValueFont, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(changePartyFrameFont, L["Change_Party_Font"], L["Tooltip_Change_Party_Font_Desc"] .. rightClickHint)
    changePartyFrameFont:HookScript("OnClick", function(self)
        BBF.SetCustomFonts()
        ReloadWhenOff(self)
    end)
    do
        local f = AddPopup(changePartyFrameFont, "PartyFrameFont")
        local _, _, size, statusSize = AddFontRows(f, "partyFrame", BBF.SetCustomFonts, nil, "partyFrameStatusFontSize")
        CreateTooltipTwo(size, L["Tooltip_Name_Size"])
        CreateTooltipTwo(statusSize, L["Tooltip_Status_Text_Size"])
        local color = f.Add(CreateCheckbox("partyFrameFontColor", L["Color"], f))
        CreateTooltipTwo(color, L["Color"], L["Tooltip_Change_Party_Font_Color_Desc"])
        color:HookScript("OnClick", function() BBF.FontColors() end)
        color:SetScript("OnMouseDown", function(self, button)
            if button == "RightButton" then
                OpenColorOptions(BetterBlizzFramesDB.partyFrameFontColorRGB, BBF.FontColors)
            end
        end)
        local colorLvl = f.Add(CreateCheckbox("partyFrameFontColorLvl", L["FontTexture_Color_Level"], f))
        CreateTooltipTwo(colorLvl, L["FontTexture_Color_Level"], L["Tooltip_Color_Level_Font_Desc"])
        colorLvl:HookScript("OnClick", function() BBF.FontColors() end)
        AddCheck(f, color, colorLvl)
        AddShadowBox(f, "partyFrameFontShadow")
        f.Finish()
    end

    local changeActionBarFont = CreateCheckbox("changeActionBarFont", L["Change_ActionBar_Font"], contentFrame)
    changeActionBarFont:SetPoint("TOPLEFT", changePartyFrameFont, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(changeActionBarFont, L["Change_ActionBar_Font"], L["Tooltip_Change_ActionBar_Font_Etc_Desc"] .. rightClickHint)
    changeActionBarFont:HookScript("OnClick", function(self)
        BBF.SetCustomFonts()
        ReloadWhenOff(self)
    end)
    do
        local f = AddPopup(changeActionBarFont, "ActionBarFont")
        local outline, keyOutline, size, keySize = AddFontRows(f, "actionBar", BBF.SetCustomFonts, "actionBarKeyFontOutline", "actionBarKeyFontSize")
        CreateTooltipTwo(outline, L["Tooltip_Macro_Text_Outline"])
        CreateTooltipTwo(keyOutline, L["Tooltip_Keybinding_Text_Outline"])
        CreateTooltipTwo(size, L["Tooltip_Macro_Text_Size"])
        CreateTooltipTwo(keySize, L["Tooltip_Keybinding_Text_Size"])
        local color = f.Add(CreateCheckbox("actionBarFontColor", L["Color"], f))
        CreateTooltipTwo(color, L["Color"], L["Tooltip_Change_ActionBar_Font_Color_Desc"])
        color:HookScript("OnClick", function() BBF.FontColors() end)
        color:SetScript("OnMouseDown", function(self, button)
            if button == "RightButton" then
                OpenColorOptions(BetterBlizzFramesDB.actionBarFontColorRGB, BBF.FontColors)
            end
        end)
        local charges = f.Add(CreateCheckbox("actionBarChangeCharge", L["Charges"], f))
        CreateTooltipTwo(charges, L["Charges"], L["Tooltip_Charges_Font_Desc"])
        local chargeSize = f.Add(CreateSimpleDropdown("FontSizeDropdown", f, "", "actionBarChargeFontSize", fontSizeOptions, function()
            BBF.SetCustomFonts()
        end, { anchorFrame = f, x = 0, y = 0 }, 77.5), function() return charges:GetChecked() end)
        CreateTooltipTwo(chargeSize, L["Tooltip_Charge_Text_Size"])
        AddCheckRow(f, charges, chargeSize)
        AddCheck(f, color)
        AddShadowBox(f, "actionBarFontShadow")
        charges:HookScript("OnClick", function()
            BBF.FontColors()
            f.Refresh()
        end)
        f.Finish()
    end

    local changeActionBarCDFont = CreateCheckbox("changeActionBarCDFont", L["Change_ActionBar_CD_Font"], contentFrame, nil, BBF.ActionBarCooldownFont)
    changeActionBarCDFont:SetPoint("TOPLEFT", changeActionBarFont, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(changeActionBarCDFont, L["Change_ActionBar_CD_Font"], L["Tooltip_Change_ActionBar_CD_Font_Desc"] .. rightClickHint)
    do
        local f = AddPopup(changeActionBarCDFont, "ActionBarCDFont")
        AddFontRows(f, "actionBarCD", BBF.ActionBarCooldownFont)
        AddShadowBox(f, "actionBarCDFontShadow", BBF.ActionBarCooldownFont)
        f.Finish()
    end

    local changeCDMFont = CreateCheckbox("changeCDMFont", L["Change_CDM_Font"], contentFrame, nil, BBF.CDMFonts)
    changeCDMFont:SetPoint("TOPLEFT", changeActionBarCDFont, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(changeCDMFont, L["Change_CDM_Font"], L["Tooltip_Change_CDM_Font_Desc"] .. rightClickHint)
    do
        local f = AddPopup(changeCDMFont, "CDMFont")
        for _, group in ipairs({
            { "cdmCD", L["CD_Text"] },
            { "cdmStack", L["Stack_Text"] },
            { "cdmBar", L["Bar_Text"] },
        }) do
            AddHeader(f, group[2])
            AddFontRows(f, group[1], BBF.CDMFonts)
            if group[1] == "cdmCD" then
                local xSlider = f.Add(CreateSlider(f, L["X_Offset"], -20, 20, 0.5, "cdmCDFontX", "Offset", 105))
                xSlider:SetPoint("TOPRIGHT", f, "TOP", -7, f.y - 24)
                local ySlider = f.Add(CreateSlider(f, L["Y_Offset"], -20, 20, 0.5, "cdmCDFontY", "Offset", 105))
                ySlider:SetPoint("TOPLEFT", f, "TOP", 7, f.y - 24)
                f.y = f.y - 48
            end
        end
        AddShadowBox(f, "cdmFontShadow", BBF.CDMFonts)
        f.Finish()
    end

    local changeBuffDurationFont = CreateCheckbox("changeBuffDurationFont", L["Change_Buff_Duration_Font"], contentFrame, nil, BBF.BuffDurationFont)
    changeBuffDurationFont:SetPoint("TOPLEFT", changeCDMFont, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(changeBuffDurationFont, L["Change_Buff_Duration_Font"], L["Tooltip_Change_Buff_Duration_Font_Desc"] .. rightClickHint)
    do
        local f = AddPopup(changeBuffDurationFont, "BuffDurationFont")
        AddFontRows(f, "buffDuration", BBF.BuffDurationFont)
        AddShadowBox(f, "buffDurationFontShadow", BBF.BuffDurationFont)
        local color = CreateCheckbox("playerAuraDurationColor", L["Duration_Text_Color"], f, nil, BBF.RefreshAllAuraFrames)
        CreateTooltipTwo(color, L["Duration_Text_Color"], L["Tooltip_Duration_Text_Color_Desc"])
        local colorButton = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
        colorButton:SetText(L["Color"])
        colorButton:SetSize(43, 18)
        AddCheck(f, color, colorButton)
        colorButton:SetScript("OnClick", function()
            local db = BetterBlizzFramesDB
            db.playerAuraDurationColorRGB = db.playerAuraDurationColorRGB or { 1, 1, 1, 1 }
            local c = db.playerAuraDurationColorRGB
            local function Apply(r, g, b, a)
                c[1], c[2], c[3], c[4] = r, g, b, a or 1
                BBF.RefreshAllAuraFrames()
            end
            local r, g, b, a = c[1] or 1, c[2] or 1, c[3] or 1, c[4] or 1
            ColorPickerFrame:SetupColorPickerAndShow({
                r = r, g = g, b = b, opacity = a, hasOpacity = true,
                swatchFunc = function()
                    local nr, ng, nb = ColorPickerFrame:GetColorRGB()
                    Apply(nr, ng, nb, ColorPickerFrame:GetColorAlpha())
                end,
                opacityFunc = function()
                    local nr, ng, nb = ColorPickerFrame:GetColorRGB()
                    Apply(nr, ng, nb, ColorPickerFrame:GetColorAlpha())
                end,
                cancelFunc = function()
                    Apply(r, g, b, a)
                end,
            })
        end)
        CreateTooltip(colorButton, L["Duration_Text_Color"])
        f:HookScript("OnShow", function()
            color:SetChecked(BetterBlizzFramesDB.playerAuraDurationColor and true or false)
        end)
        f.Finish()
    end

    local changeAllFontsIngame = CreateCheckbox("changeAllFontsIngame", L["Tooltip_One_Font_All_Text_Desc"], contentFrame)
    changeAllFontsIngame:SetPoint("TOPLEFT", changeBuffDurationFont, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(changeAllFontsIngame, L["Tooltip_One_Font_All_Text_Desc"], L["Tooltip_One_Font"] .. rightClickHint, L["Tooltip_One_Font_Note"])
    changeAllFontsIngame:HookScript("OnClick", function(self)
        BBF.SetCustomFonts()
        BBF.RefreshAllAuraFrames()
        ReloadWhenOff(self)
    end)
    do
        local f = AddPopup(changeAllFontsIngame, "AllFonts")
        local font = f.Add(CreateFontDropdown("allIngameFont", f, L["Select_Font"], "allIngameFont", function()
            BBF.SetCustomFonts()
            BBF.RefreshAllAuraFrames()
        end, { anchorFrame = f, x = 0, y = 0, label = L["Font"] }))
        AddRow(f, L["Font"], font)
        local ignoreSCT = f.Add(CreateCheckbox("allFontsIgnoreSCT", L["One_Font_Ignore_SCT"], f))
        AddCheck(f, ignoreSCT)
        CreateTooltipTwo(ignoreSCT, L["One_Font_Ignore_SCT"], L["Tooltip_One_Font_Ignore_SCT_Desc"])
        ignoreSCT:HookScript("OnClick", function(self)
            BBF.SetCustomFonts()
            if self:GetChecked() then
                BBF.ShowPopup("BBF_CONFIRM_RELOAD")
            end
        end)
        f.Finish()
    end

    local useSlugFonts = CreateCheckbox("useSlugFonts", L["Use_Slug_Fonts"], contentFrame)
    useSlugFonts:SetPoint("TOPLEFT", changeAllFontsIngame, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(useSlugFonts, L["Use_Slug_Fonts"], string.format(L["Tooltip_Use_Slug_Fonts_Desc"], L["Tooltip_One_Font_All_Text_Desc"]), L["Tooltip_Use_Slug_Fonts_Note"])
    useSlugFonts:HookScript("OnClick", function()
        BBF.SetCustomFonts()
        BBF.ActionBarCooldownFont()
        BBF.CDMFonts()
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    ----------------------
    -- Personal Resource Display
    ----------------------
    local prdText = CreateSectionHeader(L["Personal_Resource_Display"], "groupfinder-icon-friend", 20, 20, useSlugFonts, "BOTTOMLEFT", 24, -16)

    local prdLegacyLook = CreateCheckbox("prdLegacyLook", L["PRD_Legacy_Look"], contentFrame)
    prdLegacyLook:SetPoint("TOPLEFT", prdText, "BOTTOMLEFT", -24, pixelsOnFirstBox)
    CreateTooltipTwo(prdLegacyLook, L["Tooltip_PRD_Legacy_Look"], L["Tooltip_PRD_Legacy_Look_Desc"])

    local prdSplitLines = CreateCheckbox("prdSplitLines", L["PRD_Split_Lines"], prdLegacyLook, nil, BBF.LegacyPRDLook)
    prdSplitLines:SetPoint("LEFT", prdLegacyLook.text, "RIGHT", 0, 0)
    CreateTooltipTwo(prdSplitLines, L["Tooltip_PRD_Split_Lines"], L["Tooltip_PRD_Split_Lines_Desc"])

    prdLegacyLook:HookScript("OnClick", function(self)
        BBF.LegacyPRDLook()
        BBF.TexturePRD()
        if self:GetChecked() then
            EnableElement(prdSplitLines)
        else
            DisableElement(prdSplitLines)
        end
    end)
    if not BetterBlizzFramesDB.prdLegacyLook then
        DisableElement(prdSplitLines)
    end

    local changePrdTextures = CreateCheckbox("changePrdTextures", L["Tooltip_Change_Personal_Resource_Display_Textures"], contentFrame)
    changePrdTextures:SetPoint("TOPLEFT", prdLegacyLook, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(changePrdTextures, L["Tooltip_Change_Personal_Resource_Display_Textures"], L["Tooltip_Change_Personal_Resource_Display_Textures_Desc"] .. rightClickHint)
    changePrdTextures:HookScript("OnClick", function()
        BBF.TexturePRD()
    end)
    do
        local f = AddPopup(changePrdTextures, "PrdTextures")
        local extraBars = f.Add(CreateCheckbox("useCustomTextureForExtraBars", L["Tooltip_Change_PRD_Extra_Bars_Texture_Desc"], f))
        AddCheck(f, extraBars)
        CreateTooltipTwo(extraBars, L["Tooltip_Change_PRD_Extra_Bars_Texture_Desc"], L["Tooltip_Change_PRD_Extra_Bars_Texture_Full_Desc"])
        extraBars:HookScript("OnClick", function() BBF.TexturePRD() end)

        local health = f.Add(CreateCheckbox("useCustomTextureForSelf", L["Tooltip_Change_PRD_Healthbar_Texture_Desc"], f))
        AddCheck(f, health)
        CreateTooltipTwo(health, L["Tooltip_Change_PRD_Healthbar_Texture_Desc"], L["Tooltip_Change_PRD_Healthbar_Texture_Full_Desc"])
        AddTextureRow(f, "customTextureSelf", BBF.TexturePRD, nil, function() return health:GetChecked() end)

        local mana = f.Add(CreateCheckbox("useCustomTextureForSelfMana", L["Tooltip_Change_PRD_Manabar_Texture_Desc"], f))
        AddCheck(f, mana)
        CreateTooltipTwo(mana, L["Tooltip_Change_PRD_Manabar_Texture_Desc"], L["Tooltip_Change_PRD_Manabar_Texture_Full_Desc"])
        AddTextureRow(f, "customTextureSelfMana", BBF.TexturePRD, nil, function() return mana:GetChecked() end)
        local fancy = f.Add(CreateCheckbox("fancyPrdAltTexture", L["Keep_Fancy_Manabars"], f), function() return mana:GetChecked() end)
        AddCheck(f, fancy)
        CreateTooltipTwo(fancy, L["Keep_Fancy_Manabars"], L["Tooltip_Keep_Fancy_PRD_Mana_Desc"])
        fancy:HookScript("OnClick", function() BBF.TexturePRD() end)

        health:HookScript("OnClick", function()
            BBF.TexturePRD()
            f.Refresh()
        end)
        mana:HookScript("OnClick", function()
            BBF.TexturePRD()
            f.Refresh()
        end)
        f.Finish()
    end

    ----------------------
    -- Miscellaneous
    ----------------------
    local miscText = CreateSectionHeader(L["Miscellaneous"], "Campaign-QuestLog-LoreBook", 22, 22, changePrdTextures, "BOTTOMLEFT", 24, -16)

    local changeXpBarTexture = CreateCheckbox("changeXpBarTexture", L["Change_XP_Rep_Bar_Texture"], contentFrame)
    changeXpBarTexture:SetPoint("TOPLEFT", miscText, "BOTTOMLEFT", -24, pixelsOnFirstBox)
    CreateTooltipTwo(changeXpBarTexture, L["Change_XP_Rep_Bar_Texture"], L["Tooltip_Change_XP_Rep_Bar_Texture_Desc"] .. rightClickHint)
    changeXpBarTexture:HookScript("OnClick", function()
        BBF.XpBarTexture()
    end)
    do
        local f = AddPopup(changeXpBarTexture, "XpBarTexture")
        AddSingleTexture(f, "xpBarTexture", function() BBF.XpBarTexture() end)
    end


    local changeDamageMeterTexture = CreateCheckbox("changeDamageMeterTexture", L["Change_Damage_Meter_Texture"], contentFrame)
    changeDamageMeterTexture:SetPoint("TOPLEFT", changeXpBarTexture, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(changeDamageMeterTexture, L["Change_Damage_Meter_Texture"], L["Tooltip_Change_Damage_Meter_Texture_Desc"] .. rightClickHint)
    changeDamageMeterTexture:HookScript("OnClick", function()
        BBF.DamageMeterTexture()
    end)
    do
        local f = AddPopup(changeDamageMeterTexture, "DamageMeterTexture")
        AddTextureRow(f, "damageMeterTexture", function() BBF.DamageMeterTexture() end)
        local hideBorder = f.Add(CreateCheckbox("damageMeterHideBorder", L["Hide_Bar_Border"], f))
        AddCheck(f, hideBorder)
        CreateTooltipTwo(hideBorder, L["Hide_Bar_Border"], L["Tooltip_Damage_Meter_Hide_Bar_Border_Desc"])
        hideBorder:HookScript("OnClick", function()
            BBF.DamageMeterTexture()
        end)
        f.Finish()
    end

    ----------------------
    -- Custom Media
    ----------------------
    local customMediaText = CreateSectionHeader(L["Custom_Media"], "optionsicon-brown", 22, 22, changeDamageMeterTexture, "BOTTOMLEFT", 24, -26)

    local howStepOne = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    howStepOne:SetJustifyH("LEFT")
    howStepOne:SetFont(fontSmall, 12)
    howStepOne:SetPoint("TOPLEFT", customMediaText, "BOTTOMLEFT", -20, -10)
    howStepOne:SetText(L["How_Custom_Media"])

    local fontEditBox = CreateFrame("EditBox", nil, contentFrame, "InputBoxTemplate")
    fontEditBox:SetSize(290, 20)
    fontEditBox:SetPoint("TOPLEFT", howStepOne, "BOTTOMLEFT", 5, -5)
    fontEditBox:SetAutoFocus(false)
    fontEditBox:SetText("BBF.AddFont(\"MyFontName\")")
    fontEditBox:HighlightText()
    fontEditBox:SetCursorPosition(0)
    fontEditBox:SetScript("OnTextChanged", function(self)
        fontEditBox:SetText("BBF.AddFont(\"MyFontName\")")
    end)
    fontEditBox:SetScript("OnMouseUp", function(self)
        self:SetFocus()
        self:HighlightText()
    end)

    local howStepTwo = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    howStepTwo:SetJustifyH("LEFT")
    howStepTwo:SetFont(fontSmall, 12)
    howStepTwo:SetPoint("TOPLEFT", fontEditBox, "BOTTOMLEFT", -5, -13)
    howStepTwo:SetText(L["How_Custom_Media_2"])

    local textureEditBox = CreateFrame("EditBox", nil, contentFrame, "InputBoxTemplate")
    textureEditBox:SetSize(290, 20)
    textureEditBox:SetPoint("TOPLEFT", howStepTwo, "BOTTOMLEFT", 5, -5)
    textureEditBox:SetAutoFocus(false)
    textureEditBox:SetText("BBF.AddTexture(\"MyTextureName\")")
    textureEditBox:HighlightText()
    textureEditBox:SetCursorPosition(0)
    textureEditBox:SetScript("OnTextChanged", function(self)
        textureEditBox:SetText("BBF.AddTexture(\"MyTextureName\")")
    end)
    textureEditBox:SetScript("OnMouseUp", function(self)
        self:SetFocus()
        self:HighlightText()
    end)

    local howStepThree = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    howStepThree:SetJustifyH("LEFT")
    howStepThree:SetFont(fontSmall, 12)
    howStepThree:SetPoint("TOPLEFT", textureEditBox, "BOTTOMLEFT", -5, -13)
    howStepThree:SetText(L["How_Custom_Media_3"])
    howStepThree:SetWidth(360)

    ----------------------
    -- UnitFrame Textures
    ----------------------
    local unitFrameTexturesText = CreateSectionHeader(L["UnitFrame_Textures"], "delves-affix-ring", 17, 17, contentFrame, "TOPLEFT", 377, -7)

    local changeUnitFrameHealthbarTexture = CreateCheckbox("changeUnitFrameHealthbarTexture", L["Tooltip_Change_UnitFrame_Healthbar_Texture_Desc"], contentFrame)
    changeUnitFrameHealthbarTexture:SetPoint("TOPLEFT", unitFrameTexturesText, "BOTTOMLEFT", -24, pixelsOnFirstBox)
    CreateTooltipTwo(changeUnitFrameHealthbarTexture, L["Tooltip_Change_UnitFrame_Healthbar_Texture_Desc"], L["Tooltip_Healthbar_Texture"] .. rightClickHint)
    changeUnitFrameHealthbarTexture:HookScript("OnClick", function(self)
        BBF.UpdateCustomTextures()
        BBF.UpdateFrames()
        BBF.UpdateTargetHealthMask(TargetFrame)
        BBF.UpdateTargetHealthMask(FocusFrame)
        ReloadWhenOff(self)
        if self:GetChecked() then
            BBF.FixHealthConflictsOnToggle()
        end
    end)
    do
        local f = AddPopup(changeUnitFrameHealthbarTexture, "HealthbarTexture")
        AddSingleTexture(f, "unitFrameHealthbarTexture", function() BBF.UpdateCustomTextures() end)
    end

    local changeUnitFrameManabarTexture = CreateCheckbox("changeUnitFrameManabarTexture", L["Tooltip_Change_UnitFrame_Manabar_Texture_Desc"], contentFrame)
    changeUnitFrameManabarTexture:SetPoint("TOPLEFT", changeUnitFrameHealthbarTexture, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(changeUnitFrameManabarTexture, L["Tooltip_Change_UnitFrame_Manabar_Texture_Desc"], L["Tooltip_Manabar_Texture"] .. rightClickHint)
    changeUnitFrameManabarTexture:HookScript("OnClick", function(self)
        BBF.UpdateCustomTextures()
        BBF.UpdateTargetHealthMask(TargetFrame)
        BBF.UpdateTargetHealthMask(FocusFrame)
        ReloadWhenOff(self)
    end)
    do
        local f = AddPopup(changeUnitFrameManabarTexture, "ManabarTexture")
        AddTextureRow(f, "unitFrameManabarTexture", function() BBF.UpdateCustomTextures() end)
        local fancy = f.Add(CreateCheckbox("changeUnitFrameManaBarTextureKeepFancy", L["Keep_Fancy_Manabars"], f))
        AddCheck(f, fancy)
        CreateTooltipTwo(fancy, L["Keep_Fancy_Manabars"], L["Tooltip_Keep_Fancy_Manabars_Desc"])
        fancy:HookScript("OnClick", function()
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end)
        f.Finish()
    end

    local changeAltManaBarTexture = CreateCheckbox("changeAltManaBarTexture", L["Change_AltManabar_Texture"], contentFrame)
    changeAltManaBarTexture:SetPoint("TOPLEFT", changeUnitFrameManabarTexture, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(changeAltManaBarTexture, L["Change_AltManabar_Texture"], L["Tooltip_AltManabar_Texture"] .. rightClickHint)
    changeAltManaBarTexture:HookScript("OnClick", function(self)
        BBF.UpdateCustomTextures()
        ReloadWhenOff(self)
    end)
    do
        local f = AddPopup(changeAltManaBarTexture, "AltManabarTexture")
        AddSingleTexture(f, "altManaBarTexture", function() BBF.UpdateCustomTextures() end)
    end

    local lastUnitFrameTexture
    do
        local function UpdateNameBg()
            BBF.UpdateCustomTextures()
            BBF.UpdateNameBgTextures()
            BBF.PlayerReputationColor()
            BBF.UpdateNameBgAlpha()
        end
        local changeUnitFrameNameBgTexture = CreateCheckbox("changeUnitFrameNameBgTexture", L["Change_Name_Bg_Texture"], contentFrame)
        changeUnitFrameNameBgTexture:SetPoint("TOPLEFT", changeAltManaBarTexture, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
        CreateTooltipTwo(changeUnitFrameNameBgTexture, L["Change_Name_Bg_Texture"], L["Tooltip_Change_Name_Bg_Texture_Desc"] .. rightClickHint)
        changeUnitFrameNameBgTexture:HookScript("OnClick", function(self)
            UpdateNameBg()
            if BetterBlizzFramesDB.classicFrames then
                ReloadWhenOff(self)
            end
        end)
        local f = AddPopup(changeUnitFrameNameBgTexture, "NameBgTexture")
        AddTextureRow(f, "unitFrameNameBgTexture", UpdateNameBg, nil, nil, {
            { value = BBF.NAME_BG_FOREVER, label = L["Name_Bg_Forever"], atlas = not BetterBlizzFramesDB.classicFrames and "UI-HUD-UnitFrame-Target-PortraitOn-Bar-Health" or nil,
                texture = BetterBlizzFramesDB.classicFrames and "Interface\\AddOns\\BetterBlizzFrames\\media\\barTextures\\BlizzardForeverBar" or nil, desaturate = true },
            { value = BBF.NAME_BG_CLASSIC, label = L["Name_Bg_Classic"], texture = "Interface\\TargetingFrame\\UI-TargetingFrame-LevelBackground" },
            listTitle = L["Name_Bg_SharedMedia"],
        })
        local alphaOverride = f.Add(CreateCheckbox("unitFrameNameBgAlphaOverride", L["Name_Bg_Alpha_Override"], f))
        AddCheck(f, alphaOverride)
        CreateTooltipTwo(alphaOverride, L["Name_Bg_Alpha_Override"], L["Tooltip_Name_Bg_Alpha_Override_Desc"])
        local alphaSlider = f.Add(CreateSlider(f, L["Name_Bg_Alpha"], 0, 1, 0.05, "unitFrameNameBgAlpha", "Offset", 190), function()
            return BetterBlizzFramesDB.unitFrameNameBgAlphaOverride
        end)
        alphaSlider:SetPoint("TOP", f, "TOP", 0, f.y - 24)
        f.y = f.y - 48
        alphaOverride:HookScript("OnClick", function()
            BBF.UpdateNameBgAlpha()
            f.Refresh()
        end)
        f.Finish()

        local blocked = CreateBlockedOverlay(changeUnitFrameNameBgTexture, L["Change_Name_Bg_Texture"], L["Name_Bg_Texture_Retail_Textures"])
        local function UpdateNameBgAvailable()
            local unavailable = BBF.RetailTexturesOn and BBF.RetailTexturesOn() and true or false
            changeUnitFrameNameBgTexture:SetEnabled(not unavailable)
            changeUnitFrameNameBgTexture:SetAlpha(unavailable and 0.5 or 1)
            blocked:SetShown(unavailable)
            CreateTooltipTwo(changeUnitFrameNameBgTexture, L["Change_Name_Bg_Texture"], L["Tooltip_Change_Name_Bg_Texture_Desc"] .. (unavailable and ("\n\n|cffff4d4d" .. L["Name_Bg_Texture_Retail_Textures"] .. "|r") or rightClickHint))
            if unavailable then f:Hide() end
        end
        contentFrame:HookScript("OnShow", UpdateNameBgAvailable)
        UpdateNameBgAvailable()
        lastUnitFrameTexture = changeUnitFrameNameBgTexture
    end

    local changeUnitFrameCastbarTexture = CreateCheckbox("changeUnitFrameCastbarTexture", L["Change_Castbar_Texture"], contentFrame)
    changeUnitFrameCastbarTexture:SetPoint("TOPLEFT", lastUnitFrameTexture, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(changeUnitFrameCastbarTexture, L["Change_Castbar_Texture"], L["Tooltip_Change_Castbar_Texture_Desc"] .. rightClickHint)
    changeUnitFrameCastbarTexture:HookScript("OnClick", function(self)
        if self:GetChecked() and not BetterBlizzFramesDB.classicCastbarsPlayer then
            BBF.EnableHideCastFinishSparkles()
        end
        BBF.UpdateCustomTextures()
        ReloadWhenOff(self)
    end)
    do
        local f = AddPopup(changeUnitFrameCastbarTexture, "CastbarTexture")
        AddTextureRow(f, "unitFrameCastbarTexture", function() BBF.UpdateCustomTextures() end)
        AddTextureRow(f, "unitFrameCastbarNonInterruptibleTexture", function() BBF.UpdateCustomTextures() end, L["Uninterruptable"])
        local keepColor = f.Add(CreateCheckbox("unitFrameCastbarKeepTextureColor", L["Keep_Texture_Color"], f, nil, BBF.UpdateCustomTextures))
        CreateTooltipTwo(keepColor, L["Keep_Texture_Color"], L["Tooltip_Keep_Texture_Color_Desc"])
        local function BgOn()
            return BetterBlizzFramesDB.changeUnitFrameCastbarBg and true or false
        end
        local bgToggle = f.Add(CreateCheckbox("changeUnitFrameCastbarBg", L["Background"], f))
        bgToggle:HookScript("OnClick", function(self)
            BBF.UpdateCastbarBackgrounds()
            f.Refresh()
            ReloadWhenOff(self)
        end)
        local bgDropdown = AddTextureDropdown(f, "unitFrameCastbarBgTexture", function() BBF.UpdateCastbarBackgrounds() end, BgOn)
        local bgColor = f.Add(CreateColorBox(f, "unitFrameCastbarBgColor", "", function() BBF.UpdateCastbarBackgrounds() end), BgOn)
        AddCheckRow(f, bgToggle, bgDropdown, bgColor)
        AddCheck(f, keepColor)
        CreateTooltipTwo(bgColor, L["Background"], L["Tooltip_Color_Picker_Desc"])
        f.Finish()
    end

    local changeUnitFrameBackgroundTexture = CreateCheckbox("addUnitFrameBgTexture", L["Change_UnitFrame_Background_Texture"], contentFrame)
    changeUnitFrameBackgroundTexture:SetPoint("TOPLEFT", changeUnitFrameCastbarTexture, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(changeUnitFrameBackgroundTexture, L["Change_UnitFrame_Background_Texture"], L["Tooltip_Change_UnitFrame_Background_Texture_Desc"] .. rightClickHint)
    do
        local f = AddPopup(changeUnitFrameBackgroundTexture, "UnitFrameBgTexture")
        local unitFrameBgTexture = AddTextureRow(f, "unitFrameBgTexture", function()
            BBF.UpdateCustomTextures()
            BBF.UnitFrameBackgroundTexture()
        end)
        local healthColor = f.Add(CreateColorBox(f, "unitFrameBgTextureColor", L["Health_BG"], function() BBF.UnitFrameBackgroundTexture() end))
        CreateTooltipTwo(healthColor, L["Health_Bar_Background_Color"], L["Tooltip_Color_Picker_Desc"])
        local manaColor = f.Add(CreateColorBox(f, "unitFrameBgTextureManaColor", L["Mana_BG"], function() BBF.UnitFrameBackgroundTexture() end))
        AddColors(f, healthColor, manaColor)
        CreateTooltipTwo(manaColor, L["Mana_Bar_Background_Color"], L["Tooltip_Color_Picker_Desc"])

        changeUnitFrameBackgroundTexture:HookScript("OnClick", function(self)
            local alpha = self:GetChecked() and 1 or 0.5
            BBF.UpdateCustomTextures()
            BBF.UnitFrameBackgroundTexture()
            BBF.UpdateFrames()

            if BBF.addUnitFrameBgTexture then
                BBF.addUnitFrameBgTexture:SetChecked(self:GetChecked())
                local clrFx = BBF.addUnitFrameBgTexture:GetParent()
                if clrFx.unitFrameBgTextureColor then
                    clrFx.unitFrameBgTextureColor:SetAlpha(alpha)
                end
                if clrFx.unitFrameBgTextureManaColor then
                    clrFx.unitFrameBgTextureManaColor:SetAlpha(alpha)
                end
                if clrFx.unitFrameBgTexture then
                    clrFx.unitFrameBgTexture:SetEnabled(self:GetChecked())
                end
            end

            ReloadWhenOff(self)
        end)
        BBF.changeUnitFrameBackgroundColorTexture = changeUnitFrameBackgroundTexture
        BBF.unitFrameBgTextureDropdown = unitFrameBgTexture
        f.Finish()
    end

    ----------------------
    -- RaidFrame Textures
    ----------------------
    local raidFrameTexturesText = CreateSectionHeader(L["RaidFrame_Textures"], "RaidFrame-Icon-LFR", 20, 20, changeUnitFrameBackgroundTexture, "BOTTOMLEFT", 24, -16)

    local changeRaidFrameHealthbarTexture = CreateCheckbox("changeRaidFrameHealthbarTexture", L["Tooltip_Change_RaidFrame_Healthbar_Texture_Desc"], contentFrame)
    changeRaidFrameHealthbarTexture:SetPoint("TOPLEFT", raidFrameTexturesText, "BOTTOMLEFT", -24, pixelsOnFirstBox)
    CreateTooltipTwo(changeRaidFrameHealthbarTexture, L["Tooltip_Change_RaidFrame_Healthbar_Texture_Desc"], L["Tooltip_RaidFrame_Healthbar"] .. rightClickHint)
    changeRaidFrameHealthbarTexture:HookScript("OnClick", function(self)
        BBF.UpdateCustomTextures()
        ReloadWhenOff(self)
    end)
    do
        local f = AddPopup(changeRaidFrameHealthbarTexture, "RaidHealthbarTexture")
        AddSingleTexture(f, "raidFrameHealthbarTexture", function() BBF.UpdateCustomTextures() end)
    end

    local changeRaidFrameManabarTexture = CreateCheckbox("changeRaidFrameManabarTexture", L["Tooltip_Change_RaidFrame_Manabar_Texture_Desc"], contentFrame)
    changeRaidFrameManabarTexture:SetPoint("TOPLEFT", changeRaidFrameHealthbarTexture, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(changeRaidFrameManabarTexture, L["Tooltip_Change_RaidFrame_Manabar_Texture_Desc"], L["Tooltip_RaidFrame_Manabar"] .. rightClickHint)
    changeRaidFrameManabarTexture:HookScript("OnClick", function()
        BBF.UpdateCustomTextures()
    end)
    do
        local f = AddPopup(changeRaidFrameManabarTexture, "RaidManabarTexture")
        AddSingleTexture(f, "raidFrameManabarTexture", function() BBF.UpdateCustomTextures() end)
    end

    local changePartyRaidFrameBackgroundColor = CreateCheckbox("changePartyRaidFrameBackgroundColor", L["Change_RaidFrame_Background_Texture"], contentFrame)
    changePartyRaidFrameBackgroundColor:SetPoint("TOPLEFT", changeRaidFrameManabarTexture, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(changePartyRaidFrameBackgroundColor, L["Change_RaidFrame_Background_Texture"], L["Tooltip_Change_RaidFrame_Background_Texture_Desc"] .. rightClickHint)
    do
        local f = AddPopup(changePartyRaidFrameBackgroundColor, "RaidBgTexture")
        local raidFrameBgTexture = AddTextureRow(f, "raidFrameBgTexture", function()
            BBF.UpdateCustomTextures()
            BBF.SetCompactUnitFramesBackground()
        end)
        local healthColor = f.Add(CreateColorBox(f, "partyRaidFrameBackgroundHealthColor", L["Health_BG"], function() BBF.SetCompactUnitFramesBackground() end))
        CreateTooltipTwo(healthColor, L["Party_Raid_Health_Bar_Background_Color"], L["Tooltip_Color_Picker_Desc"])
        local manaColor = f.Add(CreateColorBox(f, "partyRaidFrameBackgroundManaColor", L["Mana_BG"], function() BBF.SetCompactUnitFramesBackground() end))
        AddColors(f, healthColor, manaColor)
        CreateTooltipTwo(manaColor, L["Party_Raid_Mana_Bar_Background_Color"], L["Tooltip_Color_Picker_Desc"])

        SwapRaidBgOnShiftClick(changePartyRaidFrameBackgroundColor, "hideOgRaidFrameBg")
        changePartyRaidFrameBackgroundColor:HookScript("OnClick", function(self)
            local alpha = self:GetChecked() and 1 or 0.5
            BBF.UpdateCustomTextures()
            BBF.SetCompactUnitFramesBackground()
            BBF.UpdateOgRaidFrameBg()
            BBF.UpdateFrames()

            if BBF.changePartyRaidFrameBackgroundColor then
                BBF.changePartyRaidFrameBackgroundColor:SetChecked(self:GetChecked())
                local clrFx = BBF.changePartyRaidFrameBackgroundColor:GetParent()
                if clrFx.partyRaidFrameBackgroundHealthColor then
                    clrFx.partyRaidFrameBackgroundHealthColor:SetAlpha(alpha)
                end
                if clrFx.partyRaidFrameBackgroundManaColor then
                    clrFx.partyRaidFrameBackgroundManaColor:SetAlpha(alpha)
                end
                if clrFx.raidFrameBgTexture then
                    clrFx.raidFrameBgTexture:SetEnabled(self:GetChecked())
                end
            end

        end)
        BBF.changePartyRaidFrameBackgroundColorTexture = changePartyRaidFrameBackgroundColor
        BBF.raidFrameBgTextureDropdown = raidFrameBgTexture
        f.Finish()
    end

    local changeAllTexturesText = CreateSectionHeader(L["Change_All_Textures"], "auctionhouse-icon-buyallarrow", 18, 18, changePartyRaidFrameBackgroundColor, "BOTTOMLEFT", 24, -16)

    local function UpdateAllTextures()
        local db = BetterBlizzFramesDB
        BBF.UpdateCustomTextures()
        BBF.XpBarTexture()
        BBF.UpdateCastbarBackgrounds()
        BBF.SetCompactUnitFramesBackground()
        BBF.DamageMeterTexture()
        if db.addUnitFrameBgTexture then
            BBF.UnitFrameBackgroundTexture()
        end
        if db.changePrdTextures then
            BBF.TexturePRD()
        end
        if db.changeUnitFrameNameBgTexture then
            BBF.UpdateNameBgTextures()
            BBF.PlayerReputationColor()
            BBF.UpdateNameBgAlpha()
        end
    end

    local function ChangeAllTextures(textureName)
        local db = BetterBlizzFramesDB
        for settingKey, dropdown in pairs(textureDropdowns) do
            db[settingKey] = textureName
            dropdown:SetDefaultText(textureName)
        end
        if BBF.addUnitFrameBgTexture then
            local clrFx = BBF.addUnitFrameBgTexture:GetParent()
            clrFx.unitFrameBgTexture:SetDefaultText(textureName)
            clrFx.raidFrameBgTexture:SetDefaultText(textureName)
        end
        UpdateAllTextures()
    end

    local changeAllTextures = CreateTextureDropdown("changeAllTextures", contentFrame, L["Select_Texture"], nil, function(textureName)
        BBF.ShowPopup("BBF_CHANGE_ALL_TEXTURES", function() ChangeAllTextures(textureName) end)
    end, { anchorFrame = changeAllTexturesText, x = -20, y = 0, label = L["Texture"] }, 180)
    changeAllTextures.previewKeys = {}
    for settingKey in pairs(textureDropdowns) do
        table.insert(changeAllTextures.previewKeys, settingKey)
    end
    changeAllTextures.previewApply = UpdateAllTextures
    changeAllTextures:ClearAllPoints()
    changeAllTextures:SetPoint("TOPLEFT", changeAllTexturesText, "BOTTOMLEFT", -20, -6)
    CreateTooltipTwo(changeAllTextures, L["Change_All_Textures"], L["Tooltip_Change_All_Textures_Desc"])
    changeAllTextures.options = {}
    table.insert(dropdownList, { dropdown = changeAllTextures, label = L["Change_All_Textures"], options = changeAllTextures.options })
end

local function guiFrameAuras()
    ----------------------
    -- Frame Auras
    ----------------------
    local guiFrameAuras = CreateFrame("Frame")
    guiFrameAuras.name = L["Module_Name_Auras"]
    guiFrameAuras.parent = BetterBlizzFrames.name
    --InterfaceOptions_AddCategory(guiFrameAuras)
    local aurasSubCategory = Settings.RegisterCanvasLayoutSubcategory(BBF.category, guiFrameAuras, guiFrameAuras.name)
    BBF.aurasSubCategory = guiFrameAuras.name
    BBF.aurasCategoryID = aurasSubCategory:GetID()
    CreateTitle(guiFrameAuras)

    local bgImg = guiFrameAuras:CreateTexture(nil, "BACKGROUND")
    bgImg:SetColorTexture(0, 0, 0, 0.4)
    bgImg:SetPoint("CENTER", guiFrameAuras, "CENTER", -8, 4)
    bgImg:SetSize(680, 610)

    local scrollFrame = CreateFrame("ScrollFrame", nil, guiFrameAuras, "UIPanelScrollFrameTemplate")
    scrollFrame:SetSize(700, 612)
    scrollFrame:SetPoint("CENTER", guiFrameAuras, "CENTER", -20, 3)

    local contentFrame = CreateFrame("Frame", nil, scrollFrame)
    contentFrame.name = guiFrameAuras.name
    contentFrame:SetSize(680, 1470 + 3 * 17 + 3 * 34 + 190)
    scrollFrame:SetScrollChild(contentFrame)

    local auraBlacklistFrame = CreateFrame("Frame", nil, contentFrame)
    auraBlacklistFrame:SetSize(322, 320)
    auraBlacklistFrame:SetPoint("TOPLEFT", 6, -15)

    local blacklistText = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    blacklistText:SetPoint("BOTTOM", auraBlacklistFrame, "TOP", -20, -5)
    blacklistText:SetText(L["Blacklist"])
    blacklistText:SetFont(fontLarge, 16)
    blacklistText:SetTextColor(1,1,1)

    local blacklist = CreateList(auraBlacklistFrame, "auraBlacklist", BetterBlizzFramesDB.auraBlacklist, BBF.RefreshAllAuraFrames, nil, 265)

    local auraWhitelistFrame = CreateFrame("Frame", nil, contentFrame)
    auraWhitelistFrame:SetSize(322, 320)
    auraWhitelistFrame:SetPoint("TOPLEFT", 346, -15)

    local whitelistText = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    whitelistText:SetPoint("BOTTOM", auraWhitelistFrame, "TOP", -20, -5)
    whitelistText:SetText(L["Whitelist"])
    whitelistText:SetFont(fontLarge, 16)
    whitelistText:SetTextColor(1,1,1)

    local whitelist = CreateList(auraWhitelistFrame, "auraWhitelist", BetterBlizzFramesDB.auraWhitelist, BBF.RefreshAllAuraFrames, true, 379, true)

    local pandemicAuraTexture = contentFrame:CreateTexture(nil, "OVERLAY")
    pandemicAuraTexture:SetAtlas("elementalstorm-boss-air")
    pandemicAuraTexture:SetPoint("CENTER", whitelist, "TOPRIGHT", -30, 11)
    pandemicAuraTexture:SetSize(25, 25)
    pandemicAuraTexture:SetDesaturated(true)
    BBF.TintGlowSwatch(pandemicAuraTexture, "auraPandemicGlowColor", 1, 0, 0)
    pandemicAuraTexture:EnableMouse(true)
    CreateTooltipTwo(pandemicAuraTexture, L["Pandemic_Glow"], L["Tooltip_Pandemic_Glow_Entry"])

    local importantAuraTexture = contentFrame:CreateTexture(nil, "OVERLAY")
    importantAuraTexture:SetAtlas("importantavailablequesticon")
    importantAuraTexture:SetPoint("CENTER", pandemicAuraTexture, "CENTER", -25, -2)
    importantAuraTexture:SetSize(16, 16)
    importantAuraTexture:SetDesaturated(true)
    BBF.auraImportantHeaderIcon = importantAuraTexture
    BBF.TintGlowSwatch(importantAuraTexture, "auraWhitelistImportantGlowColor", 0, 1, 0)
    importantAuraTexture:EnableMouse(true)
    importantAuraTexture:SetScript("OnMouseDown", function(_, mouseButton)
        if mouseButton == "RightButton" then
            BBF.OpenAuraGlowColor("auraWhitelistImportantGlowColor", 0, 1, 0)
        end
    end)
    CreateTooltipTwo(importantAuraTexture, L["Important_Glow"],
        L["Tooltip_Important_Glow_Entry"])

    local enlargedAuraTexture = contentFrame:CreateTexture(nil, "OVERLAY")
    enlargedAuraTexture:SetAtlas("ui-hud-minimap-zoom-in")
    enlargedAuraTexture:SetPoint("CENTER", importantAuraTexture, "CENTER", -23, -1)
    enlargedAuraTexture:SetSize(18, 18)
    enlargedAuraTexture:EnableMouse(true)
    enlargedAuraTexture:SetScript("OnMouseDown", function(_, mouseButton)
        if mouseButton == "RightButton" then
            BBF.OpenAuraGlowColor("auraEnlargedGlowColor", 1, 0.5, 0)
        end
    end)
    CreateTooltipTwo(enlargedAuraTexture, L["Enlarged_Aura_Icon"],
        L["Tooltip_Enlarged_Aura_Entry"])

    local onlyMeTexture = contentFrame:CreateTexture(nil, "OVERLAY")
    onlyMeTexture:SetAtlas("UI-HUD-UnitFrame-Player-Group-FriendOnlineIcon")
    onlyMeTexture:SetPoint("CENTER", enlargedAuraTexture, "CENTER", -24, 1)
    onlyMeTexture:SetSize(18, 20)
    onlyMeTexture:EnableMouse(true)
    CreateTooltipTwo(onlyMeTexture, L["Only_My_Aura_Icon"], L["Tooltip_Only_My_Aura"])

    local showMineTexture = contentFrame:CreateTexture(nil, "OVERLAY")
    showMineTexture:SetAtlas("UI-HUD-UnitFrame-Player-Group-FriendOnlineIcon")
    showMineTexture:SetPoint("RIGHT", blacklist, "TOPRIGHT", -21, 9)
    showMineTexture:SetSize(18, 20)
    showMineTexture:EnableMouse(true)
    CreateTooltipTwo(showMineTexture, L["Show_Mine_Icon"], L["Tooltip_Show_Mine"])

    local filterCaveat = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    filterCaveat:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", 32, -325)
    filterCaveat:SetWidth(649)
    filterCaveat:SetJustifyH("LEFT")
    filterCaveat:SetText(L["Aura_SpellID_Filter_Caveat"])
    filterCaveat:SetFont(fontSmall, 12)

    local UpdateLeadingGlowBoxes, GatePlayerColumn

    local friendlyFoeFilterBoxes, UpdateFriendlyFoeFilterBoxes = {}, nil

    local playerAuraFiltering = CreateCheckbox("playerAuraFiltering", L["Enable_Aura_Settings"], contentFrame)
    playerAuraFiltering.name = guiFrameAuras.name
    CreateTooltipTwo(playerAuraFiltering, L["Enable_Aura_Settings"], L["Tooltip_Enable_Aura_Settings_TargetFocus_Desc"])
    playerAuraFiltering:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", 50, -347)
    playerAuraFiltering:HookScript("OnClick", function (self)
        if self:GetChecked() then
            if BetterBlizzFramesDB.targetToTXPos == 0 then
                BBF.ShowPopup("BBF_TOT_MESSAGE")
                BetterBlizzFramesDB.targetToTXPos = 31
                BBF.targetToTXPos:SetValue(31)
                BetterBlizzFramesDB.focusToTXPos = 31
                BBF.focusToTXPos:SetValue(31)
                BBF.MoveToTFrames()
            else
                BBF.ShowPopup("BBF_CONFIRM_RELOAD")
            end
            auraWhitelistFrame:SetAlpha(1)
            auraBlacklistFrame:SetAlpha(1)
        else
            if BetterBlizzFramesDB.targetToTXPos == 31 then
                BBF.Print(L["Chat_Aura_Settings_Off"])
                BetterBlizzFramesDB.targetToTXPos = 0
                BBF.targetToTXPos:SetValue(0)
                BetterBlizzFramesDB.focusToTXPos = 0
                BBF.focusToTXPos:SetValue(0)
                BBF.MoveToTFrames()
            end
            auraWhitelistFrame:SetAlpha(0.3)
            auraBlacklistFrame:SetAlpha(0.3)
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end

        CheckAndToggleCheckboxes(playerAuraFiltering)
        UpdateLeadingGlowBoxes()
        UpdateFriendlyFoeFilterBoxes()
    end)

    if not BetterBlizzFramesDB.playerAuraFiltering then
        auraWhitelistFrame:SetAlpha(0.3)
        auraBlacklistFrame:SetAlpha(0.3)
    end

    local auraTestMode = CreateCheckbox("auraTestMode", L["Aura_Test_Mode"], contentFrame)
    auraTestMode:SetPoint("LEFT", playerAuraFiltering.Text, "RIGHT", 8, 0)
    CreateTooltipTwo(auraTestMode, L["Aura_Test_Mode"], L["Tooltip_Aura_Test_Mode_Desc"])
    auraTestMode:HookScript("OnClick", function(self)
        BBF.SetAuraTestMode(self:GetChecked())
    end)

    local enableMasque = CreateCheckbox("enableMasque", L["Add_Masque_Support"], contentFrame)
    enableMasque:SetPoint("LEFT", auraTestMode.Text, "RIGHT", 8, 0)
    CreateTooltipTwo(enableMasque, L["Add_Masque_Support"], L["Tooltip_Add_Masque_Support_Aura_Settings_Desc"] .. "\n\n|cffffaa00" .. L["Tooltip_Add_Masque_Support_Target_Focus_Note"] .. "|r")
    enableMasque:HookScript("OnClick", function()
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    local function OpenColorPicker(entryColors)
        local colorData = entryColors or {0, 1, 0, 1}
        local r, g, b = colorData[1] or 1, colorData[2] or 1, colorData[3] or 1
        local a = colorData[4] or 1

        local function updateColors(newR, newG, newB, newA)
            entryColors[1] = newR
            entryColors[2] = newG
            entryColors[3] = newB
            entryColors[4] = newA or 1

            BBF.RefreshAllAuraFrames()
        end

        local function swatchFunc()
            r, g, b = ColorPickerFrame:GetColorRGB()
            updateColors(r, g, b, a)
        end

        local function opacityFunc()
            a = ColorPickerFrame:GetColorAlpha()
            updateColors(r, g, b, a)
        end

        local function cancelFunc(previousValues)
            if previousValues then
                r, g, b, a = previousValues.r, previousValues.g, previousValues.b, previousValues.a
                updateColors(r, g, b, a)
            end
        end

        ColorPickerFrame.previousValues = { r = r, g = g, b = b, a = a }

        ColorPickerFrame:SetupColorPickerAndShow({
            r = r, g = g, b = b, opacity = a, hasOpacity = true,
            swatchFunc = swatchFunc, opacityFunc = opacityFunc, cancelFunc = cancelFunc
        })
    end

    local COLUMN_TOP = -404
    local COLUMN_ROW_HEIGHT = 23 - pixelsBetweenBoxes

    local function AddGlowColorRightClick(box, option, colorKey)
        box:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        box:HookScript("OnClick", function(self, button)
            if button ~= "RightButton" then return end
            local restored = not self:GetChecked()
            self:SetChecked(restored)
            BetterBlizzFramesDB[option] = restored
            local color = BetterBlizzFramesDB[colorKey]
            if type(color) ~= "table" then
                color = { 1, 1, 1, 1 }
                BetterBlizzFramesDB[colorKey] = color
            end
            OpenColorPicker(color)
        end)
    end

    local leadingGlowBoxes = {}
    function UpdateLeadingGlowBoxes()
        local on = BetterBlizzFramesDB.importantAurasFirst ~= false
        for _, entry in ipairs(leadingGlowBoxes) do
            local box = entry.box
            local parent = box:GetParent()
            local filtered = entry.filter and entry.filter:GetChecked()
                and entry.section and entry.section:GetChecked()
            if (on or filtered) and parent:GetChecked() and playerAuraFiltering:GetChecked() then
                EnableElement(box)
            else
                DisableElement(box)
            end
        end
        if GatePlayerColumn then GatePlayerColumn() end
    end

    local FRIENDLY_FOE_BOX_SIZE = 18
    local FRIENDLY_FOE_ROW_INDENT = 15
    local FRIENDLY_FOE_ENEMY_X, FRIENDLY_FOE_FRIENDLY_X = 117, 138
    local FRIENDLY_FOE_ENEMY_COLOR = { 1, 0.25, 0.25 }
    local FRIENDLY_FOE_FRIENDLY_COLOR = { 0.25, 1, 0.25 }

    function UpdateFriendlyFoeFilterBoxes()
        local aurasOn = playerAuraFiltering:GetChecked()
        for _, entry in ipairs(friendlyFoeFilterBoxes) do
            local rowOn = entry.section:GetChecked() and entry.filter:GetChecked() and true or false
            if entry.pair then
                entry.box:SetShown(rowOn)
            end
            if not entry.locked and aurasOn and rowOn then
                EnableElement(entry.box)
            else
                DisableElement(entry.box)
                if entry.forced and aurasOn then entry.box:SetAlpha(1) end
            end
        end
        if GatePlayerColumn then GatePlayerColumn() end
    end

    local function AddFrameColumn(xOffset, titleText, iconR, iconG, iconB, keys)
        local overrides = keys.overrides or {}
        local function Key(prefix, suffix)
            return overrides[prefix .. suffix] or (prefix .. suffix)
        end

        local reservedX = keys.reserveTopRow and 15 or 0
        local reservedY = keys.reserveTopRow and -COLUMN_ROW_HEIGHT or 0

        local anchor = CreateCheckbox(keys.buffEnable or (keys.buff .. "Enable"),
            L["Show_Buffs"], playerAuraFiltering)
        anchor:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", xOffset + reservedX, COLUMN_TOP + reservedY)
        anchor:HookScript("OnClick", function()
            CheckAndToggleCheckboxes(anchor)
            UpdateFriendlyFoeFilterBoxes()
            BBF.RefreshAllAuraFrames()
        end)

        local title = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        title:SetPoint("LEFT", anchor, "CENTER", 35 - reservedX, 32 - reservedY)
        title:SetText(titleText)
        title:SetFont(fontLarge, 16)
        title:SetTextColor(1,1,1)
        local icon = contentFrame:CreateTexture(nil, "ARTWORK")
        icon:SetAtlas("groupfinder-icon-friend")
        icon:SetSize(28, 28)
        icon:SetPoint("RIGHT", title, "LEFT", -3, 0)
        icon:SetDesaturated(1)
        icon:SetVertexColor(iconR, iconG, iconB)

        local extraHeight = keys.extraHeight or 0
        local border = CreateBorderedFrame(anchor, 195, 324 + 5 * COLUMN_ROW_HEIGHT + extraHeight,
            70 - reservedX, -145 - reservedY - math.floor((5 * COLUMN_ROW_HEIGHT + extraHeight) / 2), contentFrame)

        local function FriendlyFoeBorder(box)
            local tex = box:CreateTexture(nil, "BACKGROUND")
            tex:SetAtlas("AlliedRace-UnlockingFrame-GenderSelectionGlow")
            tex:SetDesaturated(true)
            tex:SetPoint("TOPLEFT", box, "TOPLEFT", 1.5, -1.5)
            tex:SetPoint("BOTTOMRIGHT", box, "BOTTOMRIGHT", -2, 2)
            return tex
        end

        local previous, section = anchor, anchor
        local function Add(key, label, tooltip, extra)
            local box = CreateCheckbox(key, label, section, nil, BBF.RefreshAllAuraFrames)
            if previous == section then
                box:SetPoint("TOPLEFT", section, "BOTTOMLEFT", 15, pixelsBetweenBoxes)
            else
                box:SetPoint("TOPLEFT", previous, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
            end
            if tooltip then CreateTooltipTwo(box, label, tooltip, extra) end
            previous = box
            return box
        end

        local function AddSection(key, label, tooltip)
            local box = CreateCheckbox(key, label, playerAuraFiltering)
            box:SetPoint("TOPLEFT", previous, "BOTTOMLEFT", -15, 0)
            if tooltip then CreateTooltipTwo(box, label, tooltip) end
            box:HookScript("OnClick", function()
                CheckAndToggleCheckboxes(box)
                UpdateLeadingGlowBoxes()
                UpdateFriendlyFoeFilterBoxes()
                BBF.RefreshAllAuraFrames()
            end)
            previous, section = box, box
            return box
        end

        local function AddCategoryFilter(key, label, tooltip)
            local box = Add(key, label, tooltip, L["Tooltip_Aura_Filter_Category_Note"])
            box:HookScript("OnClick", function()
                UpdateLeadingGlowBoxes()
            end)
            return box
        end

        local function AddFriendlyFoeToggles(filterBox, key, omit)
            if not keys.unitFrame then return end
            local locked = key == nil
            local forced = locked and omit ~= nil
            local sub = (not locked) and L["Tooltip_Filter_FriendlyFoe_Default"] or nil
            local lockedNote
            if omit == "Friendly" then
                lockedNote = L["Tooltip_Filter_FriendlyFoe_Locked_Enemy"]
            elseif omit == "Enemy" then
                lockedNote = L["Tooltip_Filter_FriendlyFoe_Locked_Friendly"]
            end
            local owner = filterBox.Text and filterBox.Text:GetText()
            local xShift = (filterBox == section) and FRIENDLY_FOE_ROW_INDENT or 0

            local function FriendlyFoeBox(suffix, xPos, color, title, desc)
                if owner and owner ~= "" then title = title .. " - " .. owner end
                local box
                if locked then
                    box = CreateFrame("CheckButton", nil, filterBox,
                        "InterfaceOptionsCheckButtonTemplate")
                    box:SetChecked(forced)
                else
                    box = CreateCheckbox(key .. suffix, "", filterBox, nil,
                        BBF.RefreshAllAuraFrames)
                end

                local normal, pushed = box:GetNormalTexture(), box:GetPushedTexture()
                if normal then normal:SetTexture(nil) end
                if pushed then pushed:SetTexture(nil) end
                box:SetMotionScriptsWhileDisabled(true)
                box:SetSize(FRIENDLY_FOE_BOX_SIZE, FRIENDLY_FOE_BOX_SIZE)
                box:ClearAllPoints()
                box:SetPoint("LEFT", filterBox, "LEFT", xPos + xShift, 0)
                FriendlyFoeBorder(box):SetVertexColor(unpack(color))
                if locked then
                    CreateTooltipTwo(box, title, lockedNote)
                else
                    CreateTooltipTwo(box, title, desc, sub)
                end
                friendlyFoeFilterBoxes[#friendlyFoeFilterBoxes + 1] = {
                    box = box, filter = filterBox, section = section, locked = locked,
                    forced = forced, pair = true,
                }
                return box
            end

            if omit ~= "Enemy" then
                FriendlyFoeBox("Enemy", FRIENDLY_FOE_ENEMY_X, FRIENDLY_FOE_ENEMY_COLOR,
                    L["Filter_Enemy"], L["Tooltip_Filter_Enemy_Only"])
            end
            if omit ~= "Friendly" then
                FriendlyFoeBox("Friendly", FRIENDLY_FOE_FRIENDLY_X, FRIENDLY_FOE_FRIENDLY_COLOR,
                    L["Filter_Friendly"], L["Tooltip_Filter_Friendly_Only"])
            end

            filterBox:HookScript("OnClick", UpdateFriendlyFoeFilterBoxes)
        end

        AddFriendlyFoeToggles(anchor, keys.buffEnable or (keys.buff .. "Enable"))

        AddFriendlyFoeToggles(
            Add(Key(keys.buff, "FilterWatchList"), L["Whitelist"], L["Tooltip_Whitelist"], L["Tooltip_Whitelist_Desc"]),
            nil, "Enemy")
        AddFriendlyFoeToggles(
            Add(Key(keys.buff, "FilterBlacklist"), L["Blacklist"], L["Tooltip_Blacklist"], L["Tooltip_Aura_Filter_Unit_Note"]),
            nil, "Enemy")
        local importantFilter = AddCategoryFilter(Key(keys.buff, "FilterImportant"),
            L["Important"], L["Tooltip_Aura_Filter_Important"])
        AddFriendlyFoeToggles(importantFilter, Key(keys.buff, "FilterImportant"))
        local defensivesFilter = AddCategoryFilter(Key(keys.buff, "FilterDefensives"),
            L["Defensive_Auras"], L["Tooltip_Aura_Filter_Defensives"])
        AddFriendlyFoeToggles(defensivesFilter, Key(keys.buff, "FilterDefensives"))
        if keys.unitFrame then
            AddFriendlyFoeToggles(
                Add(Key(keys.buff, "FilterMounts"), L["Mount"], L["Tooltip_Aura_Filter_Mounts"]),
                nil, "Enemy")
        end
        local buffShort = Add(Key(keys.buff, "FilterLessMinite"), L["Under_One_Min"], L["Tooltip_Under_One_Min"]
            .. "\n\n|cff32f795" .. L["Right_Click_To_Open_Settings"] .. "|r")
        BBF.HookShortDurationBox(buffShort)
        AddFriendlyFoeToggles(buffShort, Key(keys.buff, "FilterLessMinite"))
        if keys.unitFrame then
            AddFriendlyFoeToggles(
                Add(Key(keys.buff, "FilterOnlyMe"), L["Only_Mine"], L["Tooltip_Aura_Only_Mine"]),
                nil, "Enemy")
            AddFriendlyFoeToggles(
                Add(Key(keys.buff, "FilterPurgeable"), L["Purgeable"], L["Tooltip_Aura_Purgeable"]),
                Key(keys.buff, "FilterPurgeable"))
        end

        if not keys.unitFrame then
            local filteredIcon = Add("showHiddenAurasIcon", L["Filtered_Buffs_Icon"],
                L["Tooltip_Filtered_Buffs_Icon_Desc"])

            local changeIcon = CreateFrame("Button", "ChangeIconButton", filteredIcon, "UIPanelButtonTemplate")
            changeIcon:SetPoint("LEFT", filteredIcon.Text, "RIGHT", 3, 0)
            changeIcon:SetSize(37, 20)
            changeIcon:SetText(L["Icon"])
            SetButtonFont(changeIcon)
            local iconChangeWindow
            changeIcon:SetScript("OnClick", function()
                iconChangeWindow = iconChangeWindow or CreateIconChangeWindow()
                iconChangeWindow:Show()
            end)

            local function UpdateChangeIcon(shown)
                changeIcon:SetAlpha(shown and 1 or 0)
                changeIcon:SetEnabled(shown and true or false)
            end
            UpdateChangeIcon(BetterBlizzFramesDB.showHiddenAurasIcon)
            filteredIcon:HookScript("OnClick", function(self)
                UpdateChangeIcon(self:GetChecked())
                if not self:GetChecked() then
                    BetterBlizzFramesDB.toggleIconPosition = nil
                    BBF.UpdateHiddenAuraButtonPos()
                end
            end)
        end

        local debuffSection = AddSection(keys.debuffEnable or (keys.debuff .. "Enable"), L["Show_Debuffs"])
        AddFriendlyFoeToggles(debuffSection, keys.debuffEnable or (keys.debuff .. "Enable"))
        AddFriendlyFoeToggles(
            Add(Key(keys.debuff, "FilterWatchList"), L["Whitelist"], L["Tooltip_Aura_Whitelist_Filter"], L["Tooltip_Aura_Filter_Unit_Note"]),
            nil, "Friendly")
        AddFriendlyFoeToggles(
            Add(Key(keys.debuff, "FilterBlacklist"), L["Blacklist"], L["Tooltip_Aura_Blacklist_Filter"], L["Tooltip_Aura_Filter_Unit_Note"]),
            nil, "Friendly")
        local ccFilter = AddCategoryFilter(Key(keys.debuff, "FilterCrowdControl"),
            L["Crowd_Control"], L["Tooltip_Aura_Filter_CC"])
        AddFriendlyFoeToggles(ccFilter, Key(keys.debuff, "FilterCrowdControl"))
        if keys.unitFrame then
            local dispellable = Add(Key(keys.debuff, "FilterDispellable"),
                L["Dispellable"], L["Tooltip_Aura_Dispellable"])
            AddFriendlyFoeToggles(dispellable, nil, "Enemy")

            local dispellableAny = CreateCheckbox(Key(keys.debuff, "FilterDispellableAny"),
                L["Always_Show"], dispellable, nil, BBF.RefreshAllAuraFrames)
            dispellableAny:SetPoint("TOPLEFT", dispellable, "BOTTOMLEFT", 15, pixelsBetweenBoxes)
            CreateTooltipTwo(dispellableAny, L["Always_Show"], L["Tooltip_Aura_Dispellable_Any"])

            friendlyFoeFilterBoxes[#friendlyFoeFilterBoxes + 1] = {
                box = dispellableAny, filter = dispellable, section = section,
            }

            local outdent = CreateFrame("Frame", nil, section)
            outdent:SetSize(23, 23)
            outdent:SetPoint("TOPLEFT", dispellableAny, "TOPLEFT", -15, 0)
            previous = outdent

            dispellable:HookScript("OnClick", function()
                CheckAndToggleCheckboxes(dispellable)
                UpdateFriendlyFoeFilterBoxes()
            end)
        end
        local debuffShort = Add(Key(keys.debuff, "FilterLessMinite"), L["Under_One_Min"], L["Tooltip_Under_One_Min"]
            .. "\n\n|cff32f795" .. L["Right_Click_To_Open_Settings"] .. "|r")
        BBF.HookShortDurationBox(debuffShort)
        AddFriendlyFoeToggles(debuffShort, Key(keys.debuff, "FilterLessMinite"))
        if keys.unitFrame then
            AddFriendlyFoeToggles(
                Add(Key(keys.debuff, "FilterOnlyMe"), L["Only_Mine"], L["Tooltip_Aura_Only_Mine_Debuff"]),
                nil, "Friendly")
        end

        local glowSection = AddSection(keys.prefix .. "AuraGlows", L["Extra_Aura_Settings"])
        keys.sections = { anchor, debuffSection, glowSection }

        local function AddGlow(key, label, tooltip, colorKey, extra, colorNote)
            local box = Add(key, label, tooltip .. "\n\n" .. (colorNote or L["Tooltip_Glow_Color_Shared"]), extra)
            AddGlowColorRightClick(box, key, colorKey)
            return box
        end

        leadingGlowBoxes[#leadingGlowBoxes + 1] = {
            box = AddGlow(keys.importantGlow, L["Important_Glow"], L["Tooltip_Important_Glow_Desc"],
                "auraImportantGlowColor", L["Tooltip_Needs_Important_Auras_First"]),
            filter = importantFilter, section = anchor,
        }
        leadingGlowBoxes[#leadingGlowBoxes + 1] = {
            box = AddGlow(keys.prefix .. "AuraDefensiveGlow", L["Defensives_Glow"], L["Tooltip_Defensive_Glow_Desc"],
                "auraDefensiveGlowColor", L["Tooltip_Needs_Important_Auras_First"]),
            filter = defensivesFilter, section = anchor,
        }
        leadingGlowBoxes[#leadingGlowBoxes + 1] = {
            box = AddGlow(keys.prefix .. "AuraCCGlow", L["CC_Glow"], L["Tooltip_CC_Auras_Desc"],
                "auraCCGlowColor", L["Tooltip_Needs_Important_Auras_First"]),
            filter = ccFilter, section = debuffSection,
        }

        AddGlow(keys.purgeGlow, L["Purge_Glow"], L["Tooltip_Purge_Glow_Desc"],
            "purgeTextureColorRGB", nil, L["Tooltip_Purge_Glow_Color_Shared"])

        if keys.unitFrame then
            AddGlow(keys.pandemicGlow, L["Pandemic_Glow"], L["Tooltip_Pandemic_Glow_Midnight_Desc"],
                "auraPandemicGlowColor", L["Tooltip_Pandemic_Glow_Midnight_Extra"])
        end

        if keys.prd then
            local prdBox = CreateCheckbox("prdAurasEnabled", L["Show_Buffs_On_PRD"], playerAuraFiltering)
            prdBox:SetPoint("TOPLEFT", previous, "BOTTOMLEFT", -35, 0)
            CreateTooltipTwo(prdBox, L["Show_Buffs_On_PRD"], L["Tooltip_Show_Buffs_On_PRD_Desc"], nil, "ANCHOR_LEFT")
            prdBox:HookScript("OnClick", function(self)
                CheckAndToggleCheckboxes(self)
                BBF.RefreshAllAuraFrames()
                if self:GetChecked() then BBF.CheckPrdAuraClash() end
            end)
            keys.prdBox = prdBox

            previous = prdBox
            for _, filter in ipairs({
                { "prdBuffFilterWatchList", L["Whitelist"], L["Tooltip_Whitelist"], L["Tooltip_Whitelist_Desc"] },
                { "prdBuffFilterBlacklist", L["Blacklist"], L["Tooltip_Blacklist"] },
                { "prdBuffFilterImportant", L["Important"], L["Tooltip_Aura_Filter_Important"] },
                { "prdBuffFilterDefensives", L["Defensive_Auras"], L["Tooltip_Aura_Filter_Defensives"] },
                { "prdBuffFilterLessMinite", L["Under_One_Min"], L["Tooltip_Under_One_Min"]
                    .. "\n\n|cff32f795" .. L["Right_Click_To_Open_Settings"] .. "|r" },
                { "prdBuffFilterOnlyMe", L["Only_Mine"], L["Tooltip_PRD_Only_Mine_Desc"] },
            }) do
                local box = CreateCheckbox(filter[1], filter[2], prdBox, nil, BBF.RefreshAllAuraFrames)
                box:SetPoint("TOPLEFT", previous, "BOTTOMLEFT", previous == prdBox and 15 or 0, pixelsBetweenBoxes)
                CreateTooltipTwo(box, filter[2], filter[3], filter[4], "ANCHOR_LEFT")
                if filter[1] == "prdBuffFilterLessMinite" then
                    BBF.HookShortDurationBox(box)
                end
                previous = box
            end
        end

        return border, previous
    end

    local targetBorder = AddFrameColumn(64, L["Target_Frame"], 1, 0, 0, {
        prefix = "target", buff = "targetBuff", debuff = "targetdeBuff",
        importantGlow = "targetImportantAuraGlow", purgeGlow = "targetBuffPurgeGlow",
        pandemicGlow = "targetdeBuffPandemicGlow",
        unitFrame = true, extraHeight = COLUMN_ROW_HEIGHT,
    })

    local focusBorder = AddFrameColumn(285, L["Focus_Frame"], 0, 1, 0, {
        prefix = "focus", buff = "focusBuff", debuff = "focusdeBuff",
        importantGlow = "focusImportantAuraGlow", purgeGlow = "focusBuffPurgeGlow",
        pandemicGlow = "focusdeBuffPandemicGlow",
        unitFrame = true, extraHeight = COLUMN_ROW_HEIGHT,
    })

    local playerColumnX = 506
    local playerColumnKeys = {
        prefix = "player", buff = "PlayerAuraFrameBuff", debuff = "PlayerAuraFramedeBuff",
        importantGlow = "playerAuraImportantGlow", purgeGlow = "showPurgeTextureOnSelf",
        reserveTopRow = true, prd = true, extraHeight = 3 * COLUMN_ROW_HEIGHT + 12,
        overrides = {
            PlayerAuraFrameBuffFilterBlacklist = "playerBuffFilterBlacklist",
            PlayerAuraFramedeBuffFilterBlacklist = "playerdeBuffFilterBlacklist",
        },
    }
    local playerBorder = AddFrameColumn(playerColumnX, L["Label_Player_Auras"], 1, 1, 1, playerColumnKeys)

    UpdateLeadingGlowBoxes()
    UpdateFriendlyFoeFilterBoxes()

    --------------------------
    -- Frame settings
    --------------------------
    local targetAndFocusAuraSettings = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    targetAndFocusAuraSettings:SetPoint("TOPLEFT", targetBorder, "BOTTOMLEFT", 2, -8)
    targetAndFocusAuraSettings:SetText(L["Target_And_Focus_Aura_Settings"])
    targetAndFocusAuraSettings:SetFont(fontLarge, 15)
    targetAndFocusAuraSettings:SetTextColor(1, 1, 1)

    local targetAndFocusAuraScale = CreateSlider(playerAuraFiltering, L["All_Aura_Size"], 0.7, 2, 0.01, "targetAndFocusAuraScale")
    targetAndFocusAuraScale:SetPoint("TOPLEFT", targetAndFocusAuraSettings, "BOTTOMLEFT", 10, -20)
    CreateTooltip(targetAndFocusAuraScale, L["Tooltip_All_Aura_Size"])

    local targetAndFocusSmallAuraScale = CreateSlider(playerAuraFiltering, L["Small_Aura_Size"], 0.7, 2, 0.01, "targetAndFocusSmallAuraScale")
    targetAndFocusSmallAuraScale:SetPoint("TOP", targetAndFocusAuraScale, "BOTTOM", 0, -20)
    CreateTooltip(targetAndFocusSmallAuraScale, L["Tooltip_Small_Aura_Size"])

    local sameSizeAuras = CreateCheckbox("sameSizeAuras", L["Same_Size"], playerAuraFiltering)
    sameSizeAuras:SetPoint("LEFT", targetAndFocusSmallAuraScale, "RIGHT", 3, 2)
    CreateTooltipTwo(sameSizeAuras, L["Same_Size"], L["Tooltip_Same_Size"])
    sameSizeAuras:HookScript("OnClick", function(self)
        if self:GetChecked() then
            DisableElement(targetAndFocusSmallAuraScale)
        else
            EnableElement(targetAndFocusSmallAuraScale)
        end
    end)
    if BetterBlizzFramesDB.sameSizeAuras then
        DisableElement(targetAndFocusSmallAuraScale)
    end

    local UpdateAuraWidthText, UpdateAuraWidthSeparate

    local auraWidthSpace = CreateSlider(playerAuraFiltering, L["Aura_Row_Width"], 20, 400, 1, "auraWidthSpace")
    auraWidthSpace:SetPoint("TOPLEFT", targetAndFocusSmallAuraScale, "BOTTOMLEFT", 0, -17)
    auraWidthSpace.integerOnly = true
    CreateTooltipTwo(auraWidthSpace, L["Aura_Row_Width"], L["Tooltip_Aura_Row_Width"])
    auraWidthSpace:HookScript("OnValueChanged", function()
        if UpdateAuraWidthText then UpdateAuraWidthText() end
    end)

    local auraWidthSpaceFullWidth = auraWidthSpace:GetWidth()
    local auraWidthSpaceGap = 8
    local auraWidthSpaceHalfWidth = (auraWidthSpaceFullWidth - auraWidthSpaceGap) / 2

    local auraWidthSpaceFocus = CreateSlider(playerAuraFiltering, L["Aura_Row_Width_Focus"], 20, 400, 1, "auraWidthSpaceFocus", nil, auraWidthSpaceHalfWidth)
    auraWidthSpaceFocus:SetPoint("LEFT", auraWidthSpace, "RIGHT", auraWidthSpaceGap, 0)
    auraWidthSpaceFocus.integerOnly = true
    auraWidthSpaceFocus.Text:Hide()
    auraWidthSpaceFocus:Hide()
    CreateTooltipTwo(auraWidthSpaceFocus, L["Aura_Row_Width_Focus"], L["Tooltip_Aura_Row_Width"])
    auraWidthSpaceFocus:HookScript("OnValueChanged", function()
        if UpdateAuraWidthText then UpdateAuraWidthText() end
    end)

    local auraWidthSpaceSeparate = CreateCheckbox("auraWidthSpaceSeparate", L["Separate"], playerAuraFiltering)
    CreateTooltipTwo(auraWidthSpaceSeparate, L["Separate"], L["Tooltip_Aura_Row_Width_Separate"])
    auraWidthSpaceSeparate:HookScript("OnClick", function()
        if UpdateAuraWidthSeparate then UpdateAuraWidthSeparate() end
        BBF.PreviewAuraRowWidth()
    end)

    function UpdateAuraWidthText()
        local target = BetterBlizzFramesDB.auraWidthSpace or 150
        local focus = BetterBlizzFramesDB.auraWidthSpaceFocus or target
        local text = L["Aura_Row_Width"] .. ": " .. math.floor(target)
        if BetterBlizzFramesDB.auraWidthSpaceSeparate then
            text = text .. " -/- " .. math.floor(focus)
        end
        auraWidthSpace.Text:SetText(text)
    end

    function UpdateAuraWidthSeparate()
        local separate = BetterBlizzFramesDB.auraWidthSpaceSeparate and true or false
        auraWidthSpaceFocus:SetShown(separate)
        auraWidthSpace:SetWidth(separate and auraWidthSpaceHalfWidth or auraWidthSpaceFullWidth)

        auraWidthSpace.Text:ClearAllPoints()
        if separate then
            auraWidthSpace.Text:SetPoint("BOTTOM", auraWidthSpace, "TOPRIGHT", auraWidthSpaceGap / 2, 0)
        else
            auraWidthSpace.Text:SetPoint("BOTTOM", auraWidthSpace, "TOP", 0, 0)
        end

        auraWidthSpaceSeparate:ClearAllPoints()
        auraWidthSpaceSeparate:SetPoint("LEFT", separate and auraWidthSpaceFocus or auraWidthSpace, "RIGHT", 3, 2)

        CreateTooltipTwo(auraWidthSpace, separate and L["Aura_Row_Width_Target"] or L["Aura_Row_Width"], L["Tooltip_Aura_Row_Width"])
        UpdateAuraWidthText()
    end

    UpdateAuraWidthSeparate()

    local targetAndFocusAuraOffsetX = CreateSlider(playerAuraFiltering, L["X_Offset"], -50, 50, 1, "targetAndFocusAuraOffsetX", "X")
    targetAndFocusAuraOffsetX:SetPoint("TOPLEFT", auraWidthSpace, "BOTTOMLEFT", 0, -17)

    local targetAndFocusAuraOffsetY = CreateSlider(playerAuraFiltering, L["Y_Offset"], -50, 50, 1, "targetAndFocusAuraOffsetY", "Y")
    targetAndFocusAuraOffsetY:SetPoint("TOPLEFT", targetAndFocusAuraOffsetX, "BOTTOMLEFT", 0, -17)

    local targetAndFocusHorizontalGap = CreateSlider(playerAuraFiltering, L["Horizontal_Gap"], 0, 18, 0.5, "targetAndFocusHorizontalGap", "X")
    targetAndFocusHorizontalGap:SetPoint("TOPLEFT", targetAndFocusAuraOffsetY, "BOTTOMLEFT", 0, -17)

    local targetAndFocusVerticalGap = CreateSlider(playerAuraFiltering, L["Vertical_Gap"], 0, 18, 0.5, "targetAndFocusVerticalGap", "Y")
    targetAndFocusVerticalGap:SetPoint("TOPLEFT", targetAndFocusHorizontalGap, "BOTTOMLEFT", 0, -17)

    local auraTypeGap = CreateSlider(playerAuraFiltering, L["Aura_Type_Gap"], 0, 30, 1, "auraTypeGap", "Y")
    auraTypeGap:SetPoint("TOPLEFT", targetAndFocusVerticalGap, "BOTTOMLEFT", 0, -17)
    CreateTooltip(auraTypeGap, L["Tooltip_Aura_Type_Gap"])

    local auraHighlightScale = CreateSlider(playerAuraFiltering, L["Scale_Highlighted_Auras"], 1, 2, 0.05, "auraHighlightScale")
    auraHighlightScale:SetPoint("TOPLEFT", auraTypeGap, "BOTTOMLEFT", 0, -17)
    CreateTooltip(auraHighlightScale, L["Tooltip_Scale_Highlighted_Auras"])

    local enlargedAuraSize = CreateSlider(playerAuraFiltering, L["Enlarged_Aura_Scale"], 1, 2, 0.01, "enlargedAuraSize")
    enlargedAuraSize:SetPoint("TOPLEFT", auraHighlightScale, "BOTTOMLEFT", 0, -17)
    CreateTooltipTwo(enlargedAuraSize, L["Enlarged_Aura_Scale"], L["Tooltip_Enlarged_Aura_Scale"])

    local maxTargetBuffs = CreateSlider(playerAuraFiltering, L["Max_Buffs"], 1, 32, 1, "maxTargetBuffs")
    maxTargetBuffs:SetPoint("TOPLEFT", enlargedAuraSize, "BOTTOMLEFT", 0, -17)
    maxTargetBuffs.integerOnly = true
    CreateTooltipTwo(maxTargetBuffs, L["Max_Buffs"], L["Tooltip_Max_Buffs_Desc"], L["Tooltip_Max_Auras_Note"])

    local maxTargetDebuffs = CreateSlider(playerAuraFiltering, L["Max_Debuffs"], 1, 16, 1, "maxTargetDebuffs")
    maxTargetDebuffs:SetPoint("TOPLEFT", maxTargetBuffs, "BOTTOMLEFT", 0, -17)
    maxTargetDebuffs.integerOnly = true
    CreateTooltipTwo(maxTargetDebuffs, L["Max_Debuffs"], L["Tooltip_Max_Debuffs_Desc"], L["Tooltip_Max_Auras_Note"])

    local function AddColorButton(anchorTo, dbKey, tooltipTitle)
        local button = CreateFrame("Button", nil, playerAuraFiltering, "UIPanelButtonTemplate")
        button:SetText(L["Color"])
        SetButtonFont(button)
        button:SetSize(43, 18)
        button:SetPoint("LEFT", anchorTo.Text, "RIGHT", 2, 0)
        button:SetScript("OnClick", function()
            OpenColorPicker(BetterBlizzFramesDB[dbKey])
        end)
        CreateTooltip(button, tooltipTitle)
        return button
    end

    local playerAuraSettings = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    playerAuraSettings:SetPoint("TOP", playerBorder, "BOTTOM", 0, -8)
    playerAuraSettings:SetText(L["Player_Aura_Settings"])
    playerAuraSettings:SetFont(fontLarge, 15)
    playerAuraSettings:SetTextColor(1, 1, 1)

    local enablePlayerBuffFiltering = CreateCheckbox("enablePlayerBuffFiltering", L["Enable_Player_Aura_Adjustments"], playerAuraFiltering)
    enablePlayerBuffFiltering:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", playerColumnX - 5, COLUMN_TOP)

    local clickthroughPlayerAuras = CreateCheckbox("clickthroughPlayerAuras", L["Clickthrough_Player_Auras"], enablePlayerBuffFiltering)
    clickthroughPlayerAuras:SetPoint("TOPLEFT", playerAuraSettings, "BOTTOMLEFT", -10, 0)
    CreateTooltip(clickthroughPlayerAuras, L["Tooltip_Clickthrough_Player_Auras"], "ANCHOR_LEFT")

    local addCooldownFramePlayerAuras = CreateCheckbox("addCooldownFramePlayerAuras", L["Player_Aura_Cooldown_Swipe"], enablePlayerBuffFiltering)
    addCooldownFramePlayerAuras:SetPoint("TOPLEFT", clickthroughPlayerAuras, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(addCooldownFramePlayerAuras, L["Player_Aura_Cooldown_Swipe"], L["Tooltip_Player_Aura_Cooldown_Swipe_Desc"])
    addCooldownFramePlayerAuras:HookScript("OnClick", function()
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    local playerAuraDurationOnIcon = CreateCheckbox("playerAuraDurationOnIcon", L["Aura_Duration_On_Icon"], enablePlayerBuffFiltering, nil, BBF.RefreshAllAuraFrames)
    playerAuraDurationOnIcon:SetPoint("TOPLEFT", addCooldownFramePlayerAuras, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(playerAuraDurationOnIcon, L["Aura_Duration_On_Icon"], L["Tooltip_Aura_Duration_On_Icon_Desc"] .. "\n\n|cff32f795" .. L["Right_Click_More_Settings"] .. "|r")
    playerAuraDurationOnIcon:HookScript("OnClick", function()
        if BBF.DurationOnIconWindow then
            BBF.DurationOnIconWindow.Sync()
        end
    end)
    playerAuraDurationOnIcon:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            GameTooltip:Hide()
            BBF.OpenDurationOnIconWindow(self)
        end
    end)
    playerAuraDurationOnIcon.searchPopup = true

    local auraLegacyBorder = CreateCheckbox("auraLegacyBorder", L["Legacy_Aura_Border"], enablePlayerBuffFiltering)
    auraLegacyBorder:SetPoint("TOPLEFT", playerAuraDurationOnIcon, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(auraLegacyBorder, L["Legacy_Aura_Border"], L["Tooltip_Legacy_Aura_Border_Desc"])
    auraLegacyBorder:HookScript("OnClick", function(self)
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    local playerAuraDurationColor = CreateCheckbox("playerAuraDurationColor", L["Duration_Text_Color"], enablePlayerBuffFiltering, nil, BBF.RefreshAllAuraFrames)
    playerAuraDurationColor:SetPoint("TOPLEFT", auraLegacyBorder, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(playerAuraDurationColor, L["Duration_Text_Color"], L["Tooltip_Duration_Text_Color_Desc"])
    playerAuraDurationColor:HookScript("OnShow", function(self)
        self:SetChecked(BetterBlizzFramesDB.playerAuraDurationColor and true or false)
    end)
    AddColorButton(playerAuraDurationColor, "playerAuraDurationColorRGB", L["Duration_Text_Color"])

    local hidePlayerWeaponEnchants = CreateCheckbox("hidePlayerWeaponEnchants", L["Hide_Weapon_Enchants"], enablePlayerBuffFiltering)
    hidePlayerWeaponEnchants:SetPoint("TOPLEFT", playerAuraDurationColor, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hidePlayerWeaponEnchants, L["Hide_Weapon_Enchants"], L["Tooltip_Hide_Weapon_Enchants_Desc"])
    hidePlayerWeaponEnchants:HookScript("OnClick", function()
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    local raisePlayerAuraStrata = CreateCheckbox("raisePlayerAuraStrata", L["Raise_Strata"], enablePlayerBuffFiltering, nil, BBF.UpdatePlayerAuraStrata)
    raisePlayerAuraStrata:SetPoint("TOPLEFT", hidePlayerWeaponEnchants, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(raisePlayerAuraStrata, L["Raise_Strata"], L["Tooltip_Raise_Strata_Desc"])

    local playerAuraSpacingX = CreateSlider(enablePlayerBuffFiltering, L["Horizontal_Padding"], 0, 10, 1, "playerAuraSpacingX", "X")
    playerAuraSpacingX:SetPoint("TOPLEFT", raisePlayerAuraStrata, "BOTTOMLEFT", 10, -20)
    CreateTooltip(playerAuraSpacingX, L["Tooltip_Horizontal_Aura_Padding"], "ANCHOR_LEFT")

    local playerAuraSpacingY = CreateSlider(enablePlayerBuffFiltering, L["Vertical_Padding"], -10, 10, 1, "playerAuraSpacingY", "Y")
    playerAuraSpacingY:SetPoint("TOP", playerAuraSpacingX, "BOTTOM", 0, -15)

    local playerAuraSortMethod = CreateSimpleDropdown("playerAuraSortMethod", enablePlayerBuffFiltering, L["Aura_Sort_Method"], "playerAuraSortMethod",
        { "blizzard", "default", "expiration", "firstending", "lastending", "name" },
        BBF.RefreshAllAuraFrames,
        { anchorFrame = playerAuraSpacingY, x = 42, y = -8 }, 130)
    CreateTooltipTwo(playerAuraSortMethod, L["Aura_Sort_Method"], L["Tooltip_Player_Aura_Sort_Method_Desc"], nil, "ANCHOR_LEFT")

    local useEditMode = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    useEditMode:SetPoint("TOP", playerAuraSortMethod, "BOTTOM", -20, -16)
    useEditMode:SetText(L["Use_Edit_Mode_For_Other_Settings"])
    useEditMode:SetFont(fontSmall, 11)

    do
        local prdBox = playerColumnKeys.prdBox

        local prdAuraSettings = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        prdAuraSettings:SetPoint("TOPLEFT", playerAuraSpacingY, "TOPLEFT", 0, -103)
        prdAuraSettings:SetText(L["PRD_Aura_Settings"])
        prdAuraSettings:SetFont(fontLarge, 15)
        prdAuraSettings:SetTextColor(1, 1, 1)

        local previous
        for i, setting in ipairs({
            { L["PRD_Aura_Scale"], 0.3, 3, 0.01, "prdAuraScale", L["Tooltip_PRD_Aura_Scale_Desc"] },
            { L["PRD_Aura_X"], -100, 100, 0.5, "prdAuraXPos" },
            { L["PRD_Aura_Y"], -100, 100, 0.5, "prdAuraYPos" },
            { L["PRD_Auras_Per_Row"], 1, 16, 1, "prdAuraRowAmount" },
            { L["PRD_Max_Auras"], 1, 12, 1, "prdAuraLimit", L["Tooltip_PRD_Max_Auras_Desc"], L["Tooltip_Max_Auras_Note"] },
        }) do
            local slider = CreateSlider(prdBox, setting[1], setting[2], setting[3], setting[4], setting[5])
            if i == 1 then
                slider:SetPoint("TOPLEFT", prdAuraSettings, "BOTTOMLEFT", 0, -20)
            else
                slider:SetPoint("TOP", previous, "BOTTOM", 0, -15)
            end
            slider.integerOnly = setting[4] == 1
            if setting[6] then
                CreateTooltipTwo(slider, setting[1], setting[6], setting[7], "ANCHOR_LEFT")
            end
            previous = slider
        end

        CreateSimpleDropdown("prdAuraAlign", prdBox, L["Align"], "prdAuraAlign",
            { "Left", "Center", "Right" }, BBF.RefreshAllAuraFrames,
            { anchorFrame = previous, x = 42, y = -8 }, 130)

        BBF.SyncPrdAurasCheckbox = function()
            prdBox:SetChecked(BetterBlizzFramesDB.prdAurasEnabled and true or false)
            CheckAndToggleCheckboxes(prdBox)
        end
    end

    enablePlayerBuffFiltering:HookScript("OnClick", function (self)
        CheckAndToggleCheckboxes(enablePlayerBuffFiltering)
        BBF.ApplyPlayerAuraStrata()
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local function DisableTree(frame)
        for i = 1, frame:GetNumChildren() do
            local child = select(i, frame:GetChildren())
            local kind = child:GetObjectType()
            if kind == "CheckButton" or kind == "Slider" or kind == "Button" then
                DisableElement(child)
            end
            DisableTree(child)
        end
    end

    function GatePlayerColumn()
        if playerAuraFiltering:GetChecked() and enablePlayerBuffFiltering:GetChecked() then return end
        for _, section in ipairs(playerColumnKeys.sections) do
            DisableElement(section)
            DisableTree(section)
        end
    end

    enablePlayerBuffFiltering:HookScript("OnClick", function(self)
        if self:GetChecked() and playerAuraFiltering:GetChecked() then
            for _, section in ipairs(playerColumnKeys.sections) do
                EnableElement(section)
                CheckAndToggleCheckboxes(section)
            end
        end
        UpdateLeadingGlowBoxes()
        UpdateFriendlyFoeFilterBoxes()
    end)
    GatePlayerColumn()

    local moreAuraSettings = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    moreAuraSettings:SetPoint("TOPLEFT", focusBorder, "BOTTOMLEFT", 21, -8)
    moreAuraSettings:SetText(L["More_Aura_Settings"])
    moreAuraSettings:SetFont(fontLarge, 15)
    moreAuraSettings:SetTextColor(1, 1, 1)

    local showAuraCdText = CreateCheckbox("showAuraCdText", L["Show_Aura_Timer_Text"], playerAuraFiltering)
    showAuraCdText:SetPoint("TOPLEFT", moreAuraSettings, "BOTTOMLEFT", -4, -6)
    CreateTooltipTwo(showAuraCdText, L["Show_Aura_Timer_Text"], L["Tooltip_Show_Aura_Timer_Text"] .. "\n\n|cff32f795" .. L["Right_Click_More_Settings"] .. "|r")
    BBF.CreateAuraTextWindow(showAuraCdText)

    local importantAurasFirst = CreateCheckbox("importantAurasFirst", L["Important_Auras_First"], playerAuraFiltering)
    importantAurasFirst:SetPoint("TOPLEFT", showAuraCdText, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(importantAurasFirst, L["Important_Auras_First"], L["Tooltip_Important_Auras_First_Desc"])
    importantAurasFirst:HookScript("OnClick", function()
        UpdateLeadingGlowBoxes()
    end)

    local smallGlow = CreateCheckbox("auraSmallGlow", L["Smaller_Glow"], playerAuraFiltering, nil, BBF.RefreshAllAuraFrames)
    smallGlow:SetPoint("TOPLEFT", importantAurasFirst, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(smallGlow, L["Smaller_Glow"], L["Tooltip_Smaller_Glow"])

    local increaseAuraStrata = CreateCheckbox("increaseAuraStrata", L["Increase_Aura_Frame_Strata"], playerAuraFiltering)
    increaseAuraStrata:SetPoint("TOPLEFT", smallGlow, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(increaseAuraStrata, L["Increase_Aura_Frame_Strata"], L["Tooltip_Increase_Aura_Frame_Strata"])
    increaseAuraStrata:HookScript("OnClick", function(self)
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local hideUnitframeAuraTooltips = CreateCheckbox("hideUnitframeAuraTooltips", L["Hide_UnitFrame_Aura_Tooltips"], playerAuraFiltering)
    hideUnitframeAuraTooltips:SetPoint("TOPLEFT", increaseAuraStrata, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hideUnitframeAuraTooltips, L["Hide_UnitFrame_Aura_Tooltips"], L["Tooltip_Hide_UnitFrame_Aura_Tooltips"])

    local pixelBorderAuras = CreateCheckbox("pixelBorderAuras", L["Pixel_Border_Auras"], playerAuraFiltering)
    pixelBorderAuras:SetPoint("TOPLEFT", hideUnitframeAuraTooltips, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(pixelBorderAuras, L["Pixel_Border_Auras"], L["Tooltip_Pixel_Border_Auras_Desc"])
    pixelBorderAuras:HookScript("OnClick", function(self)
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    local removeDebuffColorBorder = CreateCheckbox("removeDebuffColorBorder", L["Remove_Debuff_Color_Border"], playerAuraFiltering)
    removeDebuffColorBorder:SetPoint("TOPLEFT", pixelBorderAuras, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(removeDebuffColorBorder, L["Remove_Debuff_Color_Border"], L["Tooltip_Remove_Debuff_Color_Border"])
    removeDebuffColorBorder:HookScript("OnClick", function(self)
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    local auraTooltipSpellID = CreateCheckbox("auraTooltipSpellID", L["Aura_Tooltip_Spell_ID"], playerAuraFiltering)
    auraTooltipSpellID:SetPoint("TOPLEFT", removeDebuffColorBorder, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(auraTooltipSpellID, L["Aura_Tooltip_Spell_ID"], L["Tooltip_Aura_Tooltip_Spell_ID_Desc"])
    auraTooltipSpellID:HookScript("OnClick", function(self)
        BBF.ApplyAuraTooltipSpellID(not self:GetChecked())
    end)

    local hideLongAuraDurationText = CreateCheckbox("auraHideLongDurationText", L["Hide_Long_Aura_Duration_Text"], playerAuraFiltering, nil, BBF.RefreshAllAuraFrames)
    hideLongAuraDurationText:SetPoint("TOPLEFT", auraTooltipSpellID, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hideLongAuraDurationText, L["Hide_Long_Aura_Duration_Text"], L["Tooltip_Hide_Long_Aura_Duration_Text_Desc"])

    local auraSortMethod = CreateSimpleDropdown("auraSortMethod", playerAuraFiltering, L["Aura_Sort_Method"], "auraSortMethod",
        { "blizzard", "stable", "expiration", "firstending", "lastending", "name" },
        BBF.RefreshAllAuraFrames,
        { anchorFrame = hideLongAuraDurationText, x = 30, y = -8 }, 130)
    CreateTooltipTwo(auraSortMethod, L["Aura_Sort_Method"], L["Tooltip_Aura_Sort_Method_Desc"], nil, "ANCHOR_LEFT")

    local purgeSettings = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    purgeSettings:SetPoint("TOPLEFT", hideLongAuraDurationText, "TOPLEFT", 4, -66)
    purgeSettings:SetText(L["Purge_Settings"])
    purgeSettings:SetFont(fontLarge, 15)
    purgeSettings:SetTextColor(1, 1, 1)

    local purgeableAurasFirst = CreateCheckbox("purgeableAurasFirst", L["Purgeable_Auras_First"], playerAuraFiltering)
    purgeableAurasFirst:SetPoint("TOPLEFT", purgeSettings, "BOTTOMLEFT", -4, -6)
    CreateTooltipTwo(purgeableAurasFirst, L["Purgeable_Auras_First"], L["Tooltip_Purgeable_Auras_First_Desc"])

    local hidePurgeTexture = CreateCheckbox("hidePurgeTexture", L["Hide_Purge_Texture"], playerAuraFiltering, nil, BBF.RefreshAllAuraFrames)
    hidePurgeTexture:SetPoint("TOPLEFT", purgeableAurasFirst, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hidePurgeTexture, L["Hide_Purge_Texture"], L["Tooltip_Hide_Purge_Texture"])

    local showPurgeTextureOnFriendly = CreateCheckbox("showPurgeTextureOnFriendly", L["Show_Purge_Texture_On_Friendly"], playerAuraFiltering, nil, BBF.RefreshAllAuraFrames)
    showPurgeTextureOnFriendly:SetPoint("TOPLEFT", hidePurgeTexture, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(showPurgeTextureOnFriendly, L["Show_Purge_Texture_On_Friendly"], L["Tooltip_Show_Purge_Texture_On_Friendly"])

    local displayDispelGlowAlways = CreateCheckbox("displayDispelGlowAlways", L["Always_Show_Purge_Texture"], playerAuraFiltering, nil, BBF.RefreshAllAuraFrames)
    displayDispelGlowAlways:SetPoint("TOPLEFT", showPurgeTextureOnFriendly, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(displayDispelGlowAlways, L["Always_Show_Purge_Texture"], L["Tooltip_Always_Show_Purge_Texture"])

    local changePurgeTextureColor = CreateCheckbox("changePurgeTextureColor", L["Change_Purge_Texture_Color"], playerAuraFiltering, nil, BBF.RefreshAllAuraFrames)
    changePurgeTextureColor:SetPoint("TOPLEFT", displayDispelGlowAlways, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(changePurgeTextureColor, L["Change_Purge_Texture_Color"])
    AddColorButton(changePurgeTextureColor, "purgeTextureColorRGB", L["Change_Purge_Texture_Color"])

    local hdPurgeGlow = CreateCheckbox("hdPurgeGlow", L["HD_Purge_Glow"], playerAuraFiltering, nil, BBF.RefreshAllAuraFrames)
    hdPurgeGlow:SetPoint("TOPLEFT", changePurgeTextureColor, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hdPurgeGlow, L["HD_Purge_Glow"], L["Tooltip_HD_Purge_Glow"])

    local purgeOverDark = CreateCheckbox("purgeGlowOverDarkBorder", L["Purge_Glow_Over_Dark_Border"], playerAuraFiltering, nil, BBF.RefreshAllAuraFrames)
    purgeOverDark:SetPoint("TOPLEFT", hdPurgeGlow, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(purgeOverDark, L["Purge_Glow_Over_Dark_Border"], L["Tooltip_Purge_Glow_Over_Dark_Border"])

    local function UpdatePurgeTextureBoxes()
        local hidden = hidePurgeTexture:GetChecked()
        for _, box in ipairs({ showPurgeTextureOnFriendly, displayDispelGlowAlways, changePurgeTextureColor, hdPurgeGlow, purgeOverDark }) do
            if hidden then
                box:Disable()
                box:SetAlpha(0.5)
            else
                box:Enable()
                box:SetAlpha(1)
            end
        end
    end
    hidePurgeTexture:HookScript("OnClick", UpdatePurgeTextureBoxes)
    UpdatePurgeTextureBoxes()

    local resetAuraSettings = CreateFrame("Button", nil, contentFrame, "UIPanelButtonTemplate")
    resetAuraSettings:SetSize(160, 22)
    resetAuraSettings:SetPoint("TOPLEFT", purgeOverDark, "BOTTOMLEFT", 4, -12)
    resetAuraSettings:SetText(L["Reset_All_Aura_Settings"])
    SetButtonFont(resetAuraSettings)
    resetAuraSettings:SetScript("OnClick", function()
        BBF.ShowPopup("BBF_CONFIRM_RESET_AURA_SETTINGS")
    end)
    CreateTooltipTwo(resetAuraSettings, L["Reset_All_Aura_Settings"], L["Tooltip_Reset_All_Aura_Settings"])

    local betaHighlightIcon = playerAuraFiltering:CreateTexture(nil, "BACKGROUND")
    betaHighlightIcon:SetAtlas("CharacterCreate-NewLabel")
    betaHighlightIcon:SetSize(42, 34)
    betaHighlightIcon:SetPoint("RIGHT", playerAuraFiltering, "LEFT", 8, 0)
end

local function guiMisc()
    local guiMisc = CreateFrame("Frame")
    guiMisc.name = L["Module_Name_Misc"]
    guiMisc.parent = BetterBlizzFrames.name
    --InterfaceOptions_AddCategory(guiMisc)
    local guiMiscSubcategory = Settings.RegisterCanvasLayoutSubcategory(BBF.category, guiMisc, guiMisc.name)
    CreateTitle(guiMisc)

    local bgImg = guiMisc:CreateTexture(nil, "BACKGROUND")
    bgImg:SetColorTexture(0, 0, 0, 0.4)
    bgImg:SetPoint("CENTER", guiMisc, "CENTER", -8, 4)
    bgImg:SetSize(680, 610)

    local scrollFrame = CreateFrame("ScrollFrame", nil, guiMisc, "UIPanelScrollFrameTemplate")
    scrollFrame:SetSize(700, 612)
    scrollFrame:SetPoint("CENTER", guiMisc, "CENTER", -20, 3)

    local contentFrame = CreateFrame("Frame", nil, scrollFrame)
    contentFrame.name = guiMisc.name
    contentFrame:SetSize(680, 1175)
    scrollFrame:SetScrollChild(contentFrame)

    local function CreateSectionHeader(text, atlas, iconWidth, iconHeight, relativeTo, relativePoint, x, y)
        local header = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        header:SetPoint("TOPLEFT", relativeTo, relativePoint, x, y)
        header:SetText(text)
        header:SetFont(fontLarge, 16)
        header:SetTextColor(1, 1, 1)
        local icon = contentFrame:CreateTexture(nil, "ARTWORK")
        icon:SetAtlas(atlas)
        icon:SetSize(iconWidth, iconHeight)
        icon:SetPoint("RIGHT", header, "LEFT", -3, -1)
        return header
    end

    ----------------------
    -- More Features:
    ----------------------
    local moreFeaturesText = CreateSectionHeader(L["More_Features"], "Campaign-QuestLog-LoreBook", 24, 24, contentFrame, "TOPLEFT", 57, -7)

    local classColorFriendlist = CreateCheckbox("classColorFriendlist", L["Class_Color_Friendlist"], contentFrame)
    classColorFriendlist:SetPoint("TOPLEFT", moreFeaturesText, "BOTTOMLEFT", -24, pixelsOnFirstBox)
    CreateTooltipTwo(classColorFriendlist, L["Class_Color_Friendlist"], L["Tooltip_Class_Color_Friendlist_Desc"])
    classColorFriendlist:HookScript("OnClick", function(self)
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    local removeAddonListCategories = CreateCheckbox("removeAddonListCategories", L["Improved_AddonList"], contentFrame, nil, BBF.RemoveAddonCategories)
    removeAddonListCategories:SetPoint("TOPLEFT", classColorFriendlist, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(removeAddonListCategories, L["Improved_AddonList"], L["Tooltip_Improved_AddonList_Desc"])

    local stealthIndicatorPlayer = CreateCheckbox("stealthIndicatorPlayer", L["Tooltip_Stealth_Indicator"], contentFrame, nil, BBF.StealthIndicator)
    stealthIndicatorPlayer:SetPoint("TOPLEFT", removeAddonListCategories, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(stealthIndicatorPlayer, L["Tooltip_Stealth_Indicator_Desc"])

    local snowfallKeypress = CreateCheckbox("snowfallKeypress", L["Snowfall_Keypress"], contentFrame, nil, BBF.SnowfallKeypress)
    snowfallKeypress:SetPoint("TOPLEFT", stealthIndicatorPlayer, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(snowfallKeypress, L["Snowfall_Keypress"], L["Tooltip_Snowfall_Keypress_Desc"])

    local smoothBars = CreateCheckbox("smoothBars", L["Smooth_Bars"], contentFrame)
    smoothBars:SetPoint("TOPLEFT", snowfallKeypress, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(smoothBars, L["Smooth_Bars"], L["Tooltip_Smooth_Bars_Desc"], L["Tooltip_Smooth_Bars_SubText"])

    local function AskHideManaFeedback()
        local db = BetterBlizzFramesDB
        if not db.smoothBars or not db.smoothManabars or db.hideManaFeedback then return end
        BBF.ShowPopup("BBF_SMOOTH_MANA_FEEDBACK")
    end

    local smoothBarsOptions = CreateMultiSelectDropdown(L["Smooth_Bars_Options"], contentFrame, {
        { key = "smoothHealthbars", label = L["Smooth_Healthbars"], tooltip = L["Tooltip_Smooth_Healthbars_Desc"] },
        { key = "smoothManabars", label = L["Smooth_Manabars"], tooltip = L["Tooltip_Smooth_Manabars_Desc"] },
    }, 150, function(key, value)
        if value then
            BBF.SmoothBars()
            if key == "smoothManabars" then
                AskHideManaFeedback()
            end
        else
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)
    smoothBarsOptions:SetPoint("LEFT", smoothBars.Text, "RIGHT", 5, 0)
    smoothBarsOptions:SetScale(0.7)
    smoothBarsOptions:SetShown(BetterBlizzFramesDB.smoothBars)
    smoothBarsOptions.searchParentKey = "smoothBars"
    CreateTooltipTwo(smoothBarsOptions, L["Smooth_Bars_Options"], L["Tooltip_Smooth_Bars_Options_Desc"])

    smoothBars:HookScript("OnClick", function(self)
        if self:GetChecked() then
            smoothBarsOptions:Show()
            BBF.SmoothBars()
            AskHideManaFeedback()
        else
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local classicFramesHDTextures = CreateCheckbox("classicFramesHDTextures", L["Classic_Frames_HD_Textures"], contentFrame)
    classicFramesHDTextures:SetPoint("TOPLEFT", smoothBars, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(classicFramesHDTextures, L["Classic_Frames_HD_Textures"], L["Tooltip_Classic_Frames_HD_Textures_Desc"])
    classicFramesHDTextures:HookScript("OnClick", function()
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    local classicCombatGlow = CreateCheckbox("classicCombatGlow", L["Classic_Style_Combat_Glow"], contentFrame, nil, BBF.UpdateClassicCombatGlow)
    classicCombatGlow:SetPoint("TOPLEFT", classicFramesHDTextures, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(classicCombatGlow, L["Classic_Style_Combat_Glow"], L["Tooltip_Classic_Style_Combat_Glow_Desc"])

    local classicTargetCombatSwords = CreateCheckbox("classicTargetCombatSwords", L["Show_Combat_Swords_Target"], contentFrame, nil, BBF.ClassicTargetCombatSwords)
    classicTargetCombatSwords:SetPoint("TOPLEFT", classicCombatGlow, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(classicTargetCombatSwords, L["Show_Combat_Swords_Target"], L["Tooltip_Show_Combat_Swords_Target_Desc"])

    local easyDarnassian = CreateCheckbox("easyDarnassian", L["Easy_Darnassian"], contentFrame)
    easyDarnassian:SetPoint("TOPLEFT", classicTargetCombatSwords, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(easyDarnassian, L["Easy_Darnassian"], L["Tooltip_Easy_Darnassian_Desc"])
    easyDarnassian:HookScript("OnClick", function(self)
        if self:GetChecked() then
            BBF.EasyDarnassian()
        else
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local questXpBar = CreateCheckbox("questXpBar", L["Quest_XP_Bar"], contentFrame, nil, BBF.QuestXpBar)
    questXpBar:SetPoint("TOPLEFT", easyDarnassian, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(questXpBar, L["Quest_XP_Bar"], L["Tooltip_Quest_XP_Bar_Desc"] .. "\n\n|cff32f795" .. L["Right_Click_More_Settings"] .. "|r")
    do
        local f = CreateSettingsPopup("BBFQuestXpBarWindow", L["Quest_XP_Bar"], 260, 126)
        local resetText = L["Quest_XP_Follow_XP_Bar"]
        local texture = CreateTextureDropdown("questXpBarTexture", f, L["Select_Texture"], "questXpBarTexture", function() BBF.QuestXpBar() end,
            { anchorFrame = f, x = 0, y = 0, label = L["Texture"] }, nil, nil, { { label = resetText } })
        texture:ClearAllPoints()
        texture:SetPoint("RIGHT", f, "TOPRIGHT", -20, -46)
        local label = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        label:SetFont(fontSmall, 13)
        label:SetText(string.format(L["Label_Colon"], L["Texture"]))
        label:SetPoint("LEFT", f, "TOPLEFT", 25, -46)
        local color = CreateColorBox(f, "questXpBarColor", L["Color"], BBF.QuestXpBar)
        color:SetPoint("TOPLEFT", f, "TOPLEFT", 21, -64)
        local defaultButton = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
        defaultButton:SetSize(80, 22)
        defaultButton:SetPoint("BOTTOM", f, "BOTTOM", 0, 14)
        defaultButton:SetText(L["Default"])
        defaultButton:SetScript("OnClick", function()
            local db = BetterBlizzFramesDB
            db.questXpBarTexture = nil
            db.questXpBarColor = {unpack(BBF.defaultSettings.questXpBarColor)}
            texture:SetDefaultText(resetText)
            color.colorTexture:SetColorTexture(unpack(db.questXpBarColor))
            BBF.QuestXpBar()
        end)
        questXpBar:HookScript("OnMouseDown", function(self, button)
            if button == "RightButton" and self:IsEnabled() then
                ShowSettingsPopup(f, self)
            end
        end)
    end

    local calmerCombatGlow = CreateCheckbox("calmerCombatGlow", L["Calmer_Combat_Glow"], contentFrame, nil, BBF.UpdateCalmerCombatGlow)
    calmerCombatGlow:SetPoint("TOPLEFT", questXpBar, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(calmerCombatGlow, L["Calmer_Combat_Glow"], L["Tooltip_Calmer_Combat_Glow_Desc"] .. "\n\n|cff32f795" .. L["Right_Click_More_Settings"] .. "|r")
    do
        local f = CreateSettingsPopup("BBFCalmerCombatGlowWindow", L["Calmer_Combat_Glow"], 200, 100)
        local alphaSlider = CreateSlider(f, L["Name_Bg_Alpha"], 0, 1, 0.05, "calmerCombatGlowAlpha", "Offset", 150)
        alphaSlider:SetPoint("TOP", f, "TOP", 0, -52)
        calmerCombatGlow:HookScript("OnMouseDown", function(self, button)
            if button == "RightButton" and self:IsEnabled() then
                if f:IsShown() then
                    f:Hide()
                    return
                end
                f:ClearAllPoints()
                f:SetPoint("LEFT", self.Text, "RIGHT", 10, 0)
                f:Show()
            end
        end)
        calmerCombatGlow.searchPopup = true
    end

    local colorTooltips = CreateCheckbox("colorTooltips", L["Color_Tooltips"], contentFrame, nil, BBF.ColorTooltips)
    colorTooltips:SetPoint("TOPLEFT", calmerCombatGlow, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(colorTooltips, L["Color_Tooltips"], L["Tooltip_Color_Tooltips_Desc"])

    local colorTooltipsOptions = CreateMultiSelectDropdown(L["Color_Tooltips_Options"], contentFrame, {
        { key = "colorTooltipsClass", label = L["Color_Tooltips_Class"] },
        { key = "colorTooltipsNpc", label = L["Color_Tooltips_Npc"] },
        { key = "colorTooltipsLevel", label = L["Color_Tooltips_Level"] },
        { key = "colorTooltipsFaction", label = L["Color_Tooltips_Faction"] },
        { key = "colorTooltipsGuild", label = L["Color_Tooltips_Guild"], colorKey = "colorTooltipsGuildColor" },
        { key = "colorTooltipsHideFaction", label = L["Color_Tooltips_Hide_Faction"] },
        { key = "colorTooltipsFactionIcon", label = L["Color_Tooltips_Faction_Icon"], tooltip = L["Tooltip_Color_Tooltips_Faction_Icon"] },
        { key = "colorTooltipsHideHealthbar", label = L["Color_Tooltips_Hide_Healthbar"], tooltip = L["Tooltip_Color_Tooltips_Hide_Healthbar"] },
        { key = "colorTooltipsClassHealthbar", label = L["Color_Tooltips_Class_Healthbar"], tooltip = L["Tooltip_Color_Tooltips_Class_Healthbar"] },
        { key = "colorTooltipsHideClass", label = L["Color_Tooltips_Hide_Class"] },
        { key = "colorTooltipsClassInLevel", label = L["Color_Tooltips_Class_In_Level"], tooltip = L["Tooltip_Color_Tooltips_Class_In_Level"] },
        { key = "colorTooltipsShowToT", label = L["Color_Tooltips_Show_ToT"], tooltip = L["Tooltip_Color_Tooltips_Show_ToT"] },
        { key = "colorTooltipsHidePlayerTag", label = L["Color_Tooltips_Hide_Player_Tag"], tooltip = L["Tooltip_Color_Tooltips_Hide_Player_Tag"] },
    }, 150, BBF.ColorTooltips)
    colorTooltipsOptions.searchParentKey = "colorTooltips"
    colorTooltipsOptions.searchExtraTerms = { L["Color_Tooltips"] }
    colorTooltipsOptions:SetPoint("LEFT", colorTooltips.text, "RIGHT", 5, 0)
    colorTooltipsOptions:SetScale(0.7)
    CreateTooltipTwo(colorTooltipsOptions, L["Color_Tooltips_Options"], L["Tooltip_Color_Tooltips_Desc"])

    local function UpdateColorTooltipsOptionsState()
        local enabled = colorTooltips:GetChecked() and true or false
        colorTooltipsOptions:SetEnabled(enabled)
        colorTooltipsOptions:SetAlpha(enabled and 1 or 0.5)
    end
    colorTooltips:HookScript("OnClick", UpdateColorTooltipsOptionsState)
    UpdateColorTooltipsOptionsState()

    ----------------------
    -- GUI:
    ----------------------
    local guiText = CreateSectionHeader(L["GUI"], "gmchat-icon-blizz", 20, 20, colorTooltips, "BOTTOMLEFT", 24, -16)

    local forceEnglishGUI = CreateCheckbox("forceEnglishGUI", L["Force_English_GUI"], contentFrame)
    forceEnglishGUI:SetPoint("TOPLEFT", guiText, "BOTTOMLEFT", -24, pixelsOnFirstBox)
    CreateTooltipTwo(forceEnglishGUI, L["Force_English_GUI"], L["Tooltip_Force_English_GUI_Desc"])
    forceEnglishGUI.searchExtraTerms = { "Force English GUI" }
    forceEnglishGUI:HookScript("OnClick", function()
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    local guiFontEnabled = CreateCheckbox("guiFontEnabled", L["Adjust_GUI_Font"], contentFrame, nil, BBF.ApplyGuiFont)
    guiFontEnabled:SetPoint("TOPLEFT", forceEnglishGUI, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(guiFontEnabled, L["Adjust_GUI_Font"], L["Tooltip_Adjust_GUI_Font_Desc"])

    local guiFontDropdown = CreateFontDropdown(
        "guiFont",
        contentFrame,
        L["Dont_Change_Font"],
        "guiFont",
        function()
            BBF.ApplyGuiFont()
        end,
        { anchorFrame = guiFontEnabled, x = 55, y = 8, label = L["Font"] },
        165,
        nil,
        nil,
        L["Dont_Change_Font"]
    )
    guiFontDropdown:SetScale(0.7)
    guiFontDropdown.LabelText:ClearAllPoints()
    guiFontDropdown.LabelText:SetPoint("LEFT", guiFontDropdown, "LEFT", -50, 0)
    guiFontDropdown.LabelText:SetFont(fontSmall, 11)

    local guiFontSizeOptions = {}
    for i = 6, 16 do
        table.insert(guiFontSizeOptions, tostring(i))
    end

    local guiFontSizeDropdown = CreateSimpleDropdown("guiFontSizeDropdown", contentFrame, L["Size"], "guiFontSize", guiFontSizeOptions, function()
        BBF.ApplyGuiFont()
    end, { anchorFrame = guiFontDropdown, x = 0, y = 9 }, 165)
    guiFontSizeDropdown:SetScale(0.7)
    guiFontSizeDropdown.LabelText:ClearAllPoints()
    guiFontSizeDropdown.LabelText:SetPoint("LEFT", guiFontSizeDropdown, "LEFT", -50, 0)
    guiFontSizeDropdown.LabelText:SetFont(fontSmall, 11)

    guiFontEnabled:HookScript("OnClick", function(self)
        guiFontDropdown:SetEnabled(self:GetChecked())
        guiFontSizeDropdown:SetEnabled(self:GetChecked())
    end)
    guiFontDropdown:SetEnabled(guiFontEnabled:GetChecked())
    guiFontSizeDropdown:SetEnabled(guiFontEnabled:GetChecked())

    ----------------------
    -- ActionBars:
    ----------------------
    local actionBarsText = CreateSectionHeader(L["ActionBars"], "common-dropdown-a-button-settings-hover-shadowless", 22, 22, guiFontSizeDropdown, "BOTTOMLEFT", -31, -16)

    local actionBarRangeColor = CreateCheckbox("actionBarRangeColor", L["Range_Color"], contentFrame, nil, BBF.ActionBarRangeColor)
    actionBarRangeColor:SetPoint("TOPLEFT", actionBarsText, "BOTTOMLEFT", -24, pixelsOnFirstBox)
    CreateTooltipTwo(actionBarRangeColor, L["Range_Color"], L["Tooltip_Range_Color_Desc"] .. "\n\n|cff32f795" .. L["Right_Click_More_Settings"] .. "|r")
    actionBarRangeColor:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            BBF.OpenActionBarRangeWindow(self)
        end
    end)
    actionBarRangeColor.searchPopup = true

    local actionBarCDTextColor = CreateCheckbox("actionBarCDTextColor", L["ActionBar_CD_Text_Color"], contentFrame, nil, BBF.ActionBarCooldownTextColor)
    actionBarCDTextColor:SetPoint("TOPLEFT", actionBarRangeColor, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(actionBarCDTextColor, L["ActionBar_CD_Text_Color"], L["Tooltip_ActionBar_CD_Text_Color_Desc"] .. "\n\n|cff32f795" .. L["Right_Click_More_Settings"] .. "|r")
    actionBarCDTextColor:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            BBF.OpenActionBarCDTextWindow(self)
        end
    end)
    actionBarCDTextColor.searchPopup = true

    local actionBarStackTextColor = CreateCheckbox("actionBarStackTextColor", L["ActionBar_Stack_Text_Color"], contentFrame, nil, BBF.ActionBarStackTextColor)
    actionBarStackTextColor:SetPoint("TOPLEFT", actionBarCDTextColor, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(actionBarStackTextColor, L["ActionBar_Stack_Text_Color"], L["Tooltip_ActionBar_Stack_Text_Color_Desc"])
    actionBarStackTextColor:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            OpenColorOptions(BetterBlizzFramesDB.actionBarStackTextColorRGB, BBF.ActionBarStackTextColor)
        end
    end)

    local cdFinishEffect = CreateCheckbox("cdFinishEffect", L["CD_Finish_Effect"], contentFrame, nil, BBF.CDFinishEffect)
    cdFinishEffect:SetPoint("TOPLEFT", actionBarStackTextColor, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(cdFinishEffect, L["CD_Finish_Effect"], L["Tooltip_CD_Finish_Effect_Desc"] .. "\n\n|cff32f795" .. L["Right_Click_More_Settings"] .. "|r")
    cdFinishEffect:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            BBF.OpenCDFinishEffectWindow(self)
        end
    end)
    cdFinishEffect.searchPopup = true

    local zoomActionBarIcons = CreateCheckbox("zoomActionBarIcons", L["Zoom_ActionBar_Icons"], contentFrame)
    zoomActionBarIcons:SetPoint("TOPLEFT", cdFinishEffect, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(zoomActionBarIcons, L["Zoom_ActionBar_Icons"], L["Tooltip_Zoom_ActionBar_Icons_Desc"])
    zoomActionBarIcons:HookScript("OnClick", function()
        BBF.ZoomDefaultActionbarIcons(zoomActionBarIcons:GetChecked())
    end)

    local hideActionBarHotKey = CreateCheckbox("hideActionBarHotKey", L["Hide_ActionBar_Keybinds"], contentFrame, nil, BBF.HideFrames)
    hideActionBarHotKey:SetPoint("TOPLEFT", zoomActionBarIcons, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hideActionBarHotKey, L["Tooltip_Hide_Keybinds"])

    local hideActionBarMacroName = CreateCheckbox("hideActionBarMacroName", L["Hide_ActionBar_Macro"], contentFrame, nil, BBF.HideFrames)
    hideActionBarMacroName:SetPoint("TOPLEFT", hideActionBarHotKey, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hideActionBarMacroName, L["Tooltip_Hide_Macro"])

    local hideActionBarQualityIcon = CreateCheckbox("hideActionBarQualityIcon", L["Hide_ActionBar_Quality"], contentFrame, nil, BBF.HideFrames)
    hideActionBarQualityIcon:SetPoint("TOPLEFT", hideActionBarMacroName, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hideActionBarQualityIcon, L["Tooltip_Hide_Quality"])

    local hideActionBarBigProcGlow = CreateCheckbox("hideActionBarBigProcGlow", L["Hide_ActionBar_Big_Proc_Glow"], contentFrame, nil, BBF.ActionBarMods)
    hideActionBarBigProcGlow:SetPoint("TOPLEFT", hideActionBarQualityIcon, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hideActionBarBigProcGlow, L["Hide_Actionbar_Big_Proc_Glow"], L["Tooltip_Hide_ActionBar_Big_Proc_Glow_Desc"])

    local hideActionBarCastAnimation = CreateCheckbox("hideActionBarCastAnimation", L["Hide_ActionBar_Cast_Animation"], contentFrame, nil, BBF.ActionBarMods)
    hideActionBarCastAnimation:SetPoint("TOPLEFT", hideActionBarBigProcGlow, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hideActionBarCastAnimation, L["Hide_ActionBar_Cast_Animation"], L["Tooltip_Hide_ActionBar_Cast_Animation_Desc"])

    local hideActionBarActiveOverlay = CreateCheckbox("hideActionBarActiveOverlay", L["Hide_ActionBar_Active_Overlay"], contentFrame, nil, BBF.HideFrames)
    hideActionBarActiveOverlay:SetPoint("TOPLEFT", hideActionBarCastAnimation, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hideActionBarActiveOverlay, L["Hide_ActionBar_Active_Overlay"], L["Tooltip_Hide_ActionBar_Active_Overlay"])

    local hideActionBarEquippedOverlay = CreateCheckbox("hideActionBarEquippedOverlay", L["Hide_ActionBar_Equipped_Overlay"], contentFrame, nil, BBF.HideFrames)
    hideActionBarEquippedOverlay:SetPoint("TOPLEFT", hideActionBarActiveOverlay, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hideActionBarEquippedOverlay, L["Hide_ActionBar_Equipped_Overlay"], L["Tooltip_Hide_ActionBar_Equipped_Overlay_Desc"])

    local hideActionBar1 = CreateCheckbox("hideActionBar1", L["Hide_ActionBar1"], contentFrame, nil, BBF.HideFrames)
    hideActionBar1:SetPoint("TOPLEFT", hideActionBarEquippedOverlay, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hideActionBar1, L["Hide_ActionBar1"], L["Tooltip_Hide_ActionBar1"])
    hideActionBar1:HookScript("OnClick", function(self)
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local changeActionBarArtScale = CreateCheckbox("changeActionBarArtScale", L["Change_ActionBar_Art_Size"], contentFrame)
    changeActionBarArtScale:SetPoint("TOPLEFT", hideActionBar1, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(changeActionBarArtScale, L["Change_ActionBar_Art_Size"], L["Tooltip_Change_ActionBar_Art_Size_Desc"])

    local actionBarArtScaleSlider = CreateSlider(changeActionBarArtScale, L["ActionBar_Art_Size"], 0.5, 2, 0.01, "actionBarArtScale", nil, 90)
    actionBarArtScaleSlider:SetPoint("LEFT", changeActionBarArtScale.text, "RIGHT", 3, -3)
    CreateTooltipTwo(actionBarArtScaleSlider, L["Change_ActionBar_Art_Size"], L["Tooltip_Change_ActionBar_Art_Size_Desc"])
    actionBarArtScaleSlider:SetScale(0.9)

    changeActionBarArtScale:HookScript("OnClick", function(self)
        BBF.ActionBarArtScale()
        if not self:GetChecked() then
            DisableElement(actionBarArtScaleSlider)
        else
            EnableElement(actionBarArtScaleSlider)
        end
    end)

    local hidePetActionBar = CreateCheckbox("hidePetActionBar", L["Hide_PetActionBar"], contentFrame, nil, BBF.HideFrames)
    hidePetActionBar:SetPoint("TOPLEFT", changeActionBarArtScale, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hidePetActionBar, L["Hide_PetActionBar"], L["Tooltip_Hide_PetActionBar"])
    hidePetActionBar:HookScript("OnClick", function(self)
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local actionBarCDNumberSizeChange = CreateCheckbox("actionBarCDNumberSizeChange", L["Change_ActionBar_CD_Size"], contentFrame)
    actionBarCDNumberSizeChange:SetPoint("TOPLEFT", hidePetActionBar, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(actionBarCDNumberSizeChange, L["Change_ActionBar_CD_Size"], L["Tooltip_Change_ActionBar_CD_Size_Desc"])

    local actionBarCDNumberScaleSlider = CreateSlider(actionBarCDNumberSizeChange, L["ActionBar_CD_Size"], 0.5, 2, 0.01, "actionBarCDNumberScale", nil, 90)
    actionBarCDNumberScaleSlider:SetPoint("LEFT", actionBarCDNumberSizeChange.text, "RIGHT", 3, -3)
    CreateTooltipTwo(actionBarCDNumberScaleSlider, L["Change_ActionBar_CD_Size"], L["Tooltip_Change_ActionBar_CD_Size_Desc"])
    actionBarCDNumberScaleSlider:SetScale(0.9)

    actionBarCDNumberSizeChange:HookScript("OnClick", function(self)
        BBF.ActionBarCDNumberSize()
        if not self:GetChecked() then
            DisableElement(actionBarCDNumberScaleSlider)
        else
            EnableElement(actionBarCDNumberScaleSlider)
        end
    end)

    local hideStanceBar = CreateCheckbox("hideStanceBar", L["Hide_StanceBar"], contentFrame, nil, BBF.HideFrames)
    hideStanceBar:SetPoint("TOPLEFT", actionBarCDNumberSizeChange, "BOTTOMLEFT", 0, pixelsBetweenBoxes)

    local fixActionBarCDs = CreateCheckbox("fixActionBarCDs", L["Fix_ActionBar_Cooldowns_CC"], contentFrame, nil, BBF.ShowCooldownDuringCC)
    fixActionBarCDs:SetPoint("TOPLEFT", hideStanceBar, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(fixActionBarCDs, L["Fix_ActionBar_Cooldowns_CC"], L["Tooltip_Fix_ActionBar_CDs_Desc"])

    fixActionBarCDs:HookScript("OnClick", function(self)
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local actionBarSlotArt = CreateCheckbox("actionBarSlotArt", L["Add_Slot_Art"], contentFrame, nil, BBF.ActionBarSlotArt)
    actionBarSlotArt:SetPoint("TOPLEFT", fixActionBarCDs, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(actionBarSlotArt, L["Add_Slot_Art"], L["Tooltip_Add_Slot_Art_Desc"])

    local shortenKeybinds = CreateCheckbox("shortenKeybinds", L["Shorten_Keybinds"], contentFrame, nil, BBF.ShortenKeybinds)
    shortenKeybinds:SetPoint("TOPLEFT", actionBarSlotArt, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(shortenKeybinds, L["Shorten_Keybinds"], L["Tooltip_Shorten_Keybinds_Desc"])

    ----------------------
    -- Combo Points / Resource:
    ----------------------
    local comboPointsText = CreateSectionHeader(L["Combo_Points_Resource"], "ClassOverlay-ComboPoint", 20, 20, shortenKeybinds, "BOTTOMLEFT", 24, -16)

    local druidAlwaysShowCombos = CreateCheckbox("druidAlwaysShowCombos", L["Druid_Always_Combos"], contentFrame)
    druidAlwaysShowCombos:SetPoint("TOPLEFT", comboPointsText, "BOTTOMLEFT", -24, pixelsOnFirstBox)
    CreateTooltipTwo(druidAlwaysShowCombos, L["Druid_Always_Combos"], L["Tooltip_Druid_Always_Combos_Desc"])
    druidAlwaysShowCombos:HookScript("OnClick", function()
        BBF.UpdateComboPointBars()
    end)

    local createAltManaBarDruid = CreateCheckbox("createAltManaBarDruid", L["Druid_Manabar_CatBear_Forever"], contentFrame)
    createAltManaBarDruid:SetPoint("TOPLEFT", druidAlwaysShowCombos, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(createAltManaBarDruid, L["Druid_Manabar_CatBear_Forever"], L["Tooltip_Druid_Manabar_Desc_Forever"])
    createAltManaBarDruid:HookScript("OnClick", function(self)
        BBF.CreateAltManaBar()
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local createAltManaBarDruidManaOnly = CreateCheckbox("createAltManaBarDruidManaOnly", L["Druid_Mana_Only"], contentFrame)
    createAltManaBarDruidManaOnly:SetPoint("TOPLEFT", createAltManaBarDruid, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(createAltManaBarDruidManaOnly, L["Druid_Mana_Only"], L["Tooltip_Druid_Mana_Only_Desc"])
    createAltManaBarDruidManaOnly:HookScript("OnClick", function(self)
        if not self:GetChecked() or PlayerFrame.AltManaBarBBF then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        else
            BBF.CreateAltManaBar()
        end
    end)

    local createAltEnergyBarDruid = CreateCheckbox("createAltEnergyBarDruid", L["Druid_Energybar_Caster"], contentFrame)
    createAltEnergyBarDruid:SetPoint("TOPLEFT", createAltManaBarDruidManaOnly, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(createAltEnergyBarDruid, L["Druid_Energybar_Caster"], L["Tooltip_Druid_Energybar_Caster_Desc"])
    createAltEnergyBarDruid:HookScript("OnClick", function(self)
        if self:GetChecked() then
            BBF.CreateAltManaBar()
        end
        BBF.UpdateAltManaBar()
    end)
    createAltEnergyBarDruid:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            BetterBlizzFramesDB.createAltEnergyBarDruidAlways = not BetterBlizzFramesDB.createAltEnergyBarDruidAlways or nil
            BBF.UpdateAltManaBar()
            if GameTooltip:IsShown() and GameTooltip:GetOwner() == self then
                self:GetScript("OnEnter")(self)
            end
        end
    end)

    local foreverComboPoints = CreateCheckbox("foreverComboPoints", L["Forever_Combo_Points"], contentFrame)
    foreverComboPoints:SetPoint("TOPLEFT", createAltEnergyBarDruid, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(foreverComboPoints, L["Forever_Combo_Points"], L["Tooltip_Forever_Combo_Points_Desc"])
    foreverComboPoints:HookScript("OnClick", function(self)
        BBF.EnforceForeverComboPoints()
        if self:GetChecked() then
            for _, data in ipairs(checkBoxList) do
                if data.checkbox.dbKey == "enableLegacyComboPoints" then
                    data.checkbox:SetChecked(false)
                    CheckAndToggleCheckboxes(data.checkbox)
                end
            end
        end
        if not InCombatLockdown() then
            BBF.FixLegacyComboPointsLocation()
        end
        if BBF.UpdateLegacyComboResourceLock then
            BBF.UpdateLegacyComboResourceLock()
        end
        BBF.CreateComboPointBars()
        BBF.UpdateComboPointBars()
        BBF.UpdateLegacyComboVisibility()
        if BBP and BBP.ForeverComboPoints then
            BBP.ForeverComboPoints()
        end
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    local instantComboPoints = CreateCheckbox("instantComboPoints", L["Instant_Combo_Points"], contentFrame, nil, BBF.InstantComboPoints)
    instantComboPoints:SetPoint("TOPLEFT", foreverComboPoints, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(instantComboPoints, L["Instant_Combo_Points"],
    L["Tooltip_Instant_Combo_Points_Desc"])
    instantComboPoints:HookScript("OnClick", function(self)
        BBF.UpdateComboPointBars()
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
            if BetterBlizzPlatesDB then
                BetterBlizzPlatesDB.instantComboPoints = false
            end
        end
    end)

    local enableLegacyComboPoints = CreateCheckbox("enableLegacyComboPoints", L["Legacy_Combo_Points"], contentFrame)
    enableLegacyComboPoints:SetPoint("TOPLEFT", instantComboPoints, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(enableLegacyComboPoints, L["Legacy_Combo_Points"], L["Tooltip_Legacy_Combo_Points_Desc"])

    enableLegacyComboPoints.lockHintGlow = enableLegacyComboPoints:CreateTexture(nil, "OVERLAY")
    enableLegacyComboPoints.lockHintGlow:SetAtlas("AlliedRace-UnlockingFrame-GenderSelectionGlow")
    enableLegacyComboPoints.lockHintGlow:SetDesaturated(true)
    enableLegacyComboPoints.lockHintGlow:SetVertexColor(0.3, 0.65, 1)
    enableLegacyComboPoints.lockHintGlow:SetPoint("TOPLEFT", enableLegacyComboPoints, "TOPLEFT", -4, 4)
    enableLegacyComboPoints.lockHintGlow:SetPoint("BOTTOMRIGHT", enableLegacyComboPoints, "BOTTOMRIGHT", 4, -4)
    enableLegacyComboPoints.lockHintGlow:Hide()

    enableLegacyComboPoints:HookScript("OnClick", function(self)
        if self:GetChecked() and BetterBlizzFramesDB.foreverComboPoints then
            foreverComboPoints:Click()
            return
        end
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        if not self:GetChecked() then
            BetterBlizzFramesDB.legacyCombosTurnedOff = true
        else
            BetterBlizzFramesDB.legacyCombosTurnedOff = nil
        end
        if not InCombatLockdown() then
            BBF.FixLegacyComboPointsLocation()
        end
        CheckAndToggleCheckboxes(self)
        if BBF.UpdateLegacyComboResourceLock then
            BBF.UpdateLegacyComboResourceLock()
        end
    end)

    function BBF.OpenLegacyComboSliderWindow(launch)
        if not BBF.ComboSliderWindow then
            local f = CreateFrame("Frame", "BBFComboSliderWindow", guiMisc, "DefaultPanelFlatTemplate")
            f:SetFrameStrata("FULLSCREEN_DIALOG")
            BBF.TrackPopup(f)
            f:SetFrameLevel(550)
            f:SetSize(210, 270)
            f:SetPoint("RIGHT", enableLegacyComboPoints, "LEFT", -10, 0)
            f:SetIgnoreParentAlpha(true)
            f:SetTitle(L["Legacy_Combo_Points"])
            f:EnableMouse(true)
            f:SetMovable(true)
            f:SetClampedToScreen(true)
            f:RegisterForDrag("LeftButton")
            f:SetScript("OnDragStart", function(self) self:StartMoving() end)
            f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)

            f.closeButton = CreateFrame("Button", nil, f, "UIPanelCloseButton")
            f.closeButton:SetFrameLevel((f.TitleContainer or f):GetFrameLevel() + 10)
            f.closeButton:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, 0)
            f.closeButton:SetScript("OnClick", function()
                f:Hide()
            end)

            f.bg = f:CreateTexture(nil, "BACKGROUND")
            f.bg:SetPoint("TOPLEFT", f, "TOPLEFT", 7, -3)
            f.bg:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -3, 3)
            f.bg:SetColorTexture(0.08, 0.08, 0.08, 1)

            BBF.ComboSliderWindow = f

            local legacyBlueComboPoints = CreateCheckbox("legacyBlueComboPoints", L["Blue_Combos"], f)
            legacyBlueComboPoints:SetPoint("TOPLEFT", f, "TOPLEFT", 14, -28)
            legacyBlueComboPoints:HookScript("OnClick", function()
                BBF.ShowPopup("BBF_CONFIRM_RELOAD")
            end)
            CreateTooltipTwo(legacyBlueComboPoints, L["Blue_Legacy_Combo_Points"], L["Tooltip_Blue_Legacy_Combo_Points_Desc"])

            local alwaysShowLegacyComboPoints = CreateCheckbox("alwaysShowLegacyComboPoints", L["Show_Always"], f)
            alwaysShowLegacyComboPoints:SetPoint("TOPLEFT", legacyBlueComboPoints, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
            CreateTooltipTwo(alwaysShowLegacyComboPoints, L["Show_Always"], L["Tooltip_Show_Always_Legacy_Desc"])

            local legacyComboActiveOnly = CreateCheckbox("legacyComboActiveOnly", L["Only_Show_Active_Combos"], f)
            legacyComboActiveOnly:SetPoint("TOPLEFT", alwaysShowLegacyComboPoints, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
            CreateTooltipTwo(legacyComboActiveOnly, L["Only_Show_Active_Combo_Points"], L["Tooltip_Only_Show_Active_Combo_Points_Desc"])

            alwaysShowLegacyComboPoints:HookScript("OnClick", function(self)
                if self:GetChecked() then
                    BetterBlizzFramesDB.legacyComboActiveOnly = false
                    legacyComboActiveOnly:SetChecked(false)
                end
                BBF.AlwaysShowLegacyComboPoints()
                BBF.LegacyComboActiveOnly()
            end)
            legacyComboActiveOnly:HookScript("OnClick", function(self)
                if self:GetChecked() then
                    BetterBlizzFramesDB.alwaysShowLegacyComboPoints = false
                    alwaysShowLegacyComboPoints:SetChecked(false)
                end
                BBF.LegacyComboActiveOnly()
            end)

            local enableLegacyComboPointsMulticlass = CreateCheckbox("enableLegacyComboPointsMulticlass", L["More_Classes"], f)
            enableLegacyComboPointsMulticlass:SetPoint("TOPLEFT", legacyComboActiveOnly, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
            CreateTooltipTwo(enableLegacyComboPointsMulticlass, L["Tooltip_Legacy_Combo_Points_More_Classes_Desc"], L["Tooltip_Legacy_Combo_Multiclass_Desc"])
            enableLegacyComboPointsMulticlass:HookScript("OnClick", function()
                BBF.ShowPopup("BBF_CONFIRM_RELOAD")
                BBF.GenericLegacyComboSupport()
            end)

            local legacyMulticlassComboClassColor = CreateCheckbox("legacyMulticlassComboClassColor", L["Class_Color_Combo"], enableLegacyComboPointsMulticlass)
            legacyMulticlassComboClassColor:SetPoint("LEFT", enableLegacyComboPointsMulticlass.text, "RIGHT", 0, 0)
            legacyMulticlassComboClassColor:HookScript("OnClick", function()
                BBF.ClassColorLegacyCombos()
            end)
            CreateTooltipTwo(legacyMulticlassComboClassColor, L["Class_Color_Legacy_Combos"], L["Tooltip_Class_Color_Legacy_Combos_Desc"])

            local separator = f:CreateTexture(nil, "ARTWORK")
            separator:SetColorTexture(1, 1, 1, 0.15)
            separator:SetHeight(1)
            separator:SetPoint("TOPLEFT", enableLegacyComboPointsMulticlass, "BOTTOMLEFT", 0, -6)
            separator:SetPoint("RIGHT", f, "RIGHT", -14, 0)

            local sizeSlider = CreateSlider(f, L["Size"], 0.6, 1.3, 0.01, "legacyComboScale", nil, 140)
            sizeSlider:SetPoint("TOP", separator, "BOTTOM", 0, -20)
            CreateTooltipTwo(sizeSlider, L["Tooltip_Legacy_Combo_Points_Size"])

            local xOffsetSlider = CreateSlider(f, L["X_Offset"], -40, 40, 0.5, "legacyComboXPos", true, 140)
            xOffsetSlider:SetPoint("TOP", sizeSlider, "TOP", 0, -30)
            CreateTooltipTwo(xOffsetSlider, L["Tooltip_Legacy_Combo_Points_X_Offset"])

            local yOffsetSlider = CreateSlider(f, L["Y_Offset"], -40, 40, 0.5, "legacyComboYPos", true, 140)
            yOffsetSlider:SetPoint("TOP", xOffsetSlider, "TOP", 0, -30)
            CreateTooltipTwo(yOffsetSlider, L["Tooltip_Legacy_Combo_Points_Y_Offset"])

            local defaultButton = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
            defaultButton:SetSize(80, 22)
            defaultButton:SetText(L["Default"])
            defaultButton:SetPoint("BOTTOM", f, "BOTTOM", 0, 10)

            defaultButton:SetScript("OnClick", function()
                BetterBlizzFramesDB.legacyComboXPos = 0
                BetterBlizzFramesDB.legacyComboYPos = 0
                BetterBlizzFramesDB.legacyComboScale = 1
                BBF.UpdateLegacyComboPosition()
                sizeSlider:SetValue(1)
                xOffsetSlider:SetValue(0)
                yOffsetSlider:SetValue(0)
            end)

            KeepPopupInSettings(f, guiMisc)
            f:Hide()
        end

        if launch then
            BBF.ComboSliderWindow:Hide()
            return
        end

        if BBF.ComboSliderWindow:IsShown() then
            BBF.ComboSliderWindow:Hide()
        else
            BBF.ComboSliderWindow:Show()
        end
    end
    BBF.OpenLegacyComboSliderWindow(true)

    enableLegacyComboPoints:SetScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            BBF.OpenLegacyComboSliderWindow()
        end
    end)
    enableLegacyComboPoints.searchPopup = true

    local prdResourceAdjust = CreateCheckbox("prdResourceAdjust", L["Prd_Resource_Adjust"], contentFrame, nil, BBF.PrdResourceCaller)
    prdResourceAdjust:SetPoint("TOPLEFT", enableLegacyComboPoints, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(prdResourceAdjust, L["Prd_Resource_Adjust"], L["Tooltip_Prd_Resource_Adjust_Desc"])
    prdResourceAdjust:HookScript("OnClick", function()
        BBF.UpdateComboPointBars()
        if BBP and BBP.MaelstromWeaponCombos then
            BBP.MaelstromWeaponCombos()
            BBP.TipOfSpearCombos()
            BBP.ForeverComboPoints()
        end
    end)

    local prdResourceOptionsFrame
    local function RefreshPrdResourceOptions()
        if not prdResourceOptionsFrame then return end
        local enabled = prdResourceAdjust:GetChecked()
        for _, element in ipairs(prdResourceOptionsFrame.elements) do
            if enabled then
                EnableElement(element)
            else
                DisableElement(element)
            end
        end

        local noTargetOnPrd = prdResourceOptionsFrame.noTargetOnPrd
        if noTargetOnPrd then
            if enabled and prdResourceOptionsFrame.onTarget:GetChecked() then
                EnableElement(noTargetOnPrd)
            else
                DisableElement(noTargetOnPrd)
            end
        end
    end

    local function OpenPrdResourceOptionsWindow()
        if not prdResourceOptionsFrame then
            prdResourceOptionsFrame = CreateFrame("Frame", "BBFPrdResourceOptionsFrame", guiMisc, "DefaultPanelFlatTemplate")
            KeepPopupInSettings(prdResourceOptionsFrame, guiMisc)
            prdResourceOptionsFrame:SetSize(280, 246)
            prdResourceOptionsFrame:SetPoint("CENTER")
            prdResourceOptionsFrame:SetFrameLevel(550)
            prdResourceOptionsFrame:SetIgnoreParentAlpha(true)
            prdResourceOptionsFrame:SetTitle(L["Prd_Resource_Adjust"])
            prdResourceOptionsFrame:EnableMouse(true)
            prdResourceOptionsFrame:SetMovable(true)
            prdResourceOptionsFrame:SetClampedToScreen(true)
            prdResourceOptionsFrame:RegisterForDrag("LeftButton")
            prdResourceOptionsFrame:SetScript("OnDragStart", function(self) self:StartMoving() end)
            prdResourceOptionsFrame:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)

            prdResourceOptionsFrame.closeButton = CreateFrame("Button", nil, prdResourceOptionsFrame, "UIPanelCloseButton")
            prdResourceOptionsFrame.closeButton:SetFrameLevel((prdResourceOptionsFrame.TitleContainer or prdResourceOptionsFrame):GetFrameLevel() + 10)
            prdResourceOptionsFrame.closeButton:SetPoint("TOPRIGHT", prdResourceOptionsFrame, "TOPRIGHT", 0, 0)
            prdResourceOptionsFrame.closeButton:SetScript("OnClick", function()
                prdResourceOptionsFrame:Hide()
                guiMisc:SetAlpha(1)
            end)

            prdResourceOptionsFrame.bg = prdResourceOptionsFrame:CreateTexture(nil, "BACKGROUND")
            prdResourceOptionsFrame.bg:SetPoint("TOPLEFT", prdResourceOptionsFrame, "TOPLEFT", 7, -3)
            prdResourceOptionsFrame.bg:SetPoint("BOTTOMRIGHT", prdResourceOptionsFrame, "BOTTOMRIGHT", -3, 3)
            prdResourceOptionsFrame.bg:SetColorTexture(0.08, 0.08, 0.08, 1)

            local prdResourceOnTarget = CreateCheckbox("prdResourceOnTarget", L["Prd_Resource_On_Target"], prdResourceOptionsFrame, nil, BBF.PrdResourceCaller)
            prdResourceOnTarget:SetPoint("TOPLEFT", prdResourceOptionsFrame, "TOPLEFT", 11, -30)
            CreateTooltipTwo(prdResourceOnTarget, L["Prd_Resource_On_Target"], L["Tooltip_Prd_Resource_On_Target_Desc"], L["Tooltip_Prd_Resource_On_Target_SubText"])
            prdResourceOnTarget:HookScript("OnClick", function()
                RefreshPrdResourceOptions()
                if BBP and BBP.ForeverComboPoints then
                    BBP.ForeverComboPoints()
                end
            end)

            local prdResourceNoTargetOnPrd = CreateCheckbox("prdResourceNoTargetOnPrd", L["Prd_Resource_No_Target_On_Prd"], prdResourceOptionsFrame, nil, BBF.PrdResourceCaller)
            prdResourceNoTargetOnPrd:SetPoint("TOPLEFT", prdResourceOnTarget, "BOTTOMLEFT", 12, pixelsBetweenBoxes)
            CreateTooltipTwo(prdResourceNoTargetOnPrd, L["Prd_Resource_No_Target_On_Prd"], L["Tooltip_Prd_Resource_No_Target_On_Prd_Desc"])

            local hidePrdComboPoints = CreateCheckbox("hidePrdComboPoints", L["Hide_Prd_Combo_Points"], prdResourceOptionsFrame, nil, BBF.PrdResourceCaller)
            hidePrdComboPoints:SetPoint("TOPLEFT", prdResourceNoTargetOnPrd, "BOTTOMLEFT", -12, pixelsBetweenBoxes)
            CreateTooltipTwo(hidePrdComboPoints, L["Hide_Prd_Combo_Points"], L["Tooltip_Hide_Prd_Combo_Points_Desc"])

            local prdResourceScale = CreateSlider(prdResourceOptionsFrame, L["Size"], 0.2, 2, 0.01, "prdResourceScale", nil, 210)
            prdResourceScale:SetPoint("TOPLEFT", hidePrdComboPoints, "BOTTOMLEFT", 24, -18)
            CreateTooltipTwo(prdResourceScale, L["Prd_Resource_Scale"], L["Tooltip_Prd_Resource_Scale_Desc"])

            local prdResourceXPos = CreateSlider(prdResourceOptionsFrame, L["X_Offset"], -100, 100, 1, "prdResourceXPos", "X", 210)
            prdResourceXPos:SetPoint("TOP", prdResourceScale, "BOTTOM", 0, -20)
            CreateTooltipTwo(prdResourceXPos, L["X_Offset"], L["Tooltip_Prd_Resource_XPos_Desc"])

            local prdResourceYPos = CreateSlider(prdResourceOptionsFrame, L["Y_Offset"], -100, 100, 1, "prdResourceYPos", "Y", 210)
            prdResourceYPos:SetPoint("TOP", prdResourceXPos, "BOTTOM", 0, -20)
            CreateTooltipTwo(prdResourceYPos, L["Y_Offset"], L["Tooltip_Prd_Resource_YPos_Desc"])

            prdResourceOptionsFrame.onTarget = prdResourceOnTarget
            prdResourceOptionsFrame.noTargetOnPrd = prdResourceNoTargetOnPrd
            prdResourceOptionsFrame.elements = { prdResourceOnTarget, prdResourceNoTargetOnPrd, prdResourceScale, prdResourceXPos, prdResourceYPos }
            RefreshPrdResourceOptions()

            prdResourceOptionsFrame:Hide()
        end

        prdResourceOptionsFrame:SetShown(not prdResourceOptionsFrame:IsShown())
        guiMisc:SetAlpha(prdResourceOptionsFrame:IsShown() and 0.5 or 1)
    end

    prdResourceAdjust:HookScript("OnClick", function()
        RefreshPrdResourceOptions()
        BBF.UpdateComboVisibility()
    end)

    prdResourceAdjust:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            GameTooltip:Hide()
            OpenPrdResourceOptionsWindow()
        end
    end)
    prdResourceAdjust.searchPopup = true

    local hideEmptyComboPoints = CreateCheckbox("hideEmptyComboPoints", L["Hide_Combo_Points_When_Empty"], contentFrame)
    hideEmptyComboPoints:SetPoint("TOPLEFT", prdResourceAdjust, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hideEmptyComboPoints, L["Hide_Combo_Points_When_Empty"], L["Tooltip_Hide_Combo_Points_When_Empty_Desc"])

    local onlyActiveComboPoints = CreateCheckbox("onlyActiveComboPoints", L["Only_Show_Filled_Combo_Points"], contentFrame)
    onlyActiveComboPoints:SetPoint("TOPLEFT", hideEmptyComboPoints, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(onlyActiveComboPoints, L["Only_Show_Filled_Combo_Points"], L["Tooltip_Only_Show_Filled_Combo_Points_Desc"])

    local comboVisibilityUnitFrames = CreateCheckbox("comboVisibilityUnitFrames", L["Combo_Visibility_Unit_Frames"], contentFrame)
    comboVisibilityUnitFrames:SetPoint("TOPLEFT", onlyActiveComboPoints, "BOTTOMLEFT", 12, pixelsBetweenBoxes)
    comboVisibilityUnitFrames.searchParentKeys = { "hideEmptyComboPoints", "onlyActiveComboPoints" }
    CreateTooltipTwo(comboVisibilityUnitFrames, L["Combo_Visibility_Unit_Frames"], L["Tooltip_Combo_Visibility_Unit_Frames_Desc"])

    local function RefreshComboVisibilityOptions()
        if hideEmptyComboPoints:GetChecked() or onlyActiveComboPoints:GetChecked() then
            EnableElement(comboVisibilityUnitFrames)
        else
            DisableElement(comboVisibilityUnitFrames)
        end
        BBF.UpdateComboVisibility()
    end

    hideEmptyComboPoints:HookScript("OnClick", function(self)
        if self:GetChecked() then
            BetterBlizzFramesDB.onlyActiveComboPoints = false
            onlyActiveComboPoints:SetChecked(false)
        end
        RefreshComboVisibilityOptions()
    end)
    onlyActiveComboPoints:HookScript("OnClick", function(self)
        if self:GetChecked() then
            BetterBlizzFramesDB.hideEmptyComboPoints = false
            hideEmptyComboPoints:SetChecked(false)
        end
        RefreshComboVisibilityOptions()
    end)
    comboVisibilityUnitFrames:HookScript("OnClick", RefreshComboVisibilityOptions)
    RefreshComboVisibilityOptions()

    local moveResource = CreateCheckbox("moveResource" .. playerClass, L["Move_Resource"], contentFrame)
    moveResource:SetPoint("TOPLEFT", comboVisibilityUnitFrames, "BOTTOMLEFT", -12, pixelsBetweenBoxes)
    CreateTooltipTwo(moveResource, L["Move_Resource"], string.format(L["Tooltip_Move_Resource_Desc"], playerClass), L["Tooltip_Move_Resource_SubText"])
    moveResource:HookScript("OnClick", function(self)
        if not self:GetChecked() then
            BBF.DisableResourceMovement()
        elseif not BBF.EnableResourceMovement() then
            self:SetChecked(false)
            BetterBlizzFramesDB["moveResource" .. playerClass] = false
        end
    end)

    local testResource = CreateFrame("Button", nil, contentFrame, "UIPanelButtonTemplate")
    testResource:SetSize(100, 20)
    testResource:SetScale(0.9)
    testResource:SetPoint("LEFT", moveResource.Text, "RIGHT", 6, 0)
    testResource:SetText(L["Test_Resource"])
    CreateTooltipTwo(testResource, L["Test_Resource"], L["Tooltip_Test_Resource"])
    table.insert(buttonList, { button = testResource, label = L["Test_Resource"] })
    testResource:SetScript("OnClick", function(self)
        BBF.SetResourceTest(not BBF.resourceTest)
        self:SetText(BBF.resourceTest and L["Stop_Test"] or L["Test_Resource"])
    end)
    SettingsPanel:HookScript("OnHide", function()
        if not BBF.resourceTest then return end
        BBF.SetResourceTest(false)
        testResource:SetText(L["Test_Resource"])
    end)

    local moveResourceToTarget = CreateCheckbox("moveResourceToTarget", L["Move_Resource_To_TargetFrame"], contentFrame)
    moveResourceToTarget:SetPoint("TOPLEFT", moveResource, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(moveResourceToTarget, L["Tooltip_Move_Resource_To_Target"])
    moveResourceToTarget:HookScript("OnClick", function()
        BBF.ReanchorComboPointBar()
    end)

    local moveResourceToTargetCustom = CreateCheckbox("moveResourceToTargetCustom", L["Free_Move"], moveResourceToTarget)
    moveResourceToTargetCustom:SetPoint("LEFT", moveResourceToTarget.text, "RIGHT", 0, 0)
    moveResourceToTargetCustom:HookScript("OnClick", function(self)
        local enabled = self:GetChecked() and true or false
        if BBF.ToggleEditMode then
            BBF.ToggleEditMode(enabled)
        end
        if BBF.ComboPointsEditMode then
            BBF.ComboPointsEditMode(enabled)
        end
        BBF.UpdateClassComboPoints()
    end)
    CreateTooltipTwo(moveResourceToTargetCustom, L["Free_Move_Resource_Tooltip"], string.format(L["Tooltip_Free_Move_Resource_Desc"], playerClass), L["Tooltip_Free_Move_Resource_SubText"])

    local moveResourceToTargetRogue = CreateCheckbox("moveResourceToTargetRogue", L["Rogue_Combo_Points"], moveResourceToTarget)
    moveResourceToTargetRogue:SetPoint("TOPLEFT", moveResourceToTarget, "BOTTOMLEFT", 12, pixelsBetweenBoxes)
    CreateTooltip(moveResourceToTargetRogue, L["Tooltip_Move_Resource_Rogue"])
    moveResourceToTargetRogue:HookScript("OnClick", function()
        if BBF.ComboPointBar then
            BBF.ReanchorComboPointBar()
        else
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local moveResourceToTargetDruid = CreateCheckbox("moveResourceToTargetDruid", L["Druid_Combo_Points"], moveResourceToTarget)
    moveResourceToTargetDruid:SetPoint("TOPLEFT", moveResourceToTargetRogue, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(moveResourceToTargetDruid, L["Tooltip_Move_Resource_Druid"])
    moveResourceToTargetDruid:HookScript("OnClick", function()
        if BBF.ComboPointBar then
            BBF.ReanchorComboPointBar()
        else
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local moveResourceToTargetWarlock = CreateCheckbox("moveResourceToTargetWarlock", L["Warlock_Shards"], moveResourceToTarget)
    moveResourceToTargetWarlock:SetPoint("TOPLEFT", moveResourceToTargetDruid, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(moveResourceToTargetWarlock, L["Tooltip_Move_Resource_Warlock"])
    moveResourceToTargetWarlock:HookScript("OnClick", function()
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    local moveResourceToTargetMage = CreateCheckbox("moveResourceToTargetMage", L["Mage_Arcane_Charges"], moveResourceToTarget)
    moveResourceToTargetMage:SetPoint("TOPLEFT", moveResourceToTargetWarlock, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(moveResourceToTargetMage, L["Tooltip_Move_Resource_Mage"])
    moveResourceToTargetMage:HookScript("OnClick", function()
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    local moveResourceToTargetPaladin = CreateCheckbox("moveResourceToTargetPaladin", L["Paladin_Holy_Charges"], moveResourceToTarget)
    moveResourceToTargetPaladin:SetPoint("TOPLEFT", moveResourceToTargetMage, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(moveResourceToTargetPaladin, L["Tooltip_Move_Resource_Paladin"])
    moveResourceToTargetPaladin:HookScript("OnClick", function()
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    local moveResourceToTargetPaladinBG = CreateCheckbox("moveResourceToTargetPaladinBG", L["BG"], moveResourceToTargetPaladin)
    moveResourceToTargetPaladinBG:SetPoint("LEFT", moveResourceToTargetPaladin.text, "RIGHT", 0, 0)
    CreateTooltipTwo(moveResourceToTargetPaladinBG, L["Background"], L["Tooltip_Paladin_Background_Desc"])

    moveResourceToTargetPaladinBG:HookScript("OnClick", function(self)
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    moveResourceToTargetPaladin:HookScript("OnClick", function(self)
        CheckAndToggleCheckboxes(self)
    end)

    local key = "classResource" .. playerClass .. "Scale"
    local classResourceScale = CreateSlider(contentFrame, L["Class_Resource_Scale"], 0.4, 2, 0.01, key)
    classResourceScale:SetPoint("TOPLEFT", moveResourceToTargetPaladin, "BOTTOMLEFT", 5, -15)
    CreateTooltipTwo(classResourceScale, L["Class_Resource_Scale"], L["Tooltip_Class_Resource_Scale_Desc"], L["Tooltip_Class_Resource_Scale_Extra"])

    ----------------------
    -- Cooldown Manager:
    ----------------------
    local cdmText = CreateSectionHeader(L["Cooldown_Manager"], "auctionhouse-icon-clock", 18, 18, classResourceScale, "BOTTOMLEFT", 19, -20)

    local cdManagerCenterIcons = CreateCheckbox("cdManagerCenterIcons", L["CDM_Center_Icons"], contentFrame, nil, BBF.HookCooldownManagerTweaks)
    cdManagerCenterIcons:SetPoint("TOPLEFT", cdmText, "BOTTOMLEFT", -24, pixelsOnFirstBox)
    CreateTooltipTwo(cdManagerCenterIcons, L["CDM_Center_Icons"], L["CDM_Center_Icons_Tooltip"])
    cdManagerCenterIcons:HookScript("OnClick", function(self)
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    local cdmCDTextColor = CreateCheckbox("cdmCDTextColor", L["CDM_CD_Text_Color"], contentFrame, nil, BBF.CDMCooldownTextColor)
    cdmCDTextColor:SetPoint("TOPLEFT", cdManagerCenterIcons, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(cdmCDTextColor, L["CDM_CD_Text_Color"], L["Tooltip_CDM_CD_Text_Color_Desc"] .. "\n\n|cff32f795" .. L["Right_Click_More_Settings"] .. "|r")
    cdmCDTextColor:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            BBF.OpenCDMCDTextWindow(self)
        end
    end)
    cdmCDTextColor.searchPopup = true

    local cdmHideSwipe = CreateCheckbox("cdmHideSwipe", L["Hide_CDM_CD_Swipe"], contentFrame, nil, BBF.CDMSwipe)
    cdmHideSwipe:SetPoint("TOPLEFT", cdmCDTextColor, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(cdmHideSwipe, L["Hide_CDM_CD_Swipe"], L["Tooltip_Hide_CDM_CD_Swipe_Desc"])

    local cdmDarkSwipe = CreateCheckbox("cdmDarkSwipe", L["Dark_CDM_Swipe_Color"], contentFrame, nil, BBF.CDMSwipe)
    cdmDarkSwipe:SetPoint("TOPLEFT", cdmHideSwipe, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(cdmDarkSwipe, L["Dark_CDM_Swipe_Color"], L["Tooltip_Dark_CDM_Swipe_Color_Desc"])

    local cdmFinishEffect = CreateCheckbox("cdmFinishEffect", L["CDM_Finish_Effect"], contentFrame, nil, BBF.CDMFinishEffect)
    cdmFinishEffect:SetPoint("TOPLEFT", cdmDarkSwipe, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(cdmFinishEffect, L["CDM_Finish_Effect"], L["Tooltip_CDM_Finish_Effect_Desc"] .. "\n\n|cff32f795" .. L["Right_Click_More_Settings"] .. "|r")
    cdmFinishEffect:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            BBF.OpenCDMFinishEffectWindow(self)
        end
    end)
    cdmFinishEffect.searchPopup = true
    cdFinishEffect:HookScript("OnClick", function()
        cdmFinishEffect:SetChecked(BetterBlizzFramesDB.cdmFinishEffect)
    end)
    cdmFinishEffect:HookScript("OnClick", function()
        cdFinishEffect:SetChecked(BetterBlizzFramesDB.cdFinishEffect)
    end)

    moveResource:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            if BetterBlizzFramesDB.moveResourceStackPos then
                BetterBlizzFramesDB.moveResourceStackPos[playerClass] = nil
            end
            classResourceScale:SetValue(1)
            BBF.Print(string.format(L["Print_Combo_Points_Reset"], playerClass))
            BBF.ResetResourcePosition()
        end
    end)

    moveResourceToTargetCustom:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            if BetterBlizzFramesDB.customComboPositions then
                BetterBlizzFramesDB.customComboPositions[playerClass] = nil
            end
            classResourceScale:SetValue(1)
            BBF.Print(string.format(L["Print_Combo_Points_Reset"], playerClass))
            BBF.UpdateClassComboPoints()
        end
    end)

    moveResourceToTarget:HookScript("OnClick", function(self)
        if self:GetChecked() then
            classResourceScale:SetValue(1)
        end
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        CheckAndToggleCheckboxes(moveResourceToTarget)
    end)

    moveResource:SetMotionScriptsWhileDisabled(true)
    moveResourceToTarget:SetMotionScriptsWhileDisabled(true)

    local function ShowLegacyComboLockHint(self)
        if not self.legacyComboLocked then return end
        GameTooltip:ClearLines()
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(self.Text:GetText(), NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b)
        GameTooltip:AddLine(L["Tooltip_Resource_Locked_By_Legacy_Combos"], 1, 1, 1, true)
        GameTooltip:Show()
        ApplyGuiFontToTooltip()
        enableLegacyComboPoints.lockHintGlow:Show()
    end

    local function HideLegacyComboLockHint()
        enableLegacyComboPoints.lockHintGlow:Hide()
    end

    function BBF.UpdateLegacyComboResourceLock()
        local locked = enableLegacyComboPoints:GetChecked() and true or false
        moveResource.legacyComboLocked = locked
        moveResourceToTarget.legacyComboLocked = locked
        if locked then
            DisableElement(moveResource)
            DisableElement(moveResourceToTarget)
            for i = 1, moveResourceToTarget:GetNumChildren() do
                local child = select(i, moveResourceToTarget:GetChildren())
                if child and (child:GetObjectType() == "CheckButton" or child:GetObjectType() == "Slider" or child:GetObjectType() == "Button") then
                    DisableElement(child)
                    for j = 1, child:GetNumChildren() do
                        local grandChild = select(j, child:GetChildren())
                        if grandChild and (grandChild:GetObjectType() == "CheckButton" or grandChild:GetObjectType() == "Slider" or grandChild:GetObjectType() == "Button") then
                            DisableElement(grandChild)
                        end
                    end
                end
            end
        else
            EnableElement(moveResource)
            EnableElement(moveResourceToTarget)
            CheckAndToggleCheckboxes(moveResourceToTarget)
            HideLegacyComboLockHint()
        end
    end

    moveResource:HookScript("OnEnter", ShowLegacyComboLockHint)
    moveResource:HookScript("OnLeave", HideLegacyComboLockHint)
    moveResourceToTarget:HookScript("OnEnter", ShowLegacyComboLockHint)
    moveResourceToTarget:HookScript("OnLeave", HideLegacyComboLockHint)

    BBF.UpdateLegacyComboResourceLock()

    ----------------------
    -- Forever Tweaks:
    ----------------------
    local foreverTweaksText = CreateSectionHeader(L["Forever_Tweaks"], "UI-HUD-UnitFrame-SmallCircle", 20, 20, contentFrame, "TOPLEFT", 377, -7)

    local classicFramesBronzeTint = CreateCheckbox("classicFramesBronzeTint", L["Extra_Bronze_Tints"], contentFrame, nil, BBF.RefreshBronzeTint)
    classicFramesBronzeTint:SetPoint("TOPLEFT", foreverTweaksText, "BOTTOMLEFT", -24, pixelsOnFirstBox)
    CreateTooltipTwo(classicFramesBronzeTint, L["Extra_Bronze_Tints"], L["Tooltip_Extra_Bronze_Tints_Desc"])

    local bronzeTintOptions = CreateMultiSelectDropdown(L["Bronze_Tint_Options"], contentFrame, {
        { key = "classicFramesBronzeTintUnitFrames", label = L["Dark_Mode_UnitFrames"], onChange = BBF.RefreshBronzeTint },
        { key = "classicFramesBronzeTintCastbars", label = L["Castbars"], onChange = BBF.RefreshBronzeTint },
        { key = "classicFramesBronzeTintMinimap", label = L["Minimap"], onChange = BBF.RefreshBronzeTint },
        { key = "classicFramesBronzeTintBuffs", label = L["Player_Buffs"], tooltip = L["Tooltip_Bronze_Player_Buffs_Desc"], onChange = BBF.RefreshBronzeTint },
    }, 165)
    bronzeTintOptions.searchParentKey = "classicFramesBronzeTint"
    bronzeTintOptions.searchExtraTerms = { L["Extra_Bronze_Tints"] }
    bronzeTintOptions:SetPoint("LEFT", classicFramesBronzeTint.text, "RIGHT", 5, 0)
    bronzeTintOptions:SetScale(0.7)
    bronzeTintOptions:OverrideText(L["Bronze_Tint_Options"])
    CreateTooltipTwo(bronzeTintOptions, L["Bronze_Tint_Options"], L["Tooltip_Bronze_Tint_Options_Desc"])

    local function UpdateBronzeTintOptionsState()
        local enabled = classicFramesBronzeTint:GetChecked() and true or false
        bronzeTintOptions:SetEnabled(enabled)
        bronzeTintOptions:SetAlpha(enabled and 1 or 0.5)
    end
    classicFramesBronzeTint:HookScript("OnClick", UpdateBronzeTintOptionsState)
    UpdateBronzeTintOptionsState()

    local darkerBronzeUnitFrames = CreateCheckbox("darkerBronzeUnitFrames", L["Darker_Bronze_UnitFrames"], contentFrame, nil, BBF.UpdateDarkerBronze)
    darkerBronzeUnitFrames:SetPoint("TOPLEFT", classicFramesBronzeTint, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(darkerBronzeUnitFrames, L["Darker_Bronze_UnitFrames"], L["Tooltip_Darker_Bronze_UnitFrames_Desc"])

    local classicFramesHDElite = CreateCheckbox("classicFramesHDElite", L["Classic_Frames_HD_Elite"], contentFrame, nil, BBF.RefreshClassicHDElite)
    classicFramesHDElite:SetPoint("TOPLEFT", darkerBronzeUnitFrames, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(classicFramesHDElite, L["Classic_Frames_HD_Elite"], L["Tooltip_Classic_Frames_HD_Elite_Desc"])

    local bronzeEliteDragons = CreateCheckbox("bronzeEliteDragons", L["Bronze_Tint_Elite_Dragons"], contentFrame, nil, BBF.UpdateEliteDragonBronze)
    bronzeEliteDragons:SetPoint("TOPLEFT", classicFramesHDElite, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(bronzeEliteDragons, L["Bronze_Tint_Elite_Dragons"], L["Tooltip_Bronze_Tint_Elite_Dragons_Desc"])

    local removeBronzeTint = CreateCheckbox("removeBronzeTint", L["Remove_Bronze_Tint"], contentFrame, nil, BBF.UpdateRemoveBronzeTint)
    removeBronzeTint:SetPoint("TOPLEFT", bronzeEliteDragons, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(removeBronzeTint, L["Remove_Bronze_Tint"], L["Tooltip_Remove_Bronze_Tint_Desc"])
    removeBronzeTint:HookScript("OnClick", function()
        if BetterBlizzFramesDB.removeBronzeTintActionBars then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local removeBronzeTintOptions = CreateMultiSelectDropdown(L["Bronze_Tint_Options"], contentFrame, {
        { key = "removeBronzeTintActionBars", label = L["ActionBars"], onChange = function()
            BBF.UpdateActionBarBronzeTint()
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end },
        { key = "removeBronzeTintCastbars", label = L["Castbars"], onChange = BBF.RefreshBronzeTint },
    }, 165)
    removeBronzeTintOptions.searchParentKey = "removeBronzeTint"
    removeBronzeTintOptions.searchExtraTerms = { L["Remove_Bronze_Tint"] }
    removeBronzeTintOptions:SetPoint("LEFT", removeBronzeTint.text, "RIGHT", 5, 0)
    removeBronzeTintOptions:SetScale(0.7)
    removeBronzeTintOptions:OverrideText(L["Bronze_Tint_Options"])
    CreateTooltipTwo(removeBronzeTintOptions, L["Bronze_Tint_Options"], L["Tooltip_Remove_Bronze_Tint_Options_Desc"])

    local function UpdateRemoveBronzeTintOptionsState()
        local enabled = removeBronzeTint:GetChecked() and true or false
        removeBronzeTintOptions:SetEnabled(enabled)
        removeBronzeTintOptions:SetAlpha(enabled and 1 or 0.5)
    end
    removeBronzeTint:HookScript("OnClick", UpdateRemoveBronzeTintOptionsState)
    UpdateRemoveBronzeTintOptionsState()

    local smallerLevelCircle = CreateCheckbox("smallerLevelCircle", L["Smaller_Level_Circle"], contentFrame, nil, BBF.UpdateSmallerLevelCircle)
    smallerLevelCircle:SetPoint("TOPLEFT", removeBronzeTint, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(smallerLevelCircle, L["Smaller_Level_Circle"], L["Tooltip_Smaller_Level_Circle_Desc"])

    local classicPvpIcon = CreateCheckbox("classicPvpIcon", L["Classic_PvP_Icon"], contentFrame, nil, BBF.UpdateClassicPvpIcon)
    classicPvpIcon:SetPoint("TOPLEFT", smallerLevelCircle, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(classicPvpIcon, L["Classic_PvP_Icon"], L["Tooltip_Classic_PvP_Icon_Desc"])
    classicPvpIcon:HookScript("OnClick", function(self)
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local hideMicroMenuBorder = CreateCheckbox("hideMicroMenuBorder", L["Hide_MicroMenu_Border"], contentFrame, nil, BBF.HideFrames)
    hideMicroMenuBorder:SetPoint("TOPLEFT", classicPvpIcon, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hideMicroMenuBorder, L["Hide_MicroMenu_Border"], L["Tooltip_Hide_MicroMenu_Border_Desc"])

    ----------------------
    -- Hide Stuff:
    ----------------------
    local hideStuffText = CreateSectionHeader(L["Hide_Stuff"], "transmog-icon-remove", 20, 20, hideMicroMenuBorder, "BOTTOMLEFT", 24, -16)

    local minimizeObjectiveTracker = CreateCheckbox("minimizeObjectiveTracker", L["Minimize_Objective_Better"], contentFrame, nil, BBF.MinimizeObjectiveTracker)
    minimizeObjectiveTracker:SetPoint("TOPLEFT", hideStuffText, "BOTTOMLEFT", -24, pixelsOnFirstBox)
    CreateTooltipTwo(minimizeObjectiveTracker, L["Minimize_Objective_Better"], L["Tooltip_Minimize_Objective_Better_Desc"] .. " |A:UI-QuestTrackerButton-Collapse-All:19:19|a")

    local hideObjectiveTracker = CreateCheckbox("hideObjectiveTracker", L["Hide_Objective_Arena"], contentFrame)
    hideObjectiveTracker:SetPoint("TOPLEFT", minimizeObjectiveTracker, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hideObjectiveTracker, L["Tooltip_Objective_Arena"])
    hideObjectiveTracker:HookScript("OnClick", function()
        BBF.MinimapHider()
    end)

    local hideUiErrorFrame = CreateCheckbox("hideUiErrorFrame", L["Hide_UI_Error_Frame"], contentFrame, nil, BBF.HideFrames)
    hideUiErrorFrame:SetPoint("TOPLEFT", hideObjectiveTracker, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hideUiErrorFrame, L["Hide_UI_Error_Frame"], L["Tooltip_Hide_UI_Error_Frame_Desc"])

    local hideTooltip = CreateCheckbox("hideTooltip", L["Hide_Tooltip"], contentFrame, nil, BBF.HideTooltip)
    hideTooltip:SetPoint("TOPLEFT", hideUiErrorFrame, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hideTooltip, L["Hide_Tooltip"], L["Tooltip_Hide_Tooltip_Desc"])

    local hideTooltipOptions = CreateMultiSelectDropdown(L["Hide_Tooltip_Options"], contentFrame, {
        { key = "hideTooltipArena", label = L["Hide_Tooltip_In_Arena"] },
        { key = "hideTooltipCombat", label = L["Hide_Tooltip_In_Combat"] },
    }, 150, BBF.HideTooltip)
    hideTooltipOptions.searchParentKey = "hideTooltip"
    hideTooltipOptions.searchExtraTerms = { L["Hide_Tooltip"] }
    hideTooltipOptions:SetPoint("LEFT", hideTooltip.text, "RIGHT", 5, 0)
    hideTooltipOptions:SetScale(0.7)
    CreateTooltipTwo(hideTooltipOptions, L["Hide_Tooltip_Options"], L["Tooltip_Hide_Tooltip_Desc"])

    local function UpdateHideTooltipOptionsState()
        local enabled = hideTooltip:GetChecked() and true or false
        hideTooltipOptions:SetEnabled(enabled)
        hideTooltipOptions:SetAlpha(enabled and 1 or 0.5)
    end
    hideTooltip:HookScript("OnClick", UpdateHideTooltipOptionsState)
    UpdateHideTooltipOptionsState()

    local fadeMicroMenu = CreateCheckbox("fadeMicroMenu", L["Fade_Micro_Menu"], contentFrame, nil, BBF.FadeMicroMenu)
    fadeMicroMenu:SetPoint("TOPLEFT", hideTooltip, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(fadeMicroMenu, L["Fade_Micro_Menu"], L["Tooltip_Fade_Micro_Menu_Desc"])
    fadeMicroMenu:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            BetterBlizzFramesDB.fadeMicroMenuBagsTogether = not BetterBlizzFramesDB.fadeMicroMenuBagsTogether
            if GameTooltip:IsShown() and GameTooltip:GetOwner() == self then
                self:GetScript("OnEnter")(self)
            end
        end
    end)

    local fadeMicroMenuExceptQueue = CreateCheckbox("fadeMicroMenuExceptQueue", L["Except_Queue_Eye"], fadeMicroMenu, nil, BBF.FadeMicroMenu)
    fadeMicroMenuExceptQueue:SetPoint("LEFT", fadeMicroMenu.text, "RIGHT", 0, 0)
    CreateTooltipTwo(fadeMicroMenuExceptQueue, L["Except_Queue_Eye"], L["Tooltip_Except_Queue_Eye_Desc"])

    fadeMicroMenu:HookScript("OnClick", function(self)
        CheckAndToggleCheckboxes(self)
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local hideBagsBar = CreateCheckbox("hideBagsBar", L["Hide_Bags_Bar"], contentFrame, nil, BBF.HideFrames)
    hideBagsBar:SetPoint("TOPLEFT", fadeMicroMenu, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hideBagsBar, L["Hide_Bags_Bar"], L["Tooltip_Hide_Bags_Bar_Desc"])

    local fadeBagsBar = CreateCheckbox("fadeBagsBar", L["Fade_Bags_Bar"], contentFrame, nil, BBF.FadeBagsBar)
    fadeBagsBar:SetPoint("LEFT", hideBagsBar.text, "RIGHT", 0, 0)
    CreateTooltipTwo(fadeBagsBar, L["Fade_Bags_Bar"], L["Tooltip_Fade_Bags_Bar_Desc"])
    fadeBagsBar:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            BetterBlizzFramesDB.fadeMicroMenuBagsTogether = not BetterBlizzFramesDB.fadeMicroMenuBagsTogether
            if GameTooltip:IsShown() and GameTooltip:GetOwner() == self then
                self:GetScript("OnEnter")(self)
            end
        end
    end)

    local hideMinimap = CreateCheckbox("hideMinimap", L["Hide_Minimap"], contentFrame, nil, BBF.MinimapHider)
    hideMinimap:SetPoint("TOPLEFT", hideBagsBar, "BOTTOMLEFT", 0, pixelsBetweenBoxes)

    local hideMinimapButtons = CreateCheckbox("hideMinimapButtons", L["Hide_Minimap_Buttons"], contentFrame, nil, BBF.HideFrames)
    hideMinimapButtons:SetPoint("TOPLEFT", hideMinimap, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    hideMinimapButtons:HookScript("OnClick", function(self)
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local hideExpansionLandingPageButton = CreateCheckbox("hideExpansionLandingPageButton", L["Hide_Minimap_Expansion_Button"], contentFrame, nil, BBF.HideFrames)
    hideExpansionLandingPageButton:SetPoint("TOPLEFT", hideMinimapButtons, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hideExpansionLandingPageButton, L["Hide_Minimap_Expansion_Button"], L["Tooltip_Hide_Minimap_Expansion_Button_Desc"])

    local hideMinimapAuto = CreateCheckbox("hideMinimapAuto", L["Hide_Minimap_Arena"], contentFrame)
    hideMinimapAuto:SetPoint("TOPLEFT", hideExpansionLandingPageButton, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hideMinimapAuto, L["Tooltip_Minimap_Arena"])
    hideMinimapAuto:HookScript("OnClick", function()
        CheckAndToggleCheckboxes(hideMinimapAuto)
        BBF.MinimapHider()
    end)

    local hideMinimapAutoQueueEye = CreateCheckbox("hideMinimapAutoQueueEye", L["Hide_Queue_Eye_Arena"], contentFrame)
    hideMinimapAutoQueueEye:SetPoint("TOPLEFT", hideMinimapAuto, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hideMinimapAutoQueueEye, L["Tooltip_Queue_Eye_Arena"])
    hideMinimapAutoQueueEye:HookScript("OnClick", function()
        BBF.MinimapHider()
    end)

    local hideTalkingHeads = CreateCheckbox("hideTalkingHeads", L["Hide_Talking_Heads"], contentFrame, nil, BBF.HideTalkingHeads)
    hideTalkingHeads:SetPoint("TOPLEFT", hideMinimapAutoQueueEye, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hideTalkingHeads, L["Hide_Talking_Heads"], L["Tooltip_Hide_Talking_Heads_Desc"])
    hideTalkingHeads:HookScript("OnClick", function(self)
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local function UpdateStatusTrackingBarsOption(_, value)
        BBF.UpdateStatusTrackingBars()
        if not value then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end

    local hideExpBar = CreateCheckbox("hideExpBar", L["Hide_XP_Bar"], contentFrame, nil, UpdateStatusTrackingBarsOption)
    hideExpBar:SetPoint("TOPLEFT", hideTalkingHeads, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hideExpBar, L["Hide_XP_Bar"], L["Tooltip_Hide_XP_Bar_Desc"])

    local hideHonorBar = CreateCheckbox("hideHonorBar", L["Hide_Honor_Bar"], contentFrame, nil, UpdateStatusTrackingBarsOption)
    hideHonorBar:SetPoint("LEFT", hideExpBar.text, "RIGHT", 0, 0)
    CreateTooltipTwo(hideHonorBar, L["Hide_Honor_Bar"], L["Tooltip_Hide_Honor_Bar_Desc"])

    local hideRepBar = CreateCheckbox("hideRepBar", L["Hide_Rep_Bar"], contentFrame, nil, UpdateStatusTrackingBarsOption)
    hideRepBar:SetPoint("LEFT", hideHonorBar.text, "RIGHT", 0, 0)
    CreateTooltipTwo(hideRepBar, L["Hide_Rep_Bar"], L["Tooltip_Hide_Rep_Bar_Desc"])

    local hideAllAbsorbGlow = CreateCheckbox("hideAllAbsorbGlow", L["Hide_All_Absorb_Glow"], contentFrame)
    hideAllAbsorbGlow:SetPoint("TOPLEFT", hideExpBar, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hideAllAbsorbGlow, L["Hide_All_Absorb_Glow"], L["Tooltip_Hide_All_Absorb_Glow_Desc"])
    hideAllAbsorbGlow:HookScript("OnClick", function()
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    local hideUnitFramePlayerMana = CreateCheckbox("hideUnitFramePlayerMana", L["Hide_PlayerFrame_Mana"], contentFrame, nil, function()
        BBF.UpdateNoPortraitManaVisibility()
        BBF.UpdateBigPlayerHealthbar()
        BBF.UpdatePixelBorderLayout()
    end)
    hideUnitFramePlayerMana:SetPoint("TOPLEFT", hideAllAbsorbGlow, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hideUnitFramePlayerMana, L["Hide_PlayerFrame_Mana"], L["Tooltip_Hide_Player_Manabar_Desc"])

    local hideAllManabarText = CreateCheckbox("hideAllManabarText", L["Hide_All_Manabar_Text"], contentFrame, nil, BBF.HideFrames)
    hideAllManabarText:SetPoint("LEFT", hideUnitFramePlayerMana.text, "RIGHT", 0, 0)
    CreateTooltipTwo(hideAllManabarText, L["Hide_All_Manabar_Text"], L["Tooltip_Hide_All_Manabar_Text_Desc"])

    local UpdateSecondResource = BBF.UpdateNoPortraitManaVisibility
    local hideUnitFramePlayerSecondResource = CreateCheckbox("hideUnitFramePlayerSecondResource", L["Hide_PlayerFrame_2nd_Bar"], contentFrame, nil, UpdateSecondResource)
    hideUnitFramePlayerSecondResource:SetPoint("TOPLEFT", hideUnitFramePlayerMana, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hideUnitFramePlayerSecondResource, L["Hide_PlayerFrame_2nd_Bar"], L["Tooltip_Hide_2nd_Bar"])
    local secondResourceClassFrame
    hideUnitFramePlayerSecondResource:HookScript("OnMouseDown", function(_, button)
        if button ~= "RightButton" then return end
        if secondResourceClassFrame then
            secondResourceClassFrame:SetShown(not secondResourceClassFrame:IsShown())
            return
        end
        local classes = {
                { "DRUID", 11 },
                { "PRIEST", 5 },
                { "SHAMAN", 7 },
        }
        local frame = CreateFrame("Frame", "BBFSecondResourceClassFrame", UIParent, "DefaultPanelFlatTemplate")
        secondResourceClassFrame = frame
        frame:SetSize(185, 42 + #classes * 21)
        frame:SetPoint("CENTER")
        frame:SetFrameStrata("FULLSCREEN_DIALOG")
        BBF.TrackPopup(frame)
        frame:SetFrameLevel(550)
        frame:SetIgnoreParentAlpha(true)
        frame:SetTitle(L["Class_Specific_Options"])
        frame:EnableMouse(true)
        frame:SetMovable(true)
        frame:SetClampedToScreen(true)
        frame:RegisterForDrag("LeftButton")
        frame:SetScript("OnDragStart", frame.StartMoving)
        frame:SetScript("OnDragStop", frame.StopMovingOrSizing)

        local closeButton = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
        closeButton:SetFrameLevel((frame.TitleContainer or frame):GetFrameLevel() + 10)
        closeButton:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0)
        closeButton:SetScript("OnClick", function() frame:Hide() end)

        local bg = frame:CreateTexture(nil, "BACKGROUND")
        bg:SetPoint("TOPLEFT", frame, "TOPLEFT", 7, -3)
        bg:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -3, 3)
        bg:SetColorTexture(0.08, 0.08, 0.08, 1)

        local previous
        for i, info in ipairs(classes) do
            local class, classID = info[1], info[2]
            local var = BBF.SECOND_RESOURCE_IGNORE[class]
            local box = CreateFrame("CheckButton", nil, frame, "UICheckButtonTemplate")
            box:SetSize(24, 24)
            box.Text:SetText(string.format(L["Ignore_Class"], GetClassInfo(classID)))
            local color = RAID_CLASS_COLORS[class]
            box.Text:SetTextColor(color.r, color.g, color.b)
            if i == 1 then
                box:SetPoint("TOPLEFT", frame, "TOPLEFT", 10, -30)
            else
                box:SetPoint("TOPLEFT", previous, "BOTTOMLEFT", 0, 3)
            end
            box:SetChecked(BetterBlizzFramesDB[var])
            box:SetScript("OnClick", function(self)
                BetterBlizzFramesDB[var] = self:GetChecked() or nil
                UpdateSecondResource()
            end)
            previous = box
        end
        frame:Show()
    end)
    hideUnitFramePlayerSecondResource.searchPopup = true

    local hideUnitFrameTargetMana = CreateCheckbox("hideUnitFrameTargetMana", L["Hide_TargetFrame_Mana"], contentFrame, nil, function()
        BBF.UpdateNoPortraitManaVisibility()
        BBF.UpdateTargetManaHidden()
        BBF.UpdatePixelBorderLayout()
    end)
    hideUnitFrameTargetMana:SetPoint("TOPLEFT", hideUnitFramePlayerSecondResource, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hideUnitFrameTargetMana, L["Hide_TargetFrame_Mana"], L["Tooltip_Hide_Target_Manabar_Desc"])

    local hideUnitFrameFocusMana = CreateCheckbox("hideUnitFrameFocusMana", L["Hide_FocusFrame_Mana"], contentFrame, nil, function()
        BBF.UpdateNoPortraitManaVisibility()
        BBF.UpdateTargetManaHidden()
        BBF.UpdatePixelBorderLayout()
    end)
    hideUnitFrameFocusMana:SetPoint("TOPLEFT", hideUnitFrameTargetMana, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hideUnitFrameFocusMana, L["Hide_FocusFrame_Mana"], L["Tooltip_Hide_Focus_Manabar_Desc"])

    local hideUnitFrameTotMana = CreateCheckbox("hideUnitFrameTotMana", L["Hide_ToT_Mana"], contentFrame, nil, function()
        BBF.UpdateNoPortraitManaVisibility()
        BBF.UpdatePixelBorderLayout()
    end)
    hideUnitFrameTotMana:SetPoint("TOPLEFT", hideUnitFrameFocusMana, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hideUnitFrameTotMana, L["Hide_ToT_Mana"], L["Tooltip_Hide_ToT_Mana"])

    local hideUnitFramePetMana = CreateCheckbox("hideUnitFramePetMana", L["Hide_PetFrame_Mana"], contentFrame, nil, function()
        BBF.UpdateNoPortraitManaVisibility()
        BBF.UpdatePixelBorderLayout()
    end)
    hideUnitFramePetMana:SetPoint("TOPLEFT", hideUnitFrameTotMana, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hideUnitFramePetMana, L["Hide_PetFrame_Mana"], L["Tooltip_Hide_Pet_Mana"])

    local hideDefaultPartyFramesMana = CreateCheckbox("hideDefaultPartyFramesMana", L["Hide_Default_PartyFrames_Mana"], contentFrame, nil, function()
        BBF.UpdateNoPortraitManaVisibility()
        BBF.UpdatePixelBorderLayout()
    end)
    hideDefaultPartyFramesMana:SetPoint("TOPLEFT", hideUnitFramePetMana, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hideDefaultPartyFramesMana, L["Hide_Default_PartyFrames_Mana"], L["Tooltip_Hide_Default_PartyFrames_Mana_Desc"])

    if BBF.ClassicStyleAddon() then
        for _, box in ipairs({ hideUnitFramePlayerMana, hideUnitFrameTargetMana, hideUnitFrameFocusMana, hideUnitFrameTotMana, hideUnitFramePetMana, hideDefaultPartyFramesMana }) do
            box:SetMotionScriptsWhileDisabled(true)
            box:SetEnabled(false)
            box:SetAlpha(0.5)
            box.bbfClassicStyleAddonLock = true
        end
    end

    local externalDefensivesHideTooltip = CreateCheckbox("externalDefensivesHideTooltip", L["External_Defensives_Hide_Tooltip"], contentFrame, nil, BBF.ExternalDefensivesClickthrough)
    externalDefensivesHideTooltip:SetPoint("TOPLEFT", hideDefaultPartyFramesMana, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(externalDefensivesHideTooltip, L["External_Defensives_Hide_Tooltip"], L["Tooltip_External_Defensives_Hide_Tooltip"])

    contentFrame.hideAuraCollapseButton = CreateCheckbox("hideAuraCollapseButton", L["Hide_Aura_Collapse_Button"], contentFrame, nil, BBF.UpdateAuraCollapseButton)
    contentFrame.hideAuraCollapseButton:SetPoint("TOPLEFT", externalDefensivesHideTooltip, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(contentFrame.hideAuraCollapseButton, L["Hide_Aura_Collapse_Button"], L["Tooltip_Hide_Aura_Collapse_Button_Desc"])

    ----------------------
    -- Other Stuff:
    ----------------------
    local otherStuffText = CreateSectionHeader(L["Other_Stuff"], "optionsicon-brown", 22, 22, contentFrame.hideAuraCollapseButton, "BOTTOMLEFT", 24, -16)

    local normalizeGameMenu = CreateCheckbox("normalizeGameMenu", L["Normal_Size_Game_Menu"], contentFrame)
    normalizeGameMenu:SetPoint("TOPLEFT", otherStuffText, "BOTTOMLEFT", -24, pixelsOnFirstBox)
    CreateTooltipTwo(normalizeGameMenu, L["Normal_Size_Game_Menu"], L["Tooltip_Normal_Size_Game_Menu_Desc"])
    normalizeGameMenu:HookScript("OnClick", function(self)
        if self:GetChecked() then
            BBF.NormalizeGameMenu(true)
        else
            BBF.NormalizeGameMenu(false)
        end
    end)

    local lowerToTStrata = CreateCheckbox("lowerToTStrata", L["Lower_ToT_Strata"], contentFrame, nil, BBF.UpdateToTStrata)
    lowerToTStrata:SetPoint("TOPLEFT", normalizeGameMenu, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(lowerToTStrata, L["Lower_ToT_Strata"], L["Tooltip_Lower_ToT_Strata_Desc"])

    local showTradeSkillCasts = CreateCheckbox("showTradeSkillCasts", L["Show_Tradeskill_Casts"], contentFrame, nil, BBF.TradeSkillCastsCaller)
    showTradeSkillCasts:SetPoint("TOPLEFT", lowerToTStrata, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(showTradeSkillCasts, L["Show_Tradeskill_Casts"], L["Tooltip_Show_Tradeskill_Casts_Desc"])

    local flipPortraits = CreateCheckbox("flipPortraits", L["Flip_Portraits"], contentFrame, nil, BBF.FlipPortraits)
    flipPortraits:SetPoint("TOPLEFT", showTradeSkillCasts, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(flipPortraits, L["Flip_Portraits"], L["Tooltip_Flip_Portraits_Desc"])

    local classicMinimap = CreateCheckbox("classicMinimap", L["Classic_Minimap"], contentFrame)
    classicMinimap:SetPoint("TOPLEFT", flipPortraits, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(classicMinimap, L["Classic_Minimap"], L["Tooltip_Classic_Minimap_Desc"])
    classicMinimap:HookScript("OnClick", function(self)
        if self:GetChecked() then
            BBF.ClassicMinimap()
            BBF.DarkmodeFrames()
            BBF.TintForeverMinimap()
        else
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local foreverMinimapTweaks = CreateCheckbox("foreverMinimapTweaks", L["Minimap_Tweaks"], contentFrame, nil, BBF.UpdateMinimapTweaks)
    foreverMinimapTweaks:SetPoint("TOPLEFT", classicMinimap, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(foreverMinimapTweaks, L["Minimap_Tweaks"], L["Tooltip_Minimap_Tweaks_Desc"] .. "\n\n|cff32f795" .. L["Right_Click_To_Open_Settings"] .. "|r")

    function foreverMinimapTweaks.RefreshOptions()
        local frame = foreverMinimapTweaks.optionsFrame
        if not frame then return end
        for _, element in ipairs(frame.elements) do
            if foreverMinimapTweaks:GetChecked() and not ((element == frame.classicMail or element == frame.classicMailScale) and BetterBlizzFramesDB.classicMinimap) then
                EnableElement(element)
            else
                DisableElement(element)
            end
        end
        local classic = BetterBlizzFramesDB.classicMinimap
        frame.hideCalendar:SetShown(classic)
        frame.classicMail:ClearAllPoints()
        frame.classicMail:SetPoint("TOPLEFT", classic and frame.hideCalendar or frame.hideTitle, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    end

    function foreverMinimapTweaks.OpenOptions()
        local frame = foreverMinimapTweaks.optionsFrame
        if not frame then
            frame = CreateFrame("Frame", "BBFMinimapTweaksOptionsFrame", guiMisc, "DefaultPanelFlatTemplate")
            KeepPopupInSettings(frame, guiMisc)
            foreverMinimapTweaks.optionsFrame = frame
            frame:SetSize(220, 350)
            frame:SetPoint("CENTER")
            frame:SetFrameLevel(550)
            frame:SetIgnoreParentAlpha(true)
            frame:SetTitle(L["Minimap_Tweaks"])
            frame:EnableMouse(true)
            frame:SetMovable(true)
            frame:SetClampedToScreen(true)
            frame:RegisterForDrag("LeftButton")
            frame:SetScript("OnDragStart", frame.StartMoving)
            frame:SetScript("OnDragStop", frame.StopMovingOrSizing)

            frame.closeButton = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
            frame.closeButton:SetFrameLevel((frame.TitleContainer or frame):GetFrameLevel() + 10)
            frame.closeButton:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0)
            frame.closeButton:SetScript("OnClick", function()
                frame:Hide()
                guiMisc:SetAlpha(1)
            end)

            frame.bg = frame:CreateTexture(nil, "BACKGROUND")
            frame.bg:SetPoint("TOPLEFT", frame, "TOPLEFT", 7, -3)
            frame.bg:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -3, 3)
            frame.bg:SetColorTexture(0.08, 0.08, 0.08, 1)

            frame.editModeNote = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            frame.editModeNote:SetPoint("TOP", frame, "TOP", 3, -30)
            frame.editModeNote:SetWidth(190)
            frame.editModeNote:SetText(L["Minimap_Tweaks_Edit_Mode_Note"])

            frame.scale = CreateSlider(frame, L["Size"], 0.5, 2, 0.01, "foreverMinimapScale", nil, 170)
            frame.scale:SetPoint("TOP", frame.editModeNote, "BOTTOM", 0, -18)
            CreateTooltipTwo(frame.scale, L["Size"], L["Tooltip_Minimap_Tweaks_Scale_Desc"])

            frame.titleScale = CreateSlider(frame, L["Title_Size"], 0.5, 2, 0.01, "foreverMinimapTitleScale", nil, 170)
            frame.titleScale:SetPoint("TOP", frame.scale, "BOTTOM", 0, -20)
            CreateTooltipTwo(frame.titleScale, L["Title_Size"], L["Tooltip_Minimap_Tweaks_Title_Scale_Desc"])

            frame.hideTitle = CreateCheckbox("foreverMinimapHideTitle", L["Hide_Minimap_Title"], frame, nil, BBF.UpdateMinimapTitle)
            frame.hideTitle:SetPoint("TOPLEFT", frame.titleScale, "BOTTOMLEFT", -4, -8)
            CreateTooltipTwo(frame.hideTitle, L["Hide_Minimap_Title"], L["Tooltip_Hide_Minimap_Title_Desc"])

            frame.hideCalendar = CreateCheckbox("foreverMinimapHideCalendar", L["Hide_Calendar"], frame, nil, BBF.UpdateMinimapCalendar)
            frame.hideCalendar:SetPoint("TOPLEFT", frame.hideTitle, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
            CreateTooltipTwo(frame.hideCalendar, L["Hide_Calendar"], L["Tooltip_Hide_Calendar_Desc"])

            frame.classicMail = CreateCheckbox("minimapClassicMail", L["Classic_Mail_Icon"], frame, nil, BBF.UpdateMinimapMail)
            frame.classicMail:SetPoint("TOPLEFT", frame.hideCalendar, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
            frame.classicMail:SetMotionScriptsWhileDisabled(true)
            CreateTooltipTwo(frame.classicMail, L["Classic_Mail_Icon"], L["Tooltip_Classic_Mail_Icon_Desc"], L["Tooltip_Classic_Mail_Icon_Classic_Note"])

            frame.classicMailScale = CreateSlider(frame, "", 1, 2, 0.01, "minimapClassicMailScale", nil, 60)
            frame.classicMailScale:SetPoint("LEFT", frame.classicMail, "RIGHT", 95, 0)
            if frame.classicMailScale.SetMotionScriptsWhileDisabled then
                frame.classicMailScale:SetMotionScriptsWhileDisabled(true)
            end
            CreateTooltipTwo(frame.classicMailScale, L["Size"], L["Tooltip_Classic_Mail_Icon_Scale_Desc"])

            frame.xPos = CreateSlider(frame, L["X_Offset"], -100, 100, 1, "foreverMinimapXPos", "X", 170)
            frame.xPos:SetPoint("TOP", frame.titleScale, "BOTTOM", 0, -100)
            CreateTooltipTwo(frame.xPos, L["X_Offset"], L["Tooltip_Minimap_Tweaks_XPos_Desc"])

            frame.yPos = CreateSlider(frame, L["Y_Offset"], -100, 100, 1, "foreverMinimapYPos", "Y", 170)
            frame.yPos:SetPoint("TOP", frame.xPos, "BOTTOM", 0, -20)
            CreateTooltipTwo(frame.yPos, L["Y_Offset"], L["Tooltip_Minimap_Tweaks_YPos_Desc"])

            frame.reset = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
            frame.reset:SetText(L["Reset"])
            frame.reset:SetWidth(70)
            frame.reset:SetPoint("TOP", frame.yPos, "BOTTOM", 0, -18)
            frame.reset:SetScript("OnClick", function()
                frame.classicMailScale:SetMinMaxValues(0.5, 2)
                frame.scale:SetMinMaxValues(0.5, 2)
                frame.titleScale:SetMinMaxValues(0.5, 2)
                frame.xPos:SetMinMaxValues(-100, 100)
                frame.yPos:SetMinMaxValues(-100, 100)
                frame.scale:SetValue(1)
                frame.titleScale:SetValue(1)
                frame.xPos:SetValue(0)
                frame.yPos:SetValue(12)
                frame.classicMailScale:SetValue(1)
                BetterBlizzFramesDB.minimapClassicMail = false
                BetterBlizzFramesDB.minimapClassicMailAngle = nil
                frame.classicMail:SetChecked(false)
                BBF.UpdateMinimapMail()
            end)

            frame.elements = { frame.scale, frame.titleScale, frame.hideTitle, frame.hideCalendar, frame.classicMail, frame.classicMailScale, frame.xPos, frame.yPos, frame.reset }

            frame:Hide()
        end

        foreverMinimapTweaks.RefreshOptions()

        frame:SetShown(not frame:IsShown())
        guiMisc:SetAlpha(frame:IsShown() and 0.5 or 1)
    end

    foreverMinimapTweaks:HookScript("OnClick", function()
        foreverMinimapTweaks.RefreshOptions()
    end)
    classicMinimap:HookScript("OnClick", function()
        foreverMinimapTweaks.RefreshOptions()
    end)

    foreverMinimapTweaks:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            GameTooltip:Hide()
            foreverMinimapTweaks.OpenOptions()
        end
    end)
    foreverMinimapTweaks.searchPopup = true

    local unclampMinimap = CreateCheckbox("unclampMinimap", L["Unclamp_Minimap"], contentFrame, nil, BBF.UnclampMinimap)
    unclampMinimap:SetPoint("TOPLEFT", foreverMinimapTweaks, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(unclampMinimap, L["Unclamp_Minimap"], L["Tooltip_Unclamp_Minimap_Desc"])

    local reduceEditModeSelectionAlpha = CreateCheckbox("reduceEditModeSelectionAlpha", L["Reduce_Edit_Mode_Glow"], contentFrame)
    reduceEditModeSelectionAlpha:SetPoint("TOPLEFT", unclampMinimap, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(reduceEditModeSelectionAlpha, L["Reduce_Edit_Mode_Glow"], L["Tooltip_Reduce_Edit_Mode_Glow_Desc"])
    reduceEditModeSelectionAlpha:HookScript("OnClick", function(self)
        if self:GetChecked() then
            BetterBlizzFramesDB.editModeSelectionAlpha = 0.15
            BBF.ReduceEditModeAlpha()
            if BBF.EditModeAlphaSlider then
                BBF.EditModeAlphaSlider:SetValue(0.15)
            end
        else
            BetterBlizzFramesDB.editModeSelectionAlpha = 1
            BBF.ReduceEditModeAlpha(true)
            if BBF.EditModeAlphaSlider then
                BBF.EditModeAlphaSlider:SetValue(1)
            end
        end
    end)

    local showLastNameNpc = CreateCheckbox("showLastNameNpc", L["Tooltip_Only_Last_Name_NPCs_Desc"], contentFrame, nil, BBF.AllNameChanges)
    showLastNameNpc:SetPoint("TOPLEFT", reduceEditModeSelectionAlpha, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(showLastNameNpc, L["Tooltip_Only_Last_Name_NPCs_Desc"], L["Tooltip_Only_Last_Name_NPCs_Simple_Desc"])

    local moveableFPSCounter = CreateCheckbox("moveableFPSCounter", L["Moveable_FPS_Counter"], contentFrame, nil, BBF.MoveableFPSCounter)
    moveableFPSCounter:SetPoint("TOPLEFT", showLastNameNpc, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(moveableFPSCounter, L["Moveable_FPS_Counter"], L["Tooltip_Moveable_FPS_Counter_Desc"])
    moveableFPSCounter:SetScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            if IsShiftKeyDown() then
                BetterBlizzFramesDB.fpsCounterFontOutline = true
                BBF.MoveableFPSCounter(false, true)
            else
                BetterBlizzFramesDB.fpsCounterFontOutline = nil
                BBF.MoveableFPSCounter(true)
            end
        end
    end)

    local recolorTempHpLoss = CreateCheckbox("recolorTempHpLoss", L["Recolor_Temp_HP"], contentFrame)
    recolorTempHpLoss:SetPoint("TOPLEFT", moveableFPSCounter, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(recolorTempHpLoss, L["Recolor_Temp_HP"], L["Tooltip_Recolor_Temp_HP_Desc"])
    recolorTempHpLoss:HookScript("OnClick", function()
        BBF.RecolorHpTempLoss()
    end)

    local tweakExtraBarTextures = CreateCheckbox("tweakExtraBarTextures", L["Tweak_Extra_Bar_Textures"], contentFrame)
    tweakExtraBarTextures:SetPoint("TOPLEFT", recolorTempHpLoss, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(tweakExtraBarTextures, L["Tweak_Extra_Bar_Textures"], L["Tooltip_Tweak_Extra_Bar_Textures_Desc"])
    tweakExtraBarTextures:HookScript("OnClick", function(self)
        if self:GetChecked() then
            BBF.FixFeedbackTextures()
            BBF.FixHealPredictionTextures()
        else
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local changeHealPredictionColor = CreateCheckbox("changeHealPredictionColor", L["Heal_Prediction_Color"], contentFrame)
    changeHealPredictionColor:SetPoint("TOPLEFT", tweakExtraBarTextures, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(changeHealPredictionColor, L["Heal_Prediction_Color"], L["Tooltip_Heal_Prediction_Color_Desc"])

    local function OpenHealPredictionColorPicker()
        local db = BetterBlizzFramesDB
        local c = db.healPredictionColor or BBF.defaultSettings.healPredictionColor
        local r, g, b, a = c[1], c[2], c[3], c[4] or 1
        local function apply()
            db.healPredictionColor = {r, g, b, a}
            BBF.HealPredictionColor()
        end
        ColorPickerFrame:SetupColorPickerAndShow({
            r = r, g = g, b = b, opacity = a,
            hasOpacity = true,
            swatchFunc = function()
                r, g, b = ColorPickerFrame:GetColorRGB()
                a = ColorPickerFrame:GetColorAlpha()
                apply()
            end,
            opacityFunc = function()
                a = ColorPickerFrame:GetColorAlpha()
                apply()
            end,
            cancelFunc = function(previous)
                if previous then
                    r, g, b, a = previous.r, previous.g, previous.b, previous.a or 1
                    apply()
                end
            end,
        })
    end

    local healPredictionColorOptions = CreateMultiSelectDropdown(L["Heal_Prediction_Color_Options"], contentFrame, {
        { key = "healPredictionColorUnitFrames", label = L["Unit_Frames"], tooltip = L["Tooltip_Heal_Prediction_Unit_Frames_Desc"] },
        { key = "healPredictionColorRaidFrames", label = L["Raid_Frames"], tooltip = L["Tooltip_Heal_Prediction_Raid_Frames_Desc"] },
    }, 150, function(key, value)
        if value then
            BBF.HealPredictionColor()
        else
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end, function(rootDescription)
        local c = BetterBlizzFramesDB.healPredictionColor or BBF.defaultSettings.healPredictionColor
        rootDescription:CreateColorSwatch(L["Color"], OpenHealPredictionColorPicker, { r = c[1], g = c[2], b = c[3] })
        MenuDivider(rootDescription)
    end)
    healPredictionColorOptions:SetPoint("LEFT", changeHealPredictionColor.Text, "RIGHT", 5, 0)
    healPredictionColorOptions:SetScale(0.7)
    healPredictionColorOptions:SetShown(BetterBlizzFramesDB.changeHealPredictionColor)
    healPredictionColorOptions.searchParentKey = "changeHealPredictionColor"
    CreateTooltipTwo(healPredictionColorOptions, L["Heal_Prediction_Color_Options"], L["Tooltip_Heal_Prediction_Color_Options_Desc"])

    changeHealPredictionColor:HookScript("OnClick", function(self)
        if self:GetChecked() then
            healPredictionColorOptions:Show()
            BBF.HealPredictionColor()
        else
            healPredictionColorOptions:Hide()
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local hideHealPrediction = CreateCheckbox("hideHealPrediction", L["Hide_Heal_Prediction"], contentFrame, nil, BBF.HideHealPrediction)
    hideHealPrediction:SetPoint("TOPLEFT", changeHealPredictionColor, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hideHealPrediction, L["Hide_Heal_Prediction"], L["Tooltip_Hide_Heal_Prediction_Desc"])

    local centerCurrentValueOnBars = CreateCheckbox("centerCurrentValueOnBars", L["Current_HP_Only_Center"], contentFrame, nil, BBF.CenterCurrentValueOnBars)
    centerCurrentValueOnBars:SetPoint("TOPLEFT", hideHealPrediction, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(centerCurrentValueOnBars, L["Current_HP_Only_Center"], L["Tooltip_Current_HP_Only_Center_Desc"], L["Tooltip_Current_HP_Only_Center_SubText"])
    centerCurrentValueOnBars:HookScript("OnClick", function()
        BBF.RefreshCenteredBarText()
        BBF.UpdateAltManaBar()
        if BetterBlizzFramesDB.formatStatusBarText then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local noNumberCommas = CreateCheckbox("noNumberCommas", L["No_Number_Commas"], contentFrame)
    noNumberCommas:SetPoint("TOPLEFT", centerCurrentValueOnBars, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(noNumberCommas, L["No_Number_Commas"], L["Tooltip_No_Number_Commas_Desc"])
    noNumberCommas:SetMotionScriptsWhileDisabled(true)
    noNumberCommas:HookScript("OnClick", function()
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)
    noNumberCommas:HookScript("OnShow", function(self)
        if BetterBlizzFramesDB.formatStatusBarText then
            DisableElement(self)
        else
            EnableElement(self)
        end
    end)

    local statusTextExtra = CreateCheckbox("statusTextExtra", L["Extra_Status_Bar_Texts"], contentFrame, nil, BBF.StatusBarTextExtra)
    statusTextExtra:SetPoint("TOPLEFT", noNumberCommas, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(statusTextExtra, L["Extra_Status_Bar_Texts"], L["Tooltip_Add_Status_Bar_Text_To_Desc"])

    local statusTextExtraOptions = CreateMultiSelectDropdown(L["Extra_Status_Bar_Texts"], contentFrame, {
        { key = "statusTextExtraToT", label = L["Target_of_Target"] },
        { key = "statusTextExtraParty", label = L["Default_Party_Frames"] },
        { key = "statusTextExtraPercent", label = L["Show_Percent"], tooltip = L["Tooltip_Status_Text_Show_Percent_Desc"] },
        { key = "statusTextExtraHealth", label = L["Show_Health_Text"] },
        { key = "statusTextExtraMana", label = L["Show_Mana_Text"] },
    }, 150, BBF.StatusBarTextExtra)
    statusTextExtraOptions.searchParentKey = "statusTextExtra"
    statusTextExtraOptions.searchExtraTerms = { L["Extra_Status_Bar_Texts"] }
    statusTextExtraOptions:SetPoint("LEFT", statusTextExtra.text, "RIGHT", 5, 0)
    statusTextExtraOptions:SetScale(0.7)
    statusTextExtraOptions:SetSelectionText(function()
        return L["Bar_Options"]
    end)
    CreateTooltipTwo(statusTextExtraOptions, L["Extra_Status_Bar_Texts"], L["Tooltip_Add_Status_Bar_Text_To_Desc"])

    local function UpdateStatusTextExtraOptionsState()
        local enabled = statusTextExtra:GetChecked() and true or false
        statusTextExtraOptions:SetEnabled(enabled)
        statusTextExtraOptions:SetAlpha(enabled and 1 or 0.5)
    end
    statusTextExtra:HookScript("OnClick", UpdateStatusTextExtraOptionsState)
    UpdateStatusTextExtraOptionsState()

    local swapStatusBarTexts = CreateCheckbox("swapStatusBarTexts", L["Swap_Status_Bar_Texts"], contentFrame, nil, BBF.RefreshStatusTexts)
    swapStatusBarTexts:SetPoint("TOPLEFT", statusTextExtra, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(swapStatusBarTexts, L["Swap_Status_Bar_Texts"], L["Tooltip_Swap_Status_Bar_Texts_Desc"])

    local alwaysHideStatusBarTexts = CreateCheckbox("alwaysHideStatusBarTexts", L["Always_Hide_Status_Bar_Texts"], contentFrame, nil, BBF.RefreshAlwaysHideStatusBarTexts)
    alwaysHideStatusBarTexts:SetPoint("TOPLEFT", swapStatusBarTexts, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(alwaysHideStatusBarTexts, L["Always_Hide_Status_Bar_Texts"], L["Tooltip_Always_Hide_Status_Bar_Texts_Desc"])

    local raiseTargetFrameLevel = CreateCheckbox("raiseTargetFrameLevel", L["Raise_TargetFrame_Layer"], contentFrame)
    raiseTargetFrameLevel:HookScript("OnClick", function()
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)
    raiseTargetFrameLevel:SetPoint("TOPLEFT", alwaysHideStatusBarTexts, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(raiseTargetFrameLevel, L["Raise_TargetFrame_Layer"], L["Tooltip_Raise_TargetFrame_Layer_Desc"])

    local forceFitNames = CreateCheckbox("forceFitNames", L["Force_Fit_Names"], contentFrame, nil, BBF.UpdateNameFit)
    forceFitNames:SetPoint("TOPLEFT", raiseTargetFrameLevel, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(forceFitNames, L["Force_Fit_Names"], L["Tooltip_Force_Fit_Names_Desc"])

    contentFrame.newSkullLevelIcon = CreateCheckbox("newSkullLevelIcon", L["New_Skull_Level_Icon"], contentFrame, nil, BBF.UpdateSkullIcons)
    contentFrame.newSkullLevelIcon:SetPoint("TOPLEFT", forceFitNames, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(contentFrame.newSkullLevelIcon, L["New_Skull_Level_Icon"], L["Tooltip_New_Skull_Level_Icon_Desc"])

    local surrenderArena = contentFrame.newSkullLevelIcon
    if CompactArenaFrame_Generate then
        surrenderArena = CreateCheckbox("surrenderArena", L["Surrender_Arena"], contentFrame)
        surrenderArena:SetPoint("TOPLEFT", contentFrame.newSkullLevelIcon, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
        CreateTooltipTwo(surrenderArena, L["Surrender_Arena"], L["Tooltip_Surrender_Arena_Desc"])
    end

    local disableCastbarMovement = CreateCheckbox("disableCastbarMovement", L["Disable_Castbar_Movement"], contentFrame)
    disableCastbarMovement:SetPoint("TOPLEFT", surrenderArena, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(disableCastbarMovement, L["Disable_Castbar_Movement"], L["Tooltip_Disable_Castbar_Movement_Desc"])
    disableCastbarMovement:HookScript("OnClick", function(self)
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    local disableCastbarTweaks = CreateCheckbox("disableCastbarTweaks", L["Disable_Castbar_Tweaks"], contentFrame)
    disableCastbarTweaks:SetPoint("LEFT", disableCastbarMovement.Text, "RIGHT", 0, 0)
    CreateTooltipTwo(disableCastbarTweaks, L["Disable_Castbar_Tweaks"], L["Tooltip_Disable_Castbar_Tweaks_Desc"])
    disableCastbarTweaks:HookScript("OnClick", function(self)
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    -- local disableAddonProfiling = CreateCheckbox("disableAddonProfiling", "Disable AddOn Profiler", contentFrame)
    -- disableAddonProfiling:SetPoint("TOPLEFT", disableCastbarMovement, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    -- CreateTooltipTwo(disableAddonProfiling, L["Disable_AddOn_Profiler"], L["Tooltip_Disable_AddOn_Profiler"])
    -- disableAddonProfiling:HookScript("OnClick", function(self)
    --     BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    -- end)

    local useMiniPlayerFrame = CreateCheckbox("useMiniPlayerFrame", L["Mini_PlayerFrame"], contentFrame)
    useMiniPlayerFrame:SetPoint("TOPLEFT", disableCastbarMovement, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(useMiniPlayerFrame, L["Tooltip_Mini_Player"])
    useMiniPlayerFrame:HookScript("OnClick", function(self)
        BBF.MiniFrame(PlayerFrame)
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local useMiniTargetFrame = CreateCheckbox("useMiniTargetFrame", L["Mini_TargetFrame"], contentFrame)
    useMiniTargetFrame:SetPoint("LEFT", useMiniPlayerFrame.Text, "RIGHT", 0, 0)
    CreateTooltip(useMiniTargetFrame, L["Tooltip_Mini_Target"])
    useMiniTargetFrame:HookScript("OnClick", function(self)
        BBF.MiniFrame(TargetFrame)
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local useMiniFocusFrame = CreateCheckbox("useMiniFocusFrame", L["Mini_FocusFrame"], contentFrame)
    useMiniFocusFrame:SetPoint("LEFT", useMiniTargetFrame.Text, "RIGHT", 0, 0)
    CreateTooltip(useMiniFocusFrame, L["Tooltip_Mini_Focus"])
    useMiniFocusFrame:HookScript("OnClick", function(self)
        BBF.MiniFrame(FocusFrame)
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local rpNames = CreateCheckbox("rpNames", L["Roleplay_Names_TRP3"], contentFrame)
    rpNames:SetPoint("TOPLEFT", useMiniPlayerFrame, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(rpNames, L["Roleplay_Names_Tooltip"], L["Tooltip_Roleplay_Names_Desc"])

    local rpNamesFirst = CreateCheckbox("rpNamesFirst", L["First"], rpNames)
    rpNamesFirst:SetPoint("LEFT", rpNames.text, "RIGHT", 0, 0)
    CreateTooltipTwo(rpNamesFirst, L["First_Name_TRP3"], L["Tooltip_RP_First_Name_Desc"])

    local rpNamesLast = CreateCheckbox("rpNamesLast", L["Last"], rpNames)
    rpNamesLast:SetPoint("LEFT", rpNamesFirst.text, "RIGHT", 0, 0)
    CreateTooltipTwo(rpNamesLast, L["Last_Name_TRP3"], L["Tooltip_RP_Last_Name_Desc"])

    local rpNamesColor = CreateCheckbox("rpNamesColor", L["RP_Name_Text_Color"], contentFrame)
    rpNamesColor:SetPoint("TOPLEFT", rpNames, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(rpNamesColor, L["Roleplay_Name_Text_Color"], L["Tooltip_Roleplay_Name_Text_Color_Desc"])

    rpNames:HookScript("OnClick", function(self)
        CheckAndToggleCheckboxes(self)
        BBF.AllNameChanges()
        BBF.HookTRP3Updates()
    end)

    rpNamesFirst:HookScript("OnClick", function(self)
        BBF.AllNameChanges()
    end)

    rpNamesLast:HookScript("OnClick", function(self)
        BBF.AllNameChanges()
    end)

    rpNamesColor:HookScript("OnClick", function(self)
        BBF.AllNameChanges()
    end)

    local rpNamesHealthbarColor = CreateCheckbox("rpNamesHealthbarColor", L["RP_Healthbar_Color"], contentFrame)
    rpNamesHealthbarColor:SetPoint("TOPLEFT", rpNamesColor, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(rpNamesHealthbarColor, L["Roleplay_Healthbar_Color"], L["Tooltip_Roleplay_Healthbar_Color_Desc"])

    rpNamesHealthbarColor:HookScript("OnClick", function(self)
        BBF.HookHealthbarColors()
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    local rpNamesFrameTextureColor = CreateCheckbox("rpNamesFrameTextureColor", L["RP_FrameTexture_Color"], contentFrame)
    rpNamesFrameTextureColor:SetPoint("TOPLEFT", rpNamesHealthbarColor, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(rpNamesFrameTextureColor, L["Roleplay_FrameTexture_Color"], L["Tooltip_RP_FrameTexture_Color_Desc"])

    rpNamesFrameTextureColor:HookScript("OnClick", function(self)
        BBF.HookFrameTextureColor()
        BBF.HookTRP3Updates()
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local showBlizzThreatMeter = CreateCheckbox("showBlizzThreatMeter", L["Show_Blizz_Threat_Meter"], contentFrame)
    showBlizzThreatMeter:SetPoint("TOPLEFT", rpNamesFrameTextureColor, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(showBlizzThreatMeter, L["Show_Blizz_Threat_Meter"], L["Tooltip_Show_Blizz_Threat_Meter_Desc"])
    showBlizzThreatMeter:HookScript("OnClick", function()
        BBF.ShowBlizzThreatMeter(true)
    end)

    local classicFramesIngameTextures = CreateCheckbox("classicFramesIngameTextures", L["Classic_Frames_Ingame_Textures"], contentFrame)
    classicFramesIngameTextures:SetPoint("TOPLEFT", showBlizzThreatMeter, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(classicFramesIngameTextures, L["Classic_Frames_Ingame_Textures"], L["Tooltip_Classic_Frames_Ingame_Textures_Desc"])
    classicFramesIngameTextures:HookScript("OnClick", function()
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    local fastLoot = CreateCheckbox("fastLoot", L["Fast_Loot"], contentFrame, nil, BBF.FastLoot)
    fastLoot:SetPoint("TOPLEFT", classicFramesIngameTextures, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(fastLoot, L["Fast_Loot"], L["Tooltip_Fast_Loot_Desc"])

    local uiWidgetPowerBarScale = CreateSlider(contentFrame, L["UIWidgetPowerBarFrame_Scale"], 0.4, 1.8, 0.01, "uiWidgetPowerBarScale")
    uiWidgetPowerBarScale:SetPoint("TOPLEFT", fastLoot, "BOTTOMLEFT", 5, -20)
    CreateTooltipTwo(uiWidgetPowerBarScale, L["UIWidgetPowerBarFrame_Scale"], L["Tooltip_UIWidgetPowerBar_Scale_Desc"])
end

local function guiImportAndExport()
    local guiImportAndExport = CreateFrame("Frame")
    guiImportAndExport.name = L["Module_Name_Import_Export"]
    guiImportAndExport.parent = BetterBlizzFrames.name
    --InterfaceOptions_AddCategory(guiImportAndExport)
    local guiImportSubcategory = Settings.RegisterCanvasLayoutSubcategory(BBF.category, guiImportAndExport, guiImportAndExport.name)
    CreateTitle(guiImportAndExport)

    local bgImg = guiImportAndExport:CreateTexture(nil, "BACKGROUND")
    bgImg:SetColorTexture(0, 0, 0, 0.4)
    bgImg:SetPoint("CENTER", guiImportAndExport, "CENTER", -8, 4)
    bgImg:SetSize(680, 610)

    local fullProfile = CreateImportExportUI(guiImportAndExport, L["Full_Profile"], BetterBlizzFramesDB, 20, -20, "fullProfile")

    local auraWhitelist = CreateImportExportUI(fullProfile, L["Aura_Whitelist"], BetterBlizzFramesDB.auraWhitelist, 0, -100, "auraWhitelist")
    local auraBlacklist = CreateImportExportUI(auraWhitelist, L["Aura_Blacklist"], BetterBlizzFramesDB.auraBlacklist, 210, 0, "auraBlacklist")

    -- local importPVPWhitelist = CreateFrame("Button", nil, guiImportAndExport, "UIPanelButtonTemplate")
    -- importPVPWhitelist:SetSize(150, 35)
    -- importPVPWhitelist:SetPoint("TOP", auraWhitelist, "BOTTOM", 0, -25)
    -- importPVPWhitelist:SetText(L["Import_PvP_Whitelist"])
    -- importPVPWhitelist:SetScript("OnClick", function()
    --     BBF.ShowPopup("BBF_CONFIRM_PVP_WHITELIST")
    -- end)
    -- local coloredText = L["Whitelist_Colors"]

    -- CreateTooltipTwo(importPVPWhitelist, L["Import_PvP_Whitelist"], string.format(L["Tooltip_Import_PvP_Whitelist_Desc"], coloredText))

    -- local importPVPBlacklist = CreateFrame("Button", nil, guiImportAndExport, "UIPanelButtonTemplate")
    -- importPVPBlacklist:SetSize(150, 35)
    -- importPVPBlacklist:SetPoint("TOP", auraBlacklist, "BOTTOM", 0, -25)
    -- importPVPBlacklist:SetText(L["Import_PvP_Blacklist"])
    -- importPVPBlacklist:SetScript("OnClick", function()
    --     BBF.ShowPopup("BBF_CONFIRM_PVP_BLACKLIST")
    -- end)
    -- CreateTooltipTwo(importPVPBlacklist, L["Import_PvP_Blacklist"], L["Tooltip_Import_PvP_Blacklist_Desc"])

end

local function guiCustomCode()
    local guiCustomCode = CreateFrame("Frame")
    guiCustomCode.name = L["Module_Name_Custom_Code"]
    guiCustomCode.parent = BetterBlizzFrames.name
    --InterfaceOptions_AddCategory(guiCustomCode)
    local guiCustomCodeSubCategory = Settings.RegisterCanvasLayoutSubcategory(BBF.category, guiCustomCode, guiCustomCode.name)
    BBF.guiCustomCode = guiCustomCode.name
    BBF.guiCustomCodeCategoryID = guiCustomCodeSubCategory:GetID()
    CreateTitle(guiCustomCode)

    local bgImg = guiCustomCode:CreateTexture(nil, "BACKGROUND")
    bgImg:SetColorTexture(0, 0, 0, 0.4)
    bgImg:SetPoint("CENTER", guiCustomCode, "CENTER", -8, 4)
    bgImg:SetSize(680, 610)

    local discordLinkEditBox = CreateFrame("EditBox", nil, guiCustomCode, "InputBoxTemplate")
    discordLinkEditBox:SetPoint("TOPLEFT", guiCustomCode, "TOPLEFT", 25, -45)
    discordLinkEditBox:SetSize(180, 20)
    discordLinkEditBox:SetAutoFocus(false)
    discordLinkEditBox:SetFontObject("ChatFontSmall")
    discordLinkEditBox:SetText(BBF.DISCORD_LINK)
    discordLinkEditBox:SetCursorPosition(0)
    discordLinkEditBox:ClearFocus()
    discordLinkEditBox:SetScript("OnEscapePressed", function(self)
        self:ClearFocus()
    end)

    discordLinkEditBox:SetScript("OnTextChanged", function(self)
        self:SetText(BBF.DISCORD_LINK)
    end)
    discordLinkEditBox:SetScript("OnCursorChanged", function() end)
    discordLinkEditBox:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
    discordLinkEditBox:SetScript("OnMouseUp", function(self)
        if not self:IsMouseOver() then
            self:ClearFocus()
        end
    end)

    local discordText = guiCustomCode:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    discordText:SetPoint("BOTTOM", discordLinkEditBox, "TOP", 18, 8)
    discordText:SetText(L["Discord_Text"])

    local joinDiscord = guiCustomCode:CreateTexture(nil, "ARTWORK")
    joinDiscord:SetTexture("Interface\\AddOns\\BetterBlizzFrames\\media\\logos\\discord.png")
    joinDiscord:SetSize(52, 52)
    joinDiscord:SetPoint("RIGHT", discordText, "LEFT", 0, 1)

    local boxOne = CreateFrame("EditBox", nil, guiCustomCode, "InputBoxTemplate")
    boxOne:SetPoint("LEFT", discordLinkEditBox, "RIGHT", 50, 0)
    boxOne:SetSize(180, 20)
    boxOne:SetAutoFocus(false)
    boxOne:SetFontObject("ChatFontSmall")
    boxOne:SetText(BBF.PATREON_LINK)
    boxOne:SetCursorPosition(0)
    boxOne:ClearFocus()
    boxOne:SetScript("OnEscapePressed", function(self)
        self:ClearFocus()
    end)

    boxOne:SetScript("OnTextChanged", function(self)
        self:SetText(BBF.PATREON_LINK)
    end)
    boxOne:SetScript("OnCursorChanged", function() end)
    boxOne:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
    boxOne:SetScript("OnMouseUp", function(self)
        if not self:IsMouseOver() then
            self:ClearFocus()
        end
    end)

    local boxOneTex = guiCustomCode:CreateTexture(nil, "ARTWORK")
    boxOneTex:SetTexture("Interface\\AddOns\\BetterBlizzFrames\\media\\logos\\patreon.png")
    boxOneTex:SetSize(58, 58)
    boxOneTex:SetPoint("BOTTOMLEFT", boxOne, "TOPLEFT", 3, -2)

    local patText = guiCustomCode:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
    patText:SetPoint("LEFT", boxOneTex, "RIGHT", 14, -1)
    patText:SetText("Patreon")

    local boxTwo = CreateFrame("EditBox", nil, guiCustomCode, "InputBoxTemplate")
    boxTwo:SetPoint("LEFT", boxOne, "RIGHT", 35, 0)
    boxTwo:SetSize(180, 20)
    boxTwo:SetAutoFocus(false)
    boxTwo:SetFontObject("ChatFontSmall")
    boxTwo:SetText(BBF.PAYPAL_LINK)
    boxTwo:SetCursorPosition(0)
    boxTwo:ClearFocus()
    boxTwo:SetScript("OnEscapePressed", function(self)
        self:ClearFocus()
    end)
    boxTwo:SetScript("OnTextChanged", function(self)
        self:SetText(BBF.PAYPAL_LINK)
    end)
    boxTwo:SetScript("OnCursorChanged", function() end)
    boxTwo:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
    boxTwo:SetScript("OnMouseUp", function(self)
        if not self:IsMouseOver() then
            self:ClearFocus()
        end
    end)

    local boxTwoTex = guiCustomCode:CreateTexture(nil, "ARTWORK")
    boxTwoTex:SetTexture("Interface\\AddOns\\BetterBlizzFrames\\media\\logos\\paypal.png")
    boxTwoTex:SetSize(58, 58)
    boxTwoTex:SetPoint("BOTTOMLEFT", boxTwo, "TOPLEFT", 3, -2)

    local palText = guiCustomCode:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
    palText:SetPoint("LEFT", boxTwoTex, "RIGHT", 14, -1)
    palText:SetText("Paypal")

    local FAIAP = BBF.indent

    -- Syntax highlighting
    local colorTable = {
        [FAIAP.tokens.TOKEN_SPECIAL] = "|c00F1D710",
        [FAIAP.tokens.TOKEN_KEYWORD] = "|c00BD6CCC",
        [FAIAP.tokens.TOKEN_COMMENT_SHORT] = "|c00999999",
        [FAIAP.tokens.TOKEN_COMMENT_LONG] = "|c00999999",
        [FAIAP.tokens.TOKEN_STRING] = "|c00E2A085",
        [FAIAP.tokens.TOKEN_NUMBER] = "|c00B1FF87",
        [FAIAP.tokens.TOKEN_ASSIGNMENT] = "|c0055ff88",
        [FAIAP.tokens.TOKEN_WOW_API] = "|c00ff8000",
        [FAIAP.tokens.TOKEN_WOW_EVENTS] = "|c004ec9b0",
        [0] = "|r",  -- Reset color
    }

    local scrollFrame = CreateFrame("ScrollFrame", nil, guiCustomCode, "UIPanelScrollFrameTemplate")
    scrollFrame:SetPoint("TOP", guiCustomCode, "TOP", -10, -110)
    scrollFrame:SetSize(620, 440)

    local customCodeText = guiCustomCode:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
    customCodeText:SetPoint("BOTTOM", scrollFrame, "TOP", 0, 5)
    customCodeText:SetText(L["Custom_Code_Text"])

    local codeEditBox = CreateFrame("EditBox", nil, scrollFrame)
    codeEditBox:SetMultiLine(true)
    codeEditBox:SetFontObject("ChatFontSmall")
    codeEditBox:SetSize(600, 370)
    codeEditBox:SetAutoFocus(false)
    codeEditBox:SetCursorPosition(0)
    codeEditBox:SetText(BetterBlizzFramesDB.customCode or "")
    codeEditBox:ClearFocus()
    scrollFrame:SetScrollChild(codeEditBox)


    local bg = scrollFrame:CreateTexture(nil, "BACKGROUND")
    bg:SetColorTexture(0, 0, 0, 0.6)
    bg:SetAllPoints(scrollFrame)

    -- Add a static custom border around the scroll frame
    local border = CreateFrame("Frame", nil, scrollFrame, BackdropTemplateMixin and "BackdropTemplate")
    border:SetPoint("TOPLEFT", scrollFrame, -2, 2)
    border:SetPoint("BOTTOMRIGHT", scrollFrame, 2, -2)
    border:SetBackdrop({
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 14,
    })
    border:SetBackdropBorderColor(0.8, 0.8, 0.8, 1)
    codeEditBox:SetTextInsets(6, 10, 4, 10)

    scrollFrame:EnableMouse(true)
    scrollFrame:SetScript("OnMouseDown", function()
        codeEditBox:SetFocus()
    end)

    -- Track changes to detect unsaved edits
    local unsavedChanges = false
    codeEditBox:SetScript("OnTextChanged", function(self, userInput)
        if userInput then
            -- Compare current text with saved code
            local currentText = self:GetText()
            if currentText ~= BetterBlizzFramesDB.customCode then
                unsavedChanges = true
            else
                unsavedChanges = false
            end
        end
    end)

    -- Enable syntax highlighting and indentation with FAIAP
    FAIAP.enable(codeEditBox, colorTable, 4)

    local customCodeSaved = L["Print_Custom_Code_Saved"]

    local saveButton = CreateFrame("Button", nil, guiCustomCode, "UIPanelButtonTemplate")
    saveButton:SetSize(120, 30)
    saveButton:SetPoint("TOP", scrollFrame, "BOTTOM", 0, -10)
    saveButton:SetText(L["Save"])
    saveButton:SetScript("OnClick", function()
        BetterBlizzFramesDB.customCode = codeEditBox:GetText()
        unsavedChanges = false
        BBF.Print(customCodeSaved)
    end)

    -- Flag to prevent double triggering of the prompt
    local promptShown = false

    local function showSavePrompt()
        if unsavedChanges and not promptShown then
            promptShown = true
            BBF.ShowPopup("UNSAVED_CHANGES_PROMPT")
        end
    end

    -- Prevent the EditBox from clearing focus with ESC if there are unsaved changes
    codeEditBox:SetScript("OnEscapePressed", function(self)
        if unsavedChanges then
            showSavePrompt()
        else
            self:ClearFocus()
        end
    end)

    BBF.popupBuilders["UNSAVED_CHANGES_PROMPT"] = function() return {
        text = L["Dialog_Unsaved_Changes"],
        buttons = {
            {
                text = L["Yes"],
                onClick = function()
                    BetterBlizzFramesDB.customCode = codeEditBox:GetText()
                    unsavedChanges = false
                    codeEditBox:ClearFocus()
                    BBF.Print(customCodeSaved)
                    if BetterBlizzFramesDB.reopenOptions then
                        ReloadUI()
                    end
                end,
            },
            { text = L["No"] },
        },
        OnCancel = function()
            unsavedChanges = false
            codeEditBox:ClearFocus()
            if BetterBlizzFramesDB.reopenOptions then
                ReloadUI()
            end
        end,
    } end

    local reloadUiButton = CreateFrame("Button", nil, guiCustomCode, "UIPanelButtonTemplate")
    reloadUiButton:SetText(L["Reload_UI"])
    reloadUiButton:SetWidth(85)
    reloadUiButton:SetPoint("TOP", guiCustomCode, "BOTTOMRIGHT", -140, -9)
    reloadUiButton:SetScript("OnClick", function()
        if unsavedChanges then
            showSavePrompt()
            BetterBlizzFramesDB.reopenOptions = true
            return
        end
        BetterBlizzFramesDB.reopenOptions = true
        ReloadUI()
    end)
end

local function guiSupport()
    local guiSupport = CreateFrame("Frame")
    guiSupport.name = "|A:GarrisonTroops-Health:10:10|a " .. L["Module_Name_Support"]
    guiSupport.parent = BetterBlizzFrames.name
    --InterfaceOptions_AddCategory(guiSupport)
    local guiSupportCategory = Settings.RegisterCanvasLayoutSubcategory(BBF.category, guiSupport, guiSupport.name)
    BBF.guiSupport = guiSupport.name
    BBF.category.guiSupportCategory = guiSupportCategory.ID
    CreateTitle(guiSupport)

    local bgImg = guiSupport:CreateTexture(nil, "BACKGROUND")
    bgImg:SetColorTexture(0, 0, 0, 0.4)
    bgImg:SetPoint("CENTER", guiSupport, "CENTER", -8, 4)
    bgImg:SetSize(680, 610)

    local discordLinkEditBox = CreateFrame("EditBox", nil, guiSupport, "InputBoxTemplate")
    discordLinkEditBox:SetPoint("TOP", guiSupport, "TOP", 0, -170)
    discordLinkEditBox:SetSize(180, 20)
    discordLinkEditBox:SetAutoFocus(false)
    discordLinkEditBox:SetFontObject("ChatFontNormal")
    discordLinkEditBox:SetText(BBF.DISCORD_LINK)
    discordLinkEditBox:SetCursorPosition(0) -- Places cursor at start of the text
    discordLinkEditBox:ClearFocus() -- Removes focus from the EditBox
    discordLinkEditBox:SetScript("OnEscapePressed", function(self)
        self:ClearFocus() -- Allows user to press escape to unfocus the EditBox
    end)

    -- Make the EditBox text selectable and readonly
    discordLinkEditBox:SetScript("OnTextChanged", function(self)
        self:SetText(BBF.DISCORD_LINK)
    end)
    --discordLinkEditBox:HighlightText() -- Highlights the text for easy copying
    discordLinkEditBox:SetScript("OnCursorChanged", function() end) -- Prevents cursor changes
    discordLinkEditBox:SetScript("OnEditFocusGained", function(self) self:HighlightText() end) -- Re-highlights text when focused
    discordLinkEditBox:SetScript("OnMouseUp", function(self)
        if not self:IsMouseOver() then
            self:ClearFocus()
        end
    end)

    local discordText = guiSupport:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    discordText:SetPoint("BOTTOM", discordLinkEditBox, "TOP", 18, 8)
    discordText:SetText(L["Discord_Text"])

    local joinDiscord = guiSupport:CreateTexture(nil, "ARTWORK")
    joinDiscord:SetTexture("Interface\\AddOns\\BetterBlizzFrames\\media\\logos\\discord.png")
    joinDiscord:SetSize(52, 52)
    joinDiscord:SetPoint("RIGHT", discordText, "LEFT", 0, 1)

    local supportText = guiSupport:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    supportText:SetPoint("TOP", guiSupport, "TOP", 0, -230)
    supportText:SetText("|A:GarrisonTroops-Health:10:10|a " .. L["Support_Text"])

    local boxOne = CreateFrame("EditBox", nil, guiSupport, "InputBoxTemplate")
    boxOne:SetPoint("TOP", guiSupport, "TOP", -110, -360)
    boxOne:SetSize(180, 20)
    boxOne:SetAutoFocus(false)
    boxOne:SetFontObject("ChatFontNormal")
    boxOne:SetText(BBF.PATREON_LINK)
    boxOne:SetCursorPosition(0) -- Places cursor at start of the text
    boxOne:ClearFocus() -- Removes focus from the EditBox
    boxOne:SetScript("OnEscapePressed", function(self)
        self:ClearFocus() -- Allows user to press escape to unfocus the EditBox
    end)

    -- Make the EditBox text selectable and readonly
    boxOne:SetScript("OnTextChanged", function(self)
        self:SetText(BBF.PATREON_LINK)
    end)
    --boxOne:HighlightText() -- Highlights the text for easy copying
    boxOne:SetScript("OnCursorChanged", function() end) -- Prevents cursor changes
    boxOne:SetScript("OnEditFocusGained", function(self) self:HighlightText() end) -- Re-highlights text when focused
    boxOne:SetScript("OnMouseUp", function(self)
        if not self:IsMouseOver() then
            self:ClearFocus()
        end
    end)

    local boxOneTex = guiSupport:CreateTexture(nil, "ARTWORK")
    boxOneTex:SetTexture("Interface\\AddOns\\BetterBlizzFrames\\media\\logos\\patreon.png")
    boxOneTex:SetSize(58, 58)
    boxOneTex:SetPoint("BOTTOM", boxOne, "TOP", 0, 1)

    local boxTwo = CreateFrame("EditBox", nil, guiSupport, "InputBoxTemplate")
    boxTwo:SetPoint("TOP", guiSupport, "TOP", 110, -360)
    boxTwo:SetSize(180, 20)
    boxTwo:SetAutoFocus(false)
    boxTwo:SetFontObject("ChatFontNormal")
    boxTwo:SetText(BBF.PAYPAL_LINK)
    boxTwo:SetCursorPosition(0) -- Places cursor at start of the text
    boxTwo:ClearFocus() -- Removes focus from the EditBox
    boxTwo:SetScript("OnEscapePressed", function(self)
        self:ClearFocus() -- Allows user to press escape to unfocus the EditBox
    end)

    -- Make the EditBox text selectable and readonly
    boxTwo:SetScript("OnTextChanged", function(self)
        self:SetText(BBF.PAYPAL_LINK)
    end)
    --boxTwo:HighlightText() -- Highlights the text for easy copying
    boxTwo:SetScript("OnCursorChanged", function() end) -- Prevents cursor changes
    boxTwo:SetScript("OnEditFocusGained", function(self) self:HighlightText() end) -- Re-highlights text when focused
    boxTwo:SetScript("OnMouseUp", function(self)
        if not self:IsMouseOver() then
            self:ClearFocus()
        end
    end)

    local boxTwoTex = guiSupport:CreateTexture(nil, "ARTWORK")
    boxTwoTex:SetTexture("Interface\\AddOns\\BetterBlizzFrames\\media\\logos\\paypal.png")
    boxTwoTex:SetSize(58, 58)
    boxTwoTex:SetPoint("BOTTOM", boxTwo, "TOP", 0, 1)
end

------------------------------------------------------------
-- GUI Setup
------------------------------------------------------------
local function CombatOnGUICreation()
    if InCombatLockdown() then
        BBF.Print(L["Print_Waiting_For_Combat"])
        if not BBF.waitingCombat then
            local f = CreateFrame("Frame")
            f:RegisterEvent("PLAYER_REGEN_ENABLED")
            f:SetScript("OnEvent", function(self)
                self:UnregisterEvent("PLAYER_REGEN_ENABLED")
                BBF.LoadGUI()
            end)
            BBF.waitingCombat = true
        end
        return true
    end
end

function BBF.InitializeOptions()
    if not BetterBlizzFrames then
        BetterBlizzFrames = CreateFrame("Frame")
        BetterBlizzFrames.name = "Better|cff00c0ffBlizz|rFrames |A:gmchat-icon-blizz:16:16|a"
        --InterfaceOptions_AddCategory(BetterBlizzFrames)
        BBF.category = Settings.RegisterCanvasLayoutCategory(BetterBlizzFrames, BetterBlizzFrames.name)
        Settings.RegisterAddOnCategory(BBF.category)

        local titleText = BetterBlizzFrames:CreateFontString(nil, "OVERLAY", "GameFont_Gigantic")
        titleText:SetPoint("CENTER", BetterBlizzFrames, "CENTER", -15, 33)
        titleText:SetText("|A:gmchat-icon-blizz:16:16|a Better|cff00c0ffBlizz|rFrames")
        BetterBlizzFrames.titleText = titleText

        local loadGUI = CreateFrame("Button", nil, BetterBlizzFrames, "UIPanelButtonTemplate")
        loadGUI:SetText(L["Load_Settings"])
        loadGUI:SetWidth(100)
        loadGUI:SetPoint("CENTER", BetterBlizzFrames, "CENTER", -18, 6)
        BetterBlizzFrames.loadGUI = loadGUI
        loadGUI:SetScript("OnClick", function(self)
            if CombatOnGUICreation() then return end
            titleText:Hide()
            self:Hide()
            BBF.LoadGUI()
        end)
    end
end

function BBF.LoadGUI()
    -- First time opening settings
    if BetterBlizzFramesDB.hasNotOpenedSettings then
        BBF.CreateIntroMessageWindow()
        BetterBlizzFramesDB.hasNotOpenedSettings = nil
        return
    end

    if CombatOnGUICreation() then return end

    if BetterBlizzFrames.guiLoaded then
        Settings.OpenToCategory(BBF.category:GetID())
        return
    end

    guiGeneralTab()
    guiForever()
    guiPositionAndScale()
    guiFrameAuras()
    guiFrameLook()
    guiCastbars()
    guiImportAndExport()
    guiMisc()
    --guiChatFrame()
    guiCustomCode()
    guiSupport()
    BetterBlizzFrames.guiLoaded = true
    BBF.ApplyGuiFont()

    if SettingsPanel:IsShown() then
        SettingsPanel:Hide()
    end
    Settings.OpenToCategory(BBF.category:GetID())
    Settings.OpenToCategory(BBF.guiCustomCodeCategoryID)
    Settings.OpenToCategory(BBF.category:GetID())
end


function BBF.CreateIntroMessageWindow()
    if BBF.IntroMessageWindow then
        BBF.IntroMessageWindow:ClearAllPoints()
        if BBP and BBP.IntroMessageWindow and BBP.IntroMessageWindow:IsShown() then
            BBP.IntroMessageWindow:ClearAllPoints()
            BBP.IntroMessageWindow:SetPoint("CENTER", UIParent, "CENTER", 240, 45)
            BBF.IntroMessageWindow:SetPoint("CENTER", UIParent, "CENTER", -240, 45)
        else
            BBF.IntroMessageWindow:SetPoint("CENTER", UIParent, "CENTER", 0, 45)
        end
        BBF.IntroMessageWindow:SetScale(1 / UIParent:GetEffectiveScale())
        BBF.IntroMessageWindow:Show()
        return
    end

    BBF.IntroMessageWindow = CreateFrame("Frame", "BBFIntro", UIParent, "PortraitFrameTemplate")
    BBF.IntroMessageWindow:SetSize(470, 550)
    BBF.IntroMessageWindow:SetScale(1 / UIParent:GetEffectiveScale())
    BBF.IntroMessageWindow.Bg:SetDesaturated(true)
    BBF.IntroMessageWindow.Bg:SetVertexColor(0.5,0.5,0.5, 0.98)
    if BBP and BBP.IntroMessageWindow and BBP.IntroMessageWindow:IsShown() then
        BBP.IntroMessageWindow:SetPoint("CENTER", UIParent, "CENTER", 240, 45)
        BBF.IntroMessageWindow:SetPoint("CENTER", UIParent, "CENTER", -240, 45)
    else
        BBF.IntroMessageWindow:SetPoint("CENTER", UIParent, "CENTER", 0, 45)
    end
    BBF.IntroMessageWindow:SetMovable(true)
    BBF.IntroMessageWindow:EnableMouse(true)
    BBF.IntroMessageWindow:RegisterForDrag("LeftButton")
    BBF.IntroMessageWindow:SetScript("OnDragStart", BBF.IntroMessageWindow.StartMoving)
    BBF.IntroMessageWindow:SetScript("OnDragStop", BBF.IntroMessageWindow.StopMovingOrSizing)
    BBF.IntroMessageWindow:SetTitle("Better|cff00c0ffBlizz|rFrames "..BBF.VersionNumber)
    BBF.IntroMessageWindow:SetFrameStrata("HIGH")
    BBF.IntroMessageWindow:SetFrameLevel(550)

    -- Add background texture
    BBF.IntroMessageWindow.textureTest = BBF.IntroMessageWindow:CreateTexture(nil, "BACKGROUND")
    BBF.IntroMessageWindow.textureTest:SetAtlas("communities-widebackground")
    BBF.IntroMessageWindow.textureTest:SetSize(465, 150)
    BBF.IntroMessageWindow.textureTest:SetPoint("TOP", BBF.IntroMessageWindow, "TOP", 0, -15)

    -- Create a mask texture
    local maskTexture = BBF.IntroMessageWindow:CreateMaskTexture()
    maskTexture:SetAtlas("Azerite-CenterBG-ChannelGlowBar-FillingMask")
    maskTexture:SetSize(665, 300)
    maskTexture:SetPoint("CENTER", BBF.IntroMessageWindow.textureTest, "CENTER", 0, 50)
    BBF.IntroMessageWindow.textureTest:AddMaskTexture(maskTexture)

    BBF.IntroMessageWindow:SetPortraitToAsset(135724)

    local welcomeText = BBF.IntroMessageWindow:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge2")
    welcomeText:SetPoint("TOP", BBF.IntroMessageWindow, "TOP", 0, -45)
    welcomeText:SetText(L["Welcome_Text"])
    welcomeText:SetJustifyH("CENTER")

    local description1 = BBF.IntroMessageWindow:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    description1:SetPoint("TOP", welcomeText, "BOTTOM", 0, -10)
    local starterProfileText = "|A:newplayerchat-chaticon-newcomer:16:16|a |cff32cd32" .. L["Label_Starter_Profile"] .. "|r"
    description1:SetText(string.format(L["Welcome_Description"], starterProfileText))
    description1:SetJustifyH("CENTER")
    description1:SetWidth(410)

    local btnWidth, btnHeight, btnGap = 150, 30, -3

    local function ShowProfileConfirmation(profileName, class, profileFunction, additionalNote)
        local noteText = additionalNote or ""
        local color = CLASS_COLORS[class] or "|cffffffff"
        local icon = CLASS_ICONS[class] or "groupfinder-icon-role-leader"
        local iconSize = (class == "FOREVER" or class == "CLASSIC") and 28 or 16
        local profileText = string.format("|A:%s:%d:%d|a %s%s|r", icon, iconSize, iconSize, color, string.format(L["Profile_Label"], profileName))
        local confirmationText = string.format(L["Profile_Confirmation_Text_Intro"], profileText, noteText)
        BBF.ShowPopup("BBF_CONFIRM_PROFILE", { text = confirmationText, func = profileFunction })
    end

    local starterButton = CreateClassButton(BBF.IntroMessageWindow, "STARTER", L["Starter"], nil, function()
        ShowProfileConfirmation(L["Starter"], "STARTER", function() BBF.ApplyProfile("Starter") end)
    end)
    starterButton:SetPoint("TOP", description1, "BOTTOM", -75, -20)

    local bodifyButton = CreateClassButton(BBF.IntroMessageWindow, "MAGE", "Bodify", "bodify", function()
        ShowProfileConfirmation("Bodify", "MAGE", function() BBF.ApplyProfile("Bodify") end)
    end)
    bodifyButton:SetPoint("TOP", description1, "BOTTOM", 75, -20)

    local classicButton = CreateClassButton(BBF.IntroMessageWindow, "CLASSIC", "Classic", nil, function()
        ShowProfileConfirmation("Classic", "CLASSIC", function() BBF.ApplyProfile("Classic") end)
    end)
    classicButton:SetPoint("TOP", starterButton, "BOTTOM", 0, btnGap)

    local foreverButton = CreateClassButton(BBF.IntroMessageWindow, "FOREVER", "Forever", nil, function()
        ShowProfileConfirmation("Forever", "FOREVER", function() BBF.ApplyProfile("Forever") end)
    end)
    foreverButton:SetPoint("TOP", bodifyButton, "BOTTOM", 0, btnGap)

    local orText = BBF.IntroMessageWindow:CreateFontString(nil, "OVERLAY", "GameFontNormalMed2")
    orText:SetPoint("CENTER", classicButton, "BOTTOMRIGHT", 0, -20)
    orText:SetText(L["OR"])
    orText:SetJustifyH("CENTER")

    local W = BBF.IntroMessageWindow
    local sections = {
        { text = L["Profile_Forever"], tip = L["Tooltip_Profile_Forever"], scale = 0.95, width = 120, columns = 3, profiles = {} },
        { text = L["Profile_Retail"], tip = L["Tooltip_Profile_Retail"], scale = 0.65, width = 110, columns = 4, profiles = {} },
    }
    for _, profile in ipairs(BBF.ProfileData) do
        if not profile.core then
            table.insert(profile.forever and sections[1].profiles or sections[2].profiles, profile)
        end
    end

    local anchor, anchorX = orText, 0
    local lastCol1Button
    for i, section in ipairs(sections) do
        local header = W:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        header:SetFont(GameFontNormal:GetFont(), 13, "OUTLINE")
        header:SetText(section.text)
        header:SetPoint("TOP", anchor, "BOTTOM", anchorX, i == 1 and -10 or -8)
        local line = W:CreateTexture(nil, "ARTWORK")
        line:SetAtlas("Headhunter_LineHeader")
        line:SetSize(120, 1)
        line:SetPoint("TOP", header, "BOTTOM", 0, -2)
        local hover = CreateFrame("Frame", nil, W)
        hover:SetAllPoints(header)
        hover:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:AddLine(section.text, NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b)
            GameTooltip:AddLine(section.tip, 1, 1, 1, true)
            GameTooltip:Show()
        end)
        hover:SetScript("OnLeave", GameTooltip_Hide)
        local colStep = section.width + 1

        local columnAnchors = {}
        for index, profile in ipairs(section.profiles) do
            local button = CreateClassButton(BBF.IntroMessageWindow, profile.class, profile.name, profile.twitchName, function()
                ShowProfileConfirmation((profile.name == "Starter" and L["Starter"] or profile.name), profile.class, function() BBF.ApplyProfile(profile.name) end)
            end, profile.youtubeName)
            button:SetSize(section.width, 25)
            button:SetScale(section.scale)
            local col = (index - 1) % section.columns + 1
            if columnAnchors[col] then
                button:SetPoint("TOP", columnAnchors[col], "BOTTOM", 0, -1)
            else
                button:SetPoint("TOP", line, "BOTTOM", (col - (section.columns + 1) / 2) * colStep, -6)
            end
            columnAnchors[col] = button
            if col == 1 then
                lastCol1Button = button
            end
        end
        anchor, anchorX = lastCol1Button, (section.columns - 1) / 2 * colStep * section.scale
    end

    local orText2 = BBF.IntroMessageWindow:CreateFontString(nil, "OVERLAY", "GameFontNormalMed2")
    orText2:SetPoint("CENTER", lastCol1Button, "BOTTOM", anchorX, -20)
    orText2:SetText(L["OR"])
    orText2:SetJustifyH("CENTER")

    local buttonLast = CreateFrame("Button", nil, BBF.IntroMessageWindow, "GameMenuButtonTemplate")
    buttonLast:SetSize(btnWidth, btnHeight)
    buttonLast:SetText(L["Exit_No_Profile"])
    buttonLast:SetPoint("TOP", lastCol1Button, "BOTTOM", anchorX, -40)
    buttonLast:SetNormalFontObject("GameFontNormal")
    buttonLast:SetHighlightFontObject("GameFontHighlight")
    buttonLast:SetScript("OnClick", function()
        BBF.IntroMessageWindow:Hide()
        if not BetterBlizzFrames.guiLoaded then
            BBF.LoadGUI()
        else
            Settings.OpenToCategory(BBF.category:GetID())
        end
    end)
    CreateTooltipTwo(buttonLast, L["Exit_No_Profile"], L["Tooltip_Exit_No_Profile"], nil, "ANCHOR_TOP")
    local f,s,o = buttonLast.Text:GetFont()
    buttonLast.Text:SetFont(f,s,"OUTLINE")

    BBF.IntroMessageWindow.CloseButton:HookScript("OnClick", function()
        if not BetterBlizzFrames.guiLoaded then
            BBF.LoadGUI()
        else
            Settings.OpenToCategory(BBF.category:GetID())
        end
    end)

    W:SetSize(470, 422 + math.ceil(#sections[1].profiles / 3) * 24.7 + math.ceil(#sections[2].profiles / 4) * 16.9)
end