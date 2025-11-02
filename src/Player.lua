Player = Class{__includes = Entity}

function Player:init(def)
    -- add player-specific rendering properties to def before calling Entity init
    def.scaleX = .75
    def.scaleY = .75-- will be flipped by direction
    def.quad = def.standingQuad  -- start with standing pose

    -- initialize base entity fields
    Entity.init(self, def)

    -- player-specific properties
    self.direction = 'right'    -- facing direction
    self.acceleration = def.acceleration or 300  -- pixels/sec^2
    self.maxSpeed = def.maxSpeed or 140         -- pixels/sec
    self.drag = def.drag or 0.9                 -- damping per second (0-1)

    -- sprite states
    self.standingQuad = def.standingQuad
    self.flyingQuad = def.flyingQuad

    -- state machine for player-specific states
    self.stateMachine = StateMachine{
        ['idle'] = function() return PlayerIdleState(self) end,
        ['walking'] = function() return PlayerWalkingState(self) end
    }

    -- start in idle
    self:changeState('idle')
end

-- Apply thrust in the given direction (ax,ay can be -1..1). dt required for frame-rate independence.
function Player:applyThrust(ax, ay, dt)
    local mag = math.sqrt(ax*ax + ay*ay)
    if mag > 0 then
        ax = ax / mag
        ay = ay / mag

        self.dx = self.dx + ax * self.acceleration * dt
        self.dy = self.dy + ay * self.acceleration * dt

        -- clamp to max speed
        local s = math.sqrt(self.dx * self.dx + self.dy * self.dy)
        if s > self.maxSpeed then
            local scale = self.maxSpeed / s
            self.dx = self.dx * scale
            self.dy = self.dy * scale
        end
    end
end

function Player:update(dt)
    -- apply simple damping so player glides and slowly loses speed
    local speed = math.sqrt(self.dx * self.dx + self.dy * self.dy)
    if speed > 0 then
        -- reduce velocity by fraction per second (frame-rate independent)
        local factor = math.max(0, 1 - self.drag * dt)
        self.dx = self.dx * factor
        self.dy = self.dy * factor
    end

    -- update quad based on movement speed
    self.quad = speed > 1 and self.flyingQuad or self.standingQuad

    -- update scale based on direction (flips sprite)
    self.scaleX = self.direction == 'right' and .75 or -.75

    -- clamp to virtual screen bounds so player doesn't drift off-screen
    if self.x < 0 then self.x = 0; self.dx = 0 end
    if self.y < 0 then self.y = 0; self.dy = 0 end
    if self.x > VIRTUAL_WIDTH - self.width then 
        self.x = VIRTUAL_WIDTH - self.width
        self.dx = 0 
    end
    if self.y > VIRTUAL_HEIGHT - self.height then 
        self.y = VIRTUAL_HEIGHT - self.height
        self.dy = 0 
    end


    self.x = self.x + self.dx * dt
    self.y = self.y + self.dy * dt

    -- run state machine last (after physics)
    Entity.update(self, dt)
end

function Player:render()
    Entity.render(self)
end