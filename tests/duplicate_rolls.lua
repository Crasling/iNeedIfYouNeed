-- Run from the addon directory. Uses production handlers with a simulated UI.
unpack = unpack or table.unpack
local now, timers, submissions, messages = 100, {}, {}, {}
local hidden = setmetatable({}, { __tostring = function() error("secret converted") end })
function issecretvalue(value) return rawequal(value, hidden) end
local function widget(parent)
    local methods = {}
    function methods:SetScript(event, run) self[event] = run end
    function methods:GetScript(event) return self[event] end
    function methods:GetName() return self.name end
    function methods:GetFontString() return self.fontString end
    function methods:SetFontString(font) self.fontString = font end
    function methods:SetText(text) self.text = text end
    function methods:GetText() return self.text end
    function methods:SetEnabled(enabled) self.enabled = enabled end
    function methods:IsEnabled() return self.enabled ~= false end
    function methods:Enable() self:SetEnabled(true) end
    function methods:Disable() self:SetEnabled(false) end
    function methods:SetChecked(value) self.checked = value end
    function methods:GetChecked() return self.checked end
    function methods:Show() self.shown = true end
    function methods:Hide()
        if not self.shown then return end
        self.shown = false
        local handler = rawget(self, "OnHide")
        if handler then handler(self) end
    end
    function methods:IsShown() return self.shown == true end
    function methods:SetShown(value) self.shown = value end
    function methods:GetWidth() return 280 end
    function methods:GetHeight() return 20 end
    function methods:GetStringHeight() return 14 end
    function methods:GetAlpha() return self.alpha or 1 end
    function methods:SetAlpha(value) self.alpha = value end
    function methods:IsMouseClickEnabled() return self.mouseClicks == true end
    function methods:IsMouseMotionEnabled() return self.mouseMotion == true end
    function methods:IsMouseWheelEnabled() return self.mouseWheel == true end
    function methods:SetMouseClickEnabled(value) self.mouseClicks = value end
    function methods:SetMouseMotionEnabled(value) self.mouseMotion = value end
    function methods:EnableMouseWheel(value) self.mouseWheel = value end
    function methods:GetChildren() return unpack(self.children or {}) end
    function methods:CreateTexture() return widget() end
    function methods:CreateLine() return widget() end
    function methods:CreateFontString() return widget() end
    function methods:HookScript(event, run)
        local previous = self[event]
        self[event] = function(...) if previous then previous(...) end; run(...) end
    end
    local frame = setmetatable({}, { __index = function(_, key)
        if methods[key] then return methods[key] end
        if key:match("^[A-Z]") then return function() end end
    end })
    if parent then
        parent.children = parent.children or {}
        parent.children[#parent.children + 1] = frame
    end
    return frame
end
UIParent, UISpecialFrames = widget(), {}
NUM_CHAT_WINDOWS = 1
function CreateFrame(kind, name, parent)
    local frame = widget(parent)
    frame.name, frame.kind = name, kind
    if kind == "CheckButton" then
        frame.Text = widget()
        frame.text = frame.Text
        frame.mouseClicks, frame.mouseMotion = true, true
    elseif kind == "ScrollFrame" then
        frame.ScrollBar = false
    elseif kind == "GameTooltip" then
        function frame:SetOwner(owner, anchor) self.owner, self.anchor = owner, anchor end
        function frame:ClearLines() self.lines = {} end
        function frame:AddLine(line) self.lines[#self.lines + 1] = line end
    end
    if name then _G[name] = frame end
    return frame
end
function GetTime() return now end
function time() return 1700000000 + math.floor(now) end
date = os.date
local dungeonName, dungeonMap, currentInstanceType, restrictInstanceInfo
function IsInInstance() return currentInstanceType ~= nil, currentInstanceType or "none" end
function GetInstanceInfo()
    if restrictInstanceInfo then return hidden, hidden end
    return dungeonName, currentInstanceType, 1, nil, nil, nil, nil, dungeonMap
end
function tostringall(...) return ... end
function strjoin(separator, ...) return table.concat({ ... }, separator) end
function LibStub(name)
    if name == "LibDataBroker-1.1" then return { NewDataObject = function(_, _, data) return data end } end
    if name == "LibDBIcon-1.0" then return {} end
end
function GetBuildInfo() return "1.60.1", "70862", "Nov 6 2026", 16001 end
function UnitName(unit) return unit == "player" and "Local Player" or "Other Player" end
function UnitClass() return "Paladin", "PALADIN" end
function UnitExists() return true end
function UnitIsConnected() return true end
function UnitIsVisible() return true end
function UnitIsUnit(first, second) return first == second end
function UnitGUID() return "Player-Test" end
function IsInRaid() return false end
function IsInGroup() return true end
function IsInGuild() return false end
function strtrim(value) return value:match("^%s*(.-)%s*$") end
function GetNumGroupMembers() return 2 end
function InCombatLockdown() return false end
GameFontHighlight = { GetFont = function() return "Fonts/FRIZQT__.TTF", 12 end }
C_Timer = { After = function(delay, run) timers[#timers + 1] = { at = now + delay, run = run } end }
C_AddOns = {
    GetAddOnInfo = function() return "iNeedIfYouNeed", "iNeedIfYouNeed" end,
    GetAddOnMetadata = function(_, key) return key == "Version" and "0.5.3" or "Crasling" end,
    IsAddOnLoaded = function() return false end,
}
C_EventUtils = { IsEventValid = function() return true end }
ChatFrame1 = { AddMessage = function(_, text) messages[#messages + 1] = text end }
DEFAULT_CHAT_FRAME = ChatFrame1
function RollOnLoot(id, choice) submissions[#submissions + 1] = { id = id, choice = choice } end
function SendChatMessage() error("unexpected party announcement") end
local function FindChildWithText(parent, text)
    for _, child in ipairs(parent.children or {}) do
        if child:GetText() == text then return child end
        local match = FindChildWithText(child, text)
        if match then return match end
    end
end
local function ChildWithText(parent, text)
    return assert(FindChildWithText(parent, text), "missing control: " .. text)
end
local reportChannelChoices
MenuUtil = {
    CreateContextMenu = function(owner, generate)
        reportChannelChoices = {}
        generate(owner, {
            CreateTitle = function() end,
            CreateRadio = function(_, label, _, choose) reportChannelChoices[label] = choose end,
        })
    end,
}
function GetLootRollTimeLeft() return 60000 end
local itemLinks = {}
function GetLootRollItemLink(id) return itemLinks[id] end
function GetLootRollItemInfo(id) return 1, "Test Item", 1, 2 end
local iNIF = {}
for _, path in ipairs({ "Localization/enUS.lua", "iNeedIfYouNeed_Main.lua",
    "iNeedIfYouNeed_RollLogic.lua", "iNeedIfYouNeed_RollTracking.lua", "iNeedIfYouNeed_OptionsPanel.lua",
    "iNeedIfYouNeed_RollTracker.lua", "iNeedIfYouNeed_Frames.lua" }) do
    assert(loadfile(path))("iNeedIfYouNeed", iNIF)
end
iNIF.InitializeDatabases()
iNIFDB.partyMessages, iNIFDB.ninjaDetection, iNIFDB.debug = false, false, true
GroupLootContainer = { rollFrames = {}, waitingRolls = {} }
local function event(kind, ...) iNIF.eventFrame.OnEvent(iNIF.eventFrame, kind, ...) end
local function start(id, link, lootHandle)
    itemLinks[id] = link
    event("START_LOOT_ROLL", id, 60000, lootHandle)
    local frame = widget()
    frame.rollID, frame.iNIF_Checkbox = id, widget()
    frame.iNIF_NeedCount, frame.iNIF_GreedCount, frame.iNIF_PassCount = widget(), widget(), widget()
    frame:Show()
    GroupLootContainer.rollFrames[id] = frame
    iNIF.activeRolls[id].frame = frame
    iNIF.UpdateRollCounters(id)
    return iNIF.activeRolls[id], frame
end
local function reset()
    for key in pairs(iNIF.activeRolls) do iNIF.activeRolls[key] = nil end
    GroupLootContainer.rollFrames = {}
    GroupLootContainer.waitingRolls = {}
    iNIF.recentlyCompletedRolls = {}
    iNIF.rollTracker = { players = {}, totalRolls = 0, history = {} }
    submissions, timers = {}, {}
    iNIFDB.enchanterMode = false
    iNIFCharDB.rollTracker = true
end
local function advance(seconds)
    now = now + seconds
    local pending = timers
    timers = {}
    for _, timer in ipairs(pending) do
        if timer.at <= now then timer.run() else timers[#timers + 1] = timer end
    end
end

local function enhance(frame)
    frame.NeedButton, frame.GreedButton, frame.PassButton = widget(frame), widget(frame), widget(frame)
    frame.GreedButton:SetScript("OnClick", function() RollOnLoot(frame.rollID, 2) end)
    iNIF.EnhanceRollFrame(frame, frame.rollID)
end

local function monitor(frame)
    frame.iNIF_Checkbox:SetChecked(true)
    frame.GreedButton.OnClick(frame.GreedButton, "LeftButton")
end

local link = "|cffffffff|Hitem:123:0:0:0:0:0:0:0|h[Test Item]|h|r"
reset()
local _, frame = start(1, link)
event("CHAT_MSG_LOOT", "Other Player has selected Greed for: " .. link)
event("CHAT_MSG_SYSTEM", "Other Player has selected Greed for: " .. link)
assert(frame.iNIF_GreedCount.text == "1" and iNIF.rollTracker.totalRolls == 1,
    "repeated loot/system lines count one participant only")
event("CHAT_MSG_LOOT", "Local Player has selected Greed for: " .. link)
assert(frame.iNIF_GreedCount.text == "2", "the local participant counts once too")
reset()
local first, firstFrame = start(10, link)
enhance(firstFrame)
monitor(firstFrame)
assert(firstFrame:GetAlpha() == 0, "the first roll starts hidden while monitoring")
local second, secondFrame = start(11, link)
assert(first.ambiguousItem and second.ambiguousItem and not first.greedClicked
    and firstFrame:GetAlpha() == 1 and firstFrame.iNIF_Checkbox:IsMouseClickEnabled(),
    "a second indistinguishable copy pauses monitoring and restores the first frame")
assert(firstFrame.iNIF_GreedCount.text == "?" and secondFrame.iNIF_GreedCount.text == "?",
    "both frames show unknown counters rather than a combined total")
for _, who in ipairs({ "Other Player", "Local Player" }) do
    event("CHAT_MSG_LOOT", who .. " has selected Need for: " .. link)
    event("CHAT_MSG_LOOT", who .. " has selected Greed for: " .. link)
    event("CHAT_MSG_LOOT", who .. " passed on: " .. link)
end
assert(not first.choicePlayers and not second.choicePlayers and #submissions == 0,
    "ambiguous choices never pool counters or roll Need on a guessed copy")
event("CANCEL_LOOT_ROLL", 10)
event("CHAT_MSG_LOOT", "Other Player has selected Need for: " .. link)
assert(not second.choicePlayers, "late chat for a closed copy cannot contaminate the remaining copy")
secondFrame.NeedButton, secondFrame.GreedButton, secondFrame.PassButton = widget(), widget(), widget()
secondFrame.GreedButton:SetScript("OnClick", function() RollOnLoot(11, 2) end)
iNIF.EnhanceRollFrame(secondFrame, 11)
secondFrame.iNIF_Checkbox:SetChecked(true)
secondFrame.GreedButton.OnClick(secondFrame.GreedButton, "LeftButton")
assert(not secondFrame.iNIF_Checkbox:GetChecked() and not second.greedClicked and #submissions == 0,
    "trying to monitor an ambiguous copy asks for a manual choice without rolling")
secondFrame.GreedButton.OnClick(secondFrame.GreedButton, "LeftButton")
assert(#submissions == 1 and submissions[1].id == 11 and submissions[1].choice == 2,
    "the next unchecked Greed click still uses Blizzard's manual handler")
event("CHAT_MSG_LOOT", "Other Player won: " .. link)
event("CHAT_MSG_LOOT", "Other Player receives loot: " .. link)
assert(#iNIF.rollTracker.history == 0, "ambiguous win/receipt lines do not invent or double-count a winner")
print("PASS: identical copies stay separate, counters do not merge, monitoring pauses safely, and late chat stays ambiguous")

reset()
iNIFCharDB.rollTracker = false
first = start(12, link)
event("CANCEL_LOOT_ROLL", 12)
second = start(13, link)
event("CHAT_MSG_LOOT", "Other Player has selected Need for: " .. link)
assert(second.ambiguousItem and not second.choicePlayers,
    "a just-closed copy protects a new identical roll even when Luck Tracker is disabled")
event("CANCEL_LOOT_ROLL", 13)
now = now + 16
local fresh = start(14, link)
assert(not fresh.ambiguousItem, "expired context does not permanently block later copies")
print("PASS: local cancellation retains duplicate context independently of Luck Tracker and expires after 15 seconds")

reset()
local variant = link:gsub(":0:0|h", ":5:0|h")
first, firstFrame = start(20, link)
second, secondFrame = start(21, variant)
assert(not first.ambiguousItem and not second.ambiguousItem, "different item payloads are distinguishable")
iNIF.OnNeedDetected("Other Player", link)
iNIF.OnGreedDetected("Other Player", variant)
iNIF.OnNeedDetected("Other Player", link)
assert(firstFrame.iNIF_NeedCount.text == "1" and firstFrame.iNIF_GreedCount.text == "0"
    and secondFrame.iNIF_GreedCount.text == "1" and secondFrame.iNIF_NeedCount.text == "0",
    "same item ID with different properties gets independent per-copy choices")
assert(iNIF.rollTracker.totalRolls == 2, "the same player can participate in both copies")
print("PASS: repeated choices deduplicate, full item links separate variants, and participants are counted per roll")

reset()
first = start(30, link)
first.checkboxEnabled, first.greedClicked = true, true
iNIF.OnNeedDetected("Other Player", link)
assert(#submissions == 1 and submissions[1].id == 30 and submissions[1].choice == 1,
    "normal monitored Need still responds to a unique roll")
reset()
first = start(40, link)
first.checkboxEnabled, first.greedClicked = true, true
iNIF.OnGreedDetected("Other Player", link)
assert(#submissions == 1 and submissions[1].id == 40 and submissions[1].choice == 2,
    "normal monitored Greed still submits once every other eligible player greeds")
assert(not iNIF.ResolveLootDecision("Other Player", hidden, "need"), "restricted item values are never read")
print("PASS: unique-roll automatic Need/Greed remains intact and restricted item values are ignored")

reset()
first, firstFrame = start(50, link)
firstFrame:SetAlpha(0.8)
firstFrame:SetMouseClickEnabled(true)
firstFrame:EnableMouseWheel(true)
enhance(firstFrame)
local tooltipDismissed = false
GameTooltip = {
    IsOwned = function(_, control) return control == firstFrame.iNIF_Checkbox end,
    Hide = function() tooltipDismissed = true end,
}
firstFrame.GreedButton:SetMouseMotionEnabled(true)
monitor(firstFrame)
assert(firstFrame:IsShown() and firstFrame:GetAlpha() == 0 and first.greedClicked,
    "monitoring hides the window visually while keeping its native slot reserved")
assert(not firstFrame:IsMouseClickEnabled() and not firstFrame:IsMouseWheelEnabled())
assert(not firstFrame.GreedButton:IsMouseMotionEnabled() and not firstFrame.iNIF_Checkbox:IsMouseClickEnabled()
    and tooltipDismissed, "invisible controls and the roll tooltip cannot block the world")
assert(not iNIF.RestoreLootRollFrame(firstFrame, 51), "one roll cannot reveal another roll's frame")
assert(iNIF.RestoreLootRollFrame(firstFrame, 50) and firstFrame:GetAlpha() == 0.8)
assert(firstFrame:IsMouseClickEnabled() and not firstFrame:IsMouseMotionEnabled()
    and firstFrame.GreedButton:IsMouseMotionEnabled() and firstFrame:IsMouseWheelEnabled(),
    "manual reveal restores the original click, motion, wheel, and alpha settings")

itemLinks[51] = variant
event("START_LOOT_ROLL", 51, 60000)
advance(0.2)
assert(iNIF.activeRolls[51], "queued roll stays active before its frame appears")
event("CANCEL_LOOT_ROLL", 50)
firstFrame:Hide()
GroupLootContainer.rollFrames[50] = nil
firstFrame.rollID = 51
GroupLootContainer.rollFrames[51] = firstFrame
firstFrame:Show()
advance(0.6)
assert(not firstFrame.iNIF_Checkbox:GetChecked(), "a queued roll resets the reused checkbox")
monitor(firstFrame)
local queued = iNIF.activeRolls[51]
assert(queued.frame == firstFrame and firstFrame:GetAlpha() == 0 and not firstFrame:IsMouseClickEnabled())
iNIF.OnGreedDetected("Other Player", variant, 51)
assert(#submissions == 1 and submissions[1].id == 51 and submissions[1].choice == 2)
event("CANCEL_LOOT_ROLL", 51)
firstFrame:Hide()
assert(not firstFrame.iNIF_HiddenRoll and firstFrame:GetAlpha() == 0.8
    and firstFrame:IsMouseClickEnabled() and firstFrame.iNIF_Checkbox:IsMouseClickEnabled()
    and not firstFrame.iNIF_Checkbox:GetChecked(),
    "native completion restores input for reuse and leaves no checked state")
GameTooltip = nil
print("PASS: hidden roll windows release the mouse, preserve reservations, and restore input after reuse")

do
    local party = { "First Player", "Second Player", "Third Player", "Fourth Player" }
    function GetNumGroupMembers() return 5 end
    function UnitName(unit)
        return unit == "player" and "Local Player" or party[tonumber(unit:match("^party(%d)$"))]
    end
    function UnitIsVisible(unit) return unit ~= "party4" end

    local function greed(player)
        event("CHAT_MSG_LOOT", player .. " has selected Greed for: " .. link)
    end

    reset()
    local current, currentFrame = start(60, link)
    enhance(currentFrame)
    monitor(currentFrame)
    iNIF:OnCommReceived("iNIF", "GREED_CHECKBOX|60|" .. link, "PARTY", party[1])
    for index = 1, 3 do greed(party[index]) end
    greed(party[1])
    greed("Outside Player")
    iNIF:OnCommReceived("iNIF", "GREED_CHECKBOX|60|" .. link, "PARTY", "Outside Player")
    assert(current.eligibleCount == 4 and currentFrame.iNIF_GreedCount.text == "3" and #submissions == 0,
        "a connected player outside visibility still counts, regardless of recounted or foreign choices")
    greed(party[4])
    assert(#submissions == 1 and submissions[1].choice == 2 and currentFrame.iNIF_GreedCount.text == "4",
        "the fourth unique Greed submits only once")

    reset()
    current, currentFrame = start(61, link)
    enhance(currentFrame)
    LOOT_ROLL_PASSED_AUTO = "%2$s: %1$s passed automatically."
    LOOT_ROLL_GREED = "%2$s: %1$s chose greed."
    local firstPass = link .. ": " .. party[1] .. " passed automatically."
    event("CHAT_MSG_LOOT", "|HlootHistory:1|h[Loot]|h: " .. firstPass)
    event("CHAT_MSG_SYSTEM", firstPass)
    assert(currentFrame.iNIF_PassCount.text == "1",
        "a localized automatic Pass with reversed arguments is counted once")
    monitor(currentFrame)
    iNIF:OnCommReceived("iNIF", "GREED_CHECKBOX|61|" .. link, "PARTY", party[1])
    greed(party[2])
    greed(party[3])
    assert(#submissions == 0, "one player's Pass plus iNIF reservation still counts as one response")
    event("CHAT_MSG_LOOT", link .. ": " .. party[4] .. " chose greed.")
    assert(#submissions == 1 and submissions[1].choice == 2 and currentFrame.iNIF_GreedCount.text == "3",
        "three Greeds and one Pass submit without waiting for the timer")

    reset()
    current, currentFrame = start(62, link)
    enhance(currentFrame)
    monitor(currentFrame)
    greed(party[1])
    greed(party[2])
    event("CHAT_MSG_LOOT", party[3] .. " passed on: " .. link)
    assert(#submissions == 0, "a Pass cannot complete the roll while one participant is still undecided")
    event("CHAT_MSG_LOOT", party[4] .. " has selected Need for: " .. link)
    assert(#submissions == 1 and submissions[1].choice == 1,
        "a late Need is mirrored after earlier Pass and Greed choices")

    reset()
    current, currentFrame = start(63, link)
    enhance(currentFrame)
    monitor(currentFrame)
    for index = 1, 3 do greed(party[index]) end
    assert(#submissions == 0)
    function GetLootRollTimeLeft() return 1900 end
    iNIF.eventFrame:OnUpdate(0.5)
    assert(#submissions == 1 and submissions[1].choice == 2,
        "the two-second Greed fallback still handles an unanswered choice")

    reset()
    function GetLootRollTimeLeft() return 60000 end
    current, currentFrame = start(64, link)
    enhance(currentFrame)
    iNIFDB.enchanterMode = true
    monitor(currentFrame)
    iNIF:OnCommReceived("iNIF", "GREED_CHECKBOX|64|" .. link, "PARTY", party[1])
    event("CHAT_MSG_LOOT", party[1] .. " passed on: " .. link)
    greed(party[2])
    greed(party[3])
    assert(#submissions == 0, "Enchanter Mode waits for all four distinct decisions too")
    greed(party[4])
    assert(#submissions == 1 and submissions[1].choice == 1,
        "Enchanter Mode still Needs once all others have chosen Greed or Pass")

    reset()
    function UnitIsConnected(unit) return unit ~= "party4" end
    current, currentFrame = start(65, link)
    enhance(currentFrame)
    monitor(currentFrame)
    for index = 1, 3 do greed(party[index]) end
    assert(current.eligibleCount == 3 and #submissions == 1 and submissions[1].choice == 2,
        "an already-offline roster member does not hold up Greed")

    reset()
    current, currentFrame = start(66, link)
    LOOT_ROLL_PASSED_SELF = "|HlootHistory:%d|h[Loot]|h: You passed on %s."
    event("CHAT_MSG_LOOT", "|HlootHistory:1|h[Loot]|h: You passed on " .. link .. ".")
    assert(currentFrame.iNIF_PassCount.text == "1" and current.decisions[current.playerKey] == "pass",
        "the localized self-Pass format counts the local player once")

    reset()
    function UnitIsConnected() return true end
    current, currentFrame = start(67, link)
    enhance(currentFrame)
    iNIF.activeRolls[67] = nil
    monitor(currentFrame)
    assert(iNIF.activeRolls[67].eligibleCount == 4, "the click fallback captures the same four-player roster")
    for index = 1, 3 do greed(party[index]) end
    assert(#submissions == 0)
    event("CHAT_MSG_LOOT", party[4] .. " passed on: " .. link)
    assert(#submissions == 1 and submissions[1].id == 67 and submissions[1].choice == 2,
        "a final Pass also completes a roll recovered through the click fallback")
    print("PASS: five-player waits, localized Pass, reservation deduplication, Need mirroring, and timer fallback")

    reset()
    local restoreHideLootFrame = iNIFDB.hideLootFrame
    iNIFDB.hideLootFrame = false
    current, currentFrame = start(68, link, 868)
    enhance(currentFrame)
    local reservation = "GREED_CHECKBOX|68|" .. link
    iNIF:OnCommReceived("iNIF", reservation, "PARTY", party[1]:gsub(" ", "-"))
    monitor(currentFrame)
    iNIF:OnCommReceived("iNIF", reservation, "PARTY", party[1])
    iNIF:OnCommReceived("iNIF", reservation, "PARTY", party[2])
    currentFrame.GreedButton:OnEnter()
    local tooltip = assert(iNIFLootChoiceTooltip)
    assert(currentFrame.iNIF_GreedCount.text == "0" and tooltip.text == "Greed (0)" and #submissions == 0,
        "two iNIF peers can reserve Greed without adding confirmed choices to either display")

    greed(party[3])
    assert(currentFrame.iNIF_GreedCount.text == "1" and tooltip.text == "Greed (1)" and #submissions == 0,
        "the manual Greed counts immediately while the last party member is undecided")
    event("CHAT_MSG_LOOT", party[4] .. " passed on: " .. link)
    assert(#submissions == 1 and submissions[1].id == 68 and submissions[1].choice == 2,
        "the two iNIF reservations, a manual Greed and a Pass coordinate one local submission")

    local restoreEnum, restoreLootHistory = Enum, C_LootHistory
    Enum = { EncounterLootDropRollState = { NeedMainSpec = 0, NeedOffSpec = 1, Greed = 3, Pass = 5 } }
    C_LootHistory = { GetSortedInfoForDrop = function(_, handle)
        assert(handle == 868)
        return { rollInfos = {
            { playerName = party[1], state = 3 }, { playerName = party[2], state = 3 },
            { playerName = party[3], state = 3 }, { playerName = party[4], state = 5 },
            { isSelf = true, state = 3 },
        } }
    end }
    greed(party[1])
    event("LOOT_HISTORY_UPDATE_DROP", 77, 868)
    greed(party[2])
    event("CHAT_MSG_SYSTEM", "You have selected Greed for: " .. link)
    event("LOOT_HISTORY_UPDATE_DROP", 77, 868)
    assert(currentFrame.iNIF_NeedCount.text == "0" and currentFrame.iNIF_GreedCount.text == "4"
        and currentFrame.iNIF_PassCount.text == "1" and tooltip.text == "Greed (4)" and #tooltip.lines == 4
        and current.tracker.totalRolls == 5 and #submissions == 1,
        "later chat and loot history count each confirmed vote once after the monitored roll submits")
    currentFrame.GreedButton:OnLeave()
    Enum, C_LootHistory = restoreEnum, restoreLootHistory
    iNIFDB.hideLootFrame = restoreHideLootFrame
    print("PASS: two iNIF peers and manual rollers coordinate once and keep the frame, tooltip, and history counts in sync")
end

do
    reset()
    iNIFDB.enchanterAnnounceResults = false
    iNIF.enchanterHistory, iNIF.enchanterMatTotals = {}, {}
    LOOT_ITEM_SELF_MULTIPLE = "You receive loot: %sx%d."
    LOOT_ITEM_SELF = "You receive loot: %s."
    event("UNIT_SPELLCAST_SUCCEEDED", "player", "Cast-DE", 13262)
    event("CHAT_MSG_LOOT", "You receive loot: " .. link .. "x3.")
    LOOT_ITEM_SELF_MULTIPLE = "%2$d units received: %1$s."
    event("CHAT_MSG_LOOT", "4 units received: " .. link .. ".")
    event("CHAT_MSG_LOOT", "You receive loot: " .. link .. ".")
    local materials = iNIF.pendingDisenchant.mats
    assert(#materials == 3 and materials[1].count == 3 and materials[2].count == 4 and materials[3].count == 1,
        "disenchant receipts preserve the item and stack size in both format orders")
    advance(3)
    assert(iNIF.enchanterMatTotals["[Test Item]"].count == 8 and #iNIF.enchanterHistory == 1,
        "the full stack counts are included in the recorded disenchant totals")

    reset()
    start(68, link)
    event("CANCEL_LOOT_ROLL", 68)
    LOOT_ROLL_WON = "|HlootHistory:%1$d|h[Loot]|h: %3$s went to %2$s."
    LOOT_ITEM_MULTIPLE = "%s receives loot: %sx%d."
    event("CHAT_MSG_LOOT", "|HlootHistory:99|h[Loot]|h: " .. link .. " went to First Player.")
    event("CHAT_MSG_LOOT", "First Player receives loot: " .. link .. "x2.")
    assert(#iNIF.rollTracker.history == 1 and iNIF.rollTracker.players["first player"].wins == 1,
        "a localized winner and its stacked receipt still resolve as one win")
    print("PASS: localized roll winners and single or stacked disenchant receipts")
end

do
    reset()
    local expired, expiredFrame = start(69, link)
    enhance(expiredFrame)
    monitor(expiredFrame)
    local _, pendingFrame = start(70, variant)
    enhance(pendingFrame)
    monitor(pendingFrame)
    function GetLootRollTimeLeft(id)
        if id == 69 then return -1 end
        if id == 70 then return 1500 end
        return hidden
    end
    local _, restrictedFrame = start(71, link:gsub("item:123", "item:124"))
    enhance(restrictedFrame)
    monitor(restrictedFrame)
    iNIF.eventFrame:OnUpdate(0.5)
    assert(not iNIF.activeRolls[69] and iNIF.recentlyCompletedRolls[1].roll == expired,
        "timer expiry preserves the same recently completed tracking as a cancellation")
    assert(#submissions == 1 and submissions[1].id == 70 and submissions[1].choice == 2,
        "expired and protected timers do not interfere with another roll's valid fallback")
    event("CANCEL_LOOT_ROLL", 69)
    assert(#iNIF.recentlyCompletedRolls == 1, "a later cancellation must not record the expired roll twice")
    local nextCopy = start(72, link)
    event("CHAT_MSG_LOOT", "First Player has selected Need for: " .. link)
    assert(nextCopy.ambiguousItem and not nextCopy.choicePlayers,
        "late choices from an expired identical copy cannot leak into the new roll")
    print("PASS: expiry retains duplicate-roll context and leaves other timers independent")
end

do
    reset()
    GameTooltip = { IsOwned = function() return false end }
    local function enter(name, map, kind)
        dungeonName, dungeonMap, currentInstanceType = name, map, kind or (name and "party")
        event("PLAYER_ENTERING_WORLD", false, false)
    end

    enter("Ragefire Chasm", 389)
    local runs = iNIFCharDB.dungeonRolls
    local firstRun = runs[1]
    assert(#runs == 1 and firstRun.dungeon == "Ragefire Chasm" and firstRun.mapID == 389)
    restrictInstanceInfo = true
    local firstRoll = start(80, link)
    assert(firstRoll.tracker == firstRun, "a roll can use the confirmed run when instance info is unavailable")
    restrictInstanceInfo = false
    event("CHAT_MSG_LOOT", "First Player has selected Greed for: " .. link)
    event("CHAT_MSG_SYSTEM", "First Player has selected Greed for: " .. link)
    event("CHAT_MSG_LOOT", "Second Player passed on: " .. link)
    event("CHAT_MSG_LOOT", "Local Player has selected Need for: " .. link)
    assert(firstRun.totalRolls == 3 and firstRun.players["first player"].greeds == 1
        and firstRun.players["second player"].passes == 1 and firstRun.players["local player"].needs == 1)

    event("PLAYER_ENTERING_WORLD", false, false)
    event("PLAYER_ENTERING_WORLD", false, true)
    assert(#runs == 1 and runs[1] == firstRun and not firstRun.endedAt,
        "same-map loading and reload keep the open dungeon run")

    event("CANCEL_LOOT_ROLL", 80)
    enter(nil)
    assert(firstRun.endedAt ~= nil, "leaving closes the run")
    advance(1)
    enter("Ragefire Chasm", 389)
    local secondRun = runs[1]
    assert(#runs == 2 and secondRun ~= firstRun, "re-entering the same dungeon starts another run")
    event("CHAT_MSG_LOOT", "Third Player has selected Greed for: " .. link)
    assert(firstRun.totalRolls == 4 and firstRun.players["third player"].greeds == 1
        and secondRun.totalRolls == 0 and #submissions == 0,
        "a late choice is saved to the original run without restarting monitoring")
    event("CHAT_MSG_LOOT", "First Player won: " .. link)
    event("CHAT_MSG_LOOT", "First Player receives loot: " .. link .. "x2.")
    assert(#firstRun.history == 1 and firstRun.players["first player"].wins == 1 and #secondRun.history == 0,
        "a late winner belongs to the original run and is counted once")

    enter("Example Raid", 409, "raid")
    local raidLink = link:gsub("item:123", "item:864")
    start(81, raidLink)
    event("CHAT_MSG_LOOT", "First Player won: " .. raidLink)
    assert(#runs == 2 and secondRun.endedAt and #iNIF.rollTracker.history == 1,
        "other group loot is tracked for the session without consuming a dungeon slot")

    iNIF.ToggleRollTracker()
    local tracker = iNIF.rollTrackerWindow
    assert(tracker:IsShown() and tracker.selected == secondRun)
    local sidebar = tracker.children[2]
    assert(#sidebar.children == 4)
    sidebar.children[3]:OnClick()
    assert(tracker.selected == firstRun)
    local details = tracker.children[3]
    local content = details.children[1].children[1]
    assert(content.children[1].labels[2].text == "Need", "the selected run shows decision counts")
    assert(content.children[2].labels[7].text == "—", "old runs keep their choice totals and show no dice average")
    details.children[5]:OnClick()
    assert(content.children[2].itemLink == link, "the Loot Won view shows the selected run's item links")
    assert(content.children[1].labels[3].text == iNIF.L.RollTrackerRollType
        and content.children[2].labels[3].text == iNIF.L.RollTrackerGreed,
        "Loot Won shows the recorded winning choice from a saved dungeon run")
    details.children[3]:OnClick()
    sidebar.children[4]:OnClick()
    assert(tracker.selected == iNIF.rollTracker)
    details.children[5]:OnClick()
    assert(content.children[2].labels[3].text == "—", "an unrecorded winning choice is shown as unknown")
    event("CHAT_MSG_LOOT", "First Player has selected Greed for: " .. raidLink)
    advance(0)
    assert(content.children[2].labels[3].text == iNIF.L.RollTrackerGreed,
        "a late winning choice updates the open Loot Won tab")
    details.children[3]:OnClick()
    iNIF.ToggleRollTracker()
    assert(not tracker:IsShown())

    for index = 1, 10 do
        enter("Test Dungeon " .. index, 500 + index)
        if index < 10 then enter(nil) end
    end
    assert(#runs == 10 and runs[1].dungeon == "Test Dungeon 10" and runs[10].dungeon == "Test Dungeon 1",
        "the 11th run evicts the oldest entry without touching the latest ten")
    iNIF.InitializeDatabases()
    event("PLAYER_ENTERING_WORLD", true, false)
    assert(iNIFCharDB.dungeonRolls == runs and #runs == 10 and not runs[1].endedAt,
        "login in the saved active dungeon continues that run")

    enter(nil)
    iNIFCharDB.rollTracker = false
    enter("Untracked Dungeon", 300)
    assert(runs[1].dungeon == "Test Dungeon 10", "disabled tracker does not create a run")
    iNIFCharDB.rollTracker = true
    iNIF.UpdateDungeonRollRun()
    assert(runs[1].dungeon == "Untracked Dungeon" and #runs == 10)

    iNIFCharDB.quickLoot["Test Item"] = 2
    local quickLink = link:gsub("item:123", "item:234")
    local quickRoll = start(82, quickLink)
    assert(quickRoll.processed and #submissions == 1 and submissions[1].choice == 2,
        "QuickLoot submits once immediately")
    assert(iNIFCharDB.quickLootLinks["Test Item"] == quickLink,
        "a roll with a readable link upgrades the existing name-only rule")
    event("CHAT_MSG_LOOT", "Local Player has selected Greed for: " .. quickLink)
    event("CANCEL_LOOT_ROLL", 82)
    event("CHAT_MSG_LOOT", "Local Player won: " .. quickLink)
    assert(runs[1].players["local player"].greeds == 1 and runs[1].players["local player"].wins == 1,
        "QuickLoot keeps confirmed history after automatic submission")
    iNIFCharDB.quickLoot["Test Item"] = nil
    iNIFCharDB.quickLootLinks["Test Item"] = nil
    print("PASS: per-dungeon rolls, repeated runs, reload and login, late winners, tracker selection, and last-ten retention")
end

do
    reset()
    iNIFCharDB.rollTracker = false
    local originalInfo, originalRoll = GetLootRollItemInfo, RollOnLoot
    local originalConfirm, originalHide = ConfirmLootRoll, StaticPopup_Hide
    local confirmed, dismissed = {}, {}
    local bindOnPickup, canNeed, canGreed = true, true, true
    local confirmDuringRoll, confirmAllowed = false, true
    local quickLoot, ruleLinks = iNIFCharDB.quickLoot, iNIFCharDB.quickLootLinks
    quickLoot["Test Item"], ruleLinks["Test Item"] = 1, link
    function GetLootRollItemInfo() return 1, "Test Item", 1, 2, bindOnPickup, canNeed, canGreed end
    function RollOnLoot(id, choice)
        originalRoll(id, choice)
        if confirmDuringRoll then event("CONFIRM_LOOT_ROLL", id, choice) end
    end
    function ConfirmLootRoll(id, choice)
        if not confirmAllowed then error("confirmation unavailable") end
        confirmed[#confirmed + 1] = { id = id, choice = choice }
    end
    function StaticPopup_Hide(kind, id)
        assert(kind == "CONFIRM_LOOT_ROLL")
        dismissed[#dismissed + 1] = id
    end
    local function quickStart(id, itemLink)
        itemLinks[id] = itemLink or link
        event("START_LOOT_ROLL", id, 60000)
    end

    confirmDuringRoll = true
    quickStart(120)
    assert(#confirmed == 1 and confirmed[1].id == 120 and confirmed[1].choice == 1
        and not iNIF.activeRolls[120], "QuickLoot confirms Need even with the Roll Tracker off")
    advance(0.01)
    assert(#dismissed == 1 and dismissed[1] == 120, "only the accepted roll's dialog is dismissed")

    confirmDuringRoll = false
    quickLoot["Test Item"] = 2
    quickStart(121)
    quickStart(122)
    event("CONFIRM_LOOT_ROLL", 121, 1)
    event("CONFIRM_LOOT_ROLL", 122, 2)
    event("CONFIRM_LOOT_ROLL", 122, 2)
    event("CONFIRM_LOOT_ROLL", 121, 2)
    assert(#confirmed == 3 and confirmed[2].id == 122 and confirmed[3].id == 121,
        "identical drops each confirm once, for the matching roll ID and Greed choice")

    quickStart(123, link:gsub("item:123", "item:234"))
    event("CONFIRM_LOOT_ROLL", 123, 2)
    bindOnPickup = false
    quickStart(124)
    event("CONFIRM_LOOT_ROLL", 124, 2)
    bindOnPickup, canGreed = true, false
    quickStart(125)
    event("CONFIRM_LOOT_ROLL", 125, 2)
    canGreed = true
    quickStart(126)
    event("CANCEL_LOOT_ROLL", 126)
    event("CONFIRM_LOOT_ROLL", 126, 2)
    quickStart(127)
    event("CANCEL_ALL_LOOT_ROLLS")
    event("CONFIRM_LOOT_ROLL", 127, 2)
    quickStart(128)
    quickLoot["Test Item"] = 3
    event("CONFIRM_LOOT_ROLL", 128, 2)
    quickStart(129)
    event("CONFIRM_LOOT_ROLL", 129, 2)
    event("CANCEL_LOOT_ROLL", 129)
    assert(#confirmed == 3, "different items, BoE items, unavailable choices, cancelled rolls, and Monitor stay manual")

    quickLoot["Test Item"], confirmAllowed = 2, false
    quickStart(130)
    event("CONFIRM_LOOT_ROLL", 130, 2)
    advance(0.01)
    assert(#confirmed == 3 and #dismissed == 3, "an unavailable confirmation leaves the game dialog open")
    confirmAllowed = true
    quickStart(131)
    advance(60.01)
    event("CONFIRM_LOOT_ROLL", 131, 2)
    assert(#confirmed == 3, "expired confirmations stay manual")

    quickLoot["Test Item"], ruleLinks["Test Item"] = nil, nil
    GetLootRollItemInfo, RollOnLoot = originalInfo, originalRoll
    ConfirmLootRoll, StaticPopup_Hide = originalConfirm, originalHide
    print("PASS: QuickLoot confirms only eligible bind-on-pickup Need and Greed rolls")
end

do
    reset()
    iNIFCharDB.rollTracker = false
    local originalRoll, originalRemove = RollOnLoot, GroupLootContainer_RemoveFrame
    local quickLoot = iNIFCharDB.quickLoot
    local visible = {}
    for id = 200, 203 do
        local _, frame = start(id, link:gsub("item:123", "item:" .. id))
        enhance(frame)
        visible[#visible + 1] = frame
    end
    quickLoot["Test Item"] = 2
    itemLinks[204] = link
    GroupLootContainer.waitingRolls = { { rollID = 204, rollTime = 60000 }, { rollID = 205, rollTime = 60000 } }
    event("START_LOOT_ROLL", 204, 60000)
    assert(#submissions == 1 and submissions[1].id == 204, "QuickLoot still submits the queued fifth item")
    event("CANCEL_LOOT_ROLL", 204)
    assert(#GroupLootContainer.waitingRolls == 1 and GroupLootContainer.waitingRolls[1].rollID == 205,
        "a completed queued roll is removed without discarding the next item")
    advance(0.01)
    for _, frame in ipairs(visible) do assert(frame:IsShown(), "unrelated visible loot remains available") end

    itemLinks[206] = link
    function RollOnLoot(id, choice)
        originalRoll(id, choice)
        event("CANCEL_LOOT_ROLL", id)
    end
    event("START_LOOT_ROLL", 206, 60000)
    -- Simulate native insertion/promotion after a synchronous cancellation.
    table.insert(GroupLootContainer.waitingRolls, { rollID = 206, rollTime = 60000 })
    local stale = widget()
    stale.rollID = 206
    stale:Show()
    GroupLootContainer.rollFrames[206] = stale
    local removals = 0
    function GroupLootContainer_RemoveFrame(container, frame)
        assert(frame == stale and frame.rollID == 206)
        removals = removals + 1
        frame:Hide()
        container.rollFrames[206] = nil
        local nextRoll = table.remove(container.waitingRolls, 1)
        if nextRoll then
            frame.rollID = nextRoll.rollID
            container.rollFrames[frame.rollID] = frame
            frame:Show()
        end
    end
    advance(0.01)
    assert(removals == 1 and stale:IsShown() and stale.rollID == 205 and #GroupLootContainer.waitingRolls == 0,
        "late stale frames are released through Blizzard's container and the next roll can use the slot")

    GroupLootContainer_RemoveFrame = originalRemove
    function RollOnLoot() return false end
    itemLinks[207] = link
    event("START_LOOT_ROLL", 207, 60000)
    assert(iNIF.activeRolls[207] and not iNIF.activeRolls[207].processed,
        "failed QuickLoot stays available even when history tracking is disabled")
    local manual = widget()
    manual.rollID = 207
    manual:Show()
    GroupLootContainer.rollFrames[207] = manual
    enhance(manual)
    advance(0.2)
    assert(iNIF.activeRolls[207].frame == manual, "a manually available queued roll attaches to its new frame")
    quickLoot["Test Item"] = nil
    event("CANCEL_LOOT_ROLL", 208)
    itemLinks[208] = link
    event("START_LOOT_ROLL", 208, 60000)
    table.insert(GroupLootContainer.waitingRolls, { rollID = 208, rollTime = 60000 })
    advance(0.01)
    assert(GroupLootContainer.waitingRolls[1].rollID == 208 and iNIF.activeRolls[208],
        "a new roll with a reused ID is immune to the previous cancellation callback")
    event("CANCEL_ALL_LOOT_ROLLS")
    assert(not next(iNIF.activeRolls), "global cancellation clears outstanding roll monitoring")
    RollOnLoot = originalRoll
    print("PASS: four visible rolls and a queued QuickLoot, late cancellation/frame reuse, and manual fallback after a failed automatic choice")
end

do
    reset()
    dungeonName, dungeonMap, currentInstanceType = "Dice Test Dungeon", 301, "party"
    event("PLAYER_ENTERING_WORLD", false, false)
    local run = iNIFCharDB.dungeonRolls[1]
    Enum = { EncounterLootDropRollState = { NeedMainSpec = 0, NeedOffSpec = 1, Greed = 3, NoRoll = 4, Pass = 5 } }
    local queries = 0
    local drops = {
        [900] = {
            itemHyperlink = link,
            winner = { playerName = "First Player", state = 0, roll = 19 },
            rollInfos = {
                { playerName = "First Player", state = 0, roll = 19 },
                { playerName = "Second Player", state = 5, roll = 100 },
                { playerName = "Third Player", state = 3, roll = hidden },
                { playerName = "Fourth Player", state = 4, roll = 99 },
            },
        },
        [901] = {
            itemHyperlink = link,
            rollInfos = {
                { playerName = "First Player", state = 1, roll = 91 },
                { isSelf = true, state = 0, roll = 100, isWinner = true },
            },
        },
    }
    C_LootHistory = { GetSortedInfoForDrop = function(encounter, key)
        assert(encounter == 77 and type(key) == "number", "only safe IDs reach loot history")
        queries = queries + 1
        return drops[key]
    end }
    local first = start(90, link, 900)
    local second, secondFrame = start(91, link, 901)
    enhance(secondFrame)
    assert(first.ambiguousItem and second.ambiguousItem)

    event("LOOT_HISTORY_UPDATE_DROP", 77, hidden)
    event("LOOT_HISTORY_UPDATE_DROP", hidden, 900)
    event("LOOT_HISTORY_UPDATE_DROP", 77, 999)
    assert(queries == 0, "restricted and unmatched IDs do not query history")
    event("LOOT_HISTORY_UPDATE_DROP", 77, 901)
    event("LOOT_HISTORY_UPDATE_DROP", 77, 901)
    assert(#run.history == 1 and run.players["local player"].wins == 1)

    event("CANCEL_LOOT_ROLL", 90)
    advance(20)
    event("LOOT_HISTORY_UPDATE_DROP", 77, 900)
    local firstPlayer, secondPlayer, thirdPlayer = run.players["first player"], run.players["second player"], run.players["third player"]
    assert(firstPlayer.needs == 2 and firstPlayer.diceCount == 2 and firstPlayer.diceTotal == 110,
        "each physical copy contributes its own choice and numeric result, including late updates")
    assert(secondPlayer.passes == 1 and not secondPlayer.diceCount and not run.players["fourth player"],
        "passes and undecided players do not contribute to dice averages")
    assert(thirdPlayer.greeds == 1 and not thirdPlayer.diceCount)
    drops[900].rollInfos[3].roll = 33
    event("LOOT_HISTORY_UPDATE_DROP", 77, 900)
    assert(thirdPlayer.greeds == 1 and thirdPlayer.diceCount == 1 and thirdPlayer.diceTotal == 33,
        "a later score fills a known choice once after a late winner and a restricted score")

    local chatLink = link:gsub("item:123", "item:691")
    start(92, chatLink, 902)
    LOOT_ROLL_ROLLED_NEED = "|HlootHistory:%1$d|h[Loot]|h: %4$s rolled %2$d for %3$s."
    LOOT_ROLL_YOU_WON_NO_SPAM_GREED = "|HlootHistory:%1$d|h[Loot]|h: Won %3$s with Greed (%2$d)."
    event("CHAT_MSG_LOOT", "First Player has selected Need for: " .. chatLink)
    event("CHAT_MSG_LOOT", "|HlootHistory:902|h[Loot]|h: First Player rolled 60 for " .. chatLink .. ".")
    event("CHAT_MSG_SYSTEM", "|HlootHistory:902|h[Loot]|h: First Player rolled 60 for " .. chatLink .. ".")
    event("CHAT_MSG_LOOT", "|HlootHistory:902|h[Loot]|h: Won " .. chatLink .. " with Greed (45).")
    drops[902] = {
        itemHyperlink = chatLink,
        rollInfos = { { playerName = "First Player", state = 0, roll = 60 } },
        winner = { isSelf = true, state = 3, roll = 45 },
    }
    event("LOOT_HISTORY_UPDATE_DROP", 77, 902)
    assert(firstPlayer.needs == 3 and firstPlayer.diceCount == 3 and firstPlayer.diceTotal == 170,
        "one result from both channels and loot history counts once after the original choice")
    assert(#run.history == 3 and run.players["local player"].greeds == 1 and run.totalRolls == 7,
        "a localized compact winner captures the roll and win once")
    assert(#submissions == 0, "dice and loot-history events only update the tracker")

    iNIF.ToggleRollTracker()
    local tracker = iNIF.rollTrackerWindow
    local details = tracker.children[3]
    local content = details.children[1].children[1]
    local totals = content.children[6].labels
    assert(totals[1].text == "Group Total" and totals[2].text == "4" and totals[3].text == "2"
        and totals[4].text == "1" and totals[5].text == "7" and totals[6].text == "6"
        and totals[7].text == "58.0" and totals[8].text == "3",
        "tracker displays summed choices and a weighted average from the six numeric rolls")
    local averageHeader = content.children[1].children[7]
    averageHeader:OnClick()
    assert(content.children[2].labels[1].text == "Local Player" and content.children[5].labels[1].text == "Second Player",
        "average sorting puts unreadable scores after recorded averages")
    averageHeader:OnClick()
    assert(content.children[2].labels[1].text == "Third Player" and content.children[5].labels[1].text == "Second Player",
        "clicking the same header reverses recorded averages")

    local incomingLabel = CHAT_MSG_WHISPER
    CHAT_MSG_WHISPER = "Incoming Whisper"
    tracker.shareButton:OnClick()
    local report = assert(tracker.shareWindow)
    assert(report:IsShown() and #report.lines == 5
        and report.lines[1] == "[iNIF] Dice Test Dungeon · Players"
        and report.lines[2] == "• Third Player — Rolls 1 / Avg 33.0 / Won 0 · Need 0 / Greed 1 / Pass 0"
        and report.lines[5]:find("Second Player", 1, true),
        "the Players report puts the dungeon in a single header and follows the displayed sort")
    local send = ChildWithText(report, iNIF.L.RollReportSend)
    assert(not FindChildWithText(report, "-") and not FindChildWithText(report, "+"),
        "the report has no player count selector")
    local lines = { unpack(report.lines) }
    for index = #lines + 1, 26 do lines[index] = "[iNIF] Player " .. index end
    report:Open(lines, iNIF.L.RollTrackerPlayers, "Dice Test Dungeon")
    assert(report.reportText == table.concat(lines, "\n"), "the preview includes the entire report")

    local draft = "Existing chat text"
    local savedChatUtil = ChatFrameUtil
    local chatBox = {
        GetText = function() return draft end,
        Insert = function(_, text) draft = draft .. text end,
    }
    ChatFrameUtil = { GetActiveWindow = function() return chatBox end }
    local sent = {}
    C_ChatInfo = { SendChatMessage = function(line, chatType, _, target)
        sent[#sent + 1] = { line, chatType, target }
    end }
    local savedIsInGuild = IsInGuild
    function IsInGuild() return true end
    function GetChannelList() return 1, "General", false, 2, "Trade", false, 7, "Friends", false end
    ChildWithText(report, "Party"):OnClick()
    assert(not reportChannelChoices["1. General"] and not reportChannelChoices["2. Trade"]
        and not reportChannelChoices["7. Friends"], "public and custom channels are excluded")
    reportChannelChoices["Guild"]()
    assert(#sent == 0, "selecting a destination never sends the report")
    send:OnClick()
    assert(draft == "Existing chat text" and not report:IsShown(), "sending preserves the chat draft and closes the report")
    assert(#sent == #report.lines, "one click sends the selected report")
    for index, expected in ipairs(report.lines) do
        assert(sent[index][1] == expected and sent[index][2] == "GUILD" and sent[index][3] == nil,
            "the selected guild channel receives each report line in order")
    end

    details.children[4]:OnClick()
    local highlights = details.children[2].children[1]
    assert(highlights.children[1].value.text == "100" and highlights.children[1].owner.text == "Local Player"
        and highlights.children[2].value.text == "19" and highlights.children[2].owner.text == "First Player"
        and highlights.children[3].value.text == "1" and highlights.children[4].value.text == "0",
        "highlights show the highest and lowest rolls, their owners, and the count of 100s and 1s")
    for index, count in ipairs({ "1", "1", "2", "0", "2" }) do
        assert(highlights.children[index + 4].count.text == count, "roll distribution counts each score once")
    end
    tracker.shareButton:OnClick()
    local localHighlights = "• Local Player — High 100 / Low 45 · 100 ×1 / 1 ×0"
    assert(#report.lines == 4 and report.lines[1] == "[iNIF] Dice Test Dungeon · Highlights"
        and report.reportText:find(localHighlights, 1, true)
        and not report.reportText:find("Second Player", 1, true),
        "the Highlights report gives each player with dice data their own high, low, and natural rolls")
    local channel = ChildWithText(report, "Party")
    local recipient
    for _, child in ipairs(report.children) do
        if child.kind == "EditBox" then recipient = child end
    end
    assert(recipient and not recipient:IsShown(), "the recipient field stays hidden for party chat")
    channel:OnClick()
    assert(reportChannelChoices[iNIF.L.RollReportSay] and not reportChannelChoices["Incoming Whisper"],
        "the channel list includes Say and uses the outgoing Whisper label")
    reportChannelChoices[iNIF.L.RollReportWhisper]()
    assert(recipient:IsShown() and not send:IsEnabled() and channel:GetText() == iNIF.L.RollReportWhisper,
        "selecting Whisper reveals the recipient field and requires a name")
    channel:OnClick()
    reportChannelChoices[iNIF.L.RollReportSay]()
    assert(not recipient:IsShown() and send:IsEnabled(), "switching to Say hides the recipient field")
    channel:OnClick()
    reportChannelChoices[iNIF.L.RollReportWhisper]()
    recipient:SetText("  First Player  ")
    recipient:OnTextChanged()
    assert(send:IsEnabled(), "entering the full Forever name enables whispering")
    -- Advance report timers independently of any deferred loot-frame work.
    local rollTimers, rollTime = timers, now
    timers = {}
    sent = {}
    local highlightsReport = report.lines
    local sendChat = C_ChatInfo.SendChatMessage
    C_ChatInfo.SendChatMessage = function(...)
        if #sent == 1 then return false end
        sendChat(...)
    end
    send:OnClick()
    report:OnEvent("CHAT_MSG_WHISPER_INFORM", sent[1][1], "First-Player-Forever")
    advance(2.7)
    assert(#sent == 1 and sent[1][2] == "WHISPER" and sent[1][3] == "First Player"
        and report:IsShown() and not send:IsEnabled() and report.reportText:find(report.lines[2], 1, true)
        and not report.reportText:find(report.lines[1], 1, true),
        "if the chat rejects a line, the unsent lines remain available to copy")
    send:OnClick()
    assert(#sent == 1, "another click cannot resend the lines that already went out")

    local function prepareWhisper(linesToSend)
        report:Open(linesToSend, iNIF.L.RollTrackerPlayers, "Dice Test Dungeon")
        ChildWithText(report, "Party"):OnClick()
        reportChannelChoices[iNIF.L.RollReportWhisper]()
        recipient:SetText("First Player")
        recipient:OnTextChanged()
    end

    local tenPlayerReport, sendTimes = {}, {}
    for index = 1, 11 do tenPlayerReport[index] = lines[index] end
    sent = {}
    C_ChatInfo.SendChatMessage = function(...)
        -- Model a server that silently drops a fifth whisper in ten seconds.
        local recent = 0
        for _, sentAt in ipairs(sendTimes) do
            if now - sentAt < 10 then recent = recent + 1 end
        end
        if recent >= 4 then return end
        sendTimes[#sendTimes + 1] = now
        sendChat(...)
    end
    prepareWhisper(tenPlayerReport)
    advance(3)
    send:OnClick()
    assert(#sent == 1 and sent[1][1] == tenPlayerReport[1] and not send:IsEnabled(),
        "the header goes first and duplicate send clicks are disabled")
    report:OnEvent("CHAT_MSG_WHISPER_INFORM", hidden, "First Player")
    report:OnEvent("CHAT_MSG_WHISPER_INFORM", tenPlayerReport[1], "Wrong Player")
    advance(4)
    assert(#sent == 1, "unrelated or unreadable echoes cannot advance the report")
    report:OnEvent("CHAT_MSG_WHISPER_INFORM", tenPlayerReport[1], "First-Player-InternalRealm")
    report:Hide()
    advance(2.5)
    assert(#sent == 1)
    advance(0.2)
    report:Open({ "Another report" }, "Another title", "Another dungeon")
    assert(report.lines == tenPlayerReport, "reopening the popup cannot replace an in-flight whisper report")
    for index = 2, #tenPlayerReport do
        assert(#sent == index and sent[index][1] == tenPlayerReport[index] and sent[index][3] == "First Player",
            "each row is received in order within the whisper budget")
        report:OnEvent("CHAT_MSG_WHISPER_INFORM", sent[index][1], "First Player")
        if index < #tenPlayerReport then advance(2.7) end
    end
    assert(not report:IsShown(), "the report closes after all ten player rows are echoed")

    sent = {}
    C_ChatInfo.SendChatMessage = sendChat
    prepareWhisper(highlightsReport)
    advance(3)
    send:OnClick()
    report:OnEvent("CHAT_MSG_WHISPER_INFORM", sent[1][1], "First Player")
    advance(2.7)
    report:Hide()
    advance(16)
    report:Open({ "Another report" }, "Another title", "Another dungeon")
    assert(#sent == 2 and report:IsShown() and not send:IsEnabled()
        and report.reportText == table.concat(highlightsReport, "\n", 2),
        "a silently dropped row stops the queue and restores the copyable remainder after reopening")
    timers, now = rollTimers, rollTime
    C_ChatInfo, GetChannelList = nil, nil
    IsInGuild = savedIsInGuild
    CHAT_MSG_WHISPER = incomingLabel
    ChatFrameUtil = savedChatUtil
    report:Hide()

    local previousRun = iNIFCharDB.dungeonRolls[2]
    previousRun.players["first player"] = { name = "First Player", needs = 1, greeds = 0, passes = 0,
        wins = 0, diceCount = 1, diceTotal = 90 }
    dungeonName, dungeonMap = "Second Dice Dungeon", 302
    event("PLAYER_ENTERING_WORLD", false, false)
    local nextLink = link:gsub("item:123", "item:692")
    start(93, nextLink, 903)
    drops[903] = { itemHyperlink = nextLink, rollInfos = { { playerName = "First Player", state = 3, roll = 1 } } }
    event("LOOT_HISTORY_UPDATE_DROP", 77, 903)
    tracker.shareButton:OnClick()
    assert(report:IsShown(), "reports are available for a selected run")
    tracker.children[2].children[1]:OnClick()
    assert(not report:IsShown() and not tracker.shareButton:IsShown() and not tracker.shareButton:IsEnabled(),
        "switching to All Dungeons closes an open report and hides Highlights sharing")
    assert(highlights.children[1].value.text == "100" and highlights.children[2].value.text == "1"
        and highlights.children[4].value.text == "1" and highlights.children[5].count.text == "2",
        "All Dungeons combines extremes, natural rolls, and distribution across saved runs")
    details.children[3]:OnClick()
    local combined = content.children[6].labels
    assert(combined[6].text == "8" and combined[7].text == "54.9",
        "the combined table includes older recorded scores and weights the average by sample count")
    tracker.shareButton:OnClick()
    assert(not report:IsShown() and not tracker.shareButton:IsShown() and not tracker.shareButton:IsEnabled(),
        "All Dungeons Players cannot link combined stats")
    details.children[5]:OnClick()
    assert(content.children[1].labels[1].text:find("Dice Test Dungeon", 1, true)
        and content.children[3].itemLink == chatLink,
        "All Dungeons groups loot by run and keeps the newest win first")
    for _, row in ipairs(content.children) do
        if row:IsShown() then assert(not row.linkButton or not row.linkButton:IsShown()) end
    end
    tracker.children[2].children[3]:OnClick()
    assert(content.children[2].linkButton:IsShown(),
        "returning to an individual run restores the loot link on a reused row")
    iNIF.ToggleRollTracker()
    print("PASS: keyed results, weighted averages, sorting, roll highlights, and combined dungeon history")
    print("PASS: one-click Players and Highlights reports send all selected report lines to the chosen destination and preserve drafts")
end

do
    local shift = false
    function IsShiftKeyDown() return shift end
    local launcher = assert(iNIF.MinimapDataObject)
    local checkbox = widget()
    checkbox:Show()
    iNIF.CheckboxRegistry.enabled[1] = checkbox
    iNIFDB.enabled = true
    launcher:OnClick("LeftButton")
    assert(iNIF.rollTrackerWindow:IsShown() and iNIFDB.enabled)
    launcher:OnClick("LeftButton")
    assert(not iNIF.rollTrackerWindow:IsShown())
    shift = true
    launcher:OnClick("LeftButton")
    assert(not iNIFDB.enabled and checkbox:GetChecked() == false and not iNIF.rollTrackerWindow:IsShown())
    launcher:OnClick("LeftButton")
    assert(iNIFDB.enabled and checkbox:GetChecked() == true)
    iNIF.SettingsFrame = widget()
    shift = false
    launcher:OnClick("RightButton")
    assert(iNIF.SettingsFrame:IsShown())
    launcher:OnClick("RightButton")
    assert(not iNIF.SettingsFrame:IsShown(), "right-click closes the open settings window")
    local tooltipLines = {}
    launcher.OnTooltipShow({ SetText = function() end, Show = function() end,
        AddLine = function(_, line) tooltipLines[#tooltipLines + 1] = line end })
    assert(tooltipLines[2] == iNIF.L.TooltipLeftClick .. iNIF.L.RollTrackerShowButton)
    assert(tooltipLines[3] == iNIF.L.TooltipRightClick .. iNIF.L.TooltipToggleSettings)
    assert(tooltipLines[4] == iNIF.L.TooltipShiftLeftClick .. iNIF.L.TooltipToggleAddon)
    print("PASS: minimap clicks toggle the Roll Tracker, addon, and settings as labeled")
end

do
    reset()
    local inParty = true
    local restrictedRoles, unfamiliarHealName = false, false
    local healRole = "HEALER"
    function GetNumGroupMembers() return inParty and 3 or 0 end
    function UnitName(unit)
        if unit == "player" then return "Local Player" end
        if unit == "party1" then return "Tank", "Player" end
        if unit == "party2" then return "Heal" end
    end
    function GetUnitName(unit, full)
        if unit == "party2" and full then
            return unfamiliarHealName and "Unrelated Player" or "Heal Player-Forever"
        end
    end
    function UnitGUID(unit)
        return ({ player = "Player-Local", party1 = "Player-Tank", party2 = "Player-Heal" })[unit]
    end
    function UnitClass(unit)
        return nil, ({ player = "MAGE", party1 = "WARRIOR", party2 = "PRIEST" })[unit]
    end
    function UnitGroupRolesAssigned(unit)
        if restrictedRoles and unit ~= "player" then return hidden end
        return ({ player = "DAMAGER", party1 = "TANK", party2 = healRole })[unit]
    end
    function CreateAtlasMarkup(atlas) return "<" .. atlas .. ">" end
    RAID_CLASS_COLORS = {
        MAGE = { colorStr = "ff3fc7eb" }, WARRIOR = { colorStr = "ffc69b6d" }, PRIEST = { colorStr = "ffffffff" },
    }
    local tank = "<groupfinder-icon-role-micro-tank> |cffc69b6dTank Player|r"
    local healer = "<groupfinder-icon-role-micro-heal> |cffffffffHeal Player|r"
    local damage = "<groupfinder-icon-role-micro-dps> |cff3fc7ebLocal Player|r"
    Enum = {
        EncounterLootDropRollState = { NeedMainSpec = 0, NeedOffSpec = 1, Greed = 3, Pass = 5 },
    }
    local uniqueLink = link:gsub("item:123", "item:710")
    dungeonName, dungeonMap, currentInstanceType = "Role Test Dungeon", 703, "party"
    event("PLAYER_ENTERING_WORLD", false, false)
    event("GROUP_ROSTER_UPDATE")
    restrictedRoles = true
    local run = iNIFCharDB.dungeonRolls[1]
    local getItemInfo = GetLootRollItemInfo
    function GetLootRollItemInfo(id)
        if id == 110 then return 1, "Test Item", 2, 2 end
        return getItemInfo(id)
    end
    local _, firstFrame = start(110, uniqueLink, 910)
    GetLootRollItemInfo = getItemInfo
    GameTooltip = widget()
    function GameTooltip:IsOwned(button) return self.owner == button end
    enhance(firstFrame)
    for _, child in ipairs(firstFrame.children) do
        assert(child:GetText() ~= iNIF.L.RollShareButton, "the live loot frame has no Link button")
    end
    GameTooltip.owner = firstFrame.NeedButton
    GameTooltip:Show()
    firstFrame.NeedButton:OnEnter()
    local tooltip = assert(iNIFLootChoiceTooltip)
    assert(tooltip.anchor == "ANCHOR_RIGHT" and tooltip.text == "Need (0)" and not GameTooltip:IsShown(),
        "the player list replaces the native loot button tooltip")
    GameTooltip.owner = firstFrame
    GameTooltip:Show()
    event("CHAT_MSG_LOOT", "Tank-Player-Forever has selected Need for: " .. uniqueLink)
    assert(GameTooltip:IsShown(), "updating the list leaves unrelated tooltips alone")
    GameTooltip:Hide()
    event("CHAT_MSG_SYSTEM", "Tank Player has selected Need for: " .. uniqueLink)
    event("CHAT_MSG_LOOT", "Heal Player has selected Greed for: " .. uniqueLink)
    event("CHAT_MSG_LOOT", "Local Player passed on: " .. uniqueLink)
    assert(tooltip.text == "Need (1)" and #tooltip.lines == 1 and tooltip.lines[1] == tank)
    firstFrame.NeedButton:OnLeave()
    firstFrame.GreedButton:OnEnter()
    assert(tooltip.text == "Greed (1)" and tooltip.lines[1] == healer,
        "both party members match their full Forever names and retain previously readable roles")
    event("ROLE_CHANGED_INFORM", "Heal-Player", "Local Player", "HEALER", "DAMAGER")
    assert(tooltip.lines[1]:find("groupfinder-icon-role-micro-dps", 1, true)
        and run.players["heal player"].role == "DAMAGER",
        "a readable group-role event updates a member whose unit role is temporarily restricted")
    restrictedRoles, healRole = false, "NONE"
    event("PLAYER_ROLES_ASSIGNED")
    assert(tooltip.lines[1] == "|cffffffffHeal Player|r" and run.players["heal player"].role == "NONE",
        "an explicitly cleared role refreshes the open tooltip and current tracker")
    healRole = "HEALER"
    event("PLAYER_REGEN_ENABLED")
    assert(tooltip.lines[1] == healer and run.players["heal player"].role == "HEALER",
        "roles refresh when they become readable again")
    firstFrame.GreedButton:OnLeave()
    firstFrame.NeedButton:OnEnter()
    C_LootHistory = { GetSortedInfoForDrop = function()
        return { rollInfos = {
            { playerName = "Tank Player", state = 0 },
            { playerName = "Heal Player", state = 0 },
            { isSelf = true, state = 5 },
        } }
    end }
    event("LOOT_HISTORY_UPDATE_DROP", 77, 910)
    assert(firstFrame.iNIF_NeedCount.text == "2" and firstFrame.iNIF_GreedCount.text == "0"
        and firstFrame.iNIF_PassCount.text == "1" and tooltip.text == "Need (2)",
        "loot history updates all live counters, reconciles chat choices, and avoids counting a player twice")
    firstFrame.NeedButton:OnLeave()
    assert(not tooltip:IsShown())
    firstFrame.GreedButton:OnEnter()
    assert(tooltip.text == "Greed (0)" and tooltip.lines[1] == iNIF.L.RollTooltipEmpty)
    firstFrame.PassButton:OnEnter()
    assert(tooltip.text == "Pass (1)" and tooltip.lines[1] == damage)
    firstFrame:Hide()
    assert(not tooltip:IsShown(), "hiding a roll closes its tooltip")

    event("CHAT_MSG_LOOT", "Tank Player won: " .. uniqueLink)
    event("CANCEL_LOOT_ROLL", 110)
    -- WoW's localized formats expose the score, item, then player to the handler.
    LOOT_ROLL_ROLLED_NEED = "%3$s rolled %1$d for %2$s"
    event("CHAT_MSG_LOOT", "Tank Player rolled 87 for " .. uniqueLink)
    assert(run.history[1].winnerChoice == "need" and run.history[1].winnerScore == 87,
        "a late dice result enriches its existing saved winner after the roll closes")
    inParty = false
    event("GROUP_ROSTER_UPDATE")
    assert(run.players["tank player"].class == "WARRIOR" and run.players["tank player"].role == "TANK")
    iNIF.ToggleRollTracker()
    local details = iNIF.rollTrackerWindow.children[3]
    local content = details.children[1].children[1]
    details.children[3]:OnClick()
    local hasTank
    for _, row in ipairs(content.children) do
        if row:IsShown() and row.labels[1].text == tank then hasTank = true end
    end
    assert(hasTank, "the Roll Tracker renders saved roles and class colors after the group changes")
    details.children[5]:OnClick()
    assert(content.children[2].labels[2].text == tank, "loot winners use the saved player details")
    assert(content.children[2].labels[3].text == iNIF.L.RollTrackerNeed, "a Need winner shows Need")
    local chatMessage
    C_ChatInfo = { SendChatMessage = function(message, chatType)
        assert(chatType == "SAY")
        chatMessage = message
    end }
    content.children[2].linkButton:OnClick()
    local report = iNIF.rollTrackerWindow.shareWindow
    assert(report:IsShown() and chatMessage == nil and #report.lines == 1
        and report.reportText:find("[Test Item]", 1, true) and not report.reportText:find("|H", 1, true),
        "the saved row opens the report with a plain item name in the preview")
    currentInstanceType = nil
    ChildWithText(report, "Party"):OnClick()
    reportChannelChoices[iNIF.L.RollReportSay]()
    assert(chatMessage == nil, "selecting Say waits for confirmation")
    ChildWithText(report, iNIF.L.RollReportSend):OnClick()
    currentInstanceType = "party"
    assert(chatMessage == "[iNIF] Tank Player won " .. uniqueLink
        .. " ×2 (Need 87) · Need 2 / Greed 0 / Pass 1 · Role Test Dungeon",
        "Say sends the clickable item link, winner, and roll details outside a dungeon")
    local oldMessage = iNIF.BuildLootRollReportLine({ winner = "Legacy Player", itemLink = uniqueLink })
    assert(oldMessage == "[iNIF] Legacy Player won " .. uniqueLink,
        "older saved winners share the item and winner without invented roll details")
    C_ChatInfo = nil
    print("PASS: saved winners share clickable items and available results after explicit confirmation")
    iNIF.ToggleRollTracker()

    inParty = true
    unfamiliarHealName = true
    iNIFCharDB.rollTracker, iNIFDB.showRollCounts = false, false
    local duplicateLink = link:gsub("item:123", "item:711")
    local _, firstCopy = start(111, duplicateLink, 911)
    enhance(firstCopy)
    local _, secondFrame = start(112, duplicateLink, 912)
    secondFrame.iNIF_NeedCount, secondFrame.iNIF_GreedCount, secondFrame.iNIF_PassCount = nil, nil, nil
    enhance(secondFrame)
    assert(not secondFrame.iNIF_NeedCount:IsShown(), "an enhanced frame starts with its disabled counters hidden")
    secondFrame.NeedButton:OnEnter()
    assert(tooltip.lines[1] == iNIF.L.RollTooltipIdentical)
    C_LootHistory = { GetSortedInfoForDrop = function(_, handle)
        return { rollInfos = { { playerName = "Heal Player", playerGUID = "Player-Heal", state = handle == 911 and 5 or 0 } } }
    end }
    event("LOOT_HISTORY_UPDATE_DROP", 77, 911)
    assert(tooltip.lines[1] == iNIF.L.RollTooltipIdentical)
    event("LOOT_HISTORY_UPDATE_DROP", 77, 912)
    assert(tooltip.text == "Need (1)" and tooltip.lines[1] == healer,
        "history matches a member by GUID if only the first name is readable on their unit")
    iNIFDB.showRollCounts = true
    iNIF.RefreshRollCountLabels()
    assert(firstCopy.iNIF_PassCount.text == "1" and firstCopy.iNIF_NeedCount.text == "0"
        and secondFrame.iNIF_NeedCount.text == "1" and secondFrame.iNIF_PassCount.text == "0",
        "turning counters on during a roll shows the choices already known for each copy")
    event("CANCEL_LOOT_ROLL", 112)
    assert(not tooltip:IsShown(), "canceling a hovered roll closes its tooltip")

    local reusedLink = link:gsub("item:123", "item:712")
    unfamiliarHealName = false
    start(113, reusedLink)
    secondFrame.rollID = 113
    GroupLootContainer.rollFrames[112] = nil
    GroupLootContainer.rollFrames[113] = secondFrame
    advance(0.2)
    secondFrame.NeedButton:OnEnter()
    assert(tooltip.text == "Need (0)" and tooltip.lines[1] == iNIF.L.RollTooltipEmpty
        and secondFrame.iNIF_NeedCount.text == "0" and secondFrame.iNIF_PassCount.text == "0",
        "reused frames read the current roll")
    secondFrame.NeedButton:OnLeave()
    LOOT_ROLL_ROLLED_GREED = "Greed Roll - %d for %s by %s"
    event("CHAT_MSG_LOOT", "Greed Roll - 86 for " .. reusedLink .. " by Heal Player")
    assert(secondFrame.iNIF_GreedCount.text == "1", "numeric-only loot messages update the live counters")
    print("PASS: live counters and tooltips use the same choices and saved player details stay tied to the correct roll")
end

do
    reset()
    iNIFDB.whatsNewSeenVersion = "0.6.1"
    event("PLAYER_LOGIN")
    assert(not iNIF.WhatsNewFrame, "What's New waits for login initialization")
    advance(0.51)
    local whatsNew = assert(iNIF.WhatsNewFrame)
    assert(whatsNew:IsShown(), "the login handler opens the new release highlights after an upgrade")
    whatsNew:Hide()
    reset()
    event("PLAYER_LOGIN")
    advance(0.51)
    assert(not whatsNew:IsShown() and iNIFDB.whatsNewSeenVersion == "0.7.2",
        "later logins honor the account's dismissal")
    print("PASS: login presents What's New once for this account and release")
end

do
    reset()
    iNIFCharDB.dungeonRolls = {}
    local originalUnitName, originalDead, originalGroupCount, originalInGroup = UnitName, UnitIsDeadOrGhost, GetNumGroupMembers, IsInGroup
    local originalResetMessage = INSTANCE_RESET_SUCCESS
    local dead, member, rosterUnavailable = false, "Same Player", false
    function UnitIsDeadOrGhost() return dead end
    function IsInGroup() return true end
    function GetNumGroupMembers() return 2 end
    function UnitName(unit)
        if unit == "player" then return "Local Player" end
        return rosterUnavailable and hidden or member
    end
    local function enterDungeon()
        dungeonName, dungeonMap, currentInstanceType = "Scholomance", 289, "party"
        event("PLAYER_ENTERING_WORLD", false, false)
    end
    local function leaveDungeon()
        dungeonName, dungeonMap, currentInstanceType = nil, nil, nil
        event("PLAYER_ENTERING_WORLD", false, false)
    end
    local function corpseRun()
        dead = true
        event("PLAYER_DEAD")
        leaveDungeon()
    end
    enterDungeon()
    local runs = iNIFCharDB.dungeonRolls
    local first = runs[1]
    assert(first.groupRoster and #runs == 1)
    corpseRun()
    assert(first.endedAt and first.corpseReturn, "a corpse release records a resumable departure")
    advance(180)
    rosterUnavailable = true
    enterDungeon()
    assert(#runs == 1 and first.endedAt, "wait for an unreadable returning party before creating a second run")
    rosterUnavailable = false
    event("GROUP_ROSTER_UPDATE")
    dead = false
    event("PLAYER_UNGHOST")
    assert(#runs == 1 and not first.endedAt and not first.corpseReturn, "the same party resumes the original run after a corpse walk")
    local firstRoll, firstFrame = start(220, link)
    enhance(firstFrame)
    assert(firstRoll.tracker == first)

    corpseRun()
    member = "Replacement Player"
    event("GROUP_ROSTER_UPDATE")
    dead = false
    enterDungeon()
    local second = runs[1]
    assert(#runs == 2 and second ~= first and first.endedAt, "a changed party starts another dungeon record")
    assert(iNIF.GetDungeonRunPartyMatch(second, first) == false,
        "equal-sized parties with a replaced member must be distinguished")
    corpseRun()
    INSTANCE_RESET_SUCCESS = "%s has been reset."
    event("CHAT_MSG_SYSTEM", "Scholomance has been reset.")
    dead = false
    enterDungeon()
    assert(#runs == 3 and runs[1] ~= second, "an instance reset prevents resuming a corpse-run record")
    local third = runs[1]
    corpseRun()
    advance(31 * 60)
    dead = false
    enterDungeon()
    local fourth = runs[1]
    assert(#runs == 4 and fourth ~= third, "a long absence starts a new record")

    -- Older split records carry the original player totals, dice and loot.
    local olderResult = { itemLink = link, winner = "Local Player" }
    local newerResult = { itemLink = variant, winner = "Local Player" }
    third.players["local player"] = { name = "Local Player", needs = 1, greeds = 2, passes = 0, wins = 1,
        diceCount = 2, diceTotal = 100, diceStats = { high = 99, low = 1, ones = 1, hundreds = 0, buckets = { 1, 0, 0, 0, 1 } } }
    fourth.players["local player"] = { name = "Local Player", needs = 2, greeds = 0, passes = 1, wins = 1,
        diceCount = 2, diceTotal = 150, diceStats = { high = 100, low = 50, ones = 0, hundreds = 1, buckets = { 0, 0, 1, 0, 1 } } }
    third.totalRolls, fourth.totalRolls = 3, 3
    third.history, fourth.history = { olderResult }, { newerResult }
    local olderStart = third.startedAt
    local lateRoll = { tracker = third }
    iNIF.recentlyCompletedRolls[#iNIF.recentlyCompletedRolls + 1] = { roll = lateRoll, endTime = GetTime() }
    assert(iNIF.GetPreviousDungeonRun(fourth) == third)
    assert(not iNIF.MergeDungeonRuns(fourth, first), "nonadjacent records cannot be merged")
    if not iNIF.rollTrackerWindow:IsShown() then iNIF.ToggleRollTracker() end
    local tracker = iNIF.rollTrackerWindow
    tracker.selected = fourth
    tracker:Refresh(true)
    local merge = ChildWithText(tracker, iNIF.L.RollTrackerMergePrevious)
    assert(merge:IsShown())
    StaticPopupDialogs = {}
    local dialogData
    function StaticPopup_Show(kind, older, newer, data)
        assert(kind == "INIF_MERGE_DUNGEON_RUNS" and older:find("Scholomance") and newer:find("Scholomance"))
        dialogData = data
    end
    tracker.selected = second
    tracker:Refresh(true)
    merge:OnClick()
    assert(dialogData.newer == second and dialogData.older == first and #runs == 4)
    assert(StaticPopupDialogs.INIF_MERGE_DUNGEON_RUNS.text:find(iNIF.L.RollTrackerMergePartyMismatch, 1, true),
        "same dungeon name with different party members requires an explicit warning")

    tracker.selected = fourth
    tracker:Refresh(true)
    local oldRoster = third.groupRoster
    third.groupRoster = nil
    merge:OnClick()
    assert(StaticPopupDialogs.INIF_MERGE_DUNGEON_RUNS.text:find(iNIF.L.RollTrackerMergePartyMismatch, 1, true),
        "legacy runs are compared using the available recorded player names")
    fourth.groupRoster = nil
    merge:OnClick()
    assert(StaticPopupDialogs.INIF_MERGE_DUNGEON_RUNS.text:find(iNIF.L.RollTrackerMergePartyUnknown, 1, true),
        "matching recorded players alone cannot verify the entire party")
    third.groupRoster, fourth.groupRoster = oldRoster, oldRoster
    merge:OnClick()
    assert(dialogData.newer == fourth and dialogData.older == third and #runs == 4)
    assert(StaticPopupDialogs.INIF_MERGE_DUNGEON_RUNS.text == iNIF.L.RollTrackerMergeConfirm,
        "identical complete party rosters retain the normal merge confirmation")
    StaticPopupDialogs.INIF_MERGE_DUNGEON_RUNS.OnAccept(nil, dialogData)
    local player = fourth.players["local player"]
    assert(#runs == 3 and runs[1] == fourth and fourth.startedAt == olderStart and not fourth.endedAt)
    assert(fourth.totalRolls == 6 and player.needs == 3 and player.greeds == 2 and player.passes == 1 and player.wins == 2)
    assert(player.diceCount == 4 and player.diceTotal == 250 and player.diceStats.high == 100 and player.diceStats.low == 1
        and player.diceStats.ones == 1 and player.diceStats.hundreds == 1 and player.diceStats.buckets[5] == 2)
    assert(fourth.history[1] == olderResult and fourth.history[2] == newerResult and lateRoll.tracker == fourth,
        "merge preserves chronological loot, weighted dice statistics and late roll destinations")
    assert(not iNIF.MergeDungeonRuns(fourth, third), "repeated confirmation cannot merge the same run twice")
    tracker.selected = second
    tracker:Refresh(true)
    merge:OnClick()
    assert(#runs == 3 and StaticPopupDialogs.INIF_MERGE_DUNGEON_RUNS.text:find(iNIF.L.RollTrackerMergePartyMismatch, 1, true))
    StaticPopupDialogs.INIF_MERGE_DUNGEON_RUNS.OnAccept(nil, dialogData)
    assert(#runs == 2 and firstRoll.tracker == second, "a confirmed mixed-party merge keeps the original roll destination")
    UnitName, UnitIsDeadOrGhost, GetNumGroupMembers, IsInGroup = originalUnitName, originalDead, originalGroupCount, originalInGroup
    INSTANCE_RESET_SUCCESS = originalResetMessage
    print("PASS: corpse-run continuation, delayed roster, changed party, reset, timeout, and confirmed saved-run merge with complete statistics")
end
