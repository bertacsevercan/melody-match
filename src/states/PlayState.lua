PlayState = Class { __includes = BaseState }

NUM_ROWS = 4

function PlayState:init()
    -- start our transition alpha at full, so we fade in
    self.transitionAlpha = 1

    self.game = {}

    self.numNotes = 4

    -- notes played
    self.playedNotes = {}

    self.fadeOpacity = 1

    self:fadeInOut()

    self.pause = false


    Timer.every(20, function()
        if not self.pause and not self.game.songPlaying then
            self:fadeInOut()
        end
    end)

    self.levelLabelY = -64


    gSounds['music']:setVolume(0.1)
    gSounds['error']:setVolume(0.4)
end

function PlayState:fadeInOut()
    Timer.every(1, function()
        Timer.tween(0.5, {
            [self] = { fadeOpacity = 0.5 }
        }):finish(function()
            Timer.tween(0.2, {
                [self] = { fadeOpacity = 1 }
            })
        end)
    end):limit(5)
end

function PlayState:enter(params)
    -- get the game data
    self.game = params.game

    self.song = self.game.song
    -- randomMelody(math.min(4 + math.floor(self.game.level / 10), 6)) --SONGS[self.game.level]
    self.numNotes = #self.song.notes[1]

    --self.game.prevMelody = nil
    self.game.melodyLen = self.numNotes
    self.game.highlightedRow = NUM_ROWS
    -- timer of the game
    self:timerCountBackwards()
    -- spawn a board and place it toward the right
    self.board = params.board
    -- spawn the control pad with the notes
    self.controlPad = ControlPad(self.playedNotes, self.board, self.game)
    -- spawn the melody sheet that shows played notes
    --self.melodySheet = MelodySheet(self.playedNotes, self.game)
    self.game.playedNotes = self.playedNotes

    self.songStep = 0.50
    self.songTimer = 0
    self.songCol = 1
    self.songRow = 1

    self.tutorial = Tutorial(HOW_TO_START_X, HOW_TO_START_Y)


    self.game.songPlaying = true
end

function PlayState:timerCountBackwards()
    -- subtract 1 from timer every second

    Timer.every(1, function()
        if not self.pause then
            self.game.timer = self.game.timer - 1

            -- play warning sound on timer if we get low
            if self.game.timer <= 5 then
                gSounds['clock']:play()
            end
        end
    end)
end

function PlayState:playSong(dt, stopCol)
    local _stopCol = stopCol == nil and #self.song.notes or ((NUM_ROWS - stopCol) + 1)
    self.songTimer = self.songTimer + dt

    while self.songTimer >= self.songStep and self.game.songPlaying do
        self.songTimer = self.songTimer - self.songStep
        local note = self.song.notes[self.songCol][self.songRow]
        --print(self.songCol)
        if note ~= -1 then
            love.audio.stopAndPlay(gSounds[gNotes[note]])
        end

        self.songRow = self.songRow + 1

        if self.songRow == #self.song.notes[1] + 1 then
            self.songCol = self.songCol + 1
            self.songRow = 1
            if self.songCol == _stopCol + 1 then
                self.songCol = 1
                self.game.songPlaying = false
            end
        end
    end
end

function PlayState:update(dt)
    if love.keyboard.wasPressed('escape') then
        gSounds["select"]:play()
        self.pause = not self.pause

        if self.pause then
            gSounds['music']:pause()
            Timer.tween(0.25, {
                [self] = { levelLabelY = VIRTUAL_HEIGHT / 2 - 8 }
            })
        else
            gSounds['music']:play()
            Timer.tween(0.25, {
                [self] = { levelLabelY = -64 }

            })
        end
        --love.event.quit()
    end


    if not self.pause then
        if love.keyboard.wasPressed('return') or love.keyboard.wasPressed('enter') then
            self.game.songPlaying = true
            self:fadeInOut()
        end

        -- restart game if timer runs out
        self:gameOver()
        -- go to next level if we surpass score goal
        self:nextLevel()
        -- controls
        self.controlPad:update()
        -- play song
        if self.game.songPlaying then
            self:playSong(dt, self.game.highlightedRow)
        end
    end
    --timer
    Timer.update(dt)
end

function PlayState:renderPauseLabel()
    love.graphics.setColor(95 / 255, 205 / 255, 228 / 255, 200 / 255)
    love.graphics.rectangle('fill', 0, self.levelLabelY - 8, VIRTUAL_WIDTH, 48)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.setFont(gFonts['medium'])
    love.graphics.printf('Game Paused', 0, self.levelLabelY + 10, VIRTUAL_WIDTH, 'center')
end

function PlayState:gameOver()
    -- go back to start if time runs out
    if self.game.timer <= 0 then
        -- clear timers from prior PlayStates
        Timer.clear()

        gSounds['game-over']:play()

        gStateMachine:change('game-over', {
            level = self.game.level,
            maxLevel = self.game.maxLevel
        })
    end
end

function PlayState:nextLevel()
    -- go to next level if we surpass score goal
    if self.game.levelFinished then
        -- clear timers from prior PlayStates
        -- always clear before you change state, else next state's timers
        -- will also clear!
        Timer.clear()

        gSounds['next-level']:play()

        if self.game.level + 1 >= self.game.maxLevel then
            gStateMachine:change('game-over', {
                level = self.game.level,
                maxLevel = self.game.level
            })
        else
            -- change to begin game state with new level (incremented)
            gStateMachine:change('begin-game', {
                level = self.game.level + 1,
            })
        end
    end
end

function PlayState:renderGUI()
    -- GUI text
    love.graphics.setColor(56 / 255, 56 / 255, 56 / 255, 234 / 255)
    love.graphics.rectangle('fill', 16, 16, 186, 116, 4)

    love.graphics.setColor(99 / 255, 155 / 255, 1, 1)
    love.graphics.setFont(gFonts['medium'])
    love.graphics.printf('Level: ' .. tostring(self.game.level), 20, 24, 182, 'center')
    love.graphics.printf(tostring(self.song.name), 20, 52, 182, 'center')

    -- fade in out the text for the below for attention
    love.graphics.setColor(99 / 255, 155 / 255, 1, self.fadeOpacity)

    if self.game.songPlaying then
        love.graphics.printf('Now Playing!', 20, 80, 182, 'center')
    else
        love.graphics.printf('Press \'Enter\' to Listen Again!', 20, 72, 182, 'center')
    end

    love.graphics.setColor(99 / 255, 155 / 255, 1, 1)

    love.graphics.printf('Timer: ' .. tostring(self.game.timer), 20, 108, 182, 'center')
end

function PlayState:render()
    -- render board of tiles
    self.board:render()
    -- render control pad
    self.controlPad:render()

    self:renderGUI()
    self.tutorial:render()

    self:renderPauseLabel()
end
