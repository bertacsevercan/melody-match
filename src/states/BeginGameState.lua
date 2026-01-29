BeginGameState = Class { __includes = BaseState }

function BeginGameState:init()
    -- start our transition alpha at full, so we fade in
    self.transitionAlpha = 1

    -- start our level # label off-screen
    self.levelLabelY = -64

    self.game = {}
end

function BeginGameState:enter(def)
    -- grab level, score # from the def we're passed
    self.level = def.level == nil and 1 or def.level

    self.song = randomMelody(math.min(4 + math.floor(self.level / 5), 6)) --SONGS[self.level]
    self.numNotes = #self.song.notes[1]

    -- game table that has all the necessary data
    self.game = {
        ["level"] = self.level,
        ["timer"] = 100,               --math.max(90, 90 + (self.level - 1) * 15),
        ["melodyLen"] = self.numNotes, --math.random(3, math.min(5, numRows)),
        ["highlightedRow"] = #self.song.notes,
        ["levelFinished"] = false,
        ["song"] = self.song,
        ["maxLevel"] = 15
    }

    self.board = Board(BOARD_START_X, BOARD_START_Y, self.game)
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
                [self] = { levelLabelY = VIRTUAL_HEIGHT / 2 - 8 }
            })

            -- after that, pause for one second with Timer.after
                :finish(function()
                    Timer.after(1, function()
                        -- then, animate the label going down past the bottom edge
                        Timer.tween(0.25, {
                            [self] = { levelLabelY = VIRTUAL_HEIGHT + 30 }
                        })

                        -- once that's complete, we're ready to play!
                            :finish(function()
                                gStateMachine:change('play', {
                                    game = self.game,
                                    board = self.board
                                })
                            end)
                    end)
                end)
        end)
end

function BeginGameState:update(dt)
    Timer.update(dt)
end

function BeginGameState:render()
    -- render board of tiles
    self.board:render()

    -- render Level # label and background rect
    love.graphics.setColor(95 / 255, 205 / 255, 228 / 255, 200 / 255)
    love.graphics.rectangle('fill', 0, self.levelLabelY - 8, VIRTUAL_WIDTH, 48)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.setFont(gFonts['medium'])
    love.graphics.printf('Level ' .. tostring(self.level) .. " - " .. self.song.name,
        0, self.levelLabelY + 10, VIRTUAL_WIDTH, 'center')

    -- our transition foreground rectangle
    love.graphics.setColor(1, 1, 1, self.transitionAlpha)
    love.graphics.rectangle('fill', 0, 0, VIRTUAL_WIDTH, VIRTUAL_HEIGHT)
end
