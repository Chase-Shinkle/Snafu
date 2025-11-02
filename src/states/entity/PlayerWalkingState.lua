PlayerWalkingState = Class{__includes = BaseState}

function PlayerWalkingState:init(player)
    self.player = player
    -- No animation system available here; ensure currentAnimation is nil or a simple stub
    self.player.currentAnimation = nil
end

function PlayerWalkingState:update(dt)
    -- gather input for thrusting (top-down, Asteroids-like)
    local ix, iy = 0, 0
    if love.keyboard.isDown('a') then ix = ix - 1 end
    if love.keyboard.isDown('d') then ix = ix + 1 end
    if love.keyboard.isDown('w') then iy = iy - 1 end
    if love.keyboard.isDown('s') then iy = iy + 1 end

    if ix ~= 0 or iy ~= 0 then
        -- apply thrust in the input direction
        self.player:applyThrust(ix, iy, dt)
        -- update facing from horizontal input
        if ix < 0 then
            self.player.direction = 'right'
        elseif ix > 0 then
            self.player.direction = 'left'
        end
        -- set flying quad while moving
        if self.player.flyingQuad then
            self.player.currentQuad = self.player.flyingQuad
        end
    else
        -- no input: if nearly stopped, switch to idle
        local speed = math.sqrt(self.player.dx * self.player.dx + self.player.dy * self.player.dy)
        if speed < 10 then
            self.player.dx = 0
            self.player.dy = 0
            self.player:changeState('idle')
        end
    end
end