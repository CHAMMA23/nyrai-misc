-- Gameplay only. Geometry, collision, lights and animation are native streamed assets.
local cfg, layout, geo = Sanctuary, SanctuaryLayout, SanctuaryMath
local insidePads, nextBoost, assist, launch = {}, 0, nil, nil
local portalVisits, previousPosition, previousPed = {}, nil, nil

function SanctuaryCanInteract()
    local ped = PlayerPedId()
    local state = LocalPlayer.state
    return state.isLoaded == true
        and not state.isDead
        and not state.inGame
        and not state.inMatch
        and not IsEntityDead(ped)
        and not IsPedInAnyVehicle(ped, false)
        and #(GetEntityCoords(ped) - cfg.origin) < cfg.radius
end

local function canMove(ped, allowAir)
    return SanctuaryCanInteract()
        and not IsNuiFocused()
        and not IsPauseMenuActive()
        and not IsEntityPositionFrozen(ped)
        and not IsPedRagdoll(ped)
        and (allowAir or (not IsPedFalling(ped) and not IsEntityInAir(ped)))
        and not IsPedSwimming(ped)
end

CreateThread(function()
    while true do
        local active = #(GetEntityCoords(PlayerPedId()) - cfg.origin) < cfg.radius
        if not active then
            assist, launch, insidePads = nil, nil, {}
            portalVisits, previousPosition, previousPed = {}, nil, nil
            Wait(cfg.idleWaitMs)
        else
            local ped, now = PlayerPedId(), GetGameTimer()
            local pos, velocity = GetEntityCoords(ped), GetEntityVelocity(ped)
            if previousPed ~= ped then
                previousPosition, assist, launch = nil, nil, nil
                portalVisits, insidePads = {}, {}
            end
            local eligible = canMove(ped)
            local portalEligible = canMove(ped, true)
            local entered
            -- Jump pads are separate from the gates (pad, angle, forward, pos = assist stop point).
            for _, pad in ipairs(layout.pads or {}) do
                local inside = geo.inPad(pos, pad, cfg.boost)
                local along = velocity.x * pad.forward.x + velocity.y * pad.forward.y
                if
                    cfg.boost.enabled
                    and eligible
                    and (not cfg.boost.outwardOnly or along > 0)
                    and geo.canBoost(along, inside, insidePads[pad.id], now, nextBoost)
                then
                    nextBoost = now + cfg.boost.cooldownMs
                    assist = nil
                    launch = {
                        gate = pad,
                        ped = ped,
                        readyAt = now + cfg.boost.takeoffDelayMs,
                        deadline = now + cfg.boost.takeoffTimeoutMs,
                        direction = along > 0 and 1 or -1,
                    }
                    -- Start a real jump so ground locomotion cannot swallow the impulse.
                    TaskJump(ped, false, false, false)
                end
                insidePads[pad.id] = inside
            end
            for _, gate in ipairs(layout.gates) do
                local touching = geo.atPortal(pos, gate, cfg.portals)
                local crossing = geo.portalEntered(pos, previousPosition, gate, cfg.portals)
                if portalVisits[gate.id] then
                    if geo.outsidePortal(pos, gate, cfg.portals) then
                        portalVisits[gate.id] = nil
                    end
                elseif touching or crossing then
                    -- Consume ineligible visits too: closing a menu or respawning in
                    -- the curtain must not cause a delayed automatic activation.
                    portalVisits[gate.id] = true
                    if portalEligible and crossing then
                        entered = gate
                    end
                end
            end
            if launch then
                local pending = launch
                if
                    ped ~= pending.ped
                    or not canMove(ped, true)
                    or not geo.canAssist(
                        pos,
                        pending.gate,
                        cfg.boost,
                        now,
                        pending.deadline,
                        pending.direction
                    )
                then
                    launch = nil
                elseif now >= pending.readyAt and IsEntityInAir(ped) then
                    local g = pending.gate
                    SetEntityVelocity(
                        ped,
                        g.forward.x * cfg.boost.speed * pending.direction,
                        g.forward.y * cfg.boost.speed * pending.direction,
                        cfg.boost.lift
                    )
                    assist = {
                        gate = g,
                        ped = ped,
                        deadline = now + cfg.boost.durationMs,
                        direction = pending.direction,
                    }
                    launch = nil
                    PlaySoundFrontend(-1, 'NAV_UP_DOWN', 'HUD_FRONTEND_DEFAULT_SOUNDSET', true)
                end
            end
            if assist then
                local g = assist.gate
                if
                    ped == assist.ped
                    and IsEntityInAir(ped)
                    and canMove(ped, true)
                    and geo.canAssist(pos, g, cfg.boost, now, assist.deadline, assist.direction)
                then
                    -- Preserve gravity's current Z velocity; never turn the arc into flight.
                    SetEntityVelocity(
                        ped,
                        g.forward.x * cfg.boost.speed * assist.direction,
                        g.forward.y * cfg.boost.speed * assist.direction,
                        GetEntityVelocity(ped).z
                    )
                else
                    assist = nil
                end
            end
            if entered then
                assist, launch = nil, nil
                SetEntityVelocity(ped, 0.0, 0.0, math.min(0.0, GetEntityVelocity(ped).z))
                -- Menu exports may yield; do not stall the pad/entry checks.
                local selected = entered
                CreateThread(function()
                    SanctuaryOpenPortal(selected)
                end)
            end
            previousPosition, previousPed = pos, ped
            Wait(0)
        end
    end
end)

exports('GetSanctuarySpawn', function()
    return cfg.spawn
end)
AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then
        return
    end
    assist, launch = nil, nil
    if lib.getOpenContextMenu() == 'nyrai_sanctuary_training' then
        lib.hideContext(false)
    end
    -- YMAP owns geometry; no object/particle/light handles are left behind.
end)
