SanctuaryMath = {}

function SanctuaryMath.localPoint(point, center, angle)
    local a = math.rad(angle)
    local dx, dy = point.x - center.x, point.y - center.y
    return dx * math.cos(a) + dy * math.sin(a), -dx * math.sin(a) + dy * math.cos(a), point.z - center.z
end

function SanctuaryMath.inPad(point, gate, boost)
    local x, y, z = SanctuaryMath.localPoint(point, gate.pad, gate.angle)
    -- GetEntityCoords is the ped origin, roughly 1m above their feet.
    return math.abs(x) <= boost.width / 2 and math.abs(y) <= boost.length / 2 and z >= 0.2 and z <= 1.8
end

local function inOpening(x, z, width)
    return math.abs(x) <= width and z >= 0.2 and (z <= 3.15 or x * x + (z - 3.15) ^ 2 <= width * width)
end

-- Wide gates (ranked) override the default curtain half width.
local function halfWidth(gate, config)
    return gate.halfWidth or config.halfWidth
end

function SanctuaryMath.atPortal(point, gate, config)
    local x, y, z = SanctuaryMath.localPoint(point, gate.pos, gate.angle)
    return math.abs(y) <= config.halfDepth and inOpening(x, z, halfWidth(gate, config))
end

function SanctuaryMath.portalEntered(point, previous, gate, config)
    -- First sample inside a curtain is a consumed visit, not an automatic reopen.
    if not previous then
        return false
    end
    local dx, dy, dz = point.x - previous.x, point.y - previous.y, point.z - previous.z
    if dx * dx + dy * dy + dz * dz > config.maxSweepDistance ^ 2 then
        return false
    end
    if SanctuaryMath.atPortal(point, gate, config) then
        return true
    end
    local x, y, z = SanctuaryMath.localPoint(point, gate.pos, gate.angle)
    local px, py, pz = SanctuaryMath.localPoint(previous, gate.pos, gate.angle)
    if y * py >= 0 or math.abs(y - py) < 0.0001 then
        return false
    end
    local t = -py / (y - py)
    return inOpening(px + (x - px) * t, pz + (z - pz) * t, halfWidth(gate, config))
end

function SanctuaryMath.outsidePortal(point, gate, config)
    local x, y, z = SanctuaryMath.localPoint(point, gate.pos, gate.angle)
    return math.abs(y) > config.resetDepth or math.abs(x) > halfWidth(gate, config) + 0.5 or z < 0 or z > 9.0
end

function SanctuaryMath.canBoost(speedAlong, inside, wasInside, now, nextAllowed)
    return inside and not wasInside and math.abs(speedAlong) > 0.35 and now >= nextAllowed
end

function SanctuaryMath.canAssist(point, gate, config, now, deadline, direction)
    direction = direction or 1
    local x, y, z = SanctuaryMath.localPoint(point, gate.pad, gate.angle)
    local _, gateY = SanctuaryMath.localPoint(gate.pos, gate.pad, gate.angle)
    local travel = y * direction
    local limit = direction > 0 and gateY - config.stopBeforePortal or config.returnDistance
    return now < deadline
        and math.abs(x) < 2.4
        and travel < limit
        and travel >= -config.length / 2 - 0.2
        and z > 0.2
        and z < (config.maxHeight or 4.0)
end
