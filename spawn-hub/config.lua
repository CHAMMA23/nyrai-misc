Sanctuary = {
    color = { 44, 178, 199 }, -- #2cb2c7, before game lighting/tone mapping
    -- TMF lobby ([assets]/tmf_lobby): raised centre platform of the plaza.
    origin = vector3(-6200.5, -5206.3, 934.1),
    spawn = vector4(-6200.5, -5206.3, 936.25, 0.0),
    radius = 75.0,
    idleWaitMs = 1000,
    -- Time belongs to your weather/time resource. This map never overrides it.
    boost = {
        enabled = false, -- The TMF lobby has no boost pads.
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
