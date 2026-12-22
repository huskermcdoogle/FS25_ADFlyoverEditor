-- Locale key coverage: which English texts each language is missing.
--   lua tools/locale_coverage.lua [lang ...]          (from the repo root; default: every language loaded)
--   lua tools/locale_coverage.lua de --literals FILE   (also count the TR("...") literals listed in FILE,
--       e.g. grep -rhoE 'TR\("([^"\\]|\\.)*"\)' scripts | sed -E 's/^TR\("(.*)"\)$/\1/' | sort -u > FILE)
--
-- The English "key set" is: every key any language has in STRINGS, plus any extra literal passed with
-- --literals <file> (one per line), plus the tool keys of Help.lua for SUMMARIES / HELP, plus the
-- General page's sections. A language passes when it has all of them. Also checks that every
-- translation keeps the same %d / %s / %.1f markers, in the same order, as its English key.
-- Exits 1 when anything is missing or a marker differs.

local langs, literalsFile = {}, nil
local i = 1
while arg[i] do
    if arg[i] == "--literals" then
        literalsFile = arg[i + 1]
        i = i + 2
    else
        langs[#langs + 1] = arg[i]
        i = i + 1
    end
end

dofile("scripts/editor/Help.lua")
dofile("scripts/editor/Locale.lua")
for _, f in ipairs({ "br", "fr", "ru", "uk" }) do
    local fh = io.open("scripts/editor/locale/" .. f .. ".lua", "r")
    if fh then
        fh:close()
        dofile("scripts/editor/locale/" .. f .. ".lua")
    end
end
local L = ADFlyoverLocale

if #langs == 0 then
    for code in pairs(L.STRINGS) do langs[#langs + 1] = code end
    table.sort(langs)
end

-- English key set for STRINGS
local keys, keyList = {}, {}
local function addKey(k)
    if not keys[k] then
        keys[k] = true
        keyList[#keyList + 1] = k
    end
end
for _, tbl in pairs(L.STRINGS) do
    for k in pairs(tbl) do addKey(k) end
end
local fromCode = {}
if literalsFile then
    for ln in io.lines(literalsFile) do
        if ln ~= "" then
            fromCode[ln] = true
            addKey(ln)
        end
    end
end
table.sort(keyList)

local function markers(s)
    local out = {}
    for m in string.gmatch(s, "%%[%-%d%.]*[dsfxi%%]") do out[#out + 1] = m end
    return table.concat(out, " ")
end

local failed = false
for _, code in ipairs(langs) do
    local missing, badMarks = {}, {}
    local S = L.STRINGS[code] or {}
    for _, k in ipairs(keyList) do
        local v = S[k]
        if v == nil then
            missing[#missing + 1] = k
        elseif markers(k) ~= markers(v) then
            badMarks[#badMarks + 1] = k .. "  ->  " .. v
        end
    end
    local sumMissing, helpMissing = {}, {}
    local SU = L.SUMMARIES[code] or {}
    local H = L.HELP[code] or {}
    for _, tk in ipairs(ADFlyoverHelp.ORDER) do
        if SU[tk] == nil then sumMissing[#sumMissing + 1] = tk end
        local eng = ADFlyoverHelp.tools[tk]
        for _, sec in ipairs({ "what", "how", "controls" }) do
            if eng[sec] ~= nil and #eng[sec] > 0 and (H[tk] == nil or H[tk][sec] == nil) then
                helpMissing[#helpMissing + 1] = tk .. "." .. sec
            end
        end
    end
    local G = L.GENERAL[code]
    local genNote = "ok"
    if G == nil then
        genNote = "MISSING"
    elseif #(G.sections or {}) ~= #(ADFlyoverHelp.general.sections or {}) then
        genNote = string.format("%d sections, English has %d", #(G.sections or {}), #ADFlyoverHelp.general.sections)
    end
    local nCode = 0
    for _, k in ipairs(missing) do if fromCode[k] then nCode = nCode + 1 end end
    print(string.format("== %s: %d/%d strings (%d missing, %d of them only seen in the code), %d marker mismatches, summaries missing %d, help sections missing %d, general %s",
        code, #keyList - #missing, #keyList, #missing, nCode, #badMarks, #sumMissing, #helpMissing, genNote))
    for _, k in ipairs(missing) do print("  missing: " .. k .. (fromCode[k] and "   [code]" or "")) end
    for _, k in ipairs(badMarks) do print("  MARKERS: " .. k) end
    for _, k in ipairs(sumMissing) do print("  summary missing: " .. k) end
    for _, k in ipairs(helpMissing) do print("  help missing: " .. k) end
    if #missing > 0 or #badMarks > 0 or #sumMissing > 0 or #helpMissing > 0 or genNote ~= "ok" then
        failed = true
    end
end
os.exit(failed and 1 or 0)
