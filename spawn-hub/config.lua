Sanctuary = {
    color = { 44, 178, 199 }, -- #2cb2c7, before game lighting/tone mapping
    -- TMF lobby ([assets]/tmf_lobby): raised centre platform of the plaza.
    origin = vector3(-6200.5, -5206.3, 934.1),
    spawn = vector4(-6200.5, -5206.3, 936.25, 0.0),
    radius = 75.0,
    idleWaitMs = 1000,
    -- Time belongs to your weather/time resource. This map never overrides it.
    boost = {
        enabled = true, -- SanctuaryLayout.pads: red pads at the top of the centre ramps
        outwardOnly = true, -- Walking back up a ramp onto a pad does not launch you.
        width = 2.6, -- Pads are 2.65 m discs.
        length = 2.6,
        speed = 16.0, -- meters/second
        lift = 10.0, -- One upward impulse after takeoff; gravity controls the arc (~5 m apex, ~34 m jump).
        maxHeight = 8.0, -- Keep the horizontal assist through the higher arc.
        takeoffDelayMs = 80,
        takeoffTimeoutMs = 500,
        cooldownMs = 1800,
        durationMs = 2400, -- Horizontal assist only while airborne; never holds Z velocity.
        stopBeforePortal = 0.0, -- Pad pos is already the stop point.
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
