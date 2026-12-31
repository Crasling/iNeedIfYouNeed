-- ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
-- ██╗ ███╗   ██╗ ███████╗ ███████╗ ██████╗  ██╗ ███████╗ ██╗   ██╗  ██████╗  ██╗   ██╗ ███╗   ██╗ ███████╗ ███████╗ ██████╗
-- ██║ ████╗  ██║ ██╔════╝ ██╔════╝ ██╔══██╗ ██║ ██╔════╝ ╚██╗ ██╔╝ ██╔═══██╗ ██║   ██║ ████╗  ██║ ██╔════╝ ██╔════╝ ██╔══██╗
-- ██║ ██╔██╗ ██║ █████╗   █████╗   ██║  ██║ ██║ █████╗    ╚████╔╝  ██║   ██║ ██║   ██║ ██╔██╗ ██║ █████╗   █████╗   ██║  ██║
-- ██║ ██║╚██╗██║ ██╔══╝   ██╔══╝   ██║  ██║ ██║ ██╔══╝     ╚██╔╝   ██║   ██║ ██║   ██║ ██║╚██╗██║ ██╔══╝   ██╔══╝   ██║  ██║
-- ██║ ██║ ╚████║ ███████╗ ███████╗ ██████╔╝ ██║ ██║         ██║    ╚██████╔╝ ╚██████╔╝ ██║ ╚████║ ███████╗ ███████╗ ██████╔╝
-- ╚═╝ ╚═╝  ╚═══╝ ╚══════╝ ╚══════╝ ╚═════╝  ╚═╝ ╚═╝         ╚═╝     ╚═════╝   ╚═════╝  ╚═╝  ╚═══╝ ╚══════╝ ╚══════╝ ╚═════╝
-- ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

local addonName, iNIF = ...
local L = iNIF.L or {}
local print = function(...) iNIF.PrintToChat(...) end

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                      iNIF — Event Handling, Menu & Minimap                     │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
-- Local aliases
local Colors = iNIF.Colors
local Title = iNIF.Title
local Version = iNIF.Version
local activeRolls = iNIF.activeRolls
local quickLootBinds = {}
local cancelledRolls = {}
local AceComm = iNIF.AceComm
local LDBroker = iNIF.LDBroker
local LDBIcon = iNIF.LDBIcon
local Print = function(...) return iNIF.Print(...) end
local CountTable = function(...) return iNIF.CountTable(...) end
local UpdateAllCheckboxes = iNIF.UpdateAllCheckboxes

local function RemoveWaitingRoll(rollID)
    local container = _G.GroupLootContainer
    local waiting = container and container.waitingRolls
    if not iNIF.IsSafeValue(waiting) or type(waiting) ~= "table" then return end
    for index = #waiting, 1, -1 do
        local entry = waiting[index]
        if iNIF.IsSafeValue(entry) and type(entry) == "table" and iNIF.IsSafeValue(entry.rollID) and entry.rollID == rollID then
            table.remove(waiting, index)
        end
    end
end

local function ClearCancelledRollUI(rollID)
    -- Blizzard's four frames only receive cancellations while they are shown.
    -- A QuickLoot roll may finish while its entry is still in waitingRolls.
    RemoveWaitingRoll(rollID)
    local token = {}
    cancelledRolls[rollID] = token
    C_Timer.After(0, function()
        if cancelledRolls[rollID] ~= token then return end
        -- START/CANCEL can be nested before Blizzard has finished inserting the
        -- queued entry. Recheck after the native event handlers have run.
        RemoveWaitingRoll(rollID)
        local container = _G.GroupLootContainer
        if container and type(GroupLootContainer_RemoveFrame) == "function" then
            for _, frame in ipairs(iNIF.GetLootRollFrames()) do
                if frame:IsShown() and iNIF.IsSafeValue(frame.rollID) and frame.rollID == rollID then
                    -- Use the container's removal path so another waiting roll
                    -- can take the released slot. Never hide a newly reused frame.
                    pcall(GroupLootContainer_RemoveFrame, container, frame)
                end
            end
        end
        cancelledRolls[rollID] = nil
    end)
end

local function StripLootPrefix(text)
    text = text:gsub("^|HlootHistory:[^|]*|h[^|]*|h:%s*", "")
        :gsub("^|Hchannel:[^|]*|h[^|]*|h:%s*", "")
    local label, rest = text:match("^%[([^%]]+)%]:%s*(.*)$")
    if label and (label == "Loot" or label == _G.LOOT) then return rest end
    return text
end

-- Preserve all loot arguments, including stack sizes, in format order.
local unpack = unpack or table.unpack
local lootFormats = {}
local function CompileLootFormat(formatString)
    local stringMarker = "\001"
    local numberMarker = "\002"
    local arguments = {}
    local positional = false
    local pattern = StripLootPrefix(formatString):gsub("%%(%d*)%$?([sd])", function(position, specifier)
        local index = tonumber(position)
        positional = positional or index ~= nil
        arguments[#arguments + 1] = index or #arguments + 1
        return specifier == "d" and numberMarker or stringMarker
    end)
    if #arguments == 0 then return false end
    pattern = pattern:gsub("([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1")
    pattern = pattern:gsub(stringMarker, "(.-)")
    pattern = "^" .. pattern:gsub(numberMarker, "(%%d+)") .. "$"
    local format = { pattern = pattern }
    if positional then
        local sorted = { unpack(arguments) }
        table.sort(sorted)
        format.arguments = arguments
        format.sorted = sorted
    end
    return format
end

local function MatchGlobalFormat(message, formatString)
    if type(message) ~= "string" or type(formatString) ~= "string" then return nil end
    if not iNIF.IsSafeValue(message) or not iNIF.IsSafeValue(formatString) then return nil end
    local format = lootFormats[formatString]
    if format == nil then
        format = CompileLootFormat(formatString)
        lootFormats[formatString] = format
    end
    if not format then return nil end
    if not format.arguments then return message:match(format.pattern) end

    local captures = { message:match(format.pattern) }
    if not captures[1] then return nil end
    local valuesByPosition = {}
    for index, position in ipairs(format.arguments) do
        valuesByPosition[position] = captures[index]
    end
    for index, position in ipairs(format.sorted) do
        captures[index] = valuesByPosition[position]
    end
    return unpack(captures)
end

local function ResolveLootPlayerName(name)
    local cleanName = iNIF.CleanPlayerName(name)
    if not cleanName then return nil end
    if cleanName:lower() == tostring(_G.YOU or "You"):lower() then
        return iNIF.GetUnitPlayerName("player")
    end
    return cleanName
end

local function MatchLocalizedChoice(message, otherFormat, selfFormat)
    local itemLink = MatchGlobalFormat(message, selfFormat)
    if itemLink then
        return iNIF.GetUnitPlayerName("player"), itemLink
    end
    local playerName
    playerName, itemLink = MatchGlobalFormat(message, otherFormat)
    playerName = ResolveLootPlayerName(playerName)
    if playerName and itemLink then
        return playerName, itemLink
    end
end

local function MatchRollSelection(message, action, otherFormat, selfFormat)
    local selfItem = message:match("^You%s+have selected " .. action .. " for:%s*(.+)$")
    if selfItem then
        return iNIF.GetUnitPlayerName("player"), selfItem
    end

    local playerName, itemLink = message:match("^(.-)%s+has selected " .. action .. " for:%s*(.+)$")
    if playerName then
        return ResolveLootPlayerName(playerName), itemLink
    end

    return MatchLocalizedChoice(message, otherFormat, selfFormat)
end

local function MatchPassSelection(message)
    local playerName, itemLink = message:match("^(.-)%s+passed on:%s*(.+)$")
    if playerName then
        return ResolveLootPlayerName(playerName), itemLink
    end

    playerName, itemLink = MatchLocalizedChoice(message, _G.LOOT_ROLL_PASSED, _G.LOOT_ROLL_PASSED_SELF)
    if playerName then return playerName, itemLink end
    playerName, itemLink = MatchLocalizedChoice(message, _G.LOOT_ROLL_PASSED_AUTO, _G.LOOT_ROLL_PASSED_SELF_AUTO)
    if playerName then return playerName, itemLink end
    return MatchLocalizedChoice(message, _G.LOOT_ROLL_PASSED_AUTO_FEMALE)
end

-- The winner chat message may arrive after CANCEL_LOOT_ROLL. Retain completed
-- rolls briefly so the tracker can record late results.
local function TrackLootRollWin(playerName, itemLink)
    if not iNIFCharDB.rollTracker then return false end
    local roll = iNIF.FindTrackedLootRoll(itemLink)
    if not roll then return false end
    return iNIF.TrackRollWin(roll, playerName, itemLink)
end

local function TrackChatRollResult(message, choice, kind)
    local score, itemLink, playerName = MatchGlobalFormat(message, _G["LOOT_ROLL_ROLLED_" .. kind])
    if not score and choice == "need" then
        score, itemLink, playerName = MatchGlobalFormat(message, _G.LOOT_ROLL_ROLLED_NEED_ROLE_BONUS)
    end
    if score then
        iNIF.TrackLootDice(ResolveLootPlayerName(playerName), itemLink, choice, tonumber(score))
        return true
    end

    playerName, score, itemLink = MatchGlobalFormat(message, _G["LOOT_ROLL_WON_NO_SPAM_" .. kind])
    if not score then
        score, itemLink = MatchGlobalFormat(message, _G["LOOT_ROLL_YOU_WON_NO_SPAM_" .. kind])
        if score then playerName = iNIF.GetUnitPlayerName("player") end
    end
    if score then
        playerName = ResolveLootPlayerName(playerName)
        iNIF.TrackLootDice(playerName, itemLink, choice, tonumber(score))
        TrackLootRollWin(playerName, itemLink)
        return true
    end
end

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                             Event Handler                                      │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
local function OnEvent(self, event, ...)
    if event == "ADDON_LOADED" then
        local loadedAddon = ...
        if loadedAddon == addonName then
            iNIF.InitializeDatabases()

            -- Register minimap icon with saved position (must happen after SavedVars load)
            if LDBIcon and iNIF.MinimapDataObject then
                if not iNIFDB.minimapButton then
                    iNIFDB.minimapButton = { hide = false, minimapPos = -30, showInCompartment = true }
                end
                iNIFDB.minimapButton.showInCompartment = true
                LDBIcon:Register("iNeedIfYouNeed", iNIF.MinimapDataObject, iNIFDB.minimapButton)
            end

            -- Initialize AceComm
            if AceComm then
                AceComm:Embed(iNIF)
                iNIF:RegisterComm("iNIF", "OnCommReceived")
                if iNIFDB.debug then
                    iNIF:DebugMsg("AceComm initialized and registered prefix 'iNIF'", 3) -- INFO
                end
            else
                iNIF:DebugMsg("AceComm-3.0 not found! Cross-addon communication disabled.", 1) -- ERROR
            end

            -- Show the startup message after the initial load has settled.
            C_Timer.After(2, function()
                local gameName = iNIF.GameVersionName or "Unknown Version"
                print(L["DebugPrefix"] .. string.format(L["StartupMessage"], Title, gameName, Colors.Green .. "v" .. Version .. Colors.iNIF))
                if iNIF.ElvUILoaded then
                    iNIF:DebugMsg("ElvUI detected — frame hide suppressed, extended frame search delay active", 3)
                end

                -- Welcome message (once per version)
                if iNIFDB.WelcomeMessage ~= Version then
                    local playerName = iNIF.GetUnitPlayerName("player")
                    local _, class = UnitClass("player")
                    local classColor = "|cFFFFFFFF"
                    if class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class] then
                        local c = RAID_CLASS_COLORS[class]
                        classColor = string.format("|cFF%02x%02x%02x", c.r * 255, c.g * 255, c.b * 255)
                    end
                    print(L["WelcomeStart"] .. classColor .. playerName .. L["WelcomeEnd"])
                    iNIFDB.WelcomeMessage = Version
                end
            end)
        end

    elseif event == "PLAYER_LOGIN" then
        iNIF.RefreshGroupRoster()
        -- Create options panel after everything is loaded
        C_Timer.After(0.5, function()
            iNIF.CreateOptionsPanel()
            iNIF.MaybeShowWhatsNew()
        end)

        -- Create timer window (hide unless debug mode or user wants to see it)
        C_Timer.After(0.6, function()
            iNIF.timerWindow = iNIF.CreateTimerWindow()
            if not iNIFDB.debug and iNIFDB.hideMonitorWindow then
                iNIF.timerWindow:Hide()
            end
        end)

    elseif event == "ROLE_CHANGED_INFORM" then
        local changedName, _, _, newRole = ...
        iNIF.RefreshTrackedRollRoles(iNIF.RefreshGroupRoster(changedName, newRole))
    elseif event == "GROUP_ROSTER_UPDATE" or event == "PLAYER_ROLES_ASSIGNED" or event == "PLAYER_REGEN_ENABLED" then
        local roster = iNIF.RefreshGroupRoster()
        iNIF.RefreshTrackedRollRoles(roster)
        if event == "GROUP_ROSTER_UPDATE" then iNIF.RefreshDungeonRoster(roster) end

    elseif event == "PLAYER_DEAD" then
        iNIF.NoteDungeonDeath()

    elseif event == "PLAYER_ALIVE" or event == "PLAYER_UNGHOST" then
        iNIF.NoteDungeonResurrection()

    elseif event == "GROUP_LEFT" or event == "GROUP_JOINED" then
        local category = ...
        if not LE_PARTY_CATEGORY_INSTANCE or category ~= LE_PARTY_CATEGORY_INSTANCE then
            iNIF.ClearDungeonCorpseReturn()
        end

    elseif event == "START_LOOT_ROLL" then
        local rollID, rollTime, lootHandle = ...
        if type(rollID) ~= "number" or type(rollTime) ~= "number" then return end
        if not iNIF.IsSafeValue(rollID) or not iNIF.IsSafeValue(rollTime) then return end
        quickLootBinds[rollID] = nil
        cancelledRolls[rollID] = nil
        iNIF:DebugMsg("START_LOOT_ROLL: " .. tostring(rollID))

        -- Don't process if addon is disabled
        if not iNIFDB.enabled then
            iNIF:DebugMsg("Addon disabled, ignoring loot roll", 3) -- INFO
            return
        end

        -- Only process loot rolls when in a group or raid
        if not IsInGroup() and not IsInRaid() then
            iNIF:DebugMsg("Not in group or raid, ignoring loot roll", 3) -- INFO
            return
        end

        -- Get item info immediately
        local texture, name, count, quality, bindOnPickup, canNeed, canGreed = GetLootRollItemInfo(rollID)
        local itemLink = GetLootRollItemLink(rollID)
        if not iNIF.IsSafeValue(name) then name = nil end
        if not iNIF.IsSafeValue(itemLink) then itemLink = nil end
        if not iNIF.IsSafeValue(quality) then quality = nil end

        iNIF:DebugMsg("START_LOOT_ROLL got item info: name=" .. tostring(name) .. ", itemLink=" .. tostring(itemLink) .. ", quality=" .. tostring(quality))

        -- QuickLoot check
        local qlAction = name and iNIFCharDB.quickLoot[name]
        if qlAction ~= nil and not iNIFCharDB.quickLootLinks[name] and iNIF.ParseQuickLootItemLink(itemLink) then
            iNIFCharDB.quickLootLinks[name] = itemLink
        end
        local qlAutoToggle = qlAction == 3
        local qlInstant = qlAction ~= nil and not qlAutoToggle
        if qlAutoToggle then iNIF:DebugMsg("QuickLoot: Auto Toggle mode for " .. tostring(name), 3) end

        -- Forever supplies the roll duration in milliseconds with the event.
        local rollDuration = rollTime / 1000
        activeRolls[rollID] = {
            startTime = GetTime(),
            initialDuration = rollDuration,
            lootHandle = iNIF.IsSafeValue(lootHandle) and type(lootHandle) == "number" and lootHandle or nil,
            needDetected = false,
            neededBy = nil,
            processed = qlInstant,
            itemLink = itemLink or name or "Unknown Item",
            itemCount = iNIF.IsSafeValue(count) and type(count) == "number" and count > 1 and count or nil,
            itemQuality = quality or 0,  -- 0=Poor, 1=Common, 2=Uncommon, 3=Rare, 4=Epic
            checkboxEnabled = false,  -- Will be set to true when user clicks Greed with checkbox
            greedClicked = false,     -- Track if user has clicked Greed
            iNIFGreeds = {},          -- Track iNIF users who greeded with checkbox: {playerName = true}
            iNIFCommSent = false,     -- Track if we sent our comm message
            enchanterNeedSent = false, -- Track if Enchanter Mode already Needed this item
            ourDecisionTime = nil,     -- Time when WE clicked Greed+checkbox
            quickLootAutoToggle = qlAutoToggle,  -- QuickLoot Auto Toggle: pre-check checkbox
        }

        local prepared = false
        if qlInstant then
            local quickRoll = activeRolls[rollID]
            if iNIFCharDB.rollTracker then
                iNIF.PrepareLootRoll(rollID)
                prepared = true
            else
                activeRolls[rollID] = nil
            end
            local actionName = qlAction == 1 and "Need" or qlAction == 2 and "Greed" or "Pass"
            local canRoll
            if qlAction == 1 then canRoll = canNeed
            elseif qlAction == 2 then canRoll = canGreed end
            local ruleLink = iNIFCharDB.quickLootLinks[name]
            local pending
            if iNIF.IsSafeValue(bindOnPickup) and (bindOnPickup == true or bindOnPickup == 1)
                and iNIF.IsSafeValue(canRoll) and (canRoll == true or canRoll == 1)
                and (not ruleLink or iNIF.LootItemsMatch(ruleLink, itemLink)) then
                -- Confirmation can fire during RollOnLoot, even with tracking disabled.
                pending = { action = qlAction, name = name, itemLink = itemLink, expiresAt = GetTime() + rollDuration }
                quickLootBinds[rollID] = pending
            end
            local ok, result = pcall(RollOnLoot, rollID, qlAction)
            if not ok or not iNIF.IsSafeValue(result) or result == false then
                quickLootBinds[rollID] = nil
                iNIF:DebugMsg("QuickLoot roll could not be submitted", 2)
                if cancelledRolls[rollID] or (activeRolls[rollID] and activeRolls[rollID] ~= quickRoll) then return end
                -- Keep a failed automatic choice available for manual rolling,
                -- including when its frame is still waiting for a visible slot.
                activeRolls[rollID] = quickRoll
                quickRoll.processed = false
            else
                if pending and quickLootBinds[rollID] == pending then
                    C_Timer.After(rollDuration, function()
                        if quickLootBinds[rollID] == pending then quickLootBinds[rollID] = nil end
                    end)
                end
                print(L["PrintPrefix"] .. string.format(L["QuickLootAutoRoll"], actionName, itemLink or name))
                iNIF:DebugMsg("QuickLoot: Rolled " .. actionName .. " on " .. tostring(name), 3)
                return
            end
        end

        if not prepared then iNIF.PrepareLootRoll(rollID) end
        iNIF:DebugMsg("Started timer for rollID: " .. rollID .. ", stored itemLink: " .. tostring(activeRolls[rollID].itemLink) .. ", duration: " .. string.format("%.1fs", rollDuration))

        -- Find and enhance the roll frame (give ElvUI extra time to skin the frame)
        local roll = activeRolls[rollID]
        local frameSearchDelay = iNIF.ElvUILoaded and 0.3 or 0.1
        local function AttachRollFrame()
            if not iNIFDB.enabled or activeRolls[rollID] ~= roll or roll.processed then return end
            -- Forever places active roll frames in GroupLootContainer.rollFrames.
            for _, frame in ipairs(iNIF.GetLootRollFrames()) do
                if frame and frame:IsShown() then
                    local frameRollID = frame.rollID
                    if frameRollID == rollID then
                        roll.frame = frame
                        if frame.iNIF_HiddenRoll and frame.iNIF_HiddenRoll.rollID ~= rollID then
                            iNIF.RestoreLootRollFrame(frame)
                        end
                        -- If already enhanced, reset checkbox for new roll
                        if frame.iNIF_Enhanced and frame.iNIF_Checkbox then
                            iNIF:DebugMsg("Resetting checkbox to UNCHECKED for new rollID: " .. rollID, 3) -- INFO
                            -- Always reset to unchecked for new rolls
                            frame.iNIF_Checkbox:SetChecked(false)
                            -- Also update saved state if remember state is enabled
                            if iNIFDB.checkboxRememberState then
                                iNIFDB.checkboxChecked = false
                            end
                            -- Update Enchanter Mode label and icons
                            if frame.iNIF_EnchanterLabel then
                                frame.iNIF_EnchanterLabel:SetShown(iNIFDB.enchanterMode)
                            end
                            if frame.iNIF_Checkbox.UpdateMode then
                                frame.iNIF_Checkbox.UpdateMode()
                            end
                        else
                            iNIF.EnhanceRollFrame(frame, rollID)
                        end
                        -- QuickLoot Auto Toggle: pre-check the checkbox
                        if activeRolls[rollID] and not activeRolls[rollID].ambiguousItem
                            and activeRolls[rollID].quickLootAutoToggle and frame.iNIF_Checkbox then
                            frame.iNIF_Checkbox:SetChecked(true)
                            if iNIFDB.checkboxRememberState then
                                iNIFDB.checkboxChecked = true
                            end
                            print(L["PrintPrefix"] .. string.format(L["QuickLootAutoToggle"], activeRolls[rollID].itemLink or ""))
                            iNIF:DebugMsg("QuickLoot: Auto-toggled checkbox for rollID: " .. rollID, 3)
                        end
                        iNIF.UpdateRollCounters(rollID)
                        return
                    end
                end
            end
            -- A roll can be queued until Blizzard frees one of its visible slots.
            if GetTime() < roll.startTime + roll.initialDuration then
                C_Timer.After(0.5, AttachRollFrame)
            end
        end
        C_Timer.After(frameSearchDelay, AttachRollFrame)

    elseif event == "CANCEL_LOOT_ROLL" then
        local rollID = ...
        if type(rollID) ~= "number" or not iNIF.IsSafeValue(rollID) then return end
        if (iNIFDB and iNIFDB.enabled) or activeRolls[rollID] or quickLootBinds[rollID] then ClearCancelledRollUI(rollID) end
        quickLootBinds[rollID] = nil
        iNIF:DebugMsg("CANCEL_LOOT_ROLL: " .. tostring(rollID))
        iNIF.CompleteLootRoll(rollID)

    elseif event == "CANCEL_ALL_LOOT_ROLLS" then
        quickLootBinds = {}
        cancelledRolls = {}
        for rollID in pairs(activeRolls) do iNIF.CompleteLootRoll(rollID) end

    elseif event == "LOOT_HISTORY_UPDATE_DROP" then
        iNIF.TrackLootHistoryDrop(...)

    elseif event == "CHAT_MSG_LOOT" or event == "CHAT_MSG_SYSTEM" then
        -- Don't process if addon is disabled
        if not iNIFDB.enabled then
            return
        end

        local message = ...
        if type(message) ~= "string" or not iNIF.IsSafeValue(message) then return end

        local cleanMessage = StripLootPrefix(message)
        if event == "CHAT_MSG_SYSTEM" and MatchGlobalFormat(cleanMessage, _G.INSTANCE_RESET_SUCCESS) then
            iNIF.ClearDungeonCorpseReturn()
        end

        local playerName, itemLink = MatchRollSelection(
            cleanMessage, "Need", _G.LOOT_ROLL_NEED, _G.LOOT_ROLL_NEED_SELF)
        if playerName and itemLink then
            iNIF:DebugMsg(event .. ": " .. playerName .. " needed " .. itemLink)
            iNIF.OnNeedDetected(playerName, itemLink)
            return
        end

        playerName, itemLink = MatchRollSelection(
            cleanMessage, "Greed", _G.LOOT_ROLL_GREED, _G.LOOT_ROLL_GREED_SELF)
        if playerName and itemLink then
            iNIF:DebugMsg(event .. ": " .. playerName .. " greeded " .. itemLink)
            iNIF.OnGreedDetected(playerName, itemLink)
            return
        end

        playerName, itemLink = MatchPassSelection(cleanMessage)
        if playerName and itemLink then
            iNIF:DebugMsg(event .. ": " .. playerName .. " passed " .. itemLink)
            iNIF.OnPassDetected(playerName, itemLink)
            return
        end

        if TrackChatRollResult(cleanMessage, "need", "NEED")
            or TrackChatRollResult(cleanMessage, "greed", "GREED") then return end

        -- Forever announces the winner before the normal loot receipt.
        local winnerName, winningItem = cleanMessage:match("^(.-)%s+won:%s*(.+)$")
        if winnerName and winningItem then
            winnerName = ResolveLootPlayerName(winnerName)
            TrackLootRollWin(winnerName, winningItem)
            return
        end

        winningItem = MatchGlobalFormat(cleanMessage, _G.LOOT_ROLL_YOU_WON)
        if winningItem then
            TrackLootRollWin(iNIF.GetUnitPlayerName("player"), winningItem)
            return
        end

        winnerName, winningItem = MatchGlobalFormat(cleanMessage, _G.LOOT_ROLL_WON)
        if winnerName and winningItem then
            winnerName = ResolveLootPlayerName(winnerName)
            TrackLootRollWin(winnerName, winningItem)
            return
        end

        -- Only continue with loot-receive tracking for CHAT_MSG_LOOT
        if event == "CHAT_MSG_SYSTEM" then return end

        local selfLootLink, matCount = MatchGlobalFormat(cleanMessage, _G.LOOT_ITEM_SELF_MULTIPLE)
        if not selfLootLink then selfLootLink = MatchGlobalFormat(cleanMessage, _G.LOOT_ITEM_SELF) end
        if selfLootLink then
            local matLink = selfLootLink
            matCount = tonumber(matCount) or 1

            -- Check if this is a disenchant result (pending DE within 3 second window)
            if iNIF.pendingDisenchant and (GetTime() - iNIF.pendingDisenchant.timestamp) < 3 then
                iNIF.OnDisenchantResult(matLink, matCount)
            end

            TrackLootRollWin(iNIF.GetUnitPlayerName("player"), matLink)
        end

        local otherPlayer, otherLootLink = MatchGlobalFormat(cleanMessage, _G.LOOT_ITEM_MULTIPLE)
        if not otherPlayer then
            otherPlayer, otherLootLink = MatchGlobalFormat(cleanMessage, _G.LOOT_ITEM)
        end
        if otherPlayer and otherLootLink then
            otherPlayer = ResolveLootPlayerName(otherPlayer)
            TrackLootRollWin(otherPlayer, otherLootLink)
        end

        -- Unmatched message (only log if not a loot receive)
        local routineRollResult = cleanMessage:find(" Roll - ", 1, true)
            and cleanMessage:find(" for ", 1, true)
        if not selfLootLink and not otherPlayer and not routineRollResult then
            iNIF:DebugMsg("CHAT_MSG_LOOT (not matched): " .. message)
        end

    elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
        local unitTarget, castGUID, spellID = ...
        if not iNIF.IsSafeValue(spellID) then return end
        -- Disenchant spell ID: 13262
        if unitTarget == "player" and spellID == 13262 then
            iNIF.OnDisenchantCast()
        end

    elseif event == "CONFIRM_LOOT_ROLL" then
        local rollID, rollType = ...
        if type(rollID) ~= "number" or type(rollType) ~= "number" then return end
        if not iNIF.IsSafeValue(rollID) or not iNIF.IsSafeValue(rollType) then return end
        iNIF:DebugMsg("CONFIRM_LOOT_ROLL for roll: " .. tostring(rollID))

        local pending = quickLootBinds[rollID]
        if pending then
            if rollType ~= pending.action then return end
            quickLootBinds[rollID] = nil
            local ruleLink = iNIFCharDB.quickLootLinks[pending.name]
            if not iNIFDB.enabled or GetTime() >= pending.expiresAt
                or iNIFCharDB.quickLoot[pending.name] ~= pending.action
                or (ruleLink and not iNIF.LootItemsMatch(ruleLink, pending.itemLink)) then return end
            local ok, result = pcall(ConfirmLootRoll, rollID, rollType)
            if ok and iNIF.IsSafeValue(result) and result ~= false then
                iNIF:DebugMsg("Confirmed QuickLoot bind-on-pickup roll " .. rollID, 3)
                if StaticPopup_Hide then
                    -- Give the game's confirmation handler time to finish showing its dialog.
                    C_Timer.After(0, function() StaticPopup_Hide("CONFIRM_LOOT_ROLL", rollID) end)
                end
            end
            return
        end

        -- Check if we have an active monitored roll
        local hasMonitoredRoll = false
        local roll = activeRolls[rollID]
        if roll and roll.checkboxEnabled and roll.greedClicked then
            hasMonitoredRoll = true
            iNIF:DebugMsg("Found monitored roll: " .. tostring(rollID) .. ", confirming BoP roll")
        end

        -- Only auto-confirm if we have a monitored roll (user clicked Greed+checkbox)
        if hasMonitoredRoll then
            iNIF:DebugMsg("Confirming BoP group roll", 3) -- INFO
            ConfirmLootRoll(rollID, rollType)
        else
            iNIF:DebugMsg("No monitored roll, not auto-confirming BoP")
        end

    elseif event == "PLAYER_ENTERING_WORLD" then
        quickLootBinds = {}
        cancelledRolls = {}
        iNIF.UpdateDungeonRollRun()
        local isLogin, isReload = ...
        if not isLogin and not isReload then
            local inInstance, instanceType = IsInInstance()
            if iNIF.IsSafeValue(inInstance) and iNIF.IsSafeValue(instanceType) and inInstance
                and (instanceType == "party" or instanceType == "raid") then
                local status
                if not iNIFDB.enabled then
                    status = L["StatusDisabled"]
                elseif iNIFDB.enchanterMode then
                    status = L["StatusEnchanterMode"]
                else
                    status = L["StatusEnabled"]
                end
                print(L["PrintPrefix"] .. L["TooltipStatus"] .. status)
            end
        end
    end
end

-- Register events
local function RegisterForeverEvent(event)
    if C_EventUtils.IsEventValid(event) then
        iNIF.eventFrame:RegisterEvent(event)
    end
end

RegisterForeverEvent("ADDON_LOADED")
RegisterForeverEvent("PLAYER_LOGIN")
RegisterForeverEvent("PLAYER_ENTERING_WORLD")
RegisterForeverEvent("GROUP_ROSTER_UPDATE")
RegisterForeverEvent("GROUP_LEFT")
RegisterForeverEvent("GROUP_JOINED")
RegisterForeverEvent("PLAYER_DEAD")
RegisterForeverEvent("PLAYER_ALIVE")
RegisterForeverEvent("PLAYER_UNGHOST")
RegisterForeverEvent("PLAYER_ROLES_ASSIGNED")
RegisterForeverEvent("ROLE_CHANGED_INFORM")
RegisterForeverEvent("PLAYER_REGEN_ENABLED")
RegisterForeverEvent("START_LOOT_ROLL")
RegisterForeverEvent("CANCEL_LOOT_ROLL")
RegisterForeverEvent("CANCEL_ALL_LOOT_ROLLS")
RegisterForeverEvent("LOOT_HISTORY_UPDATE_DROP")
RegisterForeverEvent("CHAT_MSG_LOOT")
RegisterForeverEvent("CHAT_MSG_SYSTEM")
RegisterForeverEvent("CONFIRM_LOOT_ROLL")
if C_EventUtils.IsEventValid("UNIT_SPELLCAST_SUCCEEDED") then
    iNIF.eventFrame:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
end
iNIF.eventFrame:SetScript("OnEvent", OnEvent)

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                            Custom Menu Frame                                   │
-- ╰────────────────────────────────────────────────────────────────────────────────╯

-- Create the main menu panel
local iNIFMenuPanel = iNIF.CreateiNIFStyleFrame(UIParent, 280, 310, {"CENTER", UIParent, "CENTER"})
_G.iNIFMenuPanel = iNIFMenuPanel
iNIFMenuPanel:Hide()
iNIFMenuPanel:EnableMouse(true)
iNIFMenuPanel:SetMovable(true)
iNIFMenuPanel:SetFrameStrata("HIGH")
iNIFMenuPanel:SetClampedToScreen(true)

-- Drag functionality
iNIFMenuPanel:RegisterForDrag("LeftButton", "RightButton")
iNIFMenuPanel:SetScript("OnDragStart", function(self) self:StartMoving() end)
iNIFMenuPanel:SetScript("OnDragStop", function(self) self:StopMovingOrSizing(); self:SetUserPlaced(true) end)

-- Title bar
local titleBar = iNIF.SettingsStyle.Header(iNIFMenuPanel, 36)

-- Title text
local titleText = titleBar:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
titleText:SetPoint("LEFT", 14, 0)
titleText:SetText(L["MenuTitle"] .. Colors.Green .. " v" .. Version)

-- Menu content
local yOffset = -45

-- Enable/Disable checkbox
local enableCheck = CreateFrame("CheckButton", nil, iNIFMenuPanel, "UICheckButtonTemplate")
enableCheck:SetPoint("TOPLEFT", 20, yOffset)
enableCheck.text:SetText(Colors.iNIF .. L["MenuEnableAddon"])
enableCheck:SetChecked(iNIFDB.enabled)
table.insert(iNIF.CheckboxRegistry.enabled, enableCheck)
enableCheck:SetScript("OnClick", function(self)
    local checked = self:GetChecked()
    iNIFDB.enabled = checked
    iNIF:DebugMsg(checked and L["StatusEnabled"] or L["StatusDisabled"])
    UpdateAllCheckboxes("enabled", checked)
end)
yOffset = yOffset - 30

-- Show notifications checkbox
local notifyCheck = CreateFrame("CheckButton", nil, iNIFMenuPanel, "UICheckButtonTemplate")
notifyCheck:SetPoint("TOPLEFT", 20, yOffset)
notifyCheck.text:SetText(Colors.iNIF .. L["MenuShowNotifications"])
notifyCheck:SetChecked(iNIFDB.showNotifications)
table.insert(iNIF.CheckboxRegistry.showNotifications, notifyCheck)
notifyCheck:SetScript("OnClick", function(self)
    local checked = self:GetChecked()
    iNIFDB.showNotifications = checked
    iNIF:DebugMsg(L["SlashNotifications"] .. (checked and L["SlashEnabled"] or L["SlashDisabled"]))
    UpdateAllCheckboxes("showNotifications", checked)
end)
yOffset = yOffset - 30

-- Party announcements checkbox
local partyCheck = CreateFrame("CheckButton", nil, iNIFMenuPanel, "UICheckButtonTemplate")
partyCheck:SetPoint("TOPLEFT", 20, yOffset)
partyCheck.text:SetText(Colors.iNIF .. L["MenuPartyAnnouncements"])
partyCheck:SetChecked(iNIFDB.partyMessages)
table.insert(iNIF.CheckboxRegistry.partyMessages, partyCheck)
partyCheck:SetScript("OnClick", function(self)
    local checked = self:GetChecked()
    iNIFDB.partyMessages = checked
    iNIF:DebugMsg(L["SlashPartyMessages"] .. (checked and L["SlashEnabled"] or L["SlashDisabled"]))
    UpdateAllCheckboxes("partyMessages", checked)
end)
yOffset = yOffset - 30

-- Hide loot frame checkbox
local hideLootCheck = CreateFrame("CheckButton", nil, iNIFMenuPanel, "UICheckButtonTemplate")
hideLootCheck:SetPoint("TOPLEFT", 20, yOffset)
hideLootCheck.text:SetText(Colors.iNIF .. L["MenuHideLootFrame"])
hideLootCheck:SetChecked(iNIFDB.hideLootFrame)
table.insert(iNIF.CheckboxRegistry.hideLootFrame, hideLootCheck)
hideLootCheck:SetScript("OnClick", function(self)
    local checked = self:GetChecked()
    iNIFDB.hideLootFrame = checked
    iNIF:DebugMsg("Hide loot frame " .. (checked and L["SlashEnabled"] or L["SlashDisabled"]))
    UpdateAllCheckboxes("hideLootFrame", checked)
end)
yOffset = yOffset - 30

-- Hide monitor window checkbox
local hideMonitorWindowCheck = CreateFrame("CheckButton", nil, iNIFMenuPanel, "UICheckButtonTemplate")
hideMonitorWindowCheck:SetPoint("TOPLEFT", 20, yOffset)
hideMonitorWindowCheck.text:SetText(Colors.iNIF .. L["MenuHideMonitor"])
hideMonitorWindowCheck:SetChecked(iNIFDB.hideMonitorWindow)
table.insert(iNIF.CheckboxRegistry.hideMonitorWindow, hideMonitorWindowCheck)
hideMonitorWindowCheck:SetScript("OnClick", function(self)
    local checked = self:GetChecked()
    iNIFDB.hideMonitorWindow = checked
    iNIF:DebugMsg("Hide monitor window " .. (checked and L["SlashEnabled"] or L["SlashDisabled"]))
    UpdateAllCheckboxes("hideMonitorWindow", checked)

    -- Show/hide timer window immediately
    if iNIF.timerWindow then
        if checked and not iNIFDB.debug then
            iNIF.timerWindow:Hide()
        elseif not checked or iNIFDB.debug then
            iNIF.timerWindow:Show()
        end
    end
end)
yOffset = yOffset - 30

-- Debug mode checkbox
local debugCheck = CreateFrame("CheckButton", nil, iNIFMenuPanel, "UICheckButtonTemplate")
debugCheck:SetPoint("TOPLEFT", 20, yOffset)
debugCheck.text:SetText(Colors.iNIF .. L["MenuDebugMode"])
debugCheck:SetChecked(iNIFDB.debug)
table.insert(iNIF.CheckboxRegistry.debug, debugCheck)
debugCheck:SetScript("OnClick", function(self)
    iNIF.SetDebugMode(self:GetChecked(), true)
end)
yOffset = yOffset - 40

-- Settings button
local settingsButton = CreateFrame("Button", nil, iNIFMenuPanel, "BackdropTemplate")
settingsButton:SetSize(120, 26)
settingsButton:SetPoint("TOPLEFT", 20, yOffset)
iNIF.SettingsStyle.Button(settingsButton)
settingsButton:SetText(L["MenuFullSettings"])
settingsButton:SetScript("OnClick", function()
    if iNIF.InCombat then print(L["InCombat"]) return end
    iNIFMenuPanel:Hide()
    if iNIF.SettingsFrame then
        iNIF.SettingsFrame:Show()
    end
end)

-- Refresh checkboxes when menu opens
iNIFMenuPanel:SetScript("OnShow", function()
    enableCheck:SetChecked(iNIFDB.enabled)
    notifyCheck:SetChecked(iNIFDB.showNotifications)
    partyCheck:SetChecked(iNIFDB.partyMessages)
    hideLootCheck:SetChecked(iNIFDB.hideLootFrame)
    hideMonitorWindowCheck:SetChecked(iNIFDB.hideMonitorWindow)
    debugCheck:SetChecked(iNIFDB.debug)
end)

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                          Menu Toggle Functions                                 │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
function iNIF.MenuToggle()
    if iNIF.InCombat then print(L["InCombat"]) return end
    if iNIFMenuPanel:IsVisible() then
        iNIFMenuPanel:Hide()
    else
        iNIFMenuPanel:Show()
    end
end

function iNIF.MenuClose()
    iNIFMenuPanel:Hide()
end

function iNIF.MenuOpen()
    if iNIF.InCombat then print(L["InCombat"]) return end
    iNIFMenuPanel:Show()
end

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                       Disenchant Detection Functions                           │
-- ╰────────────────────────────────────────────────────────────────────────────────╯

-- Called when UNIT_SPELLCAST_SUCCEEDED fires with Disenchant (spellID 13262)
function iNIF.OnDisenchantCast()
    iNIF:DebugMsg("Disenchant cast completed", 3)
    iNIF.pendingDisenchant = {
        timestamp = GetTime(),
        mats = {},
    }
    -- Clear pending after 3 seconds
    C_Timer.After(3, function()
        if iNIF.pendingDisenchant then
            -- If mats were collected, finalize the record
            if #iNIF.pendingDisenchant.mats > 0 then
                iNIF.RecordDisenchant(iNIF.pendingDisenchant.mats)
            end
            iNIF.pendingDisenchant = nil
        end
    end)
end

-- Called when "You receive loot:" matches within DE window
function iNIF.OnDisenchantResult(matLink, count)
    if not iNIF.pendingDisenchant then return end
    iNIF:DebugMsg("DE result: " .. count .. "x " .. (matLink or "?"), 3)
    table.insert(iNIF.pendingDisenchant.mats, { matLink = matLink, count = count })
end

-- Record a completed disenchant to history and totals
function iNIF.RecordDisenchant(mats)
    if not mats or #mats == 0 then return end

    -- Add to session history
    table.insert(iNIF.enchanterHistory, {
        itemLink = nil, -- We don't easily know which item was DEd from the event alone
        mats = mats,
        timestamp = GetTime(),
    })

    -- Update running totals
    for _, mat in ipairs(mats) do
        local matName = mat.matLink or "Unknown"
        -- Strip color codes to get clean name for totals key
        local cleanName = matName:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|H.-|h", ""):gsub("|h", "")
        if not iNIF.enchanterMatTotals[cleanName] then
            iNIF.enchanterMatTotals[cleanName] = { link = mat.matLink, count = 0 }
        end
        iNIF.enchanterMatTotals[cleanName].count = iNIF.enchanterMatTotals[cleanName].count + mat.count
    end

    -- Announce to party/raid if enabled
    if iNIFDB.enchanterAnnounceResults and (IsInGroup() or IsInRaid()) then
        local channel = IsInRaid() and "RAID" or "PARTY"
        local matStr = ""
        for _, mat in ipairs(mats) do
            if matStr ~= "" then matStr = matStr .. ", " end
            matStr = matStr .. mat.count .. "x " .. (mat.matLink or "?")
        end
        local msg = string.format(L["EnchanterResultPartyMsg"] or "[iNIF]: Disenchanted -> %s", matStr)
        C_Timer.After(0.5, function()
            SendChatMessage(msg, channel)
        end)
    end

    -- Chat notification
    local matStr = ""
    for _, mat in ipairs(mats) do
        if matStr ~= "" then matStr = matStr .. ", " end
        matStr = matStr .. mat.count .. "x " .. (mat.matLink or "?")
    end
    Print((L["EnchanterHistoryItemDE"] or "Disenchanted into: ") .. matStr)

    -- Refresh history display if open
    if iNIF.RefreshEnchanterHistory then iNIF.RefreshEnchanterHistory() end

    iNIF:DebugMsg("Recorded disenchant: " .. #mats .. " material types", 3)
end

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                         Split Calculator Window                               │
-- ╰────────────────────────────────────────────────────────────────────────────────╯

function iNIF.CreateSplitWindow()
    local frame = CreateFrame("Frame", "iNIFSplitWindow", UIParent, "BackdropTemplate")
    frame:SetSize(320, 250)
    frame:SetPoint("CENTER", UIParent, "CENTER", 200, 0)
    iNIF.SettingsStyle.Surface(frame)
    frame:SetFrameStrata("HIGH")
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:SetClampedToScreen(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", function(self) self:StartMoving() end)
    frame:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
    frame:Hide()

    -- Title
    local header = iNIF.SettingsStyle.Header(frame, 34)
    local title = header:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
    title:SetPoint("LEFT", 14, 0)
    title:SetText(Colors.iNIF .. (L["EnchanterSplitTitle"] or "Material Split"))

    -- Content area
    local content = CreateFrame("Frame", nil, frame)
    content:SetPoint("TOPLEFT", frame, "TOPLEFT", 15, -40)
    content:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -15, 15)

    frame.contentTexts = {}

    frame.Refresh = function()
        -- Clear old texts
        for _, text in pairs(frame.contentTexts) do
            text:Hide()
        end

        local yOfs = 0
        local count = 0

        if not iNIF.enchanterMatTotals or not next(iNIF.enchanterMatTotals) then
            count = count + 1
            if not frame.contentTexts[count] then
                frame.contentTexts[count] = content:CreateFontString(nil, "OVERLAY", "GameFontDisable")
                frame.contentTexts[count]:SetWidth(280)
                frame.contentTexts[count]:SetJustifyH("LEFT")
            end
            frame.contentTexts[count]:SetPoint("TOPLEFT", content, "TOPLEFT", 0, yOfs)
            frame.contentTexts[count]:SetText(L["EnchanterSplitNoMats"] or "No materials recorded this session.")
            frame.contentTexts[count]:Show()
            return
        end

        -- Total header
        count = count + 1
        if not frame.contentTexts[count] then
            frame.contentTexts[count] = content:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            frame.contentTexts[count]:SetWidth(280)
            frame.contentTexts[count]:SetJustifyH("LEFT")
        end
        frame.contentTexts[count]:SetPoint("TOPLEFT", content, "TOPLEFT", 0, yOfs)
        frame.contentTexts[count]:SetText(Colors.iNIF .. (L["EnchanterSplitTotal"] or "Total Materials:"))
        frame.contentTexts[count]:Show()
        yOfs = yOfs - 18

        -- List totals
        for matName, data in pairs(iNIF.enchanterMatTotals) do
            count = count + 1
            if not frame.contentTexts[count] then
                frame.contentTexts[count] = content:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                frame.contentTexts[count]:SetWidth(280)
                frame.contentTexts[count]:SetJustifyH("LEFT")
            end
            frame.contentTexts[count]:SetPoint("TOPLEFT", content, "TOPLEFT", 10, yOfs)
            frame.contentTexts[count]:SetText(data.count .. "x " .. (data.link or matName))
            frame.contentTexts[count]:Show()
            yOfs = yOfs - 16
        end

        -- Per player split
        local groupSize = GetNumGroupMembers and GetNumGroupMembers() or 1
        if groupSize > 1 then
            yOfs = yOfs - 8
            count = count + 1
            if not frame.contentTexts[count] then
                frame.contentTexts[count] = content:CreateFontString(nil, "OVERLAY", "GameFontNormal")
                frame.contentTexts[count]:SetWidth(280)
                frame.contentTexts[count]:SetJustifyH("LEFT")
            end
            frame.contentTexts[count]:SetPoint("TOPLEFT", content, "TOPLEFT", 0, yOfs)
            frame.contentTexts[count]:SetText(Colors.iNIF .. string.format(L["EnchanterSplitPerPlayer"] or "Per Player (%d members):", groupSize))
            frame.contentTexts[count]:Show()
            yOfs = yOfs - 18

            for matName, data in pairs(iNIF.enchanterMatTotals) do
                local perPlayer = math.floor(data.count / groupSize)
                local remainder = data.count % groupSize
                count = count + 1
                if not frame.contentTexts[count] then
                    frame.contentTexts[count] = content:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                    frame.contentTexts[count]:SetWidth(280)
                    frame.contentTexts[count]:SetJustifyH("LEFT")
                end
                frame.contentTexts[count]:SetPoint("TOPLEFT", content, "TOPLEFT", 10, yOfs)
                local splitText = perPlayer .. "x " .. (data.link or matName)
                if remainder > 0 then
                    splitText = splitText .. " (+" .. remainder .. " remainder)"
                end
                frame.contentTexts[count]:SetText(splitText)
                frame.contentTexts[count]:Show()
                yOfs = yOfs - 16
            end
        end

        -- Adjust height
        local newHeight = 55 + math.abs(yOfs)
        if newHeight < 100 then newHeight = 100 end
        if newHeight > 400 then newHeight = 400 end
        frame:SetHeight(newHeight)
    end

    return frame
end

-- Split window toggle
function iNIF.ToggleSplitWindow()
    if not iNIF.splitWindow then
        iNIF.splitWindow = iNIF.CreateSplitWindow()
    end
    if iNIF.splitWindow:IsShown() then
        iNIF.splitWindow:Hide()
    else
        iNIF.splitWindow:Refresh()
        iNIF.splitWindow:Show()
    end
end

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                              Minimap Icon                                      │
-- ╰────────────────────────────────────────────────────────────────────────────────╯

-- Create the launcher now, then register it after saved minimap settings load.
if LDBroker and LDBIcon then
    iNIF.MinimapDataObject = LDBroker:NewDataObject("iNeedIfYouNeed", {
        type = "data source",
        text = "iNIF",
        icon = "Interface\\AddOns\\iNeedIfYouNeed\\Images\\Logo_iNIF",
        iconCoords = { 0.14, 0.86, 0.10, 0.82 },
        OnClick = function(_, button)
            if button == "LeftButton" then
                if IsShiftKeyDown() then
                    iNIFDB.enabled = not iNIFDB.enabled
                    if iNIFDB.enabled and iNIFDB.enchanterMode then
                        Print(L["StatusEnchanterMode"])
                    else
                        Print(iNIFDB.enabled and L["StatusEnabled"] or L["StatusDisabled"])
                    end
                    UpdateAllCheckboxes("enabled", iNIFDB.enabled)
                else
                    iNIF.ToggleRollTracker()
                end
            elseif button == "RightButton" then
                local settings = iNIF.SettingsFrame
                if settings and settings:IsShown() then
                    settings:Hide()
                elseif iNIF.InCombat then
                    print(L["InCombat"])
                elseif settings then
                    settings:Show()
                end
            end
        end,
        OnTooltipShow = function(tooltip)
            if not tooltip then return end
            tooltip:SetText(Colors.iNIF .. Title .. Colors.Green .. " v" .. Version, 1, 1, 1)
            tooltip:AddLine(" ", 1, 1, 1)
            tooltip:AddLine(L["TooltipLeftClick"] .. L["RollTrackerShowButton"], 1, 1, 1)
            tooltip:AddLine(L["TooltipRightClick"] .. L["TooltipToggleSettings"], 1, 1, 1)
            tooltip:AddLine(L["TooltipShiftLeftClick"] .. L["TooltipToggleAddon"], 1, 1, 1)
            tooltip:AddLine(" ", 1, 1, 1)
            if iNIFDB.enchanterMode and iNIFDB.enabled then
                tooltip:AddLine(L["TooltipStatus"] .. L["StatusEnchanterMode"], 1, 1, 1)
            else
                tooltip:AddLine(L["TooltipStatus"] .. (iNIFDB.enabled and L["StatusEnabled"] or L["StatusDisabled"]), 1, 1, 1)
            end
            tooltip:Show()
        end,
    })

    -- Registration deferred to ADDON_LOADED (see OnEvent handler)
end
