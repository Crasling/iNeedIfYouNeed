-- ════════════════════════════════════════════════════════════
-- ██╗███╗   ██╗███████╗███████╗██████╗ ██╗███████╗██╗   ██╗
-- ██║████╗  ██║██╔════╝██╔════╝██╔══██╗██║██╔════╝╚██╗ ██╔╝
-- ██║██╔██╗ ██║█████╗  █████╗  ██║  ██║██║█████╗   ╚████╔╝
-- ██║██║╚██╗██║██╔══╝  ██╔══╝  ██║  ██║██║██╔══╝    ╚██╔╝
-- ██║██║ ╚████║███████╗███████╗██████╔╝██║██║        ██║
-- ╚═╝╚═╝  ╚═══╝╚══════╝╚══════╝╚═════╝ ╚═╝╚═╝        ╚═╝
-- ════════════════════════════════════════════════════════════
-- iNeedIfYouNeed - Smart Loot Addon
-- Localization File: English (enUS) - Default

local addonName, addon = ...

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                                     Colors                                     │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
local Colors = {
    -- Standard Colors
    iNIF = "|cffff9716",
    White = "|cFFFFFFFF",
    Black = "|cFF000000",
    Red = "|cFFFF0000",
    Green = "|cFF00FF00",
    Blue = "|cFF0000FF",
    Yellow = "|cFFFFFF00",
    Cyan = "|cFF00FFFF",
    Magenta = "|cFFFF00FF",
    Orange = "|cFFFFA500",
    Gray = "|cFF808080",

    -- Reset Color
    Reset = "|r"
}

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                           Localization Table Setup                             │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
local L = {}
addon.L = L

-- Fallback: Return key if translation missing
setmetatable(L, {__index = function(t, k)
    return k
end})

-- Helper function for consistent message formatting
local function Msg(message)
    return Colors.iNIF .. "[iNIF]: " .. message
end

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                                 Debug Messages                                 │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["PrintPrefix"] = Colors.iNIF .. "[iNIF]: "
L["DebugPrefix"] = Colors.iNIF .. "[iNIF]: "
L["DebugInfo"] = Colors.iNIF .. "[iNIF]: " .. Colors.White .. "INFO: " .. Colors.Reset .. Colors.iNIF
L["DebugWarning"] = Colors.iNIF .. "[iNIF]: " .. Colors.Yellow .. "WARNING: " .. Colors.Reset .. Colors.iNIF
L["DebugError"] = Colors.iNIF .. "[iNIF]: " .. Colors.Red .. "ERROR: " .. Colors.Reset .. Colors.iNIF

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                              Timer Window (Monitor)                            │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["MonitorWindowTitle"] = "Active Rolls"
L["MonitorWindowHidden"] = "Monitor window hidden. Re-enable debug mode to show it again."

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                               Checkbox Tooltip                                 │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["CheckboxTooltipTitle"] = "Need if someone needs"
L["CheckboxTooltipDesc"] = "Roll Need if someone else chooses Need. Otherwise, roll Greed when everyone has chosen or the timer is about to expire."
L["CheckboxTooltipTitleEnchanter"] = "Need for disenchant"
L["CheckboxTooltipDescEnchanter"] = "Enchanter Mode: Automatically roll Need if nobody else needs this item. Announces to party/raid."

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                            Chat Messages (Actions)                             │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["ChatRolledGreed"] = Colors.Green .. "Rolled GREED" .. Colors.Reset
L["ChatNobodyNeeded"] = " on %s (nobody needed)"
L["ChatRollingNeed"] = Colors.Red .. "Rolled NEED" .. Colors.Reset
L["ChatBecauseNeeded"] = " on %s because " .. Colors.Yellow .. "%s" .. Colors.Reset .. " needed it"
L["ChatPartyAutoNeed"] = "[iNIF]: Automatically needed on %s because %s needed."
L["ChatMonitoring"] = Colors.iNIF .. "Monitoring %s. Waiting for the other players' rolls."
L["DuplicateRollManual"] = "Identical items are being rolled on. Counters update when choices can be matched to each copy. Choose Need, Greed or Pass manually for these items."
L["ChatMonitoringEnchanter"] = Colors.iNIF .. "Monitoring %s... Will Need for disenchant if nobody else Needs."

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                            Minimap Button Tooltip                              │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["TooltipLeftClick"] = Colors.Yellow .. "Left Click: " .. Colors.Orange
L["TooltipToggleAddon"] = "Enable/Disable addon"
L["TooltipShiftLeftClick"] = Colors.Yellow .. "Shift+Left Click: " .. Colors.Orange
L["TooltipRightClick"] = Colors.Yellow .. "Right Click: " .. Colors.Orange
L["TooltipToggleSettings"] = "Toggle settings"
L["TooltipStatus"] = Colors.Yellow .. "Status: " .. Colors.Reset
L["StatusEnabled"] = Colors.Green .. "Smart looting activated" .. Colors.Reset
L["StatusDisabled"] = Colors.Red .. "Smart looting deactivated" .. Colors.Reset
L["StatusEnchanterMode"] = "|cFFAA55FF" .. "Smart disenchanter activated" .. Colors.Reset

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                              Combat Messages                                   │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["InCombat"] = Msg("Cannot be used in combat.")
L["EnchanterModeActiveRoll"] = Msg("Cannot toggle Enchanter Mode during an active roll.")

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                          Settings Panel - Headers                              │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["SettingsSectionAddon"] = Colors.iNIF .. "Addon Settings"
L["SettingsSectionAbout"] = Colors.iNIF .. "About"
L["SettingsSectionDiscord"] = Colors.iNIF .. "Discord"
L["SettingsSectionDeveloper"] = Colors.iNIF .. "Developer"
L["SettingsSectionIWR"] = Colors.iNIF .. "iWillRemember Settings"

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                        Settings Panel - General Tab                            │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["SettingsEnableAddon"] = "Enable Addon"
L["SettingsEnableAddonDesc"] = Colors.Gray .. "When disabled, the addon will not add checkboxes to loot windows." .. Colors.Reset
L["SettingsShowNotifications"] = "Show Chat Notifications"
L["SettingsShowNotificationsDesc"] = Colors.Gray .. "Display messages in chat when rolling on items." .. Colors.Reset
L["SettingsPartyAnnounce"] = "Announce Needs to Party/Raid"
L["SettingsPartyAnnounceDesc"] = Colors.Gray .. "Announce to party or raid chat when you need an item because someone else needed it." .. Colors.Reset
L["SettingsHideLootFrame"] = "Hide Loot Frame After Greed+Checkbox"
L["SettingsHideLootFrameDesc"] = Colors.Gray .. "Hide Blizzard's loot frame (Need/Greed/Pass window) after clicking Greed with checkbox enabled." .. Colors.Reset
L["SettingsHideMonitor"] = "Hide Monitor Window After Greed+Checkbox"
L["SettingsHideMonitorDesc"] = Colors.Gray .. "Hide the Active Rolls monitor window after clicking Greed with checkbox enabled." .. Colors.Reset

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                       Settings Panel - Enchanter Mode                          │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["SettingsSectionEnchanterMode"] = Colors.iNIF .. "Enchanter Mode"
L["SettingsEnchanterMode"] = "Enable Enchanter Mode"
L["SettingsEnchanterModeDesc"] = Colors.Gray .. "When enabled with checkbox checked: Need on items that nobody else needs (for disenchanting). Inverts normal iNIF behavior. Announces to party/raid for full transparency." .. Colors.Reset
L["EnchanterModeLabel"] = "Enchanter Mode"
L["EnchanterModeNeeded"] = Colors.Green .. "Enchanter Mode: " .. Colors.Reset .. "Needing "
L["EnchanterModePartyMsg"] = "[iNIF]: Needing %s for disenchant (Enchanter Mode)"
L["SlashEnchanterMode"] = "Enchanter Mode: "

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                         Settings Panel - About Tab                             │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["AboutCreatedBy"] = "Created by: "
L["AboutGameVersion"] = "Anniversary TBC"
L["AboutDescription1"] = Colors.iNIF .. "iNeedIfYouNeed " .. Colors.Reset .. "is an addon designed to help you with smart looting."
L["AboutDescription2"] = Colors.iNIF .. "iNIF " .. Colors.Reset .. "is in early development. Join the Discord for help with issues, questions, or suggestions."
L["AboutDiscordDesc"] = Colors.Gray .. "Copy this link to join our Discord for support and updates" .. Colors.Reset

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                       Settings Panel - Developer Tab                           │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["SettingsDebugMode"] = "Enable Debug Mode"
L["SettingsDebugModeDesc"] = Colors.Gray .. "Enables verbose debug messages in chat. Not recommended for normal use." .. Colors.Reset
L["AboutGameVersionLabel"] = "Game Version: "
L["AboutTocVersionLabel"] = "TOC Version: "
L["AboutBuildVersionLabel"] = "Build Version: "
L["AboutBuildDateLabel"] = "Build Date: "
L["DebugModeActivated"] = Colors.Red .. "Debug Mode is activated. " .. Colors.Reset
L["DebugModeWarning"] = "This is not recommended for common use and will cause message spam."
L["DebugModeActivatedFull"] = Colors.iNIF .. "[iNIF]: " .. Colors.White .. "INFO: " .. Colors.Reset .. Colors.iNIF .. "Debug Mode is activated. " .. Colors.Red .. "This is not recommended for common use and will cause message spam." .. Colors.Reset
L["DebugModeDisabled"] = "Debug Mode is disabled."

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                         Settings Panel - iWR Tab                               │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["IWRInstalledDesc1"] = Colors.iNIF .. "iWillRemember" .. Colors.Reset .. " is installed! You can access iWR settings from here."
L["IWRInstalledDesc2"] = Colors.Gray .. "Note: These settings are managed by iWR and will affect the iWR addon." .. Colors.Reset
L["IWROpenSettingsButton"] = "Open iWR Settings"

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                    Stub Panel (Blizzard Interface Options)                     │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["StubPanelDesc"] = "Right-click the minimap button or type " .. Colors.Yellow .. "/inif settings" .. Colors.Reset .. " to open the options panel."
L["StubOpenSettingsButton"] = Colors.iNIF .. " Options"

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                               Startup Message                                  │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["StartupMessage"] = "%s " .. Colors.iNIF .. "%s " .. Colors.Green .. "%s" .. Colors.iNIF .. " Loaded."
L["WelcomeStart"] = Msg("Thank you ")
L["WelcomeEnd"] = Colors.iNIF .. " for being part of the development of iNeedIfYouNeed, if you get into any issues please reach out on CurseForge in the comment section or Discord."

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                                Sidebar Tabs                                    │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["SidebarHeaderiNIF"] = Colors.iNIF .. "iNeedIfYouNeed|r"
L["SidebarHeaderOtherAddons"] = Colors.iNIF .. "Other Addons|r"
L["Tab1General"] = "General"
L["SettingsLabel"] = "Settings"
L["SettingsSavedAutomatically"] = "Changes are saved automatically."
L["SettingsGeneralSummary"] = "Turn iNIF on and choose what appears on loot rolls."
L["SettingsQuickLootSummary"] = "Set automatic choices for specific items."
L["SettingsEnchanterSummary"] = "Manage disenchant rolls and session history."
L["SettingsAboutSummary"] = "Addon information and debugging."
L["SettingsCompanionSummary"] = "Information and settings for this addon."
L["SettingsSidebarSetup"] = "Setup"
L["SettingsSidebarInterface"] = "Interface"
L["SettingsSidebarAddon"] = "Addon"
L["SettingsTabAlerts"] = "Alerts"
L["SettingsAlertsSummary"] = "Choose when iNIF notifies you or the group."
L["SettingsChatOutputSummary"] = "Choose which chat windows show iNIF messages."
L["SettingsSectionLootDisplay"] = "Loot Display"
L["SettingsSectionNotifications"] = "Notifications"
L["SettingsSectionChatWindows"] = "Chat Windows"
L["SettingsSectionCommands"] = "Slash Commands"
L["SettingsNinjaAnnounceDisabled"] = "Enable Ninja Detection to send these warnings."
L["SettingsEnchanterUnavailable"] = "Finish the current loot rolls to change Enchanter Mode."
L["SettingsSearch"] = "Find a setting"
L["SettingsSearchEmpty"] = "No matching settings"
L["SettingsSearchMore"] = "Scroll for more results"
L["SettingsSearchEnter"] = "Enter"
L["Tab2About"] = "About"
L["Tab3iWR"] = "iWR Settings"
L["Tab3iWRPromo"] = "iWillRemember"

-- QuickLoot Tab
L["Tab2QuickLoot"] = "QuickLoot"
L["QuickLootAddRule"] = "Add a rule"
L["QuickLootSavedRules"] = "Saved rules"
L["QuickLootItemColumn"] = "Item"
L["QuickLootActionColumn"] = "Action"
L["QuickLootDesc"] = Colors.Gray .. "Type the exact item name, paste a link, or drag an item here. Need and Greed rules confirm bind-on-pickup rolls. Monitor checks the iNIF box and waits for the group." .. Colors.Reset
L["QuickLootItemNamePlaceholder"] = "Item name or link..."
L["QuickLootBtnNeed"] = "Need"
L["QuickLootBtnGreed"] = "Greed"
L["QuickLootBtnPass"] = "Pass"
L["QuickLootBtnToggle"] = "Monitor"
L["QuickLootNoRules"] = "No saved rules yet."
L["QuickLootRemove"] = "X"
L["QuickLootRemoveRule"] = "Remove rule"
L["QuickLootAdded"] = "QuickLoot: Added %s (%s)"
L["QuickLootRemoved"] = "QuickLoot: Removed %s"
L["QuickLootEmptyName"] = "QuickLoot: Please enter an item name"
L["QuickLootInvalidItemLink"] = "QuickLoot: Enter a valid item link."
L["QuickLootAutoRoll"] = "QuickLoot: Auto-rolling %s on %s"
L["QuickLootActionNeed"] = Colors.Red .. "Need" .. Colors.Reset
L["QuickLootActionGreed"] = Colors.Green .. "Greed" .. Colors.Reset
L["QuickLootActionPass"] = Colors.Yellow .. "Pass" .. Colors.Reset
L["QuickLootActionToggle"] = Colors.iNIF .. "Monitor" .. Colors.Reset
L["QuickLootAutoToggle"] = "QuickLoot: Auto-toggled checkbox on %s"

-- Error messages
L["ErroriWRNotFound"] = "iWR addon not found or settings not initialized!"
L["ErroriRCNotFound"] = "iRC is not ready to open its settings."

-- iWR Promo (when NOT installed)
L["IWRPromoDesc"] = Colors.iNIF .. "iWillRemember" .. Colors.Reset .. " is a personalized player notes addon. Keep track of friends, foes, and memorable encounters. Add custom notes, assign relationship types, and share with your friends.\n\n" .. Colors.Reset .. "Enhanced TargetFrame, group warnings, chat integration, and more!"
L["IWRPromoLink"] = "Available on the CurseForge App and at curseforge.com/wow/addons/iwillremember"

-- iRC Settings and promo
L["SettingsSectionIRC"] = Colors.iNIF .. "iRC: Guild Connect"
L["IRCInstalledDesc"] = Colors.iNIF .. "iRC: Guild Connect" .. Colors.Reset .. " is installed. Open its settings for guild tools and personal preferences."
L["IRCOpenSettingsButton"] = "Open iRC Settings"
L["IRCPromoDesc"] = Colors.iNIF .. "iRC: Guild Connect" .. Colors.Reset .. " brings guild statistics, professions, shared rules, and management tools together."
L["IRCPromoLink"] = "Available in the CurseForge app. Search for iRC: Guild Connect."

-- iST Promo
L["TabIST"] = "iST Settings"
L["TabISTPromo"] = "iSealTwist"
L["ISTSettingsHeader"] = Colors.iNIF .. "iSealTwist"
L["ISTInstalledDesc"] = Colors.iNIF .. "iSealTwist" .. Colors.Reset .. " is installed. Open its settings to configure the swing timer and twist window."
L["ISTOpenSettingsButton"] = "Open iST Settings"
L["ISTPromoHeader"] = Colors.iNIF .. "iSealTwist"
L["ISTPromoDesc"] = Colors.iNIF .. "iSealTwist" .. Colors.Reset .. " is a seal twist timing helper for TBC Paladins. Visual swing timer with latency-compensated twist window indicator. Time your seals perfectly."
L["ISTPromoLink"] = "Available on the CurseForge App and at curseforge.com/wow/addons/isealtwist"

-- Standardized tab labels (matching other addon patterns)
L["TabIWR"] = "iWR Settings"
L["TabIWRPromo"] = "iWillRemember"
L["TabIRC"] = "iRC Settings"
L["TabIRCPromo"] = "iRC: Guild Connect"
-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                      Menu Panel (Minimap Right-Click)                          │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["MenuTitle"] = Colors.iNIF .. "iNIF Menu" .. Colors.Reset
L["MenuEnableAddon"] = "Enable Addon"
L["MenuShowNotifications"] = "Show Notifications"
L["MenuPartyAnnouncements"] = "Party Announcements"
L["MenuHideLootFrame"] = "Hide Loot Frame After Greed+Checkbox"
L["MenuHideMonitor"] = "Hide Monitor Window After Greed+Checkbox"
L["MenuDebugMode"] = "Debug Mode"
L["MenuFullSettings"] = "Full Settings"

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                          Slash Command Responses                               │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["SlashNotifications"] = "Notifications "
L["SlashPartyMessages"] = "Party messages "
L["SlashRememberState"] = "Remember checkbox state "
L["SlashEnabled"] = Colors.Green .. "enabled" .. Colors.Reset
L["SlashDisabled"] = Colors.Red .. "disabled" .. Colors.Reset

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                            Slash Command Help                                  │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["SlashVersionInfo"] = "%s v%s"
L["SlashCommandsHeader"] = Colors.iNIF .. "Commands:" .. Colors.Reset
L["SlashHelpConfig"] = Colors.Yellow .. "/inif config" .. Colors.Reset .. " - Open settings panel"
L["SlashHelpToggle"] = Colors.Yellow .. "/inif toggle" .. Colors.Reset .. " - Enable/disable addon"
L["SlashHelpNotifications"] = Colors.Yellow .. "/inif notifications" .. Colors.Reset .. " - Toggle chat notifications"
L["SlashHelpParty"] = Colors.Yellow .. "/inif party" .. Colors.Reset .. " - Toggle party/raid announcements"
L["SlashHelpRemember"] = Colors.Yellow .. "/inif remember" .. Colors.Reset .. " - Toggle checkbox state memory"
L["SlashHelpEnchanter"] = Colors.Yellow .. "/inif enchanter" .. Colors.Reset .. " - Toggle Enchanter Mode (Need for disenchant)"
L["SlashHelpSplit"] = Colors.Yellow .. "/inif split" .. Colors.Reset .. " - Open material split calculator"
L["SlashHelpLuck"] = Colors.Yellow .. "/inif tracker" .. Colors.Reset .. " - Open the Roll Tracker"
L["SlashHelpWhatsNew"] = Colors.Yellow .. "/inif new, /inif news" .. Colors.Reset .. " - Open What's New"
L["SlashHelpNinja"] = Colors.Yellow .. "/inif ninja" .. Colors.Reset .. " - Show ninja incidents this session"
L["SlashHelpQuickLoot"] = Colors.Yellow .. "/inif quickloot" .. Colors.Reset .. " - Open QuickLoot settings tab"
L["SlashHelpDebug"] = Colors.Yellow .. "/inif debug" .. Colors.Reset .. " - Toggle debug mode"
L["SlashHelpTest"] = Colors.Yellow .. "/inif test" .. Colors.Reset .. " - Show addon status and active rolls"
L["SlashHelpTestComm"] = Colors.Yellow .. "/inif testcomm" .. Colors.Reset .. " - Test AceComm message reception (requires active monitored roll)"

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                           Test Command Output                                  │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["TestActiveRollsCount"] = "Active rolls count: "
L["TestRegisteredEvents"] = "Registered events:"
L["TestNoActiveRolls"] = "No active rolls"
L["TestCommHeader"] = Colors.iNIF .. "[iNIF AceComm Test]" .. Colors.Reset
L["TestCommNotLoaded"] = Colors.Red .. "ERROR: AceComm-3.0 not loaded!" .. Colors.Reset
L["TestCommNoRoll"] = Colors.Yellow .. "No active monitored roll found." .. Colors.Reset
L["TestCommInstructions"] = "To test: Trigger a loot roll and click Greed+checkbox first"
L["TestDebugTempEnabled"] = Colors.Yellow .. "Debug mode temporarily enabled for test" .. Colors.Reset
L["TestCommSimulating"] = "Simulating received message from "
L["TestCommMessage"] = "Message: "
L["TestCommSuccess1"] = Colors.Green .. "✓ Message parsed successfully" .. Colors.Reset
L["TestCommSuccess2"] = Colors.Green .. "✓ Fake player tracked in iNIFGreeds" .. Colors.Reset
L["TestCommTotalUsers"] = "Total iNIF users: "
L["TestCommIncludingYou"] = " (including you)"
L["TestCommGracePeriod"] = "Grace period will expire in ~2 seconds, then auto-roll Greed"
L["TestCommFailed"] = Colors.Red .. "✗ Message parsing FAILED" .. Colors.Reset
L["TestDebugRestored"] = Colors.Yellow .. "Debug mode restored to off" .. Colors.Reset

-- Test command - Additional strings
L["TestHeader"] = Colors.iNIF .. "[iNIF TEST]" .. Colors.Reset
L["TestEventAddonLoaded"] = "  - ADDON_LOADED: "
L["TestEventPlayerLogin"] = "  - PLAYER_LOGIN: "
L["TestEventStartLootRoll"] = "  - START_LOOT_ROLL: "
L["TestEventCancelLootRoll"] = "  - CANCEL_LOOT_ROLL: "
L["TestYes"] = Colors.Green .. "YES" .. Colors.Reset
L["TestNo"] = Colors.Red .. "NO" .. Colors.Reset
L["TestRollInfo"] = "  Roll #%d: ID=%d, item=%s, checkbox=%s"

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                        Sidebar Tabs (v0.4.0 Reindexed)                       │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["Tab3Enchanter"] = "Enchanter"
L["Tab4About"] = "About"
L["Tab5iWR"] = "iWR Settings"
L["Tab5iWRPromo"] = "iWillRemember"

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                    Settings Panel - Enchanter Tab (v0.4.0)                   │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
-- Enchanter Settings section
L["SettingsAnnounceDE"] = "Announce Item Received for DE"
L["SettingsAnnounceDEDesc"] = Colors.Gray .. "Post a message in party/raid when you Need an item for disenchanting." .. Colors.Reset
L["SettingsAnnounceResults"] = "Announce Disenchant Results"
L["SettingsAnnounceResultsDesc"] = Colors.Gray .. "Post disenchant material results to party/raid chat." .. Colors.Reset

-- Disenchant History section
L["SettingsSectionEnchanterHistory"] = Colors.iNIF .. "Disenchant History"
L["EnchanterHistoryEmpty"] = Colors.Gray .. "No disenchants recorded this session." .. Colors.Reset
L["EnchanterClearHistoryButton"] = "Clear History"
L["EnchanterHistoryCleared"] = "Disenchant history cleared."
L["EnchanterSplitButton"] = "Open Split Window"

-- DE Detection + Split (Frames)
L["EnchanterResultPartyMsg"] = "[iNIF]: Disenchanted -> %s"
L["EnchanterHistoryItemDE"] = "Disenchanted into: "
L["EnchanterSplitTitle"] = "Material Split"
L["EnchanterSplitNoMats"] = "No materials recorded this session."
L["EnchanterSplitTotal"] = "Total Materials:"
L["EnchanterSplitPerPlayer"] = "Per Player (%d members):"

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                     Settings Panel - Ninja Detection                          │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["SettingsSectionNinjaDetection"] = Colors.iNIF .. "Ninja Detection"
L["SettingsNinjaDetection"] = "Enable Ninja Detection"
L["SettingsNinjaDetectionDesc"] = Colors.Gray .. "Flag when someone rolls Need on armor they cannot equip." .. Colors.Reset
L["SettingsNinjaAnnounce"] = "Announce Ninja to Party/Raid"
L["SettingsNinjaAnnounceDesc"] = Colors.Gray .. "Post a warning in party/raid chat when a ninja is detected." .. Colors.Reset
L["NinjaDetected"] = Colors.Red .. "NINJA: " .. Colors.Reset .. "%s (%s) rolled Need on %s — cannot equip %s armor!"
L["NinjaPartyMsg"] = "[iNIF]: Warning: %s rolled Need on %s - this class cannot equip %s armor"
L["NinjaNoIncidents"] = "No ninja incidents recorded this session."
L["NinjaIncidentsHeader"] = Colors.Red .. "Ninja Incidents:" .. Colors.Reset

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                      Settings Panel - Roll Tracker                            │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["SettingsSectionRollTracker"] = Colors.iNIF .. "Roll Tracker"
L["SettingsRollTracker"] = "Enable Roll Tracker"
L["SettingsRollTrackerDesc"] = Colors.Gray .. "Enable tracking for this character and save roll choices and winners for their ten most recent dungeon runs." .. Colors.Reset
L["RollTrackerShowButton"] = "Open Roll Tracker"
L["RollTrackerTitle"] = "Roll Tracker"
L["RollTrackerDungeons"] = "Recent Dungeons"
L["RollTrackerNoDungeons"] = "Dungeon runs appear here as you enter them."
L["RollTrackerOtherLoot"] = "Other Loot"
L["RollTrackerThisSession"] = "This session"
L["RollTrackerInProgress"] = "In progress"
L["RollTrackerEmpty"] = "No loot rolls recorded yet."
L["RollTrackerPlayer"] = "Player"
L["RollTrackerNeed"] = "Need"
L["RollTrackerGreed"] = "Greed"
L["RollTrackerPass"] = "Pass"
L["RollTooltipEmpty"] = "No players have chosen this yet."
L["RollTooltipIdentical"] = "Player choices are unavailable for this copy."
L["RollShareButton"] = "Link"
L["RollShareHint"] = "Choose where to share the item and roll details."
L["RollShareWinner"] = "%s won %s"
L["RollShareCounts"] = "Need %d / Greed %d / Pass %d"
L["RollShareNoItem"] = "No item link is available for this roll."
L["RollShareNoRoom"] = "This item link is too long to send in chat."
L["RollReportLink"] = "Link to Chat"
L["RollReportDestination"] = "Chat channel"
L["RollReportInstance"] = "Instance"
L["RollReportSay"] = "Say"
L["RollReportWhisper"] = "Whisper"
L["RollReportRecipient"] = "Enter a character name"
L["RollReportPreview"] = "Report preview"
L["RollReportSend"] = "Send Report"
L["RollReportCopy"] = "Select Text"
L["RollReportCopyHint"] = "Press Ctrl+C to copy the selected report."
L["RollReportDestinationGone"] = "That channel is no longer available. Choose another."
L["RollReportSendFailed"] = "Chat stopped the report after %d lines. You can copy the preview to share the remaining lines."
L["RollReportWhisperProgress"] = "Sending whisper report (%d of %d lines)."
L["RollReportWhisperUnconfirmed"] = "Whisper delivery stopped after %d confirmed lines. You can copy the remaining lines from the preview."
L["RollReportPlayerLine"] = "Rolls %d / Avg %s / Won %d"
L["RollReportHighlightLine"] = "High %d / Low %d · 100 ×%d / 1 ×%d"
L["RollTrackerChoices"] = "Choices"
L["RollTrackerDice"] = "Rolls"
L["RollTrackerAverage"] = "Avg. Roll"
L["RollTrackerWins"] = "Won"
L["RollTrackerGroupTotal"] = "Group Total"
L["RollTrackerAllDungeons"] = "All Dungeons"
L["RollTrackerSavedRuns"] = "%d saved runs"
L["RollTrackerMergePrevious"] = "Merge Previous Run"
L["RollTrackerMerge"] = "Merge"
L["RollTrackerMergeConfirm"] = "Combine these dungeon runs?\n%s\n%s\nLoot, choices and dice statistics will be combined."
L["RollTrackerMergePartyMismatch"] = "The recorded party member names differ between these runs. Merge anyway?"
L["RollTrackerMergePartyUnknown"] = "The full party rosters could not be verified. Merge anyway?"
L["RollTrackerPlayers"] = "Players"
L["RollTrackerHighlights"] = "Highlights"
L["RollTrackerHighest"] = "Highest Roll"
L["RollTrackerLowest"] = "Lowest Roll"
L["RollTrackerHundreds"] = "100s Rolled"
L["RollTrackerOnes"] = "1s Rolled"
L["RollTrackerTied"] = "%s +%d"
L["RollTrackerDistribution"] = "Roll Distribution"
L["RollTrackerNoHighlights"] = "Highlights will appear after the next recorded dice roll."
L["RollTrackerHighlightCoverage"] = "Highlights cover %d of %d recorded dice rolls."
L["RollTrackerLootWon"] = "Loot Won"
L["RollTrackerWinner"] = "Winner"
L["RollTrackerRollType"] = "Roll Type"
L["RollTrackerNoWinners"] = "No winners recorded yet."
L["WhatsNewOpen"] = "What's New"
L["WhatsNewTitle"] = "What's New in iNeedIfYouNeed v%s"
L["WhatsNewIntro"] = "QuickLoot & Dungeon Tracking"
L["WhatsNewQuickLootTitle"] = "QuickLoot Fixes"
L["WhatsNewQuickLoot"] = "Completed automatic rolls leave the loot queue, and failed automatic choices stay available for manual rolling."
L["WhatsNewDungeonReturnTitle"] = "Continue Your Dungeon Run"
L["WhatsNewDungeonReturn"] = "Returning to the same dungeon after a corpse run with the same party continues your saved run. Merge Previous Run can combine split records, with a warning if party details differ or are incomplete."
L["WhatsNewCharacterTrackerTitle"] = "Character-specific Tracking"
L["WhatsNewCharacterTracker"] = "Choose whether to track dungeon rolls on each character. Your saved runs remain available for that character."
L["WhatsNewDismiss"] = "Got It"

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                        Settings Panel - Roll Count Display                    │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["SettingsSectionRollCounts"] = Colors.iNIF .. "Roll Count Display"
L["SettingsShowRollCounts"] = "Show Need/Greed/Pass counters on loot roll frame"
L["SettingsShowRollCountsDesc"] = Colors.Gray .. "Displays small counters above each button showing how many players have pressed Need, Greed or Pass." .. Colors.Reset

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                                Chat Output                                    │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["SectionChatOutput"] = "Chat Output"
L["ChatFrameAlwaysOn"] = "(always on)"
