-- NYRA-I podium leaderboards: top 3 per mode (and per group for the queens podiums).
local top3Config = require 'top3.config'
local top3QueensConfig = require 'top3-queens.config'

local REFRESH_MS = 10 * 60000
local COLUMNS = { wins = 'wins', kills = 'kills', elo = 'elo', headshots = 'headshots' }

local cache = { top3 = {}, queens = {} }

local function decode(raw)
    if not raw or raw == '' then return nil end
    local ok, value = pcall(json.decode, raw)
    return ok and type(value) == 'table' and value or nil
end

local function hasGroup(meta, group)
    for _, name in ipairs(meta and type(meta.groups) == 'table' and meta.groups or {}) do
        if name == group then return true end
    end
    return false
end

local function topFor(category)
    local column = COLUMNS[category.column] or 'wins'
    -- Group-restricted boards look further down the list, then filter by group.
    local limit = category.group and 200 or 3
    local rows = MySQL.query.await(([[
        SELECT u.id, u.username, u.appearance, u.metadata, s.%s AS value, g.label AS gang_label, g.tag AS gang_tag, g.color AS gang_color
        FROM mode_stats s
        JOIN users u ON u.identifier = s.identifier
        LEFT JOIN gang_members gm ON gm.identifier = s.identifier
        LEFT JOIN gangs g ON g.id = gm.gang_id
        WHERE s.mode = ? AND s.%s > 0
        ORDER BY s.%s DESC, s.updated_at ASC LIMIT %d
    ]]):format(column, column, column, limit), { category.category }) or {}

    local players = {}
    for _, row in ipairs(rows) do
        local meta = decode(row.metadata)
        if not category.group or hasGroup(meta, category.group) then
            local appearance = decode(row.appearance)
            players[#players + 1] = {
                userId = row.id, username = row.username or 'Player', value = tonumber(row.value) or 0,
                model = appearance and appearance.model or 'mp_m_freemode_01', appearance = appearance,
                gang = (row.gang_label or row.gang_tag) and { label = row.gang_tag or row.gang_label, color = row.gang_color } or nil,
            }
            if #players >= 3 then break end
        end
    end
    return { players = players }
end

local function build(list)
    local result = {}
    for i, category in ipairs(list) do result[i] = topFor(category) end
    return result
end

local function refresh()
    cache.top3 = build(top3Config)
    cache.queens = build(top3QueensConfig)
    GlobalState.top3Loaded = true
    GlobalState.top3QueensLoaded = true
end

RegisterNetEvent('misc:server:getPodiumPeds', function()
    TriggerClientEvent('misc:getPodiumPeds', source, cache.top3)
end)

RegisterNetEvent('misc:server:getQueensPodiumPeds', function()
    TriggerClientEvent('misc:getQueensPodiumPeds', source, cache.queens)
end)

lib.callback.register('misc:server:getTop3', function() return cache.top3 end)
lib.callback.register('misc:server:getTop3Queens', function() return cache.queens end)

CreateThread(function()
    Wait(5000) -- let core create the schema first
    while true do
        local ok, err = pcall(refresh)
        if not ok then
            print(('^1[misc] podium refresh failed: %s^7'):format(err))
            GlobalState.top3Loaded, GlobalState.top3QueensLoaded = true, true
        end
        -- Clients request the podiums once when they load (the client does not rebuild peds).
        Wait(REFRESH_MS)
    end
end)
