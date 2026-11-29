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

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                                Chat Output Routing                             │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
function iNIF.PrintToChat(...)
    local msg = table.concat({tostringall(...)}, " ")
    if ChatFrame1 then ChatFrame1:AddMessage(msg) end
    local frames = iNIFDB and iNIFDB.ChatFrames or {}
    for i = 2, NUM_CHAT_WINDOWS do
        if frames[i] then
            local cf = _G["ChatFrame" .. i]
            if cf then cf:AddMessage(msg) end
        end
    end
end

local print = function(...) iNIF.PrintToChat(...) end

-- Local aliases for frequently accessed namespace values
local Colors = iNIF.Colors
local activeRolls = iNIF.activeRolls
local AceComm = iNIF.AceComm

-- Forward declarations for local functions used across sections
local CheckMonitoredRoll

local function GetRemainingRollSeconds(rollID)
    local milliseconds = GetLootRollTimeLeft(rollID)
    if type(milliseconds) ~= "number" or not iNIF.IsSafeValue(milliseconds) then return nil end
    return milliseconds / 1000
end

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                              Timer Window                                      │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
function iNIF.CreateTimerWindow()
    -- Main frame
    local frame = CreateFrame("Frame", "iNIFTimerWindow", UIParent, "BackdropTemplate")
    frame:SetSize(380, 100)

    -- Load saved position or use defaults
    if not iNIFDB.monitorWindow then
        iNIFDB.monitorWindow = {
            point = "CENTER",
            relativeTo = "CENTER",
            xOffset = 0,
            yOffset = 200
        }
    end
    local pos = iNIFDB.monitorWindow
    frame:SetPoint(pos.point, UIParent, pos.relativeTo, pos.xOffset, pos.yOffset)

    frame:SetBackdrop({
        bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        tile = true,
        tileSize = 32,
        edgeSize = 32,
        insets = {left = 11, right = 12, top = 12, bottom = 11},
    })
    frame:SetBackdropColor(0, 0, 0, 0.9)
    frame:SetBackdropBorderColor(1, 0.5, 0, 1)
    frame:SetFrameStrata("HIGH")
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:SetClampedToScreen(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", function(self) self:StartMoving() end)
    frame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        -- Save position
        local point, _, relativePoint, xOfs, yOfs = self:GetPoint()
        iNIFDB.monitorWindow.point = point
        iNIFDB.monitorWindow.relativeTo = relativePoint
        iNIFDB.monitorWindow.xOffset = xOfs
        iNIFDB.monitorWindow.yOffset = yOfs
    end)
    frame:Hide()

    -- Title bar
    local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOP", frame, "TOP", 0, -14)
    title:SetText(Colors.iNIF .. L["MonitorWindowTitle"])

    -- Close button
    local closeBtn = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    closeBtn:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -5, -5)
    closeBtn:SetSize(24, 24)
    closeBtn:SetScript("OnClick", function()
        frame:Hide()
        if iNIFDB.debug then
            print(L["DebugPrefix"] .. L["MonitorWindowHidden"])
        end
    end)

    -- Content area for roll entries
    local content = CreateFrame("Frame", nil, frame)
    content:SetPoint("TOPLEFT", frame, "TOPLEFT", 15, -40)
    content:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -15, 15)

    -- Store text entries
    frame.rollTexts = {}

    -- Update function
    frame.Update = function()
        -- Clear old texts
        for _, text in pairs(frame.rollTexts) do
            text:Hide()
            text:SetText("")
        end

        local yOffset = 0
        local count = 0

        for rollID, roll in pairs(activeRolls) do
            if roll.checkboxEnabled and roll.greedClicked and not roll.processed then
                count = count + 1

                -- Create or reuse text
                if not frame.rollTexts[count] then
                    frame.rollTexts[count] = content:CreateFontString(nil, "OVERLAY", "GameFontNormal")
                    frame.rollTexts[count]:SetPoint("TOPLEFT", content, "TOPLEFT", 0, 0)
                    frame.rollTexts[count]:SetJustifyH("LEFT")
                    frame.rollTexts[count]:SetWidth(350)
                end

                local text = frame.rollTexts[count]
                local remaining = GetRemainingRollSeconds(rollID) or 0

                if remaining < 0 then remaining = 0 end

                -- Format: [Item] - 45s
                local timeColor = Colors.Green
                if remaining <= 10 then
                    timeColor = Colors.Yellow
                end
                if remaining <= 5 then
                    timeColor = Colors.Red
                end

                text:SetText(roll.itemLink .. " - " .. timeColor .. string.format("%.1f", remaining) .. "s" .. Colors.Reset)
                text:SetPoint("TOPLEFT", content, "TOPLEFT", 0, yOffset)
                text:Show()

                yOffset = yOffset - 20
            end
        end

        -- Adjust frame height based on content
        local newHeight = 45 + (count * 20)
        if newHeight < 60 then newHeight = 60 end
        if newHeight > 300 then newHeight = 300 end
        frame:SetHeight(newHeight)

        -- Show/hide frame based on active rolls AND user setting
        -- Show frame only if: (active rolls exist) AND (debug mode OR user wants it visible)
        if count > 0 and (iNIFDB.debug or not iNIFDB.hideMonitorWindow) then
            frame:Show()
        else
            frame:Hide()
        end
    end

    return frame
end

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                            Utility Functions                                   │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
function iNIF.Print(msg)
    if iNIFDB.showNotifications then
        print(L["PrintPrefix"] .. msg)
    end
end

-- Debug message with levels
-- Level 1 = ERROR (red)
-- Level 2 = WARNING (yellow)
-- Level 3 = INFO (white) - default
function iNIF:DebugMsg(msg, level)
    if iNIFDB.debug then
        level = level or 3 -- Default to INFO

        if level == 1 then
            print(L["DebugError"] .. msg)
        elseif level == 2 then
            print(L["DebugWarning"] .. msg)
        else
            print(L["DebugInfo"] .. msg)
        end
    end
end

-- All debug-mode entry points use this function so the About page, minimap
-- menu, slash command, checkboxes, and monitor window cannot drift apart.
function iNIF.SetDebugMode(enabled, announce)
    enabled = enabled and true or false
    iNIFDB.debug = enabled
    iNIF.UpdateAllCheckboxes("debug", enabled)

    if iNIF.timerWindow then
        if enabled or not iNIFDB.hideMonitorWindow then
            iNIF.timerWindow:Show()
        else
            iNIF.timerWindow:Hide()
        end
    end

    if announce then
        if enabled then
            print(L["DebugModeActivatedFull"])
        else
            print(L["DebugPrefix"] .. (L["DebugModeDisabled"] or "Debug Mode is disabled."))
        end
    end

    if enabled then iNIF:DebugMsg("Debug output enabled from the settings interface.", 3) end
    return enabled
end

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                            Helper Functions                                    │
-- ╰────────────────────────────────────────────────────────────────────────────────╯

-- Count number of entries in a table
function iNIF.CountTable(tbl)
    local count = 0
    for _ in pairs(tbl) do
        count = count + 1
    end
    return count
end

-- Check if any loot roll is still active (not yet processed)
function iNIF.HasActiveRolls()
    for _, roll in pairs(activeRolls) do
        if not roll.processed then
            return true
        end
    end
    return false
end

-- Local aliases for internal use in this file
local Print = function(...) return iNIF.Print(...) end
local CountTable = function(...) return iNIF.CountTable(...) end
local HasActiveRolls = function(...) return iNIF.HasActiveRolls(...) end

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                         Ninja Detection Tables                                │
-- ╰────────────────────────────────────────────────────────────────────────────────╯

-- Forever armor proficiencies: what each class can equip.
local CLASS_ARMOR_PROFICIENCY = {
    WARRIOR     = { Cloth = true, Leather = true, Mail = true, Plate = true },
    PALADIN     = { Cloth = true, Leather = true, Mail = true, Plate = true },
    HUNTER      = { Cloth = true, Leather = true, Mail = true },
    ROGUE       = { Cloth = true, Leather = true },
    PRIEST      = { Cloth = true },
    SHAMAN      = { Cloth = true, Leather = true, Mail = true },
    MAGE        = { Cloth = true },
    WARLOCK     = { Cloth = true },
    DRUID       = { Cloth = true, Leather = true },
}

-- GetItemInfo subclassID → armor type name
local ARMOR_SUBCLASS = {
    [1] = "Cloth",
    [2] = "Leather",
    [3] = "Mail",
    [4] = "Plate",
}

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                      Ninja Detection Functions                                │
-- ╰────────────────────────────────────────────────────────────────────────────────╯

-- Get a group member's english class by name
function iNIF.GetGroupMemberClass(playerName)
    local member = iNIF.GetGroupMember(playerName)
    return member and member.class or nil
end

-- Extract item ID from an item link
local function GetItemIDFromLink(itemLink)
    if type(itemLink) ~= "string" or not iNIF.IsSafeValue(itemLink) then return nil end
    local itemID = itemLink:match("item:(%d+)")
    return tonumber(itemID)
end

function iNIF.LootItemsMatch(firstItem, secondItem)
    if not iNIF.IsSafeValue(firstItem) or not iNIF.IsSafeValue(secondItem) then return false end
    local firstID = GetItemIDFromLink(firstItem)
    local secondID = GetItemIDFromLink(secondItem)
    if firstID and secondID then return firstID == secondID end
    return type(firstItem) == "string" and firstItem == secondItem
end

-- Check if a Need roll is a ninja (wrong armor type)
function iNIF.CheckNinjaForItem(playerName, playerClass, itemLink, itemDataLoaded)
    if not iNIFDB.ninjaDetection then return end

    local itemID = GetItemIDFromLink(itemLink)
    if not itemID then return end

    local name, link, quality, itemLevel, reqLevel, itemType, itemSubType,
          stackCount, equipLoc, texture, sellPrice, classID, subclassID = C_Item.GetItemInfo(itemID)

    if not iNIF.IsSafeValue(classID) or not iNIF.IsSafeValue(subclassID) then return end

    if not classID then
        if not itemDataLoaded then
            Item:CreateFromItemID(itemID):ContinueOnItemLoad(function()
                iNIF.CheckNinjaForItem(playerName, playerClass, itemLink, true)
            end)
        end
        return
    end

    -- Only check armor items (classID 4, subclassID 1-4: Cloth/Leather/Mail/Plate)
    if type(classID) ~= "number" or type(subclassID) ~= "number" then return end
    if classID ~= 4 or subclassID < 1 or subclassID > 4 then
        return
    end

    local armorType = ARMOR_SUBCLASS[subclassID]
    local proficiency = CLASS_ARMOR_PROFICIENCY[playerClass]

    if proficiency and armorType and not proficiency[armorType] then
        -- NINJA DETECTED
        iNIF.OnNinjaDetected(playerName, playerClass, itemLink, armorType)
    end
end

-- Handle a detected ninja
function iNIF.OnNinjaDetected(playerName, playerClass, itemLink, armorType)
    playerName = iNIF.CleanPlayerName(playerName)
    local playerKey = iNIF.GetPlayerKey(playerName)
    if not playerName or not playerKey then return end
    iNIF:DebugMsg("NINJA DETECTED: " .. playerName .. " (" .. playerClass .. ") rolled Need on " .. armorType .. " armor: " .. (itemLink or "?"), 2)

    -- Record incident
    if not iNIF.ninjaIncidents[playerKey] then
        iNIF.ninjaIncidents[playerKey] = { name = playerName, count = 0, incidents = {} }
    end
    iNIF.ninjaIncidents[playerKey].name = playerName
    iNIF.ninjaIncidents[playerKey].count = iNIF.ninjaIncidents[playerKey].count + 1
    table.insert(iNIF.ninjaIncidents[playerKey].incidents, {
        itemLink = itemLink,
        armorType = armorType,
        timestamp = GetTime(),
    })

    -- Print local warning
    local warningMsg = string.format(
        L["NinjaDetected"] or (Colors.Red .. "NINJA: " .. Colors.Reset .. "%s (%s) rolled Need on %s — cannot equip %s armor!"),
        playerName, playerClass, itemLink or "?", armorType
    )
    print(L["PrintPrefix"] .. warningMsg)

    -- Announce to party/raid if enabled
    if iNIFDB.ninjaAnnounce and (IsInGroup() or IsInRaid()) then
        local channel = IsInRaid() and "RAID" or "PARTY"
        local partyMsg = string.format(
            L["NinjaPartyMsg"] or "[iNIF]: Warning: %s rolled Need on %s - this class cannot equip %s armor",
            playerName, itemLink or "?", armorType
        )
        C_Timer.After(0.5, function()
            SendChatMessage(partyMsg, channel)
        end)
    end
end

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                            Checkbox Creation                                   │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
local function CreateCheckbox(parent, rollID)
    -- Create checkbox with larger size for better visibility
    local checkbox = CreateFrame("CheckButton", "iNIF_Checkbox_" .. rollID, parent, "UICheckButtonTemplate")
    checkbox:SetSize(32, 32)

    -- Position on the right side of the frame, below the buttons
    checkbox:SetPoint("RIGHT", parent, "RIGHT", -10, -18)

    -- Add background container (fully transparent to blend with any loot frame)
    local bg = checkbox:CreateTexture(nil, "BACKGROUND", nil, -1)
    bg:SetTexture("Interface\\Tooltips\\UI-Tooltip-Background")
    bg:SetSize(50, 50)
    bg:SetPoint("CENTER", checkbox, "CENTER", 0, 0)
    bg:SetVertexColor(0, 0, 0, 0)  -- Fully transparent (no visible background)
    checkbox.bg = bg

    -- Need icon (dice) - top-left inside (always visible)
    local needIcon = checkbox:CreateTexture(nil, "ARTWORK")
    needIcon:SetTexture("Interface\\Buttons\\UI-GroupLoot-Dice-Up")
    needIcon:SetSize(14, 14)
    needIcon:SetPoint("TOPLEFT", checkbox, "TOPLEFT", 2, -2)
    needIcon:SetAlpha(0.8)
    checkbox.needIcon = needIcon

    -- Greed icon (coin) - bottom-right inside (always visible)
    local greedIcon = checkbox:CreateTexture(nil, "ARTWORK")
    greedIcon:SetTexture("Interface\\Buttons\\UI-GroupLoot-Coin-Up")
    greedIcon:SetSize(14, 14)
    greedIcon:SetPoint("BOTTOMRIGHT", checkbox, "BOTTOMRIGHT", -2, 2)
    greedIcon:SetAlpha(0.8)
    checkbox.greedIcon = greedIcon

    -- Disenchant overlay - centered, 50% opacity (only visible in Enchanter Mode)
    local deOverlay = checkbox:CreateTexture(nil, "OVERLAY")
    deOverlay:SetTexture("Interface\\Icons\\INV_Enchant_Disenchant")
    deOverlay:SetSize(16, 16)
    deOverlay:SetPoint("CENTER", checkbox, "CENTER", 0, 0)
    deOverlay:SetAlpha(0.5)
    deOverlay:SetShown(iNIFDB.enchanterMode)
    checkbox.deOverlay = deOverlay

    -- Update visuals based on mode
    local function UpdateCheckboxMode()
        deOverlay:SetShown(iNIFDB.enchanterMode)
    end
    checkbox.UpdateMode = UpdateCheckboxMode

    -- Set initial state - default unchecked
    checkbox:SetChecked(false)

    -- Add hover effect and tooltip
    checkbox:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        if iNIFDB.enchanterMode then
            GameTooltip:SetText(L["CheckboxTooltipTitleEnchanter"], 1, 1, 1, 1, true)
            GameTooltip:AddLine(L["CheckboxTooltipDescEnchanter"], nil, nil, nil, true)
        else
            GameTooltip:SetText(L["CheckboxTooltipTitle"], 1, 1, 1, 1, true)
            GameTooltip:AddLine(L["CheckboxTooltipDesc"], nil, nil, nil, true)
        end
        GameTooltip:Show()
    end)

    checkbox:SetScript("OnLeave", function(self)
        GameTooltip:Hide()
    end)

    -- Save state when clicked
    checkbox:SetScript("OnClick", function(self)
        if iNIFDB.checkboxRememberState then
            iNIFDB.checkboxChecked = self:GetChecked()
        end
        iNIF:DebugMsg("Checkbox toggled: " .. tostring(self:GetChecked()))
    end)

    return checkbox
end

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                         Roll Processing Functions                              │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
local function ProcessRoll(rollID)
    local roll = activeRolls[rollID]
    if not roll or roll.processed or roll.ambiguousItem then
        return
    end

    -- Only auto-roll if the checkbox was enabled and greed was clicked
    if not roll.checkboxEnabled or not roll.greedClicked then
        iNIF:DebugMsg("Skipping auto-roll for rollID: " .. rollID .. " (checkbox not enabled or greed not clicked)")
        activeRolls[rollID] = nil
        return
    end

    roll.processed = true

    -- Nobody needed, stick with Greed
    RollOnLoot(rollID, 2) -- 2 = Greed
    -- Delay message by 0.5s to appear after WoW's item roll spam
    local itemLink = roll.itemLink -- Capture in closure
    C_Timer.After(0.5, function()
        Print(L["ChatRolledGreed"] .. string.format(L["ChatNobodyNeeded"], itemLink))
    end)

    -- Don't clean up immediately - keep the processed flag to prevent recreation
    -- Will be cleaned up by CANCEL_LOOT_ROLL event
end

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                           AceComm Handler                                      │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
function iNIF:OnCommReceived(prefix, message, distribution, sender)
    -- Only process iNIF prefix
    if prefix ~= "iNIF" then
        return
    end

    sender = iNIF.CleanPlayerName(sender)
    local senderKey = iNIF.GetPlayerKey(sender)
    if not sender or not senderKey then return end
    local myName = iNIF.GetUnitPlayerName("player")

    -- Ignore our own messages
    if iNIF.PlayerNamesMatch(sender, myName) then
        return
    end

    if iNIFDB.debug then
        iNIF:DebugMsg("Received comm from " .. sender .. ": " .. message, 3) -- INFO
    end

    -- Parse message: "GREED_CHECKBOX|<rollID>|<itemLink>"
    local msgType, rollIDStr, itemLink = message:match("^([^|]+)|([^|]+)|(.+)$")

    if msgType == "GREED_CHECKBOX" then
        local rollID = tonumber(rollIDStr)
        if not rollID then
            if iNIFDB.debug then
                iNIF:DebugMsg("Invalid rollID in comm message: " .. (rollIDStr or "nil"), 2) -- WARNING
            end
            return
        end

        local roll = activeRolls[rollID]
        if not roll or not iNIF.LootRollItemsMatch(itemLink, roll.itemLink) then
            if iNIFDB.debug then
                iNIF:DebugMsg("Received comm for unknown rollID: " .. rollID, 2) -- WARNING
            end
            return
        end

        if roll.processed then
            if iNIFDB.debug then
                iNIF:DebugMsg("Received comm for already-processed rollID: " .. rollID, 3) -- INFO
            end
            return
        end

        -- Track this iNIF user's decision
        if not roll.iNIFGreeds then
            roll.iNIFGreeds = {}
        end

        roll.iNIFGreeds[senderKey] = sender
        if iNIFDB.debug then
            iNIF:DebugMsg("Tracked iNIF Greed+checkbox from " .. sender .. " for rollID: " .. rollID .. " (total: " .. CountTable(roll.iNIFGreeds) .. ")", 3) -- INFO
        end

        -- Check if we should auto-roll based on iNIF decisions
        if not iNIFDB.enchanterMode then
            CheckMonitoredRoll(rollID)
        end

    elseif msgType == "ENCHANTER_MODE" then
        local rollID = tonumber(rollIDStr)
        if not rollID then return end

        local roll = activeRolls[rollID]
        if not roll or roll.processed or not iNIF.LootRollItemsMatch(itemLink, roll.itemLink) then return end

        -- Track that another iNIF user is using Enchanter Mode on this roll
        roll.enchanterNeedSent = true -- Prevent us from also needing for disenchant
        iNIF:DebugMsg("Received ENCHANTER_MODE from " .. sender .. " for rollID: " .. rollID .. " - skipping our enchanter need", 3)
    end
end

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                            Decision Logic                                      │
-- ╰────────────────────────────────────────────────────────────────────────────────╯

local function SubmitEnchanterNeed(rollID, roll)
    roll.processed = true
    roll.enchanterNeedSent = true
    RollOnLoot(rollID, 1)

    local channel = IsInRaid() and "RAID" or IsInGroup() and "PARTY"
    local itemLink = roll.itemLink
    if AceComm and channel then
        iNIF:SendCommMessage("iNIF", "ENCHANTER_MODE|" .. rollID .. "|" .. itemLink, channel, nil, "NORMAL")
    end
    C_Timer.After(0.5, function()
        Print(L["EnchanterModeNeeded"] .. itemLink)
        if channel then
            SendChatMessage(string.format(L["EnchanterModePartyMsg"], itemLink), channel)
        end
    end)
end

CheckMonitoredRoll = function(rollID)
    local roll = activeRolls[rollID]
    if not roll or roll.processed or roll.ambiguousItem or roll.needDetected
        or not roll.checkboxEnabled or not roll.greedClicked then return end
    if iNIFDB.enchanterMode and (not iNIFDB.enabled or roll.enchanterNeedSent) then return end

    local greed, pass, reserved = 0, 0, 0
    for playerKey in pairs(roll.eligiblePlayers) do
        local decision = roll.decisions[playerKey]
        if decision == "greed" then
            greed = greed + 1
        elseif decision == "pass" then
            pass = pass + 1
        elseif not decision and roll.iNIFGreeds[playerKey] then
            reserved = reserved + 1
        end
    end
    local decided = greed + pass + reserved
    local expected = roll.eligibleCount
    if iNIFDB.debug then
        local signature = table.concat({ greed, pass, reserved, expected }, ":")
        if signature ~= roll.lastDecisionDebugSignature then
            roll.lastDecisionDebugSignature = signature
            iNIF:DebugMsg(string.format("Roll %d: %d/%d decided (%d Greed, %d Pass, %d iNIF Greed).",
                rollID, decided, expected, greed, pass, reserved), 3)
        end
    end

    if expected == 0 or decided < expected then return end
    if iNIFDB.enchanterMode then SubmitEnchanterNeed(rollID, roll)
    else ProcessRoll(rollID) end
end

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                          Roll Count Label Update                               │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
-- Format a roll count for display: shows 0-39, then "39+" for anything higher
local function FormatRollCount(n)
    n = n or 0
    if n > 39 then return "39+" end
    return tostring(n)
end

-- Forever's group-loot template uses lower-camel button keys, while newer
-- templates use upper-camel keys. Resolve either layout in one place.
local function GetRollButton(frame, kind)
    if not frame or type(kind) ~= "string" then return nil end
    local lowerKind = kind:lower()
    local function Find(container)
        if not container then return nil end
        return container[kind .. "Button"] or container[lowerKind .. "Button"]
            or container[kind] or container[lowerKind]
    end
    return Find(frame) or Find(frame.LootButtonContainer)
end

local choiceTooltip, hoveredChoice

local function CloseLootChoiceTooltip()
    hoveredChoice = nil
    if choiceTooltip then choiceTooltip:Hide() end
end

function iNIF.RefreshLootChoiceTooltip(roll)
    local hover = hoveredChoice
    if not hover or hover.roll ~= roll then return end
    local frame, button = hover.frame, hover.button
    local rollID = frame.rollID
    if not iNIFDB.enabled or frame.iNIF_HiddenRoll or not frame:IsShown()
        or not iNIF.IsSafeValue(rollID) or activeRolls[rollID] ~= roll then
        CloseLootChoiceTooltip()
        return
    end

    local players, hasChoices = {}, not roll.ambiguousItem
    for _, player in pairs(roll.choicePlayers or {}) do
        if iNIF.IsVisibleLootChoice(roll, player) then
            hasChoices = true
            if player.choice == hover.choice then players[#players + 1] = player end
        end
    end
    table.sort(players, function(a, b) return a.name < b.name end)

    if not choiceTooltip then
        choiceTooltip = CreateFrame("GameTooltip", "iNIFLootChoiceTooltip", UIParent, "GameTooltipTemplate")
        choiceTooltip:EnableMouse(false)
        choiceTooltip:SetClampedToScreen(true)
    end
    if GameTooltip and GameTooltip:IsOwned(button) then GameTooltip:Hide() end
    choiceTooltip:SetOwner(button, "ANCHOR_RIGHT")
    choiceTooltip:ClearLines()
    local title = hasChoices and string.format("%s (%d)", hover.title, #players) or hover.title
    choiceTooltip:SetText(title)
    if #players == 0 then
        local key = hasChoices and "RollTooltipEmpty" or "RollTooltipIdentical"
        choiceTooltip:AddLine(L[key], 0.75, 0.75, 0.75, true)
    end
    for _, player in ipairs(players) do
        choiceTooltip:AddLine(iNIF.FormatRollPlayerName(player.name, player), 1, 1, 1)
    end
    choiceTooltip:Show()
end

local function HookRollChoiceTooltip(frame, button, choice, title)
    if not button then return end
    button:HookScript("OnEnter", function(self)
        local rollID = frame.rollID
        if not iNIF.IsSafeValue(rollID) then return end
        local roll = activeRolls[rollID]
        if not roll then return end
        hoveredChoice = { frame = frame, button = self, roll = roll, choice = choice, title = title }
        iNIF.RefreshLootChoiceTooltip(roll)
    end)
    local function OnLeave(self)
        if hoveredChoice and hoveredChoice.button == self then CloseLootChoiceTooltip() end
    end
    button:HookScript("OnLeave", OnLeave)
    button:HookScript("OnHide", OnLeave)
end

-- Forever owns group-roll frames through the modern GroupLootContainer.
function iNIF.GetLootRollFrames()
    local frames, seen = {}, {}
    local function Add(frame)
        if frame and not seen[frame] then
            seen[frame] = true
            frames[#frames + 1] = frame
        end
    end

    local container = _G.GroupLootContainer
    if container then
        for _, frame in pairs(container.rollFrames) do Add(frame) end
    end
    return frames
end

function iNIF.RestoreLootRollFrame(frame, rollID)
    local hidden = frame and frame.iNIF_HiddenRoll
    if not hidden or (rollID and (hidden.rollID ~= rollID or frame.rollID ~= rollID)) then return false end

    frame.iNIF_HiddenRoll = nil
    frame:SetAlpha(hidden.alpha)
    for _, input in ipairs(hidden.inputs) do
        local control = input.control
        if input.clicks ~= nil then
            control:SetMouseClickEnabled(input.clicks)
            control:SetMouseMotionEnabled(input.motion)
        else
            control:EnableMouse(input.mouse)
        end
        if input.wheel then control:EnableMouseWheel(true) end
    end
    return true
end

local function DisableLootFrameInput(control, inputs)
    local input = { control = control }
    if control.SetMouseClickEnabled and control.SetMouseMotionEnabled then
        input.clicks = control:IsMouseClickEnabled()
        input.motion = control:IsMouseMotionEnabled()
        control:SetMouseClickEnabled(false)
        control:SetMouseMotionEnabled(false)
    else
        input.mouse = control:IsMouseEnabled()
        control:EnableMouse(false)
    end
    if control:IsMouseWheelEnabled() then
        input.wheel = true
        control:EnableMouseWheel(false)
    end
    inputs[#inputs + 1] = input
    if GameTooltip and GameTooltip:IsOwned(control) then GameTooltip:Hide() end
    if hoveredChoice and hoveredChoice.button == control then CloseLootChoiceTooltip() end
    for _, child in ipairs({ control:GetChildren() }) do
        DisableLootFrameInput(child, inputs)
    end
end

local function SuppressLootRollFrame(frame, rollID)
    if frame.iNIF_HiddenRoll or not frame:IsShown() then return end
    -- Blizzard keeps the frame registered until the roll ends and may reuse
    -- frames that report IsShown() == false. Suppress its visuals and input
    -- while leaving it registered for the normal roll completion events.
    local hidden = { rollID = rollID, alpha = frame:GetAlpha(), inputs = {} }
    frame.iNIF_HiddenRoll = hidden
    DisableLootFrameInput(frame, hidden.inputs)
    frame:SetAlpha(0)
end

-- Show or hide all count labels on currently visible roll frames.
-- Called when the showRollCounts setting is toggled.
function iNIF.RefreshRollCountLabels()
    local visible = iNIFDB.showRollCounts and true or false
    for _, frame in ipairs(iNIF.GetLootRollFrames()) do
        if frame.iNIF_NeedCount then frame.iNIF_NeedCount:SetShown(visible) end
        if frame.iNIF_GreedCount then frame.iNIF_GreedCount:SetShown(visible) end
        if frame.iNIF_PassCount then frame.iNIF_PassCount:SetShown(visible) end
        if visible and frame:IsShown() and iNIF.IsSafeValue(frame.rollID) then
            iNIF.UpdateRollCounters(frame.rollID)
        end
    end
end

function iNIF.UpdateRollCounters(rollID)
    local roll = activeRolls[rollID]
    if not roll then return end
    iNIF.RefreshLootChoiceTooltip(roll)
    if not iNIFDB.showRollCounts then return end

    -- Try stored frame reference first (works for both real and test frames)
    local frame = roll.frame
    if frame and (not frame:IsShown() or frame.rollID ~= rollID) then
        frame = nil
    end

    -- Fall back to scanning Blizzard GroupLootFrames
    if not frame then
        for _, f in ipairs(iNIF.GetLootRollFrames()) do
            if f and f:IsShown() and f.rollID == rollID then
                frame = f
                break
            end
        end
    end

    if not frame then return end
    local counts = iNIF.GetLootChoiceCounts(roll)
    if frame.iNIF_NeedCount then frame.iNIF_NeedCount:SetText(counts and FormatRollCount(counts.need) or "?") end
    if frame.iNIF_GreedCount then frame.iNIF_GreedCount:SetText(counts and FormatRollCount(counts.greed) or "?") end
    if frame.iNIF_PassCount then frame.iNIF_PassCount:SetText(counts and FormatRollCount(counts.pass) or "?") end
end

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                        Loot Roll Frame Enhancement                             │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
function iNIF.EnhanceRollFrame(frame, rollID)
    if not frame then
        return
    end

    -- Don't enhance if addon is disabled
    if not iNIFDB.enabled then
        return
    end

    -- If already enhanced, just return (frame.rollID is updated by WoW automatically)
    if frame.iNIF_Enhanced then
        iNIF:DebugMsg("Frame already enhanced for rollID: " .. tostring(rollID) .. " (using frame.rollID dynamically)")
        return
    end

    iNIF:DebugMsg("Enhancing roll frame for rollID: " .. tostring(rollID))

    -- Create checkbox
    local checkbox = CreateCheckbox(frame, rollID)
    frame.iNIF_Checkbox = checkbox
    frame.iNIF_Enhanced = true
    frame:HookScript("OnHide", function(self)
        if hoveredChoice and hoveredChoice.frame == self then CloseLootChoiceTooltip() end
        iNIF.RestoreLootRollFrame(self)
        checkbox:SetChecked(false)
    end)

    -- Enchanter Mode label
    local enchanterLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    enchanterLabel:SetPoint("TOP", frame, "TOP", 0, -4)
    enchanterLabel:SetText("|cFFAA55FF" .. L["EnchanterModeLabel"] .. "|r")
    enchanterLabel:SetShadowOffset(2, -2)
    enchanterLabel:SetShadowColor(0, 0, 0, 1)
    enchanterLabel:SetShown(iNIFDB.enchanterMode)
    frame.iNIF_EnchanterLabel = enchanterLabel

    -- Roll count labels (Need / Greed / Pass counters)
    -- Positioned bottom-right of the button icon, matching default WoW roll count style
    local needBtn = GetRollButton(frame, "Need")
    local greedBtn = GetRollButton(frame, "Greed")
    local passBtn = GetRollButton(frame, "Pass")
    HookRollChoiceTooltip(frame, needBtn, "need", L["RollTrackerNeed"])
    HookRollChoiceTooltip(frame, greedBtn, "greed", L["RollTrackerGreed"])
    HookRollChoiceTooltip(frame, passBtn, "pass", L["RollTrackerPass"])
    if iNIFDB.debug and (not needBtn or not greedBtn or not passBtn) then
        local childNames = {}
        for k, v in pairs(frame) do
            if type(v) == "table" and type(k) == "string" then
                table.insert(childNames, k)
            end
        end
        local containerNames = {}
        if frame.LootButtonContainer then
            for k, v in pairs(frame.LootButtonContainer) do
                if type(v) == "table" and type(k) == "string" then
                    table.insert(containerNames, k)
                end
            end
        end
        iNIF:DebugMsg("Loot frame button lookup incomplete. Frame keys: "
            .. table.concat(childNames, ", ") .. "; LootButtonContainer keys: "
            .. table.concat(containerNames, ", "), 2)
    end

    local function MakeCountLabel(anchorBtn, r, g, b)
        local anchor = anchorBtn.icon or anchorBtn.Icon or anchorBtn
        local lbl = anchorBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlight", 7)
        lbl:SetPoint("BOTTOMRIGHT", anchor, "BOTTOMRIGHT", 1, 1)
        lbl:SetWidth(26)
        lbl:SetJustifyH("RIGHT")
        lbl:SetText("0")
        lbl:SetTextColor(r, g, b, 1)
        local fontPath = GameFontHighlight:GetFont()
        lbl:SetFont(fontPath, 13, "OUTLINE")
        lbl:SetShadowOffset(1, -1)
        lbl:SetShadowColor(0, 0, 0, 0.9)
        lbl:SetShown(iNIFDB.showRollCounts)
        return lbl
    end
    if needBtn then frame.iNIF_NeedCount = MakeCountLabel(needBtn, 1, 0.2, 0.2) end
    if greedBtn then frame.iNIF_GreedCount = MakeCountLabel(greedBtn, 0.2, 0.9, 0.2) end
    if passBtn then frame.iNIF_PassCount = MakeCountLabel(passBtn, 0.65, 0.65, 0.65) end

    -- Forever routes clicks straight to its loot button even when an addon
    -- child overlays it, so replace this one handler and retain the original
    -- for ordinary unchecked Greed clicks.
    local greedButton = greedBtn
    if greedButton then
        local originalOnClick = greedButton:GetScript("OnClick")
        greedButton:SetScript("OnClick", function(self, button, ...)
            -- Use frame.rollID which WoW updates for each new roll
            local currentRollID = frame.rollID
            if not currentRollID then
                iNIF:DebugMsg("No rollID on frame, calling original handler", 2) -- WARNING
                if originalOnClick then
                    originalOnClick(self, button, ...)
                end
                return
            end

            local isChecked = checkbox:GetChecked()
            if isChecked then
                -- Mark that checkbox is enabled and greed was clicked for this roll
                local roll = activeRolls[currentRollID]

                -- If roll is already processed, ignore this click (happens when RollOnLoot triggers the button again)
                if roll and roll.processed then
                    iNIF:DebugMsg("Ignoring Greed click on already-processed rollID: " .. currentRollID)
                    return
                end

                -- Some Forever button templates can emit more than one click
                -- callback for a single press. Monitoring is armed only once.
                if roll and roll.checkboxEnabled and roll.greedClicked then
                    return
                end

                -- If roll doesn't exist, create it now (fallback for missed START_LOOT_ROLL)
                if not roll then
                    iNIF:DebugMsg("Creating missing roll entry for rollID: " .. currentRollID, 2) -- WARNING
                    local texture, name, count, quality = GetLootRollItemInfo(currentRollID)
                    local itemLink = GetLootRollItemLink(currentRollID)

                    local remaining = GetRemainingRollSeconds(currentRollID) or 0
                    activeRolls[currentRollID] = {
                        startTime = GetTime(),
                        initialDuration = remaining,
                        needDetected = false,
                        neededBy = nil,
                        processed = false,
                        itemLink = itemLink or name or "Unknown Item",
                        itemCount = iNIF.IsSafeValue(count) and type(count) == "number" and count > 1 and count or nil,
                        itemQuality = quality or 0,
                        checkboxEnabled = false,
                        greedClicked = false,
                        iNIFGreeds = {},
                        iNIFCommSent = false,
                        enchanterNeedSent = false,
                        ourDecisionTime = nil,  -- Time when WE clicked Greed+checkbox
                    }
                    roll = activeRolls[currentRollID]
                    iNIF.PrepareLootRoll(currentRollID)
                    iNIF:DebugMsg("Created roll object, checking if it exists: " .. tostring(roll ~= nil) .. ", rollID=" .. currentRollID)

                    -- Verify it was actually stored
                    if activeRolls[currentRollID] then
                        iNIF:DebugMsg("Roll successfully stored in activeRolls[" .. currentRollID .. "]", 3) -- INFO
                    else
                        iNIF:DebugMsg("Roll was NOT stored in activeRolls[" .. currentRollID .. "]!", 1) -- ERROR
                    end
                end

                if roll then
                    if roll.ambiguousItem then
                        checkbox:SetChecked(false)
                        iNIF.WarnAmbiguousLootRoll()
                        return
                    end
                    roll.checkboxEnabled = true
                    roll.greedClicked = true
                    roll.ourDecisionTime = GetTime()  -- Record when we decided
                    roll.frame = frame
                    roll.checkbox = checkbox

                    iNIF:DebugMsg("Greed clicked with checkbox enabled for rollID: " .. currentRollID)

                    -- Send AceComm message to notify other iNIF users
                    if AceComm and not roll.iNIFCommSent and (IsInGroup() or IsInRaid()) then
                        roll.iNIFCommSent = true
                        local distribution = IsInRaid() and "RAID" or "PARTY"
                        local message = "GREED_CHECKBOX|" .. currentRollID .. "|" .. roll.itemLink
                        iNIF:SendCommMessage("iNIF", message, distribution, nil, "NORMAL")
                        if iNIFDB.debug then
                            iNIF:DebugMsg("Sent GREED_CHECKBOX comm: " .. message .. " on " .. distribution, 3) -- INFO
                        end
                    end

                    -- Check if someone already needed BEFORE we clicked Greed+Checkbox
                    -- In Enchanter Mode (green+ only): someone needed → skip (don't need back)
                    if roll.needDetected and roll.neededBy and not iNIFDB.enchanterMode then
                        iNIF:DebugMsg("Someone already needed this item before Greed+Checkbox: " .. roll.neededBy)
                        -- Roll Need immediately
                        RollOnLoot(currentRollID, 1) -- 1 = Need
                        -- Delay message by 0.5s to appear after WoW's item roll spam
                        local itemLink = roll.itemLink -- Capture in closure
                        local neededBy = roll.neededBy:gsub("^%[.-%]:%s*", ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|H.-|h", ""):gsub("|h", "")
                        C_Timer.After(0.5, function()
                            Print(Colors.Orange .. L["ChatRollingNeed"] .. string.format(L["ChatBecauseNeeded"], itemLink, neededBy))
                        end)

                        -- Announce to party/raid if enabled (delayed 0.5s like Print to avoid spam filters)
                        iNIF:DebugMsg("Party announce check: partyMessages=" .. tostring(iNIFDB.partyMessages) .. ", IsInGroup=" .. tostring(IsInGroup()) .. ", IsInRaid=" .. tostring(IsInRaid()), 3)
                        if iNIFDB.partyMessages and (IsInGroup() or IsInRaid()) then
                            local channel = IsInRaid() and "RAID" or "PARTY"
                            iNIF:DebugMsg("Preparing party announce on channel: " .. channel, 3)
                            local cleanPlayerName = roll.neededBy:gsub("^%[.-%]:%s*", ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|H.-|h", ""):gsub("|h", "")
                            local capturedItemLink = roll.itemLink -- Capture in closure
                            C_Timer.After(0.5, function()
                                iNIF:DebugMsg("Sending party announce: " .. cleanPlayerName .. " - " .. capturedItemLink, 3)
                                SendChatMessage(string.format(L["ChatPartyAutoNeed"], capturedItemLink, cleanPlayerName), channel)
                            end)
                        else
                            iNIF:DebugMsg("Party announce skipped - conditions not met", 3)
                        end

                        roll.processed = true
                        return
                    end

                    -- Hiding the Blizzard roll frame is a user preference, not a
                    -- debug-mode behavior. Keep monitoring in the background even
                    -- while Debug Mode is enabled for live testing.
                    if iNIFDB.hideLootFrame and not iNIF.ElvUILoaded then
                        SuppressLootRollFrame(frame, currentRollID)
                    end
                    if iNIFDB.enchanterMode then
                        Print(string.format(L["ChatMonitoringEnchanter"], roll.itemLink))
                    else
                        Print(string.format(L["ChatMonitoring"], roll.itemLink))
                    end

                    CheckMonitoredRoll(currentRollID)

                    -- DON'T call the original handler - we handle the roll later
                    return
                end
            else
                -- Checkbox not checked, let normal Greed happen
                if originalOnClick then
                    originalOnClick(self, button, ...)
                elseif RollOnLoot then
                    RollOnLoot(currentRollID, 2)
                end
            end
        end)
    end
end

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                     Roll Monitoring (CHAT_MSG_LOOT)                            │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
-- Called when Forever's localized loot chat reports a Need selection.
function iNIF.OnNeedDetected(playerName, itemLink, explicitRollID)
    playerName = iNIF.CleanPlayerName(playerName)
    if not playerName then return end
    local selectedRollID = iNIF.ResolveLootDecision(playerName, itemLink, "need", explicitRollID)
    if not selectedRollID then return end
    iNIF:DebugMsg("CHAT: Need detected from " .. playerName .. " for " .. (itemLink or "unknown item"), 3) -- INFO

    -- Find the matching active roll
    for rollID, roll in pairs(activeRolls) do
        if rollID == selectedRollID and not roll.processed then
            -- Check if this is the same item (compare item links or names)
            local rollItemLink = roll.itemLink

            -- Match by item link or by checking if itemLink contains the roll item
            if iNIF.LootItemsMatch(itemLink, rollItemLink) then
                iNIF:DebugMsg("Matched Need to rollID: " .. rollID)

                -- Check if it's not us
                local myName = iNIF.GetUnitPlayerName("player")
                if not iNIF.PlayerNamesMatch(playerName, myName) then
                    iNIF:DebugMsg("Need from OTHER PLAYER: " .. playerName)
                    roll.needDetected = true
                    roll.neededBy = playerName

                    -- Ninja detection: check if this player can equip the item
                    if iNIFDB.ninjaDetection then
                        local playerClass = iNIF.GetGroupMemberClass(playerName)
                        if playerClass then
                            iNIF.CheckNinjaForItem(playerName, playerClass, roll.itemLink)
                        end
                    end

                    -- Enchanter Mode: someone needs → skip (don't need back, let them have it)
                    if iNIFDB.enchanterMode then
                        iNIF:DebugMsg("Enchanter Mode: someone needed, skipping this item")
                        return
                    end

                    -- Only auto-roll if checkbox is already enabled
                    if roll.checkboxEnabled and roll.greedClicked then
                        -- Roll Need when someone ELSE needs
                        RollOnLoot(rollID, 1) -- 1 = Need
                        -- Delay message by 0.5s to appear after WoW's item roll spam
                        local itemLink = roll.itemLink -- Capture in closure
                        local playerWhoNeeded = playerName:gsub("^%[.-%]:%s*", ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|H.-|h", ""):gsub("|h", "")
                        C_Timer.After(0.5, function()
                            Print(Colors.Orange .. L["ChatRollingNeed"] .. string.format(L["ChatBecauseNeeded"], itemLink, playerWhoNeeded))
                        end)

                        -- Announce to party/raid if enabled (delayed 0.5s like Print to avoid spam filters)
                        iNIF:DebugMsg("Party announce check: partyMessages=" .. tostring(iNIFDB.partyMessages) .. ", IsInGroup=" .. tostring(IsInGroup()) .. ", IsInRaid=" .. tostring(IsInRaid()), 3)
                        if iNIFDB.partyMessages and (IsInGroup() or IsInRaid()) then
                            local channel = IsInRaid() and "RAID" or "PARTY"
                            iNIF:DebugMsg("Preparing party announce on channel: " .. channel, 3)
                            -- Clean player name from [Loot]: prefix, color codes and hyperlinks
                            local cleanPlayerName = playerName:gsub("^%[.-%]:%s*", ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|H.-|h", ""):gsub("|h", "")
                            local capturedItemLink = roll.itemLink -- Capture in closure
                            C_Timer.After(0.5, function()
                                iNIF:DebugMsg("Sending party announce: " .. cleanPlayerName .. " - " .. capturedItemLink, 3)
                                SendChatMessage(string.format(L["ChatPartyAutoNeed"], capturedItemLink, cleanPlayerName), channel)
                            end)
                        else
                            iNIF:DebugMsg("Party announce skipped - conditions not met", 3)
                        end

                        roll.processed = true
                        -- Don't clean up immediately - will be cleaned up by CANCEL_LOOT_ROLL event
                        return
                    else
                        iNIF:DebugMsg("Need detected but checkbox not enabled yet - will handle when Greed+Checkbox is clicked")
                    end
                    return
                else
                    iNIF:DebugMsg("Ignoring my own Need: " .. playerName)
                end
            end
        end
    end
end

local function RecordNonNeedChoice(playerName, itemLink, choice, explicitRollID)
    playerName = iNIF.CleanPlayerName(playerName)
    if not playerName then return end
    local rollID = iNIF.ResolveLootDecision(playerName, itemLink, choice, explicitRollID)
    if not rollID then return end

    CheckMonitoredRoll(rollID)
end

function iNIF.OnGreedDetected(playerName, itemLink, explicitRollID)
    RecordNonNeedChoice(playerName, itemLink, "greed", explicitRollID)
end

function iNIF.OnPassDetected(playerName, itemLink, explicitRollID)
    RecordNonNeedChoice(playerName, itemLink, "pass", explicitRollID)
end

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                            Frame Update Loop                                   │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
local updateTimer = 0
local function OnUpdate(self, elapsed)
    updateTimer = updateTimer + elapsed

    -- Check every 0.5 seconds (reduced from 0.1s to lower CPU usage)
    if updateTimer < 0.5 then
        return
    end
    updateTimer = 0

    local now = GetTime()
    for rollID, roll in pairs(activeRolls) do
        if roll.processed then
            if now >= roll.startTime + roll.initialDuration then iNIF.CompleteLootRoll(rollID) end
        else
            local remainingTime = GetRemainingRollSeconds(rollID)
            -- A stale or restricted timer must not interrupt other rolls.
            if remainingTime and remainingTime < 0 then
                iNIF.CompleteLootRoll(rollID)
            else
                CheckMonitoredRoll(rollID)
                if not roll.processed and remainingTime and remainingTime <= 2 and not iNIFDB.enchanterMode
                    and roll.checkboxEnabled and roll.greedClicked then
                    iNIF:DebugMsg("Timer reached 2 seconds for rollID: " .. rollID)
                    ProcessRoll(rollID)
                end
            end
        end
    end

    -- Update timer window if it exists
    if iNIF.timerWindow and iNIF.timerWindow.Update then
        iNIF.timerWindow:Update()
    end
end

iNIF.eventFrame:SetScript("OnUpdate", OnUpdate)
