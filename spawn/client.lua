-- Faster running inside the lobby. Position based (not only spawn:onEnter), so restarting
-- this resource while players are already standing in the lobby does not drop the boost.
local MOVE_RATE = 1.5
local RADIUS = 64.0 -- same as the 'spawn' location radius in core/data/locations.lua

CreateThread(function()
    while true do
        local origin = Sanctuary and Sanctuary.origin
        if origin and #(GetEntityCoords(cache.ped) - origin) < RADIUS then
            SetPedMoveRateOverride(cache.ped, MOVE_RATE)
            Wait(0)
        else
            Wait(500)
        end
    end
end)
