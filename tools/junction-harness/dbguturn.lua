-- Same-road U-turns at one site, on the network as it stands (no build): every route AutoDrive could
-- take in on a road and back out on that same road (uturn_check.lua).
--   GRAPH=<network .lua> lua dbguturn.lua X Z [R]
local H = dofile("harness.lua")
local x, z, R = tonumber(arg[1]), tonumber(arg[2]), tonumber(arg[3] or "") or 30
local list = dofile("uturn_check.lua")(x, z, { R = R, show = true })
print(string.format("UTURNS %.1f %.1f R=%d: %d", x, z, R, #list))
