-- SAME-ROAD U-TURNS (2026-11-13, "junction tool for one lane t is causing u turns"): every route AutoDrive
-- could drive into a junction on one road and back out on THAT SAME road.
--   local check = dofile("uturn_check.lua")
--   local list = check(cx, cz, { R = 30, newKeys = <set of linkKey(p, q) the build laid>, show = true })
-- A road is where links cross the circle of radius R round (cx, cz): crossings whose bearings are within
-- 35 degrees of each other belong to one road (a single line, or the two lanes of one road). From every
-- link coming in across the circle this follows every route under AutoDrive's 80-degree rule
-- (GraphManager.prepareWayPoints: a route may bend 80 degrees or less at a point) while it stays inside,
-- and lists each route that leaves across the circle on the road it came in by.
-- Unlike the builder's own route check (junctionRouteCheck), it does not need the junction's
-- approaches: a single two-way line's lane in and lane out are ONE point, and a route from that point back
-- to itself is invisible to a check that pairs approach points.
-- With newKeys, only routes over at least one new link count (a U-turn the roads already offered is
-- not the build's doing). Returns a list of { inBearing, outBearing, path = { points } }.
local function linkKey(p, q) return tostring(p) .. ">" .. tostring(q) end

local function bend(a, b, c)
    local ux, uz, vx, vz = b.x - a.x, b.z - a.z, c.x - b.x, c.z - b.z
    local nu, nv = math.sqrt(ux * ux + uz * uz), math.sqrt(vx * vx + vz * vz)
    if nu < 1e-6 or nv < 1e-6 then return 0 end
    return math.deg(math.acos(math.max(-1, math.min(1, (ux * vx + uz * vz) / (nu * nv)))))
end

return function(cx, cz, opts)
    opts = opts or {}
    local R = opts.R or 30
    local newKeys = opts.newKeys
    local function d2(p) return (p.x - cx) ^ 2 + (p.z - cz) ^ 2 end
    local R2 = R * R
    -- Where a link a -> b crosses the circle: its bearing round the centre, in degrees.
    local function crossBearing(a, b)
        local da, db = math.sqrt(d2(a)), math.sqrt(d2(b))
        local t = (da == db) and 0.5 or (R - da) / (db - da)
        t = math.max(0, math.min(1, t))
        local x, z = a.x + t * (b.x - a.x), a.z + t * (b.z - a.z)
        return math.deg(math.atan2(x - cx, z - cz)) % 360
    end
    local function angGap(p, q)
        local g = math.abs(p - q) % 360
        return math.min(g, 360 - g)
    end
    -- Every link crossing the circle, in or out.
    local entries, crossings = {}, {}
    for _, a in pairs(ADGraphManager:getWayPoints()) do
        if a ~= nil and a.id ~= nil then
            for _, bid in ipairs(a.out or {}) do
                local b = ADGraphManager:getWayPointById(bid)
                if b ~= nil and (d2(a) > R2) ~= (d2(b) > R2) then
                    local br = crossBearing(a, b)
                    crossings[#crossings + 1] = br
                    if d2(a) > R2 then entries[#entries + 1] = { a = a, b = b, br = br } end
                end
            end
        end
    end
    -- Roads: crossings grouped by bearing (single linkage, 15 degrees).
    table.sort(crossings)
    local road = {}
    local groups = {}
    for _, br in ipairs(crossings) do
        local g = nil
        for _, grp in ipairs(groups) do
            for _, m in ipairs(grp) do if angGap(m, br) <= 15 then g = grp break end end
            if g then break end
        end
        if g == nil then g = {} groups[#groups + 1] = g end
        g[#g + 1] = br
    end
    local function roadOf(br)
        for i, grp in ipairs(groups) do
            for _, m in ipairs(grp) do if angGap(m, br) <= 15 then return i end end
        end
        return 0
    end
    table.sort(entries, function(p, q)
        if p.br ~= q.br then return p.br < q.br end
        return p.a.id < q.a.id
    end)
    local found, seenPair = {}, {}
    for _, en in ipairs(entries) do
        local rIn = roadOf(en.br)
        local seen, stack = {}, { { en.a, en.b, newKeys ~= nil and newKeys[linkKey(en.a, en.b)] ~= nil, { en.a, en.b } } }
        while #stack > 0 do
            local top = table.remove(stack)
            local prev, cur, usedNew, path = top[1], top[2], top[3], top[4]
            local sk = tostring(prev) .. ">" .. tostring(cur) .. (usedNew and "+" or "")
            if not seen[sk] then
                seen[sk] = true
                for _, nid in ipairs(cur.out or {}) do
                    local nx = ADGraphManager:getWayPointById(nid)
                    if nx ~= nil and nx ~= prev and bend(prev, cur, nx) <= 80 then
                        local un = usedNew or (newKeys ~= nil and newKeys[linkKey(cur, nx)] ~= nil)
                        local np = {}
                        for i = 1, #path do np[i] = path[i] end
                        np[#np + 1] = nx
                        if d2(nx) > R2 then
                            local brOut = crossBearing(cur, nx)
                            if roadOf(brOut) == rIn and (newKeys == nil or un) then
                                local k = tostring(en.a) .. ">" .. tostring(nx)
                                if not seenPair[k] then
                                    seenPair[k] = true
                                    found[#found + 1] = { inBearing = en.br, outBearing = brOut, path = np }
                                end
                            end
                        else
                            stack[#stack + 1] = { cur, nx, un, np }
                        end
                    end
                end
            end
        end
    end
    if opts.show then
        for _, u in ipairs(found) do
            local parts = {}
            for _, w in ipairs(u.path) do parts[#parts + 1] = string.format("%d(%.1f,%.1f)", w.id, w.x, w.z) end
            print(string.format("  SAME-ROAD U-TURN in at %.0f deg, out at %.0f deg: %s", u.inBearing, u.outBearing,
                table.concat(parts, " > ")))
        end
    end
    return found
end
