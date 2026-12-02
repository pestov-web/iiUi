local addonName, ns = ...
local modules = {
    { id = "filter", label = "iiFilter — эффекты по центру (требуется oUF)" },
    { id = "unitframes", label = "Рамки персонажей (oUF)" },
    { id = "minimap", label = "Квадратная миникарта" },
    { id = "stats", label = "Задержка, FPS и координаты (LynStats)" },
    { id = "automation", label = "Автоматизация и масштаб (aSettings)" },
    { id = "rufix", label = "Сокращения в подсказках предметов (snt_rufix, ruRU)" },
}
local initializers = {}

function ns.Register(id, initialize)
    local list = initializers[id] or {}
    initializers[id] = list
    list[#list + 1] = initialize
end

local function initializeSettings()
    if type(iiUiDB) ~= "table" then iiUiDB = {} end
    if type(iiUiDB.modules) ~= "table" then iiUiDB.modules = {} end
    if type(iiUiCharacterDB) ~= "table" then iiUiCharacterDB = {} end
    if type(iiUiStatsDB) ~= "table" then iiUiStatsDB = {} end
    if iiUiDB.UIScale == nil and (iiUiCharacterDB.UIScale == true or type(iiUiDB.previousUIScale) == "table") then
        iiUiDB.UIScale = true
    end
end

local function createMenu()
    local category = Settings.RegisterVerticalLayoutCategory("Immolate Impruved UI")
    ns.SettingsCategory = category
    ns.ModuleSettings = {}
    for _, module in ipairs(modules) do
        local id = module.id
        local setting = Settings.RegisterProxySetting(category, "iiUi_MODULE_" .. id,
            Settings.VarType.Boolean, module.label, true,
            function() return iiUiDB.modules[id] ~= false end,
            function(value) iiUiDB.modules[id] = value end)
        Settings.CreateCheckbox(category, setting, "Изменение вступит в силу после /reload.")
        ns.ModuleSettings[#ns.ModuleSettings + 1] = { label = module.label, setting = setting }
    end
    Settings.RegisterAddOnCategory(category)
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:SetScript("OnEvent", function(self, _, loadedAddon)
    if loadedAddon ~= addonName then return end
    self:UnregisterEvent("ADDON_LOADED")
    initializeSettings()
    createMenu()

    -- Запускаем модули после загрузки SavedVariables, до PLAYER_LOGIN.
    for _, module in ipairs(modules) do
        if iiUiDB.modules[module.id] ~= false then
            for _, initialize in ipairs(initializers[module.id] or {}) do
                local ok, err = pcall(initialize, addonName, ns)
                if not ok then
                    geterrorhandler()("iiUi / " .. module.id .. ": " .. tostring(err))
                    break
                end
            end
        end
    end
end)
