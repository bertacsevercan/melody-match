Board = Class {}

function Board:init(x, y, game)
    self.x = x
    self.y = y
    self.game = game
    self.matches = {}

    self.debug = false

    self.highlight = true

    Timer.every(0.5, function()
        if self.game.songPlaying then
            self.highlight = not self.highlight
        else
            self.highlight = true
        end
    end)

    self:initializeTiles()
end

function Board:createTile(x, y, note)
    -- random pick for note
    -- local note = math.random(self.game.numNotes)
    return Tile(x, y, note)
end

function Board:initializeTiles()
    self.tiles = {}

    local song = self.game.song
    print(song.name)

    -- reverse the tile and gridY
    local i = 0
    for y = #song.notes, 1, -1 do
        table.insert(self.tiles, {})
        i = i + 1
        for x = 1, #song.notes[y] do
            local note = song.notes[y][x]
            table.insert(self.tiles[i],
                self:createTile(x, i, note == -1 and 9 or note))
        end
    end

    self.highlightedRow = #song.notes
end

function Board:checkMatch(playedNotes)
    local checkedY = self.game.highlightedRow
    local matched = true
    for x = 1, #self.tiles do
        local currentPlayedNote = gNoteIndex[playedNotes[x]]
        local currentCheckedNote = self.tiles[checkedY][x].note
        if currentCheckedNote ~= currentPlayedNote then
            matched = false
        end
    end

    return matched
end

function Board:drawHighlight()
    local tiles = self.tiles[self.game.highlightedRow]
    local tile = tiles[1]
    local y = tile.y

    -- multiply so drawing white rect makes it brighter
    love.graphics.setBlendMode('add')

    love.graphics.setColor(1, 1, 1, 0.7)
    love.graphics.rectangle('line', self.x, y + self.y, #tiles * 32, 32, 4)

    -- back to alpha
    love.graphics.setBlendMode('alpha')
end

function Board:drawHiddenTiles()
    for y = 1, self.game.highlightedRow do
        for x = 1, #self.tiles[1] do
            local tile = self:createTile(x, y, 11)
            tile:render(self.x, self.y)
        end
    end
end

function Board:render()
    for y = 1, #self.tiles do
        for x = 1, #self.tiles[1] do
            self.tiles[y][x]:render(self.x, self.y)
        end
    end

    if not self.debug then
        self:drawHiddenTiles()
    end

    -- draw row highlght to match
    if self.highlight then
        self:drawHighlight()
    end

    if self.game.playedNotes then
        local tile = self.tiles[self.game.highlightedRow][1]
        love.graphics.setColor(1, 1, 1, 1)
        for i, note in ipairs(self.game.playedNotes) do
            love.graphics.draw(gTextures['main'], gFrames['notes'][gNoteIndex[note]],
                self.x + gTileSize * (i - 1), self.y + tile.y)
        end
    end
end
