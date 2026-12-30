local function pistolWhipLoop()
    CreateThread(function()
        local sleep
        while cache.weapon do
            sleep = 500
            if IsPedArmed(cache.ped, 6) then
                sleep = 0
                DisableControlAction(1, 140, true)
                DisableControlAction(1, 141, true)
                DisableControlAction(1, 142, true)
            end

            Wait(sleep)
        end
    end)
end

lib.onCache('weapon', function(weapon)
    Wait(5)
    if not weapon then
        return
    end
    pistolWhipLoop()
end)

AddEventHandler('populationPedCreating', function(x, y, z)
    Wait(500) -- Give the entity some time to be created
    local _, handle = GetClosestPed(x, y, z, 1.0, false, false, false, false, 0) -- Get the entity handle
    SetPedDropsWeaponsWhenDead(handle, false)
end)
