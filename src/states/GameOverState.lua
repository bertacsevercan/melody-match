GameOverState = Class { __includes = BaseState }

function GameOverState:init()

end

function GameOverState:enter(params)
    self.level = params.level
    self.maxLevel = params.maxLevel

    if self.level >= self.maxLevel then
        self.gameOverText = "YOU WIN!"
        self.levelsPassed = self.level
    else
        self.gameOverText = "GAME OVER!"
        self.levelsPassed = self.level - 1
    end
end

function GameOverState:update(dt)
    if love.keyboard.wasPressed('enter') or love.keyboard.wasPressed('return') then
        gStateMachine:change('start')
    end
end

function GameOverState:render()
    love.graphics.setFont(gFonts['large'])

    love.graphics.setColor(56 / 255, 56 / 255, 56 / 255, 234 / 255)
    love.graphics.rectangle('fill', VIRTUAL_WIDTH / 2 - 64, 64, 128, 136, 4)

    love.graphics.setColor(99 / 255, 155 / 255, 1, 1)
    love.graphics.printf(self.gameOverText, VIRTUAL_WIDTH / 2 - 64, 64, 128, 'center')
    love.graphics.setFont(gFonts['medium'])
    love.graphics.printf('Levels Passed: ' .. self.levelsPassed, VIRTUAL_WIDTH / 2 - 64, 140, 128, 'center')
    love.graphics.printf('Press Enter', VIRTUAL_WIDTH / 2 - 64, 180, 128, 'center')
end
