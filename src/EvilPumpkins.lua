local love = require('love')

EvilPumpkins = Class{__includes = Entity}

function EvilPumpkins:init(def)
    Entity.init(self, def)

    -- default visual scale
    self.scaleX = 1.5
    self.scaleY = 1.5

    -- gameplay properties
    self.health = def.health or 1  -- health for damaging player pumpkins
    self.hitPoints = 3  -- hits needed to destroy this pumpkin
    self.damage = def.damage or 1
    self.speed = PUMPKIN_SPEED
    -- reference to player; PlayState should assign this when spawning
    self.player = def.player or nil

    -- Pumpkin-specific state machine will be created by PlayState (so it can pass player reference)
end

-- Use Entity:render() for drawing
function EvilPumpkins:render()
    Entity.render(self)
end
