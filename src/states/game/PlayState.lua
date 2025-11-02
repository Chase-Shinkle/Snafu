local love = require('love')

PlayState = Class{__includes = BaseState}

function PlayState:init()
    -- create player in center of screen using witch sprite/quads
    local playerDef = {
        x = VIRTUAL_WIDTH / 2 - 12,
        y = VIRTUAL_HEIGHT / 2 - 21,
        width = 25,
        height = 43,
        texture = 'witch',
        -- which quads to use (no animation system): set to quads prepared in Dependencies
        standingQuad = gFrames['witchStanding'],
        flyingQuad = gFrames['witchFlying'],
        acceleration = 300,
        maxSpeed = 140,
        drag = 0.9
    }

    self.pumpkins = {}
    
    -- Player lives system
    self.playerLives = 3
    self.isInvulnerable = false
    self.invulnerabilityTimer = 0
    self.invulnerabilityDuration = 2  -- 2 seconds of invulnerability after hit
    
    -- Score system
    self.score = 0
    
    -- Screen shake system
    self.shakeAmount = 0
    self.shakeDuration = 0
    self.shakeTimer = 0
    
    -- spawn timer setup
    self.spawnTimer = 0
    self.initialSpawnInterval = 3  -- initial spawn interval (seconds)
    self.minSpawnInterval = 0.8  -- fastest spawn rate (seconds)
    self.spawnInterval = self.initialSpawnInterval
    
    self.initialMaxEvilPumpkins = 10  -- starting cap
    self.maxEvilPumpkins = self.initialMaxEvilPumpkins
    
    -- difficulty progression tracking
    self.gameTime = 0  -- track total game time
    self.difficultyIncreaseRate = 30  -- increase difficulty every 30 seconds

    -- Create the player
    self.player = Player(playerDef)

    -- Create your pumpkins to protect
    self.yourPumpkins = YourPumpkins({
        x = 0,
        y = 0,
        width = 16,
        height = 16,
        texture = 'evilPumpkin',
        scaleX = 2,
        scaleY = 2,
        player = self.player
    })

    -- now that player exists, spawn enemies and give them a reference
    self:spawnEnemies()
    love.mouse.setVisible(false)

    self.pSystem = love.graphics.newParticleSystem(love.graphics.newImage('graphics/particle.png'), 128)

    -- particles fall down slightly and fade
    self.pSystem:setParticleLifetime(0.6, 1)
    self.pSystem:setLinearAcceleration(-10, 40, 10, 120)
    self.pSystem:setEmissionArea('normal', 4, 4)
    -- default color: light blue (water) -> fade out
    -- start RGBA (r,g,b,a), end RGBA
    self.pSystem:setColors(
        0.6, 0.8, 1.0, 0.6,
        0.6, 0.8, 1.0, 0.0
    )

    -- heal / hold configuration
    self.healInterval = 0.6 -- seconds between each heal per pumpkin
    self.particlesPerEmit = 6

    gSounds['background-music']:setLooping(true)
    gSounds['background-music']:setVolume(0.5)
    gSounds['background-music']:play()
    
end

function PlayState:enter(params)
    
end

function PlayState:update(dt)

    if love.keyboard.wasPressed('escape') then
        love.event.quit()
    end

    -- track game time for difficulty scaling
    self.gameTime = self.gameTime + dt
    
    -- increase difficulty over time
    -- spawn interval decreases (faster spawns)
    local difficultyMultiplier = math.floor(self.gameTime / self.difficultyIncreaseRate)
    self.spawnInterval = math.max(
        self.minSpawnInterval,
        self.initialSpawnInterval - (difficultyMultiplier * 0.2)
    )
    
    -- max enemies increases
    self.maxEvilPumpkins = self.initialMaxEvilPumpkins + (difficultyMultiplier * 2)

    -- update particle system
    self.pSystem:update(dt)


    if self.player then
        self.player:update(dt)
    end

    -- update your pumpkins (the ones you protect)
    if self.yourPumpkins then
        self.yourPumpkins:update(dt)
    end

    -- update spawn timer
    self.spawnTimer = self.spawnTimer + dt
    if self.spawnTimer >= self.spawnInterval then
        self.spawnTimer = 0
        self:spawnEnemies()
    end

    -- update enemy pumpkins (so their state machines run)
    for _, pumpkin in ipairs(self.pumpkins) do
        if pumpkin.update then
            pumpkin:update(dt)
        end
    end
    
    -- Handle evil pumpkin to evil pumpkin collision (prevent overlap)
    for i = 1, #self.pumpkins do
        for j = i + 1, #self.pumpkins do
            local p1 = self.pumpkins[i]
            local p2 = self.pumpkins[j]
            
            -- Check AABB collision
            if self:checkCollision(p1, p2) then
                -- Pumpkins are overlapping, push them apart
                local dx = p2.x - p1.x
                local dy = p2.y - p1.y
                local dist = math.sqrt(dx * dx + dy * dy)
                
                if dist > 0 then
                    -- Normalize direction
                    local nx = dx / dist
                    local ny = dy / dist
                    
                    -- Push them apart by half the overlap distance each
                    local pushAmount = 1
                    p1.x = p1.x - nx * pushAmount
                    p1.y = p1.y - ny * pushAmount
                    p2.x = p2.x + nx * pushAmount
                    p2.y = p2.y + ny * pushAmount
                end
            end
        end
    end

    -- Update invulnerability timer
    if self.isInvulnerable then
        self.invulnerabilityTimer = self.invulnerabilityTimer + dt
        if self.invulnerabilityTimer >= self.invulnerabilityDuration then
            self.isInvulnerable = false
            self.invulnerabilityTimer = 0
        end
    end
    
    -- Update screen shake
    if self.shakeTimer > 0 then
        self.shakeTimer = self.shakeTimer - dt
        if self.shakeTimer <= 0 then
            self.shakeAmount = 0
        end
    end

    -- Check collision between player and enemy pumpkins (with 2px leniency)
    if not self.isInvulnerable then
        for _, pumpkin in ipairs(self.pumpkins) do
            if self:checkCollision(self.player, pumpkin, 2) then
                self:playerHit()
                break
            end
        end
    end

    -- Check game over conditions
    -- Count alive pumpkins
    local alivePumpkins = 0
    if self.yourPumpkins and self.yourPumpkins.positions then
        for _, p in ipairs(self.yourPumpkins.positions) do
            if p.health > 0 then
                alivePumpkins = alivePumpkins + 1
            end
        end
    end

    -- Game over if no lives or no pumpkins left
    if self.playerLives <= 0 or alivePumpkins == 0 then
        gStateMachine:change('game-over', {
            score = self.score
        })
        return
    end

    -- Mouse position tracking (game coordinates)
    local rawMX, rawMY = love.mouse.getPosition()
    local mouseX, mouseY = push:toGame(rawMX, rawMY)
    if mouseX and mouseY then
        self.crosshairX = mouseX
        self.crosshairY = mouseY

        -- position particle system at cursor (in game coords)
        self.pSystem:setPosition(self.crosshairX, self.crosshairY)

        -- only right mouse button emits particles and heals when held over a pumpkin
        local rightDown = love.mouse.isDown(2)
        if rightDown then
            -- light-blue (water) particles while healing/charging
            self.pSystem:setColors(0.6, 0.8, 1.0, 0.7, 0.6, 0.8, 1.0, 0.0)
            gSounds['water']:setLooping(true)
            gSounds['water']:setVolume(0.5)
            gSounds['water']:play()
       

            -- emit particles at cursor
            self.pSystem:emit(self.particlesPerEmit)

            -- accumulate hold time for any pumpkin under cursor; heal after 3 seconds continuous
            if self.yourPumpkins and self.yourPumpkins.positions then
                for _, p in ipairs(self.yourPumpkins.positions) do
                    -- Pumpkins are rendered with origin at center (8, 8) of 16px sprite
                    -- So we need to calculate the actual bounding box
                    local pumpkinSize = 16  -- base sprite size
                    local pumpkinScaleX = self.yourPumpkins.scaleX or 1
                    local pumpkinScaleY = self.yourPumpkins.scaleY or 1
                    local scaledSize = pumpkinSize * pumpkinScaleX  -- 16 * 1.5 = 24
                    local halfSize = scaledSize / 2  -- 12
                    
                    -- Calculate actual bounding box (top-left corner and size)
                    local pumpkinLeft = p.x - halfSize
                    local pumpkinTop = p.y - halfSize
                    local pumpkinRight = p.x + halfSize
                    local pumpkinBottom = p.y + halfSize
                    
                    -- Check if mouse is inside pumpkin bounds
                    local collision = mouseX >= pumpkinLeft and
                                     mouseX <= pumpkinRight and
                                     mouseY >= pumpkinTop and
                                     mouseY <= pumpkinBottom
                    
                    if collision then
                        -- Initialize healing state if not exists
                        if not p.healAccum then p.healAccum = 0 end
                        
                        -- Accumulate healing time using dt (much more reliable)
                        p.healAccum = p.healAccum + dt

                        -- Visual feedback - emit particles while healing
                        self.pSystem:emit(self.particlesPerEmit)
                        
                        -- if held long enough and pumpkin not full health, heal
                        if p.healAccum >= 1 then
                            if p.health < 3 then
                                p.health = math.min(3, p.health + 1)
                                -- visual burst on successful heal
                                self.pSystem:emit(20)
                                -- Award points for healing
                                self.score = self.score + 50
                            end
                            -- reset accumulator so player must hold another 3s to heal again
                            p.healAccum = 0
                        end
                    else
                        -- not over this pumpkin: reset accumulator
                        p.healAccum = 0
                    end
                end
            end
        else
            -- if right not held, reset accumulators so healing requires continuous hold
            gSounds['water']:setLooping(false)
            gSounds['water']:stop()
            if self.yourPumpkins and self.yourPumpkins.positions then
                for _, p in ipairs(self.yourPumpkins.positions) do
                    p.healAccum = 0
                end
            end
        end
    end

    -- Projectile spawning on mouse click
    if love.mouse.wasPressed(1) then  -- Left click
        -- Calculate direction from player to mouse
        local px = self.player.x + self.player.width/2
        local py = self.player.y + self.player.height/2
        local dx = mouseX - px
        local dy = mouseY - py
        
        -- Normalize direction
        local dist = math.sqrt(dx * dx + dy * dy)
        if dist > 0 then
            dx = dx / dist
            dy = dy / dist
            
            -- Create projectile
            local projectile = Projectile({
                x = px,
                y = py,
                dx = dx,
                dy = dy,
                playState = self  -- Pass reference to PlayState for pumpkin access
            })
            
            -- Add to projectiles list
            if not self.projectiles then
                self.projectiles = {}
            end
            table.insert(self.projectiles, projectile)
            
            -- Play throw sound (clone it so multiple can play at once)
            gSounds['throw']:clone():play()
        end
    end

    -- Update projectiles
    if self.projectiles then
        for i = #self.projectiles, 1, -1 do
            local projectile = self.projectiles[i]
            projectile:update(dt)
            
            -- Remove if marked
            if projectile.remove then
                table.remove(self.projectiles, i)
            end
        end
    end
end

function PlayState:render()
    self:renderGame()
    self:renderUI()
end

function PlayState:renderGame()
    -- Apply screen shake offset
    local shakeX = 0
    local shakeY = 0
    if self.shakeTimer > 0 then
        shakeX = math.random(-self.shakeAmount, self.shakeAmount)
        shakeY = math.random(-self.shakeAmount, self.shakeAmount)
        love.graphics.translate(shakeX, shakeY)
    end
    
    if love.mouse.wasPressed(2) then
        self.pSystem:setColors(
        0 / 255,
        0 / 255,
        255 / 255,
        55/255,
        0 / 255,
        0 / 255,
        255 / 255,
        0
    )
    end

    love.graphics.draw(gTextures['stage'], 0, 0,0,1,1)

    -- render your pumpkins (the ones you protect)
    if self.yourPumpkins then
        self.yourPumpkins:render()
    end

    -- render enemy pumpkins
    for _, pumpkin in ipairs(self.pumpkins) do
        pumpkin:render()
    end

    -- Render player
    if self.player then
        self.player:render()
    end

    -- Render projectiles
    if self.projectiles then
        for _, projectile in ipairs(self.projectiles) do
            projectile:render()
        end
    end

    -- Render crosshair
    if self.crosshairX and self.crosshairY then
        love.graphics.draw(gTextures['crosshair'],gFrames['crosshair'],self.crosshairX,self.crosshairY,0,.5,.5,32/2,32/2)
    end

    -- draw particles last so they appear above game elements but under UI
    if self.pSystem then
        love.graphics.draw(self.pSystem)
    end
    
    -- Reset translation after shake
    if self.shakeTimer > 0 then
        love.graphics.origin()
    end
end

function PlayState:renderUI()
    -- Render larger lives counter - blinks during invulnerability
    love.graphics.setFont(gFonts['large'])
    
    -- Make lives text blink when invulnerable
    if self.isInvulnerable then
        local alpha = math.abs(math.sin(self.invulnerabilityTimer * 10))
        love.graphics.setColor(1, 1, 1, alpha)
    else
        love.graphics.setColor(1, 1, 1, 1)
    end
    
    love.graphics.print('Lives: ' .. self.playerLives, 10, 10)
    love.graphics.setColor(1, 1, 1, 1)
    
    -- Render score below lives in smaller font
    love.graphics.setFont(gFonts['medium'])
    love.graphics.print('Score: ' .. self.score, 10, 60)
end

function PlayState:spawnEnemies()
    -- don't spawn if at max capacity
    if #self.pumpkins >= self.maxEvilPumpkins then
        return
    end

    -- Count number of living pumpkins (ignore any that are off screen)
    local livingPumpkins = 0
    for _, p in ipairs(self.pumpkins) do
        if p.x >= -32 and p.x <= VIRTUAL_WIDTH + 32 and
           p.y >= -32 and p.y <= VIRTUAL_HEIGHT + 32 then
            livingPumpkins = livingPumpkins + 1
        end
    end

    -- Clean up any pumpkins that are way off screen
    for i = #self.pumpkins, 1, -1 do
        local p = self.pumpkins[i]
        if p.x < -100 or p.x > VIRTUAL_WIDTH + 100 or
           p.y < -100 or p.y > VIRTUAL_HEIGHT + 100 then
            table.remove(self.pumpkins, i)
        end
    end

    -- Only spawn if we're under the real living pumpkin count
    if livingPumpkins >= self.maxEvilPumpkins then
        return
    end

    local evilPumpkinDef = {
        width = 16,
        height = 16,
        texture = 'evilPumpkin',
        quad = gFrames['evilPumpkin'][math.random(1,4)],
        -- pumpkin-specific properties:
        health = 3,
        damage = 1,
        speed = 50
    }

    -- instantiate Pumpkins object and set up its state machine with a reference to the player
    local pumpkin = EvilPumpkins(evilPumpkinDef)

    -- randomly choose spawn side (1=top, 2=right, 3=bottom, 4=left)
    local side = math.random(1, 4)
    -- Much bigger spawn offset 
    local spawnOffset = 200  -- doubled the offset distance

    if side == 1 then  -- top
        pumpkin.x = math.random(-50, VIRTUAL_WIDTH + 50)  -- allow some horizontal spread
        pumpkin.y = -spawnOffset
    elseif side == 2 then  -- right
        pumpkin.x = VIRTUAL_WIDTH + spawnOffset
        pumpkin.y = math.random(-50, VIRTUAL_HEIGHT + 50)  -- allow some vertical spread
    elseif side == 3 then  -- bottom
        pumpkin.x = math.random(-50, VIRTUAL_WIDTH + 50)  -- allow some horizontal spread
        pumpkin.y = VIRTUAL_HEIGHT + spawnOffset
    else  -- left
        pumpkin.x = -spawnOffset
        pumpkin.y = math.random(-50, VIRTUAL_HEIGHT + 50)  -- allow some vertical spread
    end

    pumpkin.player = self.player
    pumpkin.playState = self  -- give access to playState for finding YourPumpkins

    -- create state machine that provides player reference to states
    pumpkin.stateMachine = StateMachine{
        ['idle'] = function() return EvilPumpkinIdleState(pumpkin.player, pumpkin) end,
        ['chasing'] = function() return EvilPumpkinChasingState(pumpkin.player, pumpkin) end,
        ['eating'] = function() return EvilPumpkinEatingState(pumpkin.player, pumpkin) end
    }

    -- Randomly assign pumpkin type (equal chance for each)
    local pumpkinType = math.random(1, 3)
    if pumpkinType == 1 then
        -- Pure chaser - only interested in the player
        pumpkin.isChaser = true
        pumpkin.isEater = false
        pumpkin:changeState('chasing')
    elseif pumpkinType == 2 then
        -- Pure eater - only interested in eating pumpkins
        pumpkin.isChaser = false
        pumpkin.isEater = true
        pumpkin:changeState('idle')
    else
        -- Hybrid - will eat pumpkins but chase player when close
        pumpkin.isChaser = true
        pumpkin.isEater = true
        pumpkin:changeState('idle')
    end

    table.insert(self.pumpkins, pumpkin)
end

function PlayState:checkCollision(entity1, entity2, margin)
    -- AABB collision detection with optional margin for leniency
    -- margin shrinks the hitbox by that amount on each side
    margin = margin or 0
    
    local e1x = entity1.x + margin
    local e1y = entity1.y + margin
    local e1w = entity1.width - (margin * 2)
    local e1h = entity1.height - (margin * 2)
    
    local e2x = entity2.x + margin
    local e2y = entity2.y + margin
    local e2w = entity2.width - (margin * 2)
    local e2h = entity2.height - (margin * 2)
    
    return e1x < e2x + e2w and
           e2x < e1x + e1w and
           e1y < e2y + e2h and
           e2y < e1y + e1h
end

function PlayState:playerHit()
    -- Lose a life
    self.playerLives = self.playerLives - 1
    
    -- Play hit sound
    gSounds['hit']:setVolume(1)
    gSounds['hit']:play()
    
    -- Set invulnerability
    self.isInvulnerable = true
    self.invulnerabilityTimer = 0
    
    -- Trigger screen shake
    self.shakeAmount = 4
    self.shakeDuration = 0.3
    self.shakeTimer = self.shakeDuration
end
