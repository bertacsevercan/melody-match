DebugGrid = Class {}

function DebugGrid:init(width, height, divider)
    self.width = width
    self.height = height
    self.divider = divider

    self.fontSize = 16
end

function DebugGrid:getMousePosition()
    local x, y = love.mouse.getPosition()

    -- if using push library
    local mx, my = push:toGame(x, y)

    local mxNormal = math.floor(mx) --/ self.divider)
    local myNormal = math.floor(my) --/ self.divider)

    return mxNormal, myNormal
end

function DebugGrid:render()
    local mx, my = self:getMousePosition()

    -- semi-transparent color
    love.graphics.setColor(1, 1, 1, 0.5)

    -- coordinates (x,y)
    love.graphics.printf(mx .. "," .. my, mx - 10, my - 10, 100, 'center')

    -- horizontal lines
    for y = 0, self.height, self.divider do
        love.graphics.line(0, y, self.width, y)
    end

    -- vertical lines
    for x = 0, self.width, self.divider do
        love.graphics.line(x, 0, x, self.height)
    end
end
