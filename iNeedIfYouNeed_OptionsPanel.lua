-- ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
-- ██╗ ███╗   ██╗ ███████╗ ███████╗ ██████╗  ██╗ ███████╗ ██╗   ██╗  ██████╗  ██╗   ██╗ ███╗   ██╗ ███████╗ ███████╗ ██████╗
-- ██║ ████╗  ██║ ██╔════╝ ██╔════╝ ██╔══██╗ ██║ ██╔════╝ ╚██╗ ██╔╝ ██╔═══██╗ ██║   ██║ ████╗  ██║ ██╔════╝ ██╔════╝ ██╔══██╗
-- ██║ ██╔██╗ ██║ █████╗   █████╗   ██║  ██║ ██║ █████╗    ╚████╔╝  ██║   ██║ ██║   ██║ ██╔██╗ ██║ █████╗   █████╗   ██║  ██║
-- ██║ ██║╚██╗██║ ██╔══╝   ██╔══╝   ██║  ██║ ██║ ██╔══╝     ╚██╔╝   ██║   ██║ ██║   ██║ ██║╚██╗██║ ██╔══╝   ██╔══╝   ██║  ██║
-- ██║ ██║ ╚████║ ███████╗ ███████╗ ██████╔╝ ██║ ██║         ██║    ╚██████╔╝ ╚██████╔╝ ██║ ╚████║ ███████╗ ███████╗ ██████╔╝
-- ╚═╝ ╚═╝  ╚═══╝ ╚══════╝ ╚══════╝ ╚═════╝  ╚═╝ ╚═╝         ╚═╝     ╚═════╝   ╚═════╝  ╚═╝  ╚═══╝ ╚══════╝ ╚══════╝ ╚═════╝
-- ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

local addonName, iNIF = ...
local L = iNIF.L or {}  -- Load localization table with fallback

-- Local aliases
local Colors = iNIF.Colors
local Title = iNIF.Title
local Version = iNIF.Version
local Print = function(...) return iNIF.Print(...) end
local HasActiveRolls = function(...) return iNIF.HasActiveRolls(...) end
local UpdateAllCheckboxes = iNIF.UpdateAllCheckboxes
local BACKDROP_TEMPLATE = "BackdropTemplate"
local ICON_PATH = "Interface\\AddOns\\iNeedIfYouNeed\\Images\\Logo_iNIF"

function iNIF.CloseOtherAddonMenus()
    local iWR = _G.iWR
    local windows = {
        _G.iRCSettingsFrame, _G.iRCMainFrame, _G.iRCConnectionFrame,
        _G.iSTSettingsFrame, _G.iSTQuickMacroFrame,
        iWR and iWR.SettingsFrame, _G.iWRDatabaseFrame,
    }
    for _, window in pairs(windows) do
        if window:IsShown() then window:Hide() end
    end
    if iWR and iWR.HideNoteEditorForAddonMenu then
        iWR:HideNoteEditorForAddonMenu()
    end
end

local CHECKBOX_TEMPLATE = InterfaceOptionsCheckButtonTemplate and "InterfaceOptionsCheckButtonTemplate" or "UICheckButtonTemplate"
local ORANGE = { 1, 0.59, 0.09 }
local PANEL_BACKDROP = {
    bgFile = "Interface\\BUTTONS\\WHITE8X8",
    edgeFile = "Interface\\BUTTONS\\WHITE8X8",
    edgeSize = 1,
}

local PANEL_COLORS = {
    window = { 0.023, 0.020, 0.017, 0.98 },
    header = { 0.048, 0.039, 0.030, 0.98 },
    sidebar = { 0.039, 0.033, 0.027, 0.98 },
    content = { 0.027, 0.024, 0.021, 0.98 },
    raised = { 0.057, 0.048, 0.038, 0.98 },
    control = { 0.075, 0.061, 0.044, 0.98 },
    controlBorder = { 0.36, 0.29, 0.20, 1 },
    selected = { 0.15, 0.10, 0.047, 1 },
    edge = { 0.38, 0.29, 0.18, 1 },
    rule = { 0.26, 0.21, 0.15, 0.90 },
    category = { 0.93, 0.75, 0.48 },
    text = { 0.97, 0.92, 0.83 },
    muted = { 0.77, 0.71, 0.62 },
}

local function StyleSettingsSurface(frame, header, role)
    frame:SetBackdrop(PANEL_BACKDROP)
    frame:SetBackdropColor(unpack(PANEL_COLORS[role or (header and "header" or "window")]))
    if header or role == "sidebar" or role == "content" then frame:SetBackdropBorderColor(0, 0, 0, 0)
    else frame:SetBackdropBorderColor(unpack(role and PANEL_COLORS.rule or PANEL_COLORS.edge)) end
end

local function AddPanelRule(parent, inset, y)
    local rule = parent:CreateTexture(nil, "ARTWORK")
    rule:SetPoint("BOTTOMLEFT", inset, y)
    rule:SetPoint("BOTTOMRIGHT", -inset, y)
    rule:SetHeight(1)
    rule:SetColorTexture(unpack(PANEL_COLORS.rule))
end

local function CreateWindowHeader(frame, height, onClose)
    local header = CreateFrame("Frame", nil, frame, BACKDROP_TEMPLATE)
    header:SetPoint("TOPLEFT", 1, -1)
    header:SetPoint("TOPRIGHT", -1, -1)
    header:SetHeight(height)
    StyleSettingsSurface(header, true)
    AddPanelRule(header, 0, 0)
    local close = CreateFrame("Button", nil, header)
    close:SetSize(28, 28)
    close:SetPoint("RIGHT", -9, 0)
    local hover = close:CreateTexture(nil, "HIGHLIGHT")
    hover:SetAllPoints(close)
    hover:SetColorTexture(1, 0.72, 0.35, 0.12)
    for _, direction in ipairs({ -1, 1 }) do
        local line = close:CreateLine(nil, "ARTWORK")
        line:SetStartPoint("CENTER", close, -4, direction * 4)
        line:SetEndPoint("CENTER", close, 4, -direction * 4)
        line:SetThickness(1.5)
        line:SetColorTexture(unpack(PANEL_COLORS.text))
    end
    close:SetScript("OnClick", onClose or function() frame:Hide() end)
    header.CloseButton = close
    return header, close
end

local function CreateAppHeader(frame, context)
    local header, close = CreateWindowHeader(frame, 57)
    local logo = header:CreateTexture(nil, "ARTWORK")
    logo:SetSize(30, 30)
    logo:SetPoint("LEFT", 17, 0)
    logo:SetTexture(ICON_PATH)

    local title = header:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 57, -10)
    title:SetText(Title)
    local subtitle = header:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    subtitle:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -5)
    subtitle:SetWidth(380)
    subtitle:SetJustifyH("LEFT")
    subtitle:SetWordWrap(false)
    subtitle:SetTextColor(unpack(PANEL_COLORS.muted))
    subtitle:SetText(context)
    return header, close
end

local function StylePanelNavigation(button, horizontal)
    button.face = button:CreateTexture(nil, "BACKGROUND")
    button.face:SetAllPoints(button)
    button.face:SetColorTexture(unpack(PANEL_COLORS.control))
    button.selection = button:CreateTexture(nil, "BACKGROUND")
    button.selection:SetAllPoints(button)
    button.selection:SetColorTexture(unpack(PANEL_COLORS.selected))
    button.accent = button:CreateTexture(nil, "ARTWORK")
    if horizontal then
        button.accent:SetPoint("BOTTOMLEFT", 3, 0)
        button.accent:SetPoint("BOTTOMRIGHT", -3, 0)
        button.accent:SetHeight(2)
    else
        button.accent:SetPoint("TOPLEFT", 0, -4)
        button.accent:SetPoint("BOTTOMLEFT", 0, 4)
        button.accent:SetWidth(2)
    end
    button.accent:SetColorTexture(unpack(ORANGE))
    local hover = button:CreateTexture(nil, "HIGHLIGHT")
    hover:SetAllPoints(button)
    hover:SetColorTexture(1, 0.78, 0.48, 0.08)
end

local function UpdatePanelNavigation(button, label, active)
    button.face:SetShown(not active)
    button.selection:SetShown(active)
    button.accent:SetShown(active)
    label:SetTextColor(unpack(active and PANEL_COLORS.text or PANEL_COLORS.muted))
end

local function StyleSettingsButton(button)
    if not button:GetFontString() then
        local text = button:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        text:SetPoint("CENTER")
        button:SetFontString(text)
    end
    button:SetBackdrop(PANEL_BACKDROP)
    button:SetNormalFontObject(GameFontNormal)
    button:SetHighlightFontObject(GameFontHighlight)
    local function Refresh(self)
        local enabled = self:IsEnabled()
        if enabled and self.settingsPressed then self:SetBackdropColor(0.09, 0.065, 0.025, 1)
        elseif enabled and self.settingsHovered then self:SetBackdropColor(unpack(PANEL_COLORS.selected))
        else self:SetBackdropColor(unpack(PANEL_COLORS.control)) end
        if enabled and self.settingsHovered then self:SetBackdropBorderColor(unpack(PANEL_COLORS.edge))
        else self:SetBackdropBorderColor(unpack(PANEL_COLORS.controlBorder)) end
        self:SetAlpha(enabled and 1 or 0.45)
    end
    button:SetScript("OnEnter", function(self) self.settingsHovered = true; Refresh(self) end)
    button:SetScript("OnLeave", function(self) self.settingsHovered, self.settingsPressed = false, false; Refresh(self) end)
    button:SetScript("OnMouseDown", function(self) self.settingsPressed = true; Refresh(self) end)
    button:SetScript("OnMouseUp", function(self) self.settingsPressed = false; Refresh(self) end)
    button:SetScript("OnDisable", function(self) self.settingsPressed = false; Refresh(self) end)
    button:SetScript("OnEnable", Refresh)
    button:GetFontString():SetTextColor(unpack(PANEL_COLORS.text))
    Refresh(button)
end

local function StyleSettingsCheckbox(cb)
    cb:SetSize(24, 24)
    cb:SetNormalTexture("Interface\\BUTTONS\\WHITE8X8")
    cb:GetNormalTexture():SetVertexColor(0, 0, 0, 0)
    cb:GetNormalTexture():SetAllPoints(cb)
    cb:SetPushedTexture("Interface\\BUTTONS\\WHITE8X8")
    cb:GetPushedTexture():SetVertexColor(0.18, 0.13, 0.06, 1)
    cb:SetHighlightTexture("Interface\\BUTTONS\\WHITE8X8", "ADD")
    cb:GetHighlightTexture():SetVertexColor(0.5, 0.32, 0.09, 0.25)
    local background = CreateFrame("Frame", nil, cb, BACKDROP_TEMPLATE)
    background:SetAllPoints(cb)
    background:SetFrameLevel(math.max(0, cb:GetFrameLevel() - 1))
    background:SetBackdrop(PANEL_BACKDROP)
    background:SetBackdropColor(0.035, 0.030, 0.022, 1)
    background:SetBackdropBorderColor(0.42, 0.32, 0.15, 1)
    cb:SetCheckedTexture("Interface\\Buttons\\UI-CheckBox-Check")
    cb:GetCheckedTexture():SetVertexColor(1, 0.76, 0.30, 1)
    cb:SetDisabledCheckedTexture("Interface\\Buttons\\UI-CheckBox-Check-Disabled")
    cb.Text:ClearAllPoints()
    cb.Text:SetPoint("LEFT", cb, "RIGHT", 8, 0)
end

local function StyleSettingsScroll(scrollFrame)
    local bar = scrollFrame.ScrollBar
    if not bar then return end
    for _, texture in ipairs({ bar:GetRegions() }) do
        if texture.IsObjectType and texture:IsObjectType("Texture") then texture:SetAlpha(0) end
    end
    local hidden = {}
    local function HideArrow(button)
        if not button or hidden[button] or not button:IsObjectType("Button") then return end
        hidden[button] = true
        button:SetAlpha(0)
        button:EnableMouse(false)
        button:Hide()
        button:HookScript("OnShow", function(self) self:Hide() end)
    end
    HideArrow(bar.ScrollUpButton)
    HideArrow(bar.ScrollDownButton)
    for _, owner in ipairs({ bar, scrollFrame }) do
        for _, child in ipairs({ owner:GetChildren() }) do HideArrow(child) end
    end
    bar:ClearAllPoints()
    bar:SetPoint("TOPLEFT", scrollFrame, "TOPRIGHT", 6, -3)
    bar:SetPoint("BOTTOMLEFT", scrollFrame, "BOTTOMRIGHT", 6, 3)
    bar:SetWidth(8)
    local track = bar:CreateTexture(nil, "BACKGROUND")
    track:SetAllPoints(bar)
    track:SetColorTexture(0.11, 0.09, 0.06, 0.7)
    bar:SetThumbTexture("Interface\\BUTTONS\\WHITE8X8")
    bar:GetThumbTexture():SetSize(8, 28)
    bar:GetThumbTexture():SetVertexColor(0.72, 0.48, 0.17, 1)
end

iNIF.SettingsStyle = {
    Surface = StyleSettingsSurface,
    Button = StyleSettingsButton,
    Scroll = StyleSettingsScroll,
    Header = CreateWindowHeader,
    AppHeader = CreateAppHeader,
    Navigation = StylePanelNavigation,
    SetSelected = UpdatePanelNavigation,
}

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                            Helper Functions                                    │
-- ╰────────────────────────────────────────────────────────────────────────────────╯

-- Helper: Create section header
local function CreateSectionHeader(parent, text, yOffset)
    parent.settingsSection = text
    if parent.IndexSetting then parent:IndexSetting(text, yOffset) end
    local header = CreateFrame("Frame", nil, parent)
    header:SetHeight(24)
    header:SetPoint("TOPLEFT", parent, "TOPLEFT", 10, yOffset)
    header:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -10, yOffset)
    AddPanelRule(header, 0, 0)

    local label = header:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    label:SetPoint("LEFT", header, "LEFT", 8, 0)
    label:SetText(text)
    label:SetTextColor(unpack(PANEL_COLORS.category))

    return header, yOffset - 34
end

local function CheckboxDatabase(settingKey)
    if settingKey == "rollTracker" then return iNIFCharDB end
    return iNIFDB
end

-- Helper: Create checkbox
local function CreateSettingsCheckbox(parent, label, descText, yOffset, settingKey)
    if parent.IndexSetting then parent:IndexSetting(label, yOffset, descText) end
    local cb = CreateFrame("CheckButton", nil, parent, CHECKBOX_TEMPLATE)
    cb:SetPoint("TOPLEFT", parent, "TOPLEFT", 20, yOffset)
    if not cb.Text then
        cb.Text = cb:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        cb.Text:SetPoint("LEFT", cb, "RIGHT", 4, 0)
    end
    cb.Text:SetText(label)
    cb.Text:SetFontObject(GameFontHighlight)
    cb.Text:SetTextColor(0.96, 0.90, 0.78)
    StyleSettingsCheckbox(cb)
    cb.Text:SetPoint("RIGHT", parent, "RIGHT", -20, 0)
    cb.Text:SetJustifyH("LEFT")
    cb.Text:SetWordWrap(false)
    cb:SetChecked(CheckboxDatabase(settingKey)[settingKey])

    -- Register this checkbox for live updates
    table.insert(iNIF.CheckboxRegistry[settingKey], cb)

    cb:SetScript("OnClick", function(self)
        local checked = self:GetChecked() and true or false
        CheckboxDatabase(settingKey)[settingKey] = checked

        -- Don't show debug message for the debug checkbox itself (handled separately)
        if settingKey ~= "debug" then
            iNIF:DebugMsg(label .. " " .. (checked and (Colors.Green .. "enabled" .. Colors.Reset) or (Colors.Red .. "disabled" .. Colors.Reset)))
        end

        -- Update all other checkboxes for this setting
        UpdateAllCheckboxes(settingKey, checked)
    end)

    local desc
    local nextY = yOffset - 30
    if descText and descText ~= "" then
        desc = parent:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        desc:SetPoint("TOPLEFT", parent, "TOPLEFT", 52, nextY)
        desc:SetWidth(parent:GetWidth() - 72)
        desc:SetJustifyH("LEFT")
        desc:SetWordWrap(true)
        desc:SetText(descText)
        nextY = nextY - math.max(12, desc:GetStringHeight()) - 8
    end
    function cb:SetControlEnabled(enabled)
        if self:IsEnabled() == enabled then return end
        self:SetEnabled(enabled)
        self:SetAlpha(enabled and 1 or 0.4)
        if desc then desc:SetAlpha(enabled and 1 or 0.4) end
    end

    return cb, nextY
end

local function CreateDisabledCheckboxTip(checkbox, reason)
    local parent = checkbox:GetParent()
    local hover = CreateFrame("Frame", nil, parent)
    hover:SetPoint("TOPLEFT", checkbox, "TOPLEFT")
    hover:SetPoint("RIGHT", parent, "RIGHT", -20, 0)
    hover:SetHeight(24)
    hover:SetFrameLevel(checkbox:GetFrameLevel() + 1)
    hover:EnableMouse(true)
    hover:EnableMouseWheel(false)
    hover:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_CURSOR")
        GameTooltip:SetText(reason)
        GameTooltip:Show()
    end)
    local function HideTooltip(self)
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end
    hover:SetScript("OnLeave", HideTooltip)
    hover:SetScript("OnHide", HideTooltip)
    hover:Hide()
    return hover
end

-- Helper: Create info text
local function CreateInfoText(parent, text, yOffset, fontObj)
    local fs = parent:CreateFontString(nil, "OVERLAY", fontObj or "GameFontHighlight")
    fs:SetPoint("TOPLEFT", parent, "TOPLEFT", 25, yOffset)
    local width = parent:GetWidth()
    fs:SetWidth((width > 50 and width or parent:GetParent():GetWidth()) - 50)
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(true)
    fs:SetText(text)
    local height = fs:GetStringHeight()
    if height < 14 then height = 14 end
    return fs, yOffset - height - 4
end

local function SettingsText(value)
    return (value or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
end

local function CreateSettingsSearch(settingsFrame, closeButton, entries, selectResult)
    local search = CreateFrame("EditBox", nil, settingsFrame, BACKDROP_TEMPLATE)
    search:SetSize(290, 26)
    search:SetPoint("RIGHT", closeButton, "LEFT", -8, 0)
    StyleSettingsSurface(search)
    search:SetBackdropBorderColor(unpack(PANEL_COLORS.controlBorder))
    search:SetFontObject(ChatFontNormal)
    search:SetTextInsets(31, 28, 0, 0)
    search:SetAutoFocus(false)
    search:SetMaxLetters(80)
    local hint = search:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    hint:SetPoint("LEFT", search, "LEFT", 31, 0)
    hint:SetText(L["SettingsSearch"])
    local icon = search:CreateTexture(nil, "ARTWORK")
    icon:SetSize(15, 15)
    icon:SetPoint("LEFT", 9, 0)
    icon:SetTexture("Interface\\Icons\\INV_Misc_Spyglass_03")
    icon:SetDesaturated(true)
    icon:SetVertexColor(0.78, 0.66, 0.43)
    local clear = CreateFrame("Button", nil, search)
    clear:SetSize(22, 20)
    clear:SetPoint("RIGHT", -2, 0)
    local clearText = clear:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    clearText:SetPoint("CENTER")
    clearText:SetText("×")
    clear:Hide()

    local results = CreateFrame("Frame", nil, settingsFrame, BACKDROP_TEMPLATE)
    results:SetPoint("TOPLEFT", search, "BOTTOMLEFT", 0, -4)
    results:SetPoint("TOPRIGHT", closeButton, "BOTTOMRIGHT", 0, -4)
    results:SetFrameStrata("DIALOG")
    results:SetClampedToScreen(true)
    results:EnableMouse(true)
    results:EnableMouseWheel(true)
    StyleSettingsSurface(results, false, "raised")
    results:SetBackdropBorderColor(unpack(PANEL_COLORS.edge))
    results:Hide()

    local empty = results:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    empty:SetPoint("TOPLEFT", results, "TOPLEFT", 16, -15)
    empty:SetText(L["SettingsSearchEmpty"])
    local more = results:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    more:SetPoint("BOTTOMLEFT", results, "BOTTOMLEFT", 16, 7)
    more:SetText(L["SettingsSearchMore"])
    local rows, matches, first = {}, {}, 1
    local rowHeight, maxRows = 36, 7
    for index = 1, maxRows do
        local row = CreateFrame("Button", nil, results)
        local top = -6 - (index - 1) * rowHeight
        row:SetPoint("TOPLEFT", results, "TOPLEFT", 6, top)
        row:SetPoint("TOPRIGHT", results, "TOPRIGHT", -6, top)
        row:SetHeight(rowHeight)
        row:SetScript("OnClick", function(self) selectResult(self.entry) end)

        local hover = row:CreateTexture(nil, "HIGHLIGHT")
        hover:SetAllPoints(row)
        hover:SetColorTexture(1, 0.66, 0.24, 0.11)
        local rule = row:CreateTexture(nil, "BORDER")
        rule:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 10, 0)
        rule:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -10, 0)
        rule:SetHeight(1)
        rule:SetColorTexture(0.34, 0.27, 0.17, 0.5)

        row.label = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        row.label:SetPoint("TOPLEFT", row, "TOPLEFT", 10, -5)
        row.label:SetJustifyH("LEFT")
        row.label:SetWordWrap(false)
        row.label:SetTextColor(0.98, 0.93, 0.84)
        if index == 1 then
            local enter = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            enter:SetPoint("TOPRIGHT", row, "TOPRIGHT", -10, -5)
            enter:SetText(L["SettingsSearchEnter"])
            enter:SetTextColor(0.79, 0.64, 0.42)
            row.label:SetPoint("TOPRIGHT", enter, "TOPLEFT", -8, 0)
        else
            row.label:SetPoint("TOPRIGHT", row, "TOPRIGHT", -10, -5)
        end
        row.path = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        row.path:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 10, 5)
        row.path:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -10, 5)
        row.path:SetJustifyH("LEFT")
        row.path:SetWordWrap(false)
        row.path:SetTextColor(0.69, 0.62, 0.52)
        rows[index] = row
    end

    local function RefreshResults()
        local overflow = #matches > maxRows
        for index, row in ipairs(rows) do
            local entry = matches[first + index - 1]
            row.entry = entry
            row:SetShown(entry ~= nil)
            if entry then
                row.label:SetText(entry.label)
                row.path:SetText(entry.path)
            end
        end
        empty:SetShown(#matches == 0)
        more:SetShown(overflow)
        results:SetHeight(12 + rowHeight * math.max(1, math.min(maxRows, #matches)) + (overflow and 18 or 0))
    end
    local function CloseSearch()
        search:ClearFocus()
        search:SetText("")
        results:Hide()
    end
    clear:SetScript("OnClick", CloseSearch)
    search:SetScript("OnEditFocusGained", function(self) self:SetBackdropBorderColor(unpack(ORANGE)) end)
    search:SetScript("OnEditFocusLost", function(self) self:SetBackdropBorderColor(unpack(PANEL_COLORS.controlBorder)) end)
    search:SetScript("OnEscapePressed", CloseSearch)
    search:SetScript("OnEnterPressed", function()
        if matches[first] then selectResult(matches[first]) end
    end)
    search:SetScript("OnTextChanged", function(self)
        local query = self:GetText():lower():match("^%s*(.-)%s*$")
        clear:SetShown(self:GetText() ~= "")
        hint:SetShown(query == "")
        matches, first = {}, 1
        if query == "" then results:Hide(); return end
        local labelMatches, keywordMatches = {}, {}
        for _, entry in ipairs(entries) do
            local matched = true
            for word in query:gmatch("%S+") do
                if not entry.searchText:find(word, 1, true) then matched = false; break end
            end
            if matched then
                local list = entry.label:lower():find(query, 1, true) and labelMatches or keywordMatches
                list[#list + 1] = entry
            end
        end
        matches = labelMatches
        for _, entry in ipairs(keywordMatches) do matches[#matches + 1] = entry end
        RefreshResults()
        results:Show()
    end)
    results:SetScript("OnMouseWheel", function(_, delta)
        first = math.max(1, math.min(first - delta, #matches - maxRows + 1))
        RefreshResults()
    end)
    settingsFrame:HookScript("OnHide", CloseSearch)
    return CloseSearch
end

local function BuildQuickLootPage(page, contentWidth)
    local actions = {
        [1] = { label = L["QuickLootBtnNeed"], message = L["QuickLootActionNeed"], color = { 1, 0.56, 0.50 } },
        [2] = { label = L["QuickLootBtnGreed"], message = L["QuickLootActionGreed"], color = { 0.66, 0.86, 0.51 } },
        [0] = { label = L["QuickLootBtnPass"], message = L["QuickLootActionPass"], color = { 0.94, 0.80, 0.54 } },
        [3] = { label = L["QuickLootBtnToggle"], message = L["QuickLootActionToggle"], color = { 0.62, 0.80, 0.91 } },
    }
    local actionOrder = { 1, 2, 0, 3 }
    local boardWidth = contentWidth - 40
    local getItemInfo = C_Item and C_Item.GetItemInfo or GetItemInfo
    local checkedItemNames = {}
    local RefreshQuickLootList

    -- Name-only rules query the item cache on inspection, at most once per session.
    local function ResolveRuleLink(itemName)
        local link = iNIFCharDB.quickLootLinks[itemName]
        if link or not getItemInfo or checkedItemNames[itemName] then return link end
        checkedItemNames[itemName] = true
        local knownName, knownLink = getItemInfo(itemName)
        if iNIF.IsSafeValue(knownName) and knownName == itemName and iNIF.ParseQuickLootItemLink(knownLink) then
            iNIFCharDB.quickLootLinks[itemName] = knownLink
            return knownLink
        end
    end

    local function CreateActionButtons(parent, width, chooseAction)
        local gap = 6
        local buttonWidth = (width - gap * (#actionOrder - 1)) / #actionOrder
        local buttons = {}
        for index, id in ipairs(actionOrder) do
            local action = actions[id]
            local button = CreateFrame("Button", nil, parent, BACKDROP_TEMPLATE)
            button:SetSize(buttonWidth, 26)
            button:SetPoint("TOPLEFT", parent, "TOPLEFT", (index - 1) * (buttonWidth + gap), 0)
            StyleSettingsButton(button)
            button:SetText(action.label)
            button:GetFontString():SetTextColor(unpack(action.color))
            button:SetScript("OnClick", function() chooseAction(id) end)
            buttons[id] = button
        end
        return buttons
    end

    local _, y = CreateSectionHeader(page, L["QuickLootAddRule"], -10)
    page:IndexSetting(L["QuickLootItemNamePlaceholder"], y, L["QuickLootDesc"])

    local itemInput = CreateFrame("EditBox", nil, page, BACKDROP_TEMPLATE)
    itemInput:SetSize(boardWidth, 30)
    itemInput:SetPoint("TOPLEFT", page, "TOPLEFT", 20, y)
    StyleSettingsSurface(itemInput)
    itemInput:SetTextInsets(10, 10, 0, 0)
    itemInput:SetAutoFocus(false)
    itemInput:SetFontObject(GameFontHighlight)
    itemInput:SetMaxLetters(512)

    local placeholder = itemInput:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    placeholder:SetPoint("LEFT", itemInput, "LEFT", 10, 0)
    placeholder:SetText(L["QuickLootItemNamePlaceholder"])
    itemInput:SetScript("OnTextChanged", function(self) placeholder:SetShown(self:GetText() == "") end)
    itemInput:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    itemInput:SetScript("OnHide", function(self) self:ClearFocus() end)
    itemInput:SetScript("OnReceiveDrag", function(self)
        local kind, _, link = GetCursorInfo()
        if iNIF.IsSafeValue(kind) and kind == "item" and iNIF.ParseQuickLootItemLink(link) then
            self:SetText(link)
            ClearCursor()
        end
    end)

    local expandedItem
    local function AddRule(id)
        local text = strtrim(itemInput:GetText() or "")
        if text == "" then
            Print(L["QuickLootEmptyName"])
            return
        end
        local _, linkedName = iNIF.ParseQuickLootItemLink(text)
        if not linkedName and text:find("|", 1, true) then
            Print(L["QuickLootInvalidItemLink"])
            return
        end
        local itemName = linkedName or text
        if linkedName then
            local localName = getItemInfo and getItemInfo(text)
            if iNIF.IsSafeValue(localName) and type(localName) == "string" and localName ~= "" then
                itemName = localName
            end
            iNIFCharDB.quickLootLinks[itemName] = text
        end
        iNIFCharDB.quickLoot[itemName] = id
        Print(string.format(L["QuickLootAdded"], itemName, actions[id].message))
        itemInput:SetText("")
        itemInput:ClearFocus()
        expandedItem = nil
        RefreshQuickLootList()
    end

    local addActions = CreateFrame("Frame", nil, page)
    addActions:SetSize(boardWidth, 26)
    addActions:SetPoint("TOPLEFT", itemInput, "BOTTOMLEFT", 0, -7)
    CreateActionButtons(addActions, boardWidth, AddRule)
    itemInput:SetScript("OnEnterPressed", function() AddRule(2) end)

    _, y = CreateInfoText(page, L["QuickLootDesc"], y - 72, "GameFontHighlightSmall")
    local savedHeader
    savedHeader, y = CreateSectionHeader(page, L["QuickLootSavedRules"], y - 10)

    local count = savedHeader:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    count:SetPoint("RIGHT", savedHeader, "RIGHT", -10, 0)
    count:SetTextColor(0.88, 0.77, 0.58)

    local list = CreateFrame("Frame", nil, page, BACKDROP_TEMPLATE)
    list:SetSize(boardWidth, 252)
    list:SetPoint("TOPLEFT", page, "TOPLEFT", 20, y)
    StyleSettingsSurface(list)

    local itemColumn = list:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    itemColumn:SetPoint("TOPLEFT", list, "TOPLEFT", 12, -10)
    itemColumn:SetText(L["QuickLootItemColumn"])
    itemColumn:SetTextColor(0.78, 0.68, 0.52)

    local actionColumn = list:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    actionColumn:SetPoint("TOP", list, "TOPRIGHT", -114, -10)
    actionColumn:SetText(L["QuickLootActionColumn"])
    actionColumn:SetTextColor(0.78, 0.68, 0.52)

    local divider = list:CreateTexture(nil, "ARTWORK")
    divider:SetPoint("TOPLEFT", list, "TOPLEFT", 1, -28)
    divider:SetPoint("TOPRIGHT", list, "TOPRIGHT", -1, -28)
    divider:SetHeight(1)
    divider:SetColorTexture(0.32, 0.25, 0.14, 1)

    local scroll = CreateFrame("ScrollFrame", nil, list, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", list, "TOPLEFT", 1, -29)
    scroll:SetPoint("BOTTOMRIGHT", list, "BOTTOMRIGHT", -21, 1)
    StyleSettingsScroll(scroll)

    local rowsWidth = boardWidth - 22
    local rowHeight, editHeight = 36, 38
    local listContent = CreateFrame("Frame", nil, scroll)
    listContent:SetSize(rowsWidth, 1)
    scroll:SetScrollChild(listContent)

    local empty = list:CreateFontString(nil, "OVERLAY", "GameFontDisable")
    empty:SetPoint("CENTER", list, "CENTER", 0, -14)
    empty:SetText(L["QuickLootNoRules"])

    local editActions = CreateFrame("Frame", nil, listContent)
    editActions:SetSize(rowsWidth - 24, 26)
    editActions:Hide()
    local editButtons = CreateActionButtons(editActions, rowsWidth - 24, function(id)
        if not expandedItem or iNIFCharDB.quickLoot[expandedItem] == nil then return end
        iNIFCharDB.quickLoot[expandedItem] = id
        expandedItem = nil
        RefreshQuickLootList()
    end)

    local rows = {}
    local function HideItemTooltip(button)
        if GameTooltip:IsOwned(button) then GameTooltip:Hide() end
    end

    local function SetRuleItemLink(row, link)
        local button = row.itemButton
        if button.itemLink ~= link then
            HideItemTooltip(button)
            button.itemLink = link
            button.itemPayload = iNIF.ParseQuickLootItemLink(link)
        end
        row.nameText:SetText(button.itemPayload and link or row.itemName)
    end

    local function CreateRuleRow()
        local row = CreateFrame("Frame", nil, listContent)
        row:SetSize(rowsWidth, rowHeight)

        local shade = row:CreateTexture(nil, "BACKGROUND")
        shade:SetAllPoints(row)
        shade:SetColorTexture(1, 0.80, 0.48, 0.045)
        row.shade = shade

        local line = row:CreateTexture(nil, "ARTWORK")
        line:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 10, 0)
        line:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -10, 0)
        line:SetHeight(1)
        line:SetColorTexture(0.32, 0.25, 0.14, 0.50)

        local remove = CreateFrame("Button", nil, row, BACKDROP_TEMPLATE)
        remove:SetSize(24, 24)
        remove:SetPoint("RIGHT", row, "RIGHT", -4, 0)
        StyleSettingsButton(remove)
        remove:SetText(L["QuickLootRemove"])
        remove:GetFontString():SetTextColor(0.87, 0.65, 0.49)
        remove:HookScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(L["QuickLootRemoveRule"])
            GameTooltip:Show()
        end)
        remove:HookScript("OnLeave", function(self)
            if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
        end)
        remove:SetScript("OnClick", function(self)
            if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
            local itemName = row.itemName
            iNIFCharDB.quickLoot[itemName] = nil
            iNIFCharDB.quickLootLinks[itemName] = nil
            Print(string.format(L["QuickLootRemoved"], itemName))
            RefreshQuickLootList()
        end)

        local actionButton = CreateFrame("Button", nil, row, BACKDROP_TEMPLATE)
        actionButton:SetSize(118, 24)
        actionButton:SetPoint("RIGHT", remove, "LEFT", -6, 0)
        StyleSettingsButton(actionButton)
        actionButton:GetFontString():SetPoint("CENTER", actionButton, "CENTER", -7, 0)
        local arrow = actionButton:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        arrow:SetPoint("RIGHT", actionButton, "RIGHT", -8, 0)
        arrow:SetTextColor(0.82, 0.66, 0.37)
        actionButton:SetScript("OnClick", function()
            if expandedItem == row.itemName then expandedItem = nil
            else expandedItem = row.itemName end
            RefreshQuickLootList()
        end)
        row.actionButton, row.arrow = actionButton, arrow

        local itemButton = CreateFrame("Button", nil, row)
        itemButton:SetPoint("TOPLEFT", row, "TOPLEFT", 11, 0)
        itemButton:SetPoint("BOTTOMRIGHT", actionButton, "LEFT", -10, -rowHeight / 2)
        itemButton:SetScript("OnEnter", function(self)
            if not self.itemPayload then SetRuleItemLink(row, ResolveRuleLink(row.itemName)) end
            if not self.itemPayload then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetHyperlink(self.itemPayload)
            GameTooltip:Show()
        end)
        itemButton:SetScript("OnLeave", HideItemTooltip)
        itemButton:SetScript("OnHide", HideItemTooltip)
        itemButton:SetScript("OnClick", function(self, button)
            if not self.itemPayload then SetRuleItemLink(row, ResolveRuleLink(row.itemName)) end
            if self.itemPayload then SetItemRef(self.itemPayload, self.itemLink, button, DEFAULT_CHAT_FRAME) end
        end)
        row.itemButton = itemButton

        local name = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        name:SetPoint("LEFT", itemButton, "LEFT")
        name:SetPoint("RIGHT", itemButton, "RIGHT")
        name:SetJustifyH("LEFT")
        name:SetWordWrap(false)
        row.nameText = name
        return row
    end

    RefreshQuickLootList = function()
        if not iNIFCharDB.quickLoot then iNIFCharDB.quickLoot = {} end
        local names = {}
        for itemName in pairs(iNIFCharDB.quickLoot) do
            names[#names + 1] = itemName
        end
        table.sort(names)
        count:SetText(tostring(#names))
        empty:SetShown(#names == 0)

        local offset, editBottom = 0, nil
        for index, itemName in ipairs(names) do
            local row = rows[index]
            if not row then
                row = CreateRuleRow()
                rows[index] = row
            end
            local action = actions[iNIFCharDB.quickLoot[itemName]] or actions[0]
            local expanded = itemName == expandedItem
            row.itemName = itemName
            row:SetPoint("TOPLEFT", listContent, "TOPLEFT", 0, -offset)
            SetRuleItemLink(row, iNIFCharDB.quickLootLinks[itemName])
            row.actionButton:SetText(action.label)
            row.actionButton:GetFontString():SetTextColor(unpack(action.color))
            row.arrow:SetText(expanded and "^" or "v")
            row.shade:SetShown(expanded or index % 2 == 0)
            row:Show()
            offset = offset + rowHeight

            if expanded then
                editActions:SetPoint("TOPLEFT", listContent, "TOPLEFT", 12, -offset - 4)
                for id, button in pairs(editButtons) do
                    button:SetEnabled(id ~= iNIFCharDB.quickLoot[itemName])
                end
                offset = offset + editHeight
                editBottom = offset
            end
        end
        for index = #names + 1, #rows do
            rows[index]:Hide()
        end

        if not editBottom then expandedItem = nil end
        editActions:SetShown(editBottom ~= nil)
        listContent:SetHeight(math.max(1, offset))
        scroll:UpdateScrollChildRect()
        local viewportHeight = scroll:GetHeight()
        local scrollOffset = math.min(scroll:GetVerticalScroll(), math.max(0, offset - viewportHeight))
        if editBottom then
            local editTop = editBottom - rowHeight - editHeight
            scrollOffset = math.min(editTop, math.max(scrollOffset, editBottom - viewportHeight))
        end
        scroll:SetVerticalScroll(scrollOffset)
    end

    page:SetScript("OnShow", RefreshQuickLootList)
    page:SetScript("OnHide", function()
        if expandedItem then
            expandedItem = nil
            RefreshQuickLootList()
        end
    end)
    iNIF.RefreshQuickLootList = RefreshQuickLootList
    page:SetHeight(-y + list:GetHeight() + 16)
end

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                            Options Panel                                       │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
local function CreateSettingsNavigation(sidebar, groups, pageTitles, onSelect)
    StyleSettingsSurface(sidebar, false, "sidebar")
    local scroll = CreateFrame("ScrollFrame", nil, sidebar, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", sidebar, "TOPLEFT", 3, -4)
    scroll:SetPoint("BOTTOMRIGHT", sidebar, "BOTTOMRIGHT", -17, 4)
    StyleSettingsScroll(scroll)
    local content = CreateFrame("Frame", nil, scroll)
    local width = sidebar:GetWidth() - 20
    content:SetSize(width, 1)
    scroll:SetScrollChild(content)

    local function UpdateScroll(offset)
        local maximum = math.max(0, content:GetHeight() - scroll:GetHeight())
        scroll:SetVerticalScroll(math.max(0, math.min(offset, maximum)))
        scroll:EnableMouseWheel(maximum > 0)
        if scroll.ScrollBar then scroll.ScrollBar:SetShown(maximum > 0) end
    end
    scroll:SetScript("OnMouseWheel", function(self, delta)
        UpdateScroll(self:GetVerticalScroll() - delta * 30)
    end)
    scroll:HookScript("OnSizeChanged", function(self) UpdateScroll(self:GetVerticalScroll()) end)

    local buttons, pageGroups = {}, {}
    local active
    local function Layout(revealActive)
        local y = -8
        local activeTop, activeBottom
        for _, group in ipairs(groups) do
            local header = group.header
            local selectedGroup = group == pageGroups[active]
            local color = selectedGroup and ORANGE or PANEL_COLORS.category
            header:SetPoint("TOPLEFT", content, "TOPLEFT", 3, y)
            header.label:SetTextColor(unpack(color))
            local x1, y1, x2, y2, x3, y3
            if group.collapsed then
                x1, y1, x2, y2, x3, y3 = -11, 3, -8, 0, -11, -3
            else
                x1, y1, x2, y2, x3, y3 = -13, 2, -10, -1, -7, 2
            end
            header.chevronStart:SetColorTexture(unpack(color))
            header.chevronStart:SetStartPoint("RIGHT", header, x1, y1)
            header.chevronStart:SetEndPoint("RIGHT", header, x2, y2)
            header.chevronEnd:SetColorTexture(unpack(color))
            header.chevronEnd:SetStartPoint("RIGHT", header, x2, y2)
            header.chevronEnd:SetEndPoint("RIGHT", header, x3, y3)
            y = y - header:GetHeight() - 3

            for _, index in ipairs(group.pages) do
                local button = buttons[index]
                local selected = index == active
                UpdatePanelNavigation(button, button.text, selected)
                button:SetShown(not group.collapsed)
                if not group.collapsed then
                    button:SetPoint("TOPLEFT", content, "TOPLEFT", 3, y)
                    if selected and revealActive then
                        activeTop, activeBottom = -y, -y + button:GetHeight()
                    end
                    y = y - button:GetHeight() - 1
                end
            end
            y = y - 4
        end
        content:SetHeight(-y)
        scroll:UpdateScrollChildRect()
        local offset = scroll:GetVerticalScroll()
        if activeTop and activeTop < offset then
            offset = activeTop
        elseif activeBottom and activeBottom > offset + scroll:GetHeight() then
            offset = activeBottom - scroll:GetHeight()
        end
        UpdateScroll(offset)
    end

    for _, group in ipairs(groups) do
        local header = CreateFrame("Button", nil, content)
        header:SetSize(width - 6, 22)
        group.header = header

        header.label = header:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        header.label:SetPoint("LEFT", header, "LEFT", 8, 1)
        header.label:SetPoint("RIGHT", header, "RIGHT", -22, 1)
        header.label:SetJustifyH("LEFT")
        header.label:SetWordWrap(false)
        header.label:SetText(group.title)

        AddPanelRule(header, 7, 0)
        header.chevronStart = header:CreateLine(nil, "ARTWORK")
        header.chevronEnd = header:CreateLine(nil, "ARTWORK")
        header.chevronStart:SetThickness(1.5)
        header.chevronEnd:SetThickness(1.5)
        local hover = header:CreateTexture(nil, "HIGHLIGHT")
        hover:SetAllPoints(header)
        hover:SetColorTexture(0.66, 0.48, 0.27, 0.13)
        header:SetScript("OnClick", function()
            group.collapsed = not group.collapsed
            Layout()
        end)

        for _, index in ipairs(group.pages) do
            local button = CreateFrame("Button", nil, content)
            button:SetSize(width - 6, 24)
            StylePanelNavigation(button)
            button.text = button:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            button.text:SetPoint("LEFT", button, "LEFT", 11, 0)
            button.text:SetPoint("RIGHT", button, "RIGHT", -8, 0)
            button.text:SetJustifyH("LEFT")
            button.text:SetWordWrap(false)
            button.text:SetText(pageTitles(index))
            button:SetScript("OnClick", function() onSelect(index) end)
            buttons[index], pageGroups[index] = button, group
        end
    end

    local function SelectPage(index)
        active = index
        local group = pageGroups[index]
        if group then group.collapsed = false end
        Layout(true)
    end
    return SelectPage, buttons
end

function iNIF.CreateOptionsPanel()
    if iNIF.SettingsFrame then return end
    -- Keep the window named so Escape closes it through UISpecialFrames.
    local settingsFrame = CreateFrame("Frame", "iNIFSettingsFrame", UIParent, BACKDROP_TEMPLATE)
    settingsFrame:SetSize(820, 580)
    settingsFrame:SetPoint("CENTER", UIParent, "CENTER")
    StyleSettingsSurface(settingsFrame)
    settingsFrame:Hide()
    settingsFrame:EnableMouse(true)
    settingsFrame:SetMovable(true)
    settingsFrame:SetFrameStrata("HIGH")
    settingsFrame:SetClampedToScreen(true)

    -- ESC closes the frame
    table.insert(UISpecialFrames, "iNIFSettingsFrame")

    -- Drag
    settingsFrame:RegisterForDrag("LeftButton", "RightButton")
    settingsFrame:SetScript("OnDragStart", function(self) self:StartMoving() end)
    settingsFrame:SetScript("OnDragStop", function(self) self:StopMovingOrSizing(); self:SetUserPlaced(true) end)

    local _, closeButton = CreateAppHeader(settingsFrame, (L["SettingsLabel"] or "Settings") .. " · v" .. Version)

    local sidebarWidth = 160
    local sidebar = CreateFrame("Frame", nil, settingsFrame, BACKDROP_TEMPLATE)
    sidebar:SetWidth(sidebarWidth)
    sidebar:SetPoint("TOPLEFT", settingsFrame, "TOPLEFT", 10, -68)
    sidebar:SetPoint("BOTTOMLEFT", settingsFrame, "BOTTOMLEFT", 10, 14)

    -- Content area
    local contentArea = CreateFrame("Frame", nil, settingsFrame, BACKDROP_TEMPLATE)
    contentArea:SetPoint("TOPLEFT", sidebar, "TOPRIGHT", 10, 0)
    contentArea:SetPoint("BOTTOMRIGHT", settingsFrame, "BOTTOMRIGHT", -10, 14)
    StyleSettingsSurface(contentArea, false, "content")

    local pageHeader = CreateFrame("Frame", nil, contentArea)
    pageHeader:SetPoint("TOPLEFT", contentArea, "TOPLEFT", 1, -1)
    pageHeader:SetPoint("TOPRIGHT", contentArea, "TOPRIGHT", -1, -1)
    pageHeader:SetHeight(46)
    pageHeader.title = pageHeader:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
    pageHeader.title:SetPoint("TOPLEFT", pageHeader, "TOPLEFT", 15, -7)
    pageHeader.title:SetTextColor(unpack(PANEL_COLORS.text))
    pageHeader.subtitle = pageHeader:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    pageHeader.subtitle:SetPoint("TOPLEFT", pageHeader, "TOPLEFT", 15, -29)
    pageHeader.subtitle:SetPoint("TOPRIGHT", pageHeader, "TOPRIGHT", -15, -29)
    pageHeader.subtitle:SetJustifyH("LEFT")
    pageHeader.subtitle:SetWordWrap(true)
    pageHeader.subtitle:SetTextColor(unpack(PANEL_COLORS.muted))
    AddPanelRule(pageHeader, 15, 1)
    local pageInfo = {
        { title = L["Tab1General"], summary = L["SettingsGeneralSummary"] },
        { title = L["Tab2QuickLoot"], summary = L["SettingsQuickLootSummary"] },
        { title = L["Tab3Enchanter"], summary = L["SettingsEnchanterSummary"] },
        { title = L["Tab4About"], summary = L["SettingsAboutSummary"] },
        { title = L["TabIWRPromo"], summary = L["SettingsCompanionSummary"] },
        { title = L["TabIRCPromo"], summary = L["SettingsCompanionSummary"] },
        { title = L["TabISTPromo"], summary = L["SettingsCompanionSummary"] },
        { title = L["SettingsTabAlerts"], summary = L["SettingsAlertsSummary"] },
        { title = SettingsText(L["SectionChatOutput"]), summary = L["SettingsChatOutputSummary"] },
    }
    local groups = {
        { title = L["SettingsSidebarSetup"], pages = { 1, 2, 3 } },
        { title = L["SettingsSidebarInterface"], pages = { 8, 9 } },
        { title = L["SettingsSidebarAddon"], pages = { 4 } },
        { title = SettingsText(L["SidebarHeaderOtherAddons"]), pages = { 5, 6, 7 }, collapsed = true },
    }
    local searchEntries = {}
    local contentWidth = 592
    local function CreateTabContent(index)
        local page = pageInfo[index]
        local container = CreateFrame("Frame", nil, contentArea)
        container:SetPoint("TOPLEFT", pageHeader, "BOTTOMLEFT", 4, -4)
        container:SetPoint("BOTTOMRIGHT", contentArea, "BOTTOMRIGHT", -5, 5)
        container:Hide()
        page.container = container

        local scroll = CreateFrame("ScrollFrame", nil, container, "UIPanelScrollFrameTemplate")
        scroll:SetPoint("TOPLEFT", container, "TOPLEFT")
        scroll:SetPoint("BOTTOMRIGHT", container, "BOTTOMRIGHT", -22, 0)
        StyleSettingsScroll(scroll)
        page.scroll = scroll

        local child = CreateFrame("Frame", nil, scroll)
        child:SetSize(contentWidth, 1)
        scroll:SetScrollChild(child)
        page.content = child
        function child:IndexSetting(label, y, description)
            local name, heading = SettingsText(label), SettingsText(self.settingsSection)
            local path = page.title
            if heading ~= "" and heading ~= name and heading ~= path then path = path .. " / " .. heading end
            searchEntries[#searchEntries + 1] = {
                label = name, path = path, index = index, y = -y,
                searchText = (name .. " " .. path .. " " .. SettingsText(description)):lower(),
            }
        end

        scroll:EnableMouseWheel(true)
        scroll:SetScript("OnMouseWheel", function(self, delta)
            local maxScroll = math.max(0, child:GetHeight() - self:GetHeight())
            self:SetVerticalScroll(math.max(0, math.min(maxScroll, self:GetVerticalScroll() - delta * 30)))
        end)
        return child
    end

    local generalContent = CreateTabContent(1)
    local quickLootContent = CreateTabContent(2)
    local enchanterContent = CreateTabContent(3)
    local aboutContent = CreateTabContent(4)
    local iWRContent = CreateTabContent(5)
    local iRCContent = CreateTabContent(6)
    local iSTContent = CreateTabContent(7)
    local alertsContent = CreateTabContent(8)
    local chatContent = CreateTabContent(9)

    local activeIndex = 1
    local closeSearch
    local selectNavigationPage, sidebarButtons
    local function ShowTab(index)
        local page = pageInfo[index]
        if not page then return end
        activeIndex = index
        selectNavigationPage(index)
        if closeSearch then closeSearch() end
        pageHeader.title:SetText(sidebarButtons[index].text:GetText())
        pageHeader.subtitle:SetText(page.summary)
        pageHeader:SetHeight(math.max(46, 34 + pageHeader.subtitle:GetStringHeight()))
        for i, entry in ipairs(pageInfo) do
            entry.container:SetShown(i == index)
        end
    end
    -- The QuickLoot slash command opens the second page.
    iNIF.ShowTab = ShowTab

    selectNavigationPage, sidebarButtons = CreateSettingsNavigation(sidebar, groups, function(index)
        return pageInfo[index].title
    end, ShowTab)

    local searchMarker
    closeSearch = CreateSettingsSearch(settingsFrame, closeButton, searchEntries, function(entry)
        if not entry then return end
        ShowTab(entry.index)
        local page = pageInfo[entry.index]
        local child, scroll = page.content, page.scroll
        local maxScroll = math.max(0, child:GetHeight() - scroll:GetHeight())
        scroll:SetVerticalScroll(math.max(0, math.min(entry.y - 8, maxScroll)))
        if searchMarker then searchMarker:Hide() end
        if not child.searchMarker then
            child.searchMarker = child:CreateTexture(nil, "BACKGROUND")
            child.searchMarker:SetColorTexture(1, 0.59, 0.09, 0.14)
            child.searchMarker:SetHeight(26)
        end
        local marker = child.searchMarker
        searchMarker = marker
        marker:ClearAllPoints()
        marker:SetPoint("TOPLEFT", child, "TOPLEFT", 10, -entry.y + 2)
        marker:SetPoint("TOPRIGHT", child, "TOPRIGHT", -10, -entry.y + 2)
        marker:Show()
        local revision = (marker.revision or 0) + 1
        marker.revision = revision
        C_Timer.After(2, function()
            if marker.revision == revision then marker:Hide() end
        end)
    end)
    ShowTab(1)

    local checkboxRefs = {}
    local function AddCheckbox(content, labelKey, descKey, y, setting)
        local checkbox, nextY = CreateSettingsCheckbox(content, L[labelKey], L[descKey], y, setting)
        checkboxRefs[setting] = checkbox
        return checkbox, nextY
    end

    local _, y = CreateSectionHeader(generalContent, L["SettingsSectionAddon"], -10)
    _, y = AddCheckbox(generalContent, "SettingsEnableAddon", "SettingsEnableAddonDesc", y, "enabled")

    _, y = CreateSectionHeader(generalContent, L["SettingsSectionLootDisplay"], y - 6)
    _, y = AddCheckbox(generalContent, "SettingsHideLootFrame", "SettingsHideLootFrameDesc", y, "hideLootFrame")
    _, y = AddCheckbox(generalContent, "SettingsHideMonitor", "SettingsHideMonitorDesc", y, "hideMonitorWindow")
    local showRollCounts
    showRollCounts, y = AddCheckbox(generalContent, "SettingsShowRollCounts", "SettingsShowRollCountsDesc", y, "showRollCounts")
    showRollCounts:HookScript("OnClick", iNIF.RefreshRollCountLabels)

    _, y = CreateSectionHeader(generalContent, L["SettingsSectionRollTracker"], y - 6)
    local trackRolls
    trackRolls, y = AddCheckbox(generalContent, "SettingsRollTracker", "SettingsRollTrackerDesc", y, "rollTracker")
    trackRolls:HookScript("OnClick", iNIF.UpdateDungeonRollRun)
    local trackerButton = CreateFrame("Button", nil, generalContent, BACKDROP_TEMPLATE)
    trackerButton:SetSize(188, 28)
    trackerButton:SetPoint("TOPLEFT", generalContent, "TOPLEFT", 20, y)
    StyleSettingsButton(trackerButton)
    trackerButton:SetText(L["RollTrackerShowButton"])
    trackerButton:SetScript("OnClick", function() iNIF.ToggleRollTracker() end)
    generalContent:IndexSetting(L["RollTrackerShowButton"], y)
    generalContent:SetHeight(-y + 48)

    _, y = CreateSectionHeader(alertsContent, L["SettingsSectionNotifications"], -10)
    _, y = AddCheckbox(alertsContent, "SettingsShowNotifications", "SettingsShowNotificationsDesc", y, "showNotifications")
    _, y = AddCheckbox(alertsContent, "SettingsPartyAnnounce", "SettingsPartyAnnounceDesc", y, "partyMessages")
    _, y = CreateSectionHeader(alertsContent, L["SettingsSectionNinjaDetection"], y - 6)
    local ninja, ninjaAnnounce
    ninja, y = AddCheckbox(alertsContent, "SettingsNinjaDetection", "SettingsNinjaDetectionDesc", y, "ninjaDetection")
    ninjaAnnounce, y = AddCheckbox(alertsContent, "SettingsNinjaAnnounce", "SettingsNinjaAnnounceDesc", y, "ninjaAnnounce")
    alertsContent:SetHeight(-y + 16)
    local ninjaDisabled = CreateDisabledCheckboxTip(ninjaAnnounce, L["SettingsNinjaAnnounceDisabled"])
    local function RefreshNinjaAlert()
        local enabled = not not iNIFDB.ninjaDetection
        ninjaAnnounce:SetControlEnabled(enabled)
        ninjaDisabled:SetShown(not enabled)
    end
    ninja:HookScript("OnClick", RefreshNinjaAlert)
    RefreshNinjaAlert()

    _, y = CreateSectionHeader(chatContent, L["SettingsSectionChatWindows"], -10)
    if not iNIFDB.ChatFrames then iNIFDB.ChatFrames = {} end
    local skipTabs = { [_G.COMBAT_LOG or "Combat Log"] = true, [_G.VOICE or "Voice"] = true }
    for index = 1, NUM_CHAT_WINDOWS do
        local name = GetChatWindowInfo(index)
        if index == 1 and (not name or name == "") then name = _G.GENERAL or "General" end
        if name and name ~= "" and (index == 1 or not skipTabs[name]) then
            local cb = CreateFrame("CheckButton", nil, chatContent, CHECKBOX_TEMPLATE)
            cb:SetPoint("TOPLEFT", chatContent, "TOPLEFT", 20, y)
            if not cb.Text then cb.Text = cb:CreateFontString(nil, "OVERLAY", "GameFontHighlight") end
            StyleSettingsCheckbox(cb)
            cb.Text:SetText(index == 1 and name .. " " .. L["ChatFrameAlwaysOn"] or name)
            cb.Text:SetTextColor(0.96, 0.90, 0.78)
            cb:SetChecked(index == 1 or iNIFDB.ChatFrames[index] == true)
            if index == 1 then
                cb:Disable()
                cb:SetAlpha(0.55)
            else
                cb:SetScript("OnClick", function(self)
                    iNIFDB.ChatFrames[index] = self:GetChecked() and true or false
                end)
            end
            chatContent:IndexSetting(name, y)
            y = y - 32
        end
    end
    chatContent:SetHeight(-y + 16)

    -- ╭────────────────────────────────────────────────────────────────────────────╮
    -- │                        QuickLoot Tab Content                               │
    -- ╰────────────────────────────────────────────────────────────────────────────╯
    BuildQuickLootPage(quickLootContent, contentWidth)

    -- ╭────────────────────────────────────────────────────────────────────────────╮
    -- │                        Enchanter Tab Content                               │
    -- ╰────────────────────────────────────────────────────────────────────────────╯
    y = -10

    -- ── Enchanter Mode Settings ──
    _, y = CreateSectionHeader(enchanterContent, L["SettingsSectionEnchanterMode"], y)

    local cbEnchanter
    cbEnchanter, y = AddCheckbox(enchanterContent, "SettingsEnchanterMode", "SettingsEnchanterModeDesc", y, "enchanterMode")

    -- Override OnClick: block toggle during active rolls
    cbEnchanter:SetScript("OnClick", function(self)
        if HasActiveRolls() then
            self:SetChecked(iNIFDB.enchanterMode)
            Print(L["EnchanterModeActiveRoll"])
            return
        end
        local checked = self:GetChecked() and true or false
        iNIFDB.enchanterMode = checked
        iNIF:DebugMsg(L["SettingsEnchanterMode"] .. " " .. (checked and (Colors.Green .. "enabled" .. Colors.Reset) or (Colors.Red .. "disabled" .. Colors.Reset)))
        UpdateAllCheckboxes("enchanterMode", checked)
    end)

    local enchanterDisabled = CreateDisabledCheckboxTip(cbEnchanter, L["SettingsEnchanterUnavailable"])
    local enchanterTicker
    local function UpdateEnchanterCheckboxState()
        local hasRolls = HasActiveRolls()
        cbEnchanter:SetControlEnabled(not hasRolls)
        enchanterDisabled:SetShown(hasRolls)
    end

    pageInfo[3].container:HookScript("OnShow", function()
        UpdateEnchanterCheckboxState()
        if not enchanterTicker then
            enchanterTicker = C_Timer.NewTicker(0.5, UpdateEnchanterCheckboxState)
        end
    end)
    pageInfo[3].container:HookScript("OnHide", function()
        if enchanterTicker then
            enchanterTicker:Cancel()
            enchanterTicker = nil
        end
    end)

    _, y = AddCheckbox(enchanterContent, "SettingsAnnounceDE", "SettingsAnnounceDEDesc", y, "enchanterAnnounceDE")
    _, y = AddCheckbox(enchanterContent, "SettingsAnnounceResults", "SettingsAnnounceResultsDesc", y, "enchanterAnnounceResults")

    -- ── Disenchant History ──
    y = y - 10
    _, y = CreateSectionHeader(enchanterContent, L["SettingsSectionEnchanterHistory"] or "Disenchant History", y)

    -- History list container
    local deHistoryBorder = CreateFrame("Frame", nil, enchanterContent, BACKDROP_TEMPLATE)
    deHistoryBorder:SetPoint("TOPLEFT", enchanterContent, "TOPLEFT", 20, y)
    deHistoryBorder:SetPoint("TOPRIGHT", enchanterContent, "TOPRIGHT", -20, y)
    deHistoryBorder:SetHeight(150)
    StyleSettingsSurface(deHistoryBorder)

    local deHistoryScroll = CreateFrame("ScrollFrame", nil, deHistoryBorder, "UIPanelScrollFrameTemplate")
    deHistoryScroll:SetPoint("TOPLEFT", deHistoryBorder, "TOPLEFT", 4, -4)
    deHistoryScroll:SetPoint("BOTTOMRIGHT", deHistoryBorder, "BOTTOMRIGHT", -24, 4)
    StyleSettingsScroll(deHistoryScroll)

    local deHistoryChild = CreateFrame("Frame", nil, deHistoryScroll)
    deHistoryChild:SetWidth(contentWidth - 68)
    deHistoryChild:SetHeight(1)
    deHistoryScroll:SetScrollChild(deHistoryChild)

    local deHistoryEmpty = deHistoryChild:CreateFontString(nil, "OVERLAY", "GameFontDisable")
    deHistoryEmpty:SetPoint("TOP", deHistoryChild, "TOP", 0, -20)
    deHistoryEmpty:SetText(L["EnchanterHistoryEmpty"] or "No disenchants recorded this session.")

    -- Refresh disenchant history display
    local function RefreshEnchanterHistory()
        local children = {deHistoryChild:GetChildren()}
        for _, child in ipairs(children) do
            child:Hide()
            child:SetParent(nil)
        end

        if not iNIF.enchanterHistory or #iNIF.enchanterHistory == 0 then
            deHistoryEmpty:Show()
            deHistoryChild:SetHeight(60)
            return
        end
        deHistoryEmpty:Hide()

        local rowY = 0
        -- Show newest first
        for i = #iNIF.enchanterHistory, 1, -1 do
            local entry = iNIF.enchanterHistory[i]
            local row = CreateFrame("Frame", nil, deHistoryChild)
            row:SetPoint("TOPLEFT", deHistoryChild, "TOPLEFT", 0, -rowY)
            row:SetPoint("TOPRIGHT", deHistoryChild, "TOPRIGHT", 0, -rowY)

            local text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            text:SetPoint("LEFT", row, "LEFT", 8, 0)
            text:SetWidth(deHistoryChild:GetWidth() - 16)
            text:SetJustifyH("LEFT")
            text:SetWordWrap(true)

            local matStr = ""
            if entry.mats then
                for _, mat in ipairs(entry.mats) do
                    if matStr ~= "" then matStr = matStr .. ", " end
                    matStr = matStr .. mat.count .. "x " .. (mat.matLink or "?")
                end
            end
            text:SetText((entry.itemLink or "?") .. " → " .. (matStr ~= "" and matStr or "..."))

            local height = math.max(26, text:GetStringHeight() + 8)
            row:SetHeight(height)
            rowY = rowY + height
        end
        deHistoryChild:SetHeight(math.max(rowY, 60))
    end

    iNIF.RefreshEnchanterHistory = RefreshEnchanterHistory

    y = y - 160

    -- Clear History button
    local btnClearHistory = CreateFrame("Button", nil, enchanterContent, BACKDROP_TEMPLATE)
    btnClearHistory:SetSize(168, 28)
    btnClearHistory:SetPoint("TOPLEFT", enchanterContent, "TOPLEFT", 20, y)
    StyleSettingsButton(btnClearHistory)
    btnClearHistory:SetText(L["EnchanterClearHistoryButton"] or "Clear History")
    btnClearHistory:SetScript("OnClick", function()
        wipe(iNIF.enchanterHistory)
        wipe(iNIF.enchanterMatTotals)
        RefreshEnchanterHistory()
        Print(L["EnchanterHistoryCleared"] or "Disenchant history cleared.")
    end)
    enchanterContent:IndexSetting(L["EnchanterClearHistoryButton"], y)

    -- Open Split Window button
    local btnSplit = CreateFrame("Button", nil, enchanterContent, BACKDROP_TEMPLATE)
    btnSplit:SetSize(194, 28)
    btnSplit:SetPoint("LEFT", btnClearHistory, "RIGHT", 8, 0)
    StyleSettingsButton(btnSplit)
    btnSplit:SetText(L["EnchanterSplitButton"] or "Open Split Window")
    btnSplit:SetScript("OnClick", function()
        if iNIF.ToggleSplitWindow then iNIF.ToggleSplitWindow() end
    end)
    enchanterContent:IndexSetting(L["EnchanterSplitButton"], y)

    enchanterContent:SetHeight(-y + 48)

    -- ╭────────────────────────────────────────────────────────────────────────────╮
    -- │                          About Tab Content                                 │
    -- ╰────────────────────────────────────────────────────────────────────────────╯
    _, y = CreateSectionHeader(aboutContent, L["SettingsSectionAbout"], -10)
    y = y - 20

    -- Icon
    local iconTexture = aboutContent:CreateTexture(nil, "ARTWORK")
    iconTexture:SetTexture(ICON_PATH)
    iconTexture:SetSize(64, 64)
    iconTexture:SetPoint("TOP", aboutContent, "TOP", 0, y)
    y = y - 70

    local aboutTitle = aboutContent:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    aboutTitle:SetPoint("TOP", aboutContent, "TOP", 0, y)
    aboutTitle:SetText(Colors.iNIF .. Title .. Colors.Reset .. " " .. Colors.Green .. "v" .. Version .. Colors.Reset)
    y = y - 20

    local aboutAuthor = aboutContent:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    aboutAuthor:SetPoint("TOP", aboutContent, "TOP", 0, y)
    aboutAuthor:SetText(L["AboutCreatedBy"] .. Colors.Teal .. "Crasling")
    y = y - 16

    local aboutGameVer = aboutContent:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    aboutGameVer:SetPoint("TOP", aboutContent, "TOP", 0, y)
    aboutGameVer:SetText(iNIF.GameVersionName or L["AboutGameVersion"])
    y = y - 20

    _, y = CreateInfoText(aboutContent,
        L["AboutDescription1"] .. "\n\n" .. L["AboutDescription2"],
        y, "GameFontHighlight")

    local whatsNewButton = CreateFrame("Button", nil, aboutContent, BACKDROP_TEMPLATE)
    whatsNewButton:SetSize(150, 28)
    whatsNewButton:SetPoint("TOPLEFT", aboutContent, "TOPLEFT", 25, y - 4)
    StyleSettingsButton(whatsNewButton)
    whatsNewButton:SetText(L["WhatsNewOpen"])
    whatsNewButton:SetScript("OnClick", function() iNIF.OpenWhatsNew() end)
    aboutContent:IndexSetting(L["WhatsNewOpen"], y - 4)
    y = y - 32

    -- Discord Section
    y = y - 10
    _, y = CreateSectionHeader(aboutContent, L["SettingsSectionDiscord"], y)
    y = y - 2

    _, y = CreateInfoText(aboutContent, L["AboutDiscordDesc"], y, "GameFontDisableSmall")

    local discordBox = CreateFrame("EditBox", nil, aboutContent, BACKDROP_TEMPLATE)
    discordBox:SetSize(280, 22)
    discordBox:SetPoint("TOPLEFT", aboutContent, "TOPLEFT", 25, y)
    discordBox:SetBackdrop(PANEL_BACKDROP)
    discordBox:SetBackdropColor(0.022, 0.019, 0.015, 0.99)
    discordBox:SetBackdropBorderColor(0.52, 0.33, 0.09, 0.95)
    discordBox:SetTextInsets(7, 7, 0, 0)
    discordBox:SetAutoFocus(false)
    discordBox:SetText("https://discord.gg/8nnt25aw8B")
    discordBox:SetFontObject(GameFontHighlight)
    discordBox:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
    discordBox:SetScript("OnEditFocusLost", function(self)
        self:HighlightText(0, 0)
        self:SetText("https://discord.gg/8nnt25aw8B")
    end)
    discordBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    y = y - 30

    _, y = CreateSectionHeader(aboutContent, L["SettingsSectionCommands"], y)
    for _, key in ipairs({ "SlashHelpConfig", "SlashHelpQuickLoot", "SlashHelpEnchanter",
        "SlashHelpSplit", "SlashHelpLuck", "SlashHelpNinja", "SlashHelpWhatsNew" }) do
        local _, nextY = CreateInfoText(aboutContent, SettingsText(L[key]), y, "GameFontHighlightSmall")
        y = nextY
    end

    -- Developer Section
    y = y - 8
    _, y = CreateSectionHeader(aboutContent, L["SettingsSectionDeveloper"], y)

    local cbDebug
    cbDebug, y = AddCheckbox(aboutContent, "SettingsDebugMode", "SettingsDebugModeDesc", y, "debug")

    -- Override the debug checkbox handler to show activation warning
    cbDebug:SetScript("OnClick", function(self)
        iNIF.SetDebugMode(self:GetChecked(), true)
    end)

    local buildInfo = CreateFrame("Frame", nil, aboutContent)
    buildInfo:SetPoint("TOPLEFT", aboutContent, "TOPLEFT", 25, y - 4)
    buildInfo:SetPoint("TOPRIGHT", aboutContent, "TOPRIGHT", -25, y - 4)
    local buildRows = {
        { L["AboutGameVersionLabel"], iNIF.GameVersion },
        { L["AboutTocVersionLabel"], iNIF.GameTocVersion },
        { L["AboutBuildVersionLabel"], iNIF.GameBuild },
        { L["AboutBuildDateLabel"], iNIF.GameBuildDate },
    }
    local buildHeight = #buildRows * 16
    buildInfo:SetHeight(buildHeight)
    for index, row in ipairs(buildRows) do
        local text = buildInfo:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        text:SetPoint("TOPLEFT", 0, -(index - 1) * 16)
        text:SetText(Colors.iNIF .. row[1] .. Colors.Reset .. tostring(row[2] or "N/A"))
    end
    local aboutHeight = -y + 20
    function settingsFrame:RefreshAboutBuildInfo()
        local enabled = iNIFDB.debug == true
        buildInfo:SetShown(enabled)
        aboutContent:SetHeight(aboutHeight + (enabled and buildHeight + 4 or 0))
    end
    settingsFrame:RefreshAboutBuildInfo()

    -- ╭────────────────────────────────────────────────────────────────────────────╮
    -- │                           iWR Settings Tab                                 │
    -- ╰────────────────────────────────────────────────────────────────────────────╯

    -- Create INSTALLED variant frame (always created, hidden initially)
    local iWRInstalledFrame = CreateFrame("Frame", nil, iWRContent)
    iWRInstalledFrame:SetAllPoints(iWRContent)
    iWRInstalledFrame:Hide()

    y = -10
    _, y = CreateSectionHeader(iWRInstalledFrame, L["SettingsSectionIWR"], y)

    local iWRDesc
    iWRDesc, y = CreateInfoText(iWRInstalledFrame,
        L["IWRInstalledDesc1"] .. "\n\n" .. L["IWRInstalledDesc2"],
        y, "GameFontHighlight")

    y = y - 10

    -- Button to open iWR settings
    local iWRButton = CreateFrame("Button", nil, iWRInstalledFrame, BACKDROP_TEMPLATE)
    iWRButton:SetSize(180, 28)
    iWRButton:SetPoint("TOPLEFT", iWRInstalledFrame, "TOPLEFT", 25, y)
    StyleSettingsButton(iWRButton)
    iWRButton:SetText(L["IWROpenSettingsButton"])
    iWRButton:SetScript("OnClick", function()
        -- iWR is an AceAddon global, its settings frame is on the addon object
        local iWRFrame = _G.iWR and _G.iWR.SettingsFrame
        if iWRFrame then
            local point, _, relPoint, xOfs, yOfs = settingsFrame:GetPoint()
            iWRFrame:ClearAllPoints()
            iWRFrame:SetPoint(point, UIParent, relPoint, xOfs, yOfs)
            settingsFrame:Hide()
            iWRFrame:Show()
        else
            Print(Colors.Red .. L["ErroriWRNotFound"])
        end
    end)
    local iWRInstalledHeight = -y + 48

    -- Create PROMO variant frame (always created, hidden initially)
    local iWRPromoFrame = CreateFrame("Frame", nil, iWRContent)
    iWRPromoFrame:SetAllPoints(iWRContent)
    iWRPromoFrame:Hide()

    y = -10
    _, y = CreateSectionHeader(iWRPromoFrame, Colors.iNIF .. "iWillRemember", y)

    local iWRPromo
    iWRPromo, y = CreateInfoText(iWRPromoFrame,
        L["IWRPromoDesc"],
        y, "GameFontHighlight")

    y = y - 4

    local iWRPromoLink
    iWRPromoLink, y = CreateInfoText(iWRPromoFrame,
        L["IWRPromoLink"],
        y, "GameFontDisableSmall")
    iWRContent:SetHeight(math.max(iWRInstalledHeight, -y + 20))

    -- ╭────────────────────────────────────────────────────────────────────────────╮
    -- │                           iRC Settings Tab                                 │
    -- ╰────────────────────────────────────────────────────────────────────────────╯

    -- Create INSTALLED variant frame (always created, hidden initially)
    local iRCInstalledFrame = CreateFrame("Frame", nil, iRCContent)
    iRCInstalledFrame:SetAllPoints(iRCContent)
    iRCInstalledFrame:Hide()

    y = -10
    _, y = CreateSectionHeader(iRCInstalledFrame, L["SettingsSectionIRC"], y)

    local iRCDesc
    iRCDesc, y = CreateInfoText(iRCInstalledFrame,
        L["IRCInstalledDesc"],
        y, "GameFontHighlight")

    y = y - 10

    -- Use iRC's registered settings command so it can open its own panel.
    local iRCButton = CreateFrame("Button", nil, iRCInstalledFrame, BACKDROP_TEMPLATE)
    iRCButton:SetSize(180, 28)
    iRCButton:SetPoint("TOPLEFT", iRCInstalledFrame, "TOPLEFT", 25, y)
    StyleSettingsButton(iRCButton)
    iRCButton:SetText(L["IRCOpenSettingsButton"])
    iRCButton:SetScript("OnClick", function()
        local open = SlashCmdList and SlashCmdList.IRC
        if type(open) ~= "function" then
            Print(Colors.Red .. L["ErroriRCNotFound"])
            return
        end
        open("settings")
        local frame = _G.iRCSettingsFrame
        if frame and frame:IsShown() then settingsFrame:Hide() end
    end)
    local iRCInstalledHeight = -y + 48

    -- Create PROMO variant frame (always created, hidden initially)
    local iRCPromoFrame = CreateFrame("Frame", nil, iRCContent)
    iRCPromoFrame:SetAllPoints(iRCContent)
    iRCPromoFrame:Hide()

    y = -10
    _, y = CreateSectionHeader(iRCPromoFrame, L["SettingsSectionIRC"], y)

    local iRCPromo
    iRCPromo, y = CreateInfoText(iRCPromoFrame,
        L["IRCPromoDesc"],
        y, "GameFontHighlight")

    y = y - 4

    local iRCPromoLink
    iRCPromoLink, y = CreateInfoText(iRCPromoFrame,
        L["IRCPromoLink"],
        y, "GameFontDisableSmall")
    iRCContent:SetHeight(math.max(iRCInstalledHeight, -y + 20))

    -- ╭────────────────────────────────────────────────────────────────────────────╮
    -- │                      iST Settings Tab                                     │
    -- ╰────────────────────────────────────────────────────────────────────────────╯
    local iSTInstalledFrame = CreateFrame("Frame", nil, iSTContent)
    iSTInstalledFrame:SetAllPoints(iSTContent)
    iSTInstalledFrame:Hide()
    local iSTInstalledHeight
    do
        y = -10
        _, y = CreateSectionHeader(iSTInstalledFrame, L["ISTSettingsHeader"], y)
        local iSTDesc
        iSTDesc, y = CreateInfoText(iSTInstalledFrame, L["ISTInstalledDesc"], y, "GameFontHighlight")
        y = y - 10
        local iSTButton = CreateFrame("Button", nil, iSTInstalledFrame, BACKDROP_TEMPLATE)
        iSTButton:SetSize(180, 28)
        iSTButton:SetPoint("TOPLEFT", iSTInstalledFrame, "TOPLEFT", 25, y)
        StyleSettingsButton(iSTButton)
        iSTButton:SetText(L["ISTOpenSettingsButton"])
        iSTButton:SetScript("OnClick", function()
            local iSTFrame = _G["iSTSettingsFrame"]
            if iSTFrame then
                local point, _, relPoint, xOfs, yOfs = settingsFrame:GetPoint()
                iSTFrame:ClearAllPoints()
                iSTFrame:SetPoint(point, UIParent, relPoint, xOfs, yOfs)
                iSTFrame:Show()
                settingsFrame:Hide()
            end
        end)
        iSTInstalledHeight = -y + 48
    end

    local iSTPromoFrame = CreateFrame("Frame", nil, iSTContent)
    iSTPromoFrame:SetAllPoints(iSTContent)
    iSTPromoFrame:Hide()
    do
        y = -10
        _, y = CreateSectionHeader(iSTPromoFrame, L["ISTPromoHeader"], y)
        local iSTPromo
        iSTPromo, y = CreateInfoText(iSTPromoFrame, L["ISTPromoDesc"], y, "GameFontHighlight")
        y = y - 4
        local iSTPromoLink
        iSTPromoLink, y = CreateInfoText(iSTPromoFrame, L["ISTPromoLink"], y, "GameFontDisableSmall")
        iSTContent:SetHeight(math.max(iSTInstalledHeight, -y + 20))
    end

    -- ╭────────────────────────────────────────────────────────────────────────────╮
    -- │                     Blizzard Interface Options Stub                        │
    -- ╰────────────────────────────────────────────────────────────────────────────╯
    local stubPanel = CreateFrame("Frame", "iNIFOptionsPanel", UIParent)
    stubPanel.name = "iNeedIfYouNeed"

    local stubTitle = stubPanel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    stubTitle:SetPoint("TOPLEFT", 16, -16)
    stubTitle:SetText(Colors.iNIF .. Title .. " " .. Colors.Green .. "v" .. Version)

    local stubDesc = stubPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    stubDesc:SetPoint("TOPLEFT", stubTitle, "BOTTOMLEFT", 0, -10)
    stubDesc:SetText(L["StubPanelDesc"])

    local stubButton = CreateFrame("Button", nil, stubPanel, BACKDROP_TEMPLATE)
    stubButton:SetSize(180, 28)
    stubButton:SetPoint("TOPLEFT", stubDesc, "BOTTOMLEFT", 0, -15)
    StyleSettingsButton(stubButton)
    stubButton:SetText(L["StubOpenSettingsButton"])
    stubButton:SetScript("OnClick", function() settingsFrame:Show() end)

    local category = Settings.RegisterCanvasLayoutCategory(stubPanel, "iNeedIfYouNeed")
    Settings.RegisterAddOnCategory(category)

    -- Store reference for opening from minimap/slash
    iNIF.SettingsFrame = settingsFrame

    -- Refresh checkboxes and toggle addon frames when shown
    settingsFrame:HookScript("OnShow", function()
        iNIF.CloseOtherAddonMenus()
        settingsFrame:RefreshAboutBuildInfo()

        -- Refresh checkboxes
        for key, cb in pairs(checkboxRefs) do
            local value = CheckboxDatabase(key)[key]
            if value ~= nil then
                cb:SetChecked(value)
            end
        end
        RefreshNinjaAlert()

        -- Deferred addon detection (guaranteed loaded by now)
        local iWRLoaded = C_AddOns.IsAddOnLoaded("iWillRemember")
        iWRInstalledFrame:SetShown(iWRLoaded)
        iWRPromoFrame:SetShown(not iWRLoaded)

        -- Update iWR sidebar button text
        if sidebarButtons[5] then
            sidebarButtons[5].text:SetText(iWRLoaded and L["TabIWR"] or L["TabIWRPromo"])
        end

        local iRCLoaded = C_AddOns.IsAddOnLoaded("iRC")
        iRCInstalledFrame:SetShown(iRCLoaded)
        iRCPromoFrame:SetShown(not iRCLoaded)

        -- Update iRC sidebar button text
        if sidebarButtons[6] then
            sidebarButtons[6].text:SetText(iRCLoaded and L["TabIRC"] or L["TabIRCPromo"])
        end

        local iSTLoaded = C_AddOns.IsAddOnLoaded("iSealTwist")
        iSTInstalledFrame:SetShown(iSTLoaded)
        iSTPromoFrame:SetShown(not iSTLoaded)
        if sidebarButtons[7] then
            sidebarButtons[7].text:SetText(iSTLoaded and L["TabIST"] or L["TabISTPromo"])
        end
        pageHeader.title:SetText(sidebarButtons[activeIndex].text:GetText())

        -- Refresh disenchant history when settings open
        if iNIF.RefreshEnchanterHistory then iNIF.RefreshEnchanterHistory() end
    end)

    return stubPanel
end

-- Update the version and highlights together when preparing a new announcement.
local WHATS_NEW_VERSION = "0.7.2"

local function WhatsNewCombatLocked()
    return iNIF.InCombat or (InCombatLockdown and InCombatLockdown())
end

local function CreateWhatsNewPanel()
    local frame = CreateFrame("Frame", "iNIFWhatsNewFrame", UIParent, BACKDROP_TEMPLATE)
    frame:Hide()
    frame:SetWidth(500)
    frame:SetPoint("CENTER", UIParent, "CENTER")
    frame:SetFrameStrata("DIALOG")
    frame:SetToplevel(true)
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    StyleSettingsSurface(frame)
    table.insert(UISpecialFrames, frame:GetName())

    local header = CreateWindowHeader(frame, 58)
    local icon = header:CreateTexture(nil, "ARTWORK")
    icon:SetSize(34, 34)
    icon:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, -13)
    icon:SetTexture(ICON_PATH)

    local title = header:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
    title:SetPoint("TOPLEFT", icon, "TOPRIGHT", 10, -2)
    title:SetText(string.format(L["WhatsNewTitle"], WHATS_NEW_VERSION))

    local intro = header:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    intro:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -5)
    intro:SetText(L["WhatsNewIntro"])

    local rule = frame:CreateTexture(nil, "ARTWORK")
    rule:SetHeight(1)
    rule:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, -61)
    rule:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -16, -61)
    rule:SetColorTexture(1, 0.59, 0.09, 0.5)

    local y = -74
    for _, key in ipairs({ "WhatsNewQuickLoot", "WhatsNewDungeonReturn", "WhatsNewCharacterTracker" }) do
        local heading = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        heading:SetPoint("TOPLEFT", frame, "TOPLEFT", 25, y)
        heading:SetText(L[key .. "Title"])
        local _, nextY = CreateInfoText(frame, L[key], y - 18, "GameFontHighlight")
        y = nextY - 8
    end
    frame:SetHeight(-y + 45)

    local settingsButton = CreateFrame("Button", nil, frame, BACKDROP_TEMPLATE)
    settingsButton:SetSize(150, 28)
    settingsButton:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 16, 16)
    StyleSettingsButton(settingsButton)
    settingsButton:SetText(L["TooltipOpenSettings"])
    settingsButton:SetScript("OnClick", function()
        if WhatsNewCombatLocked() then return end
        frame:Hide()
        if not iNIF.SettingsFrame then iNIF.CreateOptionsPanel() end
        iNIF.SettingsFrame:Show()
    end)

    local dismissButton = CreateFrame("Button", nil, frame, BACKDROP_TEMPLATE)
    dismissButton:SetSize(110, 28)
    dismissButton:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -16, 16)
    StyleSettingsButton(dismissButton)
    dismissButton:SetText(L["WhatsNewDismiss"])
    dismissButton:SetScript("OnClick", function() frame:Hide() end)

    frame:SetScript("OnHide", function()
        if not WhatsNewCombatLocked() then iNIFDB.whatsNewSeenVersion = WHATS_NEW_VERSION end
    end)
    return frame
end

function iNIF.OpenWhatsNew()
    if WhatsNewCombatLocked() then return false end
    if not iNIF.WhatsNewFrame then iNIF.WhatsNewFrame = CreateWhatsNewPanel() end
    iNIF.WhatsNewFrame:Show()
    return true
end

function iNIF.MaybeShowWhatsNew()
    if iNIFDB.whatsNewSeenVersion ~= WHATS_NEW_VERSION then iNIF.OpenWhatsNew() end
end
