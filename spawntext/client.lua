local config = require 'spawntext.config'

local playerState = LocalPlayer.state

local isLoaded = playerState.isLoaded

AddStateBagChangeHandler('isLoaded', ('player:%s'):format(cache.serverId), function(_, _, value)
    isLoaded = value
end)

---@type number
local LINE_HEIGHT = 0.28

---@class SpawnTextSection
---@field checkCoords vector3
---@field size number
---@field lines string[]
---@field lineCoords vector3[]

---@type SpawnTextSection[]
local sections = {}

for i = 1, #config do
    local section = config[i]

    ---@type vector3[]
    local lineCoords = {}

    for l = 1, #section.lines do
        lineCoords[l] = vec3(section.coords.x, section.coords.y, section.coords.z - ((l - 1) * LINE_HEIGHT))
    end

    sections[i] = {
        checkCoords = section.coords.xyz,
        size = section.size,
        lines = section.lines,
        lineCoords = lineCoords,
    }
end

---@param coords vector3
---@param text string
---@param size number
---@param font? number
local function drawText(coords, text, size, font)
    font = font or 4

    local onScreen, x, y = World3dToScreen2d(coords.x, coords.y, coords.z)
    if not onScreen then
        return
    end

    local camCoord = GetFinalRenderedCamCoord()
    local distance = #(camCoord - coords)
    distance = math.max(distance, 0.001) -- avoid division by 0

    local fov = (1 / GetGameplayCamFov()) * 100
    local scale = (1 / distance) * 25 * fov

    local finalScale = size * scale
    if not finalScale or finalScale ~= finalScale then
        return
    end

    SetTextScale(finalScale, finalScale)
    SetTextFont(font)
    SetTextCentre(true)
    SetTextOutline()
    SetTextColour(255, 255, 255, 255)

    SetTextEntry('STRING')
    AddTextComponentString(text)
    DrawText(x, y)
end

CreateThread(function()
    while true do
        local sleep = 500

        if isLoaded then
            local coords = GetEntityCoords(cache.ped)

            for i = 1, #sections do
                local section = sections[i]

                if #(coords - section.checkCoords) < 30.0 then
                    sleep = 0

                    for l = 1, #section.lines do
                        drawText(section.lineCoords[l], section.lines[l], section.size)
                    end
                end
            end
        end

        Wait(sleep)
    end
end)
