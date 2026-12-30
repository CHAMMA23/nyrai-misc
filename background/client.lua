-- Single blocking area prevents needing to have the game scan a bunch of o(n) arrays of individual blocks.
AddScenarioBlockingArea(-8192.0, -8192.0, -1024.0, 8192.0, 8192.0, 1024.0, false, true, true, true)

-- From testing, this saves roughly 50 MB of usage at spawn and 180 MB at vinewood.
-- Tested by checking /strmem after running a /str_requestFlush at each location (multiple times).
SetReducePedModelBudget(true)
SetReduceVehicleModelBudget(true)
SetPedPopulationBudget(0)
SetVehiclePopulationBudget(0)

-- Disable various parts of the game that poll to create ambient AI.
SetGarbageTrucks(false)
SetCreateRandomCops(false)
SetCreateRandomCopsNotOnScenarios(false)
SetCreateRandomCopsOnScenarios(false)
SetRandomEventFlag(false)

-- Disable ambient background audio for the map (such as car horns, etc).
StartAudioScene('CHARACTER_CHANGE_IN_SKY_SCENE')
SetAudioFlag('PoliceScannerDisabled', true)
DistantCopCarSirens(false)

-- Prevent rending fake vehicles in the distance as we don't use ambient AI.
SetFarDrawVehicles(false)

-- This clears any vehicles that may have existed before we started applying the blocks.
RemoveVehiclesFromGeneratorsInArea(-8192.0, -8192.0, -1024.0, 8192.0, 8192.0, 0)

CreateThread(function()
    while true do
        Wait(0)
        WaterOverrideSetStrength(1.0) --test if this even needs to be called in a loop
    end
end)
