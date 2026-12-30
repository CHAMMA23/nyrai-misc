local hudComponents = {
    1, --WANTED_STARS
    3, --CASH
    4, --MP_CASH
    6, --VEHICLE_NAME
    7, --AREA_NAME
    8, --VEHICLE_CLASS
    9, --STREET_NAME
    13, --CASH_CHANGE
}

CreateThread(function()
    -- FREEMODE is the native weapon-wheel selection accent.
    ReplaceHudColourWithRgba(116, 49, 199, 44, 255)
    while true do
        DisplayAmmoThisFrame(false)
        for i = 1, #hudComponents do
            HideHudComponentThisFrame(hudComponents[i])
        end

        Wait(0)
    end
end)
