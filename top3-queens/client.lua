local config = require 'top3-queens.config'

local appearance = exports.appearance
local localpeds = exports.localpeds

local playerState = LocalPlayer.state

local isLoaded = playerState.isLoaded

---@class Top3Gang
---@field label string
---@field color string

---@class Top3Entry
---@field label string
---@field userId integer
---@field username string
---@field value integer
---@field coords vector4
---@field model string
---@field appearance? table
---@field gang? Top3GangResolved
---@field nameText string
---@field valueText string
---@field checkCoords vector3
---@field nameCoords vector3
---@field valueCoords vector3

---@class GangColorRgb
---@field r number
---@field g number
---@field b number
---@field a number

---@class Top3GangResolved
---@field label string
---@field color GangColorRgb

---@type Top3Entry[]
local top3Entries = {}

---@type number
local TEXT_SIZE = 0.1
---@type number
local LINE_HEIGHT = 0.28
---@type number
local ABOVE_PED_Z = 2.5

---@type string
local FONT_FILE_NAME = 'Designer'
---@type number
local DEFAULT_FONT = 4 --exports.fonts:GetFontId(FONT_FILE_NAME)

---@param fileName string
---@param fontId number
AddEventHandler('fonts:fileRegistered', function(fileName, fontId)
    if fileName ~= FONT_FILE_NAME then
        return
    end

    -- DEFAULT_FONT = fontId
end)

---@param coords vector3
---@param size number
---@return number
local function worldTextScale(coords, size)
    local camCoord = GetFinalRenderedCamCoord()
    local distance = #(camCoord - coords)
    local fov = (1 / GetGameplayCamFov()) * 100
    return size * (1 / distance) * 25 * fov
end

---@param hex string?
---@return number r, number g, number b
local function gangColorToRgb(hex)
    if type(hex) ~= 'string' or hex == '' then
        return 255, 255, 255
    end

    local s = hex:gsub('^#', ''):gsub('%s+', ''):upper()
    if s == '' then
        return 255, 255, 255
    end

    if #s == 3 and s:match('^%x%x%x$') then
        s = string.rep(s:sub(1, 1), 2) .. string.rep(s:sub(2, 2), 2) .. string.rep(s:sub(3, 3), 2)
    end

    if #s ~= 6 or not s:match('^%x%x%x%x%x%x$') then
        return 255, 255, 255
    end

    local r = tonumber(s:sub(1, 2), 16) or 255
    local g = tonumber(s:sub(3, 4), 16) or 255
    local b = tonumber(s:sub(5, 6), 16) or 255
    return r, g, b
end

---@param gang Top3Gang?
---@return Top3GangResolved?
local function resolveGang(gang)
    if not gang or not gang.label or gang.label == '' then
        return nil
    end

    local r, g, b = gangColorToRgb(gang.color or '#FFFFFF')

    return {
        label = gang.label,
        color = { r = r, g = g, b = b, a = 255 },
    }
end

---@param font integer
---@param textScale number
local function applyWorldTextFontScale(font, textScale)
    SetTextFont(font)
    SetTextProportional(false)
    SetTextScale(textScale, textScale)
end

---@param text string
---@param font integer
---@param textScale number
---@return number
local function measureTextWidth(text, font, textScale)
    applyWorldTextFontScale(font, textScale)
    SetTextCentre(false)
    BeginTextCommandGetWidth('STRING')
    AddTextComponentSubstringPlayerName(text)

    return EndTextCommandGetWidth(true)
end

---@param coords vector3
---@param text string
---@param size number
---@param font? number
---@param color? GangColorRgb
local function drawText(coords, text, size, font, color)
    font = font or DEFAULT_FONT
    local textScale = worldTextScale(coords, size)

    applyWorldTextFontScale(font, textScale)
    SetTextCentre(true)
    SetTextOutline()

    if color then
        SetTextColour(color.r, color.g, color.b, color.a)
    else
        SetTextColour(255, 255, 255, 255)
    end

    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(text)

    SetDrawOrigin(coords.x, coords.y, coords.z, 0)
    EndTextCommandDisplayText(0.0, 0.0)
    ClearDrawOrigin()
end

---@param coords vector3
---@param nameText string
---@param gang? Top3GangResolved
---@param size number
---@param font? number
local function drawTextUserAndGang(coords, nameText, gang, size, font)
    font = font or DEFAULT_FONT

    if not gang then
        drawText(coords, nameText, size, font)
        return
    end

    local textScale = worldTextScale(coords, size)

    local wWhite = measureTextWidth(nameText, font, textScale)
    local wGang = measureTextWidth(gang.label, font, textScale)
    local totalW = wWhite + wGang
    local x = -totalW * 0.5

    SetDrawOrigin(coords.x, coords.y, coords.z, 0)

    applyWorldTextFontScale(font, textScale)
    SetTextCentre(false)
    SetTextOutline()
    SetTextColour(255, 255, 255, 255)
    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(nameText)
    EndTextCommandDisplayText(x, 0.0)

    applyWorldTextFontScale(font, textScale)
    SetTextCentre(false)
    SetTextOutline()

    local c = gang.color
    SetTextColour(c.r, c.g, c.b, c.a)

    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(gang.label)
    EndTextCommandDisplayText(x + wWhite, 0.0)

    ClearDrawOrigin()
end

AddStateBagChangeHandler('isLoaded', ('player:%s'):format(cache.serverId), function(_, _, value)
    isLoaded = value
end)

---@param data { players: { userId: integer, username: string, value: integer, model: string, appearance?: table, gang?: Top3Gang }[] }[]
RegisterNetEvent('misc:getQueensPodiumPeds', function(data)
    for i = 1, #data do
        local group = data[i]
        local cfg = config[i]

        if not cfg then
            goto skip
        end

        if not group or not group.players then
            goto skip
        end

        for j = 1, #group.players do
            local player = group.players[j]
            local coords = cfg.coords[j]

            if coords then
                localpeds:CreatePedPoint({
                    model = player.model,
                    coords = coords,
                    renderDistance = 150,
                    onSpawn = function(entity)
                        if player.appearance then
                            appearance:setPedAppearance(entity, player.appearance)
                        end
                    end,
                })

                local gang = resolveGang(player.gang)
                local baseZ = coords.z + ABOVE_PED_Z

                ---@type Top3Entry
                local entry = {
                    label = cfg.label,
                    userId = player.userId,
                    username = player.username,
                    value = player.value,
                    coords = coords,
                    model = player.model,
                    appearance = player.appearance,
                    gang = gang,
                    nameText = gang and ('#%d | %s | '):format(player.userId, player.username)
                        or ('#%d | %s'):format(player.userId, player.username),
                    valueText = ('%s: %s'):format(cfg.label, lib.math.groupdigits(player.value, ',')),
                    checkCoords = coords.xyz,
                    nameCoords = vec3(coords.x, coords.y, baseZ),
                    valueCoords = vec3(coords.x, coords.y, baseZ - LINE_HEIGHT),
                }

                top3Entries[#top3Entries + 1] = entry
            end
        end

        ::skip::
    end
end)

CreateThread(function()
    while true do
        local sleep = 500

        if isLoaded then
            local playerCoords = GetEntityCoords(cache.ped)

            for i = 1, #top3Entries do
                local entry = top3Entries[i]

                if #(playerCoords - entry.checkCoords) < 10.0 then
                    sleep = 0

                    drawTextUserAndGang(entry.nameCoords, entry.nameText, entry.gang, TEXT_SIZE)
                    drawText(entry.valueCoords, entry.valueText, TEXT_SIZE)
                end
            end
        end

        Wait(sleep)
    end
end)

CreateThread(function()
    while not GlobalState.top3QueensLoaded do
        Wait(100)
    end

    TriggerServerEvent('misc:server:getQueensPodiumPeds')
end)
