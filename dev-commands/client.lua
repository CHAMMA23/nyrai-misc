local env = require '@core.modules.env'

if env.getEnv() == 'production' then
    return
end

RegisterNetEvent('misc:openSkinMenu', function()
    exports.appearance:startPlayerCustomization(function(data)
        print(json.encode(data))
    end, {
        ped = true,
        headBlend = true,
        faceFeatures = true,
        headOverlays = true,
        components = true,
        props = true,
        allowExit = true,
        tattoos = false,
    })
end)
