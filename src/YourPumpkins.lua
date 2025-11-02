YourPumpkins = Class{__includes = Entity}

function YourPumpkins:init(def)
    Entity.init(self, def)

    -- default visual scale
    self.scaleX = 1.5
    self.scaleY = 1.5

    -- gameplay properties
    self.positions = {}
    
    -- Manual positions for each pumpkin
    -- You can modify these x,y coordinates to place pumpkins exactly where you want
    local pumpkinPositions = {
        -- Left column
        {x = 52, y = 130},   -- Middle left
        {x = 92, y = 195},   -- Bottom left
        
        -- Middle column
        {x = 112, y = 75},   -- Top middle
        {x = 132, y = 145},  -- Center
        
        -- Right column
        {x = 189, y = 105},   -- Top right
        {x = 225, y = 152},  -- Middle right
        {x = 180, y = 175}   -- Bottom right
    }
    
    -- Create pumpkins at the specified positions
    for _, pos in ipairs(pumpkinPositions) do
        table.insert(self.positions, {
            x = pos.x,
            y = pos.y,
            health = 3,        -- each pumpkin starts with full health
            currentFrame = math.random(1, 4),  -- randomly pick a frame between 1-4 and stick with it
            lastHealed = -999, -- timestamp of last time this pumpkin was healed (used by PlayState)
            healAccum = 0      -- accumulator (seconds) while right-click held over this pumpkin
        })
    end

    self.decay = Timer.every(5, function() 
        if math.random(1,2) == 2 then
            -- randomly select a pumpkin to damage
            local pumpkinIndex = math.random(1, #self.positions)
            local pumpkin = self.positions[pumpkinIndex]
            if pumpkin.health > 0 then
                pumpkin.health = pumpkin.health - 1
            end
        end
    end)
end

function YourPumpkins:update(dt)
    Timer.update(dt)
    -- We don't need to update frames anymore since each pumpkin keeps its initial frame
end

function YourPumpkins:render()
    -- draw each pumpkin
    for _, pumpkin in ipairs(self.positions) do
        if pumpkin.health > 0 then
                local pumpkinType    
            if pumpkin.health == 3 then
    
                pumpkinType = 3
            elseif pumpkin.health == 2 then
                pumpkinType = 1
            else
                pumpkinType = 2
            end

                
            
            -- Draw the current frame of animation for this pumpkin
            love.graphics.draw(
                gTextures['pumpkins'],
                gFrames['noramlPumpkin'][pumpkinType][pumpkin.currentFrame],
                pumpkin.x,
                pumpkin.y,
                0,  -- rotation
                self.scaleX,
                self.scaleY,
                8,  -- origin x (half of 16px width)
                8   -- origin y (half of 16px height)
            )
        end
    end
end
