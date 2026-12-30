local config = require 'peds.config'

local localpeds = exports.localpeds

Citizen.CreateThread(function()
    for i = 1, #config do
        localpeds:CreatePedPoint(config[i])
    end
end)
