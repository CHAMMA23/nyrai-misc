-- TMF lobby gates. Positions are the centres of the streamed portal curtains
-- (tmf_pawb_bq / tmf_gtsxhy in [assets]/tmf_lobby); angle is the GTA heading facing out
-- of the plaza. BATTLE ROYALE and WASTELAND gates have no game mode and stay inactive.
SanctuaryLayout = {
    gates = {
        { id = 'rifle1', label = 'RIFLE FFA 1', action = 'mode', mode = 'rifle_ffa', pos = vector3(-6150.31000, -5200.84000, 934.05000), angle = 270.0, pad = vector3(-6162.31000, -5200.84000, 934.06200), forward = vector3(1.000000, -0.000000, 0.0) },
        { id = 'rifle2', label = 'RIFLE FFA 2', action = 'mode', mode = 'rifle_ffa', pos = vector3(-6149.24000, -5212.33000, 934.05000), angle = 270.0, pad = vector3(-6161.24000, -5212.33000, 934.06200), forward = vector3(1.000000, -0.000000, 0.0) },
        { id = 'gungame', label = 'GUN GAME', action = 'mode', mode = 'gungame', pos = vector3(-6159.82237, -5238.49318, 934.05000), angle = 224.0, pad = vector3(-6168.15827, -5229.86111, 934.06200), forward = vector3(0.694658, -0.719340, 0.0) },
        { id = 'training', label = 'SHOOTING & SCENES', action = 'training', mode = nil, pos = vector3(-6168.39237, -5246.43318, 934.05000), angle = 224.0, pad = vector3(-6176.72827, -5237.80111, 934.06200), forward = vector3(0.694658, -0.719340, 0.0) },
        { id = 'cars', label = 'CAR FIGHTS', action = 'mode', mode = 'car_fights_ffa', pos = vector3(-6194.67000, -5258.55000, 934.05000), angle = 180.0, pad = vector3(-6194.67000, -5246.55000, 934.06200), forward = vector3(-0.000000, -1.000000, 0.0) },
        { id = 'mosin', label = 'MOSIN FFA', action = 'mode', mode = 'mosin_ffa', pos = vector3(-6206.69000, -5258.30000, 934.05000), angle = 180.0, pad = vector3(-6206.69000, -5246.30000, 934.06200), forward = vector3(-0.000000, -1.000000, 0.0) },
        { id = 'pistol1', label = 'PISTOLS FFA 1', action = 'mode', mode = 'pistol_ffa', pos = vector3(-6232.03318, -5245.63763, 934.05000), angle = 134.0, pad = vector3(-6223.40111, -5237.30173, 934.06200), forward = vector3(-0.719340, -0.694658, 0.0) },
        { id = 'pistol2', label = 'PISTOLS FFA 2', action = 'mode', mode = 'pistol_ffa', pos = vector3(-6240.60318, -5236.59763, 934.05000), angle = 134.0, pad = vector3(-6231.97111, -5228.26173, 934.06200), forward = vector3(-0.719340, -0.694658, 0.0) },
        { id = 'wingman1', label = 'HOPOUTS PISTOLS FFA 1', action = 'mode', mode = 'wingman_ffa', pos = vector3(-6251.83000, -5212.32000, 934.05000), angle = 90.0, pad = vector3(-6239.83000, -5212.32000, 934.06200), forward = vector3(-1.000000, 0.000000, 0.0) },
        { id = 'wingman2', label = 'HOPOUTS PISTOLS FFA 2', action = 'mode', mode = 'wingman_ffa', pos = vector3(-6251.60000, -5200.33000, 934.05000), angle = 90.0, pad = vector3(-6239.60000, -5200.33000, 934.06200), forward = vector3(-1.000000, 0.000000, 0.0) },
        { id = 'ranked', label = 'RANKED', action = 'ranked', mode = nil, pos = vector3(-6200.33000, -5154.03000, 933.88000), angle = 0.0, halfWidth = 8.2, pad = vector3(-6200.33000, -5166.03000, 933.89200), forward = vector3(0.000000, 1.000000, 0.0) },
    },
    -- Red jump pads at the top of the four ramps off the centre platform (tmf_ihqaez2).
    -- pad = pad centre (top surface), pos = where the airborne assist stops (~8 m before the gates).
    pads = {
        { id = 'pad_n', pad = vector3(-6200.47, -5198.23, 935.14), angle = 0.0, forward = vector3(0.0, 1.0, 0.0), pos = vector3(-6200.47, -5162.0, 934.1) },
        { id = 'pad_e', pad = vector3(-6192.09, -5206.61, 935.12), angle = 270.0, forward = vector3(1.0, 0.0, 0.0), pos = vector3(-6158.3, -5206.61, 934.1) },
        { id = 'pad_s', pad = vector3(-6200.47, -5214.77, 935.14), angle = 180.0, forward = vector3(0.0, -1.0, 0.0), pos = vector3(-6200.47, -5250.4, 934.1) },
        { id = 'pad_w', pad = vector3(-6208.63, -5206.61, 935.15), angle = 90.0, forward = vector3(-1.0, 0.0, 0.0), pos = vector3(-6243.7, -5206.61, 934.1) },
    },
}
