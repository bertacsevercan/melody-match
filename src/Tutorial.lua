Tutorial = Class {}

function Tutorial:init(x, y, isBeginGame)
    self.x = x
    self.y = y
    self.isBeginGame = isBeginGame ~= nil

    self.howToX = isBeginGame and self.x - 100 or self.x
end

function Tutorial:render()
    -- GUI text
    love.graphics.setColor(56 / 255, 56 / 255, 56 / 255, 234 / 255)
    love.graphics.rectangle('fill', self.howToX, self.y, 186, gTileSize * 4, 4)

    love.graphics.setColor(99 / 255, 155 / 255, 1, 1)

    if not self.isBeginGame then
        love.graphics.setFont(gFonts['medium'])
        love.graphics.printf('How to Play', self.howToX + 4, self.y + 4, 182, 'center')
    end

    love.graphics.setFont(gFonts['small'])

    love.graphics.printf('Match the melody you hear!', self.howToX + 4, self.y + 24, 182, 'center')

    love.graphics.printf('Press the keys on top of the notes or use the mouse to play a note.', self.howToX + 4,
        self.y + 44,
        182, 'center')
    love.graphics.printf('Press \'Space\' to hit a silent note in the melody.', self.howToX + 4, self.y + 74, 182,
        'center')
    love.graphics.printf('Press \'Backspace\' to remove a played note.', self.howToX + 4, self.y + 104, 182,
        'center')

    --[[  -- fade in out the text for the below for attention
    love.graphics.setColor(99 / 255, 155 / 255, 1, self.fadeOpacity)

    if self.game.songPlaying then
        love.graphics.printf('Now Playing!', 20, 80, 182, 'center')
    else
        love.graphics.printf('Press \'Enter\' to Listen Again!', 20, 72, 182, 'center')
    end

    love.graphics.setColor(99 / 255, 155 / 255, 1, 1) ]]
end
