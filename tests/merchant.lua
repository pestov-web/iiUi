local handleEvent, noticeText
function CreateFrame()
    return {
        SetPoint = function() end,
        SetSize = function() end,
        SetFrameStrata = function() end,
        CreateFontString = function()
            return {
                SetPoint = function() end,
                SetTextColor = function() end,
                SetText = function(_, value) noticeText = value end,
            }
        end,
        Show = function() end,
        RegisterEvent = function() end,
        SetScript = function(_, _, callback) handleEvent = callback end,
    }
end

iiUiCharacterDB = { AutoRepair = true, SellGreyCrap = true }
CanMerchantRepair = function() return true end
GetRepairAllCost = function() return 0, false end
RepairAllItems = function() error("Целую экипировку ремонтировать не нужно") end
BACKPACK_CONTAINER, NUM_BAG_SLOTS = 0, 1
Enum = { ItemQuality = { Poor = 0 } }

local items = {
    { quality = 0, hasNoValue = false },
    { quality = 0, hasNoValue = true },
    { quality = 0, hasNoValue = false, isLocked = true },
    { quality = 1, hasNoValue = false },
}
local sold = {}
C_Container = {
    GetContainerNumSlots = function(bag) return bag == 1 and 5 or 0 end,
    GetContainerItemInfo = function(_, slot) return items[slot] end,
    UseContainerItem = function(bag, slot) sold[#sold + 1] = bag .. ":" .. slot end,
}

local ns = {}
function ns.Register(_, initialize) initialize("iiUi", ns) end
assert(loadfile("iiUi/Modules/aSettings/automation.lua"))("iiUi", ns)
handleEvent(nil, "MERCHANT_SHOW")
assert(#sold == 1 and sold[1] == "1:1", "Продаётся только доступный серый предмет с ценой")

iiUiCharacterDB.SellGreyCrap = false
handleEvent(nil, "MERCHANT_SHOW")
assert(#sold == 1, "При отключённой опции продажи нет")

local payments = {}
GetRepairAllCost = function() return 1156, true end
GetMoney = function() return 1200 end
RepairAllItems = function(useGuildBank) payments[#payments + 1] = useGuildBank end
C_CurrencyInfo = {
    GetCoinTextureString = function(amount)
        assert(amount == 1156)
        return "[coins]"
    end,
}
C_Timer = { NewTimer = function() return { Cancel = function() end } end }

handleEvent(nil, "MERCHANT_SHOW")
assert(#payments == 1 and payments[1] == false)
assert(noticeText == "Запрошен ремонт: [coins]")

iiUiCharacterDB.UseGuildBank = true
IsInGuild = function() return true end
CanGuildBankRepair = function() return true end
GetGuildBankWithdrawMoney = function() return -1 end
GetGuildBankMoney = function() return 1200 end
handleEvent(nil, "MERCHANT_SHOW")
assert(#payments == 2 and payments[2] == true)
assert(noticeText == "Запрошен ремонт за счёт гильдии: [coins]")
