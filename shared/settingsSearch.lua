local L = BBF.L

local MAX_CHECKBOXES = 25
local MAX_SLIDERS = 15
local MAX_DROPDOWNS = 3
local DROPDOWN_SCALE = 0.8
local ROW_X = 41
local SLIDER_X = 365
local LABEL_WIDTH = 255
local WIDE_LABEL_WIDTH = 580
local MAX_SECTIONS = 10
local SECTION_WIDTH = 220
local MIN_SPLIT_WORD = 5
local FLASH_ICON_SIZE = 72
local FLASH_BLINKS = 5
local ARROW_TEXTURE = "Interface\\AddOns\\BetterBlizzFrames\\media\\blizzTex\\searchArrow.png"
local MATCH_TEXTURE = "Interface\\AddOns\\BetterBlizzFrames\\media\\blizzTex\\searchMatch.png"

BBF.popupBuilders["BBF_SEARCH_SUB_SETTING"] = function(data)
    return {
        text = (data.isToggle and L["Search_Sub_Setting_Popup"] or L["Search_Sub_Setting_Popup_Feature"]):format(data.label),
        buttons = {
            { text = L["Yes"], onClick = data.enable },
            { text = L["No"] },
        },
    }
end

local function CleanLabel(label)
    return strtrim(label or "")
end

local function WordPattern(word)
    if word:find("^%a$") then
        return "%f[%w]" .. word
    end
    if #word < MIN_SPLIT_WORD or word:find("%A") then return end
    return "%f[%w]" .. word:gsub("%a", "%0[%%s%%-]?")
end

local function CheckboxLabel(checkbox)
    local label = CleanLabel(checkbox.Text:GetText())
    if label == "" then
        return checkbox.tooltipTitle
    end
    return label
end

local function ClickCheckbox(checkbox)
    if not checkbox:IsEnabled() then
        checkbox:Enable()
    end
    checkbox:Click()
end

function BBF.CreateSettingsSearch(gui)
    local popupOptions = {}
    local popupsBuilt

    local function FindOption(key)
        for _, data in ipairs(gui.dropdowns) do
            for _, option in ipairs(data.dropdown.options) do
                if option.key == key and not option.proxy and not option.slider then
                    return data.dropdown, option
                end
            end
        end
    end

    local function OptionLabel(option)
        return CleanLabel(option.menuLabel and option.menuLabel() or option.label)
    end

    local function CheckboxMaster(checkbox)
        return {
            widget = checkbox,
            label = CheckboxLabel(checkbox),
            isOn = function() return checkbox:GetChecked() and true or false end,
            toggle = function() ClickCheckbox(checkbox) end,
        }
    end

    local function OptionMaster(dropdown, option)
        return {
            widget = dropdown,
            option = option,
            label = OptionLabel(option),
            isOn = function() return gui.isOptionOn(dropdown, option) and true or false end,
            toggle = function() dropdown:ToggleOption(option) end,
        }
    end

    local function KeyMaster(key)
        local checkbox = gui.checkboxByOption[key]
        if checkbox then
            return CheckboxMaster(checkbox)
        end
        return OptionMaster(FindOption(key))
    end

    local function AnyKeyMaster(keys)
        for _, key in ipairs(keys) do
            local master = KeyMaster(key)
            if master.isOn() then
                return master
            end
        end
        return KeyMaster(keys[1])
    end

    local function BoxMaster(region)
        for _ = 1, 60 do
            if region.featureOption then
                return KeyMaster(region.featureOption)
            end
            local _, relativeTo = region:GetPoint(1)
            if not relativeTo then return end
            region = relativeTo
        end
    end

    local function FindMaster(widget, option)
        if option and option.searchParentKey then
            return KeyMaster(option.searchParentKey)
        end
        if widget.searchNoMaster then return end
        if widget.searchParentKey then
            return KeyMaster(widget.searchParentKey)
        end
        if widget.searchParentKeys then
            return AnyKeyMaster(widget.searchParentKeys)
        end
        local region = widget
        local frame = widget:GetParent()
        while frame and frame ~= UIParent do
            if frame:GetObjectType() == "CheckButton" then
                return CheckboxMaster(frame)
            end
            local popupOption = popupOptions[frame]
            if popupOption then
                return OptionMaster(popupOption.dropdown, popupOption.option)
            end
            local owner = gui.popupOwners[frame]
            if owner then
                if owner.searchPopupShared then return end
                if owner:GetObjectType() == "CheckButton" then
                    return CheckboxMaster(owner)
                end
                region = owner
                frame = owner:GetParent()
            else
                frame = frame:GetParent()
            end
        end
        return BoxMaster(region)
    end

    local function GetMasters(widget, option)
        local masters = {}
        local seen = { [option or widget] = true }
        local master = FindMaster(widget, option)
        while master and not seen[master.option or master.widget] do
            seen[master.option or master.widget] = true
            masters[#masters + 1] = master
            master = FindMaster(master.widget, master.option)
        end
        return masters
    end

    local function FirstOffMaster(masters)
        for _, master in ipairs(masters) do
            if not master.isOn() then
                return master
            end
        end
    end

    local function ShownPopups()
        local shown = {}
        for _, child in ipairs({ UIParent:GetChildren() }) do
            if not child:IsForbidden() and child:IsShown() then
                shown[child] = true
            end
        end
        return shown
    end

    local function NewPopups(shown)
        local new = {}
        for _, child in ipairs({ UIParent:GetChildren() }) do
            if not child:IsForbidden() and child:IsShown() and not shown[child] then
                new[#new + 1] = child
            end
        end
        return new
    end

    local function MouseDownHandlers(checkbox)
        return checkbox.bbfMouseDownHandlers or { checkbox:GetScript("OnMouseDown") }
    end

    local function RightClickCheckbox(checkbox)
        for _, handler in ipairs(MouseDownHandlers(checkbox)) do
            handler(checkbox, "RightButton")
        end
    end

    local function BuildPopups()
        if popupsBuilt then return end
        popupsBuilt = true
        local shown = ShownPopups()
        local built = {}
        for _, owner in pairs(gui.popupOwners) do
            built[owner] = true
        end
        for i = 1, #gui.checkBoxes do
            local checkbox = gui.checkBoxes[i].checkbox
            if checkbox.searchPopup and not built[checkbox] then
                RightClickCheckbox(checkbox)
                for _, popup in ipairs(NewPopups(shown)) do
                    popup:Hide()
                    if not gui.popupOwners[popup] then
                        gui.popupOwners[popup] = checkbox
                    end
                end
            end
        end
        for i = 1, #gui.dropdowns do
            local dropdown = gui.dropdowns[i].dropdown
            for _, option in ipairs(dropdown.options) do
                if option.searchPopup then
                    option.onRightClick()
                    for _, popup in ipairs(NewPopups(shown)) do
                        popup:Hide()
                        popupOptions[popup] = { dropdown = dropdown, option = option }
                    end
                end
            end
        end
    end
    BBF.BuildSearchPopups = BuildPopups
    BBF.GetSearchMasters = GetMasters
    function BBF.IsSearchPopup(frame)
        return popupOptions[frame] ~= nil
    end

    local searchFrame = CreateFrame("Frame", "BBFSearchFrame", UIParent)
    searchFrame:SetSize(680, 610)
    searchFrame:SetPoint("CENTER", UIParent, "CENTER")
    searchFrame:SetFrameStrata("HIGH")
    searchFrame:Hide()

    local wipText = searchFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    wipText:SetPoint("BOTTOM", searchFrame, "BOTTOM", -10, 10)
    wipText:SetText(L["Search_WIP"])

    gui.createTitle(searchFrame)

    local bgImg = searchFrame:CreateTexture(nil, "BACKGROUND")
    bgImg:SetColorTexture(0, 0, 0, 0.4)
    bgImg:SetPoint("CENTER", searchFrame, "CENTER", -8, 4)
    bgImg:SetSize(680, 610)

    local settingsText = searchFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    settingsText:SetPoint("TOPLEFT", searchFrame, "TOPLEFT", 20, 0)
    settingsText:SetText(L["Search_Results"])

    local cappedText = searchFrame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    cappedText:SetPoint("LEFT", settingsText, "RIGHT", 6, -1)
    cappedText:Hide()

    if gui.settingsPopups then
        searchFrame:HookScript("OnHide", function()
            for popup, panel in pairs(gui.settingsPopups) do
                if not panel:IsShown() then
                    popup:Hide()
                end
            end
        end)
    end

    local searchIcon = searchFrame:CreateTexture(nil, "ARTWORK")
    searchIcon:SetAtlas("communities-icon-searchmagnifyingglass")
    searchIcon:SetSize(28, 28)
    searchIcon:SetPoint("RIGHT", settingsText, "LEFT", -3, -1)

    local referenceBox = SettingsPanel.SearchBox

    local searchBox = CreateFrame("EditBox", nil, SettingsPanel, "InputBoxTemplate")
    searchBox:SetSize(referenceBox:GetWidth() + 1, referenceBox:GetHeight() + 1)
    searchBox:SetPoint("CENTER", referenceBox, "CENTER")
    searchBox:SetFrameStrata("HIGH")
    searchBox:SetAutoFocus(false)
    searchBox.Left:Hide()
    searchBox.Right:Hide()
    searchBox.Middle:Hide()
    searchBox:SetFontObject(referenceBox:GetFontObject())
    searchBox:SetTextInsets(16, 8, 0, 0)
    searchBox:Hide()
    searchBox:SetScript("OnEnterPressed", function(self)
        self:ClearFocus()
    end)
    gui.createTooltip(searchBox, L["Search"] .. " |A:shop-games-magnifyingglass:17:17|a", L["Tooltip_Search_Desc"], nil, "TOP")

    local resultsList = CreateFrame("Frame", nil, searchFrame)
    resultsList:SetSize(640, 500)
    resultsList:SetPoint("TOP", settingsText, "BOTTOM", 0, -10)

    local function CreateGlow(parent)
        local glow = CreateFrame("Frame", nil, parent, "BackdropTemplate")
        glow:SetBackdrop({ edgeFile = "Interface\\TutorialFrame\\UI-TutorialFrame-CalloutGlow", edgeSize = 14, tileEdge = true })
        glow:SetBorderBlendMode("ADD")
        for _, piece in ipairs({ glow:GetRegions() }) do
            piece:SetDesaturated(true)
        end
        glow:SetBackdropBorderColor(0, 0.75, 1, 1)
        return glow
    end

    local ownerBorders = {}

    local function HideOwnerBorders()
        for _, border in ipairs(ownerBorders) do
            border:Hide()
        end
    end

    local flash = CreateFrame("Frame", nil, searchFrame)
    flash:Hide()
    flash.glow = CreateGlow(flash)
    flash.glow:SetAllPoints()
    flash.icon = flash:CreateTexture(nil, "OVERLAY")
    flash.icon:SetTexture(MATCH_TEXTURE)
    flash.icon:SetTexCoord(1 / 128, 127 / 128, 1 / 128, 127 / 128)
    flash.icon:SetSize(FLASH_ICON_SIZE, FLASH_ICON_SIZE)
    flash.icon:SetPoint("LEFT", flash, "RIGHT", -14, 2)
    flash.animation = flash.glow:CreateAnimationGroup()
    for order = 1, FLASH_BLINKS * 2 do
        local fadeIn = order % 2 == 1
        local fade = flash.animation:CreateAnimation("Alpha")
        fade:SetOrder(order)
        fade:SetDuration(fadeIn and 0.25 or 0.4)
        fade:SetFromAlpha(fadeIn and 0 or 1)
        fade:SetToAlpha(fadeIn and 1 or 0)
    end
    flash.animation:SetScript("OnFinished", function()
        flash:Hide()
    end)
    flash:HookScript("OnHide", function()
        flash.animation:Stop()
        HideOwnerBorders()
    end)

    local function PlaceAround(frame, parent, target, left, right, vertical)
        frame:SetParent(parent)
        frame:SetFrameStrata(target:GetFrameStrata())
        frame:SetFrameLevel(target:GetFrameLevel() + 5)
        frame:ClearAllPoints()
        frame:SetPoint("TOPLEFT", target, "TOPLEFT", -left, vertical)
        frame:SetPoint("BOTTOMRIGHT", target, "BOTTOMRIGHT", right, -vertical)
        frame:Show()
    end

    local function PlayFlash(...)
        flash.animation:Stop()
        PlaceAround(flash, ...)
        flash.animation:Play()
    end

    local function WidgetBounds(widget)
        local scale = widget:GetScale()
        local kind = widget:GetObjectType()
        local right = kind == "CheckButton" and widget.Text:GetStringWidth() or 0
        local vertical = kind == "Slider" and 14 or 0
        return widget:GetParent(), widget, 6, right * scale + 8, vertical * scale + 6
    end

    local function FlashWidget(widget)
        PlayFlash(WidgetBounds(widget))
    end

    local function ShowOwnerBorders(owners)
        HideOwnerBorders()
        for i, owner in ipairs(owners) do
            if not ownerBorders[i] then
                ownerBorders[i] = CreateGlow(searchFrame)
                ownerBorders[i]:SetIgnoreParentAlpha(true)
            end
            PlaceAround(ownerBorders[i], WidgetBounds(owner))
        end
    end

    function BBF.FlashMenuOption(description)
        local flashed
        description:AddInitializer(function(row)
            if flashed then return end
            flashed = true
            PlayFlash(row, row, 6, 6, 4)
        end)
        description:AddResetter(function(row)
            if flash:GetParent() ~= row then return end
            flash:Hide()
            flash:SetParent(searchFrame)
        end)
    end

    local function ScrollToWidget(widget)
        local scroll = widget:GetParent()
        while scroll and scroll:GetObjectType() ~= "ScrollFrame" do
            scroll = scroll:GetParent()
        end
        if not scroll then return end
        local child = scroll:GetScrollChild()
        local scale = widget:GetEffectiveScale() / child:GetEffectiveScale()
        local _, y = widget:GetCenter()
        local offset = child:GetTop() - y * scale - scroll:GetHeight() / 2
        scroll:SetVerticalScroll(math.max(0, math.min(offset, scroll:GetVerticalScrollRange())))
    end

    local function GetPages()
        local pages = { [SettingsPanel:GetLayout(BBF.category):GetFrame()] = BBF.category }
        for _, category in ipairs(BBF.category:GetSubcategories()) do
            pages[SettingsPanel:GetLayout(category):GetFrame()] = category
        end
        return pages
    end

    local function LocateWidget(widget)
        local pages, popups = GetPages(), {}
        local frame = widget:GetParent()
        local onPage = widget
        while frame and not pages[frame] do
            local popupOption = popupOptions[frame]
            local owner = popupOption and popupOption.dropdown or gui.popupOwners[frame]
            if owner then
                table.insert(popups, 1, { frame = frame, owner = owner })
                onPage = owner
                frame = owner:GetParent()
            else
                local panel = gui.settingsPopups and gui.settingsPopups[frame]
                if panel then
                    table.insert(popups, 1, { frame = frame })
                    onPage = nil
                    frame = panel
                else
                    frame = frame:GetParent()
                end
            end
        end
        return frame, pages[frame], popups, onPage
    end

    local function OpenPopup(popup)
        local frame, owner = popup.frame, popup.owner
        if frame:IsShown() then return end
        if owner and owner:GetObjectType() == "Button" then
            owner:Click()
            return
        end
        if frame:GetNumPoints() == 0 then
            frame:SetPoint("TOPLEFT", owner, "BOTTOMLEFT", 0, -6)
        end
        frame:Show()
    end

    local function FindReveal(widget)
        local frame = widget:GetParent()
        while frame do
            if frame.searchReveal then
                return frame.searchReveal
            end
            frame = frame:GetParent()
        end
    end

    local function GoToSetting(widget, option, reveal)
        reveal = reveal or FindReveal(widget)
        local page, category, popups, onPage = LocateWidget(widget)
        for _, popup in ipairs(popups) do
            popup.frame:Hide()
        end
        GameTooltip:Hide()
        searchBox:ClearFocus()
        searchBox:SetText("")
        searchFrame:Hide()
        if SettingsPanel.currentLayout.frame ~= page then
            Settings.OpenToCategory(category:GetID())
        end
        page:Show()
        C_Timer.After(0, function()
            if onPage then
                ScrollToWidget(onPage)
            end
            for _, popup in ipairs(popups) do
                OpenPopup(popup)
            end
            if reveal then
                reveal()
            end
            local target = widget
            if not target:IsVisible() then
                local master = GetMasters(widget, option)[1]
                target = master and master.widget or onPage
                if target ~= onPage then
                    ScrollToWidget(target)
                end
            end
            FlashWidget(target)
            local owners = {}
            for _, popup in ipairs(popups) do
                if popup.owner and popup.owner ~= target and popup.owner:IsVisible() then
                    owners[#owners + 1] = popup.owner
                end
            end
            if option and target == widget then
                widget.flashOption = option
                widget:OpenMenu()
                widget.flashOption = nil
                owners[#owners + 1] = widget
            end
            ShowOwnerBorders(owners)
        end)
    end
    BBF.GoToSetting = GoToSetting

    local checkboxPool, sliderPool, dropdownPool, buttonPool = {}, {}, {}, {}
    local activeRows = {}
    local lastQuery = ""
    local SearchElements

    local function RefreshRows()
        for _, row in ipairs(activeRows) do
            row.Refresh()
        end
    end

    local function RefreshTooltip(row)
        if GameTooltip:IsShown() and GameTooltip:GetOwner() == row then
            row:GetScript("OnEnter")(row)
        end
    end

    local function AskForMaster(master, masters, setting)
        BBF.ShowPopup("BBF_SEARCH_SUB_SETTING", {
            label = master.label,
            isToggle = setting and true or false,
            enable = function()
                for i = #masters, 1, -1 do
                    if not masters[i].isOn() then
                        masters[i].toggle()
                    end
                end
                if setting and not setting.isOn() then
                    setting.toggle()
                end
                SearchElements(lastQuery)
            end,
        })
    end

    local function LabelWithMaster(label, masters)
        if not masters[1] then
            return label
        end
        return label .. "  |cff909090(" .. masters[1].label .. ")|r"
    end

    local function AddArrow(row)
        local arrow = CreateFrame("Button", nil, row)
        arrow:SetSize(19, 15)
        arrow:SetPoint("RIGHT", row, "LEFT", -4, 0)
        arrow.icon = arrow:CreateTexture(nil, "ARTWORK")
        arrow.icon:SetAllPoints()
        arrow.icon:SetTexture(ARROW_TEXTURE)
        arrow.icon:SetTexCoord(13 / 64, 51 / 64, 7 / 32, 25 / 32)
        arrow.icon:SetDesaturated(true)
        arrow.icon:SetVertexColor(0.1, 1, 0.1)
        arrow:SetIgnoreParentAlpha(true)
        gui.createTooltip(arrow, L["Search_JumpTo"], L["Tooltip_Search_JumpTo_Desc"])
        arrow:HookScript("OnEnter", function(self)
            self.icon:SetVertexColor(1, 1, 1)
        end)
        arrow:HookScript("OnLeave", function(self)
            self.icon:SetVertexColor(0.1, 1, 0.1)
        end)
        arrow:SetScript("OnClick", function(self)
            GoToSetting(self.widget, self.option, self.reveal)
        end)
        row.arrow = arrow
        return arrow
    end

    local function AddBlocker(row)
        local blocker = CreateFrame("Button", nil, row)
        blocker:SetAllPoints()
        blocker:SetFrameLevel(row:GetFrameLevel() + 5)
        blocker:SetScript("OnEnter", function()
            row:GetScript("OnEnter")(row)
        end)
        blocker:SetScript("OnLeave", function()
            GameTooltip:Hide()
        end)
        blocker:SetScript("OnClick", function()
            AskForMaster(FirstOffMaster(row.masters), row.masters)
        end)
        row.blocker = blocker
    end

    local function RestorePoints(popup)
        local points = popup.bbfSearchPoints
        if points then
            popup.bbfSearchPoints = nil
            popup:ClearAllPoints()
            for _, point in ipairs(points) do
                popup:SetPoint(unpack(point))
            end
        end
    end

    local function RunRightClick(row, handler)
        local shown = ShownPopups()
        handler()
        for _, popup in ipairs(NewPopups(shown)) do
            local _, relativeTo = popup:GetPoint(1)
            if relativeTo and not relativeTo:IsVisible() then
                local points = {}
                for i = 1, popup:GetNumPoints() do
                    points[i] = { popup:GetPoint(i) }
                end
                popup.bbfSearchPoints = points
                popup:ClearAllPoints()
                popup:SetPoint("TOPLEFT", row, "BOTTOMLEFT", 0, -6)
                popup:SetClampedToScreen(true)
                if not popup.bbfSearchHooked then
                    popup.bbfSearchHooked = true
                    popup:HookScript("OnHide", RestorePoints)
                end
            end
        end
    end

    local function CreateCheckboxRow()
        local row = CreateFrame("CheckButton", nil, resultsList, "InterfaceOptionsCheckButtonTemplate")
        row:SetSize(gui.checkboxSize, gui.checkboxSize)
        row:SetMotionScriptsWhileDisabled(true)
        row.Text:SetFont(gui.font, 12)
        row.Text:SetWordWrap(false)
        row.Text:SetJustifyH("LEFT")

        local swatch = CreateFrame("Button", nil, row)
        swatch:SetSize(14, 14)
        swatch:SetPoint("LEFT", row.Text, "RIGHT", 5, 0)
        for i, size in ipairs({ 14, 12, 10 }) do
            local texture = swatch:CreateTexture(nil, "ARTWORK", nil, i)
            texture:SetSize(size, size)
            texture:SetPoint("CENTER")
            texture:SetColorTexture(i == 1 and 1 or 0, i == 1 and 1 or 0, i == 1 and 1 or 0)
            swatch.fill = texture
        end
        row.swatch = swatch

        row.cross = row:CreateTexture(nil, "OVERLAY")
        row.cross:SetTexture("Interface\\RaidFrame\\ReadyCheck-NotReady")
        row.cross:SetSize(16, 16)
        row.cross:SetPoint("CENTER")
        return row
    end

    local function SetupCheckboxRow(row, setting, y, labelWidth)
        local masters = setting.masters
        row.masters = masters
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", searchIcon, "TOPLEFT", ROW_X, y)
        row.Text:SetText(LabelWithMaster(setting.label, masters))
        row.Text:SetWidth(0)
        row.Text:SetWidth(math.min(row.Text:GetStringWidth() + 1, labelWidth))

        local arrow = row.arrow or AddArrow(row)
        arrow.widget, arrow.option = setting.widget, setting.option

        row.swatch:SetShown(setting.getColor and true or false)
        row.swatch:SetScript("OnClick", setting.openColor)

        function row.Refresh()
            local off = FirstOffMaster(masters)
            local enabled = off or setting.isEnabled()
            row:SetChecked(setting.isOn())
            row:SetEnabled(enabled and true or false)
            row:SetAlpha(enabled and not off and 1 or 0.5)
            row.cross:SetShown(setting.isExcluded and setting.isExcluded() or false)
            if setting.getColor then
                row.swatch.fill:SetColorTexture(setting.getColor())
                row.swatch:SetEnabled(not off)
            end
            setting.setTooltip(row)
        end

        row:SetScript("OnClick", function()
            local off = FirstOffMaster(masters)
            if off then
                row.Refresh()
                AskForMaster(off, masters, setting)
                return
            end
            setting.toggle()
            RefreshRows()
            RefreshTooltip(row)
        end)

        if setting.rightClick then
            row:SetScript("OnMouseDown", function(self, button)
                if button ~= "RightButton" then return end
                RunRightClick(self, setting.rightClick)
                RefreshRows()
                if GameTooltip:IsShown() and GameTooltip:GetOwner() == setting.widget then
                    self:GetScript("OnEnter")(self)
                else
                    RefreshTooltip(self)
                end
            end)
        else
            row:SetScript("OnMouseDown", nil)
        end

        row.Refresh()
        row:Show()
        table.insert(activeRows, row)
    end

    local function SetWidgetTooltip(row, original, label)
        if original.tooltipMainText then
            gui.setTooltip(row, original, original.tooltipTitle, original.tooltipMainText, original.tooltipSubText, original.tooltipCVarName)
        else
            gui.setTooltip(row, original, original.tooltipTitle or label)
        end
    end

    local function CheckboxSetting(data)
        local checkbox = data.checkbox
        local label = CleanLabel(data.label)
        if label == "" then
            label = checkbox.tooltipTitle
        end
        if checkbox.searchContext then
            label = checkbox.searchContext .. " " .. label
        end
        return {
            widget = checkbox,
            label = label,
            masters = GetMasters(checkbox),
            isOn = function() return checkbox:GetChecked() and true or false end,
            isEnabled = function() return checkbox:IsEnabled() end,
            toggle = function() ClickCheckbox(checkbox) end,
            rightClick = #MouseDownHandlers(checkbox) > 0 and function() RightClickCheckbox(checkbox) end or nil,
            setTooltip = function(row) SetWidgetTooltip(row, checkbox, label) end,
        }
    end

    local function OptionSetting(dropdown, option)
        return {
            widget = dropdown,
            option = option,
            label = OptionLabel(option),
            masters = GetMasters(dropdown, option),
            isOn = function() return gui.isOptionOn(dropdown, option) and true or false end,
            isExcluded = option.triState and function() return BetterBlizzFramesDB[option.key] == "exclude" end or nil,
            isEnabled = function() return gui.isOptionEnabled(option) end,
            toggle = function() dropdown:ToggleOption(option) end,
            rightClick = option.onRightClick,
            getColor = option.colorKey and function() return unpack(BetterBlizzFramesDB[option.colorKey] or { 1, 1, 1 }) end or nil,
            openColor = option.colorKey and function() dropdown:OpenOptionColor(option, RefreshRows) end or nil,
            setTooltip = function(row)
                local main, sub = gui.optionTooltip(option)
                gui.setTooltip(row, dropdown, option.tooltipTitle or OptionLabel(option), main, sub)
            end,
        }
    end

    local function SetupBlocker(row)
        if not row.blocker then
            AddBlocker(row)
        end
        function row.Refresh()
            local off = FirstOffMaster(row.masters)
            local enabled = not off and row.original:IsEnabled()
            row:SetEnabled(enabled and true or false)
            row:SetAlpha(enabled and 1 or 0.5)
            row.blocker:SetShown(off and true or false)
        end
        row.Refresh()
        table.insert(activeRows, row)
    end

    local function FormatSliderValue(value)
        return value % 1 == 0 and tostring(math.floor(value)) or string.format("%.2f", value)
    end

    local function CreateSliderRow()
        local row = CreateFrame("Slider", nil, resultsList, "OptionsSliderTemplate")
        row:SetOrientation("HORIZONTAL")
        row:SetObeyStepOnDrag(true)
        row.Text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        row.Text:SetTextColor(1, 0.81, 0, 1)
        row.Text:SetFont(gui.font, 11)
        row.Text:SetPoint("TOP", row, "BOTTOM", 0, -1)
        row.Low:SetText(" ")
        row.High:SetText(" ")
        return row
    end

    local function SetupSliderRow(row, data, y)
        local slider = data.slider
        row.original = slider
        row.masters = GetMasters(slider)

        local context = slider.searchContext

        local function UpdateText(value)
            local text = data.label .. ": " .. FormatSliderValue(value)
            row.Text:SetText(context and context .. " " .. text or LabelWithMaster(text, row.masters))
        end

        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", searchIcon, "TOPLEFT", SLIDER_X, y)
        row:SetScript("OnValueChanged", nil)
        row:SetMinMaxValues(slider:GetMinMaxValues())
        row:SetValueStep(slider.bbfStep or slider:GetValueStep())
        row:SetValue(slider:GetValue())
        UpdateText(slider:GetValue())
        row:SetScript("OnValueChanged", function(_, value)
            slider:SetValue(value)
            UpdateText(value)
        end)
        SetWidgetTooltip(row, slider, data.label)

        local arrow = row.arrow or AddArrow(row)
        arrow.widget, arrow.option = slider, nil
        SetupBlocker(row)
        row:Show()
    end

    local function CreateDropdownRow()
        local row = CreateFrame("DropdownButton", nil, resultsList, "WowStyle1DropdownTemplate")
        row:SetWidth(180)
        row:SetScale(DROPDOWN_SCALE)
        return row
    end

    local function SetupDropdownRow(row, data, y)
        local dropdown = data.dropdown
        row.original = dropdown
        row.masters = GetMasters(dropdown)
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", searchIcon, "TOPLEFT", (ROW_X + 4) / DROPDOWN_SCALE, (y - 1) / DROPDOWN_SCALE)
        gui.setupDropdown(row, dropdown, data.label)
        gui.setTooltip(row, dropdown, dropdown.tooltipTitle or data.label, dropdown.tooltipMainText)

        local arrow = row.arrow or AddArrow(row)
        arrow.widget, arrow.option = dropdown, nil
        SetupBlocker(row)
        row:Show()
    end

    local function SetupButtonRow(row, y, text, width, widget, option, onClick)
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", searchIcon, "TOPLEFT", ROW_X + 4, y - 1)
        row:SetText(text)
        row:SetWidth(width)
        row:SetScript("OnClick", onClick)
        local arrow = row.arrow or AddArrow(row)
        arrow.widget, arrow.option, arrow.reveal = widget, option, nil
        row:Show()
    end

    local function Acquire(pool, index, create)
        if not pool[index] then
            pool[index] = create()
        end
        return pool[index]
    end

    local function CreateButtonRow()
        return CreateFrame("Button", nil, resultsList, "UIPanelButtonTemplate")
    end

    function SearchElements(query)
        lastQuery = query
        activeRows = {}
        for _, child in ipairs({ resultsList:GetChildren() }) do
            child:Hide()
        end
        cappedText:Hide()

        if query == "" then return end
        BuildPopups()

        local words = {}
        for word in query:lower():gmatch("%S+") do
            words[#words + 1] = { text = word, pattern = WordPattern(word) }
        end

        local function HasWord(text, word)
            if word.pattern and text:find(word.pattern) then return true end
            return not (word.pattern and #word.text == 1) and text:find(word.text, 1, true)
        end

        local function Matches(text)
            text = (text or ""):lower()
            for _, word in ipairs(words) do
                if not HasWord(text, word) then
                    return false
                end
            end
            return true
        end

        local function MatchesAny(text)
            text = text:lower()
            for _, word in ipairs(words) do
                if HasWord(text, word) then
                    return true
                end
            end
        end

        local function WidgetMatches(widget, label)
            return Matches(label) or Matches(widget.tooltipTitle) or Matches(widget.tooltipMainText)
                or Matches(widget.tooltipSubText) or Matches(widget.tooltipCVarName and widget.tooltipCVarName .. " CVar")
        end

        local function MatchesInContext(widget, label)
            if #words < 2 then return end
            local own = (label or "") .. " " .. (widget.tooltipTitle or "")
            if not MatchesAny(own) then return end
            local master = GetMasters(widget)[1]
            return Matches(own .. " " .. (widget.searchContext or "") .. " " .. (master and master.label or ""))
        end

        local function CheckboxMatches(data)
            local checkbox = data.checkbox
            if WidgetMatches(checkbox, data.label) or MatchesInContext(checkbox, data.label) then return true end
            for _, term in ipairs(checkbox.searchExtraTerms or {}) do
                if Matches((data.label or "") .. " " .. term) then return true end
            end
        end

        local function MatchDropdown(data)
            local dropdown = data.dropdown
            local base = data.label .. " " .. (dropdown.tooltipTitle or "")
            local master = GetMasters(dropdown)[1]
            local context = base .. " " .. (master and master.label or "")
            local full, partial = {}, {}
            for _, option in ipairs(dropdown.options) do
                if option.label and not option.proxy and not option.slider and (not option.isAvailable or option.isAvailable()) then
                    local own = OptionLabel(option) .. " " .. (option.tooltipTitle or "") .. " " .. (option.tooltip or "")
                    if Matches(own) then
                        full[#full + 1] = option
                    elseif MatchesAny(own) and Matches(own .. " " .. context) then
                        partial[#partial + 1] = option
                    end
                end
            end
            if #full > 0 then return full end
            if Matches(base) then return {}, true end
            if #partial > 0 then return partial end
            local masterListed = master and WidgetMatches(master.widget, master.label)
            local isMatch = not masterListed and Matches(base .. " " .. (dropdown.tooltipMainText or ""))
            for _, option in ipairs(dropdown.options) do
                isMatch = isMatch or option.slider and Matches(context .. " " .. option.label)
            end
            for _, term in ipairs(dropdown.searchExtraTerms or {}) do
                isMatch = isMatch or Matches(base .. " " .. term)
            end
            return {}, isMatch
        end

        local function NamesFirst(list, getName)
            local sorted, rest = {}, {}
            for _, entry in ipairs(list) do
                table.insert(Matches(getName(entry)) and sorted or rest, entry)
            end
            for _, entry in ipairs(rest) do
                sorted[#sorted + 1] = entry
            end
            return sorted
        end

        local settings, matchedSliders, matchedDropdowns, optionButtons, sections = {}, {}, {}, {}, {}
        for _, data in ipairs(gui.checkBoxes) do
            if CheckboxMatches(data) then
                table.insert(settings, { checkbox = data })
            end
            for _, section in ipairs(data.checkbox.searchSections or {}) do
                local named = MatchesAny(section.name) or #words > 1 and MatchesAny(section.group)
                if named and Matches(section.terms) then
                    table.insert(sections, section)
                end
            end
        end
        for _, data in ipairs(gui.dropdowns) do
            local options, isMatch = MatchDropdown(data)
            for _, option in ipairs(options) do
                table.insert(option.onClick and optionButtons or settings, { dropdown = data.dropdown, option = option })
            end
            if isMatch then
                table.insert(matchedDropdowns, data)
            end
        end
        for _, data in ipairs(gui.sliders) do
            if WidgetMatches(data.slider, data.label) or MatchesInContext(data.slider, data.label) then
                table.insert(matchedSliders, data)
            end
        end

        settings = NamesFirst(settings, function(match)
            return match.checkbox and match.checkbox.label or match.option and OptionLabel(match.option)
        end)
        matchedSliders = NamesFirst(matchedSliders, function(data)
            return (data.slider.searchContext or "") .. " " .. data.label
        end)

        local y = -20
        local buttonCount = 0
        for _, data in ipairs(gui.buttons) do
            local button = data.button
            if Matches(data.label .. " " .. (button.tooltipTitle or "")) or Matches(data.label .. " " .. (button.tooltipMainText or "")) then
                buttonCount = buttonCount + 1
                local row = Acquire(buttonPool, buttonCount, CreateButtonRow)
                SetupButtonRow(row, y, button:GetText(), button:GetWidth(), button, nil, function(self)
                    button:GetScript("OnClick")(button)
                    self:SetText(button:GetText())
                end)
                if button.tooltipMainText then
                    gui.setTooltip(row, button, button.tooltipTitle, button.tooltipMainText, button.tooltipSubText)
                else
                    gui.setTooltip(row, button, data.label, button.tooltipTitle)
                end
                y = y - 26
            end
        end
        for _, match in ipairs(optionButtons) do
            local option = match.option
            buttonCount = buttonCount + 1
            local row = Acquire(buttonPool, buttonCount, CreateButtonRow)
            SetupButtonRow(row, y, option.label, 180, match.dropdown, option, option.onClick)
            gui.setTooltip(row, match.dropdown, option.tooltipTitle or option.label, option.tooltip)
            y = y - 26
        end

        local dropdownCount = math.min(#matchedDropdowns, MAX_DROPDOWNS)
        for i = 1, dropdownCount do
            SetupDropdownRow(Acquire(dropdownPool, i, CreateDropdownRow), matchedDropdowns[i], y)
            y = y - 26
        end

        local labelWidth = #matchedSliders > 0 and LABEL_WIDTH or WIDE_LABEL_WIDTH
        local sectionCount = math.min(#sections, MAX_SECTIONS)
        local checkboxCount = math.min(#settings, MAX_CHECKBOXES - math.ceil((dropdownCount + buttonCount + sectionCount) * 26 / 21))
        for i = 1, checkboxCount do
            local match = settings[i]
            local setting = match.checkbox and CheckboxSetting(match.checkbox) or OptionSetting(match.dropdown, match.option)
            SetupCheckboxRow(Acquire(checkboxPool, i, CreateCheckboxRow), setting, y, labelWidth)
            y = y - 21
        end

        for i = 1, sectionCount do
            local section = sections[i]
            local row = Acquire(buttonPool, buttonCount + i, CreateButtonRow)
            SetupButtonRow(row, y, section.label, SECTION_WIDTH, section.widget, nil, function()
                GoToSetting(section.widget, nil, section.reveal)
            end)
            row:SetWidth(math.max(SECTION_WIDTH, row:GetTextWidth() + 24))
            row.arrow.reveal = section.reveal
            gui.setTooltip(row, section.widget, section.title, section.label)
            y = y - 26
        end

        local sliderCount = math.min(#matchedSliders, MAX_SLIDERS)
        for i = 1, sliderCount do
            SetupSliderRow(Acquire(sliderPool, i, CreateSliderRow), matchedSliders[i], -20 - (i - 1) * 35)
        end

        local total = #settings + #matchedSliders + #matchedDropdowns + buttonCount + #sections
        local shown = checkboxCount + sliderCount + dropdownCount + buttonCount + sectionCount
        if shown < total then
            cappedText:SetFormattedText(L["Search_Results_Capped"], shown, total)
            cappedText:Show()
        end
    end

    searchBox:SetScript("OnTextChanged", function(self)
        local query = self:GetText()
        if #query > 0 then
            SettingsPanelSearchIcon:SetVertexColor(1, 1, 1)
            SettingsPanel.SearchBox.Instructions:SetAlpha(0)
            searchFrame:Show()
            if SettingsPanel.currentLayout and SettingsPanel.currentLayout.frame then
                SettingsPanel.currentLayout.frame:Hide()
            end
        else
            SettingsPanelSearchIcon:SetVertexColor(0.6, 0.6, 0.6)
            SettingsPanel.SearchBox.Instructions:SetAlpha(1)
            searchFrame:Hide()
            if SettingsPanel.currentLayout and SettingsPanel.currentLayout.frame then
                SettingsPanel.currentLayout.frame:Show()
            end
        end
        SearchElements(query)

        if not searchBox.hookedSettings then
            SettingsPanel:HookScript("OnHide", function()
                SettingsPanelSearchIcon:SetVertexColor(0.6, 0.6, 0.6)
                SettingsPanel.SearchBox.Instructions:SetAlpha(1)
                searchFrame:Hide()
                searchBox:Hide()
                if SettingsPanel.currentLayout and SettingsPanel.currentLayout.frame then
                    searchBox:SetText("")
                    SettingsPanel.currentLayout.frame:SetShown(not gui.hidePageOnClose)
                end
            end)
            searchBox.hookedSettings = true
        end
    end)

    hooksecurefunc(SettingsPanel, "DisplayLayout", function()
        local frame = SettingsPanel.currentLayout.frame
        if frame and (frame.name == BetterBlizzFrames.name or frame.parent == BetterBlizzFrames.name) then
            SettingsPanel.SearchBox.Instructions:SetText(L["Search_In_BBF"])
            searchBox:Show()
            searchBox:SetText("")
            searchFrame:Hide()
            searchFrame:ClearAllPoints()
            searchFrame:SetPoint("TOPLEFT", frame, "TOPLEFT")
            searchFrame:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT")
            if not frame:IsShown() then
                frame:Show()
            end
        else
            if SettingsPanel.SearchBox.Instructions:GetText() == L["Search_In_BBF"] then
                SettingsPanel.SearchBox.Instructions:SetText(SEARCH)
            end
            searchBox:Hide()
            searchFrame:Hide()
        end
    end)
end
