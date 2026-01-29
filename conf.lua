function love.conf(t)
    t.version = "11.4"         -- Required for love.js compatibility
    t.window.width = 800       -- Fixed width (required)
    t.window.height = 600      -- Fixed height (required)
    t.window.title = "Melody Match"
    t.modules.thread = false   -- Disable if using threads
    t.modules.joystick = false -- If unused
    t.modules.physics = false  -- If unused

    -- Reduce memory pressure
    t.console = false
end
