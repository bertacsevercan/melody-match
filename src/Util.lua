--[[
    Given an "atlas" (a texture with multiple sprites), generate all of the
    quads for the different tiles therein, divided into tables for each set
    of tiles, since each color has 6 varieties.
]]
function GenerateTileQuads(atlas)
    local tiles = {}

    local x = 0
    local y = 0

    local counter = 1

    -- 9 rows of tiles
    for row = 1, 9 do
        -- two sets of 6 cols, different tile varietes
        for i = 1, 2 do
            tiles[counter] = {}

            for col = 1, 6 do
                table.insert(tiles[counter], love.graphics.newQuad(
                    x, y, 32, 32, atlas:getDimensions()
                ))
                x = x + 32
            end

            counter = counter + 1
        end
        y = y + 32
        x = 0
    end

    return tiles
end

--[[
    Recursive table printing function.
    https://coronalabs.com/blog/2014/09/02/tutorial-printing-table-contents/
]]
function print_r(t)
    local print_r_cache = {}
    local function sub_print_r(t, indent)
        if (print_r_cache[tostring(t)]) then
            print(indent .. "*" .. tostring(t))
        else
            print_r_cache[tostring(t)] = true
            if (type(t) == "table") then
                for pos, val in pairs(t) do
                    if (type(val) == "table") then
                        print(indent .. "[" .. pos .. "] => " .. tostring(t) .. " {")
                        sub_print_r(val, indent .. string.rep(" ", string.len(pos) + 8))
                        print(indent .. string.rep(" ", string.len(pos) + 6) .. "}")
                    elseif (type(val) == "string") then
                        print(indent .. "[" .. pos .. '] => "' .. val .. '"')
                    else
                        print(indent .. "[" .. pos .. "] => " .. tostring(val))
                    end
                end
            else
                print(indent .. tostring(t))
            end
        end
    end
    if (type(t) == "table") then
        print(tostring(t) .. " {")
        sub_print_r(t, "  ")
        print("}")
    else
        sub_print_r(t, "  ")
    end
    print()
end

-- global function to calculate the spacing and alignment between melody notes
function calculateSpacingX(len, i)
    local offset = 4
    if len == 3 then
        return offset + (i * (gTileSize + offset))
    elseif len == offset then
        return offset + ((i - 0.5) * (gTileSize + offset))
    elseif len == 5 then
        return offset + ((i - 1) * (gTileSize + offset))
    end
end

function indexOf(table, item)
    for k, v in pairs(table) do
        if item == v then
            return k
        end
    end
end

--[[ Bar 1 → I   (C)
Bar 2 → IV  (F)
Bar 3 → V   (G)
Bar 4 → I   (C)
CHORDS = {
  I   = {1, 3, 5},
  IV  = {4, 6, 1},
  V   = {5, 7, 2}
}]]

-- picks a random note based on the criteria
function pickNote(prevNote, isLastRow)
    local pentatonics = { 1, 2, 3, 5, 6 }
    local rest = { 4, 7, 8, -1 }

    local roll6 = math.random(6)

    -- pick from pentatonics when there's no prev note
    if prevNote == nil then
        local pick = math.random(#pentatonics)
        return pentatonics[pick]
    end


    -- if on the last row and roll was 1
    -- add a chance to pick from the rest of notes
    if isLastRow and roll6 <= 2 then
        local pick = math.random(#rest)
        return rest[pick]
    end

    -- if prev note was a pentatonic
    if prevNote and prevNote < 7 and prevNote ~= 4 then
        --local roll6 = math.random(6)

        local prevNoteIndex = indexOf(pentatonics, prevNote)
        local randomOffset = math.random(-1, 1)

        if roll6 >= 3 then
            prevNoteIndex = prevNoteIndex + randomOffset
        else
            prevNoteIndex = prevNoteIndex + randomOffset + (randomOffset >= 0 and 1 or -1)
        end


        if prevNoteIndex > #pentatonics then
            prevNoteIndex = #pentatonics
        elseif prevNoteIndex < 1 then
            prevNoteIndex = 1
        end

        --local pick = math.random(#pentatonics)
        return pentatonics[prevNoteIndex]
    end
end

-- returns a array of objects with the raddom notes
function randomMelody(numNotes)
    local notes = {}

    for row = 1, 4, 1 do
        local melodyRow = {}
        for col = 1, numNotes, 1 do
            local note = pickNote(col > 1 and melodyRow[math.min(1, col - 1)] or nil, row == 4)
            table.insert(melodyRow, note)

            if col == numNotes then
                table.insert(notes, melodyRow)
            end
        end
    end

    local name = "Easy"

    if numNotes == 5 then
        name = "Medium"
    elseif numNotes == 6 then
        name = "Hard"
    end

    local melody = { name = name, notes = notes }
    --print_r(melody)
    return melody
end
