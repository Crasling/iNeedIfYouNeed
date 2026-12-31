local _, iNIF = ...

local function ItemPayload(link)
    if not iNIF.IsSafeValue(link) or type(link) ~= "string" then return nil end
    return link:match("|H(item:[^|]+)|h")
end

-- Keep different random properties separate, even when the item IDs match.
function iNIF.LootRollItemsMatch(first, second)
    if not iNIF.IsSafeValue(first) or not iNIF.IsSafeValue(second) then return false end
    local firstPayload, secondPayload = ItemPayload(first), ItemPayload(second)
    if firstPayload and secondPayload then return firstPayload == secondPayload end
    return iNIF.LootItemsMatch(first, second)
end

function iNIF.IsVisibleLootChoice(roll, player)
    return not roll.ambiguousItem or player.identified
end

function iNIF.GetLootChoiceCounts(roll)
    local counts = { need = 0, greed = 0, pass = 0 }
    local hasChoices = not roll.ambiguousItem
    for _, player in pairs(roll.choicePlayers or {}) do
        if iNIF.IsVisibleLootChoice(roll, player) then
            hasChoices = true
            counts[player.choice] = counts[player.choice] + 1
        end
    end
    return hasChoices and counts or nil
end

local function RefreshLootResult(roll)
    local result = roll.lootResult
    if not result then return end
    local counts = iNIF.GetLootChoiceCounts(roll)
    result.counts = counts and (counts.need + counts.greed + counts.pass > 0) and counts or nil
    local winner = roll.choicePlayers and roll.choicePlayers[roll.winnerKey]
    local previousChoice = result.winnerChoice
    if winner and iNIF.IsVisibleLootChoice(roll, winner) then
        result.winnerChoice, result.winnerScore = winner.choice, winner.score
    else
        result.winnerChoice, result.winnerScore = nil, nil
    end
    if result.winnerChoice ~= previousChoice then iNIF.UpdateRollTracker() end
end

function iNIF.WarnAmbiguousLootRoll()
    iNIF.Print(iNIF.L.DuplicateRollManual)
end

function iNIF.PruneCompletedLootRolls()
    local completed = iNIF.recentlyCompletedRolls
    local cutoff = GetTime() - 15
    for index = #completed, 1, -1 do
        local entry = completed[index]
        local roll = entry.roll
        local lastExpectedResult = entry.endTime
        if roll.tracker and roll.lootHandle then
            -- Score updates can follow the winner after the local popup closes.
            local resultTime = roll.trackerWinnerAt or roll.startTime + roll.initialDuration
            lastExpectedResult = math.max(lastExpectedResult, resultTime)
        end
        if lastExpectedResult < cutoff then
            table.remove(completed, index)
        end
    end
end

function iNIF.CompleteLootRoll(rollID)
    local roll = iNIF.activeRolls[rollID]
    if not roll then return end
    iNIF.PruneCompletedLootRolls()
    table.insert(iNIF.recentlyCompletedRolls, { roll = roll, endTime = GetTime() })
    iNIF.activeRolls[rollID] = nil
    iNIF.RefreshLootChoiceTooltip(roll)
end

local function MarkAmbiguous(rollID, roll)
    roll.ambiguousItem = true
    RefreshLootResult(roll)
    local wasMonitoring = roll.checkboxEnabled and roll.greedClicked
    roll.checkboxEnabled, roll.greedClicked = false, false
    local frame = roll.frame
    if not frame or frame.rollID ~= rollID then
        for _, candidate in ipairs(iNIF.GetLootRollFrames()) do
            if candidate.rollID == rollID then frame = candidate; break end
        end
    end
    if frame and frame.rollID == rollID then
        if frame.iNIF_Checkbox then frame.iNIF_Checkbox:SetChecked(false) end
        if wasMonitoring then iNIF.RestoreLootRollFrame(frame, rollID) end
    end
    iNIF.UpdateRollCounters(rollID)
end

local function CaptureParticipants(roll)
    local roster = iNIF.RefreshGroupRoster()
    local playerKey = iNIF.GetPlayerKey(iNIF.GetUnitPlayerName("player"))
    local count = math.max(0, GetNumGroupMembers() - 1)
    local participants = {}
    -- Visibility only tells us whether a unit is loaded locally. A connected
    -- party member can roll from outside that range. Unreadable roster slots
    -- still keep the roll waiting until the timer fallback.
    for key, member in pairs(roster) do
        if member.unit ~= "player" and key ~= playerKey then
            local connected = UnitIsConnected(member.unit)
            if iNIF.IsSafeValue(connected) and connected == false then
                count = count - 1
            else
                participants[key] = true
            end
        end
    end
    roll.playerKey, roll.eligiblePlayers = playerKey, participants
    roll.roster = roster
    roll.eligibleCount = math.max(count, iNIF.CountTable(participants))
    iNIF:DebugMsg("Waiting for " .. roll.eligibleCount .. " other loot decisions.", 3)
end

local DUNGEON_HISTORY_LIMIT = 10
local CORPSE_RETURN_SECONDS = 30 * 60
local currentDungeonRun

local function DungeonMatches(run, dungeon, mapID, difficulty)
    local sameMap = dungeon and run.dungeon == dungeon
    if run.mapID and mapID then sameMap = run.mapID == mapID end
    return sameMap and (not run.difficulty or not difficulty or run.difficulty == difficulty)
end

local function DungeonRosterSignature(roster)
    if not IsInGroup() then return end
    local count = GetNumGroupMembers()
    if not iNIF.IsSafeValue(count) or type(count) ~= "number" or count < 2 then return end
    local names = {}
    for key in pairs(roster or iNIF.RefreshGroupRoster()) do names[#names + 1] = key end
    if #names ~= count then return end
    table.sort(names)
    return table.concat(names, "\n")
end

local function PlayerIsDead()
    if not UnitIsDeadOrGhost then return end
    local ok, dead = pcall(UnitIsDeadOrGhost, "player")
    if ok and iNIF.IsSafeValue(dead) and type(dead) == "boolean" then return dead end
end

function iNIF.NoteDungeonDeath()
    if currentDungeonRun then
        currentDungeonRun.deathRoster = DungeonRosterSignature() or currentDungeonRun.groupRoster
    end
end

function iNIF.NoteDungeonResurrection()
    if currentDungeonRun and PlayerIsDead() == false then currentDungeonRun.deathRoster = nil end
end

function iNIF.ClearDungeonCorpseReturn()
    local runs = iNIFCharDB and iNIFCharDB.dungeonRolls
    local latest = runs and runs[1]
    if latest then latest.corpseReturn, latest.deathRoster = nil, nil end
end

function iNIF.RefreshDungeonRoster(roster)
    local signature = DungeonRosterSignature(roster)
    if currentDungeonRun then
        if signature then
            currentDungeonRun.groupRoster = signature
            if currentDungeonRun.deathRoster ~= signature then currentDungeonRun.deathRoster = nil end
        end
    else
        local runs = iNIFCharDB and iNIFCharDB.dungeonRolls
        local latest = runs and runs[1]
        if latest and latest.corpseReturn and signature then
            if signature ~= latest.corpseReturn then latest.corpseReturn = nil end
            local inInstance, kind = IsInInstance()
            if iNIF.IsSafeValue(inInstance) and iNIF.IsSafeValue(kind) and inInstance and kind == "party" then
                iNIF.UpdateDungeonRollRun()
            end
        end
    end
end

function iNIF.UpdateDungeonRollRun()
    local inInstance, instanceType = IsInInstance()
    if not iNIF.IsSafeValue(inInstance) or not iNIF.IsSafeValue(instanceType)
        or type(inInstance) ~= "boolean" or (inInstance and type(instanceType) ~= "string") then return end

    local dungeon, difficulty, mapID
    if inInstance and instanceType == "party" then
        local name, kind, difficultyID, _, _, _, _, instanceMapID = GetInstanceInfo()
        if not iNIF.IsSafeValue(kind) or kind ~= "party" then return end
        dungeon, difficulty, mapID = name, difficultyID, instanceMapID
        if not iNIF.IsSafeValue(dungeon) or type(dungeon) ~= "string" or dungeon == "" then return end
        if not iNIF.IsSafeValue(mapID) or type(mapID) ~= "number" or mapID <= 0 then mapID = nil end
        if not iNIF.IsSafeValue(difficulty) or type(difficulty) ~= "number" or difficulty <= 0 then difficulty = nil end
    end

    local runs = iNIFCharDB.dungeonRolls
    local latest = runs[1]
    local signature = DungeonRosterSignature()
    local now = time()
    currentDungeonRun = nil
    local closed
    if latest and not latest.endedAt then
        if DungeonMatches(latest, dungeon, mapID, difficulty) then
            latest.mapID = mapID or latest.mapID
            latest.difficulty = difficulty or latest.difficulty
            latest.groupRoster = signature or latest.groupRoster
            if PlayerIsDead() == false then latest.deathRoster = nil end
            currentDungeonRun = latest
            return latest
        end
        -- Releasing spirit can load the outdoor world before bringing the same
        -- party back into its dungeon. Remember that specific departure.
        local deathRoster = latest.deathRoster or (PlayerIsDead() == true and latest.groupRoster)
        latest.corpseReturn = not inInstance and deathRoster and (not signature or signature == deathRoster) and deathRoster or nil
        latest.deathRoster = nil
        latest.endedAt = now
        closed = true
    end

    local run
    if dungeon and iNIFDB.enabled and iNIFCharDB.rollTracker then
        if latest and latest.endedAt and latest.corpseReturn and DungeonMatches(latest, dungeon, mapID, difficulty)
            and now >= latest.endedAt and now - latest.endedAt <= CORPSE_RETURN_SECONDS then
            if signature == latest.corpseReturn then
                latest.endedAt, latest.corpseReturn, latest.deathRoster = nil, nil, nil
                latest.groupRoster = signature
                currentDungeonRun = latest
                iNIF.UpdateRollTracker()
                return latest
            end
            -- The roster can arrive a little after the loading screen.
            if not signature and IsInGroup() then return end
        end
        if latest then latest.corpseReturn = nil end
        run = {
            dungeon = dungeon,
            mapID = mapID,
            difficulty = difficulty,
            startedAt = now,
            groupRoster = signature,
            players = {},
            totalRolls = 0,
            history = {},
        }
        table.insert(runs, 1, run)
        if #runs > DUNGEON_HISTORY_LIMIT then table.remove(runs) end
    elseif inInstance and latest then
        latest.corpseReturn = nil
    end
    currentDungeonRun = run
    if run or closed then iNIF.UpdateRollTracker() end
    return run
end

local countFields = { "needs", "greeds", "passes", "wins", "diceCount", "diceTotal" }

function iNIF.AddRollPlayerCounts(totals, player)
    for _, field in ipairs(countFields) do
        totals[field] = (totals[field] or 0) + (player[field] or 0)
    end
end

function iNIF.MergeRollDiceStats(totals, stats)
    totals.high = math.max(totals.high or stats.high, stats.high)
    totals.low = math.min(totals.low or stats.low, stats.low)
    totals.ones = (totals.ones or 0) + stats.ones
    totals.hundreds = (totals.hundreds or 0) + stats.hundreds
    totals.buckets = totals.buckets or { 0, 0, 0, 0, 0 }
    for index, count in ipairs(stats.buckets) do totals.buckets[index] = totals.buckets[index] + count end
end

function iNIF.CombineRollPlayers(runs)
    local players = {}
    for _, run in ipairs(runs) do
        for key, player in pairs(run.players) do
            local combined = players[key]
            if not combined then
                combined = { name = player.name }
                players[key] = combined
            end
            combined.class = combined.class or player.class
            combined.role = combined.role or player.role
            iNIF.AddRollPlayerCounts(combined, player)
            if player.diceStats then
                combined.diceStats = combined.diceStats or {}
                iNIF.MergeRollDiceStats(combined.diceStats, player.diceStats)
            end
        end
    end
    return players
end

function iNIF.GetPreviousDungeonRun(newer)
    local runs = iNIFCharDB and iNIFCharDB.dungeonRolls
    for index, run in ipairs(runs or {}) do
        if run == newer then
            local older = runs[index + 1]
            if older and DungeonMatches(older, newer.dungeon, newer.mapID, newer.difficulty) then return older, index + 1 end
            return
        end
    end
end

local function DungeonRunPartyNames(run)
    local names = {}
    local roster = run.groupRoster
    if type(roster) == "string" then
        for name in roster:gmatch("[^\n]+") do
            names[name] = true
        end
    end
    -- Older saved runs may have only the names recorded in roll statistics.
    for key in pairs(run.players or {}) do names[key] = true end
    return names, type(roster) == "string" and roster ~= ""
end

function iNIF.GetDungeonRunPartyMatch(newer, older)
    local newerNames, newerComplete = DungeonRunPartyNames(newer)
    local olderNames, olderComplete = DungeonRunPartyNames(older)
    for name in pairs(newerNames) do
        if not olderNames[name] then return false end
    end
    for name in pairs(olderNames) do
        if not newerNames[name] then return false end
    end
    if newerComplete and olderComplete then return true end
end

function iNIF.MergeDungeonRuns(newer, older)
    local previous, index = iNIF.GetPreviousDungeonRun(newer)
    if not previous or previous ~= older then return false end
    local history = {}
    for _, result in ipairs(older.history) do history[#history + 1] = result end
    for _, result in ipairs(newer.history) do history[#history + 1] = result end
    newer.players = iNIF.CombineRollPlayers({ newer, older })
    newer.totalRolls = (newer.totalRolls or 0) + (older.totalRolls or 0)
    newer.history = history
    newer.startedAt = older.startedAt
    newer.groupRoster = newer.groupRoster or older.groupRoster
    -- Rolls that finish late must keep contributing to the combined record.
    for _, roll in pairs(iNIF.activeRolls) do
        if roll.tracker == older then roll.tracker = newer end
    end
    for _, entry in ipairs(iNIF.recentlyCompletedRolls) do
        if entry.roll.tracker == older then entry.roll.tracker = newer end
    end
    if currentDungeonRun == older then currentDungeonRun = newer end
    table.remove(iNIFCharDB.dungeonRolls, index)
    iNIF.UpdateRollTracker()
    return true
end

local choiceFields = { need = "needs", greed = "greeds", pass = "passes" }

local function ReadDiceScore(choice, score)
    if choice ~= "pass" and iNIF.IsSafeValue(score) and type(score) == "number"
        and score >= 1 and score <= 100 and score % 1 == 0 then
        return score
    end
end

local function FindRosterMember(roster, key, guid)
    if not roster then return end
    local member = roster[key]
    if member or not guid then return member end
    for _, candidate in pairs(roster) do
        if candidate.guid == guid then return candidate end
    end
end

local function GetRollPlayerDetails(roll, key, historyClass)
    local guid = roll.lootPlayerGUIDs and roll.lootPlayerGUIDs[key]
    local member = FindRosterMember(roll.roster, key, guid)
    local current = FindRosterMember(iNIF.groupRoster, key, guid)
    local recorded = roll.choicePlayers and roll.choicePlayers[key]
    local class = (member and member.class) or (current and current.class)
    if iNIF.IsSafeValue(historyClass) and type(historyClass) == "string" and historyClass ~= "" then
        class = historyClass
    end
    return class, (current and current.role) or (recorded and recorded.role) or (member and member.role)
end

function iNIF.RefreshTrackedRollRoles(roster)
    if not iNIFDB.enabled then return end
    if iNIFCharDB.rollTracker then
        local tracker = currentDungeonRun or iNIF.rollTracker
        local trackerChanged
        for key, player in pairs(tracker.players) do
            local member = roster[key]
            if member and member.role and member.role ~= player.role then
                player.role = member.role
                trackerChanged = true
            end
        end
        if trackerChanged then iNIF.UpdateRollTracker() end
    end

    for _, roll in pairs(iNIF.activeRolls) do
        local changed
        for key, player in pairs(roll.choicePlayers or {}) do
            local guid = roll.lootPlayerGUIDs and roll.lootPlayerGUIDs[key]
            local member = FindRosterMember(roster, key, guid)
            if member and member.role and member.role ~= player.role then
                player.role = member.role
                changed = true
            end
        end
        if changed then iNIF.RefreshLootChoiceTooltip(roll) end
    end
end

-- Keep display choices separate from the chat decisions used by auto-roll.
local function RecordRollChoice(roll, key, name, choice, identified, historyClass, score)
    if not choiceFields[choice] then return end
    roll.choicePlayers = roll.choicePlayers or {}
    local previous = roll.choicePlayers[key]
    score = ReadDiceScore(choice, score)
    if previous and previous.identified and not identified then
        if previous.choice == choice and score and not previous.score then
            previous.score = score
            RefreshLootResult(roll)
        end
        return
    end
    if not score and previous and previous.choice == choice then score = previous.score end
    local class, role = GetRollPlayerDetails(roll, key, historyClass)
    class = class or (previous and previous.class)
    role = role or (previous and previous.role)
    if previous and previous.name == name and previous.choice == choice and previous.identified == identified
        and previous.class == class and previous.role == role and previous.score == score then return end
    roll.choicePlayers[key] = { name = name, choice = choice, identified = identified, class = class, role = role, score = score }
    RefreshLootResult(roll)
    return true
end

local function GetTrackedPlayer(roll, key, name, historyClass)
    local tracker = roll.tracker
    local player = tracker.players[key]
    if not player then
        player = { needs = 0, greeds = 0, passes = 0, wins = 0 }
        tracker.players[key] = player
    end
    local class, role = GetRollPlayerDetails(roll, key, historyClass)
    class, role = class or player.class, role or player.role
    local changed = player.name ~= name or player.class ~= class or player.role ~= role
    player.name = name
    player.class, player.role = class, role
    return player, changed
end

local function TrackRollParticipation(roll, key, playerName, choice, score, historyClass)
    local tracker = roll.tracker
    if not iNIFCharDB.rollTracker or not tracker then return end
    local field = choiceFields[choice]
    if not field then return end

    roll.trackedChoices = roll.trackedChoices or {}
    local previous = roll.trackedChoices[key]
    if previous and previous ~= choice then return end
    score = ReadDiceScore(choice, score)
    local newScore = score and not (roll.trackedScores and roll.trackedScores[key])
    local player, detailsChanged = GetTrackedPlayer(roll, key, playerName, historyClass)
    if previous and not newScore then
        if detailsChanged then iNIF.UpdateRollTracker() end
        return
    end
    if not previous then
        roll.trackedChoices[key] = choice
        player[field] = player[field] + 1
        tracker.totalRolls = tracker.totalRolls + 1
    end
    if newScore then
        roll.trackedScores = roll.trackedScores or {}
        roll.trackedScores[key] = score
        player.diceCount = (player.diceCount or 0) + 1
        player.diceTotal = (player.diceTotal or 0) + score
        local stats = player.diceStats
        if not stats then
            stats = { high = score, low = score, ones = 0, hundreds = 0, buckets = { 0, 0, 0, 0, 0 } }
            player.diceStats = stats
        end
        stats.high = math.max(stats.high, score)
        stats.low = math.min(stats.low, score)
        if score == 1 then stats.ones = stats.ones + 1 end
        if score == 100 then stats.hundreds = stats.hundreds + 1 end
        local bucket = math.ceil(score / 20)
        stats.buckets[bucket] = stats.buckets[bucket] + 1
    end
    iNIF.UpdateRollTracker()
end

function iNIF.TrackRollWin(roll, playerName, itemLink, historyClass)
    local tracker = roll.tracker
    if not iNIFCharDB.rollTracker or not tracker or roll.lootResult then return false end
    playerName = iNIF.CleanPlayerName(playerName)
    local key = iNIF.GetPlayerKey(playerName)
    if not key then return false end

    roll.winnerKey = key
    roll.lootResult = {
        itemLink = ItemPayload(roll.itemLink) and roll.itemLink or itemLink,
        itemCount = roll.itemCount,
        winner = playerName,
    }
    RefreshLootResult(roll)
    local player = GetTrackedPlayer(roll, key, playerName, historyClass)
    player.wins = player.wins + 1
    table.insert(tracker.history, roll.lootResult)
    roll.trackerWinnerAt = GetTime()
    iNIF.UpdateRollTracker()
    return true
end

-- The loot handle from START_LOOT_ROLL identifies the history entry for this
-- specific copy, even when another roll has the same item link.
local function FindHistoryRoll(lootHandle)
    for rollID, roll in pairs(iNIF.activeRolls) do
        if roll.lootHandle == lootHandle then return roll, rollID end
    end
    if not iNIFCharDB.rollTracker then return end
    iNIF.PruneCompletedLootRolls()
    for _, entry in ipairs(iNIF.recentlyCompletedRolls) do
        if entry.roll.lootHandle == lootHandle then return entry.roll end
    end
end

local function HistoryChoice(state)
    local states = Enum and Enum.EncounterLootDropRollState
    if not states or not iNIF.IsSafeValue(state) or type(state) ~= "number" then return end
    if state == states.NeedMainSpec or state == states.NeedOffSpec then return "need" end
    if state == states.Greed then return "greed" end
    if state == states.Pass then return "pass" end
end

function iNIF.TrackLootHistoryDrop(encounterID, lootHandle)
    if not iNIFDB.enabled then return end
    if not iNIF.IsSafeValue(encounterID) or type(encounterID) ~= "number"
        or not iNIF.IsSafeValue(lootHandle) or type(lootHandle) ~= "number" then return end
    local getDrop = C_LootHistory and C_LootHistory.GetSortedInfoForDrop
    if not getDrop then return end
    local roll, rollID = FindHistoryRoll(lootHandle)
    if not roll then return end
    local ok, drop = pcall(getDrop, encounterID, lootHandle)
    if not ok or not iNIF.IsSafeValue(drop) or type(drop) ~= "table" then return end

    local choicesChanged
    local function TrackEntry(info, winner)
        if not iNIF.IsSafeValue(info) or type(info) ~= "table" then return end
        local playerName = iNIF.IsSafeValue(info.isSelf) and info.isSelf == true and iNIF.GetUnitPlayerName("player")
            or iNIF.CleanPlayerName(info.playerName)
        local key = iNIF.GetPlayerKey(playerName)
        if not key then return end
        local guid = info.playerGUID
        if iNIF.IsSafeValue(guid) and type(guid) == "string" and guid ~= "" then
            roll.lootPlayerGUIDs = roll.lootPlayerGUIDs or {}
            roll.lootPlayerGUIDs[key] = guid
        end
        local choice = HistoryChoice(info.state)
        choicesChanged = RecordRollChoice(roll, key, playerName, choice, true, info.playerClass, info.roll) or choicesChanged
        TrackRollParticipation(roll, key, playerName, choice, info.roll, info.playerClass)
        if winner or (iNIF.IsSafeValue(info.isWinner) and info.isWinner == true) then
            local link = iNIF.IsSafeValue(drop.itemHyperlink) and drop.itemHyperlink or roll.itemLink
            iNIF.TrackRollWin(roll, playerName, link or roll.itemLink, info.playerClass)
        end
    end

    if iNIF.IsSafeValue(drop.rollInfos) and type(drop.rollInfos) == "table" then
        for _, info in ipairs(drop.rollInfos) do TrackEntry(info) end
    end
    TrackEntry(drop.winner, true)
    if choicesChanged and rollID then iNIF.UpdateRollCounters(rollID) end
end

function iNIF.FindTrackedLootRoll(itemLink)
    local selected, selectedID
    for rollID, roll in pairs(iNIF.activeRolls) do
        if iNIF.LootRollItemsMatch(itemLink, roll.itemLink) then
            if selected or roll.ambiguousItem then return end
            selected, selectedID = roll, rollID
        end
    end
    iNIF.PruneCompletedLootRolls()
    for _, entry in ipairs(iNIF.recentlyCompletedRolls) do
        local roll = entry.roll
        if iNIF.LootRollItemsMatch(itemLink, roll.itemLink) then
            if selected or roll.ambiguousItem then return end
            selected = roll
        end
    end
    return selected, selectedID
end

local function IsLootParticipant(roll, key, name)
    return key == roll.playerKey or roll.eligiblePlayers[key] or iNIF.GetGroupMember(name)
end

function iNIF.TrackLootDice(playerName, itemLink, choice, score)
    local key = iNIF.GetPlayerKey(playerName)
    if not key then return end
    local roll, rollID = iNIF.FindTrackedLootRoll(itemLink)
    if not roll or not IsLootParticipant(roll, key, playerName) then return end
    if RecordRollChoice(roll, key, playerName, choice, false, nil, score) and rollID then
        iNIF.UpdateRollCounters(rollID)
    end
    TrackRollParticipation(roll, key, playerName, choice, score)
end

function iNIF.PrepareLootRoll(rollID)
    local roll = iNIF.activeRolls[rollID]
    if not roll then return end
    roll.decisions = roll.decisions or {}
    -- Loot chat can arrive after zoning, so remember where this roll started.
    if not roll.tracker and iNIFCharDB.rollTracker then
        roll.tracker = currentDungeonRun or iNIF.UpdateDungeonRollRun() or iNIF.rollTracker
    end
    CaptureParticipants(roll)
    local announce = false
    for otherID, other in pairs(iNIF.activeRolls) do
        if otherID ~= rollID and iNIF.LootRollItemsMatch(roll.itemLink, other.itemLink) then
            if not other.ambiguousItem then announce = true end
            MarkAmbiguous(otherID, other)
            MarkAmbiguous(rollID, roll)
            iNIF:DebugMsg("Identical item rolls " .. rollID .. " and " .. otherID
                .. ": chat has no copy ID; monitoring paused.", 3)
        end
    end
    -- CANCEL_LOOT_ROLL can follow our own choice while other players' chat is
    -- still arriving. Keep that copy from being mistaken for this new roll.
    iNIF.PruneCompletedLootRolls()
    for _, completed in ipairs(iNIF.recentlyCompletedRolls) do
        local other = completed.roll
        if iNIF.LootRollItemsMatch(roll.itemLink, other.itemLink) then
            if not other.ambiguousItem then announce = true end
            other.ambiguousItem = true
            MarkAmbiguous(rollID, roll)
            iNIF:DebugMsg("Roll " .. rollID .. " matches a recently closed copy; late chat remains ambiguous.", 3)
        end
    end
    if announce then iNIF.WarnAmbiguousLootRoll() end
end

-- A chat choice names an item, not a particular copy. Resolve it only when
-- exactly one roll matches. Explicit IDs may come from a roll-specific source.
function iNIF.ResolveLootDecision(playerName, itemLink, decision, explicitRollID)
    local playerKey = iNIF.GetPlayerKey(playerName)
    if not playerKey then return nil end
    local selectedID, selected
    if explicitRollID ~= nil then
        if not iNIF.IsSafeValue(explicitRollID) or type(explicitRollID) ~= "number" then return nil end
        selectedID, selected = explicitRollID, iNIF.activeRolls[explicitRollID]
        if not selected or not iNIF.LootRollItemsMatch(itemLink, selected.itemLink) then return nil end
    else
        for rollID, roll in pairs(iNIF.activeRolls) do
            if iNIF.LootRollItemsMatch(itemLink, roll.itemLink) then
                if selected or roll.ambiguousItem then
                    iNIF:DebugMsg("Ignored ambiguous " .. decision .. " chat for identical items; player "
                        .. playerName .. "; no roll copy ID.", 3)
                    return nil
                end
                selectedID, selected = rollID, roll
            end
        end
        -- The local popup can close before other players choose. These late
        -- decisions belong in history without resuming roll monitoring.
        if not selected and iNIFCharDB.rollTracker then
            iNIF.PruneCompletedLootRolls()
            for _, completed in ipairs(iNIF.recentlyCompletedRolls) do
                local roll = completed.roll
                if iNIF.LootRollItemsMatch(itemLink, roll.itemLink) then
                    if selected or roll.ambiguousItem then return nil end
                    selected = roll
                end
            end
        end
    end
    if not selected then return nil end
    if not IsLootParticipant(selected, playerKey, playerName) then return nil end
    selected.decisions = selected.decisions or {}
    if selected.decisions[playerKey] then
        iNIF:DebugMsg("Ignored repeated loot choice from " .. playerName .. ".", 3)
        return nil
    end
    selected.decisions[playerKey] = decision
    if RecordRollChoice(selected, playerKey, playerName, decision, explicitRollID ~= nil) and selectedID then
        iNIF.UpdateRollCounters(selectedID)
    end
    TrackRollParticipation(selected, playerKey, playerName, decision)
    if not selected.processed then return selectedID end
end

local winnerChoiceLabels = { need = "RollTrackerNeed", greed = "RollTrackerGreed" }

function iNIF.GetLootWinnerChoiceLabel(choice)
    return iNIF.L[winnerChoiceLabels[choice]]
end

function iNIF.BuildLootRollReportLine(result, dungeon)
    local L = iNIF.L
    local link = result.itemLink
    if not ItemPayload(link) then
        iNIF.Print(L["RollShareNoItem"])
        return
    end

    local limit = 255
    if #link > limit then
        iNIF.Print(L["RollShareNoRoom"])
        return
    end
    local prefix = "[iNIF] "
    local message = link
    local function Append(part)
        if #message + #part <= limit then message = message .. part end
    end
    local hasWinner
    if result.winner then
        local winner = string.format(L["RollShareWinner"], result.winner, link)
        if #winner <= limit then
            message = winner
            hasWinner = true
        end
    end
    if result.itemCount then Append(" ×" .. result.itemCount) end
    if hasWinner then
        local detail = iNIF.GetLootWinnerChoiceLabel(result.winnerChoice)
        if detail and result.winnerScore then detail = detail .. " " .. result.winnerScore end
        if detail then Append(" (" .. detail .. ")") end
    end
    local counts = result.counts
    if counts then
        Append(" · " .. string.format(L["RollShareCounts"], counts.need, counts.greed, counts.pass))
    end
    if dungeon then Append(" · " .. dungeon) end

    return #message + #prefix <= limit and prefix .. message or message
end
