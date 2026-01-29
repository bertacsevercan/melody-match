MelodySheet = Class {}

function MelodySheet:init(position, playedNotes, game)
    self.x = position.x
    self.y = position.y
    self.playedNotes = playedNotes
    self.game = game
end

function MelodySheet:render()
    love.graphics.setColor(56 / 255, 56 / 255, 56 / 255, 234 / 255)
    love.graphics.rectangle('fill', self.x, self.y, 186, gTileSize * 2, 4)

    love.graphics.setColor(99 / 255, 155 / 255, 1, 1)
    love.graphics.setFont(gFonts['medium'])
    love.graphics.printf('Melody', self.x + 4, self.y + 4, 182, 'center')

    love.graphics.setColor(1, 1, 1, 1)
    for i = 1, self.game.melodyLen do
        love.graphics.rectangle('line', self.x + calculateSpacingX(self.game.melodyLen, i), self.y + 24, 32, 32, 4)
    end

    love.graphics.setColor(1, 1, 1, 1)
    for i, note in ipairs(self.playedNotes) do
        love.graphics.draw(gTextures['main'], gFrames['notes'][gNoteIndex[note]],
            self.x + calculateSpacingX(self.game.melodyLen, i), self.y + 24)
    end
end
