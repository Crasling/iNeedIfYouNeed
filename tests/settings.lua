-- Run from the addon directory. Exercise the production settings with mocked WoW frames.
unpack = unpack or table.unpack
local locale = ... or "enUS"
local function noop() end
local methods = {}
local combatFrame
function methods:RegisterEvent(event)
    if event == "PLAYER_REGEN_DISABLED" then combatFrame = self end
end
local function Widget(kind, parent)
    local frame = setmetatable({ kind = kind, parent = parent, shown = true, enabled = true, frames = {}, regions = {} }, {
        __index = function(_, key)
            return methods[key] or (key:match("^[A-Z]") and noop or nil)
        end,
    })
    if parent then
        local list = (kind == "FontString" or kind == "Texture") and parent.regions or parent.frames
        list[#list + 1] = frame
    end
    return frame
end
function methods:GetParent() return self.parent end
function methods:GetName() return self.name end
function methods:GetChildren() return unpack(self.frames) end
function methods:GetRegions() return unpack(self.regions) end
function methods:IsObjectType(kind) return self.kind == kind end
function methods:CreateTexture() return Widget("Texture", self) end
function methods:CreateLine() return Widget("Line", self) end
function methods:CreateFontString() return Widget("FontString", self) end
function methods:GetFontString() return self.fontObject end
function methods:SetFontString(text) self.fontObject = text end
function methods:SetScript(key, run) self[key] = run end
function methods:GetScript(key) return rawget(self, key) end
function methods:HookScript(key, run)
    local previous = rawget(self, key)
    self[key] = function(...) if previous then previous(...) end; run(...) end
end
function methods:SetSize(width, height) self.width, self.height = width, height end
function methods:SetWidth(width) self.width = width end
function methods:SetHeight(height) self.height = height end
function methods:GetWidth() return self.width or (self.parent and self.parent:GetWidth()) or 820 end
function methods:GetHeight() return self.height or 340 end
function methods:GetStringHeight()
    return math.max(12, math.ceil(#(self.value or "") * 5 / self:GetWidth()) * 12)
end
function methods:GetFrameLevel() return 1 end
function methods:SetPoint(point, ...) self.points = self.points or {}; self.points[point] = { ... } end
function methods:ClearAllPoints() self.points = nil end
function methods:GetText() return self.value or "" end
function methods:SetTextColor(...) self.textColor = { ... } end
function methods:SetText(value)
    assert(type(value) == "string", "settings controls need a text value")
    local changed = self.value ~= value
    self.value = value
    if self.fontObject then self.fontObject:SetText(value) end
    if changed and rawget(self, "OnTextChanged") then self:OnTextChanged() end
end
function methods:SetChecked(value) self.checked = value end
function methods:GetChecked() return self.checked end
function methods:SetEnabled(value) self.enabled = value end
function methods:Disable() self:SetEnabled(false) end
function methods:IsEnabled() return self.enabled end
function methods:IsShown() return self.shown end
function methods:IsVisible() return self.shown and (not self.parent or self.parent:IsVisible()) end
function methods:SetShown(value)
    if value == self.shown then return end
    self.shown = value
    local callback = rawget(self, value and "OnShow" or "OnHide")
    if callback then callback(self) end
end
function methods:Show() self:SetShown(true) end
function methods:Hide() self:SetShown(false) end
function methods:ClearFocus() self.focused = false end
function methods:SetVerticalScroll(offset) self.offset = offset end
function methods:GetVerticalScroll() return self.offset or 0 end
function methods:SetScrollChild(child) self.scrollChild = child end
function methods:SetParent(parent)
    if self.parent then
        for index, child in ipairs(self.parent.frames) do
            if child == self then table.remove(self.parent.frames, index); break end
        end
    end
    self.parent = parent
end
for _, slot in ipairs({ "Normal", "Pushed", "Highlight", "Checked", "Thumb" }) do
    methods["Set" .. slot .. "Texture"] = function(self) self[slot] = self:CreateTexture() end
    methods["Get" .. slot .. "Texture"] = function(self) return self[slot] end
end

UIParent, UISpecialFrames = Widget("Frame"), {}
function CreateFrame(kind, name, parent, template)
    local frame = Widget(kind, parent)
    if name then frame.name = name; _G[name] = frame end
    if kind == "CheckButton" then frame.Text = frame:CreateFontString() end
    if template == "UIPanelScrollFrameTemplate" then
        frame.ScrollBar = Widget("Slider", frame)
        frame.ScrollBar.ScrollUpButton = Widget("Button", frame.ScrollBar)
        frame.ScrollBar.ScrollDownButton = Widget("Button", frame.ScrollBar)
    end
    return frame
end
GameFontNormal, GameFontHighlight, ChatFontNormal = {}, {}, {}
Settings = { RegisterCanvasLayoutCategory = function(panel) return panel end, RegisterAddOnCategory = noop }
local updater
C_Timer = { After = noop, NewTicker = function(_, callback)
    updater = { callback = callback, Cancel = function(self) self.cancelled = true end }
    return updater
end }
local hoveredItem, openedItem, cursorLink
local cachedItemLinks, itemQueries = {}, {}
GameTooltip = { SetOwner = noop, SetText = noop, Show = noop, IsOwned = function() return false end,
    SetHyperlink = function(_, payload) hoveredItem = payload end }
C_Item = { GetItemInfo = function(name)
    itemQueries[name] = (itemQueries[name] or 0) + 1
    if cachedItemLinks[name] then return name, cachedItemLinks[name] end
end }
function SetItemRef(payload, link) openedItem = { payload, link } end
function GetCursorInfo() return cursorLink and "item", 123, cursorLink end
function ClearCursor() cursorLink = nil end
NUM_CHAT_WINDOWS = 3
local windows = { "General", "Guild", "Combat Log" }
function GetChatWindowInfo(index) return windows[index] end
function GetBuildInfo() return "1.60.1", "70959", "Nov 13 2026", 16001 end
function UnitName() return "Test Character" end
function IsInInstance() return false, "none" end
function IsInGroup() return false end
time = os.time
function GetLocale() return locale end
function strtrim(value) return value:match("^%s*(.-)%s*$") end
string.trim = strtrim
function LibStub() end
function wipe(values) for key in pairs(values) do values[key] = nil end end
local installed = {}
C_AddOns = {
    GetAddOnInfo = function() return "iNeedIfYouNeed", "iNeedIfYouNeed" end,
    GetAddOnMetadata = function(_, key) return key == "Version" and "0.5.4" or "Crasling" end,
    IsAddOnLoaded = function(name) return installed[name] == true end,
}

local addon = { Print = noop }
function tostringall(...) return ... end
assert(loadfile("Localization/enUS.lua"))("iNeedIfYouNeed", addon)
assert(loadfile("Localization/ruRU.lua"))("iNeedIfYouNeed", addon)
assert(loadfile("iNeedIfYouNeed_Main.lua"))("iNeedIfYouNeed", addon)
addon.InitializeDatabases()
assert(loadfile("iNeedIfYouNeed_RollLogic.lua"))("iNeedIfYouNeed", addon)
local activeRolls = false
addon.HasActiveRolls = function() return activeRolls end
assert(loadfile("iNeedIfYouNeed_RollTracking.lua"))("iNeedIfYouNeed", addon)
assert(loadfile("iNeedIfYouNeed_OptionsPanel.lua"))("iNeedIfYouNeed", addon)
assert(loadfile("iNeedIfYouNeed_RollTracker.lua"))("iNeedIfYouNeed", addon)
local stub = addon.CreateOptionsPanel()
local frame, L = addon.SettingsFrame, addon.L
SlashCmdList = {}
assert(loadfile("iNeedIfYouNeed_SlashCommands.lua"))("iNeedIfYouNeed", addon)

local function Find(root, predicate)
    if predicate(root) then return root end
    for _, list in ipairs({ root.frames, root.regions }) do
        for _, child in ipairs(list) do
            local match = Find(child, predicate)
            if match then return match end
        end
    end
end
local function Text(label)
    return assert(Find(frame, function(child) return child.value == label end), label)
end
local function Click(control) control:OnClick() end
local function VisibleCheckbox(label)
    return assert(Find(frame, function(child)
        return child.kind == "CheckButton" and child:IsVisible() and child.Text:GetText() == label
    end), label)
end

assert(stub and frame:GetWidth() == 820 and UISpecialFrames[1] == "iNIFSettingsFrame")
frame:Show()
local close = assert(Find(frame, function(child)
    return child.kind == "Button" and child:GetParent().CloseButton == child and child:IsVisible()
end))
assert(close:GetWidth() == 28 and close.points.RIGHT and close:GetParent():GetParent() == frame)
Click(close)
assert(not frame:IsShown(), "the title bar X closes Settings")
frame:Show()
local summary = Text(L.SettingsGeneralSummary)
local heading = summary:GetParent()
local originalHeight = heading:GetHeight()
summary:SetWidth(100)
addon.ShowTab(1)
assert(heading:GetHeight() > originalHeight and heading:GetHeight() >= 34 + summary:GetStringHeight(),
    "wrapped page summaries have room above the settings controls")
summary:SetWidth(592)
addon.ShowTab(1)
local setupHeader = Text(L.SettingsSidebarSetup):GetParent()
local quickTab = Text(L.Tab2QuickLoot):GetParent()
Click(setupHeader)
assert(not quickTab:IsShown(), "the sidebar groups collapse")
SlashCmdList.iNIF("quickloot")
assert(quickTab:IsShown() and quickTab.accent:IsShown(), "QuickLoot keeps its slash-command page")
local sidebar = quickTab:GetParent()
local sidebarScroll = sidebar:GetParent()
local companionTab = assert(Find(sidebar, function(child)
    return child.kind == "FontString" and child.value == L.TabISTPromo
end)):GetParent()
assert(not companionTab:IsShown(), "Other Addons starts collapsed")
sidebarScroll:SetHeight(130)
sidebarScroll:OnSizeChanged()
assert(sidebarScroll.ScrollBar:IsShown(), "the sidebar shows its scroll thumb when it overflows")
sidebarScroll:OnMouseWheel(-1)
assert(sidebarScroll:GetVerticalScroll() == 30, "the mouse wheel scrolls the sidebar")
sidebarScroll:OnMouseWheel(1)
local companionHeader = assert(Find(sidebar, function(child)
    return child.label and child.label:GetText() == L.SidebarHeaderOtherAddons:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
end))
Click(companionHeader)
Click(companionTab)
assert(companionTab.accent:IsShown() and sidebarScroll:GetVerticalScroll() > 0,
    "selecting a companion page scrolls its highlighted row into view")
Click(companionHeader)
assert(not companionTab:IsShown() and companionHeader.label.textColor[1] == 1,
    "a collapsed group still highlights the current page's group")
sidebarScroll:SetHeight(340)
sidebarScroll:OnSizeChanged()
assert(sidebarScroll:GetVerticalScroll() == 0 and not sidebarScroll.ScrollBar:IsShown(),
    "the sidebar resets its scroll offset when the groups fit")

local search = Text(L.SettingsSearch):GetParent()
local searchClear = assert(Find(search, function(child) return child.value == "×" end)):GetParent()
assert(not searchClear:IsShown())
search:SetText("guild")
assert(searchClear:IsShown())
Click(searchClear)
assert(search:GetText() == "" and not searchClear:IsShown())
search:SetText(locale == "ruRU" and L.SettingsNinjaAnnounce or "  ninja party  ")
search:OnEnterPressed()
assert(search:GetText() == "" and Text(L.SettingsTabAlerts):IsVisible(), "Enter jumps to the matching page")
local detection = VisibleCheckbox(L.SettingsNinjaDetection)
local announce = VisibleCheckbox(L.SettingsNinjaAnnounce)
detection:SetChecked(false)
Click(detection)
assert(not announce:IsEnabled(), "ninja announcements depend on detection")
detection:SetChecked(true)
Click(detection)
assert(announce:IsEnabled(), "reenabling detection restores the announcement control")

search:SetText("guild")
search:OnEnterPressed()
local guild = VisibleCheckbox("Guild")
guild:SetChecked(true)
Click(guild)
assert(iNIFDB.ChatFrames[2] == true and Text(L.SectionChatOutput):IsVisible(), "search opens the chat destination")

addon.ShowTab(2)
local itemName = Text(L.QuickLootItemNamePlaceholder):GetParent()
assert(Text(L.QuickLootNoRules):IsVisible(), "an empty QuickLoot list shows its empty state")
for _, choice in ipairs({ { L.QuickLootBtnNeed, 1 }, { L.QuickLootBtnGreed, 2 },
    { L.QuickLootBtnPass, 0 }, { L.QuickLootBtnToggle, 3 } }) do
    local button = assert(Find(frame, function(child) return child.kind == "Button" and child.value == choice[1] end))
    itemName:SetText("Action " .. choice[2])
    Click(button)
    assert(iNIFCharDB.quickLoot["Action " .. choice[2]] == choice[2], choice[1] .. " saves its own choice")
end
itemName:SetText("Arcane Tome")
itemName:OnEnterPressed()
assert(iNIFCharDB.quickLoot["Arcane Tome"] == 2, "Enter still adds a Greed rule")
local ruleRow = Text("Arcane Tome"):GetParent()
local action = assert(Find(frame, function(child)
    return child.kind == "Button" and child:GetParent() == ruleRow and child.value == L.QuickLootBtnGreed
end))
Click(action)
assert(iNIFCharDB.quickLoot["Arcane Tome"] == 2, "opening the picker leaves the saved action alone")
local pass = assert(Find(ruleRow:GetParent(), function(child)
    return child.kind == "Button" and child:IsVisible() and child.value == L.QuickLootBtnPass
end))
Click(pass)
assert(iNIFCharDB.quickLoot["Arcane Tome"] == 0 and action:GetText() == L.QuickLootBtnPass,
    "the picker saves and displays the chosen action")
assert(not pass:IsVisible(), "choosing an action closes the picker")
local tomeLink = "|cff0070dd|Hitem:29739::::::::60|h[Arcane Tome]|h|r"
cachedItemLinks["Arcane Tome"] = tomeLink
addon.RefreshQuickLootList()
assert(next(itemQueries) == nil, "opening, editing, and refreshing rules do not query the item cache")
local itemButton = ruleRow.itemButton
itemButton:OnEnter()
assert(iNIFCharDB.quickLootLinks["Arcane Tome"] == tomeLink and Text(tomeLink):GetParent() == ruleRow,
    "inspecting a name-only rule resolves its link")
Click(itemButton)
assert(itemQueries["Arcane Tome"] == 1 and hoveredItem == "item:29739::::::::60"
    and openedItem[1] == hoveredItem and openedItem[2] == tomeLink,
    "the saved item name shows its tooltip and opens the native item link")
local remove = assert(Find(frame, function(child)
    return child.kind == "Button" and child:GetParent() == ruleRow and child.value == L.QuickLootRemove
end))
local firstRuleRow = Text("Action 0"):GetParent()
Click(remove)
assert(iNIFCharDB.quickLoot["Arcane Tome"] == nil and iNIFCharDB.quickLootLinks["Arcane Tome"] == nil,
    "the row deletes its rule and its saved link")
assert(firstRuleRow == Text("Action 0"):GetParent() and not ruleRow:IsShown(),
    "remaining rules reuse their rows after a deletion")
local unknownItem = firstRuleRow.itemButton
unknownItem:OnEnter()
unknownItem:OnEnter()
Click(unknownItem)
assert(itemQueries["Action 0"] == 1, "inspecting an unresolved item repeatedly does one lookup per session")
iNIFCharDB.quickLootLinks["Action 0"] = "|cff0070dd|Hitem:34567|h[Action 0]|h|r"
unknownItem:OnEnter()
assert(itemQueries["Action 0"] == 1 and hoveredItem == "item:34567",
    "a later saved link is usable even after a name lookup misses")
local draggedLink = "|cnIQ3:|Hitem:12345::::::::60|h[Drag Test Item]|h|r"
cursorLink = draggedLink
itemName:OnReceiveDrag()
assert(itemName:GetText() == draggedLink and not cursorLink, "dragging an item fills the rule editor")
itemName:OnEnterPressed()
assert(iNIFCharDB.quickLoot["Drag Test Item"] == 2 and iNIFCharDB.quickLootLinks["Drag Test Item"] == draggedLink,
    "adding an item link saves its name for matching and keeps the full link for display")

activeRolls = true
addon.ShowTab(3)
local enchanter = VisibleCheckbox(L.SettingsEnchanterMode)
assert(not enchanter:IsEnabled() and updater and not updater.cancelled)
activeRolls = false
updater.callback()
assert(enchanter:IsEnabled(), "Enchanter Mode unlocks after the current roll")
addon.ShowTab(4)
assert(updater.cancelled, "switching pages stops the Enchanter availability ticker")
local debug = VisibleCheckbox(L.SettingsDebugMode)
local buildRows = {
    {L.AboutGameVersionLabel, addon.GameVersion},
    {L.AboutTocVersionLabel, addon.GameTocVersion},
    {L.AboutBuildVersionLabel, addon.GameBuild},
    {L.AboutBuildDateLabel, addon.GameBuildDate},
}
local function CheckBuildInfo(visible)
    for _, row in ipairs(buildRows) do
        assert(Text(addon.Colors.iNIF .. row[1] .. addon.Colors.Reset .. tostring(row[2])):IsVisible() == visible)
    end
end
CheckBuildInfo(false)
debug:SetChecked(true)
Click(debug)
assert(iNIFDB.debug, "the About checkbox still enables Debug Mode")
CheckBuildInfo(true)
SlashCmdList.iNIF("debug")
assert(not debug:GetChecked() and not iNIFDB.debug, "the slash command updates the About checkbox")
CheckBuildInfo(false)

local scroll = assert(Find(frame, function(child)
    return child.kind == "ScrollFrame" and child ~= sidebarScroll and child:IsVisible()
end))
scroll.ScrollBar.ScrollDownButton:Show()
assert(not scroll.ScrollBar.ScrollDownButton:IsShown() and scroll.ScrollBar:GetWidth() == 8,
    "Blizzard cannot re-show scrollbar arrows")
search:SetText("zzzzzzz")
assert(Text(L.SettingsSearchEmpty):IsVisible())
frame:Hide()
installed.iRC = true
frame:Show()
assert(search:GetText() == "" and not Text(L.TabIRC):IsVisible(),
    "reopening clears search and refreshes the collapsed companion links")
Click(companionHeader)
assert(Text(L.TabIRC):IsVisible(), "expanding Other Addons shows the updated labels")
addon.ShowTab(1)
local trackRolls = VisibleCheckbox(L.SettingsRollTracker)
local originalCharacter = iNIFCharDB
local originalRuns = originalCharacter.dungeonRolls
trackRolls:SetChecked(false)
Click(trackRolls)
assert(originalCharacter.rollTracker == false and iNIFDB.rollTracker == nil)
iNIFCharDB = {}
addon.InitializeDatabases()
assert(iNIFCharDB.rollTracker == true and iNIFCharDB.dungeonRolls ~= originalRuns)
frame:Hide()
frame:Show()
assert(trackRolls:GetChecked(), "the tracker toggle follows the character database")
iNIFCharDB = originalCharacter
addon.InitializeDatabases()
frame:Hide()
frame:Show()
assert(not trackRolls:GetChecked() and iNIFCharDB.dungeonRolls == originalRuns)
trackRolls:SetChecked(true)
Click(trackRolls)
local legacyCharacter = { dungeonRolls = {} }
iNIFDB.rollTracker = false
iNIFCharDB = legacyCharacter
addon.InitializeDatabases()
assert(legacyCharacter.rollTracker == false, "legacy account preference is inherited once")
legacyCharacter.rollTracker = true
addon.InitializeDatabases()
assert(legacyCharacter.rollTracker == true, "migration preserves the character preference")
iNIFCharDB, iNIFDB.rollTracker = originalCharacter, nil
frame:Hide()
frame:Show()
local openTracker = assert(Find(frame, function(child)
    return child.kind == "Button" and child.value == L.RollTrackerShowButton and child:IsVisible()
end))
Click(openTracker)
local tracker = addon.rollTrackerWindow
assert(tracker:IsShown() and UISpecialFrames[2] == "iNIFRollTracker")
assert(Find(tracker, function(child) return child.value and type(child.value) == "string" and child.value:find("Test Character", 1, true) end))
assert(Find(tracker, function(child) return child.value == L.RollTrackerNoDungeons end):IsVisible())
SlashCmdList.iNIF("luck")
assert(not tracker:IsShown(), "the old slash command still toggles the same tracker")
SlashCmdList.iNIF("tracker")
assert(tracker:IsShown())
print("PASS (" .. locale .. "): iNIF settings navigation, search, QuickLoot, chat destinations, Enchanter lock, scrollbar, and Roll Tracker shortcuts")

combatFrame:OnEvent("PLAYER_REGEN_DISABLED")
addon.MaybeShowWhatsNew()
assert(not addon.WhatsNewFrame and not iNIFDB.whatsNewSeenVersion, "first display waits for combat to end")
combatFrame:OnEvent("PLAYER_REGEN_ENABLED")
local whatsNew = assert(addon.WhatsNewFrame)
assert(whatsNew:IsShown() and UISpecialFrames[#UISpecialFrames] == "iNIFWhatsNewFrame",
    "What's New opens after combat and can close with Escape")
assert(Find(whatsNew, function(child) return child.value == L.WhatsNewTitle:format("0.7.2") end),
    "the popup shows the current announcement version")
for _, key in ipairs({ "WhatsNewQuickLoot", "WhatsNewDungeonReturn", "WhatsNewCharacterTracker" }) do
    assert(Find(whatsNew, function(child) return child.value == L[key] end),
        "the popup shows the localized highlight " .. key)
end
combatFrame:OnEvent("PLAYER_REGEN_DISABLED")
assert(not whatsNew:IsShown() and not iNIFDB.whatsNewSeenVersion, "combat does not dismiss the release notes")
combatFrame:OnEvent("PLAYER_REGEN_ENABLED")
assert(whatsNew:IsShown())
Click(assert(Find(whatsNew, function(child) return child.kind == "Button" and child.value == L.WhatsNewDismiss end)))
assert(not whatsNew:IsShown() and iNIFDB.whatsNewSeenVersion == "0.7.2")
local previousCharacter = iNIFCharDB
iNIFCharDB = {}
addon.InitializeDatabases()
addon.MaybeShowWhatsNew()
assert(not whatsNew:IsShown(), "another character shares the account's dismissal")
iNIFCharDB = previousCharacter
SlashCmdList.iNIF("new")
assert(whatsNew:IsShown())
whatsNew:Hide()
SlashCmdList.iNIF("news")
assert(whatsNew:IsShown())
Click(assert(Find(whatsNew, function(child) return child.kind == "Button" and child.value == L.TooltipOpenSettings end)))
assert(not whatsNew:IsShown() and frame:IsShown(), "Open Settings takes the player out of the popup")
addon.ShowTab(4)
Click(assert(Find(frame, function(child)
    return child.kind == "Button" and child.value == L.WhatsNewOpen and child:IsVisible()
end)))
assert(whatsNew:IsShown(), "the About button can reopen dismissed notes")
whatsNew:Hide()
print("PASS (" .. locale .. "): What's New waits through combat, remembers dismissal per account, and reopens from About and slash commands")
