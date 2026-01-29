--
-- libraries
--
Class = require 'lib/class'

push = require 'lib/push'

-- used for timers and tweening
Timer = require 'lib/knife.timer'

--
-- our own code
--

-- utility
require 'src/StateMachine'
require 'src/Util'
require 'src/DebugGrid'

-- game pieces
require 'src/Board'
require 'src/Tile'
require 'src/ControlPad'
require 'src.MelodySheet'
require 'src.songs'
require 'src/Tutorial'


-- game states
require 'src/states/BaseState'
require 'src/states/BeginGameState'
require 'src/states/GameOverState'
require 'src/states/PlayState'
require 'src/states/StartState'
require 'src/states/TutorialState'

gSounds = {
    ['music'] = love.audio.newSource('sounds/music.mp3', 'static'),
    ['select'] = love.audio.newSource('sounds/select.wav', 'static'),
    ['error'] = love.audio.newSource('sounds/error.wav', 'static'),
    ['match'] = love.audio.newSource('sounds/match.wav', 'static'),
    ['clock'] = love.audio.newSource('sounds/clock.wav', 'static'),
    ['game-over'] = love.audio.newSource('sounds/game-over.wav', 'static'),
    ['next-level'] = love.audio.newSource('sounds/next-level.wav', 'static'),
    ['melody-complete'] = love.audio.newSource('sounds/melody-complete.wav', 'static'),
    -- music-notes
    ['c4'] = love.audio.newSource('sounds/c4.wav', 'static'),
    ['c4-broken'] = love.audio.newSource('sounds/c4-broken.wav', 'static'),
    ['d4'] = love.audio.newSource('sounds/d4.wav', 'static'),
    ['d4-broken'] = love.audio.newSource('sounds/d4-broken.wav', 'static'),
    ['e4'] = love.audio.newSource('sounds/e4.wav', 'static'),
    ['e4-broken'] = love.audio.newSource('sounds/e4-broken.wav', 'static'),
    ['f4'] = love.audio.newSource('sounds/f4.wav', 'static'),
    ['f4-broken'] = love.audio.newSource('sounds/f4-broken.wav', 'static'),
    ['g4'] = love.audio.newSource('sounds/g4.wav', 'static'),
    ['g4-broken'] = love.audio.newSource('sounds/g4-broken.wav', 'static'),
    ['a4'] = love.audio.newSource('sounds/a4.wav', 'static'),
    ['a4-broken'] = love.audio.newSource('sounds/a4-broken.wav', 'static'),
    ['b4'] = love.audio.newSource('sounds/b4.wav', 'static'),
    ['b4-broken'] = love.audio.newSource('sounds/b4-broken.wav', 'static'),
    ['c5'] = love.audio.newSource('sounds/c5.wav', 'static'),
    ['c5-broken'] = love.audio.newSource('sounds/c5-broken.wav', 'static'),
}

gNotes = {
    'c4', 'd4', 'e4', 'f4', 'g4', 'a4', 'b4', 'c5', 'empty'
}

gNoteIndex = {
    ['c4'] = 1,
    ['d4'] = 2,
    ['e4'] = 3,
    ['f4'] = 4,
    ['g4'] = 5,
    ['a4'] = 6,
    ['b4'] = 7,
    ['c5'] = 8,
    ['empty'] = 9,
}


gTextures = {
    ['main'] = love.graphics.newImage('graphics/match3.png'),
    ['background'] = love.graphics.newImage('graphics/background.png'),
}

gFrames = {

    -- divided into sets for each tile type in this game, instead of one large
    -- table of Quads
    ['tiles'] = GenerateTileQuads(gTextures['main']),
    ['notes'] = {}
}

gTileSize = 32

table.insert(gFrames['notes'], gFrames['tiles'][3][3])  -- c4
table.insert(gFrames['notes'], gFrames['tiles'][2][3])  -- d4
table.insert(gFrames['notes'], gFrames['tiles'][6][3])  -- e4
table.insert(gFrames['notes'], gFrames['tiles'][9][3])  -- f4
table.insert(gFrames['notes'], gFrames['tiles'][11][3]) -- g4
table.insert(gFrames['notes'], gFrames['tiles'][12][3]) -- a4
table.insert(gFrames['notes'], gFrames['tiles'][17][3]) -- b4
table.insert(gFrames['notes'], gFrames['tiles'][1][3])  -- c5
table.insert(gFrames['notes'], gFrames['tiles'][14][4]) -- empty
table.insert(gFrames['notes'], gFrames['tiles'][8][2])  -- backspace
table.insert(gFrames['notes'], gFrames['tiles'][18][1]) -- hidden


-- this time, we're keeping our fonts in a global table for readability
gFonts = {
    ['small'] = love.graphics.newFont('fonts/font.ttf', 8),
    ['medium'] = love.graphics.newFont('fonts/font.ttf', 16),
    ['large'] = love.graphics.newFont('fonts/font.ttf', 32)
}
