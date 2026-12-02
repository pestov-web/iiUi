local callback, locale
GetLocale = function() return locale end
Enum = { TooltipDataType = { Item = 1 } }
TooltipDataProcessor = { AddTooltipPostCall = function(kind, handler)
    assert(kind == Enum.TooltipDataType.Item)
    callback = handler
end }
local ns = { Register = function(id, init)
    assert(id == "rufix")
    init()
end }
local function loadModule()
    assert(loadfile("iiUi/Modules/snt_rufix/tooltip.lua"))("iiUi", ns)
end

locale = "enUS"
loadModule()
assert(not callback)
locale = "ruRU"
loadModule()

local function line(text)
    return { GetText = function(self) return self.text end, SetText = function(self, value) self.text = value end, text = text }
end
GameTooltip = { GetName = function() return "TestItem" end, NumLines = function() return 5 end }
TestItemTextLeft1 = line("Уникальный меч")
TestItemTextLeft2 = line("Уникальный использующийся")
TestItemTextLeft3 = line("Сила: +21")
TestItemTextLeft4 = line("Увеличения рейтинга меткости на +5")
TestItemTextLeft5 = line("Урон")
issecretvalue = function(value) return value == "Урон" end
callback(GameTooltip)
assert(TestItemTextLeft1.text == "Уникальный меч")
assert(TestItemTextLeft2.text == "Unique use")
assert(TestItemTextLeft3.text == "+21 Strength")
assert(TestItemTextLeft4.text == "Hit +5")
assert(TestItemTextLeft5.text == "Урон")
