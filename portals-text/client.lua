local config = require 'portals-text.config'

local playerState = LocalPlayer.state

local isLoaded = playerState.isLoaded
local portalCounts = GlobalState.gamemodePortalCounts or {}

---@type table<string, string>
local portalTexts = {}

---@type vector3[]
local sectionCheckCoords = {}

for i = 1, #config do
    sectionCheckCoords[i] = config[i].coords.xyz
end

AddStateBagChangeHandler('isLoaded', ('player:%s'):format(cache.serverId), function(_, _, value)
    isLoaded = value
end)

---@param entry number|{ playerCount: number, playerLimit?: number }
---@return string
local function formatPortalCountText(entry)
    local count, limit

    if type(entry) == 'table' then
        count = entry.playerCount or 0
        limit = entry.playerLimit
    else
        count = entry or 0
        limit = nil
    end

    if limit then
        return ('%d/%d~n~Players'):format(count, limit)
    end

    return ('%d~n~Players'):format(count)
end

local function rebuildPortalTexts()
    for i = 1, #config do
        local section = config[i]
        portalTexts[section.instance] = formatPortalCountText(portalCounts[section.instance] or 0)
    end
end

rebuildPortalTexts()

AddStateBagChangeHandler('gamemodePortalCounts', 'global', function(_, _, value)
    portalCounts = value or {}
    rebuildPortalTexts()
end)

---@param coords vector3
---@param text string
---@param size number
---@param font? number
local function drawText(coords, text, size, font)
    font = font or 4

    local camCoord = GetFinalRenderedCamCoord()
    local distance = #(camCoord - coords)
    local fov = (1 / GetGameplayCamFov()) * 100
    local scale = (1 / distance) * 25 * fov

    SetTextScale(size * scale, size * scale)
    SetTextFont(font)
    SetTextCentre(true)
    SetTextOutline()
    SetTextColour(255, 255, 255, 255)

    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(text)

    SetDrawOrigin(coords.x, coords.y, coords.z, 0)
    EndTextCommandDisplayText(0.0, 0.0)
    ClearDrawOrigin()
end

CreateThread(function()
    while true do
        local sleep = 500

        if isLoaded then
            local playerCoords = GetEntityCoords(cache.ped)

            for i = 1, #config do
                local section = config[i]

                if #(playerCoords - sectionCheckCoords[i]) < 10.0 then
                    sleep = 0

                    drawText(section.coords, portalTexts[section.instance], section.size)
                end
            end
        end

        Wait(sleep)
    end
end)
