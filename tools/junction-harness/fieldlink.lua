-- FIELD LINK, offline (docs/field-link-tool.md): plan and lay one link from a field loop spot, with the
-- real editor code, and say what was laid.
--   lua fieldlink.lua X Z [out.svg]       X Z: a spot on the field loop
--   GRAPH=<network .lua>                    the exported map (welker/welker_net.lua for Welker Farms)
--   DROPAT="x,z;x,z"                       points to take out first (the user's hand wiring), by position
--   AUTO=1                                  plan the whole loop instead and lay every planned link
-- Last line, FIELDLINK, is one line for a regression to collect.
LOG_ECHO = false
local H = dofile("harness.lua")
local E = ADFlyoverEditor
-- offline there is no ground to read: a point put into a link keeps the height it is given
E.resolveHeightAt = function(_, x, z, y) return y or 0 end
if tonumber(os.getenv("JUNC") or "") then E.fieldLinkJunc = tonumber(os.getenv("JUNC")) end   -- JUNC=<m>: the card's "from junctions"
local X, Z = tonumber(arg[1]), tonumber(arg[2])
local OUT = arg[3]
if X == nil or Z == nil then print("usage: lua fieldlink.lua X Z [out.svg]") os.exit(1) end

-- DROPAT="x,z;x,z": take out the point at each spot (within 0.3 m) - ids in an export are not the save's
for x, z in (os.getenv("DROPAT") or ""):gmatch("([-%d.]+),([-%d.]+)") do
    x, z = tonumber(x), tonumber(z)
    for _, w in pairs(ADGraphManager:getWayPoints()) do
        if w ~= nil and w.id ~= nil and (w.x - x) ^ 2 + (w.z - z) ^ 2 <= 0.09 then ADGraphManager:removeWayPoint(w.id) break end
    end
end
-- RELINK="x,z>x,z;...": a one-way link between the points at those spots (a lane the dropped points broke)
local function at(x, z)
    for _, w in pairs(ADGraphManager:getWayPoints()) do
        if w ~= nil and w.id ~= nil and (w.x - x) ^ 2 + (w.z - z) ^ 2 <= 0.09 then return w end
    end
end
for x1, z1, x2, z2 in (os.getenv("RELINK") or ""):gmatch("([-%d.]+),([-%d.]+)>([-%d.]+),([-%d.]+)") do
    local a, b = at(tonumber(x1), tonumber(z1)), at(tonumber(x2), tonumber(z2))
    if a ~= nil and b ~= nil then ADGraphManager:toggleConnectionBetween(a, b, false, false) end
end

local function snapshot(cx, cz, r)
    local pts, links = {}, {}
    for _, w in pairs(ADGraphManager:getWayPoints()) do
        if w ~= nil and w.id ~= nil and (w.x - cx) ^ 2 + (w.z - cz) ^ 2 <= r * r then
            local seen, n = {}, 0
            for _, l in ipairs({ w.out or {}, w.incoming or {} }) do
                for _, id in ipairs(l) do if not seen[id] then seen[id] = true n = n + 1 end end
            end
            pts[#pts + 1] = { x = w.x, z = w.z, n = n }
            for _, oid in ipairs(w.out or {}) do
                local o = ADGraphManager:getWayPointById(oid)
                if o ~= nil then
                    local dual = table.contains(o.out or {}, w.id)
                    if not dual or w.id < o.id then links[#links + 1] = { w.x, w.z, o.x, o.z, dual } end
                end
            end
        end
    end
    return { pts = pts, links = links }
end

local plans
if os.getenv("AUTO") == "1" then
    local at = E:fieldLinkLoopAt(X, Z, 8)
    if at == nil then print("no field loop within 8 m") return end
    local res = E:fieldLinkAutoPlan(at)
    print(string.format("auto: loop %.0f m round, %d link(s) planned, longest drive %s%s", res.total or 0, #res.plans,
        res.worst and string.format("%.0f m", res.worst) or "-", res.why and (" - " .. res.why) or ""))
    plans = res.plans
else
    local plan = E:fieldLinkPlan(X, Z)
    if plan == nil then print("no two-way line under the spot") return end
    plans = { plan }
end
for i, p in ipairs(plans) do
    print(string.format("plan %d at %.1f, %.1f: %s | loop to near lane %s, slant %s, link %s, Y bends %s",
        i, p.P.x, p.P.z, p.ok and "fits" or ("NO - " .. tostring(p.why)),
        p.near and string.format("%.1f m", p.near) or "-", p.slant and string.format("%.0f deg", p.slant) or "-",
        p.linkLen and string.format("%.1f m", p.linkLen) or "-", p.bend and string.format("%.0f deg", p.bend) or "-"))
end
local site = plans[1] and (plans[1].C or plans[1].P) or { x = X, z = Z }
local before = snapshot(site.x, site.z, 40)
local okPlans = {}
for _, p in ipairs(plans) do if p.ok then okPlans[#okPlans + 1] = p end end
local laid, why = 0, "nothing fits"
if #okPlans > 0 then
    LOG = {}
    laid, why = E:fieldLinkLay(okPlans)
    if os.getenv("ALL") == "1" then for _, l in ipairs(LOG) do print("  " .. l) end end
end
local last = E.junctionLastPlace or {}
for _, l in ipairs(last.routeCard or {}) do print("card: " .. l) end
local after = snapshot(site.x, site.z, 40)
print(string.format("FIELDLINK %.1f %.1f laid=%d points=%d links=%d kind=%s turns=%d extra=%d missing=%d why=%s",
    X, Z, laid, #after.pts - #before.pts, #after.links - #before.links, tostring(last.kind or "-"), last.turns or 0,
    last.extra or 0, last.missing or 0, tostring(why or "-"):gsub(" ", "_")))

if OUT ~= nil then
    -- before and after, side by side, north up (game z grows south), 1 m = S px
    local R = 22
    local S = 330 / (2 * R)
    local W = 2 * R * S
    local function px(x) return (x - site.x + R) * S end
    local function pz(z) return (z - site.z + R) * S end
    local f = assert(io.open(OUT, "w"))
    f:write(string.format('<svg xmlns="http://www.w3.org/2000/svg" width="100%%" viewBox="0 0 %d %d" role="img"><title>Field link, offline</title><desc>Before and after the field link tool, north up</desc>\n', 2 * W + 20, W + 30))
    f:write('<defs><marker id="a" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="5" markerHeight="5" orient="auto"><path d="M0 1L10 5L0 9z" fill="#D55E00"/></marker></defs>\n')
    for k, g in ipairs({ before, after }) do
        local ox = (k - 1) * (W + 20)
        f:write(string.format('<text x="%d" y="16" fill="#9aa3b0" font-size="13" font-family="sans-serif">%s</text>\n', ox + 4, k == 1 and "before" or "after"))
        f:write(string.format('<clipPath id="c%d"><rect width="%d" height="%d"/></clipPath>\n', k, W, W))
        f:write(string.format('<g transform="translate(%d,24)"><rect width="%d" height="%d" fill="#0e1116"/><g clip-path="url(#c%d)">\n', ox, W, W, k))
        for _, l in ipairs(g.links) do
            if l[5] then
                f:write(string.format('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="#009E73" stroke-width="3"/>\n', px(l[1]), pz(l[2]), px(l[3]), pz(l[4])))
            else
                f:write(string.format('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="#D55E00" stroke-width="1.6" marker-end="url(#a)"/>\n', px(l[1]), pz(l[2]), px(l[3]), pz(l[4])))
            end
        end
        for _, p in ipairs(g.pts) do
            f:write(string.format('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s"/>\n', px(p.x), pz(p.z), p.n > 2 and 3.5 or 2.2, p.n > 2 and "#f5a524" or "#cbd4e0"))
        end
        f:write('</g></g>\n')
    end
    f:write('</svg>\n')
    f:close()
    print("picture: " .. OUT)
end
