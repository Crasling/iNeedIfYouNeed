local _, iNIF = ...
local L = iNIF.L
local style = iNIF.SettingsStyle

local function CreateLabel(parent, font, width, alignment)
    local label = parent:CreateFontString(nil, "OVERLAY", font)
    if width then label:SetWidth(width) end
    label:SetJustifyH(alignment or "LEFT")
    label:SetWordWrap(false)
    return label
end

local function CreateWinnerLinkButton(parent)
    local button = CreateFrame("Button", nil, parent, "BackdropTemplate")
    button:SetSize(49, 18)
    style.Button(button)
    button:SetText(L["RollShareButton"])
    button:HookScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(L["RollShareHint"], 1, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    local function HideTooltip(self)
        if GameTooltip and GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end
    button:HookScript("OnLeave", HideTooltip)
    button:SetScript("OnHide", HideTooltip)
    return button
end

local contentWidth = 532
local playerColumns = {
    { x = 0, width = 161 },
    { x = 161, width = 49, align = "CENTER" },
    { x = 210, width = 75, align = "CENTER" },
    { x = 285, width = 42, align = "CENTER" },
    { x = 327, width = 55, align = "CENTER" },
    { x = 382, width = 45, align = "CENTER" },
    { x = 427, width = 59, align = "CENTER" },
    { x = 486, width = 46, align = "CENTER" },
}
local lootColumns = { { x = 0, width = 310 }, { x = 318, width = 156 } }
local fullRow = { { x = 0, width = contentWidth } }
local sortKeys = { "name", "needs", "greeds", "passes", "choices", "diceCount", "average", "wins" }
local views = {
    { id = "players", label = "RollTrackerPlayers" },
    { id = "highlights", label = "RollTrackerHighlights" },
    { id = "loot", label = "RollTrackerLootWon" },
}
local countFields = { "needs", "greeds", "passes", "wins", "diceCount", "diceTotal" }

local function AddCounts(totals, player)
    for _, field in ipairs(countFields) do
        totals[field] = (totals[field] or 0) + (player[field] or 0)
    end
end

local function MergeDiceStats(totals, stats)
    totals.high = math.max(totals.high or stats.high, stats.high)
    totals.low = math.min(totals.low or stats.low, stats.low)
    totals.ones = (totals.ones or 0) + stats.ones
    totals.hundreds = (totals.hundreds or 0) + stats.hundreds
    totals.buckets = totals.buckets or { 0, 0, 0, 0, 0 }
    for index, count in ipairs(stats.buckets) do totals.buckets[index] = totals.buckets[index] + count end
end

local function CombinePlayers(runs)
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
            AddCounts(combined, player)
            if player.diceStats then
                combined.diceStats = combined.diceStats or {}
                MergeDiceStats(combined.diceStats, player.diceStats)
            end
        end
    end
    return players
end

local function StatValue(player, key)
    if key == "choices" then return player.needs + player.greeds + player.passes end
    if key == "average" then
        local count = player.diceCount or 0
        if count > 0 then return player.diceTotal / count end
        return nil
    end
    return player[key] or 0
end

local function SortedPlayers(byName, sortKey, reverseSort)
    local players = {}
    for _, player in pairs(byName) do players[#players + 1] = player end
    table.sort(players, function(a, b)
        local left, right = StatValue(a, sortKey), StatValue(b, sortKey)
        if left == right then return a.name < b.name end
        if left == nil then return false end
        if right == nil then return true end
        if reverseSort then return left > right end
        return left < right
    end)
    return players
end

local function BuildRollReport(players, scope, label, showHighlights)
    local header = "[iNIF] " .. scope .. " · " .. label
    local lines = { #header <= 255 and header or "[iNIF] " .. label }
    for _, player in ipairs(players) do
        local stats = player.diceStats
        local detail
        if showHighlights then
            if stats then
                detail = string.format(L["RollReportHighlightLine"], stats.high, stats.low, stats.hundreds, stats.ones)
            end
        else
            local votes = string.format(L["RollShareCounts"], player.needs, player.greeds, player.passes)
            local average = StatValue(player, "average")
            detail = string.format(L["RollReportPlayerLine"],
                player.diceCount or 0, average and string.format("%.1f", average) or "—", player.wins) .. " · " .. votes
        end
        if detail then
            lines[#lines + 1] = "• " .. player.name .. " — " .. detail
        end
    end
    return #lines > 1 and lines or {}
end

local function GetReportDestinations()
    local destinations = {}
    local function Add(chatType, label)
        destinations[#destinations + 1] = { label = label, chatType = chatType }
    end

    if LE_PARTY_CATEGORY_INSTANCE and IsInGroup(LE_PARTY_CATEGORY_INSTANCE) then
        Add("INSTANCE_CHAT", CHAT_MSG_INSTANCE_CHAT or L["RollReportInstance"])
    end
    if IsInRaid(LE_PARTY_CATEGORY_HOME) then
        Add("RAID", CHAT_MSG_RAID or "Raid")
    elseif IsInGroup(LE_PARTY_CATEGORY_HOME) then
        Add("PARTY", CHAT_MSG_PARTY or "Party")
    end
    if IsInGuild() then
        Add("GUILD", CHAT_MSG_GUILD or "Guild")
        Add("OFFICER", CHAT_MSG_OFFICER or "Officer")
    end
    Add("WHISPER", L["RollReportWhisper"])
    Add("SAY", CHAT_MSG_SAY or L["RollReportSay"])

    return destinations
end

-- Leave room for chat throttling by sending at most four report whispers in ten seconds.
local WHISPER_REPORT_INTERVAL = 2.6
local WHISPER_REPORT_TIMEOUT = 15

local function PlainReportText(text)
    return text:gsub("|H[^|]+|h(.-)|h", "%1")
        :gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|cn[%w_]+:", ""):gsub("|r", "")
end

local function SendReportLine(line, chatType, target)
    local sendChat = C_ChatInfo and C_ChatInfo.SendChatMessage or SendChatMessage
    local ok, result = pcall(sendChat, line, chatType, nil, target)
    return ok and iNIF.IsSafeValue(result) and result ~= false
end

local function ReportRecipientMatches(target, name)
    if iNIF.PlayerNamesMatch(target, name) then return true end
    -- Forever can append an internal realm to the recipient in the outgoing echo.
    local clean = iNIF.CleanPlayerName(name)
    local unqualified = clean and clean:match("^(.+)%-%S+$")
    return unqualified ~= nil and iNIF.PlayerNamesMatch(target, unqualified)
end

local function CreateRollReportWindow(parent)
    local frame = CreateFrame("Frame", "iNIFRollReportFrame", parent, "BackdropTemplate")
    frame:SetSize(576, 360)
    frame:SetPoint("CENTER", parent, "CENTER")
    frame:SetFrameStrata("FULLSCREEN_DIALOG")
    frame:SetClampedToScreen(true)
    frame:EnableMouse(true)
    frame:Hide()
    style.Surface(frame)
    table.insert(UISpecialFrames, frame:GetName())
    parent:HookScript("OnHide", function() frame:Hide() end)

    local function Button(label, width, point, x, y, owner)
        local button = CreateFrame("Button", nil, owner or frame, "BackdropTemplate")
        button:SetSize(width, 28)
        button:SetPoint(point, x, y)
        style.Button(button)
        button:SetText(label)
        return button
    end

    local header = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    header:SetPoint("TOPLEFT", 1, -1)
    header:SetPoint("TOPRIGHT", -1, -1)
    header:SetHeight(60)
    style.Surface(header, true)
    local title = CreateLabel(header, "GameFontNormalLarge", 480)
    title:SetPoint("TOPLEFT", 17, -11)
    title:SetText(L["RollReportLink"])
    local context = CreateLabel(header, "GameFontHighlightSmall", 488)
    context:SetPoint("TOPLEFT", 17, -36)
    context:SetTextColor(0.78, 0.72, 0.61)
    local close = Button("×", 28, "TOPRIGHT", -12, -12, header)
    close:SetScript("OnClick", function() frame:Hide() end)

    local destinationLabel = CreateLabel(frame, "GameFontHighlightSmall")
    destinationLabel:SetPoint("TOPLEFT", 18, -75)
    destinationLabel:SetText(L["RollReportDestination"])
    destinationLabel:SetTextColor(0.83, 0.75, 0.60)
    local channel = Button(L["RollReportDestination"], 248, "TOPLEFT", 18, -92)
    local channelText = channel:GetFontString()
    channelText:ClearAllPoints()
    channelText:SetPoint("LEFT", 10, 0)
    channelText:SetWidth(214)
    channelText:SetJustifyH("LEFT")
    channelText:SetWordWrap(false)
    local arrow = CreateLabel(channel, "GameFontNormalSmall")
    arrow:SetPoint("RIGHT", -10, 0)
    arrow:SetText("v")

    local recipient = CreateFrame("EditBox", nil, frame, "BackdropTemplate")
    recipient:SetPoint("LEFT", channel, "RIGHT", 8, 0)
    recipient:SetSize(284, 28)
    style.Surface(recipient)
    recipient:SetAutoFocus(false)
    recipient:SetFontObject(ChatFontNormal)
    recipient:SetTextInsets(8, 8, 0, 0)
    recipient:SetMaxLetters(80)
    local recipientHint = CreateLabel(recipient, "GameFontDisableSmall")
    recipientHint:SetPoint("LEFT", 8, 0)
    recipientHint:SetText(L["RollReportRecipient"])
    recipient:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    recipient:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

    local previewCard = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    previewCard:SetPoint("TOPLEFT", 18, -130)
    previewCard:SetPoint("TOPRIGHT", -18, -130)
    style.Surface(previewCard)
    local previewHeader = CreateLabel(previewCard, "GameFontNormal")
    previewHeader:SetPoint("TOPLEFT", 12, -11)
    previewHeader:SetText(L["RollReportPreview"])
    local divider = previewCard:CreateTexture(nil, "ARTWORK")
    divider:SetPoint("TOPLEFT", 1, -34)
    divider:SetPoint("TOPRIGHT", -1, -34)
    divider:SetHeight(1)
    divider:SetColorTexture(0.32, 0.25, 0.14, 0.8)
    local scroll = CreateFrame("ScrollFrame", nil, previewCard, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 12, -45)
    scroll:SetPoint("BOTTOMRIGHT", -24, 10)
    style.Scroll(scroll)
    local preview = CreateFrame("EditBox", nil, scroll)
    preview:SetSize(504, 1)
    preview:SetMultiLine(true)
    preview:SetMaxLetters(0)
    preview:SetAutoFocus(false)
    preview:SetFontObject(ChatFontNormal)
    preview:SetScript("OnTextChanged", function(self)
        if self:GetText() ~= frame.reportText then self:SetText(frame.reportText) end
    end)
    preview:SetScript("OnEscapePressed", function() frame:Hide() end)
    scroll:SetScrollChild(preview)

    local status = CreateLabel(frame, "GameFontHighlightSmall", 540)
    status:SetPoint("BOTTOMLEFT", 18, 56)
    status:SetWordWrap(true)
    local send = Button(L["RollReportSend"], 156, "BOTTOMRIGHT", -18, 14)
    local copy = Button(L["RollReportCopy"], 138, "BOTTOMLEFT", 18, 14)
    local sendAccent = send:CreateTexture(nil, "OVERLAY")
    sendAccent:SetPoint("BOTTOMLEFT", 1, 1)
    sendAccent:SetPoint("BOTTOMRIGHT", -1, 1)
    sendAccent:SetHeight(2)
    sendAccent:SetColorTexture(1, 0.65, 0.15, 0.9)

    local selected, partial
    local whisperReport, reopenFailedReport
    local nextWhisperAt = 0
    local function Layout()
        local baseHeight = #frame.lines > 1 and 360 or 288
        local extra = status:IsShown() and math.max(26, status:GetStringHeight() + 8) or 0
        frame:SetHeight(baseHeight + extra)
        previewCard:SetPoint("BOTTOMLEFT", 18, 58 + extra)
    end

    local function SetStatus(text, isError)
        status:SetText(text)
        status:SetTextColor(isError and 1 or 0.79, isError and 0.62 or 0.74, isError and 0.38 or 0.63)
        status:SetShown(text ~= "")
        Layout()
    end

    local function RefreshSend()
        local hasRecipient = strtrim(recipient:GetText() or "") ~= ""
        send:SetEnabled(selected ~= nil and not partial and not whisperReport
            and (selected.chatType ~= "WHISPER" or hasRecipient))
    end

    local function SelectDestination(destination, focusRecipient)
        selected = destination
        local isWhisper = destination.chatType == "WHISPER"
        channel:SetText(destination.label)
        recipient:SetShown(isWhisper)
        if isWhisper and focusRecipient then recipient:SetFocus()
        elseif not isWhisper then recipient:ClearFocus() end
        SetStatus("")
        RefreshSend()
    end
    channel:SetScript("OnClick", function(self)
        MenuUtil.CreateContextMenu(self, function(_, root)
            root:CreateTitle(L["RollReportDestination"])
            for _, destination in ipairs(GetReportDestinations()) do
                root:CreateRadio(destination.label,
                    function() return selected and selected.chatType == destination.chatType end,
                    function() SelectDestination(destination, true) end)
            end
        end)
    end)
    recipient:SetScript("OnTextChanged", function(self)
        recipientHint:SetShown(self:GetText() == "")
        RefreshSend()
    end)

    local function RefreshPreview(first)
        local text = table.concat(frame.lines, "\n", first or 1)
        frame.reportText = PlainReportText(text)
        preview:SetText(frame.reportText)
        preview:SetCursorPosition(0)
        scroll:SetVerticalScroll(0)
    end

    copy:SetScript("OnClick", function()
        preview:SetFocus()
        preview:HighlightText()
        SetStatus(L["RollReportCopyHint"])
    end)

    local function ReportSendFailed(index, unconfirmed)
        if index > 1 or unconfirmed then
            partial = true
            channel:Disable()
            RefreshPreview(index)
        else
            channel:Enable()
        end
        local label = unconfirmed and "RollReportWhisperUnconfirmed" or "RollReportSendFailed"
        SetStatus(string.format(L[label], index - 1), true)
        RefreshSend()
    end

    local function StopWhisperReport()
        whisperReport = nil
        frame:UnregisterEvent("CHAT_MSG_WHISPER_INFORM")
        recipient:EnableMouse(true)
    end

    local function SendNextWhisper(report)
        if whisperReport ~= report then return end
        local now = GetTime()
        if now < nextWhisperAt then
            C_Timer.After(nextWhisperAt - now, function() SendNextWhisper(report) end)
            return
        end
        local index = report.sent + 1
        nextWhisperAt = now + WHISPER_REPORT_INTERVAL
        report.waitingFor = index
        local accepted = SendReportLine(report.lines[index], "WHISPER", report.target)
        if whisperReport ~= report or report.waitingFor ~= index then return end
        if not accepted then
            StopWhisperReport()
            reopenFailedReport = not frame:IsShown()
            ReportSendFailed(index, false)
            return
        end
        C_Timer.After(WHISPER_REPORT_TIMEOUT, function()
            if whisperReport ~= report or report.waitingFor ~= index then return end
            StopWhisperReport()
            reopenFailedReport = not frame:IsShown()
            ReportSendFailed(index, true)
        end)
    end

    frame:SetScript("OnEvent", function(_, _, text, name)
        local report = whisperReport
        local index = report and report.waitingFor
        if not index or not iNIF.IsSafeValue(text) or type(text) ~= "string"
            or not ReportRecipientMatches(report.target, name)
            or strtrim(PlainReportText(text)) ~= strtrim(PlainReportText(report.lines[index])) then return end
        report.waitingFor = nil
        report.sent = index
        nextWhisperAt = GetTime() + WHISPER_REPORT_INTERVAL
        if index == #report.lines then
            StopWhisperReport()
            frame:Hide()
            return
        end
        SetStatus(string.format(L["RollReportWhisperProgress"], index, #report.lines))
        C_Timer.After(WHISPER_REPORT_INTERVAL, function() SendNextWhisper(report) end)
    end)

    send:SetScript("OnClick", function()
        if not selected or partial or whisperReport then return end
        local destination
        for _, option in ipairs(GetReportDestinations()) do
            if option.chatType == selected.chatType then
                destination = option
                break
            end
        end
        if not destination then
            SetStatus(L["RollReportDestinationGone"], true)
            return
        end
        local target
        if destination.chatType == "WHISPER" then
            target = strtrim(recipient:GetText() or "")
            if target == "" then return end
        end
        if target then
            whisperReport = { target = target, lines = frame.lines, sent = 0 }
            frame:RegisterEvent("CHAT_MSG_WHISPER_INFORM")
            channel:Disable()
            recipient:ClearFocus()
            recipient:EnableMouse(false)
            RefreshSend()
            SetStatus(string.format(L["RollReportWhisperProgress"], 0, #frame.lines))
            SendNextWhisper(whisperReport)
            return
        end
        for index, line in ipairs(frame.lines) do
            if not SendReportLine(line, destination.chatType, target) then
                ReportSendFailed(index, false)
                return
            end
        end
        frame:Hide()
    end)
    frame:SetScript("OnHide", function()
        recipient:ClearFocus()
        preview:ClearFocus()
    end)

    function frame:Open(lines, label, scope)
        if whisperReport or reopenFailedReport then
            reopenFailedReport = nil
            self:Show()
            return
        end
        self.lines = lines
        partial = false
        context:SetText(scope and label .. "  ·  " .. scope or label)
        channel:Enable()
        recipient:SetText("")
        RefreshPreview()
        SelectDestination(GetReportDestinations()[1])
        self:Show()
    end
    return frame
end

local function CreateHighlightsPanel(parent)
    local panel = CreateFrame("Frame", nil, parent)
    panel:SetPoint("TOPLEFT", 12, -98)
    panel:SetSize(contentWidth, 280)
    panel:Hide()

    local empty = CreateLabel(panel, "GameFontDisable", contentWidth)
    empty:SetPoint("TOPLEFT")
    empty:SetWordWrap(true)
    empty:SetText(L["RollTrackerNoHighlights"])

    local data = CreateFrame("Frame", nil, panel)
    data:SetAllPoints()
    local cards = {}
    for index, key in ipairs({ "RollTrackerHighest", "RollTrackerLowest", "RollTrackerHundreds", "RollTrackerOnes" }) do
        local card = CreateFrame("Frame", nil, data, "BackdropTemplate")
        card:SetPoint("TOPLEFT", (index - 1) * 134, 0)
        card:SetSize(130, 68)
        style.Surface(card, true)
        local label = CreateLabel(card, "GameFontNormalSmall", 114)
        label:SetPoint("TOPLEFT", 8, -8)
        label:SetText(L[key])
        card.value = CreateLabel(card, "GameFontHighlightLarge", 114)
        card.value:SetPoint("TOPLEFT", 8, -25)
        card.owner = CreateLabel(card, "GameFontDisableSmall", 114)
        card.owner:SetPoint("BOTTOMLEFT", 8, 7)
        cards[index] = card
    end

    local chartTitle = CreateLabel(data, "GameFontNormal")
    chartTitle:SetPoint("TOPLEFT", 0, -88)
    chartTitle:SetText(L["RollTrackerDistribution"])
    local bins = {}
    for index = 1, 5 do
        local y = -117 - (index - 1) * 25
        local range = CreateLabel(data, "GameFontHighlightSmall", 58)
        range:SetPoint("TOPLEFT", 0, y)
        range:SetText(string.format("%d–%d", (index - 1) * 20 + 1, index * 20))
        local bar = CreateFrame("StatusBar", nil, data)
        bar:SetPoint("TOPLEFT", 64, y)
        bar:SetSize(contentWidth - 112, 12)
        bar:SetStatusBarTexture("Interface\\BUTTONS\\WHITE8X8")
        bar:SetStatusBarColor(0.85, 0.53, 0.14, 1)
        local track = bar:CreateTexture(nil, "BACKGROUND")
        track:SetAllPoints()
        track:SetColorTexture(0.15, 0.12, 0.08, 1)
        bar.count = CreateLabel(data, "GameFontHighlightSmall", 40, "RIGHT")
        bar.count:SetPoint("TOPRIGHT", 0, y)
        bins[index] = bar
    end
    local coverage = CreateLabel(data, "GameFontDisableSmall", contentWidth)
    coverage:SetPoint("TOPLEFT", 0, -245)

    local function Owners(players, field, value)
        local first, tied = nil, 0
        for _, player in pairs(players) do
            if player.diceStats and player.diceStats[field] == value then
                if not first or player.name < first.name then first = player end
                tied = tied + 1
            end
        end
        if not first then return end
        local name = iNIF.FormatRollPlayerName(first.name, first)
        if tied > 1 then return string.format(L["RollTrackerTied"], name, tied - 1) end
        return name
    end

    function panel:Refresh(players)
        local stats, diceCount = {}, 0
        for _, player in pairs(players) do
            diceCount = diceCount + (player.diceCount or 0)
            if player.diceStats then MergeDiceStats(stats, player.diceStats) end
        end
        data:SetShown(stats.high ~= nil)
        empty:SetShown(stats.high == nil)
        if not stats.high then return end

        cards[1].value:SetText(tostring(stats.high))
        cards[1].owner:SetText(Owners(players, "high", stats.high))
        cards[2].value:SetText(tostring(stats.low))
        cards[2].owner:SetText(Owners(players, "low", stats.low))
        cards[3].value:SetText(tostring(stats.hundreds))
        cards[4].value:SetText(tostring(stats.ones))

        local peak, observed = 0, 0
        for _, count in ipairs(stats.buckets) do
            peak = math.max(peak, count)
            observed = observed + count
        end
        for index, bar in ipairs(bins) do
            bar:SetMinMaxValues(0, math.max(1, peak))
            bar:SetValue(stats.buckets[index])
            bar.count:SetText(tostring(stats.buckets[index]))
        end
        coverage:SetShown(observed < diceCount)
        coverage:SetText(string.format(L["RollTrackerHighlightCoverage"], observed, diceCount))
    end

    return panel
end

local function CreateRollTrackerWindow()
    local frame = CreateFrame("Frame", "iNIFRollTracker", UIParent, "BackdropTemplate")
    frame:SetSize(820, 520)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("DIALOG")
    frame:SetMovable(true)
    frame:SetClampedToScreen(true)
    frame:EnableMouse(true)
    frame:Hide()
    frame:HookScript("OnShow", iNIF.CloseOtherAddonMenus)
    style.Surface(frame)
    table.insert(UISpecialFrames, frame:GetName())

    local header = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    header:SetPoint("TOPLEFT", 1, -1)
    header:SetPoint("TOPRIGHT", -1, -1)
    header:SetHeight(40)
    header:EnableMouse(true)
    header:RegisterForDrag("LeftButton")
    header:SetScript("OnDragStart", function() frame:StartMoving() end)
    header:SetScript("OnDragStop", function() frame:StopMovingOrSizing() end)
    style.Surface(header, true)

    local title = CreateLabel(header, "GameFontNormalLarge")
    title:SetPoint("LEFT", 14, 0)
    title:SetText(L["RollTrackerTitle"])

    local close = CreateFrame("Button", nil, header, "BackdropTemplate")
    close:SetSize(26, 26)
    close:SetPoint("RIGHT", -7, 0)
    style.Button(close)
    close:SetText("X")
    close:SetScript("OnClick", function() frame:Hide() end)

    local sidebar = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    sidebar:SetPoint("TOPLEFT", 10, -50)
    sidebar:SetPoint("BOTTOMLEFT", 10, 10)
    sidebar:SetWidth(224)
    style.Surface(sidebar)

    local listTitle = CreateLabel(sidebar, "GameFontNormal")
    listTitle:SetPoint("TOPLEFT", 10, -10)
    listTitle:SetText(L["RollTrackerDungeons"])
    local noRuns = CreateLabel(sidebar, "GameFontDisableSmall", 204)
    noRuns:SetPoint("TOPLEFT", 10, -33)
    noRuns:SetWordWrap(true)
    noRuns:SetText(L["RollTrackerNoDungeons"])

    local details = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    details:SetPoint("TOPLEFT", sidebar, "TOPRIGHT", 10, 0)
    details:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -10, 10)
    style.Surface(details)

    local runTitle = CreateLabel(details, "GameFontNormalLarge", contentWidth)
    runTitle:SetPoint("TOPLEFT", 12, -11)
    local summary = CreateLabel(details, "GameFontDisableSmall", contentWidth)
    summary:SetPoint("TOPLEFT", 12, -35)

    local scroll = CreateFrame("ScrollFrame", nil, details, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 12, -92)
    scroll:SetPoint("BOTTOMRIGHT", -22, 12)
    style.Scroll(scroll)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(contentWidth, 1)
    scroll:SetScrollChild(content)

    local highlights = CreateHighlightsPanel(details)
    local viewButtons = {}
    frame.view = "players"
    for index, view in ipairs(views) do
        local button = CreateFrame("Button", nil, details, "BackdropTemplate")
        button:SetSize(132, 25)
        button:SetPoint("TOPLEFT", 12 + (index - 1) * 138, -57)
        style.Button(button)
        button:SetText(L[view.label])
        button.accent = button:CreateTexture(nil, "ARTWORK")
        button.accent:SetPoint("BOTTOMLEFT", 1, 1)
        button.accent:SetPoint("BOTTOMRIGHT", -1, 1)
        button.accent:SetHeight(2)
        button.accent:SetColorTexture(1, 0.59, 0.09, 1)
        local id = view.id
        button:SetScript("OnClick", function()
            frame.view = id
            frame:Refresh(true)
        end)
        viewButtons[id] = button
    end

    local allDungeons = {}
    local runButtons, rows = {}, {}
    local sortButtons = {}
    local sortKey, reverseSort = "name", false
    local rowIndex, height = 0, 0
    local sharePlayers, shareScope
    local function OpenReport(lines, label, scope)
        if frame.selected == allDungeons or #lines == 0 then return end
        if not frame.shareWindow then frame.shareWindow = CreateRollReportWindow(frame) end
        frame.shareWindow:Open(lines, label, scope)
    end
    local share = CreateFrame("Button", nil, details, "BackdropTemplate")
    share:SetSize(121, 25)
    share:SetPoint("TOPRIGHT", details, "TOPRIGHT", -12, -57)
    style.Button(share)
    share:SetText(L["RollReportLink"])
    frame.shareButton = share
    share:SetScript("OnClick", function()
        if not sharePlayers then return end
        local showHighlights = frame.view == "highlights"
        local label = L[showHighlights and "RollTrackerHighlights" or "RollTrackerPlayers"]
        local lines = BuildRollReport(SortedPlayers(sharePlayers, sortKey, reverseSort), shareScope, label, showHighlights)
        OpenReport(lines, label, shareScope)
    end)

    local function SetRunLabel(index, run, name, subtitle)
        local button = runButtons[index]
        if not button then
            button = CreateFrame("Button", nil, sidebar, "BackdropTemplate")
            button:SetSize(208, 32)
            style.Button(button)
            button:SetPoint("TOPLEFT", 8, -29 - (index - 1) * 35)
            button.title = button:GetFontString()
            button.title:ClearAllPoints()
            button.title:SetPoint("TOPLEFT", 9, -5)
            button.title:SetWidth(190)
            button.title:SetWordWrap(false)
            button.title:SetJustifyH("LEFT")
            button.subtitle = CreateLabel(button, "GameFontDisableSmall", 190)
            button.subtitle:SetPoint("BOTTOMLEFT", 9, 4)
            button.accent = button:CreateTexture(nil, "ARTWORK")
            button.accent:SetPoint("TOPLEFT", 1, -1)
            button.accent:SetPoint("BOTTOMLEFT", 1, 1)
            button.accent:SetWidth(2)
            button.accent:SetColorTexture(1, 0.59, 0.09, 1)
            button:SetScript("OnClick", function(self)
                frame.selected = self.run
                frame:Refresh(true)
            end)
            runButtons[index] = button
        end
        button.run = run
        button:SetText(name)
        button.subtitle:SetText(subtitle)
        button.accent:SetShown(run == frame.selected)
        button:Show()
    end

    local function AddRow(columns, values, isHeader, lootResult, dungeon)
        local itemLink = lootResult and lootResult.itemLink
        rowIndex = rowIndex + 1
        local row = rows[rowIndex]
        if not row then
            row = CreateFrame("Frame", nil, content)
            row.labels = {}
            row.rule = row:CreateTexture(nil, "BACKGROUND")
            row.rule:SetPoint("BOTTOMLEFT")
            row.rule:SetPoint("BOTTOMRIGHT")
            row.rule:SetHeight(1)
            row.rule:SetColorTexture(0.32, 0.25, 0.14, 0.55)
            row:SetScript("OnEnter", function(self)
                local hyperlink = self.itemLink and self.itemLink:match("|H(item:[^|]+)|h")
                if not hyperlink then return end
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetHyperlink(hyperlink)
                GameTooltip:Show()
            end)
            row:SetScript("OnLeave", function(self)
                if self.itemLink and GameTooltip:IsOwned(self) then GameTooltip:Hide() end
            end)
            row:SetScript("OnHide", row:GetScript("OnLeave"))
            rows[rowIndex] = row
        end
        local rowHeight = isHeader and 26 or 22
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", 0, -height)
        row:SetSize(contentWidth, rowHeight)
        if row.itemLink and row.itemLink ~= itemLink and GameTooltip:IsOwned(row) then GameTooltip:Hide() end
        row.itemLink = itemLink
        row:EnableMouse(itemLink ~= nil)
        local canLink = lootResult ~= nil and frame.selected ~= allDungeons
        row.lootResult, row.lootDungeon = canLink and lootResult or nil, dungeon
        if canLink and not row.linkButton then
            row.linkButton = CreateWinnerLinkButton(row)
            row.linkButton:SetPoint("RIGHT", -3, 0)
            row.linkButton:SetScript("OnClick", function()
                if not row.lootResult then return end
                local line = iNIF.BuildLootRollReportLine(row.lootResult, row.lootDungeon)
                if line then OpenReport({ line }, L["RollTrackerLootWon"], row.lootDungeon) end
            end)
        end
        if row.linkButton then row.linkButton:SetShown(canLink) end
        for index, column in ipairs(columns) do
            local label = row.labels[index]
            if not label then
                label = CreateLabel(row)
                row.labels[index] = label
            end
            label:ClearAllPoints()
            label:SetPoint("LEFT", column.x, 0)
            label:SetWidth(column.width)
            label:SetJustifyH(column.align or "LEFT")
            label:SetFontObject(isHeader and GameFontNormalSmall or GameFontHighlightSmall)
            label:SetText(tostring(values[index]))
            label:Show()
        end
        for index = #columns + 1, #row.labels do row.labels[index]:Hide() end
        row:Show()
        height = height + rowHeight
        return row
    end

    local function AddStatsRow(name, player, isTotal)
        local average = StatValue(player, "average")
        AddRow(playerColumns, { name, player.needs, player.greeds, player.passes,
            StatValue(player, "choices"), player.diceCount or 0,
            average and string.format("%.1f", average) or "—", player.wins }, isTotal)
    end

    local function ShowPlayerStats(players)
        if #players == 0 then
            AddRow(fullRow, { L["RollTrackerEmpty"] })
            return
        end
        local row = AddRow(playerColumns, {
            L["RollTrackerPlayer"], L["RollTrackerNeed"], L["RollTrackerGreed"],
            L["RollTrackerPass"], L["RollTrackerChoices"], L["RollTrackerDice"],
            L["RollTrackerAverage"], L["RollTrackerWins"],
        }, true)
        for index, column in ipairs(playerColumns) do
            local button = sortButtons[index]
            local key = sortKeys[index]
            if not button then
                button = CreateFrame("Button", nil, row)
                button:SetPoint("TOPLEFT", column.x, 0)
                button:SetSize(column.width, 26)
                button:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
                button.arrow = CreateLabel(button, "GameFontNormalSmall")
                button.arrow:SetPoint("RIGHT", -3, 0)
                button:SetScript("OnClick", function()
                    if sortKey == key then
                        reverseSort = not reverseSort
                    else
                        sortKey = key
                        reverseSort = key ~= "name"
                    end
                    frame:Refresh()
                end)
                sortButtons[index] = button
            end
            button.arrow:SetText(reverseSort and "v" or "^")
            button.arrow:SetShown(key == sortKey)
            button:Show()
        end

        local totals = {}
        for _, player in ipairs(players) do
            AddStatsRow(iNIF.FormatRollPlayerName(player.name, player), player)
            AddCounts(totals, player)
        end
        AddStatsRow(L["RollTrackerGroupTotal"], totals, true)
    end

    local function ShowLoot(runs, combined)
        local hasWinners = false
        for _, run in ipairs(runs) do
            if #run.history > 0 then
                if combined then
                    if hasWinners then height = height + 10 end
                    local titleText = run.dungeon .. "  ·  " .. date("%Y-%m-%d %H:%M", run.startedAt)
                    AddRow(fullRow, { titleText }, true)
                end
                hasWinners = true
                AddRow(lootColumns, { L["RollTrackerLootWon"], L["RollTrackerWinner"] }, true)
                for index = #run.history, 1, -1 do
                    local win = run.history[index]
                    local player = run.players[iNIF.GetPlayerKey(win.winner)]
                    local winner = iNIF.FormatRollPlayerName(win.winner, player)
                    AddRow(lootColumns, { win.itemLink, winner }, false, win, run.dungeon)
                end
            end
        end
        if not hasWinners then AddRow(fullRow, { L["RollTrackerNoWinners"] }) end
    end

    function frame:Refresh(resetScroll)
        local runs, outside = iNIFCharDB.dungeonRolls, iNIF.rollTracker
        local hasOutside = next(outside.players) ~= nil
        local selected = self.selected
        local hasSelection = (hasOutside and selected == outside) or (#runs > 0 and selected == allDungeons)
        for _, run in ipairs(runs) do
            if selected == run then hasSelection = true; break end
        end
        if not hasSelection then
            selected = runs[1] or (hasOutside and outside) or nil
            self.selected = selected
            resetScroll = true
        end

        local buttonCount = 0
        if #runs > 0 then
            buttonCount = 1
            SetRunLabel(buttonCount, allDungeons, L["RollTrackerAllDungeons"], string.format(L["RollTrackerSavedRuns"], #runs))
        end
        for _, run in ipairs(runs) do
            buttonCount = buttonCount + 1
            SetRunLabel(buttonCount, run, run.dungeon, date("%Y-%m-%d %H:%M", run.startedAt))
        end
        if hasOutside then
            buttonCount = buttonCount + 1
            SetRunLabel(buttonCount, outside, L["RollTrackerOtherLoot"], L["RollTrackerThisSession"])
        end
        for index = buttonCount + 1, #runButtons do
            runButtons[index].run = nil
            runButtons[index]:Hide()
        end
        noRuns:SetShown(buttonCount == 0)

        rowIndex, height = 0, 0
        local combined = selected == allDungeons
        local showHighlights = selected ~= nil and self.view == "highlights"
        local showShare = selected ~= nil and not combined and self.view ~= "loot"
        for id, button in pairs(viewButtons) do
            button:SetShown(selected ~= nil)
            button.accent:SetShown(id == self.view)
        end
        for _, button in ipairs(sortButtons) do button:Hide() end
        scroll:SetShown(not showHighlights)
        highlights:SetShown(showHighlights)
        sharePlayers, shareScope = nil, nil
        share:SetShown(showShare)
        if combined and self.shareWindow then self.shareWindow:Hide() end
        local canShare = false
        if selected then
            if combined then
                runTitle:SetText(L["RollTrackerAllDungeons"])
                summary:SetText(string.format(L["RollTrackerSavedRuns"], #runs))
            elseif selected.dungeon then
                runTitle:SetText(selected.dungeon)
                local started = date("%Y-%m-%d %H:%M", selected.startedAt)
                local status = selected.endedAt and "" or "  ·  " .. L["RollTrackerInProgress"]
                summary:SetText(started .. status)
            else
                runTitle:SetText(L["RollTrackerOtherLoot"])
                summary:SetText(L["RollTrackerThisSession"])
            end

            if self.view == "loot" then
                ShowLoot(combined and runs or { selected }, combined)
            else
                local players = combined and CombinePlayers(runs) or selected.players
                if showHighlights then
                    highlights:Refresh(players)
                else
                    ShowPlayerStats(SortedPlayers(players, sortKey, reverseSort))
                end
                if showShare then
                    sharePlayers, shareScope = players, runTitle:GetText()
                    if showHighlights then
                        for _, player in pairs(players) do
                            if player.diceStats then canShare = true; break end
                        end
                    else
                        canShare = next(players) ~= nil
                    end
                end
            end
        else
            runTitle:SetText(L["RollTrackerDungeons"])
            summary:SetText("")
            AddRow(fullRow, { L["RollTrackerEmpty"] })
        end
        share:SetEnabled(canShare)
        for index = rowIndex + 1, #rows do rows[index]:Hide() end
        content:SetHeight(math.max(1, height))
        if resetScroll then scroll:SetVerticalScroll(0) end
    end

    return frame
end

function iNIF.ToggleRollTracker()
    local frame = iNIF.rollTrackerWindow
    if not frame then
        frame = CreateRollTrackerWindow()
        iNIF.rollTrackerWindow = frame
    end
    if frame:IsShown() then
        frame:Hide()
    else
        frame.selected = nil
        frame:Refresh(true)
        frame:Show()
    end
end

function iNIF.UpdateRollTracker()
    local frame = iNIF.rollTrackerWindow
    if not frame or not frame:IsShown() or frame.refreshPending then return end
    frame.refreshPending = true
    C_Timer.After(0, function()
        frame.refreshPending = nil
        if frame:IsShown() then frame:Refresh() end
    end)
end
