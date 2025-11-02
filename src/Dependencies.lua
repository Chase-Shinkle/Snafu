Class = require 'lib/class'

push = require 'lib/push'


Timer = require 'lib/knife.timer'

require 'src/StateMachine'
require 'src/Util'

require 'src/constants'

require 'src/states/game/BaseState'
require 'src/states/game/StartState'
require 'src/states/game/BeginGameState'
require 'src/states/game/PlayState'
require 'src/states/game/GameOverState'

require 'src/states/entity/PlayerIdleState'
require 'src/states/entity/PlayerWalkingState'

require 'src/states/entity/pumpkins/EvilPumpkinChasingState'
require 'src/states/entity/pumpkins/EvilPumpkinIdleState'
require 'src/states/entity/pumpkins/EvilPumpkinEatingState'

require 'src/Entity'
require 'src/Player'
require 'src/EvilPumpkins'
require 'src/YourPumpkins'
require 'src/Projectile'
 
gFonts = {
    ['small'] = love.graphics.newFont('fonts/Haunted_House.ttf',8),
    ['medium'] = love.graphics.newFont('fonts/Haunted_House.ttf',16),
    ['large'] = love.graphics.newFont('fonts/Haunted_House.ttf',32),
    ['title'] = love.graphics.newFont('fonts/Haunted_House.ttf',48)
}
gTextures = {
    ['pumpkins'] = love.graphics.newImage('graphics/pumpkinsheet.png'),
    ['witch'] = love.graphics.newImage('graphics/pumpkinWitch.png'),
    ['title'] = love.graphics.newImage('graphics/titleScreen.png'),
    ['filler'] = love.graphics.newImage('graphics/filler.png'),
    ['crosshair'] = love.graphics.newImage('graphics/Pumpkin_Cross.png'),
    ['stage'] = love.graphics.newImage('graphics/stage.png'),
    ['throwingPumpkin'] = love.graphics.newImage('graphics/throwingPumpkin.png'),
    ['particle'] = love.graphics.newImage('graphics/particle.png'),
    ['evilPumpkin'] = love.graphics.newImage('graphics/evilPumpkins.png')
}



-- Set pixel-perfect filtering for each texture
gTextures['pumpkins']:setFilter('nearest', 'nearest')
gTextures['witch']:setFilter('nearest', 'nearest')
gTextures['crosshair']:setFilter('nearest', 'nearest')
gTextures['throwingPumpkin']:setFilter('nearest', 'nearest')
gTextures['stage']:setFilter('nearest', 'nearest')
gTextures['particle']:setFilter('nearest', 'nearest')
gFonts['small']:setFilter('nearest', 'nearest')
gFonts['medium']:setFilter('nearest', 'nearest')
gFonts['large']:setFilter('nearest', 'nearest')
gFonts['title']:setFilter('nearest', 'nearest')

gFrames = {
    ['noramlPumpkin'] = GenerateQuadsPumpkins(gTextures['pumpkins']),
    ['witchStanding'] = love.graphics.newQuad(29, 1, 25, 43, gTextures['witch']:getDimensions()),
    ['witchFlying'] = love.graphics.newQuad(72, 1, 35, 39, gTextures['witch']:getDimensions()),
    ['crosshair'] = love.graphics.newQuad(0, 0, 32, 32, gTextures['crosshair']:getDimensions()),
    ['throwingPumpkin'] = love.graphics.newQuad(0,0,32,32,gTextures['throwingPumpkin']:getDimensions()),
    ['evilPumpkin'] = GenerateQuadsEvilPumpkins(gTextures['evilPumpkin'])
}

gSounds = {
    ['throw'] = love.audio.newSource('sounds/Fireball.wav', 'static'),
    ['hit'] = love.audio.newSource('sounds/GirlHit 2.wav', 'static'),
    ['uproot'] = love.audio.newSource('sounds/Uproot2.wav', 'static'),
    ['menu-switch'] = love.audio.newSource('sounds/menuswitch.wav', 'static'),
    ['menu-music'] = love.audio.newSource('sounds/spookymenu.mp3', 'stream'),
    ['background-music'] = love.audio.newSource('sounds/spookyv2.mp3', 'stream'),
    ['water'] = love.audio.newSource('sounds/water2.wav', 'static'),
    ['transition'] = love.audio.newSource('sounds/teleport2.wav', 'static'),
    ['select'] = love.audio.newSource('sounds/select.wav', 'static'),
    ['eating'] = love.audio.newSource('sounds/eating.wav', 'static')

}
