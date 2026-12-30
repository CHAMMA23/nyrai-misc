Sanctuary = {
    color = { 44, 178, 199 }, -- #2cb2c7, before game lighting/tone mapping
    origin = vector3(-4500.0, -4500.0, 1200.0),
    spawn = vector4(-4500.0659, -4500.1006, 1201.0615, 1.2051),
    radius = 58.0,
    idleWaitMs = 1000,
    -- Time belongs to your weather/time resource. This map never overrides it.
    boost = {
        enabled = true,
        width = 3.8,
        length = 3.5,
        speed = 18.0, -- meters/second; approach direction selects outward or inward
        lift = 6.0, -- One upward impulse after takeoff; gravity controls the arc.
        takeoffDelayMs = 80,
        takeoffTimeoutMs = 500,
        cooldownMs = 1800,
        durationMs = 1100, -- Horizontal assist only while airborne; never holds Z velocity.
        stopBeforePortal = 4.5,
        returnDistance = 22.0, -- Inward assist ends within the central island.
    },
    portals = {
        halfWidth = 2.65,
        halfDepth = 0.65, -- Enter the actual curtain, not a prompt zone several meters away.
        resetDepth = 1.8, -- Leave the gate before another automatic activation.
        maxSweepDistance = 8.0, -- Catch fast crossings; ignore remote teleports.
        cooldownMs = 1800,
    },
}
