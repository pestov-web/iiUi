local _, modules = ...
modules.Register("automation", function(...)
    local addonName, addon = ...
    local function slash(key, aliases, callback)
        key = "IIUI_" .. key
        for index, alias in ipairs(aliases) do
            _G["SLASH_" .. key .. index] = alias
        end
        SlashCmdList[key] = callback
    end

    local function focusedFrame()
        local frames = GetMouseFoci()
        return frames and frames[1]
    end

    slash("FRAME", {"/gn", "/frame"}, function()
        local frame = focusedFrame()
        print(frame and frame:GetName() or "(unnamed frame)")
    end)
    slash("PARENT", {"/gp", "/parent"}, function()
        local frame = focusedFrame()
        local parent = frame and frame:GetParent()
        print(parent and parent:GetName() or "(unnamed parent)")
    end)
    slash("RELOAD", {"/rl", "/кд", "/пи"}, ReloadUI)
    slash("READY", {"/rc", "/кс", "/рч", "/пг"}, DoReadyCheck)
    slash("HELP", {"/ticket", "/gm", "/гм"}, function()
        if ToggleHelpFrame then ToggleHelpFrame() end
    end)
    slash("DISABLE", {"/dis"}, function(name)
        name = strtrim(name)
        if name ~= "" then C_AddOns.DisableAddOn(name) end
    end)
    slash("ENABLE", {"/en"}, function(name)
        name = strtrim(name)
        if name ~= "" then C_AddOns.EnableAddOn(name) end
    end)

    -- Панель использует те же настройки персонажа, что и команды чата.
    local category = Settings.RegisterVerticalLayoutCategory("aSettings")
    local options = {
        {"UIScale", "Automatic UI scale (account-wide)"},
        {"AutoRepair", "Repair equipment at merchants"},
        {"UseGuildBank", "Use guild funds for repairs when available"},
        {"SellGreyCrap", "Sell poor-quality items at merchants"},
        {"AutoGreedOnGreen", "Roll greed on uncommon items"},
        {"DeclineDuels", "Decline duel requests"},
        {"AcceptInvites", "Accept invites from friends and guildmates"},
        {"AutoRez", "Release spirit in battlegrounds"},
        {"NoErrors", "Hide UI error messages"},
    }
    for _, option in ipairs(options) do
        local key, label = option[1], option[2]
        local config = key == "UIScale" and iiUiDB or iiUiCharacterDB
        local setting = Settings.RegisterProxySetting(category, addonName .. "_" .. key,
            Settings.VarType.Boolean, label, false,
            function() return config[key] == true end,
            function(value)
                config[key] = value
                if key == "UIScale" then addon.applyScale() end
                if key == "NoErrors" then addon.updateErrors() end
            end)
        Settings.CreateCheckbox(category, setting)
    end
    Settings.RegisterAddOnCategory(category)
    slash("SETTINGS", {"/asettings", "/aset"}, function()
        Settings.OpenToCategory(category:GetID())
    end)

end)
