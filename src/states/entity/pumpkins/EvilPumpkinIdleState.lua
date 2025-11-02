EvilPumpkinIdleState = Class{__includes = BaseState}

function EvilPumpkinIdleState:init(player,pumpkin)
    self.player = player
    self.pumpkin = pumpkin
    -- No animation system available; keep nil
    self.pumpkin.currentAnimation = nil

    self.waitTimer = 0
    self.waitPeriod = 1

end

function EvilPumpkinIdleState:update(dt)
    -- Always move toward the screen center until on-screen and near center
    local centerX = VIRTUAL_WIDTH / 2
    local centerY = VIRTUAL_HEIGHT / 2
    local dx = centerX - self.pumpkin.x
    local dy = centerY - self.pumpkin.y
    local distToCenter = math.sqrt(dx * dx + dy * dy)
    
    -- Keep moving toward center if we're far from it (off-screen or just entered)
    local onScreen = (self.pumpkin.x >= 0 and self.pumpkin.x <= VIRTUAL_WIDTH and
                      self.pumpkin.y >= 0 and self.pumpkin.y <= VIRTUAL_HEIGHT)
    
    -- If off-screen OR on-screen but far from center, keep moving
    if not onScreen or distToCenter > 100 then
        if distToCenter > 0 then
            local nx = dx / distToCenter
            local ny = dy / distToCenter
            self.pumpkin.x = self.pumpkin.x + nx * self.pumpkin.speed * dt
            self.pumpkin.y = self.pumpkin.y + ny * self.pumpkin.speed * dt
        end
    end
    
    -- Don't confine pumpkins at spawn, let them come in naturally
    local margin = 50  -- allow movement outside screen
    if self.pumpkin.x < -margin then
        self.pumpkin.x = -margin
    elseif self.pumpkin.x > VIRTUAL_WIDTH + margin then
        self.pumpkin.x = VIRTUAL_WIDTH + margin
    end
    if self.pumpkin.y < -margin then
        self.pumpkin.y = -margin
    elseif self.pumpkin.y > VIRTUAL_HEIGHT + margin then
        self.pumpkin.y = VIRTUAL_HEIGHT + margin
    end

    -- Only check for player proximity if this pumpkin can chase
    if self.pumpkin.isChaser then
        local diffX = math.abs(self.player.x - self.pumpkin.x)
        local diffY = math.abs(self.player.y - self.pumpkin.y)
        local threshold = 5 * 16

        if diffX < threshold and diffY < threshold then
            self.pumpkin:changeState('chasing')
            return
        end
    end

    -- Once on-screen and near center, transition to permanent behavior
    if onScreen and distToCenter <= 100 then
        -- Transition based on pumpkin type
        if self.pumpkin.isChaser and not self.pumpkin.isEater then
            -- Pure chaser - go straight to chasing
            self.pumpkin:changeState('chasing')
            return
        elseif self.pumpkin.isEater then
            -- Pure eater or hybrid - start eating pumpkins
            if self.pumpkin.playState and self.pumpkin.playState.yourPumpkins and 
               #self.pumpkin.playState.yourPumpkins.positions > 0 then
                self.pumpkin:changeState('eating')
                return
            end
        end
    end
end
