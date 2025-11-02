EvilPumpkinChasingState = Class{__includes = BaseState}

function EvilPumpkinChasingState:init(player, pumpkin)
    self.pumpkin = pumpkin
    self.player = player
    

    gSounds['eating']:setLooping(true)
    gSounds['eating']:stop()
end

function EvilPumpkinChasingState:update(dt)

    local dx = self.player.x - self.pumpkin.x
    local dy = self.player.y - self.pumpkin.y
    local dist = math.sqrt(dx * dx + dy * dy)
    local threshold = 5 * 16

    -- if player is too far and we're a hybrid, go back to eating
    if dist > threshold then
        if self.pumpkin.isEater then
            -- Hybrid type - go back to eating pumpkins when player is far
            self.pumpkin:changeState('eating')
            return
        end
        -- Pure chaser - keep chasing, don't change state
    end

    -- move pumpkin towards player, avoid division by zero
    if dist > 0 then
        local nx = dx / dist
        local ny = dy / dist
        local speed = self.pumpkin.speed
        self.pumpkin.x = self.pumpkin.x + nx * speed * dt
        self.pumpkin.y = self.pumpkin.y + ny * speed * dt
    end

end
