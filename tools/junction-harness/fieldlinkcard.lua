
-- FIELD LINK CARD, offline: the real HUD with engine draws stubbed (as cardhelp.lua), the field link tool
-- held over a field loop spot, in both modes; the card's text is printed, and the hover, click, auto plan,
-- lay and preview drawing are all run once. Any Lua error fails it.
--   GRAPH=welker/welker_net.lua JUNC=15 lua fieldlinkcard.lua X Z
dofile("harness.lua")
local E = ADFlyoverEditor

-- Engine draw calls: overlays and text are recorded, nothing is drawn.
local texts = {}
local function noop() end
createImageOverlay = function() return 1 end
setOverlayColor, renderOverlay, delete, setTextBold, setTextAlignment, setTextColor = noop, noop, noop, noop, noop, noop
setTextVerticalAlignment, setTextWrapWidth, setTextClipArea, setTextLineBounds = noop, noop, noop, noop
setOverlayUVs, setOverlayRotation, setTextFirstLineIndentation = noop, noop, noop
renderText = function(x, y, size, text) texts[#texts + 1] = { x = x, y = y, size = size, text = tostring(text) } end
getTextWidth = function(size, text) return size * 0.5 * #tostring(text or "") end
g_baseUIFilename, g_baseHUDFilename = "", ""
-- Any engine object the HUD makes (Overlay.new ...): every method answers with the object itself.
local function anyObject()
    local o
    o = setmetatable({}, { __index = function() return function() return o end end, __call = function() return o end })
    return o
end
Overlay = anyObject()
-- Undo history and other stand-ins the harness keeps minimal: anything missing answers nil / false.
setmetatable(ADEditorHistory, { __index = function(_, k) return function() if k == "depth" then return 0 end return nil end end })
E_placed = true
RenderText = RenderText or { ALIGN_LEFT = 0, ALIGN_CENTER = 1, ALIGN_RIGHT = 2, VERTICAL_ALIGN_BASELINE = 0,
    VERTICAL_ALIGN_TOP = 1, VERTICAL_ALIGN_MIDDLE = 2, VERTICAL_ALIGN_BOTTOM = 3 }
g_currentMission.hud = g_currentMission.hud or {}
ADFlyoverSettings.get = function(name)
    if name == "toolCardStatic" then return false end
    return 1
end
ADFlyoverSettings.cycle = noop
ADFlyoverTheme = nil
dofile("../../scripts/editor/Theme.lua")
if ADFlyoverTheme.load ~= nil then pcall(ADFlyoverTheme.load) end
dofile("../../scripts/editor/Locale.lua")
dofile("../../scripts/editor/Help.lua")
dofile("../../scripts/editor/FlyoverHud.lua")
local HUD = ADFlyoverHud
if HUD.new ~= nil and getmetatable(HUD) == nil and HUD.posX == nil then
    local ok, inst = pcall(HUD.new, HUD)
    if ok and inst ~= nil then HUD = inst end
end


-- offline there is no ground to read: a point put into a link keeps the height it is given
E.resolveHeightAt = function(_, x, z, y) return y or 0 end
local X, Z = tonumber(arg[1]) or -101.4, tonumber(arg[2]) or 53.5
if tonumber(os.getenv("JUNC") or "") then E.fieldLinkJunc = tonumber(os.getenv("JUNC")) end
E.placedCount = E.placedCount or 0
E.selectionCount = E.selectionCount or 0
E.mouseX, E.mouseY = 0.9, 0.1
E.toolCardX, E.toolCardY = nil, nil
-- DROPAT / RELINK as fieldlink.lua: take the user's hand wiring out first
for x, z in (os.getenv("DROPAT") or ""):gmatch("([-%d.]+),([-%d.]+)") do
    x, z = tonumber(x), tonumber(z)
    for _, w in pairs(ADGraphManager:getWayPoints()) do
        if w ~= nil and w.id ~= nil and (w.x - x) ^ 2 + (w.z - z) ^ 2 <= 0.09 then ADGraphManager:removeWayPoint(w.id) break end
    end
end
local function at(x, z)
    for _, w in pairs(ADGraphManager:getWayPoints()) do
        if w ~= nil and w.id ~= nil and (w.x - x) ^ 2 + (w.z - z) ^ 2 <= 0.09 then return w end
    end
end
for x1, z1, x2, z2 in (os.getenv("RELINK") or ""):gmatch("([-%d.]+),([-%d.]+)>([-%d.]+),([-%d.]+)") do
    local a, b = at(tonumber(x1), tonumber(z1)), at(tonumber(x2), tonumber(z2))
    if a ~= nil and b ~= nil then ADGraphManager:toggleConnectionBetween(a, b, false, false) end
end
E.tool = E.TOOL.FIELDLINK
E.cursorX, E.cursorZ = X, Z
local drawn = 0
ADDrawingManager = { addLineTask = function() drawn = drawn + 1 end, addSphereTask = function() drawn = drawn + 1 end }
E.showWarning = function(_, m) print("WARNING BOX: " .. m) end
local function card(title)
    texts = {}
    HUD:draw(E)
    print("== " .. title)
    local seen = {}
    for _, t in ipairs(texts) do
        if HUD.ctxFrameW and t.x >= HUD.ctxFrameX and t.x <= HUD.ctxFrameX + HUD.ctxFrameW and t.y >= HUD.ctxFrameY and t.y <= HUD.ctxFrameY + HUD.ctxFrameH then
            if not seen[t.text] then seen[t.text] = true print("  | " .. t.text) end
        end
    end
end
E:updateFieldLink(false)
drawn = 0 E:drawFieldLink(2) print("preview draw calls: " .. drawn)
card("one link, hovering " .. X .. ", " .. Z)
E.fieldLinkMode = "auto"
E:fieldLinkClick()
drawn = 0 E:drawFieldLink(2) print("auto preview draw calls: " .. drawn)
card("auto, after clicking the loop")
if E.fieldLinkAuto and #E.fieldLinkAuto.plans > 1 then E.fieldLinkAuto.plans[1].ticked = false end
card("auto, link 1 unticked")
E:fieldLinkLayAuto()
card("auto, after lay")
E.fieldLinkMode = "one"
E.fieldLinkHoverAt = nil
E:updateFieldLink(false)
card("one link again, same spot")
E:fieldLinkClick()
print("FIELDLINKCARD ok")
