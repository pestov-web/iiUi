local _, modules = ...
modules.Register("rufix", function(...)
    if GetLocale() ~= "ruRU" then return end

    local unloc =
       {
       ["Сила"]          =  "Strength",
       ["Ловкость"]      =  "Agility",
       ["Выносливость"]  =  "Stamina",
       ["Интеллект"]     =  "Intellect",
       ["Дух"]           =  "Spirit",
       }

    local replace =
       {
        --[[ BoP, BoE etc ]]
       ["Становится персональным при надевании"] = "Bind on equip",
       ["Становится персональным при получении"] = "Bind on pickup",
       ["Становится персональным при поднятии"] = "Bind on pickup",
       ["Персональный предмет"] = "Soulbound",
       ["Уникальный использующийся"] = "Unique use",
       ["Уникальный"] = "Unique",
        --[[ PvP ]]
       ["Рейтинг устойчивости"] = "Resilience",
       ["к рейтингу устойчивости"] = "Resilience",
       ["проникающей способности заклинаний на"] = "Penetration",
       ["гладиатора"] = "А",
       ["свирепого гладиатора"] = "blue А5",
       ["злобного гладиатора"] = "epic А5",
       ["смертоносного гладиатора"] = "А5.5",
        --[[ Enchants ]]
       ["Небольшое увеличение скорости"]="+Speed",
       ["Ледопроходец"]="12 Crit + 12 Hit",
       ["Боевое исступление"]="AP + 400 proc",
       ["ко всем характеристикам"]="All stats",
       ["к здоровью"]="Health",
        --[[ Stats ]]
       ["к силе заклинаний"] = "Spellpower",
       ["Увеличивает силу заклинаний на "] = "Spellpower +",
       ["лечению"] = "Healing",
       ["Увеличение исцеляющих эффектов на"] = "Healing +",
       ["к урону от заклинаний"] = "Spelldamage",
       ["урона от всех магических заклинаний и эффектов на"] = "Spelldamage +",
       ["Увеличение урона и целительного действия магических заклинаний и эффектов не более чем"] = "Spelldamage + Healing",
       ["маны каждые 5 секунд"] = "Mp5",
       ["ед. маны раз в 5 секунд"] = "Mp5",
       ["к силе"] = "Strength",
       ["к ловкости"] = "Agility",
       ["к выносливости"] = "Stamina",
       ["к интеллекту"] = "Intellect",
       ["к духу"] = "Spirit",
       ["к броне"] = "Armor",
       ["к силе атаки"] = "AP",
       ["Сила атаки увеличена на"] = "AP +",
       ["Увеличивает силу атаки на"] = "AP +",
       ["к рейтингу критического удара"] = "Crit",
       ["Рейтинг критического удара"] = "Crit",
       ["Увеличение вероятности нанесения критического урона на "] = "Crit +",
       ["к критическому удару в дальнем бою"] = "Ranged crit",
       ["Увеличивает рейтинг пробивания брони на"] = "Armor ignore",
       ["Повышает рейтинг пробивания брони на"] = "Armor ignore",
       ["Рейтинг скорости боя"] = "Haste",
       ["к рейтингу скорости боя"] = "Haste",
       ["Рейтинг скорости"] = "Haste",
       ["к рейтингу скорости"] = "Haste",
       ["к рейтингу меткости"] = "Hit",
       ["Увеличения рейтинга меткости на +"] = "Hit +",
       ["Рейтинг меткости"] = "Hit",
       ["Рейтинг мастерства"] = "Expertise",
       ["к рейтингу мастерства"] = "Expertise",
       ["Рейтинг защиты"] = "Defence",
       ["к рейтингу защиты"] = "Defence",
       ["к защите"] = "Defence",
       ["Рейтинг парирования"] = "Parry",
       ["к рейтингу парирования"] = "Parry",
       ["Рейтинг уклонения"] = "Dodge",
       ["к рейтингу уклонения"] = "Dodge",
       ["к рейтингу блока"] = "Block rating",
       ["Рейтинг блокирования щитом"] = "Block rating",
       ["Блокирование"] = "Block value",
       ["к блокированию"] = "Block value",
       ["к показателю блока щитом"] = "Block value",
       ["к показателю блокирования щита"] = "Block value",
       ["Увеличение показателя блока щитом на"] = "Block value",
       ["Увеличивает показатель блокирования вашего щита на"] = "Block value",
        --[[ Misc. ]]
       ["Требуется"] = "Need",
       ["Требуется уровень:"] = "Level:",
       ["Броня"] =  "Armor",
       ["Прочность"] = "Durability",
       ["Если на персонаже:"] = "Equip:",
       ["Восполнение "]="+",
       ["Увеличение на"] = "+",
       ["Урон"] = "Damage",
       ["Скорость"] = "Speed",
       ["единицы урона в секунду"] = "DPS",
       ["Одноручное"] = "One hand",
       ["Двуручное"] = "Two hand",
       ["Для оружия дальнего боя"] = "Ranged",
       ["Правая рука"] = "Main Hand",
       ["Левая рука"] = "Off Hand",
       ["заклинания"] = "Spell",
       ["Использование"] = "Use",
       ["Добавляет"] = "Adds",
       ["ед. урона в секунду"] = "DPS",
       ["Восстановление"] = "CD",
       ["<Изготовитель: "] = "",
       ["Комплект:"] = "Set:",
        --[[ Gems ]]
       ["<Нажмите Shift и щелкните правой кнопкой мыши, чтобы инкрустировать предмет.>"]=  "Gems",
       ["Требуется хотя бы"] = "Need",
       [" камня "] = " ",
       [" камень "] = " ",
       ["Красное гнездо"] = "|cffFF4040Red|r",
       ["красного цвета"] = "|cffFF4040Red gem|r",
       ["Синее гнездо"] = "|cff6060ffBlue|r",
       ["синего цвета"] = "|cff6060ffBlue gem|r",
       ["Зеленое гнездо"] = "|cff40ff40Green|r",
       ["Желтое гнездо"] = "|cffffff40Yellow|r",
       ["желтого цвета"] = "|cffffff40Yellow gem|r",
       ["При соответствии цвета"] = "Gem bonus",
       ["и увеличение показателя брони от носимой экипировки на 2"] = "and Armor +2",
       ["и небольшое увеличение скорости бега"] = "+ Speed",
       ["и снижение угрозы на 2"] = "and threat -2",
       ["к критическому урону"] = "Crit damage",
        --[[ Resists ]]
       [" к сопротивлению магии льда"] = "|cff6666ff frost resist|r",
       [" к сопротивлению магии огня"] = "|cffFF7F50 fire resist|r",
       [" к сопротивлению огню"] = "|cffFF4040 fire resist|r",
       [" к сопротивлению темной магии"] = "|cffBF5FFF shadow resist|r",
       [" к сопротивлению тайной магии"] = "|cffC6E2FF arcane resist|r",
       [" к сопротивлению силам природы"] = "|cff00CD66 nature resist|r",

       --[""] = "",
    }

    local phrases = {}
    for phrase, replacement in pairs(replace) do
        local pattern = phrase:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1")
        phrases[#phrases + 1] = { phrase = phrase, replacement = replacement, pattern = pattern }
    end
    table.sort(phrases, function(a, b)
        if #a.phrase == #b.phrase then return a.phrase < b.phrase end
        return #a.phrase > #b.phrase
    end)

    local function do_text(text)
        local name, sign, value = text:match("^(.+): ([+-])(%d+)$")
        if name and unloc[name] then return sign .. value .. " " .. unloc[name] end
        for _, entry in ipairs(phrases) do
            text = text:gsub(entry.pattern, entry.replacement)
        end
        return text
    end

    local function translateLine(line)
        if not line then return end

        local text = line:GetText()
        if (issecretvalue and issecretvalue(text)) or type(text) ~= "string" then
            return
        end

        local translated = do_text(text)
        if translated ~= text then
            line:SetText(translated)
        end
    end

    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip)
        if tooltip ~= GameTooltip and tooltip ~= ItemRefTooltip
            and tooltip ~= ShoppingTooltip1 and tooltip ~= ShoppingTooltip2 then
            return
        end

        local name = tooltip:GetName()
        if not name then return end
        -- The first line holds the item name.
        for i = 2, tooltip:NumLines() do
            translateLine(_G[name.."TextLeft"..i])
            translateLine(_G[name.."TextRight"..i])
            translateLine(_G[name.."Text"..i])
        end
    end)

end)
