-- Counts use the same gate coordinates and actual mode keys as activation.
local entries = {}
for _, gate in ipairs(SanctuaryLayout.gates) do
    if gate.mode then
        entries[#entries + 1] = {
            instance = gate.mode,
            coords = gate.pos - gate.forward * 1.1 + vec3(0.0, 0.0, 1.4),
            size = 0.08,
        }
    end
end
return entries
