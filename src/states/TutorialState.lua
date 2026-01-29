TutorialState = Class { __includes = BaseState }

function TutorialState:init()
    -- start our transition alpha at full, so we fade in
    self.transitionAlpha = 1
    self.game = {}

    self.x = VIRTUAL_WIDTH / 2 - 100
    self.y = VIRTUAL_HEIGHT

    self.readyToPlay = false
end

function TutorialState:enter(def)
    self.level = 1

    self.song = randomMelody(math.min(4 + math.floor(self.level / 5), 6)) --SONGS[self.level]
    self.numNotes = #self.song.notes[1]

    -- game table that has all the necessary data
    self.game = {
        ["level"] = self.level,
        ["timer"] = 100, --math.max(90, 90 + (self.level - 1) * 15),
        ["melodyLen"] = self.numNotes,
        ["highlightedRow"] = #self.song.notes,
        ["levelFinished"] = false,
        ["song"] = self.song,
        ["maxLevel"] = 15
    }

    self.board = Board(BOARD_START_X, BOARD_START_Y, self.game)

    self.tutorial = Tutorial(self.x, self.y, true)

    local playedNotes = {}
    self.controlsX = self.x + 100
    self.controlPad = ControlPad(playedNotes, self.board, self.game, { x = self.controlsX, y = self.y })
    self.melodySheet = MelodySheet({ x = self.controlsX, y = self.y }, playedNotes, self.game)

    --
    -- animate our white screen fade-in, then animate a drop-down with
    -- the level text
    --

    -- first, over a period of 1 second, transition our alpha to 0
    Timer.tween(1, {
        [self] = { transitionAlpha = 0 }
    })

    -- once that's finished, start a transition of our text label to
    -- the center of the screen over 0.25 seconds
        :finish(function()
            Timer.tween(0.25, {
                [self.tutorial] = { y = VIRTUAL_HEIGHT / 2 - 50 },
                [self.controlPad] = { y = VIRTUAL_HEIGHT / 2 - 50 },
                [self.melodySheet] = { y = VIRTUAL_HEIGHT / 2 - 120 },
            })
                :finish(function()
                    self.readyToPlay = true
                end)
        end)
end

function TutorialState:update(dt)
    Timer.update(dt)

    self.controlPad:update()

    if self.readyToPlay and (love.keyboard.wasPressed('return') or love.keyboard.wasPressed('enter')) then
        Timer.tween(0.25, {
            [self.tutorial] = { y = VIRTUAL_HEIGHT },
            [self.controlPad] = { y = VIRTUAL_HEIGHT },
            [self.melodySheet] = { y = VIRTUAL_HEIGHT },
        }):finish(function()
            gStateMachine:change('begin-game', {
                level = 1
            })
        end)
    end
end

function TutorialState:render()
    self.tutorial:render()
    self.melodySheet:render()
    self.controlPad:render()

    love.graphics.setFont(gFonts['medium'])


    if self.readyToPlay then
        -- draw rect behind text
        love.graphics.setColor(56 / 255, 56 / 255, 56 / 255, 234 / 255)
        love.graphics.rectangle('fill', self.x - 76, VIRTUAL_HEIGHT / 2 - 120, 150, 58, 6)

        love.graphics.setColor(99 / 255, 155 / 255, 1, 1)

        -- draw Start text
        love.graphics.printf('How To Play', self.x - 52, self.y / 6, 100, 'center')

        -- draw rect behind text
        love.graphics.setColor(56 / 255, 56 / 255, 56 / 255, 234 / 255)
        love.graphics.rectangle('fill', self.x + 20, self.y - 60, 150, 48, 6)

        love.graphics.setColor(99 / 255, 155 / 255, 1, 1)
        love.graphics.printf('Press \'Enter\' to start!', self.x + 4, self.y - 50, 182,
            'center')
    end

    -- our transition foreground rectangle
    love.graphics.setColor(1, 1, 1, self.transitionAlpha)
    love.graphics.rectangle('fill', 0, 0, VIRTUAL_WIDTH, VIRTUAL_HEIGHT)
end
