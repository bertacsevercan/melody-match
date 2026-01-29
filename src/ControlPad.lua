ControlPad = Class {}

function ControlPad:init(playedNotes, board, game, position)
    self.x = position == nil and CONTROL_PAD_START_X or position.x
    self.y = position == nil and CONTROL_PAD_START_Y or position.y
    self.textStartY = self.y + 10
    self.noteStartX = self.x + 10
    self.numNotes = 8
    self.playedNotes = playedNotes or {}
    self.board = board
    self.game = game
    self.hintTimer = self.game.timer

    self.bonusTime = 15
    self.timeToPass = 20

    -- flag to show whether we're able to process input (not swapping or clearing)
    self.canInput = true

    self.rectHighlighted = false

    self.highlightedNotesLookup = {}
    self:initHighlightedNotes()
    --self:updateHighlightedNotes()

    self.padWidth = (self.numNotes / 2 + 1) * (gTileSize + 5)

    -- set our Timer class to turn cursor highlight on and off
    Timer.every(0.5, function()
        self.rectHighlighted = not self.rectHighlighted
    end)
end

function ControlPad:initHighlightedNotes()
    for note = 1, 9 do
        self.highlightedNotesLookup[note] = true
    end
end

function ControlPad:updateHighlightedNotes()
    local notes = self.board.tiles[self.game.highlightedRow]

    -- Create a lookup table for the current highlighted row
    self.highlightedNotesLookup = {}
    for _, row in ipairs(notes) do
        self.highlightedNotesLookup[row.note] = true
    end
end

function ControlPad:highlightNotes(currentNote)
    return self.highlightedNotesLookup[currentNote] ~= nil
end

function ControlPad:checkMatch(note)
    if #self.playedNotes >= self.game.melodyLen then
        local matched = self.board:checkMatch(self.playedNotes)
        if matched then
            if note ~= 'empty' then
                love.audio.stopAndPlay(gSounds[note])
            end
        else
            if note ~= 'empty' then
                love.audio.stopAndPlay(gSounds[note .. "-broken"])
            end
        end

        Timer.after(0.25, function()
            if matched then
                self.game.timer = self.game.timer + self.bonusTime
                love.audio.stopAndPlay(gSounds["melody-complete"])
                self.game.highlightedRow = self.game.highlightedRow - 1
                self.game.songPlaying = true
                if self.game.highlightedRow == 0 then
                    self.game.levelFinished = true
                    self.game.highlightedRow = 1
                end
                --self:updateHighlightedNotes()
                self:initHighlightedNotes()
                self.hintTimer = self.game.timer
            end
            local numPlayedNotes = #self.playedNotes
            for i = 1, numPlayedNotes do
                table.remove(self.playedNotes)
            end
        end)
    else
        if note ~= 'empty' then
            love.audio.stopAndPlay(gSounds[note])
        end
    end
end

function ControlPad:addPlayedNote(note)
    table.insert(self.playedNotes, note)
    self:checkMatch(note)
end

function ControlPad:removePlayedNote()
    table.remove(self.playedNotes, #self.playedNotes)
end

function ControlPad:mouseControl()
    local mouseMoved = love.mouse.getCurrentPos()
    if mouseMoved["x"] then
        local mouseX = mouseMoved["x"]
        local mouseY = mouseMoved["y"]

        local x = math.floor((mouseX - self.x) / 32)
        local y = math.floor((mouseY - self.y) / 32)

        local halfNotes = (self.numNotes / 2)

        -- prevent going too low or high
        if x < 0 then
            x = 0
        elseif x > halfNotes - 1 then
            x = halfNotes
        end
        -- adjust the highlight based on the available note
        if y == 1 then
            self.controlPadHighlightX = self:highlightNotes(x + 1 == 5 and 9 or x + 1) and x or nil
            self.controlPadHighlightY = 28

            if x == halfNotes then
                self.keyPressed = "space"
            else
                self.keyPressed = tostring(x + 1)
            end
        elseif y == 3 then
            self.controlPadHighlightX = self:highlightNotes(x + 1 + halfNotes) and x or nil

            if x == halfNotes then
                self.controlPadHighlightX = x
                self.keyPressed = "backspace"
            else
                self.keyPressed = tostring(x + 1 + halfNotes)
            end
            self.controlPadHighlightY = 78
        end
    end

    if self.controlPadHighlightX and love.mouse.wasClicked(1) and self.keyPressed then
        love.keyboard.keysPressed[self.keyPressed] = true
    end
end

function ControlPad:keyboardControl()
    local key = nil
    if love.keyboard.wasPressed('1') then
        key = 1
    elseif love.keyboard.wasPressed('2') then
        key = 2
    elseif love.keyboard.wasPressed('3') then
        key = 3
    elseif love.keyboard.wasPressed('4') then
        key = 4
    elseif love.keyboard.wasPressed('5') then
        key = 5
    elseif love.keyboard.wasPressed('6') then
        key = 6
    elseif love.keyboard.wasPressed('7') then
        key = 7
    elseif love.keyboard.wasPressed('8') then
        key = 8
    elseif love.keyboard.wasPressed('space') then
        key = 9
    elseif love.keyboard.wasPressed('backspace') then
        if #self.playedNotes > 0 then
            love.audio.stopAndPlay(gSounds['error'])
            self:removePlayedNote()
        end
    end


    if key and self:highlightNotes(key) then
        self:addPlayedNote(gNotes[key])
    end
end

function ControlPad:showHint()
    if self.hintTimer - self.game.timer == self.timeToPass then
        self.hintTimer = self.game.timer
        self:updateHighlightedNotes()
    end
end

function ControlPad:update()
    self:showHint()

    if self.canInput and not self.game.songPlaying then
        self:mouseControl()
        self:keyboardControl()
    end
end

function ControlPad:drawSpaceTile()
    -- low opacity originally
    local opacity = 0.4
    -- increase opacity
    if self:highlightNotes(9) then
        opacity = 1
    end

    local textStartY = self.y + 10
    local noteStartX = self.x + 10

    love.graphics.setColor(99 / 255, 155 / 255, 1, opacity)
    love.graphics.printf("spc", noteStartX + 3 + (4 * gTileSize), textStartY + 14, gTileSize, 'left')

    love.graphics.setColor(1, 1, 1, opacity)
    love.graphics.draw(gTextures['main'], gFrames['notes'][9],
        noteStartX + (4 * gTileSize), textStartY + 28)
end

function ControlPad:drawBackSpaceTile()
    -- low opacity originally
    local opacity = 1
    -- increase opacity
    if self:highlightNotes(9) then
        opacity = 1
    end

    local textStartY = self.y + 10
    local noteStartX = self.x + 10
    love.graphics.setColor(99 / 255, 155 / 255, 1, opacity)
    love.graphics.printf("back", noteStartX + 3 + (4 * gTileSize), textStartY + 60, gTileSize * 2, 'left')

    love.graphics.setColor(1, 1, 1, opacity)
    love.graphics.draw(gTextures['main'], gFrames['notes'][10],
        noteStartX + (4 * gTileSize), textStartY + 78)
end

function ControlPad:render()
    love.graphics.setColor(56 / 255, 56 / 255, 56 / 255, 234 / 255)
    love.graphics.rectangle('fill', self.x, self.y, self.padWidth, gTileSize * 4, 4)


    --love.graphics.setColor(1, 1, 1, 1)
    local textStartY = self.y + 10
    local noteStartX = self.x + 10
    love.graphics.setFont(gFonts['medium'])
    love.graphics.setColor(99 / 255, 155 / 255, 1, 1)
    love.graphics.printf("Notes", self.x, textStartY - 4, self.padWidth, 'center')


    for i = 0, (self.numNotes - 1) / 2 do
        -- low opacity originally
        local opacity = 0.4
        -- increase opacity
        if self:highlightNotes(i + 1) then
            opacity = 1
        end

        -- print note indexes above
        love.graphics.setColor(99 / 255, 155 / 255, 1, opacity)
        love.graphics.printf(tostring(i + 1), noteStartX + 3 + (i * gTileSize), textStartY + 14, gTileSize,
            'left')

        love.graphics.setColor(1, 1, 1, opacity)
        love.graphics.draw(gTextures['main'], gFrames['notes'][i + 1],
            noteStartX + (i * gTileSize), textStartY + 28)
    end

    -- draw space tile
    self:drawSpaceTile()

    for i = (self.numNotes) / 2, (self.numNotes - 1) do
        -- low opacity originally
        local opacity = 0.4
        -- increase opacity
        if self:highlightNotes(i + 1) then
            opacity = 1
        end
        -- print note indexes above
        love.graphics.setColor(99 / 255, 155 / 255, 1, opacity)
        love.graphics.printf(tostring(i + 1), noteStartX + 3 + ((i - self.numNotes / 2) * gTileSize),
            textStartY + 60,
            gTileSize,
            'left')

        love.graphics.setColor(1, 1, 1, opacity)
        love.graphics.draw(gTextures['main'], gFrames['notes'][i + 1],
            noteStartX + ((i - self.numNotes / 2) * gTileSize), textStartY + 78)
    end

    self:drawBackSpaceTile()


    if self.rectHighlighted and self.controlPadHighlightX then
        -- multiply so drawing white rect makes it brighter
        love.graphics.setBlendMode('add')

        love.graphics.setColor(1, 1, 1, 0.3)
        love.graphics.rectangle('fill', (self.controlPadHighlightX) * 32 + noteStartX,
            textStartY + self.controlPadHighlightY, 32, 32, 7)

        -- back to alpha
        love.graphics.setBlendMode('alpha')
    end
end
