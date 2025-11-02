local love = require('love')

Projectile = Class{__includes = Entity}

function Projectile:init(def)
    -- Pass modified def to parent Entity init
    def.width = 16
    def.height = 16
    def.texture = 'throwingPumpkin'
    def.quad = gFrames['throwingPumpkin']
    def.scaleX = .5
    def.scaleY = .5
    
    Entity.init(self, def)
    
    -- Movement vector
    self.dx = def.dx or 0
    self.dy = def.dy or 0
    
    -- Track when projectile should be removed
    self.remove = false
    
    -- Store reference to playState for enemy access
    self.playState = def.playState
    
    -- Movement speed (pixels per second)
    self.speed = 300
    
    -- Initial rotation based on direction
    self.rotation = math.atan2(self.dy, self.dx)
end
function Projectile:update(dt)
    -- Apply velocity scaled by speed
    self.x = self.x + self.dx * self.speed * dt
    self.y = self.y + self.dy * self.speed * dt
    
    -- Update rotation (add small spin effect)
    self.rotation = self.rotation + 10 * dt
    
    -- Remove projectile if it goes off screen
    if self.x < 0 or self.x > VIRTUAL_WIDTH or self.y < 0 or self.y > VIRTUAL_HEIGHT then
        self.remove = true
    end
    
    -- Check collision with any enemy pumpkins
    if self.playState then
        for _, pumpkin in ipairs(self.playState.pumpkins) do
            if self:collides(pumpkin) then
                -- Initialize health if not set
                pumpkin.hitPoints = pumpkin.hitPoints or 3
                -- Reduce health
                pumpkin.hitPoints = pumpkin.hitPoints - 1
                
                -- If pumpkin dies
                if pumpkin.hitPoints <= 0 then
                    -- Award points for kill
                    gSounds['eating']:setLooping(true)
                    gSounds['eating']:stop()
                    self.playState.score = self.playState.score + 100
                    
                    -- Find and remove the dead pumpkin
                    for i = #self.playState.pumpkins, 1, -1 do
                        if self.playState.pumpkins[i] == pumpkin then
                            table.remove(self.playState.pumpkins, i)
                            break
                        end
                    end
                end
                
                -- Remove projectile after hitting
                self.remove = true
                break
            end
        end
    end
end

function Projectile:render()
    -- Call base Entity render which handles rotation and quad drawing
    Entity.render(self)
end

function Projectile:collides(target)
    -- Get scaled dimensions
    local scaledWidth = self.width * self.scaleX
    local scaledHeight = self.height * self.scaleY
    local targetWidth = target.width * (target.scaleX or 1)
    local targetHeight = target.height * (target.scaleY or 1)
    
    -- Simple AABB collision check with scaled dimensions
    return not (self.x + scaledWidth < target.x or 
                target.x + targetWidth < self.x or
                self.y + scaledHeight < target.y or
                target.y + targetHeight < self.y)
end
