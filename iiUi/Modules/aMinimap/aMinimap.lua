local _, modules = ...
modules.Register("minimap", function(...)
    local border = CreateFrame("Frame", nil, Minimap)
    border:SetAllPoints()

    local defaults = { thickness = 2, opacity = 1, r = 0, g = 0, b = 0, classColor = false }
    local edges = {}

    local function bounded(value, minimum, maximum, fallback)
        if type(value) ~= "number" or value ~= value then return fallback end
        return math.max(minimum, math.min(maximum, value))
    end

    iiUiMinimapDB = type(iiUiMinimapDB) == "table" and iiUiMinimapDB or {}
    local config = iiUiMinimapDB
    config.thickness = math.floor(bounded(config.thickness, 1, 10, defaults.thickness) + 0.5)
    for _, key in ipairs({ "opacity", "r", "g", "b" }) do
        config[key] = bounded(config[key], 0, 1, defaults[key])
    end
    config.classColor = config.classColor == true

    local function addEdge(point, relativePoint, vertical)
        local edge = border:CreateTexture(nil, "OVERLAY")
        edge:SetPoint(point)
        edge:SetPoint(relativePoint)
        edges[#edges + 1] = { texture = edge, vertical = vertical }
    end

    addEdge("TOPLEFT", "TOPRIGHT", false)
    addEdge("BOTTOMLEFT", "BOTTOMRIGHT", false)
    addEdge("TOPLEFT", "BOTTOMLEFT", true)
    addEdge("TOPRIGHT", "BOTTOMRIGHT", true)

    local function updateBorder()
        local class = select(2, UnitClass("player"))
        local color = config.classColor and RAID_CLASS_COLORS[class]
        local r, g, b = config.r, config.g, config.b
        if color then r, g, b = color.r, color.g, color.b end

        border:SetAlpha(config.opacity)
        for _, edge in ipairs(edges) do
            edge.texture:SetColorTexture(r, g, b, 1)
            if edge.vertical then
                edge.texture:SetWidth(config.thickness)
            else
                edge.texture:SetHeight(config.thickness)
            end
        end
    end

    local function applyShape()
        Minimap:SetMaskTexture([[Interface\Buttons\WHITE8X8]])
        MinimapCompassTexture:Hide()
        MinimapCompassTextureUnderlay:Hide()
    end

    -- Forever обновляет маску и оформление при переключении вращения карты.
    hooksecurefunc(MinimapCluster, "UpdateMinimapConfig", applyShape)
    applyShape()
    updateBorder()

    -- Эту функцию используют библиотеки кнопок сторонних аддонов.
    function GetMinimapShape()
        return "SQUARE"
    end

    local cluster = MinimapCluster
    cluster.Selection:ClearAllPoints()
    cluster.Selection:SetAllPoints(Minimap)
    local tracking = cluster.Tracking.Button

    -- Переносим штатную позицию карты. Пользовательский якорь Edit Mode оставляем.
    local function placeDefaultMinimap()
        if InCombatLockdown() or not cluster:IsInDefaultPosition() then return end
        local left, top = Minimap:GetLeft(), Minimap:GetTop()
        local clusterLeft, clusterTop = cluster:GetLeft(), cluster:GetTop()
        if not (left and top and clusterLeft and clusterTop) then return end

        -- Позиционируем видимый квадрат с учётом внутренних отступов Blizzard.
        local scale = cluster:GetEffectiveScale()
        local mapScale = Minimap:GetEffectiveScale()
        local inset = 25 * UIParent:GetEffectiveScale()
        local x = (inset - (left * mapScale - clusterLeft * scale)) / scale
        local y = (-inset - (top * mapScale - clusterTop * scale)) / scale
        cluster:ClearAllPoints()
        cluster:SetPoint("TOPLEFT", UIParent, "TOPLEFT", x, y)
    end
    hooksecurefunc(cluster, "ApplySystemAnchor", placeDefaultMinimap)
    hooksecurefunc(cluster, "SetHeaderUnderneath", placeDefaultMinimap)
    hooksecurefunc(cluster, "UpdateMinimapConfig", placeDefaultMinimap)
    placeDefaultMinimap()

    local shortcutLabels = {
        CharacterMicroButton = CHARACTER_BUTTON or "Персонаж",
        ProfessionMicroButton = PROFESSIONS_BUTTON or "Профессии",
        SpellbookMicroButton = SPELLBOOK_ABILITIES_BUTTON or "Книга заклинаний",
        TalentMicroButton = TALENTS_BUTTON or "Таланты",
        LegacyMicroButton = LEGACY_BUTTON or "Наследие",
        QuestLogMicroButton = QUESTLOG_BUTTON or "Задания",
        HousingMicroButton = HOUSING_MICRO_BUTTON or "Жильё",
        GuildMicroButton = GUILD_AND_COMMUNITIES or GUILD or "Гильдия",
        LFDMicroButton = DUNGEONS_BUTTON or "Поиск группы",
        CollectionsMicroButton = COLLECTIONS or "Коллекции",
        EJMicroButton = ENCOUNTER_JOURNAL or "Путеводитель",
        HelpMicroButton = HELP_BUTTON or "Поддержка",
        StoreMicroButton = BLIZZARD_STORE or "Магазин",
        MainMenuMicroButton = MAINMENU_BUTTON or "Меню игры",
    }

    local function openShortcuts()
        MenuUtil.CreateContextMenu(Minimap, function(_, root)
            -- Берём порядок и ограничения из микроменю Camelot.
            for _, info in ipairs(MicroMenu:GenerateButtonInfos()) do
                local button = info.button
                local name = button:GetName()
                local label = shortcutLabels[name]
                local restricted = (info.gameRule and C_GameRules.IsGameRuleActive(info.gameRule))
                    or (info.callback and info.callback())
                if label and not restricted then
                    local entry = root:CreateButton(label, function()
                        if not button:IsEnabled() then return end
                        if name == "MainMenuMicroButton" then
                            -- Штатный клик кнопки меню требует, чтобы курсор был над ней.
                            ToggleGameMenu()
                        else
                            button:Click()
                        end
                    end)
                    entry:SetEnabled(button:IsEnabled())
                end
            end

            root:CreateButton(FRIENDS or "Друзья", function() ToggleFriendsFrame(1) end)
            root:CreateButton(CALENDAR or "Календарь", function() ToggleCalendar() end)
            if C_PvP.IsMatchComplete() or (C_PvP.IsMatchActive()
                and (not C_PvP.IsMatchConsideredArena() or C_PvP.IsSoloShuffle())) then
                root:CreateButton("Таблица PvP", function() TogglePVPScoreboardOrResults() end)
            end
        end)
    end

    Minimap:SetScript("OnMouseUp", function(self, mouseButton)
        if mouseButton == "MiddleButton" then
            if cluster.Tracking:IsShown() then
                tracking:SetMenuOpen(not tracking:IsMenuOpen())
            end
        elseif mouseButton == "RightButton" then
            openShortcuts()
        elseif mouseButton == "LeftButton" then
            local x, y = GetCursorPosition()
            local centerX, centerY = self:GetCenter()
            local scale = self:GetEffectiveScale()
            x, y = x / scale - centerX, y / scale - centerY
            if math.abs(x) <= self:GetWidth() / 2 and math.abs(y) <= self:GetHeight() / 2 then
                self:PingLocation(x, y)
            end
        end
    end)

    MinimapZoneText:SetParent(Minimap)
    MinimapZoneText:ClearAllPoints()
    MinimapZoneText:SetPoint("BOTTOMLEFT", Minimap, "BOTTOMLEFT", 7, 5)
    MinimapZoneText:SetPoint("BOTTOMRIGHT", Minimap, "BOTTOMRIGHT", -7, 5)
    MinimapZoneText:SetJustifyH("CENTER")
    cluster.ZoneTextButton:SetAlpha(0)
    cluster.ZoneTextButton:EnableMouse(false)

    local zoneHover = CreateFrame("Button", nil, Minimap)
    zoneHover:SetAllPoints(MinimapZoneText)
    zoneHover:SetScript("OnEnter", function(self)
        if C_GameRules.IsGameRuleActive(Enum.GameRule.WorldMapDisabled) then return end
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        local pvpType, _, factionName = C_PvP.GetZonePVPInfo()
        Minimap_SetTooltip(pvpType, factionName)
        GameTooltip:AddLine(cluster.ZoneTextButton.tooltipText)
        GameTooltip:Show()
    end)
    zoneHover:SetScript("OnLeave", function(self)
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end)
    zoneHover:SetScript("OnClick", function()
        if not C_GameRules.IsGameRuleActive(Enum.GameRule.WorldMapDisabled) then ToggleWorldMap() end
    end)

    local dayNight
    if cluster.DielFrame then
        cluster.DielFrame:SetAlpha(0)
        local indicator = CreateFrame("Frame", nil, cluster)
        indicator.ignoreInLayout = true
        indicator:SetSize(16, 16)
        indicator:SetFrameLevel(Minimap:GetFrameLevel() + 5)
        local icon = indicator:CreateTexture(nil, "ARTWORK")
        icon:SetAllPoints()
        local function updateDayNight(isDayTime)
            icon:SetTexture(isDayTime and [[Interface\AddOns\iiUi\Media\aMinimap\sun.tga]]
                or [[Interface\AddOns\iiUi\Media\aMinimap\moon.tga]])
        end
        indicator:RegisterEvent("DIEL_CYCLE_CHANGED")
        indicator:SetScript("OnEvent", function(_, _, isDayTime) updateDayNight(isDayTime) end)
        updateDayNight(C_DateAndTime.IsDayTime())
        dayNight = indicator
    end

    local function anchorHeader()
        AddonCompartmentFrame:ClearAllPoints()
        AddonCompartmentFrame:SetPoint("TOPRIGHT", Minimap, "TOPRIGHT", -3, -3)
        AddonCompartmentFrame:SetFrameLevel(Minimap:GetFrameLevel() + 5)

        local trackingFrame = cluster.Tracking
        trackingFrame:ClearAllPoints()
        trackingFrame:SetPoint("TOPRIGHT", Minimap, "TOPRIGHT", -31, -5)
        trackingFrame:SetFrameLevel(Minimap:GetFrameLevel() + 5)

        if dayNight then
            dayNight:ClearAllPoints()
            dayNight:SetPoint("TOPRIGHT", Minimap, "TOPRIGHT", -54, -6)
        end
    end
    hooksecurefunc(cluster, "SetHeaderUnderneath", anchorHeader)
    anchorHeader()

    local hiddenButtons = {}
    local function hideAddonButtons()
        for _, button in ipairs({ Minimap:GetChildren() }) do
            local name = button:GetName()
            if name and button:IsObjectType("Button") and not hiddenButtons[button] then
                local _, addon = issecurevariable(_G, name)
                if name:match("^LibDBIcon10_") or (type(addon) == "string" and not addon:match("^Blizzard_") and C_AddOns.DoesAddOnExist(addon)) then
                    hiddenButtons[button] = true
                    button:Hide()
                    button:HookScript("OnShow", function(self) self:Hide() end)
                end
            end
        end
    end
    if config.hideAddonButtons == true then
        local iconEvents = CreateFrame("Frame")
        iconEvents:RegisterEvent("ADDON_LOADED")
        iconEvents:RegisterEvent("PLAYER_ENTERING_WORLD")
        iconEvents:SetScript("OnEvent", function() C_Timer.After(0, hideAddonButtons) end)
        hideAddonButtons()
    end

    -- Показываем кнопку календаря, пока штатный индикатор сообщает о приглашении.
    local function updateCalendarButton()
        local show = GameTimeCalendarInvitesTexture:IsShown()
        GameTimeFrame:SetAlpha(show and 1 or 0)
        GameTimeFrame:EnableMouse(show)
    end
    hooksecurefunc(GameTimeCalendarInvitesTexture, "Show", updateCalendarButton)
    hooksecurefunc(GameTimeCalendarInvitesTexture, "Hide", updateCalendarButton)
    updateCalendarButton()
    if cluster.InstanceDifficulty then
        cluster.InstanceDifficulty:SetAlpha(0)
        cluster.InstanceDifficulty:EnableMouse(false)
    end

    -- В Forever одна кнопка обслуживает очереди. Переносим только её штатную позицию.
    if QueueStatusButton and QueueStatusButton.UpdateDefaultAnchor then
        local function anchorQueue(button)
            if button:IsInDefaultPosition() then
                button:ClearAllPoints()
                button:SetPoint("TOPLEFT", Minimap, "TOPLEFT", 2, -2)
                QueueStatusFrame:UpdatePosition(FrameUtil.GetScreenQuadrant(button), true)
            end
        end
        hooksecurefunc(QueueStatusButton, "UpdateDefaultAnchor", anchorQueue)
    end

    local indicator = cluster.IndicatorFrame
    local mail = indicator.MailFrame
    local mailLabel = mail:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    local font = GameFontNormal:GetFont()
    mailLabel:SetFont(font, 14, "OUTLINE")
    mailLabel:SetPoint("CENTER")
    mailLabel:SetText("Почта")
    local classColor = RAID_CLASS_COLORS[select(2, UnitClass("player"))]
    if classColor then
        mailLabel:SetTextColor(classColor.r, classColor.g, classColor.b)
    end
    mail.MailIcon:SetAlpha(0)

    -- Клиент управляет видимостью и подсказкой почты, а раскладка меняет её якорь.
    local function anchorMail()
        mail:ClearAllPoints()
        mail:SetPoint("TOP", Minimap, "TOP", 0, -2)
        mail:SetSize(mailLabel:GetStringWidth() + 8, 20)
    end
    hooksecurefunc(indicator, "Layout", anchorMail)
    anchorMail()
    mail:HookScript("OnShow", function() mailLabel:Show() end)
    mail:HookScript("OnMouseUp", function(_, mouseButton)
        if mouseButton == "LeftButton" then
            mailLabel:SetShown(not mailLabel:IsShown())
        end
    end)

    local panel = CreateFrame("Frame")
    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("iiUi — миникарта")

    local function button(text, width, x, y, callback)
        local control = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        control:SetSize(width, 24)
        control:SetPoint("TOPLEFT", x, y)
        control:SetText(text)
        control:SetScript("OnClick", callback)
        return control
    end

    local function stepper(label, key, y, step, minimum, maximum, format)
        local caption = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
        caption:SetPoint("TOPLEFT", 16, y - 5)
        caption:SetText(label)
        local value = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
        value:SetPoint("TOPLEFT", 260, y - 5)
        local minus, plus
        local function refresh()
            value:SetFormattedText(format, config[key] * (key == "opacity" and 100 or 1))
            minus:SetEnabled(config[key] > minimum)
            plus:SetEnabled(config[key] < maximum)
        end
        local function change(delta)
            config[key] = bounded(math.floor((config[key] + delta) / step + 0.5) * step,
                minimum, maximum, defaults[key])
            updateBorder()
            refresh()
        end
        minus = button("−", 30, 222, y, function() change(-step) end)
        plus = button("+", 30, 306, y, function() change(step) end)
        return refresh
    end

    local refreshThickness = stepper("Толщина рамки", "thickness", -52, 1, 1, 10, "%d")
    local refreshOpacity = stepper("Непрозрачность", "opacity", -86, 0.05, 0, 1, "%.0f%%")
    local classColor = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
    classColor:SetPoint("TOPLEFT", 12, -120)
    local classLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    classLabel:SetPoint("LEFT", classColor, "RIGHT", 2, 0)
    classLabel:SetText("Цвет класса персонажа")

    local hideButtons = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
    hideButtons:SetPoint("TOPLEFT", 12, -228)
    local hideButtonsLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    hideButtonsLabel:SetPoint("LEFT", hideButtons, "RIGHT", 2, 0)
    hideButtonsLabel:SetText("Скрывать кнопки аддонов после /reload")
    hideButtons:SetScript("OnClick", function(self)
        config.hideAddonButtons = self:GetChecked() == true
    end)

    local colorButton = button("Выбрать цвет", 160, 16, -158, function()
        ColorPickerFrame:SetupColorPickerAndShow({
            r = config.r, g = config.g, b = config.b,
            swatchFunc = function()
                config.r, config.g, config.b = ColorPickerFrame:GetColorRGB()
                updateBorder()
            end,
            cancelFunc = function(previous)
                config.r, config.g, config.b = previous.r, previous.g, previous.b
                updateBorder()
            end,
        })
    end)

    local function refreshPanel()
        refreshThickness()
        refreshOpacity()
        classColor:SetChecked(config.classColor)
        hideButtons:SetChecked(config.hideAddonButtons == true)
        colorButton:SetEnabled(not config.classColor)
    end

    classColor:SetScript("OnClick", function(self)
        config.classColor = self:GetChecked() == true
        updateBorder()
        refreshPanel()
    end)
    button("Сбросить рамку", 160, 16, -194, function()
        for key, value in pairs(defaults) do config[key] = value end
        updateBorder()
        refreshPanel()
    end)
    panel:SetScript("OnShow", refreshPanel)

    local category = Settings.RegisterCanvasLayoutCategory(panel, "iiUi — миникарта")
    Settings.RegisterAddOnCategory(category)
    SLASH_IIUI_MINIMAP1 = "/amm"
    SLASH_IIUI_MINIMAP2 = "/aminimap"
    SlashCmdList.IIUI_MINIMAP = function()
        Settings.OpenToCategory(category:GetID())
    end

end)
