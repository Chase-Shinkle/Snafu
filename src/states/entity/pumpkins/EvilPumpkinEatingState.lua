local love = require('love')

EvilPumpkinEatingState = Class{__includes = BaseState}

function EvilPumpkinEatingState:init(player, pumpkin)
    self.pumpkin = pumpkin
    self.player = player
    
    -- keep track of current target
    self.targetPumpkin = nil
    -- how close we need to be to damage a pumpkin
    self.attackRange = 16
    -- track eating progress
    self.eatingTime = 0
    self.timeToEat = 1  -- takes 3 seconds to eat a pumpkin
    self.isEating = false
    
    -- create particle system for eating animation - copied from PlayState's working system
    self.pSystem = love.graphics.newParticleSystem(love.graphics.newImage('graphics/particle.png'), 128)
    -- particles fall down slightly and fade
    self.pSystem:setParticleLifetime(0.6, 1)
    self.pSystem:setLinearAcceleration(-10, 40, 10, 120)
    self.pSystem:setEmissionArea('normal', 4, 4)
    -- orange particles that fade to transparent (more transparent)
    self.pSystem:setColors(
        1.0, 0.5, 0.0, 0.4,  -- start: bright orange, more transparent
        1.0, 0.4, 0.0, 0.0   -- end: orange, fully transparent
    )
    -- number of particles to emit per burst (reduced rate)
    self.particlesPerEmit = 3
end

function EvilPumpkinEatingState:findClosestPumpkin()
    -- Get reference to the protected pumpkins
    if not self.pumpkin.playState or not self.pumpkin.playState.yourPumpkins then
        return nil
    end

    local yourPumpkins = self.pumpkin.playState.yourPumpkins.positions
    local closestDist = math.huge
    local closestPumpkin = nil

    -- Find the closest pumpkin that's still alive and valid
    for _, target in ipairs(yourPumpkins) do
        -- Make sure target has all required properties and is alive
        if target and 
           target.x and target.y and -- has valid position
           target.health and target.health > 0 and -- is alive
           type(target.x) == "number" and type(target.y) == "number" then -- positions are numbers
            
            -- Calculate distance
            local dx = target.x - self.pumpkin.x
            local dy = target.y - self.pumpkin.y
            local dist = math.sqrt(dx * dx + dy * dy)

            -- Ignore targets that are too far off screen
            local margin = 100
            if target.x >= -margin and target.x <= VIRTUAL_WIDTH + margin and
               target.y >= -margin and target.y <= VIRTUAL_HEIGHT + margin then
                
                if dist < closestDist then
                    closestDist = dist
                    closestPumpkin = target
                end
            end
        end
    end

    return closestPumpkin
end

function EvilPumpkinEatingState:update(dt)
    -- If we don't have a target or our target died, find a new one
    if not self.targetPumpkin or self.targetPumpkin.health <= 0 then
        self.targetPumpkin = self:findClosestPumpkin()
        
        -- If no valid targets found and we're a hybrid, check for player
        if not self.targetPumpkin then
            if self.pumpkin.isChaser then
                -- Hybrid type without targets - chase the player instead
                self.pumpkin:changeState('chasing')
            end
            return
        end
    end

    -- Move toward target pumpkin
    local dx = self.targetPumpkin.x - self.pumpkin.x
    local dy = self.targetPumpkin.y - self.pumpkin.y
    local dist = math.sqrt(dx * dx + dy * dy)

    -- Only move if we're not right on top of the target
    if dist > 0 then
        -- Normalize direction and apply speed
        local nx = dx / dist
        local ny = dy / dist
        
        -- Calculate new position
        local newX = self.pumpkin.x + nx * self.pumpkin.speed * dt
        local newY = self.pumpkin.y + ny * self.pumpkin.speed * dt
        
        -- Allow some off-screen movement
        local margin = 50
        self.pumpkin.x = math.max(-margin, math.min(VIRTUAL_WIDTH + margin, newX))
        self.pumpkin.y = math.max(-margin, math.min(VIRTUAL_HEIGHT + margin, newY))
        
        -- If we're stuck at a boundary, look for a new target
        if self.pumpkin.x == 0 or self.pumpkin.x == VIRTUAL_WIDTH - self.pumpkin.width or
           self.pumpkin.y == 0 or self.pumpkin.y == VIRTUAL_HEIGHT - self.pumpkin.height then
            self.targetPumpkin = self:findClosestPumpkin()
            if not self.targetPumpkin then
                -- If no targets and we're a hybrid, chase player
                if self.pumpkin.isChaser then
                    self.pumpkin:changeState('chasing')
                end
                return
            end
        end
    end
    
    -- Start eating if in range
    if dist <= self.attackRange then
        if not self.isEating then
            -- just started eating
            self.isEating = true
            self.eatingTime = 0
            -- Initial burst (smaller)
            self.pSystem:emit(10)
        end
        
        -- Update eating progress
        self.eatingTime = self.eatingTime + dt
        gSounds['eating']:setLooping(true)
        gSounds['eating']:setVolume(.5)
        gSounds['eating']:play()
        
        -- Emit particles continuously while eating (exactly like PlayState does)
        self.pSystem:emit(self.particlesPerEmit)
        
        -- After 3 seconds, damage the pumpkin
        if self.eatingTime >= self.timeToEat then
            -- Damage the pumpkin
            if self.targetPumpkin.health > 0 then
                
                gSounds['eating']:setLooping(true)
                gSounds['eating']:stop()
                gSounds['uproot']:play()
                self.targetPumpkin.health = self.targetPumpkin.health - 1
                -- Large burst of particles on damage
                self.pSystem:emit(15)
                
                -- Play uproot sound when pumpkin is killed
                if self.targetPumpkin.health == 0 then
                    gSounds['uproot']:play()
                end
                
                -- After dealing damage, decide what to do next
                if self.pumpkin.isChaser then
                    -- If we're a hybrid type that can chase, 50% chance to chase player
                    if math.random() < 0.5 then
                        self.pumpkin:changeState('chasing')
                        return
                    end
                end
                
                -- Otherwise find a random new target
                if self.pumpkin.playState and self.pumpkin.playState.yourPumpkins then
                    local targets = self.pumpkin.playState.yourPumpkins.positions
                    local validTargets = {}
                    
                    -- Collect all valid targets (alive pumpkins)
                    for _, target in ipairs(targets) do
                        if target.health > 0 and target ~= self.targetPumpkin then
                            table.insert(validTargets, target)
                        end
                    end
                    
                    if #validTargets > 0 then
                        -- Pick a random new target
                        self.targetPumpkin = validTargets[math.random(#validTargets)]
                        self.eatingTime = 0
                        self.isEating = false
                        return
                    end
                end
            end
            
            -- If no valid targets found or target died
            self.isEating = false
            -- Hybrids with no targets should chase player, pure eaters just keep looking
            if self.pumpkin.isChaser then
                self.pumpkin:changeState('chasing')
            end
        end
    else
        -- Reset eating progress if we move out of range
        self.isEating = false
        self.eatingTime = 0
    end
    
    -- Update particle system once per frame at the end
    self.pSystem:update(dt)

    -- Only check for player proximity if this pumpkin can chase (hybrid type)
    if self.pumpkin.isChaser and self.pumpkin.isEater then
        local playerDx = math.abs(self.player.x - self.pumpkin.x)
        local playerDy = math.abs(self.player.y - self.pumpkin.y)
        local playerThreshold = 5 * 16

        if playerDx < playerThreshold and playerDy < playerThreshold then
            self.pumpkin:changeState('chasing')
        end
    end
end

function EvilPumpkinEatingState:render()
    -- Draw particles exactly like PlayState does
    if self.isEating and self.targetPumpkin then
        -- Set position right before drawing (like PlayState does)
        self.pSystem:setPosition(self.targetPumpkin.x + 8, self.targetPumpkin.y + 8)
        love.graphics.draw(self.pSystem)
    end
end
