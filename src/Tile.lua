Tile = Class {}

function Tile:init(x, y, note)
    -- board positions
    self.gridX = x
    self.gridY = y

    -- coordinate positions
    self.x = (self.gridX - 1) * 32
    self.y = (self.gridY - 1) * 32

    self.note = note
end

function Tile:render(x, y)
    -- draw shadow
    love.graphics.setColor(34 / 255, 32 / 255, 52 / 255, 1)
    love.graphics.draw(gTextures['main'], gFrames['notes'][self.note],
        self.x + x + 2, self.y + y + 2)

    -- draw tile itself
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(gTextures['main'], gFrames['notes'][self.note],
        self.x + x, self.y + y)
end
