-- ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
-- ██╗ ███╗   ██╗ ███████╗ ███████╗ ██████╗  ██╗ ███████╗ ██╗   ██╗  ██████╗  ██╗   ██╗ ███╗   ██╗ ███████╗ ███████╗ ██████╗
-- ██║ ████╗  ██║ ██╔════╝ ██╔════╝ ██╔══██╗ ██║ ██╔════╝ ╚██╗ ██╔╝ ██╔═══██╗ ██║   ██║ ████╗  ██║ ██╔════╝ ██╔════╝ ██╔══██╗
-- ██║ ██╔██╗ ██║ █████╗   █████╗   ██║  ██║ ██║ █████╗    ╚████╔╝  ██║   ██║ ██║   ██║ ██╔██╗ ██║ █████╗   █████╗   ██║  ██║
-- ██║ ██║╚██╗██║ ██╔══╝   ██╔══╝   ██║  ██║ ██║ ██╔══╝     ╚██╔╝   ██║   ██║ ██║   ██║ ██║╚██╗██║ ██╔══╝   ██╔══╝   ██║  ██║
-- ██║ ██║ ╚████║ ███████╗ ███████╗ ██████╔╝ ██║ ██║         ██║    ╚██████╔╝ ╚██████╔╝ ██║ ╚████║ ███████╗ ███████╗ ██████╔╝
-- ╚═╝ ╚═╝  ╚═══╝ ╚══════╝ ╚══════╝ ╚═════╝  ╚═╝ ╚═╝         ╚═╝     ╚═════╝   ╚═════╝  ╚═╝  ╚═══╝ ╚══════╝ ╚══════╝ ╚═════╝
-- ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════

local addonName, iNIF = ...
local L = iNIF.L or {}  -- Load localization table with fallback

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                                  Libraries                                     │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
iNIF.LDBroker = LibStub("LibDataBroker-1.1", true)
iNIF.LDBIcon = LibStub("LibDBIcon-1.0", true)
iNIF.AceComm = LibStub("AceComm-3.0", true)

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                                  Metadata                                      │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
iNIF.Title = select(2, C_AddOns.GetAddOnInfo(addonName)):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("%s*v?[%d%.]+$", "")
iNIF.Version = C_AddOns.GetAddOnMetadata(addonName, "Version")
iNIF.Author = C_AddOns.GetAddOnMetadata(addonName, "Author")

iNIF.GameVersion, iNIF.GameBuild, iNIF.GameBuildDate, iNIF.GameTocVersion = GetBuildInfo()
iNIF.GameVersionName = "Forever"

function iNIF.IsSafeValue(value)
    return not issecretvalue or not issecretvalue(value)
end

function iNIF.ParseQuickLootItemLink(link)
    if type(link) ~= "string" or not iNIF.IsSafeValue(link) then return end
    local text = link:gsub("^|c%x%x%x%x%x%x%x%x", ""):gsub("^|cn[%w_]+:", ""):gsub("|r$", "")
    return text:match("^|H(item:%d+[:%d%-]*)|h%[([^|%c]+)%]|h$")
end

-- Forever uses "Firstname Lastname" for unit names, while chat and addon
-- messages may serialize the same name as "Firstname-Lastname".
function iNIF.CleanPlayerName(name)
    if type(name) ~= "string" or not iNIF.IsSafeValue(name) then return nil end

    name = name:gsub("^%[.-%]:%s*", "")
        :gsub("|c%x%x%x%x%x%x%x%x", "")
        :gsub("|r", "")
        :gsub("|Hplayer:[^|]+|h%[([^%]]+)%]|h", "%1")
        :gsub("|H.-|h", "")
        :gsub("|h", "")
        :match("^%s*(.-)%s*$") or ""

    name = name:match("^%[(.-)%]$") or name
    name = name:gsub("%s*%(%*%)$", ""):gsub("%-Forever$", "")
    if not name:find(" ", 1, true) then
        local firstName, lastName = name:match("^([^%-]+)%-([^%-]+)$")
        if firstName and lastName then
            name = firstName .. " " .. lastName
        end
    end

    name = name:gsub("%s+", " "):match("^%s*(.-)%s*$") or ""
    return name ~= "" and name or nil
end

function iNIF.GetPlayerKey(name)
    local cleanName = iNIF.CleanPlayerName(name)
    return cleanName and cleanName:lower() or nil
end

function iNIF.PlayerNamesMatch(firstName, secondName)
    local first = iNIF.GetPlayerKey(firstName)
    return first ~= nil and first == iNIF.GetPlayerKey(secondName)
end

function iNIF.GetUnitPlayerName(unit)
    local first, second = UnitName(unit)
    local name = iNIF.CleanPlayerName(first)
    if not name or name:find(" ", 1, true) then return name end

    local surname = iNIF.CleanPlayerName(second)
    if surname and surname ~= "Forever" then return name .. " " .. surname end
    if type(GetUnitName) == "function" then
        local ok, value = pcall(GetUnitName, unit, true)
        local fullName = ok and iNIF.CleanPlayerName(value)
        local fullFirst = fullName and fullName:match("^(%S+) %S")
        if fullFirst and fullFirst:lower() == name:lower() then return fullName end
    end
    return name
end

local roleAtlases = {
    TANK = "groupfinder-icon-role-micro-tank",
    HEALER = "groupfinder-icon-role-micro-heal",
    DAMAGER = "groupfinder-icon-role-micro-dps",
}

local function ReadGroupRole(role)
    if iNIF.IsSafeValue(role) and type(role) == "string" and (role == "NONE" or roleAtlases[role]) then
        return role
    end
end

function iNIF.RefreshGroupRoster(changedName, changedRole)
    local previous = iNIF.groupRoster or {}
    local changedKey = iNIF.GetPlayerKey(changedName)
    local eventRole = ReadGroupRole(changedRole)
    local roster = {}
    local function AddUnit(unit)
        if not UnitExists(unit) then return end
        local name = iNIF.GetUnitPlayerName(unit)
        local key = iNIF.GetPlayerKey(name)
        if not key then return end
        local _, class = UnitClass(unit)
        local role = key == changedKey and eventRole
        if not role and UnitGroupRolesAssigned then role = ReadGroupRole(UnitGroupRolesAssigned(unit)) end
        local guid = UnitGUID(unit)
        if not iNIF.IsSafeValue(class) then class = nil end
        if not iNIF.IsSafeValue(guid) then guid = nil end
        local prior = previous[key]
        if not role and prior and (not guid or not prior.guid or guid == prior.guid) then
            role = prior.role
        end
        roster[key] = {
            name = name,
            guid = guid,
            class = class,
            role = role,
            unit = unit,
        }
    end

    AddUnit("player")
    if IsInRaid() then
        for index = 1, GetNumGroupMembers() do AddUnit("raid" .. index) end
    else
        for index = 1, math.max(0, GetNumGroupMembers() - 1) do AddUnit("party" .. index) end
    end
    iNIF.groupRoster = roster
    return roster
end

function iNIF.GetGroupMember(name)
    local key = iNIF.GetPlayerKey(name)
    if not key then return nil end
    local roster = iNIF.groupRoster or iNIF.RefreshGroupRoster()
    return roster[key]
end

function iNIF.FormatRollPlayerName(name, player)
    if not player then return name end
    local color = RAID_CLASS_COLORS and RAID_CLASS_COLORS[player.class]
    if color then
        if color.WrapTextInColorCode then
            name = color:WrapTextInColorCode(name)
        elseif color.colorStr then
            name = "|c" .. color.colorStr .. name .. "|r"
        end
    end
    local atlas = roleAtlases[player.role]
    if atlas then
        local icon = CreateAtlasMarkup and (not C_Texture or not C_Texture.GetAtlasInfo
            or C_Texture.GetAtlasInfo(atlas)) and CreateAtlasMarkup(atlas, 14, 14)
        name = (icon or _G[player.role] or player.role) .. " " .. name
    end
    return name
end

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                              Saved Variables                                   │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
if not iNIFDB then
    iNIFDB = {
        enabled = true,
        checkboxRememberState = true,
        showNotifications = true,
        checkboxChecked = false,
        partyMessages = true,
        debug = false,
        hideLootFrame = true,  -- Hide Blizzard loot frame (GroupLootFrame) after Greed+Checkbox
        hideMonitorWindow = true, -- Hide monitor window (Active Rolls timer) after Greed+Checkbox
        enchanterMode = false, -- Enchanter Mode: Need items nobody else needs (for disenchant)
        enchanterAnnounceDE = true, -- Announce when enchanter receives item for DE
        enchanterAnnounceResults = true, -- Announce disenchant material results to party
        ninjaDetection = true, -- Enable ninja detection (flag wrong armor type needs)
        ninjaAnnounce = false, -- Announce ninja to party/raid (off by default)
        rollTracker = true, -- Enable roll fairness tracking
        showRollCounts = true, -- Show Need/Greed/Pass counters on the roll frame
        ChatFrames = {}, -- Chat Output Routing
        minimapButton = {
            hide = false,
            minimapPos = -30,
            showInCompartment = true,
        },
        monitorWindow = {
            point = "CENTER",
            relativeTo = "CENTER",
            xOffset = 0,
            yOffset = 200
        },
    }
end

-- Ensure the current Forever databases contain every required table/default.
function iNIF.InitializeDatabases()
    iNIFDB.minimapButton = iNIFDB.minimapButton or { hide = false, minimapPos = -30 }
    iNIFDB.minimapButton.showInCompartment = true
    if iNIFDB.enchanterAnnounceDE == nil then iNIFDB.enchanterAnnounceDE = true end
    if iNIFDB.enchanterAnnounceResults == nil then iNIFDB.enchanterAnnounceResults = true end
    if iNIFDB.ninjaDetection == nil then iNIFDB.ninjaDetection = true end
    if iNIFDB.ninjaAnnounce == nil then iNIFDB.ninjaAnnounce = false end
    if iNIFDB.rollTracker == nil then iNIFDB.rollTracker = true end
    if iNIFDB.showRollCounts == nil then iNIFDB.showRollCounts = true end
    -- Per-character saved variables
    if not iNIFCharDB then iNIFCharDB = {} end
    if not iNIFCharDB.quickLoot then iNIFCharDB.quickLoot = {} end
    if not iNIFCharDB.quickLootLinks then iNIFCharDB.quickLootLinks = {} end
    if not iNIFCharDB.dungeonRolls then iNIFCharDB.dungeonRolls = {} end
end

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                                   Colors                                       │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
iNIF.Colors = {
    iNIF = "|cffff9716",      -- Orange (same as iWR base color)
    White = "|cFFFFFFFF",
    Green = "|cFF00FF00",
    Red = "|cFFFF0000",
    Orange = "|cFFFFA500",
    Yellow = "|cFFFFFF00",
    Teal = "|cFF00FFFF",
    Reset = "|r"
}

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                              Core Variables                                    │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
iNIF.activeRolls = {} -- Track active loot rolls
iNIF.eventFrame = CreateFrame("Frame")
iNIF.timerWindow = nil -- Timer display window
iNIF.InCombat = false -- Combat state flag
iNIF.ElvUILoaded = C_AddOns.IsAddOnLoaded("ElvUI")
iNIF.groupRoster = {}

-- Enchanter DE tracking (session-only)
iNIF.enchanterHistory = {} -- { {itemLink, mats={{matLink,count}}, timestamp}, ... }
iNIF.pendingDisenchant = nil -- {timestamp} when DE cast completes, cleared after 3s
iNIF.enchanterMatTotals = {} -- { ["matName"] = {link=..., count=N}, ... }

-- Ninja detection (session-only)
iNIF.ninjaIncidents = {} -- { ["PlayerName"] = {count=N, incidents={{itemLink,armorType,timestamp},...}} }

-- Rolls outside dungeons are kept for the current session.
iNIF.rollTracker = {
    players = {},
    totalRolls = 0,
    history = {},
}
iNIF.recentlyCompletedRolls = {} -- { {itemLink, participants={}, endTime}, ... }

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                           Combat State Handling                                │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
local combatEventFrame = CreateFrame("Frame")
combatEventFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
combatEventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")

combatEventFrame:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_REGEN_DISABLED" then
        iNIF.InCombat = true

        -- Auto-hide settings frames on combat enter
        if iNIF.SettingsFrame and iNIF.SettingsFrame:IsShown() then
            iNIF.SettingsFrame:Hide()
        end

        local menuPanel = _G["iNIFMenuPanel"]
        if menuPanel and menuPanel:IsShown() then
            menuPanel:Hide()
        end
        if iNIF.WhatsNewFrame and iNIF.WhatsNewFrame:IsShown() then
            iNIF.WhatsNewFrame:Hide()
        end

    elseif event == "PLAYER_REGEN_ENABLED" then
        iNIF.InCombat = false
        if iNIF.MaybeShowWhatsNew then iNIF.MaybeShowWhatsNew() end
    end
end)

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                            Checkbox Registry                                   │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
iNIF.CheckboxRegistry = {
    enabled = {},
    showNotifications = {},
    partyMessages = {},
    hideLootFrame = {},
    hideMonitorWindow = {},
    enchanterMode = {},
    enchanterAnnounceDE = {},
    enchanterAnnounceResults = {},
    ninjaDetection = {},
    ninjaAnnounce = {},
    rollTracker = {},
    showRollCounts = {},
    debug = {}
}

-- Function to update all checkboxes for a setting
function iNIF.UpdateAllCheckboxes(settingKey, value)
    for _, cb in ipairs(iNIF.CheckboxRegistry[settingKey] or {}) do
        if cb and cb:IsShown() then
            cb:SetChecked(value)
        end
    end
end

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                             Style Helper                                       │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
function iNIF.CreateiNIFStyleFrame(parent, width, height, anchor)
    local frame = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    frame:SetSize(width, height)
    frame:SetPoint(unpack(anchor))
    frame:SetBackdrop({
        bgFile = "Interface\\BUTTONS\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true,
        tileSize = 16,
        edgeSize = 16,
        insets = {left = 4, right = 4, top = 4, bottom = 4},
    })
    frame:SetBackdropColor(0.018, 0.016, 0.012, 0.98)
    frame:SetBackdropBorderColor(0.72, 0.44, 0.10, 0.95)
    return frame
end
