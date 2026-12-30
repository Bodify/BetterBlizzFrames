BetterBlizzFrames = nil
local L = BBF.L
--local anchorPoints = {"CENTER", "TOPLEFT", "TOP", "TOPRIGHT", "LEFT", "RIGHT", "BOTTOMLEFT", "BOTTOM", "BOTTOMRIGHT"}
local anchorPoints = {"CENTER", "TOP", "LEFT", "RIGHT", "BOTTOM"}
local anchorPoints2 = {"TOP", "LEFT", "RIGHT", "BOTTOM"}
local pixelsBetweenBoxes = 6
local pixelsOnFirstBox = -1
local sliderUnderBoxX = 12
local sliderUnderBoxY = -10
local sliderUnderBox = "12, -10"
local editModeIntroduced = BBF.isMoP or BBF.isTBC or BBF.isEra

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

local playerClass = UnitClassBase("player")
local playerClassResourceScale = "classResource" .. playerClass .. "Scale"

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

BBF.partyPointerTargetIconReplacement = "Interface\\AddOns\\BetterBlizzFrames\\media\\blizzTex\\UI-QuestPoiImportant-QuestBang.png"
BBF.squareGreenGlow = "Interface\\AddOns\\BetterBlizzFrames\\media\\blizzTex\\newplayertutorial-drag-slotgreen.png"
BBF.squareBlueGlow = "Interface\\AddOns\\BetterBlizzFrames\\media\\blizzTex\\newplayertutorial-drag-slotblue.png"
BBF.PandemicIcon = "Interface\\AddOns\\BetterBlizzFrames\\media\\blizzTex\\ElementalStorm-Boss-Air.png"
BBF.ImportantIcon = "Interface\\AddOns\\BetterBlizzFrames\\media\\blizzTex\\UI-QuestPoiImportant-QuestBang.png"
BBF.OwnAuraIcon = "Interface\\AddOns\\BetterBlizzFrames\\media\\blizzTex\\UI-HUD-UnitFrame-Player-Group-FriendOnlineIcon.png"
BBF.EnlargedIcon = "Interface\\AddOns\\BetterBlizzFrames\\media\\blizzTex\\UI-HUD-Minimap-Zoom-In.png"
BBF.CompactIcon = "Interface\\AddOns\\BetterBlizzFrames\\media\\blizzTex\\UI-HUD-Minimap-Zoom-Out.png"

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

local function RecolorEntireAuraWhitelist(r, g, b, a)
    if type(BetterBlizzFramesDB) ~= "table" then return false end
    local wl = BetterBlizzFramesDB.auraWhitelist
    if type(wl) ~= "table" then return false end

    for _, entry in pairs(wl) do
        if type(entry) == "table" then
            local c = entry.color
            if type(c) == "table" then
                if c[1] or c.r then
                    c[1], c[2], c[3], c[4] = r, g, b, a
                    c.r, c.g, c.b, c.a = nil, nil, nil, nil
                else
                    entry.color = { r, g, b, a }
                end
            else
                entry.color = { r, g, b, a }
            end
        end
    end

    if BBF and BBF["auraWhitelistRefresh"] then
        BBF["auraWhitelistRefresh"]()
    end

    return true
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

BBF.popupBuilders["BBF_TOT_MESSAGE"] = function()
    return {
        text = L["Popup_Tot_Message_Text"],
        buttons = {
            { text = L["Yes"] },
            {
                text = L["No"],
                onClick = function()
                    BetterBlizzFramesDB.targetToTXPos = 0
                    BBF.targetToTXPos:SetValue(0)
                    BetterBlizzFramesDB.focusToTXPos = 0
                    BBF.focusToTXPos:SetValue(0)
                    BetterBlizzFramesDB.targetToTYPos = 0
                    BBF.targetToTYPos:SetValue(0)
                    BetterBlizzFramesDB.focusToTYPos = 0
                    BBF.focusToTYPos:SetValue(0)
                    BBF.MoveToTFrames()
                end,
            },
        },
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
                    local importString = BBF.isTBC and "!BBFvEvqOnvwuu7uNYfRWOttLbuSFLsTdmslIv3iM202yYm1AiP0Ile6RjVK)R5L))77)sA70QmkI1foBk6IQ4g3426mqhXfoGicZSki4obhgCwQl6QQWmo37)NwRMM(JRsiVZ9(E3Z9EU3BAOJizyA21ID0NpAelwb(cXT0CvjUf)YCljtLJNz8KPTL2QVVHgBOXfefCSvAMLE8dkYC0NdFZFoA5VyHOCMYymMkt5TpE5V0dz5Mie45qVVgH4ekfxM1iUvPIslUInHqk0Z4dVXyH)NE6P3TTTTfl8Bo5jhh)YAM37RHLUiA(F3VjNPfw5mga)0mq7w6Iq4tqx7xpmtxuXpKRrQPez1wCx3QEJHpbCGvrWtKYrjS0vD(bw9jHXJF2aIsclUrktbxMjONWtcdYF1pWDekH2WoRrsEgEbhTW2kiRrBHHkrxAeURwWKgJP8JB6WHkHO8T)V21UmqZAOry2f9Glz)irtPC481ZgnUMxNDry(BIWECktwg7PmsjYzwD8o)nHq3brPgSeZTEESHUdKyA0G7MGRsZ3qaUbNMyA4Q3J4JDnIj3icN5QngtOnfFW9Rhlvm5Q3dooJCB)2YmgrK22zQj2JZGwFj5(9erI5yIcqcpHYwZtxxeERVeoNJ37dPoPeZvzLRBkb4Co(Koft6JHi)f)cbSUxkdY96J9kQeQCRbb8vHHF7NPc(4fCu2L4uClSYhKzOrW1OuWLJWsNxYCnRjtDTPHU3oXQEkjmhSfy7E7HEkcDLptzBONcDTdQmRpvAgQysypfxvZlPRDaD1ShZNqXD5wP5uQ70cRANT7Qziw)elfHRC5Q8CLrswoELmvS(9ZuXc)6)9)i7qp8hlU4V)(3)(gHFiSFSJD5u0DfuSGgatB6xyyYkWSeOEm9Ax3wB60MT3jL13zqiBVt4sl7tbmHLrQIookQkUoQBV0YWKESxRBSWpflTsKvuhH3KndD1c1dFWs2Pz1LuPRwg5rejMK5iYyevO41krnYJGo7OUQ7rC6hsiB(t7COFiCFAeWcXXcdSjq6Gfd3)IT3grj7Ush76Vnq7TDJLO7YRzJSORUwr2nwcM9N8UJ1hWCQI4aqblW7anempmfR7oqOMhg(UVDtPf83H5UoPb6dNwNJY7RnIyZ1mZDDO7o9RJNIZD8gsOvI8C3kYMU7S8Mmv5w0T)vLRAsYTGHPzMpUcfhLvYwv1BC4vbE5r9M3q9uRVjNOjWzAIAWMKRzsr9vuEMMG4Hi6ikxAmGDbHfBtNdfpeCekfF3HOjqPWvzc(bDKLGlqYtvmUYw4wOMC8fwgo0q0JWRJhUTt2IFKi(tXFOHgOpkL0Yg1Urv4OB7c(zLb6RCtRr9qp0JyL(YGnUqEbz9Kf3IM39Sm02kK33ZPu2fTYqUFeuiuWyWSzr5qL0EBRSEAVQ4hc3Hxn(GsEbUfMmmonYAC1m18sd3bm)vOsMwQjK5Vc09d8f0Zymkxy5wtOD)a4S7BuVPAQ8U5fbxgC29b7LSO8bde6E3hC(349oSWrBLy6GBwE(3ajEB959eVfM921q7CBy6C0rgb6LPZbrEbbDhvvih5fW(7LYoHgtGAlSWrJlwf1w5YYZRquB2eWkMV)EH5MWR2RIcoUuw8JvnBX7AUjGj3z9retUtOvGuZr5ICw15(7Tc68uFJKCCBguA8H92RUkrNFcxVf3J(bcQshtO078yOHX9C)S)VhLEhmZQEnm7xAZY7nw1BTz3anDMvVm93Qgzgh(ZyfvSXmfAUe3C4)d!BBF" or "!BBFvM1ASrX1vygBk9MqufP8qJviIjfcGuObxPyAfkfZ6Nly7ixVogvlHexVZD39INDMH7mZA2excXHeQQscrOuPsKijevbsrPcJbbLiJ5rmeOriTcPO0evsATajesasM)08dA65CNDxVWYSZg(LXZ35Epp)oNZ1klVjDQl9p(NiV8o7RjtAAM9J)cuxpbBfoAT7rf6CQ5imtdQijtFl9e3YWsSXAJ241BOH1pRznROnE71TUTa)qT7LN22s4snD3YVGRdhNQspFCF5QXUUchJMvcTiMX5mtxTo4MjDYn7TK7NGh2)EEZtdodLAZnhuyusvLrnaPVsl8mCtMwSuCMHErbk72li4OgURbeBmF8ABIAyeMqURHyCuurxqmBUG7IQzpmDwABxULzysdYQQCM)fi)5YlESuSWVuugYF44GyIOmHf3jDqodaf5ITdaNUBUbegq1RnHLJBGcCX2vRjswqI9UbtxMidZK5JvP2IEyaa5vXR3EEDt5MAX8STfmhNQXIF1Jt22T9pEt44PUSqfzB3gm4l3MVHF5cQsnxjMRfeCBYZyiQyq4uiF9BlJeTAkOq(gehscAVGwvrIV(Tvv2xRsB6fnzM6qkgCaowgzqfuE37RvaBaNIQYHq3S9J3cOl)OUzuYwIGHOOutD)aeJPBL2)ABjI)LQuBT1sUZFbVJFEmprgEgQH2gmDC5MXDD8XcFVsA4QRhVfPcgJN2ZGgx4LUSGlatv57(a)YNej8CyADrtYJhUD8DFGQYHVJud3qC2awEG50guvZD90dnkJIcLUVfiEUFA4G75TuvEN9G31s2GzCQWu6RxRKAa9HUPyAB0ZmPblyEI3zpQkFlvAOS0qIOGtn4VuXW93sl45vaN3b)EPHbuqmhxb47B3JRtH)x466b)EYWVji9urGQPKOcUji1ivGLGd)MGU9H41T47Z2AoLLdtse2QHNzLmSpuv5uVgCaFueN4qU89PMLH(uVMAn1Di86weurjsVkTwPc3uRsdthBJlcwuqmsUBit77XYNCjgKuXtWd3TacQQm(KZuZeZYZyTADXDyISbRSJpPQYvrc3CZVqC6Qhn4KEYenllPJy6Y)LY04szyNjRhWPwZSxNmexSdwSH4jCnbETYjaN96a)2Uq1yjfuJtTRkv7n(5LutLyPDyAnKbtpzfImJFEW6ogEl)SYltV6Xi)(fdFBKMGZ0zqEOenaCvLJGmnNtQgGCjPHlgkdP()UKYoEwT(yCZa79c4uvgdtDhbyaGgOc9Yv8XGSZT(iaMX6of1r2DoHB5W26JaoGli9ATlyy5jq3LH7WhGBWDZgUAp(fiN)jrgVsc(9BzgEM55FsvLlVizEtlCM2azLSjXgYsufZqC5fPwZSMdgZwzW1nZAoKH7YN4jJfwCRfXtqllPC4Uuvg(eyaRhyuKSiZrZIQWYh(eq6XbrpCl002aLruQiD4ID1dsM89bPenXeqv4GbgLN89vvMy5(U2KmdWVott4qUJjwUQYK1lRZA3iRDkKZatvAYWk(GfkLMS(zyEj371Bl)pIx99EDWBenBAjnyulBmAso5)b56AH7ydkEv0YfeaO3tGuY9A5fxQeDaUiArQ)evQwEujR18A2WIoOKZlfv3AiNWUvuqY)qbdN(sO1sLiMbOK1Flz(FmMrcm53ZahQO6Y)bzjR(rXllIiofMtQBRHyIaVSv)OewoFvdOhRYjMbriNOt033Kbvh6lAjYp1c8Rl6blEvKDVlPJRxOAQjg1XvBtC3uLWa9Gk1U3LQYo(kzlI8Jh3j3CqTETCzvr68o(kO17DKEa)o2Lq0uX213HK9)IfW)6WWc4uvUfIDA5CojKLOnjydfMKOyQk34zXuWI9B6JNKBeC3GB8SKgxU0z0QblnSheysDbEXk0VeeGCPBIenDaJ)Jkxmyq9Gt5U0njRaJNtjtwGuoy8VsRNEq8ROZfGm0t)Jm3CbxG04ZJwY8NzCQhOzBfC6n(8KoZG2utGOWiBfNMc)yNzkpVR3jWu0EO28kpptVtaZIVtzkAHXyWJVBA8QiR5q7KS7)Cj12X4jtvwxnaI7Gs(Cw8bnaJ9(m4hqDChKm8ai48BX2gnJLimfbeHCx5mT(PgqAvZ(RXIF8UfhPTwGh7OpnE6aZRLoqLkefo9s7cF0N(AnkzRlSCs3cO6lE1SyZ1Aey8s1NCUHzi4dJImfj316BMjEQGLM7AKJSdeA3Hc9i7qvPJ5k9LmMnU20mrNhwPwhZLSqcaFS2y8KMATWkDC9GUKfsiB22p7Xg5q7HLWOONcbSz7CfBR9CFzFpSX6EUVeCb1HPRTWGONGvvlymADQ108DXdS3qbdavvU(2rWRjx(2DxF75cEc6TN03Msrttn5qfxCTEOjdvRa5uvo5wX7jw5PvNCRlBL4NiHDmlBLWK14B5yVqiHgMj)H6Arm5kzzT)gUUvU5g2HJavvoa(qtt1fMrGj4VOWXQkw29aFSQY38kyHw(cE)wGbNt9nVc5Kdd4hiQNUUr4(Vtomzb7hWlAndTQgQzb7hCdJ0x(Dscqlo1iWI2yhHClT8OYHVPQYzX95MQFyOXUy6CxAPo5ZEJsCY1ux)yfYlWtpGbRKMELUMuD9VSL0NCdpFkSQN8yzlrv5VIpg3arYqDPbo4cIsvzZ4ZgmM8fL0AZkUx5BSbqa9FJ(kdZHfh6zW01AxGVsr5Op7gj1pBK6sYooqL2wV(zdjdFo6r)vbRKh4ZbxFA8aJrtWs6rRMvjovAshnwvv1aosuCt3PYp6o4hYxKIFnAZ(XTOnER79)qfdoPlTV9D6F4h(HAjnGpK30r0bUgQbgK6XZjyRTHJtw9CLecDla3iqpH1mDXn1duKvpxvLV4W(bOIVMrWUQV4WQk)Zxcn71hMzJavvAahKVW7Voe1yqzxV2f04fFkNgQ488nIttypF)zE2eSL3AXDJfCwODBrzjVb(2j5(TbA)VXHipXILjEf6Hw9psYtaRSp(5qHxujpDa(SFp4OwL)4bNJCgSaA6yEPtdBy2oSUVv2GFpmaTQYf3ggN6KNGP1SvCRWRtrruR53Cv0fSQqbdajlzAP54x5HJKkhNxR1ejyY5SqvzjtxP41OVmEBne6Tbavv(S3d9b9YW)(c0swSrc4ZEVsi0uEMNcG(rXsBniWNzLEG8xa8Vch4Z8uKrXroMQ5uWibOYxDJgmkm)X()D9HRUAzKvt(oGbVmgI9DhTi7JHxWpx)7okyLsYN(dtjqGKtJpz6E7Khp1awcZc8dNEpvGFyc8nNZvxyhpGtv5m4JvngMKcTOP2vYepZXiF6NGHMI)bE8lGd9E(0prvP)LI6Kv5bO(xQQY2Fm8yLbgGhiIEM8BzlbS9hlxXjGhb)Jx1BwB2vOEc6MsXDzgWao))!BBF"
                    local profileData, errorMessage = BBF.OldImportProfile(importString, "auraWhitelist")
                    if errorMessage then
                        BBF.Print(L["Print_Error_Importing_Whitelist"] .. " " .. tostring(errorMessage))
                        return
                    end
                    BBF.DeepMergeTables(BetterBlizzFramesDB.auraWhitelist, profileData)
                    BBF.auraWhitelistRefresh()
                    Settings.OpenToCategory(BBF.aurasCategoryID)
                end,
            },
            { text = L["No"] },
        },
    }
end

------------------------------------------------------------
-- GUI Creation Functions
------------------------------------------------------------

local function GenerateTextureString(texturePath, sizeX, sizeY, left, right, top, bottom, originalWidth, originalHeight)
    if left and right and top and bottom and originalWidth and originalHeight then
        -- If texture coordinates are provided
        local texCoordString = "|T"..texturePath..":"..sizeX..":"..sizeY..":0:0:"..originalWidth..":"..originalHeight..":"..(left*originalWidth)..":"..(right*originalWidth)..":"..(top*originalHeight)..":"..(bottom*originalHeight).."|t"
        return texCoordString
    else
        -- If no texture coordinates are provided
        local texCoordString = "|T"..texturePath..":"..sizeX..":"..sizeY.."|t"
        return texCoordString
    end
end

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
    local window = CreateFrame("Frame", "IconChangeWindow", UIParent, "BasicFrameTemplateWithInset")
    window:SetSize(300, 180)
    window:SetPoint("CENTER")
    window:SetFrameStrata("FULLSCREEN_DIALOG")
    BBF.TrackPopup(window)
    window:SetFrameLevel(550)
    window:SetMovable(true)
    window:EnableMouse(true)
    window:RegisterForDrag("LeftButton")
    window:SetScript("OnDragStart", window.StartMoving)
    window:SetScript("OnDragStop", window.StopMovingOrSizing)
    window:Hide()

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
    slider:SetValueStep(stepValue)
    slider:SetObeyStepOnDrag(true)

    slider.Text:SetFontObject(GameFontHighlightSmall)
    slider.Text:SetTextColor(1, 0.81, 0, 1)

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
                slider.Text:SetText(label .. ": " .. textValue)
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
    if editBox.SetFixedFrameStrata then editBox:SetFixedFrameStrata(true) end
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

    local initialValue = tonumber(BetterBlizzFramesDB[element]) or 1
    local textValue = initialValue % 1 == 0 and tostring(math.floor(initialValue)) or string.format("%.2f", initialValue)
    slider.Text:SetText(label .. ": " .. textValue)
    slider:SetValue(initialValue)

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
        if not BetterBlizzFramesDB.wasOnLoadingScreen then
            local textValue = value % 1 == 0 and tostring(math.floor(value)) or string.format("%.2f", value)
            self.Text:SetText(label .. ": " .. textValue)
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
                    BetterBlizzFramesDB[element .. "Scale"] = value
                end

                --If no frames are present still adjust values
                if element == "actionBarCDTextLowThreshold" or element == "actionBarCDTextHighThreshold" then
                    BetterBlizzFramesDB[element] = value
                    BBF.ActionBarCooldownTextColor()
                elseif element == "cdFinishEffectMinDuration" or element == "cdFinishEffectScale" or element == "cdFinishEffectSpeed" or element == "cdFinishEffectLongAlertMinutes" then
                    BetterBlizzFramesDB[element] = value
                    BBF.CDFinishEffect()
                elseif element == "interruptIconCDTextLowThreshold" or element == "interruptIconCDTextHighThreshold" or element == "interruptIconCDTextSize" then
                    BetterBlizzFramesDB[element] = value
                    BBF.UpdateInterruptIconTimers()
                elseif element == "targetToTXPos" then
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
                elseif element == "darkModeColor" then
                    BetterBlizzFramesDB.darkModeColor = value
                    if not BBF.checkCombatAndWarn() then
                        BBF.DarkmodeFrames()
                    end
                elseif element == "lossOfControlScale" or element == "lossOfControlXPos" or element == "lossOfControlYPos" or element == "lossOfControlTextScale" or element == "lossOfControlCountdownScale" or element == "lossOfControlTimerScale" or element == "lossOfControlSecondIconScale" or element == "lossOfControlTimerLowThreshold" or element == "lossOfControlTimerHighThreshold" then
                    BetterBlizzFramesDB[element] = value
                    BBF.RefreshLossOfControl()
                    BBF.ToggleLossOfControlTestMode()
                elseif element == "totemFrameScale" then
                    BetterBlizzFramesDB.totemFrameScale = value
                    BBF.ChangeTotemFrameScale()
                elseif element == "targetAndFocusAuraOffsetX" then
                    BetterBlizzFramesDB.targetAndFocusAuraOffsetX = value
                    BBF.RefreshAllAuraFrames()
                elseif element == "targetAndFocusAuraOffsetY" then
                    BetterBlizzFramesDB.targetAndFocusAuraOffsetY = value
                    BBF.RefreshAllAuraFrames()
                elseif element == "targetAndFocusAuraScale" then
                    BetterBlizzFramesDB.targetAndFocusAuraScale = value
                    BBF.RefreshAllAuraFrames()
                elseif element == "targetAndFocusHorizontalGap" then
                    BetterBlizzFramesDB.targetAndFocusHorizontalGap = value
                    BBF.RefreshAllAuraFrames()
                elseif element == "targetAndFocusVerticalGap" then
                    BetterBlizzFramesDB.targetAndFocusVerticalGap = value
                    BBF.RefreshAllAuraFrames()
                elseif element == "targetAndFocusAurasPerRow" then
                    BetterBlizzFramesDB.targetAndFocusAurasPerRow = value
                    BBF.RefreshAllAuraFrames()
                elseif element == "castBarInterruptHighlighterStartTime" then
                    BetterBlizzFramesDB.castBarInterruptHighlighterStartTime = value
                    BBF.CastbarRecolorWidgets()
                elseif element == "castBarInterruptHighlighterEndTime" then
                    BetterBlizzFramesDB.castBarInterruptHighlighterEndTime = value
                    BBF.CastbarRecolorWidgets()
                elseif element == "combatIndicatorScale" then
                    BetterBlizzFramesDB.combatIndicatorScale = value
                    BBF.CombatIndicatorCaller()
                elseif element == "combatIndicatorXPos" then
                    BetterBlizzFramesDB.combatIndicatorXPos = value
                    BBF.CombatIndicatorCaller()
                elseif element == "combatIndicatorYPos" then
                    BetterBlizzFramesDB.combatIndicatorYPos = value
                    BBF.CombatIndicatorCaller()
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
                elseif element == "partyFrameRangeAlpha" then
                    BetterBlizzFramesDB.partyFrameRangeAlpha = value
                    if BBF.HookAndUpdatePartyFrameRangeAlpha then
                        BBF.HookAndUpdatePartyFrameRangeAlpha(true)
                    end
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
                    BBF.CastbarAdjustCaller()
                elseif element == "targetCastBarYPos" then
                    BetterBlizzFramesDB.targetCastBarYPos = value
                    BBF.CastbarAdjustCaller()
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
                    BBF.CastbarAdjustCaller()
                elseif element == "focusCastBarYPos" then
                    BetterBlizzFramesDB.focusCastBarYPos = value
                    BBF.CastbarAdjustCaller()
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
                elseif element == "playerCastBarXPos" then
                    BetterBlizzFramesDB.playerCastBarXPos = value
                    BBF.ChangeCastbarSizes()
                elseif element == "playerCastbarIconXPos" then
                    BetterBlizzFramesDB.playerCastbarIconXPos = value
                    BBF.ChangeCastbarSizes()
                elseif element == "playerCastbarIconYPos" then
                    BetterBlizzFramesDB.playerCastbarIconYPos = value
                    BBF.ChangeCastbarSizes()
                elseif element == "playerCastBarYPos" then
                    BetterBlizzFramesDB.playerCastBarYPos = value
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
                elseif element == "playerAuraBuffScale" then
                    BetterBlizzFramesDB.playerAuraBuffScale = value
                    BBF.RefreshAllAuraFrames()
                elseif element == "playerAuraSpacingY" then
                    BetterBlizzFramesDB.playerAuraSpacingY = value
                    BBF.RefreshAllAuraFrames()
                elseif element == "playerAuraXOffset" then
                    BetterBlizzFramesDB.playerAuraXOffset = value
                    BBF.RefreshAllAuraFrames()
                elseif element == "playerAuraYOffset" then
                    BetterBlizzFramesDB.playerAuraYOffset = value
                    BBF.RefreshAllAuraFrames()
                elseif element == "auraTypeGap" then
                    BetterBlizzFramesDB.auraTypeGap = value
                    BBF.RefreshAllAuraFrames()
                elseif element == "auraStackSize" then
                    BetterBlizzFramesDB.auraStackSize = value
                    BBF.RefreshAllAuraFrames()
                elseif element == "targetAndFocusSmallAuraScale" then
                    BetterBlizzFramesDB.targetAndFocusSmallAuraScale = value
                    BBF.RefreshAllAuraFrames()
                elseif element == "enlargedAuraSize" then
                    BetterBlizzFramesDB.enlargedAuraSize = value
                    BBF.RefreshAllAuraFrames()
                elseif element == "purgeableAuraSize" then
                    BetterBlizzFramesDB.purgeableAuraSize = value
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
                    BBF.CastbarAdjustCaller()
                elseif element == "focusToTAdjustmentOffsetY" then
                    BetterBlizzFramesDB.focusToTAdjustmentOffsetY = value
                    BBF.CastbarAdjustCaller()
                elseif element == "playerFrameScale" then
                    BetterBlizzFramesDB.playerFrameScale = value
                    BBF.ScaleUnitFrames()
                elseif element == "targetFrameScale" then
                    BetterBlizzFramesDB.targetFrameScale = value
                    BBF.ScaleUnitFrames()
                elseif element == "focusFrameScale" then
                    BetterBlizzFramesDB.focusFrameScale = value
                    BBF.ScaleUnitFrames()
                elseif element == "castBarInterruptIconScale" then
                    BetterBlizzFramesDB.castBarInterruptIconScale = value
                    BBF.UpdateInterruptIconSettings()
                elseif element == "castBarInterruptIconXPos" then
                    BetterBlizzFramesDB.castBarInterruptIconXPos = value
                    BBF.UpdateInterruptIconSettings()
                elseif element == "castBarInterruptIconYPos" then
                    BetterBlizzFramesDB.castBarInterruptIconYPos = value
                    BBF.UpdateInterruptIconSettings()
                elseif element == playerClassResourceScale then
                    BetterBlizzFramesDB[playerClassResourceScale] = value
                    BBF.UpdateClassComboPoints()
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

                    --end
                elseif BBF.nameMoveSliders[element] then
                    BetterBlizzFramesDB[element] = value
                    BBF.RefreshNameLayouts()
                elseif element == "moveNamesGuideAlpha" then
                    BetterBlizzFramesDB[element] = nil
                    BBF.UpdateNameMoveGuideAlpha(value)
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

        -- Add specific tooltip conditions
        if title == L["Tooltip_Class_Color_Healthbars_Title"] then
            local green = "|cff32f795"
            local babyBlue = "|cff7fc6ff"
            local reset = "|r"
            local check = " |A:ParagonReputation_Checkmark:15:15|a"

            local tooltipText = "\n"
            tooltipText = tooltipText .. green .. L["Tooltip_Class_Color_Keep_Player_Classic"] .. reset
            if BetterBlizzFramesDB.classColorFramesSkipPlayer then
                tooltipText = tooltipText .. check
            end

            tooltipText = tooltipText .. "\n\n" .. babyBlue .. L["Tooltip_Class_Color_Keep_Friendly"] .. reset
            if BetterBlizzFramesDB.classColorFramesSkipFriendly then
                tooltipText = tooltipText .. check
            end

            GameTooltip:AddLine(tooltipText, 1, 1, 1, true)
        end

        if title == L["Class_Portraits"] then
            local check = BetterBlizzFramesDB.classPortraitsPvPOnly and " |A:ParagonReputation_Checkmark:15:15|a" or ""
            GameTooltip:AddLine("\n|cff32f795" .. L["Right_Click_Only_In_PvP"] .. "|r" .. check, 1, 1, 1, true)
        end

        if title == L["Use_Spec_Icons"] then
            local check = BetterBlizzFramesDB.classPortraitsUseSpecIconsPvPOnly and " |A:ParagonReputation_Checkmark:15:15|a" or ""
            GameTooltip:AddLine("\n|cff32f795" .. L["Right_Click_Only_In_PvP"] .. "|r" .. check, 1, 1, 1, true)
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

local function notWorking(element, re)
    --element:Disable()
    if element:HasScript("OnClick") then
        element:SetScript("OnClick", function() end)
    end
    element:SetScript("OnMouseDown", function() end)
    element:SetScript("OnMouseUp", function() end)
    element:SetAlpha(0.4)
    if element.Text then
        element.Text:SetTextColor(1,0,0)
    end
    CreateTooltipTwo(element, L["Tooltip_Not_Working_Title"], string.format(L["Tooltip_Not_Working_Desc"], (BBF.isMoP and "MoP" or BBF.isTBC and "TBC" or BBF.isEra and "Era" or "Cata")), string.format(L["Tooltip_Not_Working_Extra"], (BBF.isMoP and "Beta" or "Alpha")))

    if re then
        C_Timer.After(4, function()
            notWorking(element)
        end)
    end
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
    DEATHKNIGHT = "|ffc41f3b",
    MONK = "|cff00ff96",
    DEMONHUNTER = "|cffa330c9",
    EVOKER = "|cff33937f",
    STARTER = "|cff32cd32",
    BLITZ = "|cffff8000",
    MYTHIC = "|cff7dd1c2",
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
}

local function ShowProfileConfirmation(profileName, class, profileFunction, additionalNote)
    local noteText = additionalNote or ""
    local color = CLASS_COLORS[class] or "|cffffffff"
    local icon = CLASS_ICONS[class] or "groupfinder-icon-role-leader"
    local profileText = string.format("|A:%s:16:16|a %s%s|r", icon, color, string.format(L["Profile_Label"], profileName))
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

local function CreateClassButton(parent, class, name, twitchName, onClickFunc)
    local bbfParent = parent == BetterBlizzFrames
    local btnWidth, btnHeight = bbfParent and 96 or 150, bbfParent and 22 or  30
    local button = CreateFrame("Button", nil, parent, "GameMenuButtonTemplate")
    button:SetSize(btnWidth, btnHeight)

    local includeProfileText = not bbfParent
    local color = CLASS_COLORS[class] or "|cffffffff"
    local icon = CLASS_ICONS[class] or "groupfinder-icon-role-leader"

    button:SetText(string.format("|A:%s:16:16|a %s%s|r", icon, color, (includeProfileText and string.format(L["Profile_Label"], name) or name)))
    button:SetNormalFontObject("GameFontNormal")
    button:SetHighlightFontObject("GameFontHighlight")
    local a,b,c = button.Text:GetFont()
    button.Text:SetFont(a,b,"OUTLINE")
    local a,b,c,d,e = button.Text:GetPoint()
    button.Text:SetPoint(a,b,c,d,e-0.5)

    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:SetScript("OnClick", function(self, mouseButton)
        if mouseButton == "RightButton" then
            BBF.ShowProfileLink(twitchName and ("www.twitch.tv/"..twitchName))
        elseif onClickFunc then
            onClickFunc()
        end
    end)

    if class == "STARTER" then
        CreateTooltipTwo(button, string.format("|A:%s:16:16|a %s%s|r", icon, color, string.format(L["Profile_Label"], name)), L["Profile_Starter_Desc"], nil, "ANCHOR_TOP")
    elseif class == "BLITZ" then
        CreateTooltipTwo(button, string.format("|A:%s:16:16|a %s%s|r", icon, color, string.format(L["Profile_Label"], name)), L["Profile_Blitz_Desc"], nil, "ANCHOR_TOP")
    elseif class == "MYTHIC" then
        CreateTooltipTwo(button, string.format("|A:%s:16:16|a %s%s|r", icon, color, string.format(L["Profile_Label"], name)), L["Profile_Mythic_Desc"], nil, "ANCHOR_TOP")
    else
        CreateTooltipTwo(button, string.format("|A:%s:16:16|a %s%s|r", icon, color, string.format(L["Profile_Label"], name)), string.format(L["Profile_Streamer_Desc"], name), "www.twitch.tv/" .. twitchName, "ANCHOR_TOP")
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
    --importBtn:SetSize(title ~= "Full Profile" and 52 or 73, 20)
    importBtn:SetSize(73, 20)
    importBtn:SetText(L["Import"])
    importBtn:SetNormalFontObject("GameFontNormal")
    importBtn:SetHighlightFontObject("GameFontHighlight")
    CreateTooltipTwo(importBtn, L["Tooltip_Import_Data"], L["Tooltip_Import_Data_Desc"])

    -- Keep Old Checkbox
    -- if title ~= "Full Profile" then
    --     local keepOldCheckbox = CreateFrame("CheckButton", nil, frame, "InterfaceOptionsCheckButtonTemplate")
    --     keepOldCheckbox:SetPoint("RIGHT", importBtn, "LEFT", 3, -1)
    --     keepOldCheckbox:SetChecked(true)
    --     CreateTooltipTwo(keepOldCheckbox, "Keep Old Data (BETA)", "(BETA) Not expected to work currently. Import new data while keeping your old one. Uncheck to remove current data.")
    -- end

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
            if tableName == "fullProfile" then
                BBF.MigrateClassicIndicators(profileData)
            end
            if keepOldCheckbox and keepOldCheckbox:GetChecked() then
                -- Perform a deep merge if "Keep Old" is checked
                BBF.DeepMergeTables(dataTable, profileData)
            else
                -- Replace existing data with imported data
                --for k in pairs(dataTable) do dataTable[k] = nil end -- Clear current table
                if tableName == "fullProfile" then
                    for k in pairs(BBF.exportDefaults) do dataTable[k] = nil end
                end
                for k, v in pairs(profileData) do
                    dataTable[k] = v -- Populate with new data
                end
                if tableName == "fullProfile" then
                    BBF.UseDefaultsUntilReload(dataTable)
                end
            end
            BBF.Print(string.format(L["Print_Imported_Successfully"], title) .. L["Print_Imported_Beta_Note"])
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
        playerCastBarTimer = { y = 2, size = 13 },
        targetCastBarTimer = { y = -1, size = 13 },
        focusCastBarTimer = { y = -1, size = 13 },
        partyCastBarTimer = { x = 5, y = 0, size = 12 },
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
        local f = CreateFrame("Frame", "BBF_" .. key .. "OptionsFrame", UIParent, "BasicFrameTemplateWithInset")
        f.key = key
        f.dropdowns, f.sliders = {}, {}
        f:SetSize(240, 340)
        f:SetPoint("CENTER")
        f:SetFrameStrata("FULLSCREEN_DIALOG")
        BBF.TrackPopup(f)
        f:SetFrameLevel(550)
        f.title = f:CreateFontString(nil, "OVERLAY")
        f.title:SetFontObject("GameFontHighlight")
        f.title:SetPoint("LEFT", f.TitleBg, "LEFT", 5, 0)
        f.title:SetText(L[TIMER_TITLES[key]])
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
        if option.checkbox then
            option.checkbox:SetChecked(BetterBlizzFramesDB[option.key] and true or false)
            option.checkbox:Click()
            return
        end
        BetterBlizzFramesDB[option.key] = not BetterBlizzFramesDB[option.key]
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
        local checkbox
        checkbox = rootDescription:CreateCheckbox(option.label,
            function() return BetterBlizzFramesDB[option.key] and true or false end,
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
            end)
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
                if option.tooltipExtra then
                    tooltip:AddLine(option.tooltipExtra(), 1, 1, 1, true)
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
                    rootDescription:CreateTitle(column.header)
                else
                    rootDescription:CreateSpacer()
                end
                for row = 1, maxRows do
                    if column[row] then
                        AddCheckbox(rootDescription, column[row])
                    else
                        rootDescription:CreateSpacer()
                    end
                end
            end
            return
        end
        for _, option in ipairs(options) do
            if option.header then
                rootDescription:CreateTitle(option.header)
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

local function CreateCheckbox(option, label, parent, cvarName, extraFunc)
    local checkBox = CreateFrame("CheckButton", nil, parent, "InterfaceOptionsCheckButtonTemplate")
    checkBox.Text:SetText(label)
    table.insert(checkBoxList, {checkbox = checkBox, label = label})
    checkBox.dbKey = option
    if option and not checkboxByOption[option] then
        checkboxByOption[option] = checkBox
    end
    checkBox.text = checkBox.Text
    --checkBox:SetHitRectInsets(0, 0, 0, 0)
    checkBox.Text:SetFont(fontMedium, 12)
    --local a,b,c,d,e = checkBox.Text:GetPoint()
    --checkBox.Text:SetPoint(a,b,c,d-4,e-1)
    checkBox:SetSize(23,23)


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

        if BBF.nameLayoutSettings[option] and not BetterBlizzFramesDB.wasOnLoadingScreen and BetterBlizzFrames.guiLoaded then
            BBF.RefreshNameLayouts()
        end


        if not BetterBlizzFramesDB.wasOnLoadingScreen and BetterBlizzFramesDB.playerAuraFiltering then
            BBF.UpdateUserAuraSettings()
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
            local spellName, _, icon = GetSpellInfo(entry.id)
            if spellName and icon then
                local iconString = "|T" .. icon .. ":16:16:0:0|t"
                BBF.Print(string.format(L["Print_Removed_From_List"], iconString .. " " .. spellName .. " (" .. entry.id .. ")"))
            elseif entry.name then
                BBF.Print(string.format(L["Print_Removed_From_List"], entry.name .. " (" .. entry.id .. ")"))
            else
                BBF.Print(string.format(L["Print_Removed_ID_Not_Found"], entry.id))
            end
        else
            BBF.Print(string.format(L["Print_Removed_From_List"], entry.name))
        end

        BetterBlizzFramesDB[listName][key] = nil
    end

    BBF.currentSearchFilter = ""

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
                    deleteEntry(listName, BBF.entryToDelete)  -- Delete the entry when "Yes" is clicked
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
                    deleteEntry(listName, BBF.entryToDelete)  -- Delete the entry when "Yes" is clicked
                end,
            },
            { text = L["No"] },
        },
    } end
end


local function addOrUpdateEntry(inputText, listName, addShowMineTag, skipRefresh, color)
    BBF.entryToDelete = nil
    local name, comment = strsplit("/", inputText, 2)
    name = strtrim(name or "")
    comment = comment and strtrim(comment) or nil
    local id = tonumber(name)
    local printMsg
    local spellName
    local icon
    local iconString
    local _

    -- Check if there's a numeric ID within the name and clear the name if found
    if id then
        spellName, _, icon = GetSpellInfo(id)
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
            printMsg = iconString .. " " .. spellName .. " (" .. id .. ")" .. L["Print_Added_To_Blacklist_With_Icon"]
        elseif listName == "auraWhitelist" then
            printMsg = iconString .. " " .. spellName .. " (" .. id .. ")" .. L["Print_Added_To_Whitelist_With_Icon"]
        end
    end

    if (name ~= "" or id) then
        local key = id or string.lower(name)  -- Use id if available, otherwise use name
        local isDuplicate = false

        -- Directly check if the key already exists in the list
        if BetterBlizzFramesDB[listName][key] then
            isDuplicate = true
            BBF.entryToDelete = key  -- Use key to identify the duplicate
        end

        if isDuplicate then
            BBF.ShowPopup("BBF_DUPLICATE_NPC_CONFIRM_" .. listName)
        else
            -- Initialize the new entry with appropriate structure
            local newEntry = {
                name = name,
                id = id,
                comment = comment or nil,
            }

            if listName == "auraWhitelist" then
                newEntry = {name = name, id = id, comment = comment or nil, color = {0,1,0,1}}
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
                    printMsg = iconString .. " " .. spellName .. " (" .. id .. ")" .. L["Print_Added_To_Blacklist_With_Tag"]
                end
            end

            -- Add the new entry to the list using key
            BetterBlizzFramesDB[listName][key] = newEntry

            -- Update UI: Re-create text line button and refresh the list display
            if BBF["UpdateTextLine"..listName] then
                BBF["UpdateTextLine"..listName](newEntry, #BBF[listName.."TextLines"] + 1, BBF[listName.."ExtraBoxes"])
            end

            BBF.currentSearchFilter = ""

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







local function UpdateOnlyMineBadge(box, on)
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

local function HookOnlyMineCheck(box, hint)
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

local function CreateList(subPanel, listName, listData, refreshFunc, extraBoxes, colorText, width, pos)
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
    BBF.entryToDelete = nil
    BBF.currentSearchFilter = ""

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
            text:SetFont(fontMedium, 13)

            -- Delete Button
            local deleteButton = CreateFrame("Button", nil, button, "UIPanelButtonTemplate")
            deleteButton:SetSize(20, 20)
            deleteButton:SetPoint("RIGHT", button, "RIGHT", 4, 0)
            deleteButton:SetText("X")
            deleteButton:SetScript("OnClick", function()
                if IsShiftKeyDown() then
                    deleteEntry(listName, button.npcData.id or button.npcData.name:lower())
                else
                    BBF.entryToDelete = button.npcData.id or button.npcData.name:lower()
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
            displayText = string.format("%s (%d)", (npc.name or L["Name_Missing"]), npc.id)  -- Display as "Name (id)"
        else
            displayText = npc.name  -- Display just the name if there's no id
        end
        button.text:SetText(displayText)
        button.iconTexture:SetTexture(C_Spell.GetSpellTexture(npc.id or npc.name))

        -- Function to set text color
        local function SetTextColor(r, g, b, a)
            if colorText and button.checkBoxI and button.checkBoxI:GetChecked() then
                button.text:SetTextColor(r or 1, g or 1, b or 0, a or 1)
            else
                button.text:SetTextColor(1, 1, 0, 1)
            end
        end

        -- Function to set important box color
        local function SetImportantBoxColor(r, g, b, a)
            if button.checkBoxI then
                if button.checkBoxI:GetChecked() then
                    button.checkBoxI.texture:SetVertexColor(r or 0, g or 1, b or 0, a or 1)
                else
                    button.checkBoxI.texture:SetVertexColor(0, 1, 0, 1)
                end
            end
        end

        -- Initialize colors based on npc data
        local entryColors = npc.color or {1, 0.8196, 0, 1}  -- Default yellowish color 
        

        -- Extra logic for handling additional checkboxes and flags
        if extraBoxes then
            -- CheckBox for Pandemic
            if not button.checkBoxP then
                local checkBoxP = CreateFrame("CheckButton", nil, button, "UICheckButtonTemplate")
                checkBoxP:SetSize(24, 24)
                checkBoxP:SetPoint("RIGHT", button.deleteButton, "LEFT", 4, 0)
                checkBoxP:SetScript("OnClick", function(self)
                    button.npcData.pandemic = self:GetChecked() and true or nil
                    BBF.RefreshAllAuraFrames()
                end)
                checkBoxP.texture = checkBoxP:CreateTexture(nil, "ARTWORK", nil, 1)
                checkBoxP.texture:SetAtlas("newplayertutorial-drag-slotgreen")
                checkBoxP.texture:SetDesaturated(true)
                checkBoxP.texture:SetVertexColor(1, 0, 0)
                checkBoxP.texture:SetSize(27, 27)
                checkBoxP.texture:SetPoint("CENTER", checkBoxP, "CENTER", -0.5, 0.5)
                button.checkBoxP = checkBoxP
                local isWarlock = UnitClassBase("player") == "WARLOCK"
                local extraText = isWarlock and L["Tooltip_Pandemic_Glow_Warlock_Extra"] or ""
                CreateTooltipTwo(checkBoxP, L["Pandemic_Glow"] .. " |A:elementalstorm-boss-air:22:22|a", L["Tooltip_Pandemic_Glow_Desc"]..extraText, L["Tooltip_Check_Frames_Below"], "ANCHOR_TOPRIGHT")
            end
            button.checkBoxP:SetChecked(button.npcData.pandemic)
    
            -- CheckBox for Important with color picker
            if not button.checkBoxI then
                local checkBoxI = CreateFrame("CheckButton", nil, button, "UICheckButtonTemplate")
                checkBoxI:SetSize(24, 24)
                checkBoxI:SetPoint("RIGHT", button.checkBoxP, "LEFT", 4, 0)
                checkBoxI:SetScript("OnClick", function(self)
                    button.npcData.important = self:GetChecked() and true or nil
                    if not button.npcData.important then
                        button.npcData.onlyImportantMine = nil
                        UpdateOnlyMineBadge(self, false)
                    end
                    BBF.RefreshAllAuraFrames()
                    SetImportantBoxColor(button.npcData.color[1], button.npcData.color[2], button.npcData.color[3], button.npcData.color[4])
                    SetTextColor(button.npcData.color[1], button.npcData.color[2], button.npcData.color[3], button.npcData.color[4])
                end)
                checkBoxI.texture = checkBoxI:CreateTexture(nil, "ARTWORK", nil, 1)
                checkBoxI.texture:SetAtlas("newplayertutorial-drag-slotgreen")
                checkBoxI.texture:SetSize(27, 27)
                checkBoxI.texture:SetDesaturated(true)
                checkBoxI.texture:SetPoint("CENTER", checkBoxI, "CENTER", -0.5, 0.5)
                button.checkBoxI = checkBoxI
                CreateTooltipTwo(checkBoxI, L["Important_Glow"] .. " |A:importantavailablequesticon:22:22|a", L["Tooltip_Important_Glow_Whitelist_Desc"], L["Tooltip_Important_Extra"] .. "\n\n" .. L["Tooltip_Only_Glow_Mine"], "ANCHOR_TOPRIGHT")
                HookOnlyMineCheck(checkBoxI, L["Tooltip_Only_Glow_Mine"])
            end
            button.checkBoxI:SetChecked(button.npcData.important)
            UpdateOnlyMineBadge(button.checkBoxI, button.npcData.important and button.npcData.onlyImportantMine)
    
            -- Color picker logic
            local function OpenColorPicker(isAll)
                BBF.needsUpdate = true

                -- one-time hook for OK/Cancel to run bulk recolor
                if isAll and not BBF._allColorHook then
                    BBF._allColorHook = true
                    local okBtn     = ColorPickerOkayButton or ColorPickerFrame.Footer and ColorPickerFrame.Footer.OkayButton
                    local cancelBtn = ColorPickerCancelButton or ColorPickerFrame.Footer and ColorPickerFrame.Footer.CancelButton
                    if okBtn then
                        okBtn:HookScript("OnClick", function()
                            if BBF._allColorActive and BBF._allColorPending then
                                local p = BBF._allColorPending
                                RecolorEntireAuraWhitelist(p.r, p.g, p.b, p.a)
                            end
                            BBF._allColorActive  = false
                            BBF._allColorPending = nil
                        end)
                    end
                    if cancelBtn then
                        cancelBtn:HookScript("OnClick", function()
                            BBF._allColorActive  = false
                            BBF._allColorPending = nil
                        end)
                    end
                end

                BBF._allColorActive  = isAll or false
                BBF._allColorPending = nil

                -- set OK button label
                local okBtn = ColorPickerOkayButton or ColorPickerFrame.Footer and ColorPickerFrame.Footer.OkayButton
                if okBtn then
                    if not BBF._colorPickerOkText then
                        BBF._colorPickerOkText = okBtn:GetText()
                    end
                    okBtn:SetText(isAll and L["Color_All_Auras"] or BBF._colorPickerOkText)
                end

                -- entryColors is the per-row array table (entry.color). Ensure table exists.
                entryColors = entryColors or {}
                if type(entryColors) ~= "table" then entryColors = {} end
                local r = entryColors[1] or 1
                local g = entryColors[2] or 1
                local b = entryColors[3] or 1
                local a = entryColors[4] or 1
                local backup = { r = r, g = g, b = b, a = a }

                local function updateRowPreview()
                    entryColors[1], entryColors[2], entryColors[3], entryColors[4] = r, g, b, a
                    SetTextColor(r, g, b, a)
                    SetImportantBoxColor(r, g, b, a)
                    BBF.RefreshAllAuraFrames()
                    if ColorPickerFrame.Content and ColorPickerFrame.Content.ColorSwatchCurrent then
                        ColorPickerFrame.Content.ColorSwatchCurrent:SetAlpha(a)
                    end
                    BBF.auraListNeedsUpdate = true
                    if isAll then BBF._allColorPending = { r = r, g = g, b = b, a = a } end
                end

                local function swatchFunc()
                    r, g, b = ColorPickerFrame:GetColorRGB()
                    updateRowPreview()
                end

                local function opacityFunc()
                    a = ColorPickerFrame:GetColorAlpha()
                    updateRowPreview()
                end

                local function cancelFunc()
                    r, g, b, a = backup.r, backup.g, backup.b, backup.a
                    updateRowPreview()
                    BBF._allColorActive  = false
                    BBF._allColorPending = nil
                end

                ColorPickerFrame.previousValues = { r = r, g = g, b = b, a = a }
                ColorPickerFrame:SetupColorPickerAndShow({
                    r = r, g = g, b = b, opacity = a, hasOpacity = true,
                    swatchFunc = swatchFunc, opacityFunc = opacityFunc, cancelFunc = cancelFunc
                })

                updateRowPreview()
            end

            button.checkBoxI:SetScript("OnMouseDown", function(self, mouseButton)
                if mouseButton ~= "RightButton" then return end
                if IsShiftKeyDown() then
                    if self:GetChecked() then
                        button.npcData.onlyImportantMine = (not button.npcData.onlyImportantMine) or nil
                    else
                        self:SetChecked(true)
                        self:GetScript("OnClick")(self)
                        button.npcData.onlyImportantMine = true
                    end
                    UpdateOnlyMineBadge(self, button.npcData.onlyImportantMine)
                    BBF.RefreshAllAuraFrames()
                    return
                end
                local isAll = IsControlKeyDown() and IsAltKeyDown()
                OpenColorPicker(isAll)
            end)
    
            -- CheckBox for Compacted
            if not button.checkBoxC then
                local checkBoxC = CreateFrame("CheckButton", nil, button, "UICheckButtonTemplate")
                checkBoxC:SetSize(24, 24)
                checkBoxC:SetPoint("RIGHT", button.checkBoxI, "LEFT", 3, 0)
                button.checkBoxC = checkBoxC
                CreateTooltipTwo(checkBoxC, L["Tooltip_Compact_Aura_Title"], L["Tooltip_Compacted_Aura"], L["Tooltip_Check_Frames_Below"], "ANCHOR_TOPRIGHT")
            end
            button.checkBoxC:SetChecked(button.npcData.compacted)
    
            -- CheckBox for Enlarged
            if not button.checkBoxE then
                local checkBoxE = CreateFrame("CheckButton", nil, button, "UICheckButtonTemplate")
                checkBoxE:SetSize(24, 24)
                checkBoxE:SetPoint("RIGHT", button.checkBoxC, "LEFT", 3, 0)
                checkBoxE:SetScript("OnClick", function(self)
                    button.npcData.enlarged = self:GetChecked() and true or nil
                    if not button.npcData.enlarged then
                        button.npcData.onlyEnlargeMine = nil
                        UpdateOnlyMineBadge(self, false)
                    end
                    button.checkBoxC:SetChecked(false)
                    button.npcData.compacted = false
                    BBF.RefreshAllAuraFrames()
                end)
                button.checkBoxC:SetScript("OnClick", function(self)
                    button.npcData.compacted = self:GetChecked() and true or nil
                    button.checkBoxE:SetChecked(false)
                    button.npcData.enlarged = false
                    button.npcData.onlyEnlargeMine = nil
                    UpdateOnlyMineBadge(button.checkBoxE, false)
                    BBF.RefreshAllAuraFrames()
                end)
                CreateTooltipTwo(checkBoxE, L["Enlarged_Aura_Icon"] .. " |A:ui-hud-minimap-zoom-in:22:22|a", L["Tooltip_Enlarged_Aura"], L["Tooltip_Check_Frames_Below"] .. "\n\n" .. L["Tooltip_Only_Enlarge_Mine"], "ANCHOR_TOPRIGHT")
                HookOnlyMineCheck(checkBoxE, L["Tooltip_Only_Enlarge_Mine"])
                checkBoxE:SetScript("OnMouseDown", function(self, mouseButton)
                    if mouseButton ~= "RightButton" or not IsShiftKeyDown() then return end
                    if self:GetChecked() then
                        button.npcData.onlyEnlargeMine = (not button.npcData.onlyEnlargeMine) or nil
                    else
                        self:SetChecked(true)
                        self:GetScript("OnClick")(self)
                        button.npcData.onlyEnlargeMine = true
                    end
                    UpdateOnlyMineBadge(self, button.npcData.onlyEnlargeMine)
                    BBF.RefreshAllAuraFrames()
                end)
                button.checkBoxE = checkBoxE
            end
            button.checkBoxE:SetChecked(button.npcData.enlarged)
            UpdateOnlyMineBadge(button.checkBoxE, button.npcData.enlarged and button.npcData.onlyEnlargeMine)
    
            -- CheckBox for "Only Mine"
            if not button.checkBoxOnlyMine then
                local checkBoxOnlyMine = CreateFrame("CheckButton", nil, button, "UICheckButtonTemplate")
                checkBoxOnlyMine:SetSize(24, 24)
                checkBoxOnlyMine:SetPoint("RIGHT", button.checkBoxE, "LEFT", 3, 0)
                checkBoxOnlyMine:SetScript("OnClick", function(self)
                    button.npcData.onlyMine = self:GetChecked() and true or nil
                    BBF.RefreshAllAuraFrames()
                end)
                button.checkBoxOnlyMine = checkBoxOnlyMine
                CreateTooltipTwo(checkBoxOnlyMine, L["Tooltip_Only_My_Aura"], nil, nil, "ANCHOR_TOPRIGHT")
            end
            button.checkBoxOnlyMine:SetChecked(button.npcData.onlyMine)
        end

        if listName == "auraBlacklist" then
            if not button.checkBoxShowMine then
                -- Create Checkbox Only Mine if not already created
                local checkBoxShowMine = CreateFrame("CheckButton", nil, button, "UICheckButtonTemplate")
                checkBoxShowMine:SetSize(24, 24)
                checkBoxShowMine:SetPoint("RIGHT", button, "RIGHT", -13, 0)
                CreateTooltipTwo(checkBoxShowMine, L["Tooltip_Show_Mine"], nil, nil, "ANCHOR_TOPRIGHT")

                -- Handler for the show mine checkbox
                checkBoxShowMine:SetScript("OnClick", function(self)
                    button.npcData.showMine = self:GetChecked() and true or nil
                    BBF.RefreshAllAuraFrames()
                end)

                -- Adjust text width and settings
                button.text:SetWidth(196)
                button.text:SetWordWrap(false)
                button.text:SetJustifyH("LEFT")

                -- Save the reference to the button
                button.checkBoxShowMine = checkBoxShowMine
            end
            button.checkBoxShowMine:SetChecked(button.npcData.showMine)
        end

        if button.checkBoxI then
            if button.checkBoxI:GetChecked() then
                SetImportantBoxColor(entryColors[1], entryColors[2], entryColors[3], entryColors[4])
                SetTextColor(entryColors[1], entryColors[2], entryColors[3], entryColors[4])
            else
                SetImportantBoxColor(0, 1, 0, 1)
                SetTextColor(1, 0.8196, 0, 1)
            end
        end

        if npc.id and not button.idTip then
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

        -- Update background colors
        updateBackgroundColors()

        return button
    end
    BBF["UpdateTextLine"..listName] = createOrUpdateTextLineButton

    local editBox = CreateFrame("EditBox", nil, subPanel, "InputBoxTemplate")
    editBox:SetSize((width and width - 62) or (322 - 62), 19)
    editBox:SetPoint("TOP", scrollFrame, "BOTTOM", -15, -5)
    editBox:SetAutoFocus(false)
    BBF[listName.."EditBox"] = editBox
    CreateTooltipTwo(editBox, L["Filter_Auras"], L["Tooltip_Filter_Auras"], nil, "ANCHOR_TOP")

    local function cleanUpEntry(entry)
        -- Iterate through each field in the entry
        for key, value in pairs(entry) do
            if value == false then
                entry[key] = nil
            end
        end
    end

    local function getSortedNpcList()
        local sortableNpcList = {}

        -- Iterate over the structure using pairs to access all entries
        local safeFilter = BBF.currentSearchFilter:gsub("([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1")
        for key, entry in pairs(listData) do
            cleanUpEntry(entry)
            -- Apply the search filter
            if BBF.currentSearchFilter == "" or (entry.name and entry.name:lower():match(safeFilter)) or (entry.id and tostring(entry.id):match(safeFilter)) then
                table.insert(sortableNpcList, entry)
            end
        end

        -- Sort the list alphabetically by the 'name' field, and then by 'id' if the names are the same
        table.sort(sortableNpcList, function(a, b)
            local nameA = a.name and a.name:lower() or ""
            local nameB = b.name and b.name:lower() or ""

            -- First, compare by name
            if nameA ~= nameB then
                return nameA < nameB
            end

            -- If names are the same, compare by id (sort low to high)
            local idA = a.id or math.huge
            local idB = b.id or math.huge
            return idA < idB
        end)

        return sortableNpcList
    end

    -- Function to update the list with batching logic
    local function refreshList()
        local sortedListData = getSortedNpcList()
        local totalEntries = #sortedListData
        local batchSize = 35  -- Number of entries to process per frame
        local currentIndex = 1

        local function processNextBatch()
            for i = currentIndex, math.min(currentIndex + batchSize - 1, totalEntries) do
                local npc = sortedListData[i]
                local button = createOrUpdateTextLineButton(npc, i, extraBoxes)
                textLines[i] = button
            end

            -- Hide any extra frames
            for i = totalEntries + 1, #framePool do
                if framePool[i] then
                    framePool[i]:Hide()
                end
            end

            -- Update the content frame height
            contentFrame:SetHeight(totalEntries * 20)
            updateBackgroundColors()

            -- Continue processing if there are more entries
            currentIndex = currentIndex + batchSize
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
            BBF.currentSearchFilter = searchText:lower()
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
        label:SetFont(fontMedium, 13)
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

            if noneText then
                local noneButton = rootDescription:CreateButton(noneText, function()
                    BBF.EndHoverPreview()
                    BetterBlizzFramesDB[settingKey] = nil
                    dropdown:SetDefaultText(noneText)
                    toggleFunc(nil)
                end)
                BBF.AddHoverPreview(rootDescription, noneButton, settingKey, nil, toggleFunc)
                rootDescription:CreateDivider()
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

local function CreateTextureDropdown(name, parentFrame, labelText, settingKey, toggleFunc, point, dropdownWidth, maxVisibleItems)
    maxVisibleItems = maxVisibleItems or 25  -- Default to 25 visible items if not provided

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
    dropdown:SetDefaultText(settingKey and BetterBlizzFramesDB[settingKey] or L["Select_Texture"])
    dropdown.Background:SetVertexColor(0.9,0.9,0.9)
    dropdown.Arrow:SetVertexColor(0.9,0.9,0.9)

    -- Initialize a unique texture pool for this dropdown
    dropdown.texturePool = {}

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
        end)

        dropdown:SetupMenu(GeneratorFunction)
    end)

    container:SetPoint("TOPLEFT", point.anchorFrame, "TOPLEFT", point.x, point.y)

    return dropdown, container
end

local function CreateSimpleDropdown(name, parentFrame, labelText, settingKey, optionsTable, toggleFunc, point, dropdownWidth)
    dropdownWidth = dropdownWidth or 155  -- Default dropdown width if not provided

    local function GetDisplayText(text)
        if text == nil and optionsTable[1] == "DEFAULT" then text = "DEFAULT" end
        if text == "DEFAULT" then return L["Default"] end
        if text == "" then return L["None"] end
        if text == "OUTLINE" then return L["Outline_Label"] end
        if text == "THICKOUTLINE" then return L["Thick_Outline"] end
        return text
    end

    -- Create container for label and dropdown
    local container = CreateFrame("Frame", nil, parentFrame)
    container:SetSize(dropdownWidth, 50)

    -- Create the dropdown button with the new dropdown template
    local dropdown = CreateFrame("DropdownButton", nil, parentFrame, "WowStyle1DropdownTemplate")
    dropdown:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", 0, 0)
    dropdown:SetWidth(dropdownWidth)
    dropdown:SetDefaultText(GetDisplayText(BetterBlizzFramesDB[settingKey]) or (L["Select"].." "..labelText))
    dropdown.Background:SetVertexColor(0.9, 0.9, 0.9)
    dropdown.Arrow:SetVertexColor(0.9, 0.9, 0.9)

    -- Create and position label
    local label = container:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall2")
    label:SetPoint("LEFT", container, "LEFT", -50, -12)
    label:SetText(labelText)
    dropdown.LabelText = label
    label:SetFont(fontMedium, 13)

    -- Define the generator function for the dropdown menu
    local function GeneratorFunction(owner, rootDescription)
        local itemHeight = 20  -- Each item's height
        local maxScrollExtent = math.min(#optionsTable + (optionsTable[1] == "DEFAULT" and 1 or 0), 25) * itemHeight
        rootDescription:SetScrollMode(maxScrollExtent)

        for _, option in ipairs(optionsTable) do
            local displayText = GetDisplayText(option)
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
            -- button:AddInitializer(function(button)
            --     button.Text:SetText(option)
            -- end)

            if option == "DEFAULT" then
                rootDescription:CreateDivider()
            end
        end
    end

    -- Reset dropdown contents when closed
    hooksecurefunc(dropdown, "OnMenuClosed", function()
        BBF.EndHoverPreview()
        dropdown:SetDefaultText(GetDisplayText(BetterBlizzFramesDB[settingKey]) or (L["Select"].." "..labelText))
    end)

    dropdown:SetupMenu(GeneratorFunction)
    container:SetPoint("TOPLEFT", point.anchorFrame, "TOPLEFT", point.x, point.y)

    return dropdown, container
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
        font = fontMedium,
        checkboxSize = 24,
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
    frame.streamerText:SetPoint("TOP", frame.coreText, "BOTTOM", 0, -30)
    frame.streamerText:SetText(L["Profile_Streamers"])
    do
        local file = GameFontNormal:GetFont()
        frame.coreText:SetFont(file, 15, "OUTLINE")
        frame.streamerText:SetFont(file, 15, "OUTLINE")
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

    frame.infoText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.infoText:SetPoint("BOTTOM", frame, "BOTTOM", 2, 50)
    frame.infoText:SetText(L["Profile_Info_Message"])
    frame.infoText:SetWidth(100)

    frame:SetSize(130, parent:GetHeight())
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

    -- Replace corner
    local atlasName = frame.NineSlice.TopLeftCorner:GetAtlas()
    if atlasName then
        local info = C_Texture.GetAtlasInfo(atlasName)
        if info then
            frame.NineSlice.TopRightCorner:Hide()
            local cornerReplacement = frame.NineSlice:CreateTexture(nil, "BORDER")
            cornerReplacement:SetSize(frame.NineSlice.TopRightCorner:GetSize())
            cornerReplacement:SetPoint("TOPRIGHT", frame.NineSlice.TopRightCorner, "TOPRIGHT", 4, 0)
            cornerReplacement:SetPoint("TOPLEFT", frame.NineSlice.TopEdge, "TOPRIGHT", 0, 0)
            cornerReplacement:SetTexture(info.file)
            cornerReplacement:SetTexCoord(info.rightTexCoord, info.leftTexCoord, info.topTexCoord, info.bottomTexCoord)
            frame.NineSlice.CornerReplacement = cornerReplacement
        end
    end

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
        f = CreateFrame("Frame", "BBFMoveNamesWindow", UIParent, "BasicFrameTemplateWithInset")
        f:SetSize(832, 320)
        f:SetFrameStrata("FULLSCREEN_DIALOG")
        BBF.TrackPopup(f)
        f:SetFrameLevel(550)
        f:SetClampedToScreen(true)
        f:SetToplevel(true)
        f:EnableMouse(true)
        f:SetMovable(true)
        f:RegisterForDrag("LeftButton")
        f:SetScript("OnDragStart", f.StartMoving)
        f:SetScript("OnDragStop", f.StopMovingOrSizing)

        f.title = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        f.title:SetPoint("TOP", f, "TOP", 0, -6)
        f.title:SetText(L["Move_Names"])

        local mirroredNames = CreateCheckbox("mirroredNames", L["Mirrored_Names"], f)
        mirroredNames:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -28)
        CreateTooltipTwo(mirroredNames, L["Mirrored_Names"], L["Tooltip_Mirrored_Names_Desc"])
        f.mirroredNames = mirroredNames
        mirroredNames:HookScript("OnClick", function(self)
            if self:GetChecked() and not BetterBlizzFramesDB.moveNames and BBF.moveNamesCheckbox then
                BBF.moveNamesCheckbox:Click()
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

local function OpenCDTextWindow(windowKey, frameName, title, prefix, apply, anchor, withFont)
    local f = BBF[windowKey]
    if f and f:IsShown() then
        f:Hide()
        return
    end
    if not f then
        f = CreateFrame("Frame", frameName, UIParent, "BasicFrameTemplateWithInset")
        f:SetSize(300, withFont and 396 or 226)
        f:SetFrameStrata("FULLSCREEN_DIALOG")
        BBF.TrackPopup(f)
        f:SetFrameLevel(550)
        f:SetClampedToScreen(true)
        f:SetToplevel(true)
        f:EnableMouse(true)
        f:SetMovable(true)
        f:RegisterForDrag("LeftButton")
        f:SetScript("OnDragStart", f.StartMoving)
        f:SetScript("OnDragStop", f.StopMovingOrSizing)

        f.title = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        f.title:SetPoint("TOP", f, "TOP", 0, -6)
        f.title:SetText(title)

        local function CreateColorSwatch(colorKey, label)
            local swatch = CreateFrame("Button", nil, f)
            swatch:SetSize(80, 18)
            swatch.colorTexture = swatch:CreateTexture(nil, "ARTWORK")
            swatch.colorTexture:SetSize(14, 14)
            swatch.colorTexture:SetPoint("LEFT", swatch, "LEFT", 2, 0)
            local border = swatch:CreateTexture(nil, "BACKGROUND")
            border:SetPoint("TOPLEFT", swatch.colorTexture, "TOPLEFT", -1, 1)
            border:SetPoint("BOTTOMRIGHT", swatch.colorTexture, "BOTTOMRIGHT", 1, -1)
            border:SetColorTexture(0.6, 0.6, 0.6, 1)
            local text = swatch:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
            text:SetPoint("LEFT", swatch.colorTexture, "RIGHT", 4, 0)
            text:SetText(label)
            function swatch.Refresh()
                swatch.colorTexture:SetColorTexture(unpack(BetterBlizzFramesDB[colorKey]))
            end
            swatch:SetScript("OnClick", function()
                BetterBlizzFramesDB[colorKey] = {unpack(BetterBlizzFramesDB[colorKey])}
                OpenColorOptions(BetterBlizzFramesDB[colorKey], function()
                    swatch.Refresh()
                    apply()
                end)
            end)
            swatch.Refresh()
            return swatch
        end

        local milliseconds = CreateCheckbox(prefix .. "Milliseconds", L["Show_Milliseconds"], f, nil, apply)
        milliseconds:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -28)
        CreateTooltipTwo(milliseconds, L["Show_Milliseconds"], L["Tooltip_Show_Milliseconds_Desc"])

        local lowColor = CreateColorSwatch(prefix .. "LowColor", L["Timer_Low_Color"])
        lowColor:SetPoint("TOPLEFT", f, "TOPLEFT", 18, -62)

        local mediumColor = CreateColorSwatch(prefix .. "BaseColor", L["Timer_Medium_Color"])
        mediumColor:SetPoint("LEFT", lowColor, "RIGHT", 12, 0)

        local highColor = CreateColorSwatch(prefix .. "HighColor", L["Timer_High_Color"])
        highColor:SetPoint("LEFT", mediumColor, "RIGHT", 12, 0)

        local threshold = CreateSlider(f, L["Timer_Low_Threshold"], 1, 20, 1, prefix .. "LowThreshold", "Offset", 180)
        threshold:SetPoint("TOP", f, "TOP", 0, -106)
        CreateTooltip(threshold, L["Tooltip_Timer_Low_Threshold"])

        local highThreshold = CreateSlider(f, L["Timer_Medium_Threshold"], 10, 120, 1, prefix .. "HighThreshold", "Offset", 180)
        highThreshold:SetPoint("TOP", threshold, "BOTTOM", 0, -26)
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

            if not BBF.CanFormatCooldownText() then
                for _, widget in ipairs({ milliseconds, lowColor, highColor, threshold, highThreshold }) do
                    widget:SetAlpha(0.5)
                    widget:SetEnabled(false)
                end
            end
        end

        local defaultButton = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
        defaultButton:SetSize(80, 22)
        defaultButton:SetPoint("BOTTOM", f, "BOTTOM", 0, 14)
        defaultButton:SetText(L["Default"])
        defaultButton:SetScript("OnClick", function()
            local db, defaults = BetterBlizzFramesDB, BBF.defaultSettings
            db[prefix .. "Milliseconds"] = defaults[prefix .. "Milliseconds"]
            db[prefix .. "BaseColor"] = {unpack(defaults[prefix .. "BaseColor"])}
            db[prefix .. "LowColor"] = {unpack(defaults[prefix .. "LowColor"])}
            db[prefix .. "HighColor"] = {unpack(defaults[prefix .. "HighColor"])}
            milliseconds:SetChecked(db[prefix .. "Milliseconds"] and true or false)
            mediumColor.Refresh()
            lowColor.Refresh()
            highColor.Refresh()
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

        KeepPopupInSettings(f, BetterBlizzFrames, "DIALOG", anchor)
        BBF[windowKey] = f
        f:Hide()
    end
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", anchor or BetterBlizzFrames, "BOTTOMLEFT", 0, -6)
    f:Show()
end

function BBF.OpenActionBarCDTextWindow(anchor)
    OpenCDTextWindow("ActionBarCDTextWindow", "BBFActionBarCDTextWindow", L["ActionBar_CD_Text_Color"], "actionBarCDText", BBF.ActionBarCooldownTextColor, anchor)
end

function BBF.OpenInterruptIconCDTextWindow(anchor)
    OpenCDTextWindow("InterruptIconCDTextWindow", "BBFInterruptIconCDTextWindow", L["Interrupt_Icon_Timer_Text"], "interruptIconCDText", BBF.UpdateInterruptIconTimers, anchor, true)
end

function BBF.OpenActionBarRangeWindow(anchor)
    local f = BBF.ActionBarRangeWindow
    if f and f:IsShown() then
        f:Hide()
        return
    end
    if not f then
        f = CreateFrame("Frame", "BBFActionBarRangeWindow", UIParent, "BasicFrameTemplateWithInset")
        f:SetSize(240, 128)
        f:SetFrameStrata("FULLSCREEN_DIALOG")
        BBF.TrackPopup(f)
        f:SetFrameLevel(550)
        f:SetClampedToScreen(true)
        f:SetToplevel(true)
        f:EnableMouse(true)
        f:SetMovable(true)
        f:RegisterForDrag("LeftButton")
        f:SetScript("OnDragStart", f.StartMoving)
        f:SetScript("OnDragStop", f.StopMovingOrSizing)

        f.title = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        f.title:SetPoint("TOP", f, "TOP", 0, -6)
        f.title:SetText(L["Range_Color"])

        local function CreateColorSwatch(colorKey, label)
            local swatch = CreateFrame("Button", nil, f)
            swatch:SetSize(90, 18)
            swatch.colorTexture = swatch:CreateTexture(nil, "ARTWORK")
            swatch.colorTexture:SetSize(14, 14)
            swatch.colorTexture:SetPoint("LEFT", swatch, "LEFT", 2, 0)
            local border = swatch:CreateTexture(nil, "BACKGROUND")
            border:SetPoint("TOPLEFT", swatch.colorTexture, "TOPLEFT", -1, 1)
            border:SetPoint("BOTTOMRIGHT", swatch.colorTexture, "BOTTOMRIGHT", 1, -1)
            border:SetColorTexture(0.6, 0.6, 0.6, 1)
            local text = swatch:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
            text:SetPoint("LEFT", swatch.colorTexture, "RIGHT", 4, 0)
            text:SetText(label)
            local function Refresh()
                swatch.colorTexture:SetColorTexture(unpack(BetterBlizzFramesDB[colorKey]))
            end
            swatch:SetScript("OnClick", function()
                BetterBlizzFramesDB[colorKey] = {unpack(BetterBlizzFramesDB[colorKey])}
                OpenColorOptions(BetterBlizzFramesDB[colorKey], function()
                    Refresh()
                    BBF.ActionBarRangeColor()
                end)
            end)
            Refresh()
            return swatch
        end

        local iconColor = CreateColorSwatch("actionBarRangeIconColor", L["Color"])
        iconColor:SetPoint("TOPLEFT", f, "TOPLEFT", 18, -34)

        local overlayColor = CreateColorSwatch("actionBarRangeOverlayColor", L["Color"])
        overlayColor:SetPoint("TOPLEFT", f, "TOPLEFT", 18, -34)

        local desaturate = CreateCheckbox("actionBarRangeDesaturate", L["Desaturate_Icon"], f, nil, BBF.ActionBarRangeColor)
        desaturate:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -56)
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

        KeepPopupInSettings(f, BetterBlizzFrames, "DIALOG", anchor)
        BBF.ActionBarRangeWindow = f
        f:Hide()
    end
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", anchor or BetterBlizzFrames, "BOTTOMLEFT", 0, -6)
    f:Show()
end

function BBF.OpenCastOnMeWindow(anchor)
    local f = BBF.CastOnMeWindow
    if f and f:IsShown() then
        f:Hide()
        return
    end
    if not f then
        f = CreateFrame("Frame", "BBFCastOnMeWindow", UIParent, "BasicFrameTemplateWithInset")
        f:SetSize(260, 96)
        f:SetFrameStrata("FULLSCREEN_DIALOG")
        BBF.TrackPopup(f)
        f:SetFrameLevel(550)
        f:SetClampedToScreen(true)
        f:SetToplevel(true)
        f:EnableMouse(true)
        f:SetMovable(true)
        f:RegisterForDrag("LeftButton")
        f:SetScript("OnDragStart", f.StartMoving)
        f:SetScript("OnDragStop", f.StopMovingOrSizing)

        f.title = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        f.title:SetPoint("TOP", f, "TOP", 0, -6)
        f.title:SetText(L["Castbar_Target_Highlight"])

        local glowIcon = CreateCheckbox("castBarTargetHighlightGlowIcon", L["Glow_Icon"], f, nil, BBF.UpdateCastOnMeHighlight)
        glowIcon:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -38)
        CreateTooltipTwo(glowIcon, L["Glow_Icon"], L["Tooltip_Glow_Icon_Desc"])

        local useColor = CreateCheckbox("castBarTargetHighlightUseColor", L["Use_Custom_Highlight_Color"], f, nil, BBF.UpdateCastOnMeHighlight)
        useColor:SetPoint("TOPLEFT", glowIcon, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
        CreateTooltipTwo(useColor, L["Use_Custom_Highlight_Color"], L["Tooltip_Use_Custom_Highlight_Color_Desc"])

        local swatch = CreateFrame("Button", nil, f)
        swatch:SetSize(18, 18)
        swatch:SetPoint("LEFT", useColor.Text, "RIGHT", 2, 0)
        swatch.colorTexture = swatch:CreateTexture(nil, "ARTWORK")
        swatch.colorTexture:SetSize(14, 14)
        swatch.colorTexture:SetPoint("LEFT", swatch, "LEFT", 2, 0)
        local border = swatch:CreateTexture(nil, "BACKGROUND")
        border:SetPoint("TOPLEFT", swatch.colorTexture, "TOPLEFT", -1, 1)
        border:SetPoint("BOTTOMRIGHT", swatch.colorTexture, "BOTTOMRIGHT", 1, -1)
        border:SetColorTexture(0.6, 0.6, 0.6, 1)
        local function Refresh()
            swatch.colorTexture:SetColorTexture(unpack(BetterBlizzFramesDB.castBarTargetHighlightColor))
        end
        local function UpdateSwatch()
            swatch:SetAlpha(BetterBlizzFramesDB.castBarTargetHighlightUseColor and 1 or 0.5)
        end
        useColor:HookScript("OnClick", UpdateSwatch)
        UpdateSwatch()
        swatch:SetScript("OnClick", function()
            if not BetterBlizzFramesDB.castBarTargetHighlightUseColor then return end
            BetterBlizzFramesDB.castBarTargetHighlightColor = {unpack(BetterBlizzFramesDB.castBarTargetHighlightColor)}
            OpenColorOptions(BetterBlizzFramesDB.castBarTargetHighlightColor, function()
                Refresh()
                BBF.UpdateCastOnMeHighlight()
            end)
        end)
        Refresh()

        KeepPopupInSettings(f, BetterBlizzFrames, "DIALOG", anchor)
        BBF.CastOnMeWindow = f
        f:Hide()
    end
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", anchor or BetterBlizzFrames, "BOTTOMLEFT", 0, -6)
    f:Show()
end

function BBF.OpenInterruptRangeWindow(anchor)
    local f = BBF.InterruptRangeWindow
    if f and f:IsShown() then
        f:Hide()
        return
    end
    if not f then
        f = CreateFrame("Frame", "BBFInterruptRangeWindow", UIParent, "BasicFrameTemplateWithInset")
        f:SetSize(240, 175)
        f:SetFrameStrata("FULLSCREEN_DIALOG")
        BBF.TrackPopup(f)
        f:SetFrameLevel(550)
        f:SetClampedToScreen(true)
        f:SetToplevel(true)
        f:EnableMouse(true)
        f:SetMovable(true)
        f:RegisterForDrag("LeftButton")
        f:SetScript("OnDragStart", f.StartMoving)
        f:SetScript("OnDragStop", f.StopMovingOrSizing)

        f.title = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        f.title:SetPoint("TOP", f, "TOP", 0, -6)
        f.title:SetText(L["Interrupt_Range_Color"])

        local function CreateColorSwatch(colorKey, label)
            local swatch = CreateFrame("Button", nil, f)
            swatch:SetSize(90, 18)
            swatch.colorTexture = swatch:CreateTexture(nil, "ARTWORK")
            swatch.colorTexture:SetSize(14, 14)
            swatch.colorTexture:SetPoint("LEFT", swatch, "LEFT", 2, 0)
            local border = swatch:CreateTexture(nil, "BACKGROUND")
            border:SetPoint("TOPLEFT", swatch.colorTexture, "TOPLEFT", -1, 1)
            border:SetPoint("BOTTOMRIGHT", swatch.colorTexture, "BOTTOMRIGHT", 1, -1)
            border:SetColorTexture(0.6, 0.6, 0.6, 1)
            local text = swatch:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
            text:SetPoint("LEFT", swatch.colorTexture, "RIGHT", 4, 0)
            text:SetText(label)
            local function Refresh()
                swatch.colorTexture:SetColorTexture(unpack(BetterBlizzFramesDB[colorKey]))
            end
            swatch:SetScript("OnClick", function()
                BetterBlizzFramesDB[colorKey] = {unpack(BetterBlizzFramesDB[colorKey])}
                OpenColorOptions(BetterBlizzFramesDB[colorKey], function()
                    Refresh()
                    BBF.RefreshInterruptIconRange()
                end)
            end)
            Refresh()
            return swatch
        end

        local own = CreateCheckbox("interruptIconRangeOwnSettings", L["Own_Settings"], f, nil, BBF.RefreshInterruptIconRange)
        own:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -30)
        CreateTooltipTwo(own, L["Own_Settings"], L["Tooltip_Interrupt_Range_Own_Desc"])

        local iconColor = CreateColorSwatch("interruptIconRangeIconColor", L["Color"])
        iconColor:SetPoint("TOPLEFT", own, "BOTTOMLEFT", 6, -2)

        local overlayColor = CreateColorSwatch("interruptIconRangeOverlayColor", L["Color"])
        overlayColor:SetPoint("TOPLEFT", own, "BOTTOMLEFT", 6, -2)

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
            local enabled = db.interruptIconRangeOwnSettings and true or false
            for _, widget in ipairs({ iconColor, overlayColor, desaturate, useOverlay }) do
                widget:SetAlpha(enabled and 1 or 0.5)
                if widget.SetMotionScriptsWhileDisabled then
                    widget:SetMotionScriptsWhileDisabled(true)
                end
                widget:SetEnabled(enabled)
            end
        end
        own:HookScript("OnClick", UpdateState)
        useOverlay:HookScript("OnClick", UpdateState)
        UpdateState()

        KeepPopupInSettings(f, BetterBlizzFrames, "DIALOG", anchor)
        BBF.InterruptRangeWindow = f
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

local function CreateColorBox(parent, colorVar, labelText, callback)
    local frame = CreateFrame("Frame", nil, parent)
    frame:SetSize(55, 20)

    local borderFrame = CreateFrame("Frame", nil, frame)
    borderFrame:SetSize(15, 15)
    borderFrame:SetPoint("LEFT", frame, "LEFT", 4, 0)

    local border = borderFrame:CreateTexture(nil, "OVERLAY", nil, 5)
    border:SetAtlas("talents-node-square-gray")
    border:SetAllPoints()

    local colorTexture = borderFrame:CreateTexture(nil, "OVERLAY")
    colorTexture:SetSize(12, 12)
    colorTexture:SetPoint("CENTER", borderFrame, "CENTER", 0, 0)
    colorTexture:SetColorTexture(unpack(BetterBlizzFramesDB[colorVar] or {1, 1, 1}))

    local text = frame:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    text:SetText(labelText)
    text:SetPoint("LEFT", borderFrame, "RIGHT", 3, 0)
    frame.text = text
    frame.colorTexture = colorTexture

    local function SetColor(r, g, b, a)
        BetterBlizzFramesDB[colorVar] = {r, g, b, a}
        colorTexture:SetColorTexture(r, g, b, a)
        if callback then
            callback()
        end
    end

    frame:EnableMouse(true)
    frame:SetScript("OnMouseDown", function(_, button)
        if button == "LeftButton" then
            local r, g, b, a = unpack(BetterBlizzFramesDB[colorVar] or {1, 1, 1, 1})
            a = a or 1
            ColorPickerFrame:SetupColorPickerAndShow({
                r = r, g = g, b = b, opacity = a,
                hasOpacity = true,
                swatchFunc = function()
                    local nr, ng, nb = ColorPickerFrame:GetColorRGB()
                    SetColor(nr, ng, nb, ColorPickerFrame:GetColorAlpha())
                end,
                opacityFunc = function()
                    local nr, ng, nb = ColorPickerFrame:GetColorRGB()
                    SetColor(nr, ng, nb, ColorPickerFrame:GetColorAlpha())
                end,
                cancelFunc = function()
                    SetColor(r, g, b, a)
                end,
            })
        elseif button == "RightButton" and IsShiftKeyDown() then
            local defaultColor = BBF.defaultSettings and BBF.defaultSettings[colorVar]
            if defaultColor then
                SetColor(unpack(defaultColor))
            end
        end
    end)

    return frame
end

local function CreateSettingsPopup(name, title, width, height)
    local f = CreateFrame("Frame", name, UIParent, "DefaultPanelFlatTemplate")
    f:SetSize(width, height)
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

    KeepPopupInSettings(f, BetterBlizzFrames, "DIALOG")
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
        f = CreateSettingsPopup("BBF" .. windowKey, title, 240, 436)

        local previewBox = CreateBorderedFrame(f, 204, 104, 0, 0, f)
        previewBox:ClearAllPoints()
        previewBox:SetPoint("BOTTOM", f, "BOTTOM", 2, 14)
        previewBox:SetFrameLevel(f:GetFrameLevel() + 1)
        local previewTitle = previewBox:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        previewTitle:SetPoint("TOP", previewBox, "TOP", 0, -7)
        previewTitle:SetFont(fontMedium, 13)
        previewTitle:SetText(L["Preview"])

        local preview = CreateFrame("Button", nil, previewBox)
        preview:SetSize(30, 30)
        preview:SetPoint("BOTTOM", previewBox, "BOTTOM", 0, 28)
        preview.icon = preview:CreateTexture(nil, "ARTWORK")
        preview.icon:SetAllPoints(preview)
        preview.icon:SetTexture("Interface\\Icons\\Spell_Frost_Frost")

        local mask = preview:CreateMaskTexture()
        mask:SetAtlas("UI-HUD-ActionBar-IconFrame-Mask", false, nil, nil, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        mask:SetSize(45, 45)
        mask:SetPoint("CENTER", preview.icon, "CENTER")
        preview.icon:AddMaskTexture(mask)

        local border = preview:CreateTexture(nil, "OVERLAY")
        preview.bbfBorder = border
        border:SetTexture("Interface\\Buttons\\UI-Quickslot2")
        border:SetTexCoord(0.1875, 0.796875, 0.1875, 0.796875)
        border:SetAlpha(0.5)
        border:SetSize(33.3, 33.3)
        border:SetPoint("CENTER", preview, "CENTER", 0, 0)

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
        effectLabel:SetFont(fontMedium, 13)
        effect.LabelText = effectLabel
        effect:SetupMenu(function(_, rootDescription)
            rootDescription:CreateTitle(L["Finish_Effect_Combine"])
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
        useColor:SetPoint("TOPLEFT", f, "TOPLEFT", 21, -190)
        CreateTooltipTwo(useColor, L["Finish_Effect_Use_Color"], L["Tooltip_Finish_Effect_Use_Color"])

        local previewTimer
        local color = CreateColorBox(f, prefix .. "Color", "", function()
            if previewTimer then previewTimer:Cancel() end
            previewTimer = C_Timer.NewTimer(0.3, Preview)
        end)
        color:SetWidth(22)
        color:SetPoint("LEFT", useColor.Text, "RIGHT", 0, 0)

        local solid = CreateCheckbox(prefix .. "Solid", L["Finish_Effect_Solid"], f, nil, apply)
        solid:SetPoint("TOPLEFT", f, "TOPLEFT", 21, -214)
        CreateTooltipTwo(solid, L["Finish_Effect_Solid"], L["Tooltip_Finish_Effect_Solid"])
        solid:HookScript("OnClick", Preview)

        local longAlert = CreateCheckbox(prefix .. "LongAlert", L["Finish_Effect_Long_Alert"], f, nil, apply)
        longAlert:SetPoint("TOPLEFT", f, "TOPLEFT", 21, -238)
        CreateTooltipTwo(longAlert, L["Finish_Effect_Long_Alert"], L["Tooltip_Finish_Effect_Long_Alert"])

        local longMinutes = CreateSlider(f, L["Finish_Effect_Long_Minutes"], 1, 10, 0.5, prefix .. "LongAlertMinutes", "Offset", 190)
        longMinutes:SetPoint("TOP", f, "TOP", 0, -282)
        CreateTooltipTwo(longMinutes, L["Finish_Effect_Long_Minutes"], L["Tooltip_Finish_Effect_Long_Minutes"])
        longMinutes.searchParentKey = prefix .. "LongAlert"
        longMinutes:HookScript("OnMouseUp", function(self)
            if self:IsEnabled() then PreviewAlert() end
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

function BBF.OpenArenaNamesWindow(anchor)
    local f = BBF.ArenaNamesWindow
    if not f then
        f = CreateSettingsPopup("BBFArenaNamesWindow", L["Arena_Names"], 290, 112)

        local targetAndFocusArenaNames = CreateCheckbox("targetAndFocusArenaNames", L["Target_And_Focus_Arena_Names"], f)
        targetAndFocusArenaNames:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -30)
        CreateTooltipTwo(targetAndFocusArenaNames, L["Arena_Names"], L["Tooltip_Target_Focus_Arena_Names_Desc"])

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
        CreateTooltip(shortArenaSpecName, L["Tooltip_Short_Arena_Spec_Name"])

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
    local positionSliders = {}
    for _, def in ipairs({
        { L["CC_Scale"], 0.4, 1.5, 0.01, "lossOfControlScale" },
        { L["X_Offset"], -400, 400, 1, "lossOfControlXPos", true },
        { L["Y_Offset"], -400, 400, 1, "lossOfControlYPos", true },
        { L["Text_Scale"], 0.5, 3, 0.05, "lossOfControlTextScale" },
    }) do
        local widget = Slider(def[1], def[2], def[3], def[4], def[5], nil, LEFT_SLIDER_X, SLIDER_WIDTH)
        if def[6] then
            widget.integerOnly = true
            positionSliders[def[5]] = widget
        end
        y = y - 32
    end
    function BBF.LoCPositionChanged()
        for element, widget in pairs(positionSliders) do
            local value = db[element] or 0
            local low, high = widget:GetMinMaxValues()
            if value < low or value > high then
                widget:SetMinMaxValues(math.min(value - 30, low), math.max(value + 30, high))
            end
            widget:SetValue(value)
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
        "lossOfControlShowSecondIcon", "lossOfControlSecondIconInterruptsOnly", "lossOfControlShowSchool", "showCooldownOnLoC", "lossOfControlReverseSwipe",
        "lossOfControlCountdown", "lossOfControlTimerMilliseconds", "lossOfControlHideTimer", "lossOfControlHideName",
        "lossOfControlFont", "lossOfControlNumberFont",
        "lossOfControlTimerLowColor", "lossOfControlTimerBaseColor", "lossOfControlTimerHighColor",
        "lossOfControlTimerLowThreshold", "lossOfControlTimerHighThreshold",
        "lossOfControlTextScale", "lossOfControlTimerScale", "lossOfControlCountdownScale",
        "lossOfControlTextPosition", "lossOfControlSecondaryPosition", "lossOfControlSecondIconScale",
        "lossOfControlScale", "lossOfControlXPos", "lossOfControlYPos",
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

    local profilesFrame = guiProfiles()

    local bgImg = BetterBlizzFrames:CreateTexture(nil, "BACKGROUND")
    bgImg:SetColorTexture(0,0,0,0.4)
    bgImg:SetPoint("CENTER", BetterBlizzFrames, "CENTER", -8, 4)
    bgImg:SetSize(680, 610)
    --bgImg:SetAlpha(0.4)
    --bgImg:SetVertexColor(0,0,0)


    if BetterBlizzFrames.titleText then
        BetterBlizzFrames.titleText:Hide()
        BetterBlizzFrames.loadGUI:Hide()
    end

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






    local hideArenaFrames = CreateCheckbox("hideArenaFrames", L["Hide_Arena_Frames"], BetterBlizzFrames, nil, BBF.HideArenaFrames)
    hideArenaFrames:SetPoint("TOPLEFT", settingsText, "BOTTOMLEFT", -24, pixelsOnFirstBox)
    hideArenaFrames:HookScript("OnClick", function(self)
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)
    CreateTooltip(hideArenaFrames, L["Tooltip_Hide_Arena_Frames"])

    -- local hideBossFrames = CreateCheckbox("hideBossFrames", L["Hide_Boss_Frames"], BetterBlizzFrames, nil, BBF.HideArenaFrames)
    -- hideBossFrames:SetPoint("TOPLEFT", hideArenaFrames, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    -- CreateTooltip(hideBossFrames, "Hide the Blizzard Boss Frames that are underneath the minimap.")
    -- notWorking(hideBossFrames, true)

    -- local hideBossFramesParty = CreateCheckbox("hideBossFramesParty", L["Party"], BetterBlizzFrames, nil, BBF.HideArenaFrames)
    -- hideBossFramesParty:SetPoint("LEFT", hideBossFrames.text, "RIGHT", 0, 0)
    -- CreateTooltip(hideBossFramesParty, "Hide Boss Frames in Party", "ANCHOR_LEFT")

    -- local hideBossFramesRaid = CreateCheckbox("hideBossFramesRaid", L["Raid"], BetterBlizzFrames, nil, BBF.HideArenaFrames)
    -- hideBossFramesRaid:SetPoint("LEFT", hideBossFramesParty.text, "RIGHT", 0, 0)
    -- CreateTooltip(hideBossFramesRaid, "Hide Boss Frames in Raid", "ANCHOR_LEFT")

    -- hideBossFrames:HookScript("OnClick", function(self)
    --     if self:GetChecked() then
    --         BetterBlizzFramesDB.overShieldsCompact = true
    --         BetterBlizzFramesDB.hideBossFramesParty = true
    --         hideBossFramesParty:SetAlpha(1)
    --         hideBossFramesParty:Enable()
    --         hideBossFramesParty:SetChecked(true)
    --         hideBossFramesRaid:SetAlpha(1)
    --         hideBossFramesRaid:Enable()
    --         hideBossFramesRaid:SetChecked(true)
    --     else
    --         BetterBlizzFramesDB.overShieldsCompact = false
    --         BetterBlizzFramesDB.hideBossFramesParty = false
    --         hideBossFramesParty:SetAlpha(0)
    --         hideBossFramesParty:Disable()
    --         hideBossFramesParty:SetChecked(false)
    --         hideBossFramesRaid:SetAlpha(0)
    --         hideBossFramesRaid:Disable()
    --         hideBossFramesRaid:SetChecked(false)
    --         BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    --     end
    -- end)

    -- if not BetterBlizzFramesDB.hideBossFrames then
    --     hideBossFramesParty:SetAlpha(0)
    --     hideBossFramesParty:Disable()
    --     hideBossFramesRaid:SetAlpha(0)
    --     hideBossFramesRaid:Disable()
    -- end

    local playerFrameOCD = CreateCheckbox("playerFrameOCD", L["OCD_Tweaks"], BetterBlizzFrames, nil, BBF.FixStupidBlizzPTRShit)
    playerFrameOCD:SetPoint("TOPLEFT", hideArenaFrames, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(playerFrameOCD, L["OCD_Tweaks"], L["Tooltip_OCD_Tweaks_Classic"])
    playerFrameOCD:SetScript("OnMouseDown", function(self, button)
        if button == "RightButton" and BetterBlizzFramesDB.playerFrameOCD then
            BetterBlizzFramesDB.playerFrameOCDZoom = not BetterBlizzFramesDB.playerFrameOCDZoom
            BBF.ActionBarIconZoom()
        end
    end)

    -- local playerFrameOCDTextureBypass = CreateCheckbox("playerFrameOCDTextureBypass", L["OCD_Skip_Bars"], BetterBlizzFrames, nil, BBF.HideFrames)
    -- playerFrameOCDTextureBypass:SetPoint("LEFT", playerFrameOCD.text, "RIGHT", 0, 0)
    -- CreateTooltip(playerFrameOCDTextureBypass, "If healthbars & manabars look weird enable this to skip\nadjusting them and only fix portraits + Name Background")
    -- notWorking(playerFrameOCDTextureBypass, true)

    -- playerFrameOCD:HookScript("OnClick", function(self)
    --     if self:GetChecked() then
    --         playerFrameOCDTextureBypass:Enable()
    --         playerFrameOCDTextureBypass:SetAlpha(1)
    --     else
    --         BetterBlizzFramesDB.playerFrameOCDTextureBypass = false
    --         playerFrameOCDTextureBypass:SetChecked(false)
    --         playerFrameOCDTextureBypass:Disable()
    --         playerFrameOCDTextureBypass:SetAlpha(0)
    --     end
    -- end)

    -- if not BetterBlizzFramesDB.playerFrameOCD then
    --     playerFrameOCDTextureBypass:Disable()
    --     playerFrameOCDTextureBypass:SetAlpha(0)
    -- end

    local lossOfControlTweaks = CreateCheckbox("enableLoCFrame", L["Loss_Of_Control_Tweaks"], BetterBlizzFrames, nil, function()
        if BBF.LoC.Supported() then
            BBF.RefreshLossOfControl()
        elseif BetterBlizzFramesDB.enableLoCFrame then
            BBF.SetupLoCFrame()
        else
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)
    lossOfControlTweaks:SetPoint("TOPLEFT", playerFrameOCD, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    SetupLossOfControlToggle(lossOfControlTweaks, BBF.CreateLossOfControlWindow())

    local darkModeUi = CreateCheckbox("darkModeUi", L["Dark_Mode"], BetterBlizzFrames)
    darkModeUi:SetPoint("TOPLEFT", lossOfControlTweaks, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    darkModeUi:HookScript("OnClick", function()
        BBF.DarkmodeFrames(true)
    end)
    CreateTooltip(darkModeUi, L["Tooltip_Dark_Mode"])

    local darkModeSliderPending
    local darkModeOptions = CreateMultiSelectDropdown(L["Dark_Mode_Options"], BetterBlizzFrames, {
        { key = "darkModeUnitFrames", label = L["Dark_Mode_UnitFrames"], tooltip = L["Tooltip_Dark_Mode_UnitFrames_Desc"], onChange = function(value)
            BBF.DarkmodeFrames(true)
        end },
        { key = "darkModeActionBars", label = L["ActionBars"], tooltip = L["Dark_Borders_ActionBars"], onChange = function(value)
            BBF.DarkmodeFrames(true)
        end },
        { key = "darkModeCastbars", label = L["Castbars"], tooltip = L["Dark_Borders_Castbars"], onChange = function(value)
            BBF.DarkmodeFrames(true)
        end },
        { key = "darkModeUiAura", label = L["Auras"], tooltipTitle = L["Tooltip_Dark_Mode_Auras"], tooltip = L["Tooltip_Dark_Mode_Auras_Desc"], onChange = function(value)
            BBF.DarkmodeFrames(true)
            if BetterBlizzFramesDB.playerAuraFiltering then
                BBF.RefreshAllAuraFrames()
            end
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
        end, L["Dark_Mode_Value"], L["Tooltip_Dark_Mode_Color"])
        rootDescription:CreateDivider()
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










    local playerFrameText = BetterBlizzFrames:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    playerFrameText:SetPoint("TOPLEFT", mainGuiAnchor, "BOTTOMLEFT", 0, editModeIntroduced and -160 or -150)
    playerFrameText:SetText(L["Player_Frame"])
    playerFrameText:SetFont(fontLarge, 16)
    playerFrameText:SetTextColor(1,1,1)
    local playerFrameIcon = BetterBlizzFrames:CreateTexture(nil, "ARTWORK")
    playerFrameIcon:SetAtlas("groupfinder-icon-friend")
    playerFrameIcon:SetSize(28, 28)
    playerFrameIcon:SetPoint("RIGHT", playerFrameText, "LEFT", -0.5, 0)

    if not editModeIntroduced then
        local playerFrameScale = CreateSlider(BetterBlizzFrames, L["Size"], 0.7, 1.4, 0.01, "playerFrameScale", nil, 120)
        playerFrameScale:SetPoint("TOP", playerFrameText, "BOTTOM", -4, -13)
        CreateTooltipTwo(playerFrameScale, L["Tooltip_PlayerFrame_Size_Title"], L["Tooltip_PlayerFrame_Size_Desc"], L["Tooltip_Right_Click_Input_Value"])
    end

    local playerFrameClickthrough = CreateCheckbox("playerFrameClickthrough", L["Clickthrough"], BetterBlizzFrames, nil, BBF.ClickthroughFrames)
    playerFrameClickthrough:SetPoint("TOPLEFT", playerFrameText, "BOTTOMLEFT", -24, editModeIntroduced and -1 or -26)
    CreateTooltipTwo(playerFrameClickthrough, L["Clickthrough"], L["Tooltip_Clickthrough"])

    local textures = 3
    local playerEliteFrame = CreateCheckbox("playerEliteFrame", L["Elite_Texture"], BetterBlizzFrames)
    playerEliteFrame:SetPoint("TOPLEFT", playerFrameClickthrough, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    playerEliteFrame:HookScript("OnClick", function(self)
        BBF.PlayerElite(BetterBlizzFramesDB.playerEliteFrameMode)
    end)
    playerEliteFrame:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            BetterBlizzFramesDB["playerEliteFrameMode"] = BetterBlizzFramesDB["playerEliteFrameMode"] % textures + 1
            BBF.PlayerElite(BetterBlizzFramesDB["playerEliteFrameMode"])
        end
    end)
    CreateTooltipTwo(playerEliteFrame, L["Show_Elite_Texture"], string.format(L["Tooltip_Show_Elite_Texture_Desc"], textures))

    local playerReputationColor = CreateCheckbox("playerReputationColor", L["Add_Name_Bg_Classic"], BetterBlizzFrames, nil, BBF.PlayerReputationColor)
    playerReputationColor:SetPoint("TOPLEFT", playerEliteFrame, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(playerReputationColor, L["Tooltip_Add_Name_Bg_Classic"] .. " |A:UI-HUD-UnitFrame-Target-PortraitOn-Type:18:98|a")

    local playerReputationClassColor = CreateCheckbox("playerReputationClassColor", L["Class_Color_Combo"], BetterBlizzFrames, nil, BBF.PlayerReputationColor)
    playerReputationClassColor:SetPoint("LEFT", playerReputationColor.text, "RIGHT", 5, 0)
    playerReputationClassColor.searchParentKey = "playerReputationColor"
    CreateTooltip(playerReputationClassColor, L["Tooltip_Class_Color_Reputation"])
    playerReputationColor:HookScript("OnClick", function(self)
        if self:GetChecked() then
            playerReputationClassColor:Enable()
            playerReputationClassColor:SetAlpha(1)
        else
            playerReputationClassColor:Disable()
            playerReputationClassColor:SetAlpha(0)
        end
    end)
    if not BetterBlizzFramesDB.playerReputationColor then
        playerReputationClassColor:SetAlpha(0)
        playerReputationClassColor:Disable()
    end

    local hidePlayerName = CreateCheckbox("hidePlayerName", L["Hide_Names"], BetterBlizzFrames)
    hidePlayerName:SetPoint("TOPLEFT", playerReputationColor, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    hidePlayerName:HookScript("OnClick", function(self)
        BBF.UpdateUserTargetSettings()
        if self:GetChecked() then
            PlayerFrame.bbfName:SetAlpha(0)
        else
            if UnitExists("player") then
                PlayerFrame.bbfName:SetText(GetUnitName("player"))
            end
            PlayerFrame.bbfName:SetAlpha(1)
        end
    end)

    local hidePlayerRestAnimation = CreateCheckbox("hidePlayerRestAnimation", L["Hide_Zzz_Rest_Animation"], BetterBlizzFrames, nil, BBF.HideFrames)
    hidePlayerRestAnimation:SetPoint("TOPLEFT", hidePlayerName, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hidePlayerRestAnimation, L["Tooltip_Hide_Zzz_Rest"])

    local hidePlayerRestGlow = CreateCheckbox("hidePlayerRestGlow", L["Hide_Rest_Glow"], BetterBlizzFrames, nil, BBF.HideFrames)
    hidePlayerRestGlow:SetPoint("TOPLEFT", hidePlayerRestAnimation, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hidePlayerRestGlow, L["Tooltip_Hide_Rest_Glow"] .. " |A:UI-HUD-UnitFrame-Player-PortraitOn-Status:30:80|a")

    local hideMultiGroupFrame = CreateCheckbox("hideMultiGroupFrame", L["Hide_MultiGroup_Icon"], BetterBlizzFrames, nil, BBF.HideFrames)
    hideMultiGroupFrame:SetPoint("TOPLEFT", hidePlayerRestGlow, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hideMultiGroupFrame, L["Tooltip_Hide_MultiGroup_Icon_Desc"])

    local hideCombatIcon = CreateCheckbox("hideCombatIcon", L["Hide_Combat_Icon"], BetterBlizzFrames, nil, BBF.HideFrames)
    hideCombatIcon:SetPoint("TOPLEFT", hideMultiGroupFrame, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    local textureStringWithCoords = GenerateTextureString(130936, 32, 32, 0.5, 1, 0, 0.484375, 256, 256)
    CreateTooltip(hideCombatIcon, L["Tooltip_Hide_Combat_Icon"] .. textureStringWithCoords)

    local hideGroupIndicator = CreateCheckbox("hideGroupIndicator", L["Hide_Group_Indicator"], BetterBlizzFrames, nil, BBF.HideFrames)
    hideGroupIndicator:SetPoint("TOPLEFT", hideCombatIcon, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hideGroupIndicator, L["Tooltip_Hide_Group_Indicator"])

    local hidePlayerLeaderIcon = CreateCheckbox("hidePlayerLeaderIcon", L["Hide_Leader_Icon"], BetterBlizzFrames, nil, BBF.HideFrames)
    hidePlayerLeaderIcon:SetPoint("TOPLEFT", hideGroupIndicator, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    local leaderIcon = GenerateTextureString(132062, 32, 32)
    CreateTooltip(hidePlayerLeaderIcon, L["Tooltip_Hide_Leader_Icon"]..leaderIcon)

    -- local hidePlayerGuideIcon = CreateCheckbox("hidePlayerGuideIcon", L["Hide_Guide_Icon"], BetterBlizzFrames, nil, BBF.HideFrames)
    -- hidePlayerGuideIcon:SetPoint("LEFT", hidePlayerLeaderIcon.text, "RIGHT", 0, 0)
    -- CreateTooltip(hidePlayerGuideIcon, "Hide the guide icon from PlayerFrame.|A:UI-HUD-UnitFrame-Player-Group-GuideIcon:22:22|a")
    -- notWorking(hidePlayerGuideIcon, true)

    local hidePlayerLevelText = CreateCheckbox("hidePlayerLevelText", L["Hide_Player_Level"], BetterBlizzFrames, nil, BBF.HideFrames)
    hidePlayerLevelText:SetPoint("TOPLEFT", hidePlayerLeaderIcon, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hidePlayerLevelText, L["Hide_Player_Level"], L["Tooltip_Hide_Player_Level"])
    hidePlayerLevelText:HookScript("OnClick", function(self)
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local hidePvpTimerText = CreateCheckbox("hidePvpTimerText", L["Hide_PvP_Timer"], BetterBlizzFrames, nil, BBF.HideFrames)
    hidePvpTimerText:SetPoint("TOPLEFT", hidePlayerLevelText, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hidePvpTimerText, L["Tooltip_Hide_PvP_Timer_Desc"])

    local hidePlayerPower = CreateCheckbox("hidePlayerPower", L["Hide_Resource_Power"], BetterBlizzFrames, nil, BBF.HideFrames)
    hidePlayerPower:SetPoint("TOPLEFT", hidePvpTimerText, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hidePlayerPower, L["Hide_Resource_Power"], L["Tooltip_Hide_Resource_Power_Desc"])

    local classOptionsFrame
    local function OpenClassSpecificWindow()
        if not classOptionsFrame then
            classOptionsFrame = CreateFrame("Frame", "ClassOptionsFrame", UIParent, "BasicFrameTemplateWithInset")
            classOptionsFrame:SetSize(185, 210)
            classOptionsFrame:SetPoint("CENTER")
            classOptionsFrame:SetFrameStrata("FULLSCREEN_DIALOG")
            BBF.TrackPopup(classOptionsFrame)
            classOptionsFrame:SetFrameLevel(550)
            classOptionsFrame:SetMovable(true)
            classOptionsFrame:EnableMouse(true)
            classOptionsFrame:RegisterForDrag("LeftButton")
            classOptionsFrame:SetScript("OnDragStart", classOptionsFrame.StartMoving)
            classOptionsFrame:SetScript("OnDragStop", classOptionsFrame.StopMovingOrSizing)
            classOptionsFrame.title = classOptionsFrame:CreateFontString(nil, "OVERLAY")
            classOptionsFrame.title:SetFontObject("GameFontHighlight")
            classOptionsFrame.title:SetPoint("LEFT", classOptionsFrame.TitleBg, "LEFT", 5, 0)
            classOptionsFrame.title:SetText(L["Class_Specific_Options"])

            local classes = {
                { classID = 11, var = "hidePlayerPowerNoDruid", color = RAID_CLASS_COLORS["DRUID"] },
                { classID = 4, var = "hidePlayerPowerNoRogue", color = RAID_CLASS_COLORS["ROGUE"] },
                { classID = 9, var = "hidePlayerPowerNoWarlock", color = RAID_CLASS_COLORS["WARLOCK"] },
                { classID = 2, var = "hidePlayerPowerNoPaladin", color = RAID_CLASS_COLORS["PALADIN"] },
                { classID = 6, var = "hidePlayerPowerNoDeathKnight", color = RAID_CLASS_COLORS["DEATHKNIGHT"] },
                --{ classID = 13, var = "hidePlayerPowerNoEvoker", color = RAID_CLASS_COLORS["EVOKER"] },
                { classID = 8, var = "hidePlayerPowerNoMage", color = RAID_CLASS_COLORS["MAGE"] },
                { classID = 5, var = "hidePlayerPowerNoPriest", color = RAID_CLASS_COLORS["PRIEST"] },
                { classID = 10, var = "hidePlayerPowerNoMonk", color = RAID_CLASS_COLORS["MONK"] },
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
            -- Toggle visibility of the frame when the function is called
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

    local colorPetAfterOwner = CreateCheckbox("colorPetAfterOwner", L["Color_Pet_After_Player_Class"], BetterBlizzFrames)
    colorPetAfterOwner:SetPoint("TOPLEFT", hidePetName, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    colorPetAfterOwner:HookScript("OnClick", function (self)
        BBF.UpdateFrames()
    end)

    local hidePetText = CreateCheckbox("hidePetText", L["Hide_Pet_Statusbar_Text"], BetterBlizzFrames, nil, BBF.HideFrames)
    hidePetText:SetPoint("TOPLEFT", colorPetAfterOwner, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hidePetText, L["Hide_Pet_Statusbar_Text"], L["Tooltip_Hide_Pet_Statusbar_Text_Desc"])

    local partyFrameText = BetterBlizzFrames:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    partyFrameText:SetPoint("TOPLEFT", mainGuiAnchor, "BOTTOMLEFT", 0, -410)
    partyFrameText:SetText(L["Party_Frame"])
    partyFrameText:SetFont(fontLarge, 16)
    partyFrameText:SetTextColor(1,1,1)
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

    local betterDefaultPartyFrames = CreateCheckbox("betterDefaultPartyFrames", L["Larger_Frames"], BetterBlizzFrames, nil, BBF.BiggerDefaultPartyFrames)
    betterDefaultPartyFrames:SetPoint("LEFT", showPartyCastbar.text, "RIGHT", 0, 0)
    CreateTooltipTwo(betterDefaultPartyFrames, L["Larger_Frames"], L["Tooltip_Better_Frames_Desc"])
    betterDefaultPartyFrames:HookScript("OnClick", function(self)
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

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


    local hidePartyFramesInArena = CreateCheckbox("hidePartyFramesInArena", L["Hide_Party_in_Arena_GEX"], BetterBlizzFrames, nil, BBF.HidePartyInArena)
    hidePartyFramesInArena:SetPoint("TOPLEFT", showPartyCastbar, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hidePartyFramesInArena, L["Tooltip_Hide_Party_in_Arena_GEX"]) 
    notWorking(hidePartyFramesInArena, true)

    local partyHideEntries = {}
    do
        local partyHideHolder = CreateFrame("Frame", nil, BetterBlizzFrames)
        partyHideHolder:Hide()

        local hidePartyNames = CreateCheckbox("hidePartyNames", L["Hide_Names"], partyHideHolder)
        hidePartyNames:HookScript("OnClick", function(self)
            BBF.AllNameChanges()
        end)

        local hidePartyAggroHighlight = CreateCheckbox("hidePartyAggroHighlight", L["Hide_Aggro_Highlight"], partyHideHolder, nil, BBF.HideFrames)
        CreateTooltip(hidePartyAggroHighlight, L["Tooltip_Hide_Party_Aggro_Highlight"])

        local hidePartyRoles = CreateCheckbox("hidePartyRoles", L["Hide_Role_Icons"], partyHideHolder)
        hidePartyRoles:HookScript("OnClick", function(self)
            BBF.UpdateUserTargetSettings()
            if self:GetChecked() then
                for i = 1, 5 do
                    local roleIcon = _G["CompactPartyFrameMember"..i.."RoleIcon"]
                    local roleIconRaid = _G["CompactRaidFrame"..i.."RoleIcon"]
                    if roleIcon then
                        roleIcon:SetAlpha(0)
                    end
                    if roleIconRaid then
                        roleIconRaid:SetAlpha(0)
                    end
                end
            else
                for i = 1, 5 do
                    local roleIcon = _G["CompactPartyFrameMember"..i.."RoleIcon"]
                    local roleIconRaid = _G["CompactRaidFrame"..i.."RoleIcon"]
                    if roleIcon then
                        roleIcon:SetAlpha(1)
                    end
                    if roleIconRaid then
                        roleIconRaid:SetAlpha(1)
                    end
                end
            end
        end)
        CreateTooltip(hidePartyRoles, L["Tooltip_Hide_Role_Icons_Desc"])

        local hidePartyFrameTitle = CreateCheckbox("hidePartyFrameTitle", L["Hide_CompactPartyFrame_Title"], partyHideHolder, nil, BBF.HideFrames)
        CreateTooltip(hidePartyFrameTitle, L["Tooltip_Hide_CompactPartyFrame_Title"])

        local hideRaidFrameManager = CreateCheckbox("hideRaidFrameManager", L["Hide_RaidFrameManager"], partyHideHolder, nil, BBF.HideFrames)
        CreateTooltip(hideRaidFrameManager, L["Tooltip_Hide_RaidFrameManager"])

        local hideRaidFrameContainerBorder = CreateCheckbox("hideRaidFrameContainerBorder", L["Hide_Container_Border"], partyHideHolder, nil, BBF.HideFrames)
        CreateTooltipTwo(hideRaidFrameContainerBorder, L["Hide_CompactRaidFrame_Container_Border"], L["Tooltip_Hide_Container_Border_Desc"])

        for _, box in ipairs({ hidePartyNames, hidePartyRoles, hidePartyAggroHighlight, hidePartyFrameTitle, hideRaidFrameContainerBorder, hideRaidFrameManager }) do
            for i = #checkBoxList, 1, -1 do
                if checkBoxList[i].checkbox == box then
                    table.remove(checkBoxList, i)
                end
            end
            local label = box.Text:GetText()
            local tooltip = box.tooltipMainText or box.tooltipTitle
            table.insert(partyHideEntries, { key = box.dbKey, checkbox = box, label = label, tooltipTitle = box.tooltipMainText and box.tooltipTitle or label, tooltip = tooltip })
        end
    end

    local partyHideOptions = CreateMultiSelectDropdown(L["Hide_Options"], BetterBlizzFrames, partyHideEntries, 150)
    partyHideOptions:SetScale(0.7)
    partyHideOptions:SetPoint("TOPLEFT", hidePartyFramesInArena, "BOTTOMLEFT", 6 / 0.7, 0)
    CreateTooltipTwo(partyHideOptions, L["Hide_Options"])

    if BBF.isMoP or BBF.isTBC or BBF.isEra then
        local changePartyFrameRangeAlpha = CreateCheckbox("changePartyFrameRangeAlpha", "", BetterBlizzFrames)

        local partyFrameRangeAlpha = CreateSlider(changePartyFrameRangeAlpha, L["Party_Frame_Range_Alpha"], 0, 1, 0.01, "partyFrameRangeAlpha", nil, 120)
        partyFrameRangeAlpha:SetPoint("TOPLEFT", hidePartyFramesInArena, "BOTTOMLEFT", 23, -30)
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
    end




    local targetFrameText = BetterBlizzFrames:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    targetFrameText:SetPoint("TOPLEFT", mainGuiAnchor, "BOTTOMLEFT", 250, editModeIntroduced and -175 or -160)
    targetFrameText:SetText(L["Target_Frame"])
    targetFrameText:SetFont(fontLarge, 16)
    targetFrameText:SetTextColor(1,1,1)
    local targetFrameIcon = BetterBlizzFrames:CreateTexture(nil, "ARTWORK")
    targetFrameIcon:SetAtlas("groupfinder-icon-friend")
    targetFrameIcon:SetSize(28, 28)
    targetFrameIcon:SetPoint("RIGHT", targetFrameText, "LEFT", -0.5, 0)
    targetFrameIcon:SetDesaturated(1)
    targetFrameIcon:SetVertexColor(1, 0, 0)

    if not editModeIntroduced then
        local targetFrameScale = CreateSlider(BetterBlizzFrames, L["Size"], 0.7, 1.4, 0.01, "targetFrameScale", nil, 120)
        targetFrameScale:SetPoint("TOP", targetFrameText, "BOTTOM", -4, -13)
        CreateTooltipTwo(targetFrameScale, L["Tooltip_TargetFrame_Size_Title"], L["Tooltip_TargetFrame_Size_Desc"], L["Tooltip_Right_Click_Input_Value"])
    end

    local targetFrameClickthrough = CreateCheckbox("targetFrameClickthrough", L["Clickthrough"], BetterBlizzFrames, nil, BBF.ClickthroughFrames)
    targetFrameClickthrough:SetPoint("TOPLEFT", targetFrameText, "BOTTOMLEFT", -24, editModeIntroduced and -1 or -26)
    CreateTooltipTwo(targetFrameClickthrough, L["Clickthrough"], L["Tooltip_Target_Clickthrough"])

    local hideTargetName = CreateCheckbox("hideTargetName", L["Hide_Names"], BetterBlizzFrames, nil, BBF.UpdateNameSettings)
    hideTargetName:SetPoint("TOPLEFT", targetFrameClickthrough, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hideTargetName, L["Tooltip_Hide_Target_Name"])
    hideTargetName:HookScript("OnClick", function(self)
        BBF.UpdateUserTargetSettings()
        if self:GetChecked() then
            TargetFrame.bbfName:SetAlpha(0)
        else
            if UnitExists("target") then
                TargetFrame.bbfName:SetText(GetUnitName("target"))
            end
            TargetFrame.bbfName:SetAlpha(1)
        end
    end)


    local hideTargetLeaderIcon = CreateCheckbox("hideTargetLeaderIcon", L["Hide_Leader_Icon"], BetterBlizzFrames, nil, BBF.HideFrames)
    hideTargetLeaderIcon:SetPoint("TOPLEFT", hideTargetName, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hideTargetLeaderIcon, L["Tooltip_Hide_Target_Leader_Icon"] .. " |A:UI-HUD-UnitFrame-Player-Group-LeaderIcon:22:22|a")

    local classColorTargetReputationTexture = CreateCheckbox("classColorTargetReputationTexture", L["Class_Color_Name_Bg"], BetterBlizzFrames)
    classColorTargetReputationTexture:SetPoint("TOPLEFT", hideTargetLeaderIcon, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(classColorTargetReputationTexture, L["Tooltip_Class_Color_Name_Bg_Desc"] .. " |A:UI-HUD-UnitFrame-Target-PortraitOn-Type:18:98|a", L["Tooltip_Class_Color_Target_Name_Bg_Desc"])
    classColorTargetReputationTexture:HookScript("OnClick", function(self)
        if self:GetChecked() then
            BBF.ClassColorReputation(TargetFrameNameBackground, "target")
        else
            BBF.ResetClassColorReputation(TargetFrameNameBackground, "target")
        end
    end)

    local hideTargetReputationColor = CreateCheckbox("hideTargetReputationColor", L["Hide_Name_Background"], BetterBlizzFrames, nil, BBF.HideFrames)
    hideTargetReputationColor:SetPoint("TOPLEFT", classColorTargetReputationTexture, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hideTargetReputationColor, L["Tooltip_Hide_Target_Reputation_Color"] .. " |A:UI-HUD-UnitFrame-Target-PortraitOn-Type:18:98|a")






    local targetToTFrameText = BetterBlizzFrames:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    targetToTFrameText:SetPoint("TOPLEFT", mainGuiAnchor, "BOTTOMLEFT", 250, -295)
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

    local hideTargetToT = CreateCheckbox("hideTargetToT", L["Hide_Frame"], BetterBlizzFrames, nil, BBF.HideFrames)
    hideTargetToT:SetPoint("TOPLEFT", targetToTFrameText, "BOTTOMLEFT", -24, pixelsOnFirstBox)

    local hideTargetToTName = CreateCheckbox("hideTargetToTName", L["Hide_Names"], BetterBlizzFrames)
    hideTargetToTName:SetPoint("LEFT", hideTargetToT.Text, "RIGHT", 0, 0)
    hideTargetToTName:HookScript("OnClick", function(self)
        if self:GetChecked() then
            TargetFrame.totFrame.bbfName:SetAlpha(0)
        else
            TargetFrame.totFrame.bbfName:SetAlpha(1)
            TargetFrame.totFrame.bbfName:SetText(GetUnitName("targettarget"))
        end
    end)

    local hideTargetToTDebuffs = CreateCheckbox("hideTargetToTDebuffs", L["Hide_ToT_Debuffs"], BetterBlizzFrames, nil, BBF.HideFrames)
    hideTargetToTDebuffs:SetPoint("TOPLEFT", hideTargetToT, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hideTargetToTDebuffs, L["Tooltip_Hide_ToT_Debuffs"])

    local targetToTScale = CreateSlider(BetterBlizzFrames, L["Size"], 0.6, 2.5, 0.01, "targetToTScale", nil, 120)
    targetToTScale:SetPoint("TOPLEFT", targetToTFrameText, "BOTTOMLEFT", -20, -55)
    CreateTooltip(targetToTScale, L["Tooltip_ToT_Size"])

    BBF.targetToTXPos = CreateSlider(BetterBlizzFrames, L["X_Offset"], -100, 100, 1, "targetToTXPos", "X", 120)
    BBF.targetToTXPos:SetPoint("TOP", targetToTScale, "BOTTOM", 0, -15)
    CreateTooltip(BBF.targetToTXPos, L["Tooltip_ToT_X_Offset"])

    BBF.targetToTYPos = CreateSlider(BetterBlizzFrames, L["Y_Offset"], -100, 100, 1, "targetToTYPos", "Y", 120)
    BBF.targetToTYPos:SetPoint("TOP", BBF.targetToTXPos, "BOTTOM", 0, -15)
    CreateTooltip(BBF.targetToTYPos, L["Tooltip_ToT_Y_Offset"])




    local chatFrameText = BetterBlizzFrames:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    chatFrameText:SetPoint("TOPLEFT", mainGuiAnchor, "BOTTOMLEFT", 250, -455)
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

    local chatFrameFilters = BetterBlizzFrames:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    chatFrameFilters:SetPoint("TOPLEFT", mainGuiAnchor, "BOTTOMLEFT", 232, -495)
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
    focusFrameText:SetPoint("TOPLEFT", mainGuiAnchor, "BOTTOMLEFT", 460, editModeIntroduced and -175 or -160)
    focusFrameText:SetText(L["Focus_Frame"])
    focusFrameText:SetFont(fontLarge, 16)
    focusFrameText:SetTextColor(1,1,1)
    local focusFrameIcon = BetterBlizzFrames:CreateTexture(nil, "ARTWORK")
    focusFrameIcon:SetAtlas("groupfinder-icon-friend")
    focusFrameIcon:SetSize(28, 28)
    focusFrameIcon:SetPoint("RIGHT", focusFrameText, "LEFT", -3, 0)
    focusFrameIcon:SetDesaturated(1)
    focusFrameIcon:SetVertexColor(0, 1, 0)

    if not editModeIntroduced then
        local focusFrameScale = CreateSlider(BetterBlizzFrames, L["Size"], 0.7, 1.4, 0.01, "focusFrameScale", nil, 120)
        focusFrameScale:SetPoint("TOP", focusFrameText, "BOTTOM", -4, -13)
        CreateTooltipTwo(focusFrameScale, L["Tooltip_FocusFrame_Size_Title"], L["Tooltip_FocusFrame_Size_Desc"], L["Tooltip_Right_Click_Input_Value"])
    end

    local focusFrameClickthrough = CreateCheckbox("focusFrameClickthrough", L["Clickthrough"], BetterBlizzFrames, nil, BBF.ClickthroughFrames)
    focusFrameClickthrough:SetPoint("TOPLEFT", focusFrameText, "BOTTOMLEFT", -24, editModeIntroduced and -1 or -26)
    CreateTooltipTwo(focusFrameClickthrough, L["Clickthrough"], L["Tooltip_Focus_Clickthrough"])

    local hideFocusName = CreateCheckbox("hideFocusName", L["Hide_Names"], BetterBlizzFrames, nil, BBF.UpdateNameSettings)
    hideFocusName:SetPoint("TOPLEFT", focusFrameClickthrough, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hideFocusName, L["Tooltip_Hide_Focus_Name"])
    hideFocusName:HookScript("OnClick", function(self)
        BBF.UpdateUserTargetSettings()
        if self:GetChecked() then
            FocusFrame.bbfName:SetAlpha(0)
        else
            if UnitExists("focus") then
                FocusFrame.bbfName:SetText(GetUnitName("focus"))
            end
            FocusFrame.bbfName:SetAlpha(1)
        end
    end)

    local hideFocusLeaderIcon = CreateCheckbox("hideFocusLeaderIcon", L["Hide_Leader_Icon"], BetterBlizzFrames, nil, BBF.HideFrames)
    hideFocusLeaderIcon:SetPoint("TOPLEFT", hideFocusName, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hideFocusLeaderIcon, L["Tooltip_Hide_Focus_Leader_Icon"] .. " |A:UI-HUD-UnitFrame-Player-Group-LeaderIcon:22:22|a")

    local classColorFocusReputationTexture = CreateCheckbox("classColorFocusReputationTexture", L["Class_Color_Name_Bg"], BetterBlizzFrames)
    classColorFocusReputationTexture:SetPoint("TOPLEFT", hideFocusLeaderIcon, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(classColorFocusReputationTexture, L["Tooltip_Class_Color_Name_Bg_Desc"] .. " |A:UI-HUD-UnitFrame-Target-PortraitOn-Type:18:98|a", L["Tooltip_Class_Color_Focus_Name_Bg_Desc"])
    classColorFocusReputationTexture:HookScript("OnClick", function(self)
        if self:GetChecked() then
            BBF.ClassColorReputation(TargetFrameNameBackground, "target")
        else
            BBF.ResetClassColorReputation(TargetFrameNameBackground, "target")
        end
    end)

    local hideFocusReputationColor = CreateCheckbox("hideFocusReputationColor", L["Hide_Name_Background"], BetterBlizzFrames, nil, BBF.HideFrames)
    hideFocusReputationColor:SetPoint("TOPLEFT", classColorFocusReputationTexture, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hideFocusReputationColor, L["Tooltip_Hide_Focus_Reputation_Color"] .. " |A:UI-HUD-UnitFrame-Target-PortraitOn-Type:18:98|a")







    local focusToTFrameText = BetterBlizzFrames:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    focusToTFrameText:SetPoint("TOPLEFT", mainGuiAnchor, "BOTTOMLEFT", 460, -295)
    focusToTFrameText:SetFont(fontLarge, 16)
    focusToTFrameText:SetTextColor(1,1,1)
    focusToTFrameText:SetText(L["Focus_ToT"])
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

    local hideFocusToT = CreateCheckbox("hideFocusToT", L["Hide_Frame"], BetterBlizzFrames, nil, BBF.HideFrames)
    hideFocusToT:SetPoint("TOPLEFT", focusToTFrameText, "BOTTOMLEFT", -24, pixelsOnFirstBox)

    local hideFocusToTName = CreateCheckbox("hideFocusToTName", L["Hide_Names"], BetterBlizzFrames)
    hideFocusToTName:SetPoint("LEFT", hideFocusToT.Text, "RIGHT", 0, 0)
    hideFocusToTName:HookScript("OnClick", function(self)
        if self:GetChecked() then
            FocusFrame.totFrame.bbfName:SetAlpha(0)
        else
            FocusFrame.totFrame.bbfName:SetAlpha(1)
            FocusFrame.totFrame.bbfName:SetText(GetUnitName("focustarget"))
        end
    end)

    local hideFocusToTDebuffs = CreateCheckbox("hideFocusToTDebuffs", L["Hide_FocusToT_Debuffs"], BetterBlizzFrames, nil, BBF.HideFrames)
    hideFocusToTDebuffs:SetPoint("TOPLEFT", hideFocusToT, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hideFocusToTDebuffs, L["Tooltip_Hide_ToT_Debuffs"])

    local focusToTScale = CreateSlider(BetterBlizzFrames, L["Size"], 0.6, 2.5, 0.01, "focusToTScale", nil, 120)
    focusToTScale:SetPoint("TOPLEFT", focusToTFrameText, "BOTTOMLEFT", -20, -55)
    CreateTooltip(focusToTScale, L["Tooltip_FocusToT_Size"])

    BBF.focusToTXPos = CreateSlider(BetterBlizzFrames, L["X_Offset"], -100, 100, 1, "focusToTXPos", "X", 120)
    BBF.focusToTXPos:SetPoint("TOP", focusToTScale, "BOTTOM", 0, -15)
    CreateTooltip(BBF.focusToTXPos, L["Tooltip_FocusToT_X_Offset"])

    BBF.focusToTYPos = CreateSlider(BetterBlizzFrames, L["Y_Offset"], -100, 100, 1, "focusToTYPos", "Y", 120)
    BBF.focusToTYPos:SetPoint("TOP", BBF.focusToTXPos, "BOTTOM", 0, -15)
    CreateTooltip(BBF.focusToTYPos, L["Tooltip_FocusToT_Y_Offset"])





    local allFrameText = BetterBlizzFrames:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    allFrameText:SetPoint("TOPLEFT", mainGuiAnchor, "BOTTOMLEFT", 250, 30)
    allFrameText:SetText(L["All_Frames"])
    allFrameText:SetFont(fontLarge, 16)
    allFrameText:SetTextColor(1,1,1)
    local allFrameIcon = BetterBlizzFrames:CreateTexture(nil, "ARTWORK")
    allFrameIcon:SetAtlas("groupfinder-icon-friend")
    allFrameIcon:SetSize(25, 25)
    allFrameIcon:SetPoint("RIGHT", allFrameText, "LEFT", -4, -1)
    local allFrameIcon2 = BetterBlizzFrames:CreateTexture(nil, "BORDER")
    allFrameIcon2:SetAtlas("groupfinder-icon-friend")
    allFrameIcon2:SetSize(20, 20)
    allFrameIcon2:SetPoint("RIGHT", allFrameText, "LEFT", 0, 4)
    allFrameIcon2:SetDesaturated(1)
    allFrameIcon2:SetVertexColor(0, 1, 0)
    local allFrameIcon3 = BetterBlizzFrames:CreateTexture(nil, "BORDER")
    allFrameIcon3:SetAtlas("groupfinder-icon-friend")
    allFrameIcon3:SetSize(20, 20)
    allFrameIcon3:SetPoint("RIGHT", allFrameText, "LEFT", -12, 4)
    allFrameIcon3:SetDesaturated(1)
    allFrameIcon3:SetVertexColor(1, 0, 0)

    local classColorFrames = CreateCheckbox("classColorFrames", L["Class_Color_Health"], BetterBlizzFrames)
    classColorFrames:SetPoint("TOPLEFT", allFrameText, "BOTTOMLEFT", -24, pixelsOnFirstBox)

    classColorFrames:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            if IsShiftKeyDown() then
                if not BetterBlizzFramesDB.classColorFramesSkipFriendly then
                    BetterBlizzFramesDB.classColorFramesSkipFriendly = true
                else
                    BetterBlizzFramesDB.classColorFramesSkipFriendly = nil
                end
            else
                if not BetterBlizzFramesDB.classColorFramesSkipPlayer then
                    BetterBlizzFramesDB.classColorFramesSkipPlayer = true
                else
                    BetterBlizzFramesDB.classColorFramesSkipPlayer = nil
                end
            end
            if BetterBlizzFramesDB.classColorFramesSkipPlayer then
                if PlayerFrame and PlayerFrame.healthbar then
                    PlayerFrame.healthbar:SetStatusBarDesaturated(true)
                    PlayerFrame.healthbar:SetStatusBarColor(0, 1, 0)
                end
            else
                if PlayerFrame and PlayerFrame.healthbar then
                    BBF.updateFrameColorToggleVer(PlayerFrame.healthbar, "player")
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
    CreateTooltipTwo(classColorFrames, L["Tooltip_Class_Color_Healthbars_Title"], L["Tooltip_Class_Color_Frames_Desc"], L["Tooltip_Class_Color_Healthbars_Extra"])

    local biggerHealthbars = CreateCheckbox("biggerHealthbars", L["Bigger_Healthbars"], BetterBlizzFrames, nil, BBF.HookBiggerHealthbars)
    biggerHealthbars:SetPoint("TOPLEFT", classColorFrames, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(biggerHealthbars, L["Bigger_Healthbars"], L["Tooltip_Bigger_Healthbars_Desc"])

    local biggerHealthbarsNameInside = CreateCheckbox("biggerHealthbarsNameInside", L["Name"], biggerHealthbars)
    biggerHealthbarsNameInside:SetPoint("LEFT", biggerHealthbars.text, "RIGHT", 0, 0)
    CreateTooltipTwo(biggerHealthbarsNameInside, L["Tooltip_Bigger_Healthbars_Name_Inside_Title"], L["Tooltip_Bigger_Healthbars_Name_Inside_Desc"])
    biggerHealthbarsNameInside:HookScript("OnClick", function()
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    biggerHealthbars:HookScript("OnClick", function(self)
        CheckAndToggleCheckboxes(biggerHealthbars)
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        else
            BBF.BiggerDefaultPartyFrames()
        end
    end)

    local biggerHealthbarsOptionsFrame
    local function OpenBiggerHealthbarsOptionsWindow()
        if not biggerHealthbarsOptionsFrame then
            biggerHealthbarsOptionsFrame = CreateFrame("Frame", "BiggerHealthbarsOptionsFrame", UIParent, "BasicFrameTemplateWithInset")
            biggerHealthbarsOptionsFrame:SetSize(185, 135)
            biggerHealthbarsOptionsFrame:SetPoint("CENTER")
            biggerHealthbarsOptionsFrame:SetFrameStrata("FULLSCREEN_DIALOG")
            BBF.TrackPopup(biggerHealthbarsOptionsFrame)
            biggerHealthbarsOptionsFrame:SetFrameLevel(550)
            biggerHealthbarsOptionsFrame:SetMovable(true)
            biggerHealthbarsOptionsFrame:EnableMouse(true)
            biggerHealthbarsOptionsFrame:RegisterForDrag("LeftButton")
            biggerHealthbarsOptionsFrame:SetScript("OnDragStart", biggerHealthbarsOptionsFrame.StartMoving)
            biggerHealthbarsOptionsFrame:SetScript("OnDragStop", biggerHealthbarsOptionsFrame.StopMovingOrSizing)
            biggerHealthbarsOptionsFrame.title = biggerHealthbarsOptionsFrame:CreateFontString(nil, "OVERLAY")
            biggerHealthbarsOptionsFrame.title:SetFontObject("GameFontHighlight")
            biggerHealthbarsOptionsFrame.title:SetPoint("LEFT", biggerHealthbarsOptionsFrame.TitleBg, "LEFT", 5, 0)
            biggerHealthbarsOptionsFrame.title:SetText(L["Frame_Options"])

            local options = {
                { var = "biggerHealthbarsNoPlayer", label = L["Ignore_On_Player_Frame"] },
                { var = "biggerHealthbarsNoTarget", label = L["Ignore_On_Target_Frame"] },
                { var = "biggerHealthbarsNoFocus",  label = L["Ignore_On_Focus_Frame"] },
            }

            local previousCheckbox
            for i, optData in ipairs(options) do
                local optCheckbox = CreateFrame("CheckButton", nil, biggerHealthbarsOptionsFrame, "UICheckButtonTemplate")
                optCheckbox:SetSize(24, 24)
                optCheckbox.Text:SetText(optData.label)

                if i == 1 then
                    optCheckbox:SetPoint("TOPLEFT", biggerHealthbarsOptionsFrame, "TOPLEFT", 10, -30)
                else
                    optCheckbox:SetPoint("TOPLEFT", previousCheckbox, "BOTTOMLEFT", 0, 3)
                end

                optCheckbox:SetChecked(BetterBlizzFramesDB[optData.var])

                optCheckbox:SetScript("OnClick", function(self)
                    BetterBlizzFramesDB[optData.var] = self:GetChecked() or nil
                    BBF.ShowPopup("BBF_CONFIRM_RELOAD")
                end)

                previousCheckbox = optCheckbox
            end
            biggerHealthbarsOptionsFrame:Show()
        else
            if biggerHealthbarsOptionsFrame:IsShown() then
                biggerHealthbarsOptionsFrame:Hide()
            else
                biggerHealthbarsOptionsFrame:Show()
            end
        end
    end

    biggerHealthbars:SetScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            OpenBiggerHealthbarsOptionsWindow()
        end
    end)
    biggerHealthbars.searchPopup = true

    local formatStatusBarText = CreateCheckbox("formatStatusBarText", L["Format_Numbers"], BetterBlizzFrames, nil, BBF.HookStatusBarText)
    formatStatusBarText:SetPoint("TOPLEFT", biggerHealthbars, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(formatStatusBarText, L["Format_Numbers"], L["Tooltip_Format_Numbers_Desc"], L["Popup_Reload_Required"])

    local singleValueStatusBarText = CreateCheckbox("singleValueStatusBarText", L["No_Max"], formatStatusBarText)
    singleValueStatusBarText:SetPoint("LEFT", formatStatusBarText.text, "RIGHT", 0, 0)
    CreateTooltipTwo(singleValueStatusBarText, L["No_Max_Value"], "|A:glueannouncementpopup-arrow:20:20|a " .. L["Tooltip_No_Max_Value_Desc"], L["Popup_Reload_Required"])
    singleValueStatusBarText:HookScript("OnClick", function()
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    formatStatusBarText:HookScript("OnClick", function(self)
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        CheckAndToggleCheckboxes(self)
    end)

    local classColorTargetNames = CreateCheckbox("classColorTargetNames", L["Class_Color_Names"], BetterBlizzFrames)
    classColorTargetNames:SetPoint("TOPLEFT", formatStatusBarText, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(classColorTargetNames, L["Class_Color_Names"], L["Tooltip_Class_Color_Names_Desc"], L["Tooltip_Fake_Name_Note"])

    local classColorLevelText = CreateCheckbox("classColorLevelText", L["Level"], classColorTargetNames)
    classColorLevelText:SetPoint("LEFT", classColorTargetNames.text, "RIGHT", 0, 0)
    CreateTooltip(classColorLevelText, L["Tooltip_Level"])
    classColorLevelText:HookScript("OnClick", function()
        --BBF.HookLevelText()
        BBF.AllNameChanges()
    end)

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

    -- local centerNames = CreateCheckbox("centerNames", L["Center_Name"], BetterBlizzFrames)
    -- centerNames:SetPoint("TOPLEFT", classColorTargetNames, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    -- CreateTooltipTwo(centerNames, "Center Names", "Center the name on Player, Target & Focus frames.", "Will enable a fake name. Because of this other addons like HealthBarColor's name stuff will not work properly.")
    -- centerNames:HookScript("OnClick", function()
    --     BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    -- end)

    local hideOptionsHolder = CreateFrame("Frame", nil, BetterBlizzFrames)
    hideOptionsHolder:Hide()

    local removeRealmNames = CreateCheckbox("removeRealmNames", L["Hide_Realm"], hideOptionsHolder)
    removeRealmNames:SetPoint("TOPLEFT", classColorTargetNames, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    removeRealmNames:HookScript("OnClick", function()
        BBF.AllNameChanges()
    end)
    CreateTooltipTwo(removeRealmNames, L["Tooltip_Hide_Realm_Indicator_Title"], L["Tooltip_Hide_Realm_Desc"], L["Tooltip_Fake_Name_Note"])

    local hidePrestigeBadge = CreateCheckbox("hidePrestigeBadge", L["Hide_Prestige_Badge"], hideOptionsHolder, nil, BBF.HideFrames)
    hidePrestigeBadge:SetPoint("TOPLEFT", removeRealmNames, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hidePrestigeBadge, L["Tooltip_Hide_Prestige_Badge_Classic_Desc"] .. " |A:honorsystem-portrait-alliance:40:42|a |A:honorsystem-portrait-horde:40:42|a |A:honorsystem-portrait-neutral:40:42|a")

    local hideCombatGlow = CreateCheckbox("hideCombatGlow", L["Hide_Combat_Glow"], hideOptionsHolder, nil, BBF.HideFrames)
    hideCombatGlow:SetPoint("TOPLEFT", hidePrestigeBadge, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hideCombatGlow, L["Tooltip_Hide_Combat_Glow"] .. " |A:UI-HUD-UnitFrame-Player-PortraitOn-InCombat:30:80|a")

    local hideLevelText = CreateCheckbox("hideLevelText", L["Hide_Max_Level_Text"], hideOptionsHolder, nil, BBF.HideFrames)
    hideLevelText:SetPoint("TOPLEFT", hideCombatGlow, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hideLevelText, L["Tooltip_Hide_Max_Level_Text"])

    local hideLevelTextAlways = CreateCheckbox("hideLevelTextAlways", L["Always"], hideOptionsHolder, nil, BBF.HideFrames)
    hideLevelTextAlways:SetPoint("LEFT", hideLevelText.Text, "RIGHT", 0, 0)
    CreateTooltip(hideLevelTextAlways, L["Tooltip_Always"])
    hideLevelTextAlways:HookScript("OnClick", function()
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    hideLevelText:HookScript("OnClick", function(self)
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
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

    local hidePvpIcon = CreateCheckbox("hidePvpIcon", L["Hide_PvP_Icon"], hideOptionsHolder, nil, BBF.HideFrames)
    hidePvpIcon:SetPoint("TOPLEFT", hideLevelText, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hidePvpIcon, L["Tooltip_Hide_PvP_Icon_Desc"])

    local hideRareDragonTexture = CreateCheckbox("hideRareDragonTexture", L["Hide_Dragon"], hideOptionsHolder, nil, BBF.RefreshTargetClassification)
    hideRareDragonTexture:SetPoint("LEFT", hidePvpIcon.Text, "RIGHT", 0, 0)
    CreateTooltip(hideRareDragonTexture, L["Tooltip_Hide_Dragon"])

    local hideOptionsEntries = {}
    for _, box in ipairs({ removeRealmNames, hidePrestigeBadge, hideCombatGlow, hideLevelText, hideLevelTextAlways, hidePvpIcon, hideRareDragonTexture }) do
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
        table.insert(hideOptionsEntries, entry)
    end
    local hideOptions = CreateMultiSelectDropdown(L["Hide_Options"], BetterBlizzFrames, hideOptionsEntries, 150)
    hideOptions:SetScale(0.7)
    CreateTooltipTwo(hideOptions, L["Hide_Options"])

    local classPortraits = CreateCheckbox("classPortraits", L["Class_Portraits"], BetterBlizzFrames)
    classPortraits:SetPoint("TOPLEFT", classColorTargetNames, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(classPortraits, L["Class_Portraits"], L["Tooltip_Class_Portraits"] .. " |A:groupfinder-icon-class-paladin:18:18|a")
    classPortraits:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            BetterBlizzFramesDB.classPortraitsPvPOnly = not BetterBlizzFramesDB.classPortraitsPvPOnly or nil
            BBF.RefreshPortraits()
            if GameTooltip:IsShown() and GameTooltip:GetOwner() == self then
                self:GetScript("OnEnter")(self)
            end
        end
    end)

    local classPortraitsUseSpecIcons = CreateCheckbox("classPortraitsUseSpecIcons", L["Spec"], classPortraits)
    classPortraitsUseSpecIcons:SetPoint("LEFT", classPortraits.text, "RIGHT", 0, 0)
    CreateTooltipTwo(classPortraitsUseSpecIcons, L["Use_Spec_Icons"], L["Tooltip_Use_Spec_Icons_Desc"], L["Tooltip_Use_Spec_Icons_Extra"])
    classPortraitsUseSpecIcons:HookScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            BetterBlizzFramesDB.classPortraitsUseSpecIconsPvPOnly = not BetterBlizzFramesDB.classPortraitsUseSpecIconsPvPOnly or nil
            BBF.RefreshPortraits()
            if GameTooltip:IsShown() and GameTooltip:GetOwner() == self then
                self:GetScript("OnEnter")(self)
            end
        end
    end)
    classPortraitsUseSpecIcons:HookScript("OnClick", function()
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    local classPortraitsIgnoreSelf = CreateCheckbox("classPortraitsIgnoreSelf", L["Ignore_Self"], classPortraitsUseSpecIcons)
    classPortraitsIgnoreSelf:SetPoint("LEFT", classPortraitsUseSpecIcons.text, "RIGHT", 0, 0)
    CreateTooltip(classPortraitsIgnoreSelf, L["Tooltip_Ignore_Player_Portrait_Desc"])
    classPortraitsIgnoreSelf:HookScript("OnClick", function()
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    classPortraits:HookScript("OnClick", function(self)
        if self:GetChecked() then
            classPortraitsUseSpecIcons:Show()
            classPortraitsIgnoreSelf:Show()
            EnableElement(classPortraitsUseSpecIcons)
            EnableElement(classPortraitsIgnoreSelf)
        else
            classPortraitsUseSpecIcons:Hide()
            classPortraitsIgnoreSelf:Hide()
        end
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    -- Set initial visibility based on current setting
    if not BetterBlizzFramesDB.classPortraits then
        classPortraitsUseSpecIcons:Hide()
        classPortraitsIgnoreSelf:Hide()
    end

    hideOptions:SetPoint("TOPLEFT", classPortraits, "BOTTOMLEFT", 6 / 0.7, 0)

    local extraFeaturesText = BetterBlizzFrames:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    extraFeaturesText:SetPoint("TOPLEFT", mainGuiAnchor, "BOTTOMLEFT", 460, 30)
    extraFeaturesText:SetText(L["Extra_Features"])
    extraFeaturesText:SetFont(fontLarge, 16)
    extraFeaturesText:SetTextColor(1,1,1)
    local extraFeaturesIcon = BetterBlizzFrames:CreateTexture(nil, "ARTWORK")
    extraFeaturesIcon:SetAtlas("adventureguide-icon-whatsnew")--("Campaign-QuestLog-LoreBook")
    extraFeaturesIcon:SetSize(23, 23)
    extraFeaturesIcon:SetPoint("RIGHT", extraFeaturesText, "LEFT", -3, -2)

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
    CreateTooltip(combatIndicator, L["Tooltip_Combat_Indicator_Desc"])

    local absorbIndicator = CreateCheckbox("absorbIndicator", L["Absorb_Indicator"], BetterBlizzFrames, nil, BBF.AbsorbCaller)
    absorbIndicator:SetPoint("TOPLEFT", combatIndicator, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    absorbIndicator:HookScript("OnClick", function()
        BBF.AbsorbCaller()
    end)
    CreateTooltip(absorbIndicator, L["Tooltip_Absorb_Indicator_Desc"])
    --notWorking(absorbIndicator, true)

    local racialIndicator = CreateCheckbox("racialIndicator", L["Racial_Indicator"], BetterBlizzFrames, nil, BBF.RacialIndicatorCaller)
    racialIndicator:SetPoint("TOPLEFT", absorbIndicator, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    racialIndicator:HookScript("OnClick", function()
        BBF.RacialIndicatorCaller()
    end)
    CreateTooltip(racialIndicator, L["Tooltip_Racial_Indicator_Desc"])

    local classIndicator = CreateCheckbox("classIndicator", L["Class_Indicator"], BetterBlizzFrames, nil, BBF.ClassIndicatorCaller)
    classIndicator:SetPoint("TOPLEFT", racialIndicator, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(classIndicator, L["Tooltip_Class_Indicator_Desc"])

    local overShields = CreateCheckbox("overShields", L["Overshields"], BetterBlizzFrames)
    overShields:SetPoint("TOPLEFT", classIndicator, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(overShields, L["Tooltip_Overshields_Desc"], "ANCHOR_LEFT")

    local overShieldsUnitFrames = CreateCheckbox("overShieldsUnitFrames", L["A"], BetterBlizzFrames)
    overShieldsUnitFrames:SetPoint("LEFT", overShields.text, "RIGHT", 0, 0)
    overShieldsUnitFrames.searchParentKey = "overShields"
    CreateTooltip(overShieldsUnitFrames, L["Tooltip_UnitFrame_Overshields_Desc"], "ANCHOR_LEFT")
    overShieldsUnitFrames:HookScript("OnClick", function(self)
        BBF.HookOverShields()
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    local overShieldsCompactUnitFrames = CreateCheckbox("overShieldsCompactUnitFrames", L["B"], BetterBlizzFrames)
    overShieldsCompactUnitFrames:SetPoint("LEFT", overShieldsUnitFrames.text, "RIGHT", 0, 0)
    overShieldsCompactUnitFrames.searchParentKey = "overShields"
    CreateTooltip(overShieldsCompactUnitFrames, L["Tooltip_Compact_UnitFrames_Overshields_Desc"], "ANCHOR_LEFT")
    overShieldsCompactUnitFrames:HookScript("OnClick", function(self)
        BBF.HookOverShields()
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    overShields:HookScript("OnClick", function(self)
        if self:GetChecked() then
            BetterBlizzFramesDB.overShieldsCompact = true
            BetterBlizzFramesDB.overShieldsUnitFrames = true
            BBF.HookOverShields()
            overShieldsUnitFrames:SetAlpha(1)
            overShieldsUnitFrames:Enable()
            overShieldsUnitFrames:SetChecked(true)
            overShieldsCompactUnitFrames:SetAlpha(1)
            overShieldsCompactUnitFrames:Enable()
            overShieldsCompactUnitFrames:SetChecked(true)
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        else
            BetterBlizzFramesDB.overShieldsCompact = false
            BetterBlizzFramesDB.overShieldsUnitFrames = false
            overShieldsUnitFrames:SetAlpha(0)
            overShieldsUnitFrames:Disable()
            overShieldsUnitFrames:SetChecked(false)
            overShieldsCompactUnitFrames:SetAlpha(0)
            overShieldsCompactUnitFrames:Disable()
            overShieldsCompactUnitFrames:SetChecked(false)
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    if BetterBlizzFramesDB.overShields then
        overShieldsUnitFrames:SetAlpha(1)
        overShieldsUnitFrames:Enable()
        overShieldsCompactUnitFrames:SetAlpha(1)
        overShieldsCompactUnitFrames:Enable()
    else
        overShieldsUnitFrames:SetAlpha(0)
        overShieldsUnitFrames:Disable()
        overShieldsCompactUnitFrames:SetAlpha(0)
        overShieldsCompactUnitFrames:Disable()
    end

    local queueTimer = CreateCheckbox("queueTimer", L["Queue_Timer"], BetterBlizzFrames)
    queueTimer:SetPoint("TOPLEFT", overShields, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(queueTimer, L["Queue_Timer"], L["Tooltip_Queue_Timer_Desc"], nil, "ANCHOR_LEFT")

    local queueTimerAudio = CreateCheckbox("queueTimerAudio", L["SFX"], queueTimer)
    queueTimerAudio:SetPoint("LEFT", queueTimer.text, "RIGHT", 0, 0)
    CreateTooltipTwo(queueTimerAudio, L["Sound_Effect"], L["Tooltip_Queue_Timer_SFX_Desc"], L["Tooltip_Queue_Timer_SFX_Note"], "ANCHOR_LEFT")

    local queueTimerWarning = CreateCheckbox("queueTimerWarning", L["Queue_Timer_Warning"], queueTimer)
    queueTimerWarning:SetPoint("LEFT", queueTimerAudio.text, "RIGHT", 0, 0)
    CreateTooltipTwo(queueTimerWarning, L["Sound_Alert"], L["Tooltip_Queue_Timer_Warning_Desc"], L["Tooltip_Queue_Timer_SFX_Note"], "ANCHOR_LEFT")

    queueTimerAudio:HookScript("OnClick", function(self)
        if self:GetChecked() then
            EnableElement(queueTimerWarning)
        else
            DisableElement(queueTimerWarning)
        end
    end)

    if not BetterBlizzFramesDB.queueTimerAudio then
        DisableElement(queueTimerWarning)
    end

    queueTimer:HookScript("OnClick", function(self)
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        CheckAndToggleCheckboxes(queueTimer)
        if not BetterBlizzFramesDB.queueTimerAudio then
            DisableElement(queueTimerWarning)
        end
        if self:GetChecked() then
            BBF.SBUncheck()
            if C_AddOns.IsAddOnLoaded("SafeQueue") then
                C_AddOns.DisableAddOn("SafeQueue")
            end
        end
    end)




    local questIndicator = CreateCheckbox("questIndicator", L["Quest_Indicator"], BetterBlizzFrames, nil, BBF.QuestIndicatorCaller)
    questIndicator:SetPoint("TOPLEFT", queueTimer, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(questIndicator, L["Quest_Indicator"], L["Tooltip_Quest_Indicator_Desc"], nil, "ANCHOR_LEFT")

    local btnGap = -2
    local profileButtons = {}

    local starterButton = CreateClassButton(BetterBlizzFrames, "STARTER", L["Starter"], nil, function()
        ShowProfileConfirmation(L["Starter"], "STARTER", BBF.StarterProfile, "|cff808080"..L["Profile_Reset_Hint"].."|r\n\n")
    end)
    starterButton:SetScale(0.95)
    starterButton:SetWidth(125)
    starterButton:SetPoint("TOP", profilesFrame.coreText, "BOTTOM", 0, -3)
    table.insert(profileButtons, starterButton)

    -- local aeghisButton = CreateClassButton(BetterBlizzFrames, "MAGE", "Aeghis", "aeghis", function()
    --     ShowProfileConfirmation("Aeghis", "MAGE", BBF.AeghisProfile)
    -- end)
    -- aeghisButton:SetPoint("LEFT", starterButton, "RIGHT", btnGap, 0)

    -- local kalvishButton = CreateClassButton(BetterBlizzFrames, "ROGUE", "Kalvish", "kalvish", function()
    --     ShowProfileConfirmation("Kalvish", "ROGUE", BBF.KalvishProfile)
    -- end)
    -- kalvishButton:SetPoint("LEFT", aeghisButton, "RIGHT", btnGap, 0)

    -- local magnuszButton = CreateClassButton(BetterBlizzFrames, "WARRIOR", "Magnusz", "magnusz", function()
    --     ShowProfileConfirmation("Magnusz", "WARRIOR", BBF.MagnuszProfile)
    -- end)
    -- magnuszButton:SetPoint("LEFT", kalvishButton, "RIGHT", btnGap, 0)

    local aeghisButton = CreateClassButton(BetterBlizzFrames, "MAGE", "Aeghis", "aeghis", function()
        ShowProfileConfirmation("Aeghis", "MAGE", BBF.AeghisProfile)
    end)
    aeghisButton:SetPoint("TOP", profilesFrame.streamerText, "BOTTOM", 0, -3)
    table.insert(profileButtons, aeghisButton)

    local mmarkersButton = CreateClassButton(BetterBlizzFrames, "DRUID", "Mmarkers", "mmarkers", function()
        ShowProfileConfirmation("Mmarkers", "DRUID", BBF.MmarkersProfile)
    end)
    mmarkersButton:SetPoint("TOP", aeghisButton, "BOTTOM", 0, btnGap)
    table.insert(profileButtons, mmarkersButton)

    local nahjButton = CreateClassButton(BetterBlizzFrames, "ROGUE", "Nahj", "nahj", function()
        ShowProfileConfirmation("Nahj", "ROGUE", BBF.NahjProfile)
    end)
    nahjButton:SetPoint("TOP", mmarkersButton, "BOTTOM", 0, btnGap)
    table.insert(profileButtons, nahjButton)

    local snupyButton = CreateClassButton(BetterBlizzFrames, "DRUID", "Snupy", "snupy", function()
        ShowProfileConfirmation("Snupy", "DRUID", BBF.SnupyProfile)
    end)
    snupyButton:SetPoint("TOP", nahjButton, "BOTTOM", 0, btnGap)
    table.insert(profileButtons, snupyButton)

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
    bgImg:SetColorTexture(0,0,0,0.4)
    bgImg:SetPoint("CENTER", BetterBlizzFramesCastbars, "CENTER", -8, 4)
    bgImg:SetSize(680, 610)
    -- bgImg:SetAlpha(0.4)
    -- bgImg:SetVertexColor(0,0,0)





    local scrollFrame = CreateFrame("ScrollFrame", nil, BetterBlizzFramesCastbars, "UIPanelScrollFrameTemplate")
    scrollFrame:SetSize(700, 612)
    scrollFrame:SetPoint("CENTER", BetterBlizzFramesCastbars, "CENTER", -20, 3)

    local contentFrame = CreateFrame("Frame", nil, scrollFrame)
    contentFrame:SetSize(680, 520)
    contentFrame.name = BetterBlizzFramesCastbars.name
    scrollFrame:SetScrollChild(contentFrame)

    local mainGuiAnchor2 = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    mainGuiAnchor2:SetPoint("TOPLEFT", 55, 20)
    mainGuiAnchor2:SetText(" ")

   ----------------------
    -- Party Castbars
    ----------------------
    local anchorSubPartyCastbar = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    anchorSubPartyCastbar:SetPoint("CENTER", mainGuiAnchor2, "CENTER", secondLineX, firstLineY+12)
    anchorSubPartyCastbar:SetText(L["Party_Castbars"])

    local partyCastbarBorder = CreateBorderedFrame(anchorSubPartyCastbar, 157, 386, 0, -155, contentFrame)

    local partyCastbars = contentFrame:CreateTexture(nil, "ARTWORK")
    partyCastbars:SetAtlas("ui-castingbar-filling-channel")
    partyCastbars:SetSize(110, 13)
    partyCastbars:SetPoint("BOTTOM", anchorSubPartyCastbar, "TOP", -1, 5)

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

    local partyCastbarShowText = CreateCheckbox("partyCastbarShowText", L["Text"], contentFrame, nil, BBF.partyCastBarTestMode)
    partyCastbarShowText:SetPoint("TOPLEFT", showPartyCastBarIcon, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(partyCastbarShowText, L["Show_Castbar_Text"], L["Tooltip_Show_Castbar_Text_Desc"])

    local partyCastBarForceDefaultPartyFrames = CreateCheckbox("partyCastBarForceDefaultPartyFrames", L["Party_Castbar_Force_Default_Frames"], contentFrame)
    partyCastBarForceDefaultPartyFrames:SetPoint("TOPLEFT", partyCastbarShowText, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(partyCastBarForceDefaultPartyFrames, L["Tooltip_Party_Castbar_Force_Default_Frames_Title"], L["Tooltip_Party_Castbar_Force_Default_Frames_Desc"])

    local partyCastbarShowBorder = CreateCheckbox("partyCastbarShowBorder", L["Border"], contentFrame, nil, BBF.partyCastBarTestMode)
    partyCastbarShowBorder:SetPoint("LEFT", showPartyCastBarIcon.text, "RIGHT", 5, 0)
    CreateTooltipTwo(partyCastbarShowBorder, L["Show_Castbar_Borders"], L["Tooltip_Show_Castbar_Borders_Desc"])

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
        partyCastBarScale:SetValue(0.9)
        partyCastBarIconScale:SetValue(0.9)
        partyCastBarXPos:SetValue(0)
        partyCastBarYPos:SetValue(0)
        partyCastbarIconXPos:SetValue(0)
        partyCastbarIconYPos:SetValue(0)
        partyCastBarWidth:SetValue(137)
        partyCastBarHeight:SetValue(10)
        partyCastBarTimer:SetChecked(false)
        BetterBlizzFramesDB.partyCastBarTimer = false
        showPartyCastBarIcon:SetChecked(true)
        BetterBlizzFramesDB.showPartyCastBarIcon = true
        partyCastbarShowText:SetChecked(true)
        BetterBlizzFramesDB.partyCastbarShowText = true
        partyCastbarShowBorder:SetChecked(true)
        BetterBlizzFramesDB.partyCastbarShowBorder = true
        BBF.partyCastBarTestMode()
        BBF.CastBarTimerCaller()
    end)


   ----------------------
    -- Target Castbar
    ----------------------
    local anchorSubTargetCastbar = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    anchorSubTargetCastbar:SetPoint("CENTER", mainGuiAnchor2, "CENTER", thirdLineX, firstLineY+12)
    anchorSubTargetCastbar:SetText(L["Target_Castbar"])

    local targetCastbarBorder = CreateBorderedFrame(anchorSubTargetCastbar, 157, 386, 0, -155, contentFrame)

    local targetCastBar = contentFrame:CreateTexture(nil, "ARTWORK")
    targetCastBar:SetAtlas("ui-castingbar-tier1-empower-2x")
    targetCastBar:SetSize(110, 13)
    targetCastBar:SetPoint("BOTTOM", anchorSubTargetCastbar, "TOP", -1, 5)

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
    CreateTooltipTwo(targetToTCastbarAdjustment, L["ToT_Offset"], L["Tooltip_Castbar_ToT_Offset_Desc"])

    local targetToTAdjustmentOffsetY = CreateSlider(targetToTCastbarAdjustment, L["extra"], -20, 50, 1, "targetToTAdjustmentOffsetY", "Y", 55)
    targetToTAdjustmentOffsetY:SetPoint("LEFT", targetToTCastbarAdjustment.text, "RIGHT", 2, -5)
    CreateTooltip(targetToTAdjustmentOffsetY, L["Tooltip_ToT_Adjustment_Offset_Y_Desc"])

    targetToTCastbarAdjustment:HookScript("OnClick", function(self)
        if self:GetChecked() then
            targetToTAdjustmentOffsetY:Enable()
            targetToTAdjustmentOffsetY:SetAlpha(1)
        else
            targetToTAdjustmentOffsetY:Disable()
            targetToTAdjustmentOffsetY:SetAlpha(0.5)
        end
    end)

    if BetterBlizzFramesDB.targetDetachCastbar then
        BetterBlizzFramesDB.targetDetachCastbar = false
    end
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
            targetToTCastbarAdjustment:Enable()
            targetToTCastbarAdjustment:SetAlpha(1)
            targetToTAdjustmentOffsetY:Enable()
            targetToTAdjustmentOffsetY:SetAlpha(1)
        end
    end)
    CreateTooltip(targetDetachCastbar, L["Tooltip_Detach_Castbar"])
    notWorking(targetDetachCastbar, true)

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
    end)
    if BetterBlizzFramesDB.targetStaticCastbar then
        targetToTCastbarAdjustment:Disable()
        targetToTCastbarAdjustment:SetAlpha(0.5)
        targetToTAdjustmentOffsetY:Disable()
        targetToTAdjustmentOffsetY:SetAlpha(0.5)
        targetDetachCastbar:SetChecked(false)
        BetterBlizzFramesDB.targetDetachCastbar = false
    end

    local targetCastBarShowText = CreateCheckbox("targetCastBarShowText", L["Text"], contentFrame, nil, BBF.ChangeCastbarSizes)
    targetCastBarShowText:SetPoint("TOPLEFT", targetDetachCastbar, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(targetCastBarShowText, L["Show_Castbar_Text"], L["Tooltip_Show_Castbar_Text_Desc"])

    local targetCastBarShowBorder = CreateCheckbox("targetCastBarShowBorder", L["Border"], contentFrame, nil, BBF.ChangeCastbarSizes)
    targetCastBarShowBorder:SetPoint("LEFT", targetCastBarShowText.text, "RIGHT", 5, 0)
    CreateTooltipTwo(targetCastBarShowBorder, L["Show_Castbar_Border"], L["Tooltip_Show_Castbar_Border_Desc"])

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
        targetCastBarHeight:SetValue(11)
        targetCastBarTimer:SetChecked(false)
        BetterBlizzFramesDB.targetCastBarTimer = false
        targetStaticCastbar:SetChecked(false)
        BetterBlizzFramesDB.targetStaticCastbar = false
        targetDetachCastbar:SetChecked(false)
        BetterBlizzFramesDB.targetDetachCastbar = false
        targetCastBarShowText:SetChecked(true)
        BetterBlizzFramesDB.targetCastBarShowText = true
        targetCastBarShowBorder:SetChecked(true)
        BetterBlizzFramesDB.targetCastBarShowBorder = true
        targetToTCastbarAdjustment:Enable()
        targetToTCastbarAdjustment:SetAlpha(1)
        targetToTCastbarAdjustment:SetChecked(true)
        targetToTAdjustmentOffsetY:Enable()
        targetToTAdjustmentOffsetY:SetAlpha(1)
        targetToTAdjustmentOffsetY:SetValue(0)
        BetterBlizzFramesDB.targetToTCastbarAdjustment = true
        BBF.ChangeCastbarSizes()
        BBF.CastbarAdjustCaller()
        BBF.CastBarTimerCaller()
    end)


    ----------------------
    -- Pet Castbars
    ----------------------
    local anchorSubPetCastbar = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    anchorSubPetCastbar:SetPoint("CENTER", mainGuiAnchor2, "CENTER", firstLineX, secondLineY - 108)
    anchorSubPetCastbar:SetText(L["Pet_Castbar"])

    local petCastbarBorder = CreateBorderedFrame(anchorSubPetCastbar, 157, 320, 0, -122, contentFrame)

    local petCastbars = contentFrame:CreateTexture(nil, "ARTWORK")
    petCastbars:SetAtlas("ui-castingbar-filling-channel")
    petCastbars:SetDesaturated(true)
    petCastbars:SetVertexColor(1, 0.25, 0.98)
    petCastbars:SetSize(110, 13)
    petCastbars:SetPoint("BOTTOM", anchorSubPetCastbar, "TOP", -1, 5)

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
            petCastBarXPos:SetMinMaxValues(-200, 200)
            petCastBarXPos:SetValue(0)
            petCastBarYPos:SetMinMaxValues(-200, 200)
            petCastBarYPos:SetValue(0)
        end
        BBF.petCastBarTestMode()
    end)
    CreateTooltip(petDetachCastbar, L["Tooltip_Detach_Castbar"])

    local petCastBarShowText = CreateCheckbox("petCastBarShowText", L["Text"], contentFrame, nil, BBF.petCastBarTestMode)
    petCastBarShowText:SetPoint("TOPLEFT", petDetachCastbar, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(petCastBarShowText, L["Show_Castbar_Text"], L["Tooltip_Show_Castbar_Text_Desc"])

    local petCastBarShowBorder = CreateCheckbox("petCastBarShowBorder", L["Border"], contentFrame, nil, BBF.petCastBarTestMode)
    petCastBarShowBorder:SetPoint("LEFT", showPetCastBarIcon.text, "RIGHT", 5, 0)
    CreateTooltipTwo(petCastBarShowBorder, L["Show_Castbar_Border"], L["Tooltip_Show_Castbar_Border_Desc"])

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
        petCastBarScale:SetValue(0.92)
        petCastBarIconScale:SetValue(1)
        petCastBarXPos:SetValue(0)
        petCastBarYPos:SetValue(0)
        petCastBarWidth:SetValue(137)
        petCastBarHeight:SetValue(10)
        petCastBarTimer:SetChecked(false)
        showPetCastBarIcon:SetChecked(true)
        petCastBarShowText:SetChecked(true)
        petCastBarShowBorder:SetChecked(true)
        petDetachCastbar:SetChecked(false)
        BetterBlizzFramesDB.petCastBarShowText = true
        BetterBlizzFramesDB.petCastBarShowBorder = true
        BetterBlizzFramesDB.petDetachCastbar = false
        BetterBlizzFramesDB.petCastBarTimer = false
        BetterBlizzFramesDB.showPetCastBarIcon = true
        BBF.petCastBarTestMode()
        BBF.CastBarTimerCaller()
    end)

   ----------------------
    -- Focus Castbar
    ----------------------
    local anchorSubFocusCastbar = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    anchorSubFocusCastbar:SetPoint("CENTER", mainGuiAnchor2, "CENTER", fourthLineX, firstLineY+12)
    anchorSubFocusCastbar:SetText(L["Focus_Castbar"])

    local focusCastbarBorder = CreateBorderedFrame(anchorSubFocusCastbar, 157, 386, 0, -155, contentFrame)

    local focusCastBar = contentFrame:CreateTexture(nil, "ARTWORK")
    focusCastBar:SetAtlas("ui-castingbar-full-applyingcrafting")
    focusCastBar:SetSize(110, 13)
    focusCastBar:SetPoint("BOTTOM", anchorSubFocusCastbar, "TOP", -1, 5)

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
    CreateTooltipTwo(focusToTCastbarAdjustment, L["ToT_Offset"], L["Tooltip_FocusToT_Castbar_Adjustment_Desc"])

    local focusToTAdjustmentOffsetY = CreateSlider(focusToTCastbarAdjustment, L["extra"], -20, 50, 1, "focusToTAdjustmentOffsetY", "Y", 55)
    focusToTAdjustmentOffsetY:SetPoint("LEFT", focusToTCastbarAdjustment.text, "RIGHT", 2, -5)
    CreateTooltip(focusToTAdjustmentOffsetY, L["Tooltip_ToT_Adjustment_Offset_Y_Desc"])

    focusToTCastbarAdjustment:HookScript("OnClick", function(self)
        if self:GetChecked() then
            focusToTAdjustmentOffsetY:Enable()
            focusToTAdjustmentOffsetY:SetAlpha(1)
        else
            focusToTAdjustmentOffsetY:Disable()
            focusToTAdjustmentOffsetY:SetAlpha(0.5)
        end
    end)

    if BetterBlizzFramesDB.focusDetachCastbar then
        BetterBlizzFramesDB.focusDetachCastbar = false
    end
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
            focusToTCastbarAdjustment:Enable()
            focusToTCastbarAdjustment:SetAlpha(1)
            focusToTAdjustmentOffsetY:Enable()
            focusToTAdjustmentOffsetY:SetAlpha(1)
        end
    end)
    CreateTooltip(focusDetachCastbar, L["Tooltip_Detach_Castbar"])
    notWorking(focusDetachCastbar, true)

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
        else
            focusToTCastbarAdjustment:Enable()
            focusToTCastbarAdjustment:SetAlpha(1)
            focusToTAdjustmentOffsetY:Enable()
            focusToTAdjustmentOffsetY:SetAlpha(1)
        end
    end)
    if BetterBlizzFramesDB.focusStaticCastbar then
        focusToTCastbarAdjustment:Disable()
        focusToTCastbarAdjustment:SetAlpha(0.5)
        focusToTAdjustmentOffsetY:Disable()
        focusToTAdjustmentOffsetY:SetAlpha(0.5)
        focusDetachCastbar:SetChecked(false)
        BetterBlizzFramesDB.focusDetachCastbar = false
    end

    local focusCastBarShowText = CreateCheckbox("focusCastBarShowText", L["Text"], contentFrame, nil, BBF.ChangeCastbarSizes)
    focusCastBarShowText:SetPoint("TOPLEFT", focusDetachCastbar, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(focusCastBarShowText, L["Show_Castbar_Text"], L["Tooltip_Show_Castbar_Text_Desc"])

    local focusCastBarShowBorder = CreateCheckbox("focusCastBarShowBorder", L["Border"], contentFrame, nil, BBF.ChangeCastbarSizes)
    focusCastBarShowBorder:SetPoint("LEFT", focusCastBarShowText.text, "RIGHT", 5, 0)
    CreateTooltipTwo(focusCastBarShowBorder, L["Show_Castbar_Border"], L["Tooltip_Show_Castbar_Border_Desc"])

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
        focusCastBarHeight:SetValue(11)
        focusCastBarTimer:SetChecked(false)
        BetterBlizzFramesDB.focusCastBarTimer = false
        focusStaticCastbar:SetChecked(false)
        BetterBlizzFramesDB.focusStaticCastbar = false
        focusDetachCastbar:SetChecked(false)
        BetterBlizzFramesDB.focusDetachCastbar = false
        focusCastBarShowText:SetChecked(true)
        BetterBlizzFramesDB.focusCastBarShowText = true
        focusCastBarShowBorder:SetChecked(true)
        BetterBlizzFramesDB.focusCastBarShowBorder = true
        focusToTCastbarAdjustment:Enable()
        focusToTCastbarAdjustment:SetAlpha(1)
        focusToTCastbarAdjustment:SetChecked(true)
        focusToTAdjustmentOffsetY:Enable()
        focusToTAdjustmentOffsetY:SetAlpha(1)
        focusToTAdjustmentOffsetY:SetValue(0)
        BetterBlizzFramesDB.focusToTCastbarAdjustment = true
        BBF.ChangeCastbarSizes()
        BBF.CastbarAdjustCaller()
        BBF.CastBarTimerCaller()
    end)


   ----------------------
    -- Player Castbar
    ----------------------
    local anchorSubPlayerCastbar = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    anchorSubPlayerCastbar:SetPoint("CENTER", mainGuiAnchor2, "CENTER", firstLineX, firstLineY+12)
    anchorSubPlayerCastbar:SetText(L["Player_Castbar"])

    local playerCastbarBorder = CreateBorderedFrame(anchorSubPlayerCastbar, 157, 386, 0, -155, contentFrame)

    local playerCastBar = contentFrame:CreateTexture(nil, "ARTWORK")
    playerCastBar:SetAtlas("ui-castingbar-filling-standard")
    playerCastBar:SetSize(110, 13)
    playerCastBar:SetPoint("BOTTOM", anchorSubPlayerCastbar, "TOP", -1, 5)


    local playerCastBarScale = CreateSlider(contentFrame, L["Size"], 0.1, 1.9, 0.01, "playerCastBarScale")
    playerCastBarScale:SetPoint("TOP", anchorSubPlayerCastbar, "BOTTOM", 0, -15)

    local playerCastBarXPos, playerCastBarYPos

    if not BBF.isTBC and not BBF.isMoP and not BBF.isEra then --handled by edit mode in tbc
        playerCastBarXPos = CreateSlider(contentFrame, L["X_Offset"], -200, 200, 1, "playerCastBarXPos", "X")
        playerCastBarXPos:SetPoint("TOP", playerCastBarScale, "BOTTOM", 0, -15)

        playerCastBarYPos = CreateSlider(contentFrame, L["Y_Offset"], -200, 200, 1, "playerCastBarYPos", "Y")
        playerCastBarYPos:SetPoint("TOP", playerCastBarXPos, "BOTTOM", 0, -15)
    end

    local playerCastBarWidth = CreateSlider(contentFrame, L["Width"], 90, 300, 1, "playerCastBarWidth")
    playerCastBarWidth:SetPoint("TOP", playerCastBarYPos or playerCastBarScale, "BOTTOM", 0, -15)

    local playerCastBarHeight = CreateSlider(contentFrame, L["Height"], 5, 30, 1, "playerCastBarHeight")
    playerCastBarHeight:SetPoint("TOP", playerCastBarWidth, "BOTTOM", 0, -15)

    local playerCastBarIconScale = CreateSlider(contentFrame, L["Icon_Size"], 0.4, 2, 0.01, "playerCastBarIconScale")
    playerCastBarIconScale:SetPoint("TOP", playerCastBarHeight, "BOTTOM", 0, -15)

    local playerCastbarIconXPos = CreateSlider(contentFrame, L["Icon_X_Offset"], -50, 50, 1, "playerCastbarIconXPos")
    playerCastbarIconXPos:SetPoint("TOP", playerCastBarIconScale, "BOTTOM", 0, -15)

    local playerCastbarIconYPos = CreateSlider(contentFrame, L["Icon_Y_Offset"], -50, 50, 1, "playerCastbarIconYPos")
    playerCastbarIconYPos:SetPoint("TOP", playerCastbarIconXPos, "BOTTOM", 0, -15)

    local playerCastBarShowIcon = CreateCheckbox("playerCastBarShowIcon", L["Icon"], contentFrame, nil, BBF.ShowPlayerCastBarIcon)
    playerCastBarShowIcon:SetPoint("TOPLEFT", playerCastbarIconYPos, "BOTTOMLEFT", 10, -4)
    CreateTooltip(playerCastBarShowIcon, L["Tooltip_Player_Castbar_Icon"])

    local playerCastBarTimer = CreateCheckbox("playerCastBarTimer", L["Timer"], contentFrame, nil, BBF.CastBarTimerCaller)
    playerCastBarTimer:SetPoint("LEFT", playerCastBarShowIcon.Text, "RIGHT", 10, 0)
    CreateTooltipTwo(playerCastBarTimer, L["Timer"], L["Tooltip_Castbar_Timer"] .. "\n\n|cff32f795" .. L["Right_Click_To_Open_Options"] .. "|r")
    playerCastBarTimer:HookScript("OnMouseDown", function(_, button)
        if button == "RightButton" then
            GameTooltip:Hide()
            BBF.OpenCastBarTimerOptions("playerCastBarTimer")
        end
    end)
    playerCastBarTimer.searchPopup = true
    playerCastBarTimer:HookScript("OnClick", BBF.RefreshCastBarTimerOptions)

    local playerCastBarShowText = CreateCheckbox("playerCastBarShowText", L["Text"], contentFrame, nil, BBF.ChangeCastbarSizes)
    playerCastBarShowText:SetPoint("TOPLEFT", playerCastBarShowIcon, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(playerCastBarShowText, L["Show_Castbar_Text"], L["Tooltip_Show_Castbar_Text_Desc"])

    local playerCastBarShowBorder = CreateCheckbox("playerCastBarShowBorder", L["Border"], contentFrame, nil, BBF.ChangeCastbarSizes)
    playerCastBarShowBorder:SetPoint("TOPLEFT", playerCastBarTimer, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(playerCastBarShowBorder, L["Show_Castbar_Border"], L["Tooltip_Show_Castbar_Border_Desc"])

    local resetPlayerCastbar = CreateFrame("Button", nil, contentFrame, "UIPanelButtonTemplate")
    resetPlayerCastbar:SetText(L["Reset"])
    resetPlayerCastbar:SetWidth(70)
    resetPlayerCastbar:SetPoint("TOP", playerCastbarBorder, "BOTTOM", 0, -2)
    resetPlayerCastbar:SetScript("OnClick", function()
        playerCastBarScale:SetMinMaxValues(0.1, 1.9)
        playerCastBarIconScale:SetMinMaxValues(0.4, 2)
        playerCastBarWidth:SetMinMaxValues(90, 300)
        playerCastBarHeight:SetMinMaxValues(5, 30)
        playerCastbarIconXPos:SetMinMaxValues(-50, 50)
        playerCastbarIconYPos:SetMinMaxValues(-50, 50)
        if playerCastBarXPos then playerCastBarXPos:SetMinMaxValues(-200, 200) end
        if playerCastBarYPos then playerCastBarYPos:SetMinMaxValues(-200, 200) end
        playerCastBarScale:SetValue(1)
        playerCastBarIconScale:SetValue(1)
        if playerCastBarXPos then playerCastBarXPos:SetValue(0) end
        if playerCastBarYPos then playerCastBarYPos:SetValue(0) end
        playerCastbarIconXPos:SetValue(0)
        playerCastbarIconYPos:SetValue(0)
        playerCastBarWidth:SetValue(195)
        playerCastBarHeight:SetValue(13)
        playerCastBarShowIcon:SetChecked(false)
        playerCastBarTimer:SetChecked(false)
        playerCastBarShowText:SetChecked(true)
        playerCastBarShowBorder:SetChecked(true)
        BetterBlizzFramesDB.playerCastBarShowText = true
        BetterBlizzFramesDB.playerCastBarShowBorder = true
        BetterBlizzFramesDB.playerCastBarShowIcon = false
        BetterBlizzFramesDB.playerCastBarTimer = false
        BetterBlizzFramesDB.playerStaticCastbar = false
        BBF.ResetCastBarTimerPosition("playerCastBarTimer")
        --CastingBarFrame.showShield = false
        BBF.ChangeCastbarSizes()
        BBF.CastBarTimerCaller()
        BBF.ShowPlayerCastBarIcon()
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
            --ColorPickerFrame.Content.ColorSwatchCurrent:SetAlpha(a)
            BBF.CastbarRecolorWidgets()
            BBF.UpdateInterruptIconSettings()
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

    local castBarInterruptHighlighterText = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    castBarInterruptHighlighterText:SetPoint("LEFT", contentFrame, "TOPRIGHT", -235, -485)
    castBarInterruptHighlighterText:SetText(L["Label_Castbar_Edge_Highlight_Settings"])

    local castBarInterruptHighlighter = CreateCheckbox("castBarInterruptHighlighter", L["Castbar_Edge_Highlight"], contentFrame, nil, BBF.CastbarRecolorWidgets)
    castBarInterruptHighlighter:SetPoint("TOPLEFT", castBarInterruptHighlighterText, "BOTTOMLEFT", 0, pixelsOnFirstBox)
    CreateTooltip(castBarInterruptHighlighter, L["Tooltip_Edge_Highlight"])

    local targetCastbarEdgeHighlight = CreateCheckbox("targetCastbarEdgeHighlight", L["Target"], castBarInterruptHighlighter, nil, BBF.CastbarRecolorWidgets)
    targetCastbarEdgeHighlight:SetPoint("TOPLEFT", castBarInterruptHighlighter, "BOTTOMLEFT", 15, pixelsBetweenBoxes)
    CreateTooltip(targetCastbarEdgeHighlight, L["Tooltip_Target_Castbar"])

    local focusCastbarEdgeHighlight = CreateCheckbox("focusCastbarEdgeHighlight", L["Focus"], castBarInterruptHighlighter, nil, BBF.CastbarRecolorWidgets)
    focusCastbarEdgeHighlight:SetPoint("LEFT", targetCastbarEdgeHighlight.text, "RIGHT", 0, 0)
    CreateTooltip(focusCastbarEdgeHighlight, L["Tooltip_Focus_Castbar"])

    local castBarInterruptHighlighterColorDontInterrupt = CreateCheckbox("castBarInterruptHighlighterColorDontInterrupt", L["Recolor_Between_Portion"], castBarInterruptHighlighter, nil, BBF.CastbarRecolorWidgets)
    castBarInterruptHighlighterColorDontInterrupt:SetPoint("TOPLEFT", targetCastbarEdgeHighlight, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(castBarInterruptHighlighterColorDontInterrupt, L["Tooltip_Castbar_Color_Between"])

    local castBarInterruptHighlighterDontInterruptRGB = CreateFrame("Button", nil, castBarInterruptHighlighterColorDontInterrupt, "UIPanelButtonTemplate")
    castBarInterruptHighlighterDontInterruptRGB:SetText(L["Color"])
    castBarInterruptHighlighterDontInterruptRGB:SetPoint("LEFT", castBarInterruptHighlighterColorDontInterrupt.text, "RIGHT", 2, 0)
    castBarInterruptHighlighterDontInterruptRGB:SetSize(50, 20)
    CreateTooltip(castBarInterruptHighlighterDontInterruptRGB, L["Tooltip_Castbar_Color_Between"])
    local castBarInterruptHighlighterDontInterruptRGBIcon = contentFrame:CreateTexture(nil, "ARTWORK")
    castBarInterruptHighlighterDontInterruptRGBIcon:SetAtlas("newplayertutorial-icon-key")
    castBarInterruptHighlighterDontInterruptRGBIcon:SetSize(18, 17)
    castBarInterruptHighlighterDontInterruptRGBIcon:SetPoint("LEFT", castBarInterruptHighlighterDontInterruptRGB, "RIGHT", 0, -1)
    UpdateColorSquare(castBarInterruptHighlighterDontInterruptRGBIcon, unpack(BetterBlizzFramesDB["castBarInterruptHighlighterDontInterruptRGB"] or {1, 1, 1}))
    castBarInterruptHighlighterDontInterruptRGB:SetScript("OnClick", function()
        OpenColorPicker("castBarInterruptHighlighterDontInterruptRGB", castBarInterruptHighlighterDontInterruptRGBIcon)
    end)

    local castBarInterruptHighlighterStartTime = CreateSlider(castBarInterruptHighlighter, L["Start_Seconds"], 0, 2, 0.01, "castBarInterruptHighlighterStartTime", "Height")
    castBarInterruptHighlighterStartTime:SetPoint("TOPLEFT", castBarInterruptHighlighterColorDontInterrupt, "BOTTOMLEFT", 10, -6)
    CreateTooltip(castBarInterruptHighlighterStartTime, L["Tooltip_Interrupt_Highlighter_Start"])

    local castBarInterruptHighlighterEndTime = CreateSlider(castBarInterruptHighlighter, L["End_Seconds"], 0, 2, 0.01, "castBarInterruptHighlighterEndTime", "Height")
    castBarInterruptHighlighterEndTime:SetPoint("TOPLEFT", castBarInterruptHighlighterStartTime, "BOTTOMLEFT", 0, -10)
    CreateTooltip(castBarInterruptHighlighterEndTime, L["Tooltip_Interrupt_Highlighter_End"])

    local castBarInterruptHighlighterInterruptRGB = CreateFrame("Button", nil, castBarInterruptHighlighter, "UIPanelButtonTemplate")
    castBarInterruptHighlighterInterruptRGB:SetText(L["Color"])
    castBarInterruptHighlighterInterruptRGB:SetPoint("LEFT", castBarInterruptHighlighterEndTime, "RIGHT", 0, 15)
    castBarInterruptHighlighterInterruptRGB:SetSize(50, 20)
    CreateTooltip(castBarInterruptHighlighterInterruptRGB, L["Tooltip_Castbar_Edge_Color"])
    local castBarInterruptHighlighterInterruptRGBIcon = contentFrame:CreateTexture(nil, "ARTWORK")
    castBarInterruptHighlighterInterruptRGBIcon:SetAtlas("newplayertutorial-icon-key")
    castBarInterruptHighlighterInterruptRGBIcon:SetSize(18, 17)
    castBarInterruptHighlighterInterruptRGBIcon:SetPoint("LEFT", castBarInterruptHighlighterInterruptRGB, "RIGHT", 0, -1)
    UpdateColorSquare(castBarInterruptHighlighterInterruptRGBIcon, unpack(BetterBlizzFramesDB["castBarInterruptHighlighterInterruptRGB"] or {1, 1, 1}))
    castBarInterruptHighlighterInterruptRGB:SetScript("OnClick", function()
        OpenColorPicker("castBarInterruptHighlighterInterruptRGB", castBarInterruptHighlighterInterruptRGBIcon)
    end)

    castBarInterruptHighlighter:HookScript("OnClick", function(self)
        CheckAndToggleCheckboxes(castBarInterruptHighlighter)
        if self:GetChecked() then
            if BetterBlizzFramesDB.castBarInterruptHighlighterColorDontInterrupt then
                castBarInterruptHighlighterDontInterruptRGBIcon:SetAlpha(1)
            end
            castBarInterruptHighlighterInterruptRGBIcon:SetAlpha(1)
        else
            castBarInterruptHighlighterDontInterruptRGBIcon:SetAlpha(0)
            castBarInterruptHighlighterInterruptRGBIcon:SetAlpha(0)
        end
    end)

    castBarInterruptHighlighterColorDontInterrupt:HookScript("OnClick", function(self)
        CheckAndToggleCheckboxes(castBarInterruptHighlighter)
        if self:GetChecked() then
            castBarInterruptHighlighterDontInterruptRGBIcon:SetAlpha(1)
        else
            castBarInterruptHighlighterDontInterruptRGBIcon:SetAlpha(0)
        end
    end)



    local castBarRecolorInterrupt = CreateCheckbox("castBarRecolorInterrupt", L["Interrupt_CD_Color"], contentFrame, nil, BBF.CastbarRecolorWidgets)
    castBarRecolorInterrupt:SetPoint("LEFT", contentFrame, "TOPRIGHT", -435, -465)
    CreateTooltip(castBarRecolorInterrupt, L["Tooltip_Interrupt_CD_Color_Desc"])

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
    castbarTestButton:SetPoint("LEFT", castBarNoInterruptColorIcon, "RIGHT", 50, 41)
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


    local buffsOnTopReverseCastbarMovement = CreateCheckbox("buffsOnTopReverseCastbarMovement", L["Buffs_On_Top_Reverse"], contentFrame, nil, BBF.CastbarAdjustCaller)
    buffsOnTopReverseCastbarMovement:SetPoint("LEFT", contentFrame, "TOPRIGHT", -470, -555)
    CreateTooltipTwo(buffsOnTopReverseCastbarMovement, L["Buffs_On_Top_Reverse"], L["Tooltip_Reverse_Castbar_Movement_Desc"])
    --notWorking(buffsOnTopReverseCastbarMovement, true)

    -- local normalCastbarForEmpoweredCasts = CreateCheckbox("normalCastbarForEmpoweredCasts", L["Normal_Evoker_Empowered_Castbar"], contentFrame, nil, BBF.HookCastbarsForEvoker)
    -- normalCastbarForEmpoweredCasts:SetPoint("TOPLEFT", buffsOnTopReverseCastbarMovement, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    -- CreateTooltip(normalCastbarForEmpoweredCasts, "Change Evoker empowered castbars to look like normal ones. (Easier to see if you can interrupt)")
    -- notWorking(normalCastbarForEmpoweredCasts, true)

    local castBarTargetText = CreateCheckbox("castBarTargetText", L["Castbar_Target_Text"], contentFrame)
    castBarTargetText:SetPoint("TOPLEFT", buffsOnTopReverseCastbarMovement, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(castBarTargetText, L["Castbar_Target_Text"], L["Tooltip_Castbar_Target_Text_Desc"] .. "\n\n|cff32f795" .. L["Right_Click_To_Open_Options"] .. "|r")
    castBarTargetText:HookScript("OnClick", function()
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    local castBarTargetTextOptionsFrame
    local function OpenCastbarTargetTextOptions()
        if not castBarTargetTextOptionsFrame then
            castBarTargetTextOptionsFrame = CreateFrame("Frame", "BBFCastbarTargetTextOptionsFrame", UIParent, "BasicFrameTemplateWithInset")
            castBarTargetTextOptionsFrame:SetSize(410, 300)
            castBarTargetTextOptionsFrame:SetPoint("CENTER")
            castBarTargetTextOptionsFrame:SetFrameStrata("FULLSCREEN_DIALOG")
            BBF.TrackPopup(castBarTargetTextOptionsFrame)
            castBarTargetTextOptionsFrame:SetFrameLevel(550)
            castBarTargetTextOptionsFrame:SetMovable(true)
            castBarTargetTextOptionsFrame:EnableMouse(true)
            castBarTargetTextOptionsFrame:RegisterForDrag("LeftButton")
            castBarTargetTextOptionsFrame:SetScript("OnDragStart", castBarTargetTextOptionsFrame.StartMoving)
            castBarTargetTextOptionsFrame:SetScript("OnDragStop", castBarTargetTextOptionsFrame.StopMovingOrSizing)
            castBarTargetTextOptionsFrame.title = castBarTargetTextOptionsFrame:CreateFontString(nil, "OVERLAY")
            castBarTargetTextOptionsFrame.title:SetFontObject("GameFontHighlight")
            castBarTargetTextOptionsFrame.title:SetPoint("LEFT", castBarTargetTextOptionsFrame.TitleBg, "LEFT", 5, 0)
            castBarTargetTextOptionsFrame.title:SetText(L["Castbar_Target_Text_Options"])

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

            local targetColumn = CreateTargetTextColumn(10, FocusFrame and L["Target_And_Focus_Arena_Names"] or L["Target"], hideOnNpcs, "castBarTargetTextOutside", "castBarTargetTextAnchorDropdown")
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

    local raiseTargetCastbarStrata = CreateCheckbox("raiseTargetCastbarStrata", L["Raise_Castbar_Stratas"], contentFrame, nil, BBF.RaiseTargetCastbarStratas)
    raiseTargetCastbarStrata:SetPoint("TOPLEFT", castBarTargetText, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(raiseTargetCastbarStrata, L["Raise_Castbar_Stratas"], L["Tooltip_Raise_Castbar_Strata_Desc"])

    local hideInterruptedBy = CreateCheckbox("hideInterruptedBy", L["Hide_Who_Interrupted"], contentFrame, nil, BBF.HideInterruptedBy)
    hideInterruptedBy:SetPoint("TOPLEFT", raiseTargetCastbarStrata, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hideInterruptedBy, L["Hide_Who_Interrupted"], L["Tooltip_Hide_Who_Interrupted_Desc"])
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
    CreateTitle(BetterBlizzFramesSubPanel)

    local bgImg = BetterBlizzFramesSubPanel:CreateTexture(nil, "BACKGROUND")
    bgImg:SetColorTexture(0,0,0,0.4)
    bgImg:SetPoint("CENTER", BetterBlizzFramesSubPanel, "CENTER", -8, 4)
    bgImg:SetSize(680, 610)
    -- bgImg:SetAlpha(0.4)
    -- bgImg:SetVertexColor(0,0,0)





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

    local focusToTXPos = CreateSlider(contentFrame, L["X_Offset"], -100, 100, 1, "focusToTXPos", "X")
    focusToTXPos:SetPoint("TOP", focusToTScale, "BOTTOM", 0, -15)

    local focusToTYPos = CreateSlider(contentFrame, L["Y_Offset"], -100, 100, 1, "focusToTYPos", "Y")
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
    CreateTooltipTwo(absorbIndicatorTestMode, L["Absorb_Indicator"])
    absorbIndicatorTestMode.searchExtraTerms = { L["Absorb_Indicator"] }
    absorbIndicatorTestMode:SetPoint("TOPLEFT", playerAbsorbAnchorDropdown, "BOTTOMLEFT", 10, pixelsBetweenBoxes)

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

    local combatIndicatorAssumePalaCombat = CreateCheckbox("combatIndicatorAssumePalaCombat", L["Assume_Pala_Combat"], contentFrame)
    combatIndicatorAssumePalaCombat:SetPoint("TOPLEFT", combatIndicatorShowSap, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(combatIndicatorAssumePalaCombat, L["Tooltip_Assume_Paladin_Combat_Title"], L["Tooltip_Assume_Paladin_Combat_Desc"], L["Tooltip_Assume_Paladin_Combat_Extra"])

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
    combatIndicatorRound:SetPoint("TOPLEFT", combatIndicatorAssumePalaCombat, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    combatIndicatorRound:HookScript("OnClick", function(self)
        BBF.CombatIndicatorCaller()
    end)
    CreateTooltip(combatIndicatorRound, L["Tooltip_Combat_Round_Icon"])

    local combatIndicatorHumanoidOnly = CreateCheckbox("combatIndicatorHumanoidOnly", L["Humanoids_Only"], contentFrame)
    combatIndicatorHumanoidOnly:SetPoint("TOPLEFT", combatIndicatorRound, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(combatIndicatorHumanoidOnly, L["Tooltip_Humanoids_Only"])

    local combatIndicatorCampfire = CreateCheckbox("combatIndicatorCampfire", L["Show_Out_Of_Combat"], combatIndicatorHumanoidOnly)
    combatIndicatorCampfire:SetPoint("TOPLEFT", combatIndicatorHumanoidOnly, "BOTTOMLEFT", 15, pixelsBetweenBoxes)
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
    playerCombatIndicator:SetPoint("TOPLEFT", combatIndicatorCampfire, "BOTTOMLEFT", -15, -8)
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
    CreateTooltip(targetRacialIndicator, L["Tooltip_Absorb_Show_Target"])

    local focusRacialIndicator = CreateCheckbox("focusRacialIndicator", L["Focus"], contentFrame)
    focusRacialIndicator:SetPoint("LEFT", targetRacialIndicator.Text, "RIGHT", 12, 0)
    focusRacialIndicator:HookScript("OnClick", function(self)
        BBF.RacialIndicatorCaller()
    end)
    CreateTooltip(focusRacialIndicator, L["Tooltip_Show_On_FocusFrame"])

    local racialIndicatorNpcs = CreateCheckbox("racialIndicatorNpcs", L["NPCs"], contentFrame)
    racialIndicatorNpcs:SetPoint("TOPLEFT", targetRacialIndicator, "BOTTOMLEFT", 12, pixelsBetweenBoxes)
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
    CreateTooltipTwo(questIndicatorTestMode, L["Quest_Indicator"])
    questIndicatorTestMode.searchExtraTerms = { L["Quest_Indicator"] }
    questIndicatorTestMode:SetPoint("TOPLEFT", questIndicatorYPos, "BOTTOMLEFT", 10, -4)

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
        CreateTooltip(target, L["Tooltip_Absorb_Show_Target"])

        local focus = CreateCheckbox("focusClassIndicator", L["Focus"], contentFrame, nil, BBF.ClassIndicatorCaller)
        focus:SetPoint("LEFT", target.Text, "RIGHT", 12, 0)
        CreateTooltip(focus, L["Tooltip_Show_On_FocusFrame"])

        local classColorBorder = CreateCheckbox("classIndicatorClassColorBorder", L["Class_Color_Border"], contentFrame, nil, BBF.ClassIndicatorCaller)
        classColorBorder:SetPoint("TOPLEFT", target, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
        CreateTooltip(classColorBorder, L["Class_Color_Border"])
    end

    BBF.LayoutSettingsBoxes({
        anchorSubAbsorb,
        anchorSubOutOfCombat,
        anchorSubracialIndicator,
        anchorSubInterruptIcon,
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
        table.insert(ft.toggles, CreateFeatureToggle(anchorSubracialIndicator, ft.CheckboxToggle("racialIndicator")))
        anchorSubracialIndicator.featureOption = "racialIndicator"
        table.insert(ft.toggles, CreateFeatureToggle(anchorSubClassIndicator, ft.CheckboxToggle("classIndicator")))
        anchorSubClassIndicator.featureOption = "classIndicator"
        table.insert(ft.toggles, CreateFeatureToggle(anchorSubInterruptIcon, ft.CheckboxToggle("castBarInterruptIconEnabled")))
        anchorSubInterruptIcon.featureOption = "castBarInterruptIconEnabled"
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
    bgImg:SetColorTexture(0,0,0,0.4)
    bgImg:SetPoint("CENTER", guiFrameLook, "CENTER", -8, 4)
    bgImg:SetSize(680, 610)

    local function CreateSectionHeader(text, atlas, iconWidth, iconHeight, relativeTo, relativePoint, x, y)
        local header = guiFrameLook:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        header:SetPoint("TOPLEFT", relativeTo, relativePoint, x, y)
        header:SetText(text)
        header:SetFont(fontLarge, 16)
        header:SetTextColor(1, 1, 1)
        local icon = guiFrameLook:CreateTexture(nil, "ARTWORK")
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
        local f = CreateFrame("Frame", "BBFFontTexture" .. key .. "Window", UIParent, "BasicFrameTemplateWithInset")
        f:SetSize(260, 97)
        f:SetFrameStrata("FULLSCREEN_DIALOG")
        BBF.TrackPopup(f)
        f:SetFrameLevel(550)
        f:SetClampedToScreen(true)
        f:SetToplevel(true)
        f:EnableMouse(true)
        f:SetMovable(true)
        f:RegisterForDrag("LeftButton")
        f:SetScript("OnDragStart", f.StartMoving)
        f:SetScript("OnDragStop", f.StopMovingOrSizing)
        f.title = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        f.title:SetPoint("TOP", f, "TOP", 0, -6)
        f.title:SetText(checkbox.Text:GetText())
        f:SetWidth(Clamp(f.title:GetStringWidth() + 60, 260, 340))
        KeepPopupInSettings(f, BetterBlizzFrames, "DIALOG", checkbox)
        f:Hide()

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
            if button ~= "RightButton" then return end
            if f:IsShown() then
                f:Hide()
                return
            end
            f:ClearAllPoints()
            f:SetPoint("TOPLEFT", self, "BOTTOMLEFT", 0, -6)
            f:Show()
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
        label:SetFont(fontMedium, 13)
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

    local function AddTextureRow(f, settingKey, func)
        local dropdown = f.Add(CreateTextureDropdown(settingKey, f, L["Select_Texture"], settingKey, func,
            { anchorFrame = f, x = 0, y = 0, label = L["Texture"] }))
        textureDropdowns[settingKey] = dropdown
        AddRow(f, L["Texture"], dropdown)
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
    local fontsText = CreateSectionHeader(L["Fonts"], "transmog-icon-chat", 20, 20, guiFrameLook, "TOPLEFT", 40, -10)

    local changeUnitFrameFont = CreateCheckbox("changeUnitFrameFont", L["Tooltip_Change_UnitFrame_Font_Desc"], guiFrameLook)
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
        f.Finish()
    end

    local changeUnitFrameValueFont = CreateCheckbox("changeUnitFrameValueFont", L["Tooltip_Change_UnitFrame_Number_Font_Desc"], guiFrameLook)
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

    local changePartyFrameFont = CreateCheckbox("changePartyFrameFont", L["Change_Party_Font"], guiFrameLook)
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
        AddCheck(f, color)
        AddShadowBox(f, "partyFrameFontShadow")
        f.Finish()
    end

    local changeActionBarFont = CreateCheckbox("changeActionBarFont", L["Change_ActionBar_Font"], guiFrameLook)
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

    local changeActionBarCDFont = CreateCheckbox("changeActionBarCDFont", L["Change_ActionBar_CD_Font"], guiFrameLook, nil, BBF.ActionBarCooldownFont)
    changeActionBarCDFont:SetPoint("TOPLEFT", changeActionBarFont, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(changeActionBarCDFont, L["Change_ActionBar_CD_Font"], L["Tooltip_Change_ActionBar_CD_Font_Desc"] .. rightClickHint)
    do
        local f = AddPopup(changeActionBarCDFont, "ActionBarCDFont")
        AddFontRows(f, "actionBarCD", BBF.ActionBarCooldownFont)
        AddShadowBox(f, "actionBarCDFontShadow", BBF.ActionBarCooldownFont)
        f.Finish()
    end

    local changeAllFontsIngame = CreateCheckbox("changeAllFontsIngame", L["Tooltip_One_Font_All_Text_Desc"], guiFrameLook)
    changeAllFontsIngame:SetPoint("TOPLEFT", changeActionBarCDFont, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(changeAllFontsIngame, L["Tooltip_One_Font_All_Text_Desc"], L["Tooltip_One_Font"] .. rightClickHint, L["Tooltip_One_Font_Note"])
    changeAllFontsIngame:HookScript("OnClick", function(self)
        BBF.SetCustomFonts()
        ReloadWhenOff(self)
    end)
    do
        local f = AddPopup(changeAllFontsIngame, "AllFonts")
        local font = f.Add(CreateFontDropdown("allIngameFont", f, L["Select_Font"], "allIngameFont", function()
            BBF.SetCustomFonts()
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

    local useSlugFonts = CreateCheckbox("useSlugFonts", L["Use_Slug_Fonts"], guiFrameLook)
    useSlugFonts:SetPoint("TOPLEFT", changeAllFontsIngame, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(useSlugFonts, L["Use_Slug_Fonts"], string.format(L["Tooltip_Use_Slug_Fonts_Desc"], L["Tooltip_One_Font_All_Text_Desc"]), L["Tooltip_Use_Slug_Fonts_Note"])
    useSlugFonts:HookScript("OnClick", function()
        BBF.SetCustomFonts()
        BBF.ActionBarCooldownFont()
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    ----------------------
    -- Miscellaneous
    ----------------------
    local miscText = CreateSectionHeader(L["Miscellaneous"], "Campaign-QuestLog-LoreBook", 22, 22, useSlugFonts, "BOTTOMLEFT", 24, -16)

    local changeXpBarTexture = CreateCheckbox("changeXpBarTexture", L["Change_XP_Rep_Bar_Texture"], guiFrameLook)
    changeXpBarTexture:SetPoint("TOPLEFT", miscText, "BOTTOMLEFT", -24, pixelsOnFirstBox)
    CreateTooltipTwo(changeXpBarTexture, L["Change_XP_Rep_Bar_Texture"], L["Tooltip_Change_XP_Rep_Bar_Texture_Desc"] .. rightClickHint)
    changeXpBarTexture:HookScript("OnClick", function()
        BBF.XpBarTexture()
    end)
    do
        local f = AddPopup(changeXpBarTexture, "XpBarTexture")
        AddSingleTexture(f, "xpBarTexture", function() BBF.XpBarTexture() end)
    end


    ----------------------
    -- Custom Media
    ----------------------
    local customMediaText = CreateSectionHeader(L["Custom_Media"], "optionsicon-brown", 22, 22, changeXpBarTexture, "BOTTOMLEFT", 24, -26)

    local howStepOne = guiFrameLook:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    howStepOne:SetJustifyH("LEFT")
    howStepOne:SetFont(fontMedium, 12)
    howStepOne:SetPoint("TOPLEFT", customMediaText, "BOTTOMLEFT", -20, -10)
    howStepOne:SetText(L["Label_Create_New_Folder_Your_Addons"])

    local fontEditBox = CreateFrame("EditBox", nil, guiFrameLook, "InputBoxTemplate")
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

    local howStepTwo = guiFrameLook:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    howStepTwo:SetJustifyH("LEFT")
    howStepTwo:SetFont(fontMedium, 12)
    howStepTwo:SetPoint("TOPLEFT", fontEditBox, "BOTTOMLEFT", -5, -13)
    howStepTwo:SetText(L["How_Custom_Media_2"])

    local textureEditBox = CreateFrame("EditBox", nil, guiFrameLook, "InputBoxTemplate")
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

    local howStepThree = guiFrameLook:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    howStepThree:SetJustifyH("LEFT")
    howStepThree:SetFont(fontMedium, 12)
    howStepThree:SetPoint("TOPLEFT", textureEditBox, "BOTTOMLEFT", -5, -13)
    howStepThree:SetText(L["How_Custom_Media_3"])
    howStepThree:SetWidth(360)

    ----------------------
    -- UnitFrame Textures
    ----------------------
    local unitFrameTexturesText = CreateSectionHeader(L["UnitFrame_Textures"], "guild-levelring", 17, 17, guiFrameLook, "TOPLEFT", 360, -10)

    local changeUnitFrameHealthbarTexture = CreateCheckbox("changeUnitFrameHealthbarTexture", L["Tooltip_Change_UnitFrame_Healthbar_Texture_Desc"], guiFrameLook)
    changeUnitFrameHealthbarTexture:SetPoint("TOPLEFT", unitFrameTexturesText, "BOTTOMLEFT", -24, pixelsOnFirstBox)
    CreateTooltipTwo(changeUnitFrameHealthbarTexture, L["Tooltip_Change_UnitFrame_Healthbar_Texture_Desc"], L["Tooltip_Healthbar_Texture"] .. rightClickHint)
    changeUnitFrameHealthbarTexture:HookScript("OnClick", function()
        BBF.UpdateCustomTextures()
    end)
    do
        local f = AddPopup(changeUnitFrameHealthbarTexture, "HealthbarTexture")
        AddSingleTexture(f, "unitFrameHealthbarTexture", function() BBF.UpdateCustomTextures() end)
    end

    local changeUnitFrameManabarTexture = CreateCheckbox("changeUnitFrameManabarTexture", L["Tooltip_Change_UnitFrame_Manabar_Texture_Desc"], guiFrameLook)
    changeUnitFrameManabarTexture:SetPoint("TOPLEFT", changeUnitFrameHealthbarTexture, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(changeUnitFrameManabarTexture, L["Tooltip_Change_UnitFrame_Manabar_Texture_Desc"], L["Tooltip_Manabar_Texture"] .. rightClickHint)
    changeUnitFrameManabarTexture:HookScript("OnClick", function()
        BBF.UpdateCustomTextures()
    end)
    do
        local f = AddPopup(changeUnitFrameManabarTexture, "ManabarTexture")
        AddSingleTexture(f, "unitFrameManabarTexture", function() BBF.UpdateCustomTextures() end)
    end

    local changeUnitFrameCastbarTexture = CreateCheckbox("changeUnitFrameCastbarTexture", L["Change_Castbar_Texture"], guiFrameLook)
    changeUnitFrameCastbarTexture:SetPoint("TOPLEFT", changeUnitFrameManabarTexture, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(changeUnitFrameCastbarTexture, L["Change_Castbar_Texture"], L["Tooltip_Change_Castbar_Texture_Desc"] .. rightClickHint)
    changeUnitFrameCastbarTexture:HookScript("OnClick", function()
        BBF.UpdateCustomTextures()
    end)
    do
        local f = AddPopup(changeUnitFrameCastbarTexture, "CastbarTexture")
        AddSingleTexture(f, "unitFrameCastbarTexture", function() BBF.UpdateCustomTextures() end)
    end

    ----------------------
    -- RaidFrame Textures
    ----------------------
    local raidFrameTexturesText = CreateSectionHeader(L["RaidFrame_Textures"], "RaidFrame-Icon-LFR", 20, 20, changeUnitFrameCastbarTexture, "BOTTOMLEFT", 24, -16)

    local changeRaidFrameHealthbarTexture = CreateCheckbox("changeRaidFrameHealthbarTexture", L["Tooltip_Change_RaidFrame_Healthbar_Texture_Desc"], guiFrameLook)
    changeRaidFrameHealthbarTexture:SetPoint("TOPLEFT", raidFrameTexturesText, "BOTTOMLEFT", -24, pixelsOnFirstBox)
    CreateTooltipTwo(changeRaidFrameHealthbarTexture, L["Tooltip_Change_RaidFrame_Healthbar_Texture_Desc"], L["Tooltip_RaidFrame_Healthbar"] .. rightClickHint)
    changeRaidFrameHealthbarTexture:HookScript("OnClick", function()
        BBF.UpdateCustomTextures()
    end)
    do
        local f = AddPopup(changeRaidFrameHealthbarTexture, "RaidHealthbarTexture")
        AddSingleTexture(f, "raidFrameHealthbarTexture", function() BBF.UpdateCustomTextures() end)
    end

    local changeRaidFrameManabarTexture = CreateCheckbox("changeRaidFrameManabarTexture", L["Tooltip_Change_RaidFrame_Manabar_Texture_Desc"], guiFrameLook)
    changeRaidFrameManabarTexture:SetPoint("TOPLEFT", changeRaidFrameHealthbarTexture, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(changeRaidFrameManabarTexture, L["Tooltip_Change_RaidFrame_Manabar_Texture_Desc"], L["Tooltip_RaidFrame_Manabar"] .. rightClickHint)
    changeRaidFrameManabarTexture:HookScript("OnClick", function()
        BBF.UpdateCustomTextures()
    end)
    do
        local f = AddPopup(changeRaidFrameManabarTexture, "RaidManabarTexture")
        AddSingleTexture(f, "raidFrameManabarTexture", function() BBF.UpdateCustomTextures() end)
    end

    local changeAllTexturesText = CreateSectionHeader(L["Change_All_Textures"], "auctionhouse-icon-buyallarrow", 18, 18, changeRaidFrameManabarTexture, "BOTTOMLEFT", 24, -16)

    local function UpdateAllTextures()
        BBF.UpdateCustomTextures()
        BBF.XpBarTexture()
    end

    local function ChangeAllTextures(textureName)
        local db = BetterBlizzFramesDB
        for settingKey, dropdown in pairs(textureDropdowns) do
            db[settingKey] = textureName
            dropdown:SetDefaultText(textureName)
        end
        UpdateAllTextures()
    end

    local changeAllTextures = CreateTextureDropdown("changeAllTextures", guiFrameLook, L["Select_Texture"], nil, function(textureName)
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
    bgImg:SetColorTexture(0,0,0,0.4)
    bgImg:SetPoint("CENTER", guiFrameAuras, "CENTER", -8, 4)
    bgImg:SetSize(680, 610)
    -- bgImg:SetAlpha(0.4)
    -- bgImg:SetVertexColor(0,0,0)

    local scrollFrame = CreateFrame("ScrollFrame", nil, guiFrameAuras, "UIPanelScrollFrameTemplate")
    scrollFrame:SetSize(700, 612)
    scrollFrame:SetPoint("CENTER", guiFrameAuras, "CENTER", -20, 3)

    local contentFrame = CreateFrame("Frame", nil, scrollFrame)
    contentFrame:SetSize(680, 520)
    contentFrame.name = guiFrameAuras.name
    scrollFrame:SetScrollChild(contentFrame)

    local auraWhitelistFrame = CreateFrame("Frame", nil, contentFrame)
    auraWhitelistFrame:SetSize(322, 390)
    auraWhitelistFrame:SetPoint("TOPLEFT", 346, -15)

    local auraBlacklistFrame = CreateFrame("Frame", nil, contentFrame)
    auraBlacklistFrame:SetSize(322, 390)
    auraBlacklistFrame:SetPoint("TOPLEFT", 6, -15)

    if not BetterBlizzFramesDB.playerAuraFiltering then
        auraWhitelistFrame:SetAlpha(0.3)
        auraBlacklistFrame:SetAlpha(0.3)
    end

    local whitelist = CreateList(auraBlacklistFrame, "auraBlacklist", BetterBlizzFramesDB.auraBlacklist, BBF.RefreshAllAuraFrames, nil, nil, 265)

    local blacklistText = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    blacklistText:SetPoint("BOTTOM", auraBlacklistFrame, "TOP", -20, -5)
    blacklistText:SetText(L["Blacklist"])

    local blacklist = CreateList(auraWhitelistFrame, "auraWhitelist", BetterBlizzFramesDB.auraWhitelist, BBF.RefreshAllAuraFrames, true, true, 379, true)

    local whitelistText = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    whitelistText:SetPoint("BOTTOM", auraWhitelistFrame, "TOP", -60, -5)
    whitelistText:SetText(L["Whitelist"])

    local onlyMeTexture = contentFrame:CreateTexture(nil, "OVERLAY")
    onlyMeTexture:SetTexture(BBF.OwnAuraIcon)
    onlyMeTexture:SetPoint("RIGHT", whitelist, "TOPRIGHT", 296, 9)
    onlyMeTexture:SetSize(18,20)
    CreateTooltip(onlyMeTexture, L["Only_My_Aura_Checkboxes"])

    local enlargeAuraTexture = contentFrame:CreateTexture(nil, "OVERLAY")
    enlargeAuraTexture:SetTexture(BBF.EnlargedIcon)
    enlargeAuraTexture:SetPoint("LEFT", onlyMeTexture, "RIGHT", 4, 0)
    enlargeAuraTexture:SetSize(18,18)
    CreateTooltip(enlargeAuraTexture, L["Tooltip_Enlarged_Aura_Checkboxes"])

    local compactAuraTexture = contentFrame:CreateTexture(nil, "OVERLAY")
    compactAuraTexture:SetTexture(BBF.CompactIcon)
    compactAuraTexture:SetPoint("LEFT", enlargeAuraTexture, "RIGHT", 3, 0)
    compactAuraTexture:SetSize(18,18)
    CreateTooltip(compactAuraTexture, L["Tooltip_Compact_Aura_Checkboxes"])

    local importantAuraTexture = contentFrame:CreateTexture(nil, "OVERLAY")
    importantAuraTexture:SetTexture(BBF.ImportantIcon)
    importantAuraTexture:SetPoint("LEFT", compactAuraTexture, "RIGHT", 2, 0)
    importantAuraTexture:SetSize(17,18)
    importantAuraTexture:SetDesaturated(true)
    importantAuraTexture:SetVertexColor(0,1,0)
    CreateTooltip(importantAuraTexture, L["Important_Aura_Checkboxes"])

    local pandemicAuraTexture = contentFrame:CreateTexture(nil, "OVERLAY")
    pandemicAuraTexture:SetTexture(BBF.PandemicIcon)
    pandemicAuraTexture:SetPoint("LEFT", importantAuraTexture, "RIGHT", -1, 1)
    pandemicAuraTexture:SetSize(26,26)
    pandemicAuraTexture:SetDesaturated(true)
    pandemicAuraTexture:SetVertexColor(1,0,0)
    CreateTooltip(pandemicAuraTexture, L["Pandemic_Aura_Checkboxes"])






    local playerAuraFiltering = CreateCheckbox("playerAuraFiltering", L["Enable_Aura_Settings"], contentFrame)
    playerAuraFiltering.name = guiFrameAuras.name
    CreateTooltipTwo(playerAuraFiltering, L["Enable_Aura_Settings"], L["Tooltip_Enable_Aura_Settings_Desc"])
    playerAuraFiltering:SetPoint("TOPLEFT", contentFrame, "BOTTOMLEFT", 50, 190)
    playerAuraFiltering:HookScript("OnClick", function (self)
        if self:GetChecked() then
            BBF.HookPlayerAndTargetAuras()
            if BetterBlizzFramesDB.targetToTXPos == 0 then
                BBF.ShowPopup("BBF_TOT_MESSAGE")
                BetterBlizzFramesDB.targetToTXPos = 42
                BBF.targetToTXPos:SetValue(42)
                BetterBlizzFramesDB.targetToTYPos = -10
                BBF.targetToTYPos:SetValue(-10)

                BetterBlizzFramesDB.focusToTXPos = 42
                BBF.focusToTXPos:SetValue(42)
                BetterBlizzFramesDB.focusToTYPos = -10
                BBF.focusToTYPos:SetValue(-10)
                BBF.MoveToTFrames()
                BBF.UpdateFilteredBuffsIcon()
            end
            auraWhitelistFrame:SetAlpha(1)
            auraBlacklistFrame:SetAlpha(1)
        else
            if BetterBlizzFramesDB.targetToTXPos == 42 then
                BBF.Print(L["Chat_Aura_Settings_Off"])
                BetterBlizzFramesDB.targetToTXPos = 0
                BBF.targetToTXPos:SetValue(0)
                BetterBlizzFramesDB.targetToTYPos = 0
                BBF.targetToTYPos:SetValue(0)

                BetterBlizzFramesDB.focusToTXPos = 0
                BBF.focusToTXPos:SetValue(0)
                BetterBlizzFramesDB.focusToTYPos = 0
                BBF.focusToTYPos:SetValue(0)
                BBF.MoveToTFrames()
            end
            auraWhitelistFrame:SetAlpha(0.3)
            auraBlacklistFrame:SetAlpha(0.3)
        end
    end)

    local enableMasque = CreateCheckbox("enableMasque", L["Add_Masque_Support"], contentFrame)
    enableMasque:SetPoint("LEFT", playerAuraFiltering.Text, "RIGHT", 5, 0)
    CreateTooltipTwo(enableMasque, L["Add_Masque_Support"], L["Tooltip_Add_Masque_Support_Desc"])
    enableMasque:HookScript("OnClick", function()
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    local printAuraSpellIds = CreateCheckbox("printAuraSpellIds", L["Print_Spell_ID"], playerAuraFiltering)
    printAuraSpellIds:SetPoint("LEFT", enableMasque.Text, "RIGHT", 5, 0)
    CreateTooltip(printAuraSpellIds, L["Tooltip_Print_Spell_ID"])

    local importPVPWhitelist = CreateFrame("Button", nil, playerAuraFiltering, "UIPanelButtonTemplate")
    importPVPWhitelist:SetSize(138, 22)
    importPVPWhitelist:SetPoint("LEFT", printAuraSpellIds.text, "RIGHT", 3, 1)
    importPVPWhitelist:SetText(L["Import_PvP_Whitelist"])
    importPVPWhitelist:SetScript("OnClick", function()
        BBF.ShowPopup("BBF_CONFIRM_PVP_WHITELIST")
    end)
    local coloredText = L["Whitelist_Colors"]

    CreateTooltipTwo(importPVPWhitelist, L["Import_PvP_Whitelist"], string.format(L["Tooltip_Import_PvP_Whitelist_Desc"], coloredText))
    importPVPWhitelist.Middle:SetDesaturated(true)
    importPVPWhitelist.Left:SetDesaturated(true)
    importPVPWhitelist.Right:SetDesaturated(true)

    -- local tipText = playerAuraFiltering:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    -- tipText:SetPoint("LEFT", printAuraSpellIds.Text, "RIGHT", 5, 0)
    -- tipText:SetText("Tip")

    --------------------------
    -- Target Frame
    --------------------------
    -- Target Buffs
    local targetBuffEnable = CreateCheckbox("targetBuffEnable", L["Show_Buffs"], playerAuraFiltering)
    targetBuffEnable:SetPoint("TOPLEFT", contentFrame, "BOTTOMLEFT", 64, 140)
    targetBuffEnable:HookScript("OnClick", function ()
        CheckAndToggleCheckboxes(targetBuffEnable)
    end)

    local bigEnemyBorderText = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    bigEnemyBorderText:SetPoint("LEFT", targetBuffEnable, "CENTER", 35, 25)
    bigEnemyBorderText:SetText(L["Target_Frame"])
    local targetFrameIcon = contentFrame:CreateTexture(nil, "ARTWORK")
    targetFrameIcon:SetAtlas("groupfinder-icon-friend")
    targetFrameIcon:SetSize(28, 28)
    targetFrameIcon:SetPoint("RIGHT", bigEnemyBorderText, "LEFT", -3, 0)
    targetFrameIcon:SetDesaturated(1)
    targetFrameIcon:SetVertexColor(1, 0, 0)

    local targetAuraBorder = CreateBorderedFrame(targetBuffEnable, 185, 400, 65, -186, contentFrame)

    local targetBuffFilterWatchList = CreateCheckbox("targetBuffFilterWatchList", L["Whitelist"], targetBuffEnable)
    CreateTooltipTwo(targetBuffFilterWatchList, L["Whitelist"], L["Tooltip_Whitelist"], L["Tooltip_Whitelist_Desc"])
    targetBuffFilterWatchList:SetPoint("TOPLEFT", targetBuffEnable, "BOTTOMLEFT", 15, pixelsBetweenBoxes)

    local targetBuffFilterBlacklist = CreateCheckbox("targetBuffFilterBlacklist", L["Blacklist"], targetBuffEnable)
    targetBuffFilterBlacklist:SetPoint("TOPLEFT", targetBuffFilterWatchList, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(targetBuffFilterBlacklist, L["Tooltip_Blacklist"])

    local targetBuffFilterLessMinite = CreateCheckbox("targetBuffFilterLessMinite", L["Under_One_Min"], targetBuffEnable)
    targetBuffFilterLessMinite:SetPoint("TOPLEFT", targetBuffFilterBlacklist, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(targetBuffFilterLessMinite, L["Tooltip_Under_One_Min_Buff"])

    local targetBuffFilterOnlyMe = CreateCheckbox("targetBuffFilterOnlyMe", L["Only_Mine"], targetBuffEnable)
    targetBuffFilterOnlyMe:SetPoint("TOPLEFT", targetBuffFilterLessMinite, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(targetBuffFilterOnlyMe, L["Tooltip_Only_Mine_Buff"])

    local targetBuffFilterPurgeable = CreateCheckbox("targetBuffFilterPurgeable", L["Purgeable"], targetBuffEnable)
    targetBuffFilterPurgeable:SetPoint("TOPLEFT", targetBuffFilterOnlyMe, "BOTTOMLEFT", 0, pixelsBetweenBoxes)

    local targetBuffFilterMount = CreateCheckbox("targetBuffFilterMount", L["Mount"], targetBuffEnable)
    targetBuffFilterMount:SetPoint("TOPLEFT", targetBuffFilterPurgeable, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(targetBuffFilterMount, L["Mount"], L["Tooltip_Mount"])


--[[targetBuffPurgeGlow
    local otherNpBuffBlueBorder = CreateCheckbox("otherNpBuffBlueBorder", L["Blue_Border_Buffs"], targetBuffEnable)
    otherNpBuffBlueBorder:SetPoint("TOPLEFT", targetBuffFilterOnlyMe, "BOTTOMLEFT", 0, pixelsBetweenBoxes)

    local otherNpBuffEmphasisedBorder = CreateCheckbox("otherNpBuffEmphasisedBorder", L["Red_Glow_Whitelisted"], targetBuffEnable)
    otherNpBuffEmphasisedBorder:SetPoint("TOPLEFT", otherNpBuffBlueBorder, "BOTTOMLEFT", 0, pixelsBetweenBoxes)

]]


    -- Target Debuffs
    local targetdeBuffEnable = CreateCheckbox("targetdeBuffEnable", L["Show_Debuffs"], playerAuraFiltering)
    targetdeBuffEnable:SetPoint("TOPLEFT", targetBuffFilterMount, "BOTTOMLEFT", -15, 0)
    targetdeBuffEnable:HookScript("OnClick", function ()
        CheckAndToggleCheckboxes(targetdeBuffEnable)
    end)

    local targetdeBuffFilterBlizzard = CreateCheckbox("targetdeBuffFilterBlizzard", L["Blizzard_Default_Filter"], targetdeBuffEnable)
    targetdeBuffFilterBlizzard:SetPoint("TOPLEFT", targetdeBuffEnable, "BOTTOMLEFT", 15, pixelsBetweenBoxes)
    notWorking(targetdeBuffFilterBlizzard, true)

    local targetdeBuffFilterWatchList = CreateCheckbox("targetdeBuffFilterWatchList", L["Whitelist"], targetdeBuffEnable)
    CreateTooltipTwo(targetdeBuffFilterWatchList, L["Whitelist"], L["Tooltip_Whitelist"], L["Tooltip_Whitelist_Desc"])
    targetdeBuffFilterWatchList:SetPoint("TOPLEFT", targetdeBuffFilterBlizzard, "BOTTOMLEFT", 0, pixelsBetweenBoxes)

    local targetdeBuffFilterBlacklist = CreateCheckbox("targetdeBuffFilterBlacklist", L["Blacklist"], targetdeBuffEnable)
    targetdeBuffFilterBlacklist:SetPoint("TOPLEFT", targetdeBuffFilterWatchList, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(targetdeBuffFilterBlacklist, L["Tooltip_Blacklist"])

    local targetdeBuffFilterLessMinite = CreateCheckbox("targetdeBuffFilterLessMinite", L["Under_One_Min"], targetdeBuffEnable)
    targetdeBuffFilterLessMinite:SetPoint("TOPLEFT", targetdeBuffFilterBlacklist, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(targetdeBuffFilterLessMinite, L["Tooltip_Under_One_Min_Debuff"])

    local targetdeBuffFilterOnlyMe = CreateCheckbox("targetdeBuffFilterOnlyMe", L["Only_Mine"], targetdeBuffEnable)
    targetdeBuffFilterOnlyMe:SetPoint("TOPLEFT", targetdeBuffFilterLessMinite, "BOTTOMLEFT", 0, pixelsBetweenBoxes)

    local targetAuraGlows = CreateCheckbox("targetAuraGlows", L["Extra_Aura_Settings"], playerAuraFiltering)
    targetAuraGlows:SetPoint("TOPLEFT", targetdeBuffFilterOnlyMe, "BOTTOMLEFT", -15, 0)
    targetAuraGlows:HookScript("OnClick", function ()
        CheckAndToggleCheckboxes(targetAuraGlows)
    end)

    local targetEnlargeAura = CreateCheckbox("targetEnlargeAura", L["Enlarge_Aura"], targetAuraGlows)
    targetEnlargeAura:SetPoint("TOPLEFT", targetAuraGlows, "BOTTOMLEFT", 15, pixelsBetweenBoxes)
    CreateTooltip(targetEnlargeAura, L["Tooltip_Enlarge_Aura"])

    local targetEnlargeAuraEnemy = CreateCheckbox("targetEnlargeAuraEnemy", "", targetAuraGlows, nil, BBF.UpdateUserAuraSettings)
    targetEnlargeAuraEnemy:SetPoint("LEFT", targetEnlargeAura.Text, "RIGHT", 0, 0)
    CreateTooltip(targetEnlargeAuraEnemy, L["Tooltip_Enable_On_Enemy"])
    targetEnlargeAuraEnemy:SetSize(22,22)

    targetEnlargeAuraEnemy.texture = targetEnlargeAuraEnemy:CreateTexture(nil, "ARTWORK", nil, 1)
    targetEnlargeAuraEnemy.texture:SetTexture(BBF.squareGreenGlow)
    targetEnlargeAuraEnemy.texture:SetSize(46, 46)
    targetEnlargeAuraEnemy.texture:SetDesaturated(true)
    targetEnlargeAuraEnemy.texture:SetVertexColor(1,0,0)
    targetEnlargeAuraEnemy.texture:SetPoint("CENTER", targetEnlargeAuraEnemy, "CENTER", -0.5, 0)

    local targetEnlargeAuraFriendly = CreateCheckbox("targetEnlargeAuraFriendly", "", targetAuraGlows, nil, BBF.UpdateUserAuraSettings)
    targetEnlargeAuraFriendly:SetPoint("LEFT", targetEnlargeAuraEnemy, "RIGHT", 0, 0)
    CreateTooltip(targetEnlargeAuraFriendly, L["Tooltip_Enable_On_Friendly"])
    targetEnlargeAuraFriendly:SetSize(22,22)

    targetEnlargeAuraFriendly.texture = targetEnlargeAuraFriendly:CreateTexture(nil, "ARTWORK", nil, 1)
    targetEnlargeAuraFriendly.texture:SetTexture(BBF.squareGreenGlow)
    targetEnlargeAuraFriendly.texture:SetSize(46, 46)
    --targetEnlargeAuraFriendly.texture:SetDesaturated(true)
    targetEnlargeAuraFriendly.texture:SetPoint("CENTER", targetEnlargeAuraFriendly, "CENTER", -0.5, 0)


    local targetCompactAura = CreateCheckbox("targetCompactAura", L["Compact_Aura"], targetAuraGlows)
    targetCompactAura:SetPoint("TOPLEFT", targetEnlargeAura, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(targetCompactAura, L["Tooltip_Compact_Aura"])

    local targetdeBuffPandemicGlow = CreateCheckbox("targetdeBuffPandemicGlow", L["Pandemic_Glow"], targetAuraGlows)
    targetdeBuffPandemicGlow:SetPoint("TOPLEFT", targetCompactAura, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(targetdeBuffPandemicGlow, L["Tooltip_Pandemic_Glow"])

    local targetBuffPurgeGlow = CreateCheckbox("targetBuffPurgeGlow", L["Purge_Glow"], targetAuraGlows)
    targetBuffPurgeGlow:SetPoint("TOPLEFT", targetdeBuffPandemicGlow, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(targetBuffPurgeGlow, L["Tooltip_Purge_Glow"])

    local targetImportantAuraGlow = CreateCheckbox("targetImportantAuraGlow", L["Important_Glow"], targetAuraGlows)
    targetImportantAuraGlow:SetPoint("TOPLEFT", targetBuffPurgeGlow, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(targetImportantAuraGlow, L["Tooltip_Important_Glow"])



    --------------------------
    -- Focus Frame
    --------------------------
    -- Focus Buffs
    local focusBuffEnable = CreateCheckbox("focusBuffEnable", L["Show_Buffs"], playerAuraFiltering)
    focusBuffEnable:SetPoint("TOPLEFT", contentFrame, "BOTTOMLEFT", 285, 140)
    focusBuffEnable:HookScript("OnClick", function ()
        CheckAndToggleCheckboxes(focusBuffEnable)
    end)

    local friendlyFramesText = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    friendlyFramesText:SetPoint("LEFT", focusBuffEnable, "CENTER", 35, 25)
    friendlyFramesText:SetText(L["Focus_Frame"])
    local focusFrameIcon = contentFrame:CreateTexture(nil, "ARTWORK")
    focusFrameIcon:SetAtlas("groupfinder-icon-friend")
    focusFrameIcon:SetSize(28, 28)
    focusFrameIcon:SetPoint("RIGHT", friendlyFramesText, "LEFT", -3, 0)
    focusFrameIcon:SetDesaturated(1)
    focusFrameIcon:SetVertexColor(0, 1, 0)

    CreateBorderedFrame(focusBuffEnable, 185, 400, 65, -186, contentFrame)

    local focusBuffFilterWatchList = CreateCheckbox("focusBuffFilterWatchList", L["Whitelist"], focusBuffEnable)
    CreateTooltipTwo(focusBuffFilterWatchList, L["Whitelist"], L["Tooltip_Whitelist"], L["Tooltip_Whitelist_Desc"])
    focusBuffFilterWatchList:SetPoint("TOPLEFT", focusBuffEnable, "BOTTOMLEFT", 15, pixelsBetweenBoxes)

    local focusBuffFilterBlacklist = CreateCheckbox("focusBuffFilterBlacklist", L["Blacklist"], focusBuffEnable)
    focusBuffFilterBlacklist:SetPoint("TOPLEFT", focusBuffFilterWatchList, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(focusBuffFilterBlacklist, L["Tooltip_Blacklist"])

    local focusBuffFilterLessMinite = CreateCheckbox("focusBuffFilterLessMinite", L["Under_One_Min"], focusBuffEnable)
    focusBuffFilterLessMinite:SetPoint("TOPLEFT", focusBuffFilterBlacklist, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(focusBuffFilterLessMinite, L["Tooltip_Under_One_Min_Buff"])

    local focusBuffFilterOnlyMe = CreateCheckbox("focusBuffFilterOnlyMe", L["Only_Mine"], focusBuffEnable)
    focusBuffFilterOnlyMe:SetPoint("TOPLEFT", focusBuffFilterLessMinite, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(focusBuffFilterOnlyMe, L["Tooltip_Only_Mine_Focus_Buff"])

    local focusBuffFilterPurgeable = CreateCheckbox("focusBuffFilterPurgeable", L["Purgeable"], focusBuffEnable)
    focusBuffFilterPurgeable:SetPoint("TOPLEFT", focusBuffFilterOnlyMe, "BOTTOMLEFT", 0, pixelsBetweenBoxes)

    local focusBuffFilterMount = CreateCheckbox("focusBuffFilterMount", L["Mount"], focusBuffEnable)
    focusBuffFilterMount:SetPoint("TOPLEFT", focusBuffFilterPurgeable, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(focusBuffFilterMount, L["Mount"], L["Tooltip_Mount"])

    -- Focus Debuffs
    local focusdeBuffEnable = CreateCheckbox("focusdeBuffEnable", L["Show_Debuffs"], playerAuraFiltering)
    focusdeBuffEnable:SetPoint("TOPLEFT", focusBuffFilterMount, "BOTTOMLEFT", -15, 0)
    focusdeBuffEnable:HookScript("OnClick", function ()
        CheckAndToggleCheckboxes(focusdeBuffEnable)
    end)

    local focusdeBuffFilterBlizzard = CreateCheckbox("focusdeBuffFilterBlizzard", L["Blizzard_Default_Filter"], focusdeBuffEnable)
    focusdeBuffFilterBlizzard:SetPoint("TOPLEFT", focusdeBuffEnable, "BOTTOMLEFT", 15, pixelsBetweenBoxes)
    notWorking(focusdeBuffFilterBlizzard, true)

    local focusdeBuffFilterWatchList = CreateCheckbox("focusdeBuffFilterWatchList", L["Whitelist"], focusdeBuffEnable)
    focusdeBuffFilterWatchList:SetPoint("TOPLEFT", focusdeBuffFilterBlizzard, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(focusdeBuffFilterWatchList, L["Whitelist"], L["Tooltip_Whitelist"], L["Tooltip_Whitelist_Desc"])

    local focusdeBuffFilterBlacklist = CreateCheckbox("focusdeBuffFilterBlacklist", L["Blacklist"], focusdeBuffEnable)
    focusdeBuffFilterBlacklist:SetPoint("TOPLEFT", focusdeBuffFilterWatchList, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(focusdeBuffFilterBlacklist, L["Tooltip_Blacklist"])

    local focusdeBuffFilterLessMinite = CreateCheckbox("focusdeBuffFilterLessMinite", L["Under_One_Min"], focusdeBuffEnable)
    focusdeBuffFilterLessMinite:SetPoint("TOPLEFT", focusdeBuffFilterBlacklist, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(focusdeBuffFilterLessMinite, L["Tooltip_Under_One_Min_Debuff"])

    local focusdeBuffFilterOnlyMe = CreateCheckbox("focusdeBuffFilterOnlyMe", L["Only_Mine"], focusdeBuffEnable)
    focusdeBuffFilterOnlyMe:SetPoint("TOPLEFT", focusdeBuffFilterLessMinite, "BOTTOMLEFT", 0, pixelsBetweenBoxes)

    local focusAuraGlows = CreateCheckbox("focusAuraGlows", L["Extra_Aura_Settings"], playerAuraFiltering)
    focusAuraGlows:SetPoint("TOPLEFT", focusdeBuffFilterOnlyMe, "BOTTOMLEFT", -15, 0)
    focusAuraGlows:HookScript("OnClick", function ()
        CheckAndToggleCheckboxes(focusAuraGlows)
    end)

    local focusEnlargeAura = CreateCheckbox("focusEnlargeAura", L["Enlarge_Aura"], focusAuraGlows)
    focusEnlargeAura:SetPoint("TOPLEFT", focusAuraGlows, "BOTTOMLEFT", 15, pixelsBetweenBoxes)
    CreateTooltip(focusEnlargeAura, L["Tooltip_Enlarge_Aura"])

    local focusEnlargeAuraEnemy = CreateCheckbox("focusEnlargeAuraEnemy", "", focusAuraGlows, nil, BBF.UpdateUserAuraSettings)
    focusEnlargeAuraEnemy:SetPoint("LEFT", focusEnlargeAura.Text, "RIGHT", 0, 0)
    CreateTooltip(focusEnlargeAuraEnemy, L["Tooltip_Enable_On_Enemy"])
    focusEnlargeAuraEnemy:SetSize(22,22)

    focusEnlargeAuraEnemy.texture = focusEnlargeAuraEnemy:CreateTexture(nil, "ARTWORK", nil, 1)
    focusEnlargeAuraEnemy.texture:SetTexture(BBF.squareGreenGlow)
    focusEnlargeAuraEnemy.texture:SetSize(46, 46)
    focusEnlargeAuraEnemy.texture:SetDesaturated(true)
    focusEnlargeAuraEnemy.texture:SetVertexColor(1,0,0)
    focusEnlargeAuraEnemy.texture:SetPoint("CENTER", focusEnlargeAuraEnemy, "CENTER", -0.5, 0)

    local focusEnlargeAuraFriendly = CreateCheckbox("focusEnlargeAuraFriendly", "", focusAuraGlows, nil, BBF.UpdateUserAuraSettings)
    focusEnlargeAuraFriendly:SetPoint("LEFT", focusEnlargeAuraEnemy, "RIGHT", 0, 0)
    CreateTooltip(focusEnlargeAuraFriendly, L["Tooltip_Enable_On_Friendly"])
    focusEnlargeAuraFriendly:SetSize(22,22)

    focusEnlargeAuraFriendly.texture = focusEnlargeAuraFriendly:CreateTexture(nil, "ARTWORK", nil, 1)
    focusEnlargeAuraFriendly.texture:SetTexture(BBF.squareGreenGlow)
    focusEnlargeAuraFriendly.texture:SetSize(46, 46)
    --focusEnlargeAuraFriendly.texture:SetDesaturated(true)
    focusEnlargeAuraFriendly.texture:SetPoint("CENTER", focusEnlargeAuraFriendly, "CENTER", -0.5, 0)

    local focusCompactAura = CreateCheckbox("focusCompactAura", L["Compact_Aura"], focusAuraGlows)
    focusCompactAura:SetPoint("TOPLEFT", focusEnlargeAura, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(focusCompactAura, L["Tooltip_Compact_Aura"])

    local focusdeBuffPandemicGlow = CreateCheckbox("focusdeBuffPandemicGlow", L["Pandemic_Glow"], focusAuraGlows)
    focusdeBuffPandemicGlow:SetPoint("TOPLEFT", focusCompactAura, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(focusdeBuffPandemicGlow, L["Tooltip_Pandemic_Glow"])

    local focusBuffPurgeGlow = CreateCheckbox("focusBuffPurgeGlow", L["Purge_Glow"], focusAuraGlows)
    focusBuffPurgeGlow:SetPoint("TOPLEFT", focusdeBuffPandemicGlow, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(focusBuffPurgeGlow, L["Tooltip_Purge_Glow"])

    local focusImportantAuraGlow = CreateCheckbox("focusImportantAuraGlow", L["Important_Glow"], focusAuraGlows)
    focusImportantAuraGlow:SetPoint("TOPLEFT", focusBuffPurgeGlow, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(focusImportantAuraGlow, L["Tooltip_Important_Glow"])

    --------------------------
    -- Player Auras
    --------------------------
    -- Player Auras

    local enablePlayerBuffFiltering = CreateCheckbox("enablePlayerBuffFiltering", L["Enable_Buff_Filtering"], playerAuraFiltering)
    enablePlayerBuffFiltering:SetPoint("TOPLEFT", contentFrame, "BOTTOMLEFT", 503, 140)
    enablePlayerBuffFiltering:HookScript("OnClick", function ()
        CheckAndToggleCheckboxes(enablePlayerBuffFiltering)
    end)

    local PlayerAuraFrameBuffEnable = CreateCheckbox("PlayerAuraFrameBuffEnable", L["Show_Buffs"], enablePlayerBuffFiltering)
    PlayerAuraFrameBuffEnable:SetPoint("TOPLEFT", enablePlayerBuffFiltering, "BOTTOMLEFT", 15, pixelsBetweenBoxes)
    PlayerAuraFrameBuffEnable:HookScript("OnClick", function ()
        CheckAndToggleCheckboxes(PlayerAuraFrameBuffEnable)
    end)

    local personalBarText = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    personalBarText:SetPoint("LEFT", enablePlayerBuffFiltering, "CENTER", 35, 25)
    personalBarText:SetText(L["Label_Player_Auras"])
    local personalBarIcon = contentFrame:CreateTexture(nil, "ARTWORK")
    personalBarIcon:SetAtlas("groupfinder-icon-friend")
    personalBarIcon:SetSize(28, 28)
    personalBarIcon:SetPoint("RIGHT", personalBarText, "LEFT", -3, 0)

    local PlayerAuraBorder = CreateBorderedFrame(enablePlayerBuffFiltering, 185, 400, 65, -186, contentFrame)

    local PlayerAuraFrameBuffFilterWatchList = CreateCheckbox("PlayerAuraFrameBuffFilterWatchList", L["Whitelist"], PlayerAuraFrameBuffEnable)
    CreateTooltipTwo(PlayerAuraFrameBuffFilterWatchList, L["Whitelist"], L["Tooltip_Whitelist"], L["Tooltip_Whitelist_Desc"])
    PlayerAuraFrameBuffFilterWatchList:SetPoint("TOPLEFT", PlayerAuraFrameBuffEnable, "BOTTOMLEFT", 15, pixelsBetweenBoxes)

    local playerBuffFilterBlacklist = CreateCheckbox("playerBuffFilterBlacklist", L["Blacklist"], PlayerAuraFrameBuffEnable)
    playerBuffFilterBlacklist:SetPoint("TOPLEFT", PlayerAuraFrameBuffFilterWatchList, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(playerBuffFilterBlacklist, L["Tooltip_Blacklist"])

    local PlayerAuraFrameBuffFilterLessMinite = CreateCheckbox("PlayerAuraFrameBuffFilterLessMinite", L["Under_One_Min"], PlayerAuraFrameBuffEnable)
    PlayerAuraFrameBuffFilterLessMinite:SetPoint("TOPLEFT", playerBuffFilterBlacklist, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(PlayerAuraFrameBuffFilterLessMinite, L["Tooltip_Under_One_Min_Buff"])

    local showHiddenAurasIcon = CreateCheckbox("showHiddenAurasIcon", L["Filtered_Buffs_Icon"], PlayerAuraFrameBuffEnable)
    showHiddenAurasIcon:SetPoint("TOPLEFT", PlayerAuraFrameBuffFilterLessMinite, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(showHiddenAurasIcon, L["Tooltip_Show_Filtered_Buffs_Icon_Desc"])

    -- Create a button next to the checkbox
    local changeIconButton = CreateFrame("Button", "ChangeIconButton", showHiddenAurasIcon, "UIPanelButtonTemplate")
    changeIconButton:SetPoint("RIGHT", showHiddenAurasIcon, "LEFT", 0, 0)
    changeIconButton:SetSize(37, 20)  -- Adjust size as needed
    changeIconButton:SetText(L["Icon"])
    local iconChangeWindow

    changeIconButton:SetScript("OnClick", function()
        if not iconChangeWindow then
            iconChangeWindow = CreateIconChangeWindow()
        end
        iconChangeWindow:Show()
    end)

    showHiddenAurasIcon:HookScript("OnClick", function(self)
        if self:GetChecked() then
            changeIconButton:SetAlpha(1)
            changeIconButton:Enable()
        else
            changeIconButton:SetAlpha(0)
            changeIconButton:Disable()
            BetterBlizzFramesDB.toggleIconPosition = nil
            BBF.UpdateHiddenAuraButtonPos()
        end
    end)

    if not BetterBlizzFramesDB.showHiddenAurasIcon then
        changeIconButton:SetAlpha(0)
        changeIconButton:Disable()
    end

    local playerBuffFilterMount = CreateCheckbox("playerBuffFilterMount", L["Mount"], PlayerAuraFrameBuffEnable)
    playerBuffFilterMount:SetPoint("TOPLEFT", showHiddenAurasIcon, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(playerBuffFilterMount, L["Mount"], L["Tooltip_Mount"])

    -- Personal Bar Debuffs
    local enablePlayerDebuffFiltering = CreateCheckbox("enablePlayerDebuffFiltering", L["Tooltip_Enable_Player_Debuff_Filtering"], playerAuraFiltering)
    enablePlayerDebuffFiltering:SetPoint("TOPLEFT", playerBuffFilterMount, "BOTTOMLEFT", -30, 0)
    enablePlayerDebuffFiltering:HookScript("OnClick", function ()
        CheckAndToggleCheckboxes(enablePlayerDebuffFiltering)
    end)
    CreateTooltip(enablePlayerDebuffFiltering, L["Tooltip_Enable_Debuff_Filtering_Desc"])
    --notWorking(enablePlayerDebuffFiltering, true)

    local PlayerAuraFramedeBuffEnable = CreateCheckbox("PlayerAuraFramedeBuffEnable", L["Show_Debuffs"], enablePlayerDebuffFiltering)
    PlayerAuraFramedeBuffEnable:SetPoint("TOPLEFT", enablePlayerDebuffFiltering, "BOTTOMLEFT", 15, pixelsBetweenBoxes)
    PlayerAuraFramedeBuffEnable:HookScript("OnClick", function ()
        CheckAndToggleCheckboxes(PlayerAuraFramedeBuffEnable)
    end)

    local PlayerAuraFramedeBuffFilterWatchList = CreateCheckbox("PlayerAuraFramedeBuffFilterWatchList", L["Whitelist"], PlayerAuraFramedeBuffEnable)
    CreateTooltipTwo(PlayerAuraFramedeBuffFilterWatchList, L["Whitelist"], L["Tooltip_Whitelist"], L["Tooltip_Whitelist_Desc"])
    PlayerAuraFramedeBuffFilterWatchList:SetPoint("TOPLEFT", PlayerAuraFramedeBuffEnable, "BOTTOMLEFT", 15, pixelsBetweenBoxes)

    local playerdeBuffFilterBlacklist = CreateCheckbox("playerdeBuffFilterBlacklist", L["Blacklist"], PlayerAuraFramedeBuffEnable)
    playerdeBuffFilterBlacklist:SetPoint("TOPLEFT", PlayerAuraFramedeBuffFilterWatchList, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(playerdeBuffFilterBlacklist, L["Tooltip_Blacklist"])

    local PlayerAuraFramedeBuffFilterLessMinite = CreateCheckbox("PlayerAuraFramedeBuffFilterLessMinite", L["Under_One_Min"], PlayerAuraFramedeBuffEnable)
    PlayerAuraFramedeBuffFilterLessMinite:SetPoint("TOPLEFT", playerdeBuffFilterBlacklist, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(PlayerAuraFramedeBuffFilterLessMinite, L["Tooltip_Under_One_Min_Debuff"])

--[=[
    local debuffDotChecker = CreateCheckbox("debuffDotChecker", L["DoT_Indicator"], PlayerAuraFramedeBuffEnable)
    debuffDotChecker:SetPoint("TOPLEFT", PlayerAuraFramedeBuffFilterLessMinite, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(debuffDotChecker, L["Tooltip_Debuff_Dot_Checker"])

]=]



    local playerAuraGlows = CreateCheckbox("playerAuraGlows", L["Extra_Aura_Settings"], playerAuraFiltering)
    playerAuraGlows:SetPoint("TOPLEFT", PlayerAuraFramedeBuffFilterLessMinite, "BOTTOMLEFT", -30, -20)
    playerAuraGlows:HookScript("OnClick", function ()
        CheckAndToggleCheckboxes(playerAuraGlows)
    end)
    --playerAuraGlows:Disable()
    --playerAuraGlows:SetAlpha(0.5)

--[=[
    local playerAuraPandemicGlow = CreateCheckbox("playerAuraPandemicGlow", L["Pandemic_Glow"], playerAuraGlows)
    playerAuraPandemicGlow:SetPoint("TOPLEFT", playerAuraGlows, "BOTTOMLEFT", 15, pixelsBetweenBoxes)
    CreateTooltip(playerAuraPandemicGlow, L["Tooltip_Pandemic_Glow"])

]=]


    local playerAuraImportantGlow = CreateCheckbox("playerAuraImportantGlow", L["Important_Glow"], playerAuraGlows)
    playerAuraImportantGlow:SetPoint("TOPLEFT", playerAuraGlows, "BOTTOMLEFT", 15, pixelsBetweenBoxes)
    CreateTooltip(playerAuraImportantGlow, L["Tooltip_Important_Glow"])

    local addCooldownFramePlayerBuffs = CreateCheckbox("addCooldownFramePlayerBuffs", L["Buff_Cooldown"], playerAuraGlows)
    addCooldownFramePlayerBuffs:SetPoint("TOPLEFT", playerAuraImportantGlow, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(addCooldownFramePlayerBuffs, L["Buff_Cooldown"], L["Tooltip_Buff_Cooldown_Desc"])

    local addCooldownFramePlayerDebuffs = CreateCheckbox("addCooldownFramePlayerDebuffs", L["Debuff_Cooldown"], playerAuraGlows)
    addCooldownFramePlayerDebuffs:SetPoint("TOPLEFT", addCooldownFramePlayerBuffs, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(addCooldownFramePlayerDebuffs, L["Debuff_Cooldown"], L["Tooltip_Debuff_Cooldown"])

    local hideDefaultPlayerAuraDuration = CreateCheckbox("hideDefaultPlayerAuraDuration", L["Hide_Duration_Text"], playerAuraGlows)
    hideDefaultPlayerAuraDuration:SetPoint("TOPLEFT", addCooldownFramePlayerDebuffs, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hideDefaultPlayerAuraDuration, L["Hide_Duration_Text"], L["Tooltip_Hide_Duration_Text"])

    local hideDefaultPlayerAuraCdText = CreateCheckbox("hideDefaultPlayerAuraCdText", L["Hide_CD_Duration_Text"], playerAuraGlows)
    hideDefaultPlayerAuraCdText:SetPoint("TOPLEFT", hideDefaultPlayerAuraDuration, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hideDefaultPlayerAuraCdText, L["Hide_CD_Duration_Text"], L["Tooltip_Hide_CD_Duration_Text_Desc"], L["Tooltip_Hide_CD_Duration_Text_Extra"])


    local personalAuraSettings = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    personalAuraSettings:SetPoint("TOP", PlayerAuraBorder, "BOTTOM", 0, -5)
    personalAuraSettings:SetText(L["Player_Aura_Settings"])
    personalAuraSettings:SetFont(fontLarge, 15)
    personalAuraSettings:SetTextColor(1, 1, 1)

    if not BBF.isTBC and not BBF.isMoP and not BBF.isEra then
        local repositionBuffFrame = CreateCheckbox("repositionBuffFrame", L["Move_Auras"], contentFrame)
        repositionBuffFrame:SetPoint("LEFT", personalAuraSettings, "RIGHT", 2, 0)
        repositionBuffFrame:HookScript("OnClick", function(self)
            BBF.RepositionBuffFrame()
        end)
        CreateTooltipTwo(repositionBuffFrame, L["Move_Player_Auras"], L["Tooltip_Move_Player_Auras_Desc"])
        repositionBuffFrame:HookScript("OnClick", function(self)
            if not self:GetChecked() then
                BBF.ShowPopup("BBF_CONFIRM_RELOAD")
            end
        end)
    end


    local targetAndFocusAuraSettings = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    targetAndFocusAuraSettings:SetPoint("TOP", targetAuraBorder, "BOTTOMRIGHT", 20, -5)
    targetAndFocusAuraSettings:SetText(L["Target_And_Focus_Aura_Settings"])
    targetAndFocusAuraSettings:SetFont(fontLarge, 15)
    targetAndFocusAuraSettings:SetTextColor(1, 1, 1)

    --------------------------
    -- Frame settings
    --------------------------






    local targetAndFocusAuraScale = CreateSlider(playerAuraFiltering, L["All_Aura_Size"], 0.7, 2, 0.01, "targetAndFocusAuraScale")
    targetAndFocusAuraScale:SetPoint("TOP", targetAndFocusAuraSettings, "BOTTOM", 0, -20)
    CreateTooltip(targetAndFocusAuraScale, L["Tooltip_All_Aura_Size"])

    local targetAndFocusSmallAuraScale = CreateSlider(playerAuraFiltering, L["Small_Aura_Size"], 0.7, 2, 0.01, "targetAndFocusSmallAuraScale")
    targetAndFocusSmallAuraScale:SetPoint("TOP", targetAndFocusAuraScale, "BOTTOM", 0, -20)
    CreateTooltip(targetAndFocusSmallAuraScale, L["Tooltip_Small_Aura_Size"])

    local sameSizeAuras = CreateCheckbox("sameSizeAuras", L["Same_Size"], playerAuraFiltering)
    sameSizeAuras:SetPoint("LEFT", targetAndFocusSmallAuraScale, "RIGHT", 3, 0)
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

    local customPurgeSize = CreateCheckbox("customPurgeSize", L["On"], playerAuraGlows)

    local purgeableAuraSize = CreateSlider(customPurgeSize, L["Purgeable_Aura_Scale"], 0.7, 2, 0.01, "purgeableAuraSize")
    purgeableAuraSize:SetPoint("TOP", targetAndFocusSmallAuraScale, "BOTTOM", 0, -20)
    CreateTooltip(purgeableAuraSize, L["Tooltip_Adjust_Purgeable_Auras_Size"])

    customPurgeSize:SetPoint("LEFT", purgeableAuraSize, "RIGHT", 5, 0)
    CreateTooltip(customPurgeSize, L["Tooltip_Custom_Purgeable_Aura_Size_Desc"])
    customPurgeSize:HookScript("OnClick", function(self)
        if self:GetChecked() then
            EnableElement(purgeableAuraSize)
        else
            DisableElement(purgeableAuraSize)
        end
    end)

    local enlargedAuraSize = CreateSlider(playerAuraFiltering, L["Enlarged_Aura_Scale"], 1, 2, 0.01, "enlargedAuraSize")
    enlargedAuraSize:SetPoint("TOP", purgeableAuraSize, "BOTTOM", 0, -20)
    CreateTooltip(enlargedAuraSize, L["Tooltip_Enlarged_Aura_Scale"])

    local compactedAuraSize = CreateSlider(playerAuraFiltering, L["Compacted_Aura_Scale"], 0.3, 1.5, 0.01, "compactedAuraSize")
    compactedAuraSize:SetPoint("TOP", enlargedAuraSize, "BOTTOM", 0, -20)
    CreateTooltip(compactedAuraSize, L["Tooltip_Compacted_Aura_Scale"])

    local targetAndFocusAurasPerRow = CreateSlider(playerAuraFiltering, L["Max_Auras_Per_Row"], 1, 12, 1, "targetAndFocusAurasPerRow")
    targetAndFocusAurasPerRow:SetPoint("TOPLEFT", compactedAuraSize, "BOTTOMLEFT", 0, -17)

    local targetAndFocusAuraOffsetX = CreateSlider(playerAuraFiltering, L["X_Offset"], -50, 50, 1, "targetAndFocusAuraOffsetX", "X")
    targetAndFocusAuraOffsetX:SetPoint("TOPLEFT", targetAndFocusAurasPerRow, "BOTTOMLEFT", 0, -17)

    local targetAndFocusAuraOffsetY = CreateSlider(playerAuraFiltering, L["Y_Offset"], -50, 50, 1, "targetAndFocusAuraOffsetY", "Y")
    targetAndFocusAuraOffsetY:SetPoint("TOPLEFT", targetAndFocusAuraOffsetX, "BOTTOMLEFT", 0, -17)

    local targetAndFocusHorizontalGap = CreateSlider(playerAuraFiltering, L["Horizontal_Gap"], 0, 18, 0.5, "targetAndFocusHorizontalGap", "X")
    targetAndFocusHorizontalGap:SetPoint("TOPLEFT", targetAndFocusAuraOffsetY, "BOTTOMLEFT", 0, -17)

    local targetAndFocusVerticalGap = CreateSlider(playerAuraFiltering, L["Vertical_Gap"], 0, 18, 0.5, "targetAndFocusVerticalGap", "Y")
    targetAndFocusVerticalGap:SetPoint("TOPLEFT", targetAndFocusHorizontalGap, "BOTTOMLEFT", 0, -17)

    local auraTypeGap = CreateSlider(playerAuraFiltering, L["Aura_Type_Gap"], 0, 30, 1, "auraTypeGap", "Y")
    auraTypeGap:SetPoint("TOPLEFT", targetAndFocusVerticalGap, "BOTTOMLEFT", 0, -17)
    CreateTooltip(auraTypeGap, L["Tooltip_Aura_Type_Gap"])

    local auraStackSize = CreateSlider(playerAuraFiltering, L["Aura_Stack_Size"], 0.4, 2, 0.01, "auraStackSize")
    auraStackSize:SetPoint("TOPLEFT", auraTypeGap, "BOTTOMLEFT", 0, -17)
    CreateTooltipTwo(auraStackSize, L["Aura_Stack_Size"], L["Tooltip_Aura_Stack_Size"])

--[=[
    local maxTargetBuffs = CreateSlider(playerAuraFiltering, L["Max_Buffs"], 1, 32, 1, "maxTargetBuffs")
    maxTargetBuffs:SetPoint("TOPLEFT", targetAndFocusVerticalGap, "BOTTOMLEFT", 0, -17)
    maxTargetBuffs:Disable()
    maxTargetBuffs:SetAlpha(0.5)

    local maxTargetDebuffs = CreateSlider(playerAuraFiltering, L["Max_Debuffs"], 1, 32, 1, "maxTargetDebuffs")
    maxTargetDebuffs:SetPoint("TOPLEFT", maxTargetBuffs, "BOTTOMLEFT", 0, -17)
    maxTargetDebuffs:Disable()
    maxTargetDebuffs:SetAlpha(0.5)

]=]



    local playerAuraBuffScale = CreateSlider(contentFrame, L["Player_Aura_Size"], 0.5, 2, 0.01, "playerAuraBuffScale")
    playerAuraBuffScale:SetPoint("TOP", PlayerAuraBorder, "BOTTOM", 0, -35)

    if not BBF.isTBC and not BBF.isMoP and not BBF.isEra then
        contentFrame.playerAuraXOffset = CreateSlider(contentFrame, L["Player_Aura_X_Offset"], -200, 100, 1, "playerAuraXOffset", "X")
        contentFrame.playerAuraXOffset:SetPoint("TOP", playerAuraBuffScale, "BOTTOM", 0, -15)

        contentFrame.playerAuraYOffset = CreateSlider(contentFrame, L["Player_Aura_Y_Offset"], -200, 12, 1, "playerAuraYOffset", "Y")
        contentFrame.playerAuraYOffset:SetPoint("TOP", contentFrame.playerAuraXOffset, "BOTTOM", 0, -15)
    end

    local playerAuraSpacingX = CreateSlider(playerAuraFiltering, L["Horizontal_Padding"], -2, 10, 1, "playerAuraSpacingX", "X")
    playerAuraSpacingX:SetPoint("TOP", (BBF.isTBC or BBF.isMoP or BBF.isEra) and playerAuraBuffScale or contentFrame.playerAuraYOffset, "BOTTOM", 0, -15)
    CreateTooltip(playerAuraSpacingX, L["Tooltip_Horizontal_Aura_Padding"], "ANCHOR_LEFT")

    local playerAuraSpacingY = CreateSlider(playerAuraFiltering, L["Vertical_Padding"], -10, 10, 1, "playerAuraSpacingY", "Y")
    playerAuraSpacingY:SetPoint("TOP", playerAuraSpacingX, "BOTTOM", 0, -15)

    local moreAuraSettings = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    moreAuraSettings:SetPoint("TOP", PlayerAuraBorder, "BOTTOM", -100, -215)
    moreAuraSettings:SetText(L["More_Aura_Settings"])
    moreAuraSettings:SetFont(fontLarge, 15)
    moreAuraSettings:SetTextColor(1, 1, 1)

    local displayDispelGlowAlways = CreateCheckbox("displayDispelGlowAlways", L["Always_Show_Purge_Texture"], playerAuraFiltering)
    displayDispelGlowAlways:SetPoint("TOPLEFT", moreAuraSettings, "BOTTOMLEFT", -10, -3)
    CreateTooltip(displayDispelGlowAlways, L["Tooltip_Always_Show_Purge_Texture"])

    local onlyPandemicAuraMine = CreateCheckbox("onlyPandemicAuraMine", L["Only_Pandemic_Mine"], playerAuraFiltering)
    onlyPandemicAuraMine:SetPoint("TOPLEFT", displayDispelGlowAlways, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(onlyPandemicAuraMine, L["Tooltip_Ignore_Self"], "ANCHOR_LEFT")

    local changePurgeTextureColor = CreateCheckbox("changePurgeTextureColor", L["Change_Purge_Texture_Color"], playerAuraFiltering)
    changePurgeTextureColor:SetPoint("TOPLEFT", onlyPandemicAuraMine, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(changePurgeTextureColor, L["Change_Purge_Texture_Color"])

    local increaseAuraStrata = CreateCheckbox("increaseAuraStrata", L["Increase_Aura_Frame_Strata"], playerAuraFiltering)
    increaseAuraStrata:SetPoint("TOPLEFT", changePurgeTextureColor, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(increaseAuraStrata, L["Increase_Aura_Frame_Strata"], L["Tooltip_Increase_Aura_Frame_Strata"])

    local clickthroughAuras = CreateCheckbox("clickthroughAuras", L["Clickthrough_Auras"], playerAuraFiltering)
    clickthroughAuras:SetPoint("TOPLEFT", increaseAuraStrata, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(clickthroughAuras, L["Clickthrough_Auras"], L["Tooltip_Clickthrough_Auras_Desc"])

    local removeDebuffColorBorder = CreateCheckbox("removeDebuffColorBorder", L["Remove_Debuff_Color_Border"], playerAuraFiltering)
    removeDebuffColorBorder:SetPoint("TOPLEFT", clickthroughAuras, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(removeDebuffColorBorder, L["Remove_Debuff_Color_Border"], L["Tooltip_Remove_Debuff_Color_Border"])
    removeDebuffColorBorder:HookScript("OnClick", function(self)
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

    local dispelGlowButton = CreateFrame("Button", nil, playerAuraFiltering, "UIPanelButtonTemplate")
    dispelGlowButton:SetText(L["Color"])
    dispelGlowButton:SetPoint("LEFT", changePurgeTextureColor.text, "RIGHT", -1, 0)
    dispelGlowButton:SetSize(43, 18)
    dispelGlowButton:SetScript("OnClick", function()
        OpenColorPicker(BetterBlizzFramesDB.purgeTextureColorRGB)
    end)
    CreateTooltip(dispelGlowButton, L["Tooltip_Dispel_Glow_Color"])

    local sortingSettings = contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    sortingSettings:SetPoint("TOPLEFT", removeDebuffColorBorder, "BOTTOMLEFT", 10, -4)
    sortingSettings:SetText(L["Label_Sorting"])

    local customImportantAuraSorting = CreateCheckbox("customImportantAuraSorting", L["Sort_Important_Auras"], playerAuraFiltering)
    customImportantAuraSorting:SetPoint("TOPLEFT", removeDebuffColorBorder, "BOTTOMLEFT", 0, -20)
    CreateTooltip(customImportantAuraSorting, L["Tooltip_Sort_Important_Auras"])

    local customLargeSmallAuraSorting = CreateCheckbox("customLargeSmallAuraSorting", L["Sort_Enlarged_Compact"], playerAuraFiltering)
    customLargeSmallAuraSorting:SetPoint("TOPLEFT", customImportantAuraSorting, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(customLargeSmallAuraSorting, L["Tooltip_Sort_Enlarged_Compact"])

    local allowLargeAuraFirst = CreateCheckbox("allowLargeAuraFirst", L["Sort_Enlarged_Before_Important"], playerAuraFiltering)
    allowLargeAuraFirst:SetPoint("TOPLEFT", customLargeSmallAuraSorting, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(allowLargeAuraFirst, L["Tooltip_Sort_Enlarged_Before_Important"])

    local purgeableBuffSorting = CreateCheckbox("purgeableBuffSorting", L["Sort_Purgeable_Auras"], playerAuraFiltering)
    purgeableBuffSorting:SetPoint("TOPLEFT", allowLargeAuraFirst, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(purgeableBuffSorting, L["Sort_Purgeable_Auras"], L["Tooltip_Sort_Purgeable_Auras"])

    local purgeableBuffSortingFirst = CreateCheckbox("purgeableBuffSortingFirst", L["Sort_Purgeable_Before_Enlarged"], purgeableBuffSorting)
    purgeableBuffSortingFirst:SetPoint("TOPLEFT", purgeableBuffSorting, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(purgeableBuffSortingFirst, L["Sort_Purgeable_Before_Enlarged"], L["Tooltip_Sort_Purgeable_Before_Enlarged"])
    purgeableBuffSorting:HookScript("OnClick", function(self)
        CheckAndToggleCheckboxes(purgeableBuffSorting)
    end)

    -- local customPandemicAuraSorting = CreateCheckbox("customPandemicAuraSorting", L["Sort_Pandemic_Auras"], playerAuraFiltering)
    -- customPandemicAuraSorting:SetPoint("TOPLEFT", allowLargeAuraFirst, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    -- CreateTooltip(customPandemicAuraSorting, "Sort Pandemic Auras before all other auras during their pandemic window.")




    playerAuraFiltering:HookScript("OnClick", function (self)
        if self:GetChecked() then
            --asd
        else
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end

        CheckAndToggleCheckboxes(playerAuraFiltering)
    end)

    local betaHighlightIcon = playerAuraFiltering:CreateTexture(nil, "BACKGROUND")
    betaHighlightIcon:SetAtlas("CharacterCreate-NewLabel")
    betaHighlightIcon:SetSize(42, 34)
    betaHighlightIcon:SetPoint("RIGHT", playerAuraFiltering, "LEFT", 8, 0)



    local reloadUiButton = CreateFrame("Button", nil, guiFrameAuras, "UIPanelButtonTemplate")
    reloadUiButton:SetText(L["Reload_UI"])
    reloadUiButton:SetWidth(85)
    reloadUiButton:SetPoint("TOP", guiFrameAuras, "BOTTOMRIGHT", -140, -9)
    reloadUiButton:SetScript("OnClick", function()
        BetterBlizzFramesDB.reopenOptions = true
        ReloadUI()
    end)
end

local function guiMisc()
    local guiMisc = CreateFrame("Frame")
    guiMisc.name = L["Module_Name_Misc"]
    guiMisc.parent = BetterBlizzFrames.name
    --InterfaceOptions_AddCategory(guiMisc)
    local guiMiscSubcategory = Settings.RegisterCanvasLayoutSubcategory(BBF.category, guiMisc, guiMisc.name)
    CreateTitle(guiMisc)

    local bgImg = guiMisc:CreateTexture(nil, "BACKGROUND")
    bgImg:SetColorTexture(0,0,0,0.4)
    bgImg:SetPoint("CENTER", guiMisc, "CENTER", -8, 4)
    bgImg:SetSize(680, 610)

    local scrollFrame = CreateFrame("ScrollFrame", nil, guiMisc, "UIPanelScrollFrameTemplate")
    scrollFrame:SetSize(700, 612)
    scrollFrame:SetPoint("CENTER", guiMisc, "CENTER", -20, 3)

    local contentFrame = CreateFrame("Frame", nil, scrollFrame)
    contentFrame.name = guiMisc.name
    contentFrame:SetSize(680, 825)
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
    local moreFeaturesText = CreateSectionHeader(L["More_Features"], "Class", 20, 20, contentFrame, "TOPLEFT", 57, -7)

    local stealthIndicatorPlayer = CreateCheckbox("stealthIndicatorPlayer", L["Tooltip_Stealth_Indicator"], contentFrame, nil, BBF.StealthIndicator)
    stealthIndicatorPlayer:SetPoint("TOPLEFT", moreFeaturesText, "BOTTOMLEFT", -24, pixelsOnFirstBox)
    stealthIndicatorPlayer:HookScript("OnClick", function(self)
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)
    CreateTooltip(stealthIndicatorPlayer, L["Tooltip_Stealth_Indicator_Desc"])

    local snowfallKeypress = CreateCheckbox("snowfallKeypress", L["Snowfall_Keypress"], contentFrame, nil, BBF.SnowfallKeypress)
    snowfallKeypress:SetPoint("TOPLEFT", stealthIndicatorPlayer, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(snowfallKeypress, L["Snowfall_Keypress"], L["Tooltip_Snowfall_Keypress_Desc"])

    if BBF.isTBC or BBF.isMoP or BBF.isEra then
        contentFrame.removeAddonListCategories = CreateCheckbox("removeAddonListCategories", L["Improved_AddonList"], contentFrame, nil, BBF.RemoveAddonCategories)
        contentFrame.removeAddonListCategories:SetPoint("TOPLEFT", snowfallKeypress, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
        CreateTooltipTwo(contentFrame.removeAddonListCategories, L["Improved_AddonList"], L["Tooltip_Improved_AddonList_Desc"])
    end

    local smoothBars = CreateCheckbox("smoothBars", L["Smooth_Bars"], contentFrame)
    smoothBars:SetPoint("TOPLEFT", contentFrame.removeAddonListCategories or snowfallKeypress, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(smoothBars, L["Smooth_Bars"], L["Tooltip_Smooth_Bars_Desc"], L["Tooltip_Smooth_Bars_SubText"])

    local smoothBarsOptions = CreateMultiSelectDropdown(L["Smooth_Bars_Options"], contentFrame, {
        { key = "smoothHealthbars", label = L["Smooth_Healthbars"], tooltip = L["Tooltip_Smooth_Healthbars_Desc"] },
        { key = "smoothManabars", label = L["Smooth_Manabars"], tooltip = L["Tooltip_Smooth_Manabars_Desc"] },
    }, 150, function(key, value)
        if value then
            BBF.SmoothBars()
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
        else
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local changeHealPredictionColor = CreateCheckbox("changeHealPredictionColor", L["Heal_Prediction_Color"], contentFrame)
    changeHealPredictionColor:SetPoint("TOPLEFT", smoothBars, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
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
        rootDescription:CreateDivider()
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

    local questXpBar = CreateCheckbox("questXpBar", L["Quest_XP_Bar"], contentFrame, nil, BBF.QuestXpBar)
    questXpBar:SetPoint("TOPLEFT", hideHealPrediction, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(questXpBar, L["Quest_XP_Bar"], L["Tooltip_Quest_XP_Bar_Desc"] .. "\n\n|cff32f795" .. L["Right_Click_More_Settings"] .. "|r")
    do
        local f = CreateSettingsPopup("BBFQuestXpBarWindow", L["Quest_XP_Bar"], 260, 126)
        local resetText = L["Select_Texture"]
        local texture = CreateTextureDropdown("questXpBarTexture", f, L["Select_Texture"], "questXpBarTexture", function() BBF.QuestXpBar() end,
            { anchorFrame = f, x = 0, y = 0, label = L["Texture"] })
        texture:ClearAllPoints()
        texture:SetPoint("RIGHT", f, "TOPRIGHT", -20, -46)
        local label = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        label:SetFont(fontMedium, 13)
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

    local colorTooltips = CreateCheckbox("colorTooltips", L["Color_Tooltips"], contentFrame, nil, BBF.ColorTooltips)
    colorTooltips:SetPoint("TOPLEFT", questXpBar, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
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
    local actionBarsText = CreateSectionHeader(L["ActionBars"], "UI-PaidCharacterCustomization-Button-ActivateCharacter", 22, 22, guiFontSizeDropdown, "BOTTOMLEFT", -31, -16)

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
    if not BBF.CanFormatCooldownText() then
        notWorking(actionBarCDTextColor)
    end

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

    local hideActionBarEquippedOverlay = CreateCheckbox("hideActionBarEquippedOverlay", L["Hide_ActionBar_Equipped_Overlay"], contentFrame, nil, BBF.HideFrames)
    hideActionBarEquippedOverlay:SetPoint("TOPLEFT", hideActionBarMacroName, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hideActionBarEquippedOverlay, L["Hide_ActionBar_Equipped_Overlay"], L["Tooltip_Hide_ActionBar_Equipped_Overlay_Desc"])

    local hidePetActionBar = CreateCheckbox("hidePetActionBar", L["Hide_PetActionBar"], contentFrame, nil, BBF.HideFrames)
    hidePetActionBar:SetPoint("TOPLEFT", hideActionBarEquippedOverlay, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hidePetActionBar, L["Hide_PetActionBar"], L["Tooltip_Hide_PetActionBar"])
    hidePetActionBar:HookScript("OnClick", function(self)
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local hideStanceBar = CreateCheckbox("hideStanceBar", L["Hide_StanceBar"], contentFrame, nil, BBF.HideFrames)
    hideStanceBar:SetPoint("TOPLEFT", hidePetActionBar, "BOTTOMLEFT", 0, pixelsBetweenBoxes)

    local shortenKeybinds = CreateCheckbox("shortenKeybinds", L["Shorten_Keybinds"], contentFrame, nil, BBF.ShortenKeybinds)
    shortenKeybinds:SetPoint("TOPLEFT", hideStanceBar, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(shortenKeybinds, L["Shorten_Keybinds"], L["Tooltip_Shorten_Keybinds_Desc"])

    ----------------------
    -- Combo Points / Resource:
    ----------------------
    local comboPointsText = CreateSectionHeader(L["Combo_Points_Resource"], "ClassOverlay-ComboPoint", 20, 20, shortenKeybinds, "BOTTOMLEFT", 24, -16)

    local enableLegacyComboPoints = CreateCheckbox("enableLegacyComboPoints", L["Legacy_Combo_Points"], contentFrame)
    enableLegacyComboPoints:SetPoint("TOPLEFT", comboPointsText, "BOTTOMLEFT", -24, pixelsOnFirstBox)
    CreateTooltipTwo(enableLegacyComboPoints, L["Legacy_Combo_Points"], L["Tooltip_Legacy_Combo_Points_Desc"])
    enableLegacyComboPoints:HookScript("OnClick", function(self)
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
    end)

    local legacyBlueComboPoints = CreateCheckbox("legacyBlueComboPoints", L["Blue_Combos"], enableLegacyComboPoints)
    legacyBlueComboPoints:SetPoint("LEFT", enableLegacyComboPoints.text, "RIGHT", 0, 0)
    legacyBlueComboPoints:HookScript("OnClick", function()
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)
    CreateTooltipTwo(legacyBlueComboPoints, L["Blue_Legacy_Combo_Points"], L["Tooltip_Blue_Legacy_Combo_Points_Desc"])

    function BBF.OpenLegacyComboSliderWindow(launch)
        if not BBF.ComboSliderWindow then
            local f = CreateFrame("Frame", "BBFComboSliderWindow", UIParent, "BasicFrameTemplateWithInset")
            f:SetSize(210, 165)
            f:SetPoint("RIGHT", enableLegacyComboPoints, "LEFT", -10, 0)
            f:SetMovable(true)
            f:EnableMouse(true)
            f:RegisterForDrag("LeftButton")
            f:SetScript("OnDragStart", f.StartMoving)
            f:SetScript("OnDragStop", f.StopMovingOrSizing)
            f:SetFrameStrata("DIALOG")
            BBF.TrackPopup(f)
            f:SetFrameLevel(550)
            f:SetClampedToScreen(true)
            f:SetToplevel(true)

            f.title = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
            f.title:SetPoint("TOP", f, "TOP", 0, -6)
            f.title:SetText(L["Legacy_Combo_Position"])

            BBF.ComboSliderWindow = f

            local sizeSlider = CreateSlider(f, L["Size"], 0.6, 1.3, 0.01, "legacyComboScale", nil, 140)
            sizeSlider:SetPoint("TOP", f, "TOP", 0, -45)
            CreateTooltipTwo(sizeSlider, L["Tooltip_Legacy_Combo_Points_Size"])

            local xOffsetSlider = CreateSlider(f, L["X_Offset"], -60, 10, 0.5, "legacyComboXPos", true, 140)
            xOffsetSlider:SetPoint("TOP", sizeSlider, "TOP", 0, -30)
            CreateTooltipTwo(xOffsetSlider, L["Tooltip_Legacy_Combo_Points_X_Offset"])

            local yOffsetSlider = CreateSlider(f, L["Y_Offset"], -60, 10, 0.5, "legacyComboYPos", true, 140)
            yOffsetSlider:SetPoint("TOP", xOffsetSlider, "TOP", 0, -30)
            CreateTooltipTwo(yOffsetSlider, L["Tooltip_Legacy_Combo_Points_Y_Offset"])

            local defaultButton = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
            defaultButton:SetSize(80, 22)
            defaultButton:SetText(L["Default"])
            defaultButton:SetPoint("BOTTOM", f, "BOTTOM", 0, 10)

            defaultButton:SetScript("OnClick", function()
                BetterBlizzFramesDB.legacyComboXPos = -44
                BetterBlizzFramesDB.legacyComboYPos = -9
                BetterBlizzFramesDB.legacyComboScale = 1
                BBF.UpdateLegacyComboPosition()
                sizeSlider:SetValue(1)
                xOffsetSlider:SetValue(-44)
                yOffsetSlider:SetValue(-9)
            end)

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

    local alwaysShowLegacyComboPoints = CreateCheckbox("alwaysShowLegacyComboPoints", L["Show_Always"], enableLegacyComboPoints)
    alwaysShowLegacyComboPoints:SetPoint("LEFT", legacyBlueComboPoints.text, "RIGHT", 0, 0)
    alwaysShowLegacyComboPoints:HookScript("OnClick", function()
        BBF.AlwaysShowLegacyComboPoints()
    end)
    CreateTooltipTwo(alwaysShowLegacyComboPoints, L["Show_Always"], L["Tooltip_Show_Always_Legacy_Desc"])

    local enableLegacyComboPointsMulticlass = CreateCheckbox("enableLegacyComboPointsMulticlass", L["Tooltip_Legacy_Combo_Points_More_Classes_Desc"], enableLegacyComboPoints)
    enableLegacyComboPointsMulticlass:SetPoint("TOPLEFT", enableLegacyComboPoints, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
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

    local instantComboPoints = CreateCheckbox("instantComboPoints", L["Instant_Combo_Points"], contentFrame, nil, BBF.InstantComboPoints)
    instantComboPoints:SetPoint("TOPLEFT", enableLegacyComboPointsMulticlass, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(instantComboPoints, L["Instant_Combo_Points"], L["Tooltip_Instant_Combo_Points_Desc"])
    instantComboPoints:HookScript("OnClick", function(self)
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
            if BetterBlizzPlatesDB then
                BetterBlizzPlatesDB.instantComboPoints = false
            end
        end
    end)

    local moveResource = CreateCheckbox("moveResource" .. playerClass, L["Move_Resource"], contentFrame)
    moveResource:SetPoint("TOPLEFT", instantComboPoints, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(moveResource, L["Move_Resource"], string.format(L["Tooltip_Move_Resource_Desc"], playerClass), L["Tooltip_Move_Resource_SubText"])
    moveResource:HookScript("OnClick", function(self)
        if self:GetChecked() then
            BBF.EnableResourceMovement()
        end
    end)

    local key = "classResource" .. playerClass .. "Scale"
    local classResourceScale = CreateSlider(contentFrame, L["Class_Resource_Scale"], 0.4, 2, 0.01, key)
    classResourceScale:SetPoint("TOPLEFT", moveResource, "BOTTOMLEFT", 5, -15)
    CreateTooltipTwo(classResourceScale, L["Class_Resource_Scale"], L["Tooltip_Class_Resource_Scale_Desc"], L["Tooltip_Class_Resource_Scale_Extra"])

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

    ----------------------
    -- Hide Stuff:
    ----------------------
    local hideStuffText = CreateSectionHeader(L["Hide_Stuff"], "transmog-icon-remove", 20, 20, contentFrame, "TOPLEFT", 377, -7)

    local hideObjectiveTracker = CreateCheckbox("hideObjectiveTracker", L["Hide_Objective_Arena"], contentFrame)
    hideObjectiveTracker:SetPoint("TOPLEFT", hideStuffText, "BOTTOMLEFT", -24, pixelsOnFirstBox)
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

    local hideMinimap = CreateCheckbox("hideMinimap", L["Hide_Minimap"], contentFrame, nil, BBF.MinimapHider)
    hideMinimap:SetPoint("TOPLEFT", hideTooltip, "BOTTOMLEFT", 0, pixelsBetweenBoxes)

    local hideMinimapButtons = CreateCheckbox("hideMinimapButtons", L["Hide_Minimap_Buttons"], contentFrame, nil, BBF.HideFrames)
    hideMinimapButtons:SetPoint("TOPLEFT", hideMinimap, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    hideMinimapButtons:HookScript("OnClick", function(self)
        if not self:GetChecked() then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local hideMinimapAuto = CreateCheckbox("hideMinimapAuto", L["Hide_Minimap_Arena"], contentFrame)
    hideMinimapAuto:SetPoint("TOPLEFT", hideMinimapButtons, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hideMinimapAuto, L["Tooltip_Minimap_Arena"])
    hideMinimapAuto:HookScript("OnClick", function()
        BBF.MinimapHider()
    end)

    local hideMinimapAutoQueueEye = CreateCheckbox("hideMinimapAutoQueueEye", L["Hide_Queue_Eye_Arena"], contentFrame)
    hideMinimapAutoQueueEye:SetPoint("TOPLEFT", hideMinimapAuto, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(hideMinimapAutoQueueEye, L["Tooltip_Queue_Eye_Arena"])
    hideMinimapAutoQueueEye:HookScript("OnClick", function()
        BBF.MinimapHider()
    end)
    notWorking(hideMinimapAutoQueueEye, true)

    local hidePlayerManabar = CreateCheckbox("hidePlayerManabar", L["Hide_PlayerFrame_Mana"], contentFrame)
    hidePlayerManabar:SetPoint("TOPLEFT", hideMinimapAutoQueueEye, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hidePlayerManabar, L["Hide_PlayerFrame_Mana"], L["Tooltip_Hide_Player_Manabar_Desc"])
    hidePlayerManabar:HookScript("OnClick", function(self)
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    local hideTargetManabar = CreateCheckbox("hideTargetManabar", L["Hide_TargetFrame_Mana"], contentFrame)
    hideTargetManabar:SetPoint("TOPLEFT", hidePlayerManabar, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hideTargetManabar, L["Hide_TargetFrame_Mana"], L["Tooltip_Hide_Target_Manabar_Desc"])
    hideTargetManabar:HookScript("OnClick", function(self)
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    local hideFocusManabar = CreateCheckbox("hideFocusManabar", L["Hide_FocusFrame_Mana"], contentFrame)
    hideFocusManabar:SetPoint("TOPLEFT", hideTargetManabar, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(hideFocusManabar, L["Hide_FocusFrame_Mana"], L["Tooltip_Hide_Focus_Manabar_Desc"])
    hideFocusManabar:HookScript("OnClick", function(self)
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    if BBF.isMoP then
        contentFrame.hideMonkComboBg = CreateCheckbox("hideMonkComboBg", L["Tooltip_Hide_Monk_Chi_Bg_Desc"], contentFrame, nil, BBF.HideFrames)
        contentFrame.hideMonkComboBg:SetPoint("TOPLEFT", hideFocusManabar, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
        CreateTooltipTwo(contentFrame.hideMonkComboBg, L["Tooltip_Hide_Monk_Chi_Bg_Desc"], L["Tooltip_Hide_Monk_Chi_Bg_Full_Desc"])

        contentFrame.hideEclipseBarText = CreateCheckbox("hideEclipseBarText", L["Tooltip_Hide_Eclipse_Bar_Text_Desc"], contentFrame, nil, BBF.HideFrames)
        contentFrame.hideEclipseBarText:SetPoint("TOPLEFT", contentFrame.hideMonkComboBg, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
        CreateTooltipTwo(contentFrame.hideEclipseBarText, L["Tooltip_Hide_Eclipse_Bar_Text_Desc"], L["Tooltip_Hide_Eclipse_Bar_Text_Full_Desc"])

        contentFrame.hideTotemFrameTimer = CreateCheckbox("hideTotemFrameTimer", L["Tooltip_Hide_Totem_Timer_Text_Desc"], contentFrame, nil, BBF.HideFrames)
        contentFrame.hideTotemFrameTimer:SetPoint("TOPLEFT", contentFrame.hideEclipseBarText, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
        CreateTooltipTwo(contentFrame.hideTotemFrameTimer, L["Tooltip_Hide_Totem_Timer_Text_Desc"], L["Tooltip_Hide_Totem_Timer_Text_Full_Desc"])

        contentFrame.hideTotemFrameCd = CreateCheckbox("hideTotemFrameCd", L["Hide_TotemFrame_Cooldown"], contentFrame, nil, BBF.HideFrames)
        contentFrame.hideTotemFrameCd:SetPoint("TOPLEFT", contentFrame.hideTotemFrameTimer, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
        CreateTooltipTwo(contentFrame.hideTotemFrameCd, L["Hide_TotemFrame_Cooldown"], L["Tooltip_Hide_TotemFrame_CD_Full_Desc"])
    end

    contentFrame.hideAuraCollapseButton = CreateCheckbox("hideAuraCollapseButton", L["Hide_Aura_Collapse_Button"], contentFrame, nil, BBF.UpdateAuraCollapseButton)
    contentFrame.hideAuraCollapseButton:SetPoint("TOPLEFT", contentFrame.hideTotemFrameCd or hideFocusManabar, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(contentFrame.hideAuraCollapseButton, L["Hide_Aura_Collapse_Button"], L["Tooltip_Hide_Aura_Collapse_Button_Desc"])

    ----------------------
    -- Other Stuff:
    ----------------------
    local otherStuffText = CreateSectionHeader(L["Other_Stuff"], "optionsicon-brown", 22, 22, contentFrame.hideAuraCollapseButton, "BOTTOMLEFT", 24, -16)

    local unclampMinimap = CreateCheckbox("unclampMinimap", L["Unclamp_Minimap"], contentFrame, nil, BBF.UnclampMinimap)
    unclampMinimap:SetPoint("TOPLEFT", otherStuffText, "BOTTOMLEFT", -24, pixelsOnFirstBox)
    CreateTooltipTwo(unclampMinimap, L["Unclamp_Minimap"], L["Tooltip_Unclamp_Minimap_Desc"])

    local lowerToTStrata = CreateCheckbox("lowerToTStrata", L["Lower_ToT_Strata"], contentFrame, nil, BBF.UpdateToTStrata)
    lowerToTStrata:SetPoint("TOPLEFT", unclampMinimap, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(lowerToTStrata, L["Lower_ToT_Strata"], L["Tooltip_Lower_ToT_Strata_Desc"])

    local showTradeSkillCasts = CreateCheckbox("showTradeSkillCasts", L["Show_Tradeskill_Casts"], contentFrame, nil, BBF.TradeSkillCastsCaller)
    showTradeSkillCasts:SetPoint("TOPLEFT", lowerToTStrata, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(showTradeSkillCasts, L["Show_Tradeskill_Casts"], L["Tooltip_Show_Tradeskill_Casts_Desc"])

    local flipPortraits = CreateCheckbox("flipPortraits", L["Flip_Portraits"], contentFrame, nil, BBF.FlipPortraits)
    flipPortraits:SetPoint("TOPLEFT", showTradeSkillCasts, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(flipPortraits, L["Flip_Portraits"], L["Tooltip_Flip_Portraits_Desc"])

    local showLastNameNpc = CreateCheckbox("showLastNameNpc", L["Tooltip_Only_Last_Name_NPCs_Desc"], contentFrame, nil, BBF.AllNameChanges)
    showLastNameNpc:SetPoint("TOPLEFT", flipPortraits, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(showLastNameNpc, L["Tooltip_Only_Last_Name_NPCs_Desc"], L["Tooltip_Only_Last_Name_NPCs_Simple_Desc"])

    local centerCurrentValueOnBars = CreateCheckbox("centerCurrentValueOnBars", L["Current_HP_Only_Center"], contentFrame, nil, BBF.CenterCurrentValueOnBars)
    centerCurrentValueOnBars:SetPoint("TOPLEFT", showLastNameNpc, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(centerCurrentValueOnBars, L["Current_HP_Only_Center"], L["Tooltip_Current_HP_Only_Center_Desc"], L["Tooltip_Current_HP_Only_Center_SubText"])
    centerCurrentValueOnBars:HookScript("OnClick", function()
        BBF.RefreshCenteredBarText()
        if BetterBlizzFramesDB.formatStatusBarText then
            BBF.ShowPopup("BBF_CONFIRM_RELOAD")
        end
    end)

    local noNumberCommas
    if BBF.isEra or BBF.isTBC then
        noNumberCommas = CreateCheckbox("noNumberCommas", L["No_Number_Commas"], contentFrame)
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
    end

    local statusTextExtra = CreateCheckbox("statusTextExtra", L["Extra_Status_Bar_Texts"], contentFrame, nil, BBF.StatusBarTextExtra)
    statusTextExtra:SetPoint("TOPLEFT", noNumberCommas or centerCurrentValueOnBars, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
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

    local disableCastbarMovement = CreateCheckbox("disableCastbarMovement", L["Disable_Castbar_Movement"], contentFrame, nil, BBF.HideFrames)
    disableCastbarMovement:SetPoint("TOPLEFT", statusTextExtra, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(disableCastbarMovement, L["Disable_Castbar_Movement"], L["Tooltip_Disable_Castbar_Movement_Desc"])
    disableCastbarMovement:HookScript("OnClick", function(self)
        BBF.ShowPopup("BBF_CONFIRM_RELOAD")
    end)

    local useMiniFocusFrame = CreateCheckbox("useMiniFocusFrame", L["Mini_FocusFrame"], contentFrame, nil, BBF.MiniFocusFrame)
    useMiniFocusFrame:SetPoint("TOPLEFT", disableCastbarMovement, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltip(useMiniFocusFrame, L["Tooltip_Mini_Focus"])
    notWorking(useMiniFocusFrame, true)

    local addUnitFrameBgTexture = CreateCheckbox("addUnitFrameBgTexture", L["UnitFrame_Background_Color"], contentFrame)
    addUnitFrameBgTexture:SetPoint("TOPLEFT", useMiniFocusFrame, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(addUnitFrameBgTexture, L["UnitFrame_Background_Color"], L["Tooltip_UnitFrame_Bg_Color_Desc"])
    addUnitFrameBgTexture:HookScript("OnClick", function(self)
        BBF.UnitFrameBackgroundTexture()
    end)
    addUnitFrameBgTexture:SetScript("OnMouseDown", function(self, button)
        if button == "RightButton" then
            local function OpenColorPicker(entryColors)
                local colorData = entryColors or {0, 1, 0, 1}
                local r, g, b = colorData[1] or 1, colorData[2] or 1, colorData[3] or 1
                local a = colorData[4] or 1

                local function updateColors(newR, newG, newB, newA)
                    entryColors[1] = newR
                    entryColors[2] = newG
                    entryColors[3] = newB
                    entryColors[4] = newA or 1

                    BBF.UnitFrameBackgroundTexture()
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
            OpenColorPicker(BetterBlizzFramesDB.unitFrameBgTextureColor)
        end
    end)

    local fastLoot = CreateCheckbox("fastLoot", L["Fast_Loot"], contentFrame, nil, BBF.FastLoot)
    fastLoot:SetPoint("TOPLEFT", addUnitFrameBgTexture, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
    CreateTooltipTwo(fastLoot, L["Fast_Loot"], L["Tooltip_Fast_Loot_Desc"])

    if BBF.isEra then
        contentFrame.colorShamansBlue = CreateCheckbox("colorShamansBlue", L["Color_Shamans_Blue"], contentFrame)
        contentFrame.colorShamansBlue:SetPoint("TOPLEFT", fastLoot, "BOTTOMLEFT", 0, pixelsBetweenBoxes)
        CreateTooltipTwo(contentFrame.colorShamansBlue, L["Color_Shamans_Blue"], L["Tooltip_Color_Shamans_Blue_Desc"])
        contentFrame.colorShamansBlue:HookScript("OnClick", function()
            BBF.UpdateFrames()
            BBF.UpdateRaidFrameShamanColors()
            BBF.AllNameChanges()
        end)
    end

    if BBF.isMoP then
        local totemFrameScale = CreateSlider(contentFrame, L["TotemFrame_Size"], 0.7, 1.4, 0.01, "totemFrameScale")
        totemFrameScale:SetPoint("TOPLEFT", fastLoot, "BOTTOMLEFT", 5, -20)
    end
end

local function guiChatFrame()

    local guiChatFrame = CreateFrame("Frame")
    guiChatFrame.name = L["Module_Name_ChatFrame"]
    guiChatFrame.parent = BetterBlizzFrames.name
    InterfaceOptions_AddCategory(guiChatFrame)

    local bgImg = guiChatFrame:CreateTexture(nil, "BACKGROUND")
    bgImg:SetColorTexture(0, 0, 0, 0.4)
    bgImg:SetPoint("CENTER", guiChatFrame, "CENTER", -8, 4)
    bgImg:SetSize(680, 610)

    local playerAuraGlows = CreateCheckbox("playerAuraGlows", L["Extra_Aura_Glow"], guiChatFrame)
    playerAuraGlows:SetPoint("TOPLEFT", debuffDotChecker, "BOTTOMLEFT", -15, -22)
end

local function guiImportAndExport()
    local guiImportAndExport = CreateFrame("Frame")
    guiImportAndExport.name = L["Module_Name_Import_Export"]
    guiImportAndExport.parent = BetterBlizzFrames.name
    --InterfaceOptions_AddCategory(guiImportAndExport)
    local guiImportSubcategory = Settings.RegisterCanvasLayoutSubcategory(BBF.category, guiImportAndExport, guiImportAndExport.name)
    CreateTitle(guiImportAndExport)

    local bgImg = guiImportAndExport:CreateTexture(nil, "BACKGROUND")
    bgImg:SetColorTexture(0,0,0,0.4)
    bgImg:SetPoint("CENTER", guiImportAndExport, "CENTER", -8, 4)
    bgImg:SetSize(680, 610)
    -- bgImg:SetAlpha(0.4)
    -- bgImg:SetVertexColor(0,0,0)

    local fullProfile = CreateImportExportUI(guiImportAndExport, L["Full_Profile"], BetterBlizzFramesDB, 20, -20, "fullProfile")

    local auraWhitelist = CreateImportExportUI(fullProfile, L["Aura_Whitelist"], BetterBlizzFramesDB.auraWhitelist, 0, -100, "auraWhitelist")
    local auraBlacklist = CreateImportExportUI(auraWhitelist, L["Aura_Blacklist"], BetterBlizzFramesDB.auraBlacklist, 210, 0, "auraBlacklist")

    local text = guiImportAndExport:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
    text:SetText("")
    text:SetPoint("TOP", guiImportAndExport, "TOPRIGHT", -220, 0)

    local profilesBtn = CreateFrame("Button", nil, guiImportAndExport, "GameMenuButtonTemplate")
    profilesBtn:SetSize(150, 25)
    profilesBtn:SetText(L["Label_Profiles_Selection"])
    profilesBtn:SetPoint("TOP", text, "BOTTOM", 0, -25)
    profilesBtn:SetScale(1.3)
    profilesBtn:SetNormalFontObject("GameFontNormal")
    profilesBtn:SetHighlightFontObject("GameFontHighlight")
    profilesBtn:SetScript("OnClick", function()
        BBF.CreateIntroMessageWindow()
    end)
    CreateTooltipTwo(profilesBtn, L["Tooltip_Profiles_Title"], L["Tooltip_Profiles_Desc"], nil, "ANCHOR_TOP")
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
    bgImg:SetColorTexture(0,0,0,0.4)
    bgImg:SetPoint("CENTER", guiCustomCode, "CENTER", -8, 4)
    bgImg:SetSize(680, 610)
    -- bgImg:SetAlpha(0.4)
    -- bgImg:SetVertexColor(0,0,0)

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
            local currentText = self:GetText()
            if currentText ~= BetterBlizzFramesDB.customCode then
                unsavedChanges = true
            else
                unsavedChanges = false
            end
        end
    end)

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
    bgImg:SetColorTexture(0,0,0,0.4)
    bgImg:SetPoint("CENTER", guiSupport, "CENTER", -8, 4)
    bgImg:SetSize(680, 610)
    -- bgImg:SetAlpha(0.4)
    -- bgImg:SetVertexColor(0,0,0)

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
    BBF.IntroMessageWindow:SetTitle("Better|cff00c0ffBlizz|rFrames v"..BBF.VersionNumber)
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
        local profileText = string.format("|A:%s:16:16|a %s%s|r", icon, color, string.format(L["Profile_Label"], profileName))
        local confirmationText = string.format(L["Profile_Confirmation_Text_Intro"], profileText, noteText)
        BBF.ShowPopup("BBF_CONFIRM_PROFILE", { text = confirmationText, func = profileFunction })
    end

    local starterButton = CreateClassButton(BBF.IntroMessageWindow, "STARTER", L["Starter"], nil, function()
        ShowProfileConfirmation(L["Starter"], "STARTER", BBF.StarterProfile)
    end)
    starterButton:SetPoint("TOP", description1, "BOTTOM", 0, -20)

    local orText = BBF.IntroMessageWindow:CreateFontString(nil, "OVERLAY", "GameFontNormalMed2")
    orText:SetPoint("CENTER", starterButton, "BOTTOM", 0, -20)
    orText:SetText(L["OR"])
    orText:SetJustifyH("CENTER")

    -- local aeghisButton = CreateClassButton(BBF.IntroMessageWindow, "MAGE", "Aeghis", "aeghis", function()
    --     ShowProfileConfirmation("Aeghis", "MAGE", BBF.AeghisProfile)
    -- end)
    -- aeghisButton:SetPoint("TOP", starterButton, "BOTTOM", 0, -40)

    -- local kalvishButton = CreateClassButton(BBF.IntroMessageWindow, "ROGUE", "Kalvish", "kalvish", function()
    --     ShowProfileConfirmation("Kalvish", "ROGUE", BBF.KalvishProfile)
    -- end)
    -- kalvishButton:SetPoint("TOP", aeghisButton, "BOTTOM", 0, btnGap)

    -- local magnuszButton = CreateClassButton(BBF.IntroMessageWindow, "WARRIOR", "Magnusz", "magnusz", function()
    --     ShowProfileConfirmation("Magnusz", "WARRIOR", BBF.MagnuszProfile)
    -- end)
    -- magnuszButton:SetPoint("TOP", kalvishButton, "BOTTOM", 0, btnGap)

    local aeghisButton = CreateClassButton(BBF.IntroMessageWindow, "MAGE", "Aeghis", "aeghis", function()
        ShowProfileConfirmation("Aeghis", "MAGE", BBF.AeghisProfile)
    end)
    aeghisButton:SetPoint("TOP", starterButton, "BOTTOM", 0, -40)

    local mmarkersButton = CreateClassButton(BBF.IntroMessageWindow, "DRUID", "Mmarkers", "mmarkers", function()
        ShowProfileConfirmation("Mmarkers", "DRUID", BBF.MmarkersProfile)
    end)
    mmarkersButton:SetPoint("TOP", aeghisButton, "BOTTOM", 0, btnGap)

    local nahjButton = CreateClassButton(BBF.IntroMessageWindow, "ROGUE", "Nahj", "nahj", function()
        ShowProfileConfirmation("Nahj", "ROGUE", BBF.NahjProfile)
    end)
    nahjButton:SetPoint("TOP", mmarkersButton, "BOTTOM", 0, btnGap)

    local snupyButton = CreateClassButton(BBF.IntroMessageWindow, "DRUID", "Snupy", "snupy", function()
        ShowProfileConfirmation("Snupy", "DRUID", BBF.SnupyProfile)
    end)
    snupyButton:SetPoint("TOP", nahjButton, "BOTTOM", 0, btnGap)

    local orText2 = BBF.IntroMessageWindow:CreateFontString(nil, "OVERLAY", "GameFontNormalMed2")
    orText2:SetPoint("CENTER", snupyButton, "BOTTOM", 0, -20)
    orText2:SetText(L["OR"])
    orText2:SetJustifyH("CENTER")

    local buttonLast = CreateFrame("Button", nil, BBF.IntroMessageWindow, "GameMenuButtonTemplate")
    buttonLast:SetSize(btnWidth, btnHeight)
    buttonLast:SetText(L["Exit_No_Profile"])
    buttonLast:SetPoint("TOP", snupyButton, "BOTTOM", 0, -40)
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
    CreateTooltipTwo(buttonLast, L["Tooltip_Exit_No_Profile_Title"], L["Tooltip_Exit_No_Profile"], nil, "ANCHOR_TOP")
    local f,s,o = buttonLast.Text:GetFont()
    buttonLast.Text:SetFont(f,s,"OUTLINE")

    BBF.IntroMessageWindow.CloseButton:HookScript("OnClick", function()
        if not BetterBlizzFrames.guiLoaded then
            BBF.LoadGUI()
        else
            Settings.OpenToCategory(BBF.category:GetID())
        end
    end)

    local function AdjustWindowHeight()
        local baseHeight = 334
        local perButtonHeight = 29
        local buttonCount = -1
        for _, child in ipairs({BBF.IntroMessageWindow:GetChildren()}) do
            if child and child:IsObjectType("Button") then
                buttonCount = buttonCount + 1
            end
        end
        local newHeight = baseHeight + (buttonCount * perButtonHeight)
        BBF.IntroMessageWindow:SetSize(470, newHeight)
    end
    AdjustWindowHeight()
end