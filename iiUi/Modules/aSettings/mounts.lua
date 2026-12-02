local _, modules = ...
modules.Register("automation", function(...)
    local function usableMount(selection)
        if type(selection) == "number" and selection > 0 then
            if C_MountJournal.GetMountUsabilityByID(selection, true) then return selection end
        elseif type(selection) == "string" and selection ~= "" then
            for _, id in ipairs(C_MountJournal.GetMountIDs()) do
                if C_MountJournal.GetMountInfoByID(id) == selection
                    and C_MountJournal.GetMountUsabilityByID(id, true) then
                    return id
                end
            end
        end
    end

    -- Аргумент макроса: локализованное имя наземного транспорта или ID из журнала.
    function Mountz(groundMount)
        if InCombatLockdown() then return end
        if IsMounted() then
            Dismount()
            return
        end
        if CanExitVehicle() then
            VehicleExit()
            return
        end

        local mountID = usableMount(groundMount)
        if mountID then
            C_MountJournal.SummonByID(mountID)
        end
    end

end)
