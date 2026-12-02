local _, ns = ...

local templates = {
    PRIEST = { { 139, "Renew" }, { 2061, "FlashHeal" }, { 17, "Shield" }, { 2060, "Heal" } },
    DRUID = { { 774, "Rejuv" }, { 8936, "Regrowth" }, { 33763, "Lifebloom" }, { 18562, "Swiftmend" } },
    PALADIN = { { 19750, "FlashLight" }, { 635, "HolyLight" }, { 20473, "HolyShock" } },
    SHAMAN = { { 331, "HealingWave" }, { 8004, "HealingSurge" }, { 1064, "ChainHeal" }, { 61295, "Riptide" } },
    MONK = { { 116670, "Vivify" }, { 115151, "RenewingMist" }, { 124682, "EnvelopMist" } },
    EVOKER = { { 361469, "LivingFlame" }, { 355913, "EmeraldBloss" }, { 364343, "Echo" } },
}

local function createForCharacter(name, spellName)
    if InCombatLockdown() then
        print("iiUi: добавь макрос после выхода из боя.")
        return
    end

    local accountCount, characterCount = GetNumMacros()
    local limits = Constants.MacroConsts
    for index = 1, accountCount do
        if GetMacroInfo(index) == name then
            print("iiUi: макрос «" .. name .. "» уже есть на аккаунте.")
            return
        end
    end
    for index = limits.MAX_ACCOUNT_MACROS + 1, limits.MAX_ACCOUNT_MACROS + characterCount do
        if GetMacroInfo(index) == name then
            print("iiUi: макрос «" .. name .. "» уже есть у персонажа.")
            return
        end
    end
    if characterCount >= limits.MAX_CHARACTER_MACROS then
        print("iiUi: освободи место во вкладке макросов персонажа.")
        return
    end

    local body = "#showtooltip\n/cast [@mouseover,help,nodead][help,nodead][@player] " .. spellName
    local ok, index = pcall(CreateMacro, name, 134400, body, true)
    if ok and type(index) == "number" and index > limits.MAX_ACCOUNT_MACROS then
        print("iiUi: макрос «" .. name .. "» добавлен во вкладку персонажа в /macro.")
    else
        print("iiUi: клиент не создал макрос «" .. name .. "».")
    end
end

function ns.OpenHealingMacros(owner)
    local _, class = UnitClass("player")
    MenuUtil.CreateContextMenu(owner, function(_, root)
        local count = 0
        for _, template in ipairs(templates[class] or {}) do
            local spellName = C_Spell.GetSpellName(template[1])
            if spellName then
                local name = "ii " .. template[2]
                root:CreateButton(spellName, function() createForCharacter(name, spellName) end)
                count = count + 1
            end
        end
        if count == 0 then
            root:CreateTitle("Для этого класса нет шаблонов лечения")
        end
    end)
end
