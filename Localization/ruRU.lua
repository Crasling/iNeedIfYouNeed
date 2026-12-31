-- ════════════════════════════════════════════════════════════
-- ██╗███╗   ██╗███████╗███████╗██████╗ ██╗███████╗██╗   ██╗
-- ██║████╗  ██║██╔════╝██╔════╝██╔══██╗██║██╔════╝╚██╗ ██╔╝
-- ██║██╔██╗ ██║█████╗  █████╗  ██║  ██║██║█████╗   ╚████╔╝
-- ██║██║╚██╗██║██╔══╝  ██╔══╝  ██║  ██║██║██╔══╝    ╚██╔╝
-- ██║██║ ╚████║███████╗███████╗██████╔╝██║██║        ██║
-- ╚═╝╚═╝  ╚═══╝╚══════╝╚══════╝╚═════╝ ╚═╝╚═╝        ╚═╝
-- ════════════════════════════════════════════════════════════
-- iNeedIfYouNeed - Smart Loot Addon
-- Localization File: Russian (ruRU) - ИИ перевод

local addonName, addon = ...

-- Only load Russian localization on Russian clients
if GetLocale() ~= "ruRU" then return end

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                                     Цвета                                     │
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

local L = addon.L
L["TabIRC"] = "Настройки iRC" -- AI translated
L["TabIRCPromo"] = "iRC: Guild Connect"
L["SettingsSectionIRC"] = Colors.iNIF .. "iRC: Guild Connect"
L["IRCInstalledDesc"] = Colors.iNIF .. "iRC: Guild Connect" .. Colors.Reset .. " установлен. Откройте настройки управления гильдией." -- AI translated
L["IRCOpenSettingsButton"] = "Открыть настройки iRC" -- AI translated
L["IRCPromoDesc"] = Colors.iNIF .. "iRC: Guild Connect" .. Colors.Reset .. " показывает статистику гильдии, профессии участников и инструменты управления." -- AI translated
L["IRCPromoLink"] = "Доступен в CurseForge: iRC: Guild Connect." -- AI translated
L["ErroriRCNotFound"] = "Не удалось открыть настройки iRC." -- AI translated

-- Helper function for consistent message formatting
local function Msg(message)
    return Colors.iNIF .. "[iNIF]: " .. message
end

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                            Отладочные сообщения                               │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["PrintPrefix"] = Colors.iNIF .. "[iNIF]: "
L["DebugPrefix"] = Colors.iNIF .. "[iNIF]: "
L["DebugInfo"] = Colors.iNIF .. "[iNIF]: " .. Colors.White .. "ИНФО: " .. Colors.Reset .. Colors.iNIF -- AI translated
L["DebugWarning"] = Colors.iNIF .. "[iNIF]: " .. Colors.Yellow .. "ВНИМАНИЕ: " .. Colors.Reset .. Colors.iNIF -- AI translated
L["DebugError"] = Colors.iNIF .. "[iNIF]: " .. Colors.Red .. "ОШИБКА: " .. Colors.Reset .. Colors.iNIF -- AI translated

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                            Окно таймера (Монитор)                             │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["MonitorWindowTitle"] = "Активные броски" -- AI translated
L["MonitorWindowHidden"] = "Окно монитора скрыто. Включите режим отладки, чтобы снова его показать." -- AI translated

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                           Подсказка к чекбоксу                                │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["CheckboxTooltipTitle"] = "Нужно, если кому-то нужно" -- AI translated
L["CheckboxTooltipDesc"] = "Выбрать «Нужно», если кто-то ещё выберет «Нужно». Иначе выбрать «Жадность», когда все сделают выбор или время будет на исходе." -- AI translated
L["CheckboxTooltipTitleEnchanter"] = "Нужно для разборки" -- AI translated
L["CheckboxTooltipDescEnchanter"] = "Режим зачарователя: автоматически бросить Нужно, если никто другой не нуждается в этом предмете. Объявляет в группу/рейд." -- AI translated

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                         Сообщения чата (Действия)                             │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["ChatRolledGreed"] = Colors.Green .. "Бросок ЖАДНОСТЬ" .. Colors.Reset -- AI translated
L["ChatNobodyNeeded"] = " на %s (никому не нужно)" -- AI translated
L["ChatRollingNeed"] = Colors.Red .. "Бросок НУЖНО" .. Colors.Reset -- AI translated
L["ChatBecauseNeeded"] = " на %s потому что " .. Colors.Yellow .. "%s" .. Colors.Reset .. " нуждался в этом" -- AI translated
L["ChatPartyAutoNeed"] = "[iNIF]: Автоматически бросил Нужно на %s, потому что %s нуждался." -- AI translated
L["ChatMonitoring"] = Colors.iNIF .. "Отслеживание %s. Ожидание выбора других игроков." -- AI translated
L["ChatMonitoringEnchanter"] = Colors.iNIF .. "Отслеживание %s... Бросит Нужно для разборки, если никто другой не бросит Нужно." -- AI translated

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                        Подсказка кнопки на миникарте                           │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["TooltipLeftClick"] = Colors.Yellow .. "ЛКМ: " .. Colors.Orange -- AI translated
L["TooltipToggleAddon"] = "Вкл./Выкл. аддон" -- AI translated
L["TooltipShiftLeftClick"] = Colors.Yellow .. "Shift+ЛКМ: " .. Colors.Orange -- AI translated
L["TooltipRightClick"] = Colors.Yellow .. "ПКМ: " .. Colors.Orange -- AI translated
L["TooltipToggleSettings"] = "Открыть или закрыть настройки" -- AI translated
L["TooltipStatus"] = Colors.Yellow .. "Статус: " .. Colors.Reset -- AI translated
L["StatusEnabled"] = Colors.Green .. "Умная добыча активирована" .. Colors.Reset -- AI translated
L["StatusDisabled"] = Colors.Red .. "Умная добыча деактивирована" .. Colors.Reset -- AI translated
L["StatusEnchanterMode"] = "|cFFAA55FF" .. "Умная разборка активирована" .. Colors.Reset -- AI translated

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                           Сообщения о бое                                     │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["InCombat"] = Msg("Нельзя использовать в бою.") -- AI translated
L["EnchanterModeActiveRoll"] = Msg("Нельзя переключить Режим зачарователя во время активного броска.") -- AI translated

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                        Панель настроек - Заголовки                             │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["SettingsSectionAddon"] = Colors.iNIF .. "Настройки аддона" -- AI translated
L["SettingsSectionAbout"] = Colors.iNIF .. "О нас" -- AI translated
L["SettingsSectionDiscord"] = Colors.iNIF .. "Discord"
L["SettingsSectionDeveloper"] = Colors.iNIF .. "Разработчик" -- AI translated
L["SettingsSectionIWR"] = Colors.iNIF .. "Настройки iWillRemember" -- AI translated

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                     Панель настроек - Вкладка Общие                            │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["SettingsEnableAddon"] = "Включить аддон" -- AI translated
L["SettingsEnableAddonDesc"] = Colors.Gray .. "Когда выключен, аддон не будет добавлять чекбоксы к окнам лута." .. Colors.Reset -- AI translated
L["SettingsShowNotifications"] = "Показывать уведомления в чате" -- AI translated
L["SettingsShowNotificationsDesc"] = Colors.Gray .. "Показывать сообщения в чате при броске на предметы." .. Colors.Reset -- AI translated
L["SettingsPartyAnnounce"] = "Объявлять Нужно в группу/рейд" -- AI translated
L["SettingsPartyAnnounceDesc"] = Colors.Gray .. "Объявлять в чат группы или рейда, когда вы бросаете Нужно, потому что кто-то другой нуждался." .. Colors.Reset -- AI translated
L["SettingsHideLootFrame"] = "Скрыть окно лута после Жадность+Чекбокс" -- AI translated
L["SettingsHideLootFrameDesc"] = Colors.Gray .. "Скрыть стандартное окно Blizzard (Нужно/Жадность/Пропуск) после нажатия Жадность с включённым чекбоксом." .. Colors.Reset -- AI translated
L["SettingsHideMonitor"] = "Скрыть окно монитора после Жадность+Чекбокс" -- AI translated
L["SettingsHideMonitorDesc"] = Colors.Gray .. "Скрыть окно монитора активных бросков после нажатия Жадность с включённым чекбоксом." .. Colors.Reset -- AI translated

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                    Панель настроек - Режим зачарователя                        │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["SettingsSectionEnchanterMode"] = Colors.iNIF .. "Режим зачарователя" -- AI translated
L["SettingsEnchanterMode"] = "Включить Режим зачарователя" -- AI translated
L["SettingsEnchanterModeDesc"] = Colors.Gray .. "Когда включён с чекбоксом: бросать Нужно на предметы, которые никому не нужны (для разборки). Инвертирует обычное поведение iNIF. Объявляет в группу/рейд для полной прозрачности." .. Colors.Reset -- AI translated
L["EnchanterModeLabel"] = "Режим зачарователя" -- AI translated
L["EnchanterModeNeeded"] = Colors.Green .. "Режим зачарователя: " .. Colors.Reset .. "Нуждаюсь в " -- AI translated
L["EnchanterModePartyMsg"] = "[iNIF]: Нуждаюсь в %s для разборки (Режим зачарователя)" -- AI translated
L["SlashEnchanterMode"] = "Режим зачарователя: " -- AI translated

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                      Панель настроек - Вкладка О нас                           │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["AboutCreatedBy"] = "Создано: " -- AI translated
L["AboutGameVersion"] = "Anniversary TBC"
L["AboutDescription1"] = Colors.iNIF .. "iNeedIfYouNeed " .. Colors.Reset .. "— это аддон, разработанный для умной добычи." -- AI translated
L["AboutDescription2"] = Colors.iNIF .. "iNIF " .. Colors.Reset .. "находится на ранней стадии разработки. Присоединяйтесь к Discord для получения помощи, вопросов или предложений." -- AI translated
L["AboutDiscordDesc"] = Colors.Gray .. "Скопируйте эту ссылку, чтобы присоединиться к нашему Discord для поддержки и обновлений" .. Colors.Reset -- AI translated

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                    Панель настроек - Вкладка Разработчик                       │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["SettingsDebugMode"] = "Включить режим отладки" -- AI translated
L["SettingsDebugModeDesc"] = Colors.Gray .. "Включает подробные отладочные сообщения в чате. Не рекомендуется для обычного использования." .. Colors.Reset -- AI translated
L["AboutGameVersionLabel"] = "Версия игры: " -- AI translated
L["AboutTocVersionLabel"] = "Версия TOC: " -- AI translated
L["AboutBuildVersionLabel"] = "Номер сборки: " -- AI translated
L["AboutBuildDateLabel"] = "Дата сборки: " -- AI translated
L["DebugModeActivated"] = Colors.Red .. "Режим отладки активирован. " .. Colors.Reset -- AI translated
L["DebugModeWarning"] = "Не рекомендуется для обычного использования — будет спам сообщениями." -- AI translated
L["DebugModeActivatedFull"] = Colors.iNIF .. "[iNIF]: " .. Colors.White .. "ИНФО: " .. Colors.Reset .. Colors.iNIF .. "Режим отладки активирован. " .. Colors.Red .. "Не рекомендуется для обычного использования — будет спам сообщениями." .. Colors.Reset -- AI translated

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                      Панель настроек - Вкладка iWR                             │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["IWRInstalledDesc1"] = Colors.iNIF .. "iWillRemember" .. Colors.Reset .. " установлен! Вы можете открыть настройки iWR отсюда." -- AI translated
L["IWRInstalledDesc2"] = Colors.Gray .. "Примечание: Эти настройки управляются iWR и повлияют на аддон iWR." .. Colors.Reset -- AI translated
L["IWROpenSettingsButton"] = "Открыть настройки iWR" -- AI translated

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                  Заглушка (Настройки интерфейса Blizzard)                      │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["StubPanelDesc"] = "Нажмите правой кнопкой на миникарте или введите " .. Colors.Yellow .. "/inif settings" .. Colors.Reset .. ", чтобы открыть панель настроек." -- AI translated
L["StubOpenSettingsButton"] = Colors.iNIF .. " Настройки" -- AI translated

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                          Стартовое сообщение                                   │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["StartupMessage"] = "%s " .. Colors.Reset .. "%s " .. Colors.Green .. "%s" .. Colors.Reset .. " Загружен." -- AI translated
L["WelcomeStart"] = Msg("Спасибо ") -- AI translated
L["WelcomeEnd"] = Colors.iNIF .. " за участие в разработке iNeedIfYouNeed, если у вас возникнут проблемы, обращайтесь на CurseForge в разделе комментариев или в Discord." -- AI translated

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                          Вкладки боковой панели                                │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["SidebarHeaderiNIF"] = Colors.iNIF .. "iNeedIfYouNeed|r"
L["SidebarHeaderOtherAddons"] = Colors.iNIF .. "Другие аддоны|r" -- AI translated
L["Tab1General"] = "Общие" -- AI translated
L["SettingsLabel"] = "Настройки" -- AI translated
L["SettingsSavedAutomatically"] = "Изменения сохраняются автоматически." -- AI translated
L["SettingsGeneralSummary"] = "Включите iNIF и настройте отображение бросков добычи." -- AI translated
L["SettingsQuickLootSummary"] = "Настройте автоматический выбор для отдельных предметов." -- AI translated
L["SettingsEnchanterSummary"] = "Настройте броски для распыления и просмотрите историю сеанса." -- AI translated
L["SettingsAboutSummary"] = "Информация об аддоне и параметры отладки." -- AI translated
L["SettingsCompanionSummary"] = "Информация и настройки этого аддона." -- AI translated
L["SettingsSidebarSetup"] = "Настройка" -- AI translated
L["SettingsSidebarInterface"] = "Интерфейс" -- AI translated
L["SettingsSidebarAddon"] = "Аддон" -- AI translated
L["SettingsTabAlerts"] = "Оповещения" -- AI translated
L["SettingsAlertsSummary"] = "Выберите, когда iNIF оповещает вас или группу." -- AI translated
L["SettingsChatOutputSummary"] = "Выберите окна чата для сообщений iNIF." -- AI translated
L["SettingsSectionLootDisplay"] = "Отображение добычи" -- AI translated
L["SettingsSectionNotifications"] = "Уведомления" -- AI translated
L["SettingsSectionChatWindows"] = "Окна чата" -- AI translated
L["SettingsSectionCommands"] = "Команды чата" -- AI translated
L["SettingsNinjaAnnounceDisabled"] = "Включите обнаружение ниндзя, чтобы отправлять эти предупреждения." -- AI translated
L["SettingsEnchanterUnavailable"] = "Дождитесь завершения текущих бросков, чтобы изменить режим зачарователя." -- AI translated
L["SettingsSearch"] = "Найти настройку" -- AI translated
L["SettingsSearchEmpty"] = "Настройки не найдены" -- AI translated
L["SettingsSearchMore"] = "Прокрутите для просмотра результатов" -- AI translated
L["SettingsSearchEnter"] = "Enter"
L["Tab2About"] = "О нас" -- AI translated
L["Tab3iWR"] = "Настройки iWR" -- AI translated
L["Tab3iWRPromo"] = "iWillRemember"

-- QuickLoot Tab -- AI translated
L["Tab2QuickLoot"] = "Быстрая добыча" -- AI translated
L["QuickLootAddRule"] = "Добавить правило" -- AI translated
L["QuickLootSavedRules"] = "Сохранённые правила" -- AI translated
L["QuickLootItemColumn"] = "Предмет" -- AI translated
L["QuickLootActionColumn"] = "Действие" -- AI translated
L["QuickLootDesc"] = Colors.Gray .. "Введите точное название предмета, вставьте ссылку или перетащите предмет сюда. Правила «Нужно» и «Жадность» подтверждают броски за предметы, привязываемые при получении. Отслеживание ставит галочку iNIF и ждёт выбора группы." .. Colors.Reset -- AI translated
L["QuickLootItemNamePlaceholder"] = "Название предмета или ссылка..." -- AI translated
L["QuickLootBtnNeed"] = "Нужно" -- AI translated
L["QuickLootBtnGreed"] = "Жадность" -- AI translated
L["QuickLootBtnPass"] = "Пропуск" -- AI translated
L["QuickLootBtnToggle"] = "Отслеживать" -- AI translated
L["QuickLootNoRules"] = "Пока нет сохранённых правил." -- AI translated
L["QuickLootRemove"] = "X"
L["QuickLootRemoveRule"] = "Удалить правило" -- AI translated
L["QuickLootAdded"] = "Быстрая добыча: Добавлено %s (%s)" -- AI translated
L["QuickLootRemoved"] = "Быстрая добыча: Удалено %s" -- AI translated
L["QuickLootEmptyName"] = "Быстрая добыча: Пожалуйста, введите название предмета" -- AI translated
L["QuickLootInvalidItemLink"] = "Быстрая добыча: Введите действительную ссылку на предмет." -- AI translated
L["QuickLootAutoRoll"] = "Быстрая добыча: Автобросок %s на %s" -- AI translated
L["QuickLootActionNeed"] = Colors.Red .. "Нужно" .. Colors.Reset -- AI translated
L["QuickLootActionGreed"] = Colors.Green .. "Жадность" .. Colors.Reset -- AI translated
L["QuickLootActionPass"] = Colors.Yellow .. "Пропуск" .. Colors.Reset -- AI translated
L["QuickLootActionToggle"] = Colors.iNIF .. "Отслеживать" .. Colors.Reset -- AI translated
L["QuickLootAutoToggle"] = "Быстрая добыча: Автопереключение чекбокса на %s" -- AI translated

-- Error messages -- AI translated
L["ErroriWRNotFound"] = "Аддон iWR не найден или настройки не инициализированы!" -- AI translated

-- iWR Promo (when NOT installed) -- AI translated
L["IWRPromoDesc"] = Colors.iNIF .. "iWillRemember" .. Colors.Reset .. " — это аддон для персональных заметок об игроках. Отслеживайте друзей, врагов и запоминающиеся встречи. Добавляйте заметки, назначайте типы отношений и делитесь с друзьями.\n\n" .. Colors.Reset .. "Улучшенная рамка цели, предупреждения о группе, интеграция с чатом и многое другое!" -- AI translated
L["IWRPromoLink"] = "Доступно в приложении CurseForge и на curseforge.com/wow/addons/iwillremember" -- AI translated



-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                    Панель меню (ПКМ на миникарте)                              │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["MenuTitle"] = Colors.iNIF .. "Меню iNIF" .. Colors.Reset -- AI translated
L["MenuEnableAddon"] = "Включить аддон" -- AI translated
L["MenuShowNotifications"] = "Показывать уведомления" -- AI translated
L["MenuPartyAnnouncements"] = "Объявления в группу" -- AI translated
L["MenuHideLootFrame"] = "Скрыть окно лута после Жадность+Чекбокс" -- AI translated
L["MenuHideMonitor"] = "Скрыть монитор после Жадность+Чекбокс" -- AI translated
L["MenuDebugMode"] = "Режим отладки" -- AI translated
L["MenuFullSettings"] = "Все настройки" -- AI translated

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                        Ответы слэш-команд                                     │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["SlashNotifications"] = "Уведомления " -- AI translated
L["SlashPartyMessages"] = "Сообщения в группу " -- AI translated
L["SlashRememberState"] = "Запоминание состояния чекбокса " -- AI translated
L["SlashEnabled"] = Colors.Green .. "включено" .. Colors.Reset -- AI translated
L["SlashDisabled"] = Colors.Red .. "выключено" .. Colors.Reset -- AI translated

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                         Справка слэш-команд                                   │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["SlashVersionInfo"] = "%s v%s"
L["SlashCommandsHeader"] = Colors.iNIF .. "Команды:" .. Colors.Reset -- AI translated
L["SlashHelpConfig"] = Colors.Yellow .. "/inif config" .. Colors.Reset .. " - Открыть панель настроек" -- AI translated
L["SlashHelpToggle"] = Colors.Yellow .. "/inif toggle" .. Colors.Reset .. " - Вкл./Выкл. аддон" -- AI translated
L["SlashHelpNotifications"] = Colors.Yellow .. "/inif notifications" .. Colors.Reset .. " - Переключить уведомления в чате" -- AI translated
L["SlashHelpParty"] = Colors.Yellow .. "/inif party" .. Colors.Reset .. " - Переключить объявления в группу/рейд" -- AI translated
L["SlashHelpRemember"] = Colors.Yellow .. "/inif remember" .. Colors.Reset .. " - Переключить запоминание состояния чекбокса" -- AI translated
L["SlashHelpEnchanter"] = Colors.Yellow .. "/inif enchanter" .. Colors.Reset .. " - Переключить Режим зачарователя (Нужно для разборки)" -- AI translated
L["SlashHelpSplit"] = Colors.Yellow .. "/inif split" .. Colors.Reset .. " - Открыть калькулятор раздела материалов" -- AI translated
L["SlashHelpLuck"] = Colors.Yellow .. "/inif tracker" .. Colors.Reset .. " - Открыть трекер бросков" -- AI translated
L["SlashHelpWhatsNew"] = Colors.Yellow .. "/inif new, /inif news" .. Colors.Reset .. " - Открыть список нововведений" -- AI translated
L["SlashHelpNinja"] = Colors.Yellow .. "/inif ninja" .. Colors.Reset .. " - Показать инциденты ниндзя за сессию" -- AI translated
L["SlashHelpQuickLoot"] = Colors.Yellow .. "/inif quickloot" .. Colors.Reset .. " - Открыть вкладку быстрой добычи" -- AI translated
L["SlashHelpDebug"] = Colors.Yellow .. "/inif debug" .. Colors.Reset .. " - Переключить режим отладки" -- AI translated
L["SlashHelpTest"] = Colors.Yellow .. "/inif test" .. Colors.Reset .. " - Показать статус аддона и активные броски" -- AI translated
L["SlashHelpTestComm"] = Colors.Yellow .. "/inif testcomm" .. Colors.Reset .. " - Тест приёма сообщений AceComm (требуется активный отслеживаемый бросок)" -- AI translated

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                        Вывод тестовой команды                                  │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["TestActiveRollsCount"] = "Количество активных бросков: " -- AI translated
L["TestRegisteredEvents"] = "Зарегистрированные события:" -- AI translated
L["TestNoActiveRolls"] = "Нет активных бросков" -- AI translated
L["TestCommHeader"] = Colors.iNIF .. "[iNIF Тест AceComm]" .. Colors.Reset -- AI translated
L["TestCommNotLoaded"] = Colors.Red .. "ОШИБКА: AceComm-3.0 не загружен!" .. Colors.Reset -- AI translated
L["TestCommNoRoll"] = Colors.Yellow .. "Не найден активный отслеживаемый бросок." .. Colors.Reset -- AI translated
L["TestCommInstructions"] = "Для теста: сначала запустите бросок лута и нажмите Жадность+чекбокс" -- AI translated
L["TestDebugTempEnabled"] = Colors.Yellow .. "Режим отладки временно включён для теста" .. Colors.Reset -- AI translated
L["TestCommSimulating"] = "Имитация полученного сообщения от " -- AI translated
L["TestCommMessage"] = "Сообщение: " -- AI translated
L["TestCommSuccess1"] = Colors.Green .. "✓ Сообщение успешно разобрано" .. Colors.Reset -- AI translated
L["TestCommSuccess2"] = Colors.Green .. "✓ Фиктивный игрок отслежен в iNIFGreeds" .. Colors.Reset -- AI translated
L["TestCommTotalUsers"] = "Всего пользователей iNIF: " -- AI translated
L["TestCommIncludingYou"] = " (включая вас)" -- AI translated
L["TestCommGracePeriod"] = "Льготный период истечёт через ~2 секунды, затем автобросок Жадность" -- AI translated
L["TestCommFailed"] = Colors.Red .. "✗ Разбор сообщения НЕ УДАЛСЯ" .. Colors.Reset -- AI translated
L["TestDebugRestored"] = Colors.Yellow .. "Режим отладки восстановлен в выключенный" .. Colors.Reset -- AI translated

-- Test command - Additional strings -- AI translated
L["TestHeader"] = Colors.iNIF .. "[iNIF ТЕСТ]" .. Colors.Reset -- AI translated
L["TestEventAddonLoaded"] = "  - ADDON_LOADED: " -- AI translated
L["TestEventPlayerLogin"] = "  - PLAYER_LOGIN: " -- AI translated
L["TestEventStartLootRoll"] = "  - START_LOOT_ROLL: " -- AI translated
L["TestEventCancelLootRoll"] = "  - CANCEL_LOOT_ROLL: " -- AI translated
L["TestYes"] = Colors.Green .. "ДА" .. Colors.Reset -- AI translated
L["TestNo"] = Colors.Red .. "НЕТ" .. Colors.Reset -- AI translated
L["TestRollInfo"] = "  Бросок #%d: ID=%d, предмет=%s, чекбокс=%s" -- AI translated

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                    Вкладки боковой панели (v0.4.0 переиндексация)             │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["Tab3Enchanter"] = "Зачарователь" -- AI translated
L["Tab4About"] = "О нас" -- AI translated
L["Tab5iWR"] = "Настройки iWR" -- AI translated
L["Tab5iWRPromo"] = "iWillRemember"

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                Панель настроек - Вкладка Зачарователь (v0.4.0)               │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
-- Настройки зачарователя -- AI translated
L["SettingsAnnounceDE"] = "Объявлять о получении предмета для разборки" -- AI translated
L["SettingsAnnounceDEDesc"] = Colors.Gray .. "Отправлять сообщение в группу/рейд при броске Нужно для разборки." .. Colors.Reset -- AI translated
L["SettingsAnnounceResults"] = "Объявлять результаты разборки" -- AI translated
L["SettingsAnnounceResultsDesc"] = Colors.Gray .. "Отправлять результаты разборки (материалы) в чат группы/рейда." .. Colors.Reset -- AI translated

-- История разборки -- AI translated
L["SettingsSectionEnchanterHistory"] = Colors.iNIF .. "История разборки" -- AI translated
L["EnchanterHistoryEmpty"] = Colors.Gray .. "В этой сессии разборок не было." .. Colors.Reset -- AI translated
L["EnchanterClearHistoryButton"] = "Очистить историю" -- AI translated
L["EnchanterHistoryCleared"] = "История разборки очищена." -- AI translated
L["EnchanterSplitButton"] = "Открыть окно раздела" -- AI translated

-- Обнаружение разборки + Раздел (Frames) -- AI translated
L["EnchanterResultPartyMsg"] = "[iNIF]: Разобрано -> %s" -- AI translated
L["EnchanterHistoryItemDE"] = "Разобрано в: " -- AI translated
L["EnchanterSplitTitle"] = "Раздел материалов" -- AI translated
L["EnchanterSplitNoMats"] = "В этой сессии материалов не записано." -- AI translated
L["EnchanterSplitTotal"] = "Всего материалов:" -- AI translated
L["EnchanterSplitPerPlayer"] = "На игрока (%d участников):" -- AI translated

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                      Панель настроек - Обнаружение ниндзя                    │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["SettingsSectionNinjaDetection"] = Colors.iNIF .. "Обнаружение ниндзя" -- AI translated
L["SettingsNinjaDetection"] = "Включить обнаружение ниндзя" -- AI translated
L["SettingsNinjaDetectionDesc"] = Colors.Gray .. "Предупреждать, когда кто-то бросает Нужно на броню, которую не может надеть." .. Colors.Reset -- AI translated
L["SettingsNinjaAnnounce"] = "Объявлять ниндзя в группу/рейд" -- AI translated
L["SettingsNinjaAnnounceDesc"] = Colors.Gray .. "Отправлять предупреждение в чат группы/рейда при обнаружении ниндзя." .. Colors.Reset -- AI translated
L["NinjaDetected"] = Colors.Red .. "НИНДЗЯ: " .. Colors.Reset .. "%s (%s) бросил Нужно на %s — не может надеть %s броню!" -- AI translated
L["NinjaPartyMsg"] = "[iNIF]: Внимание: %s бросил Нужно на %s — этот класс не может надеть %s броню" -- AI translated
L["NinjaNoIncidents"] = "В этой сессии инцидентов ниндзя не зафиксировано." -- AI translated
L["NinjaIncidentsHeader"] = Colors.Red .. "Инциденты ниндзя:" .. Colors.Reset -- AI translated

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                      Панель настроек - Трекер бросков                        │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["SettingsSectionRollTracker"] = Colors.iNIF .. "Трекер бросков" -- AI translated
L["SettingsRollTracker"] = "Включить трекер бросков" -- AI translated
L["SettingsRollTrackerDesc"] = Colors.Gray .. "Включить отслеживание для этого персонажа и сохранять результаты бросков за десять последних прохождений подземелий." .. Colors.Reset -- AI translated
L["RollTrackerShowButton"] = "Открыть трекер бросков" -- AI translated
L["RollTrackerTitle"] = "Трекер бросков" -- AI translated
L["RollTrackerDungeons"] = "Недавние подземелья" -- AI translated
L["RollTrackerNoDungeons"] = "Подземелья появятся здесь после входа в них." -- AI translated
L["RollTrackerOtherLoot"] = "Другая добыча" -- AI translated
L["RollTrackerThisSession"] = "Текущая сессия" -- AI translated
L["RollTrackerInProgress"] = "В процессе" -- AI translated
L["RollTrackerEmpty"] = "Броски ещё не записаны." -- AI translated
L["RollTrackerPlayer"] = "Игрок" -- AI translated
L["RollTrackerNeed"] = "Нужно" -- AI translated
L["RollTrackerGreed"] = "Не откажусь" -- AI translated
L["RollTrackerPass"] = "Пас" -- AI translated
L["RollTooltipEmpty"] = "Пока никто не выбрал этот вариант." -- AI translated
L["RollTooltipIdentical"] = "Выбор игроков для этого экземпляра неизвестен." -- AI translated
L["RollShareButton"] = "В чат" -- AI translated
L["RollShareHint"] = "Выберите, куда отправить ссылку на предмет и сведения о броске." -- AI translated
L["RollShareWinner"] = "%s выигрывает %s" -- AI translated
L["RollShareCounts"] = "Нужно %d / Не откажусь %d / Пас %d" -- AI translated
L["RollShareNoItem"] = "Для этого броска нет ссылки на предмет." -- AI translated
L["RollShareNoRoom"] = "Ссылка на предмет слишком длинная для чата." -- AI translated
L["RollReportLink"] = "В чат" -- AI translated
L["RollReportDestination"] = "Канал чата" -- AI translated
L["RollReportInstance"] = "Подземелье" -- AI translated
L["RollReportSay"] = "Сказать" -- AI translated
L["RollReportWhisper"] = "Личное сообщение" -- AI translated
L["RollReportRecipient"] = "Введите имя персонажа" -- AI translated
L["RollReportPreview"] = "Предпросмотр отчёта" -- AI translated
L["RollReportSend"] = "Отправить отчёт" -- AI translated
L["RollReportCopy"] = "Выделить текст" -- AI translated
L["RollReportCopyHint"] = "Нажмите Ctrl+C, чтобы скопировать выделенный отчёт." -- AI translated
L["RollReportDestinationGone"] = "Этот канал больше недоступен. Выберите другой." -- AI translated
L["RollReportSendFailed"] = "Чат прервал отправку после %d строк. Остальные строки можно скопировать из предпросмотра." -- AI translated
L["RollReportWhisperProgress"] = "Отправка отчёта шёпотом (%d из %d строк)." -- AI translated
L["RollReportWhisperUnconfirmed"] = "Отправка шёпотом остановилась. Подтверждено строк: %d. Остальные строки можно скопировать из предпросмотра." -- AI translated
L["RollReportPlayerLine"] = "Броски %d / Среднее %s / Победы %d" -- AI translated
L["RollReportHighlightLine"] = "Макс. %d / Мин. %d · 100 ×%d / 1 ×%d" -- AI translated
L["RollTrackerChoices"] = "Ответы" -- AI translated
L["RollTrackerDice"] = "Броски" -- AI translated
L["RollTrackerAverage"] = "Среднее" -- AI translated
L["RollTrackerWins"] = "Побед" -- AI translated
L["RollTrackerGroupTotal"] = "Итого по группе" -- AI translated
L["RollTrackerAllDungeons"] = "Все подземелья" -- AI translated
L["RollTrackerSavedRuns"] = "Всего прохождений: %d" -- AI translated
L["RollTrackerMergePrevious"] = "Объединить с предыдущим" -- AI translated
L["RollTrackerMerge"] = "Объединить" -- AI translated
L["RollTrackerMergeConfirm"] = "Объединить эти прохождения?\n%s\n%s\nДобыча, выбор и статистика бросков будут объединены." -- AI translated
L["RollTrackerMergePartyMismatch"] = "Имена участников группы в этих прохождениях различаются. Всё равно объединить?" -- AI translated
L["RollTrackerMergePartyUnknown"] = "Не удалось проверить полный состав групп. Всё равно объединить?" -- AI translated
L["RollTrackerPlayers"] = "Игроки" -- AI translated
L["RollTrackerHighlights"] = "Рекорды" -- AI translated
L["RollTrackerHighest"] = "Лучший бросок" -- AI translated
L["RollTrackerLowest"] = "Худший бросок" -- AI translated
L["RollTrackerHundreds"] = "Выпало 100" -- AI translated
L["RollTrackerOnes"] = "Выпала 1" -- AI translated
L["RollTrackerTied"] = "%s +%d" -- AI translated
L["RollTrackerDistribution"] = "Распределение бросков" -- AI translated
L["RollTrackerNoHighlights"] = "Рекорды появятся после следующего записанного броска." -- AI translated
L["RollTrackerHighlightCoverage"] = "Учтено бросков: %d из %d." -- AI translated
L["RollTrackerLootWon"] = "Выигранная добыча" -- AI translated
L["RollTrackerWinner"] = "Победитель" -- AI translated
L["RollTrackerRollType"] = "Тип броска" -- AI translated
L["RollTrackerNoWinners"] = "Победители ещё не записаны." -- AI translated
L["WhatsNewOpen"] = "Что нового" -- AI translated
L["WhatsNewTitle"] = "Что нового в iNeedIfYouNeed v%s" -- AI translated
L["WhatsNewIntro"] = "Быстрая добыча и отслеживание подземелий" -- AI translated
L["WhatsNewQuickLootTitle"] = "Исправления быстрой добычи" -- AI translated
L["WhatsNewQuickLoot"] = "Завершённые автоматические броски удаляются из очереди, а при неудачном автоматическом выборе можно бросить вручную." -- AI translated
L["WhatsNewDungeonReturnTitle"] = "Продолжение прохождения подземелья" -- AI translated
L["WhatsNewDungeonReturn"] = "Возвращение в то же подземелье после смерти с той же группой продолжает сохранённое прохождение. Раздельные записи можно объединить с предупреждением при различиях или неполных данных о группе." -- AI translated
L["WhatsNewCharacterTrackerTitle"] = "Отслеживание по персонажам" -- AI translated
L["WhatsNewCharacterTracker"] = "Включайте отслеживание бросков отдельно для каждого персонажа. Сохранённые прохождения доступны соответствующему персонажу." -- AI translated
L["WhatsNewDismiss"] = "Понятно" -- AI translated

-- ╭────────────────────────────────────────────────────────────────────────────────╮
-- │                              Вывод в чат                                      │
-- ╰────────────────────────────────────────────────────────────────────────────────╯
L["SectionChatOutput"] = "Вывод в чат" -- AI translated
L["ChatFrameAlwaysOn"] = "(всегда включён)" -- AI translated
