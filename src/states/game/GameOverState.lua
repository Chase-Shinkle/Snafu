GameOverState = Class{__includes = BaseState}

function GameOverState:init()
    self.currentMenuItem = 1
    self.opacity = 0
    
    gSounds['eating']:setLooping(true)
    gSounds['eating']:stop()
    gSounds['background-music']:stop()
    gSounds['menu-music']:setLooping(true)
    gSounds['menu-music']:setVolume(0.5)
    gSounds['menu-music']:play()
end

function GameOverState:enter(params)
    self.score = params.score
end

function GameOverState:update(dt)
    if love.keyboard.wasPressed('enter') or love.keyboard.wasPressed('return') then
        gSounds['menu-music']:stop()
        gSounds['select']:setVolume(2)
        gSounds['select']:play()
        

        if self.currentMenuItem == 1 then 
            -- Restart game
            Timer.tween(1, {
                [self] = {opacity = 1}
            }):finish(function()
                gStateMachine:change('begin')
            end)
        else
            -- Return to menu
            Timer.tween(1, {
                [self] = {opacity = 1}
            }):finish(function()
                gStateMachine:change('start')
            end)
        end
    end

    if love.keyboard.wasPressed('escape') then
        love.event.quit()
    end

    if love.keyboard.wasPressed('w') then
        self.currentMenuItem = self.currentMenuItem == 1 and 2 or 1
        gSounds['menu-switch']:play()
    elseif love.keyboard.wasPressed('s') then
        self.currentMenuItem = self.currentMenuItem == 1 and 2 or 1
        gSounds['menu-switch']:play()
    end
    
    Timer.update(dt)
end

function GameOverState:render()
    -- Draw dark overlay
    love.graphics.setColor(0, 0, 0, 0.7)
    love.graphics.rectangle('fill', 0, 0, VIRTUAL_WIDTH, VIRTUAL_HEIGHT)
    
    -- Draw "Game Over" text
    love.graphics.setFont(gFonts['medium'])
    self:drawTextShadow('Score: '.. self.score, VIRTUAL_HEIGHT / 2 - 15 )
    love.graphics.setColor(244/255, 187/255, 0/255, 1)
    love.graphics.printf('Score: ' .. self.score, 0, VIRTUAL_HEIGHT / 2 - 15 , VIRTUAL_WIDTH, 'center')

    love.graphics.setFont(gFonts['large'])
    self:drawTextShadow('GAME OVER', VIRTUAL_HEIGHT / 2 - 70)
    love.graphics.setColor(0.8, 0.2, 0.2, 1)
    love.graphics.printf('GAME OVER', 0, VIRTUAL_HEIGHT / 2 - 70, VIRTUAL_WIDTH, 'center')
    
    -- Draw menu options
    self:drawOptions(20)
    
    -- Fade out overlay
    love.graphics.setColor(1, 1, 1, self.opacity)
    love.graphics.rectangle('fill', 0, 0, VIRTUAL_WIDTH, VIRTUAL_HEIGHT)
end

function GameOverState:drawOptions(y)
    love.graphics.setFont(gFonts['medium'])
    
    -- Restart option
    self:drawTextShadow('Restart', VIRTUAL_HEIGHT / 2 + y)
    if self.currentMenuItem == 1 then
        love.graphics.setColor(288/255, 146/255, 1/255, 1)
    else
        love.graphics.setColor(13/255, 31/255, 37/255, 1)
    end
    love.graphics.printf('Restart', 0, VIRTUAL_HEIGHT / 2 + y, VIRTUAL_WIDTH, 'center')
    
    -- Main Menu option
    self:drawTextShadow('Main Menu', VIRTUAL_HEIGHT / 2 + y + 22)
    if self.currentMenuItem == 2 then
        love.graphics.setColor(288/255, 146/255, 1/255, 1)
    else
        love.graphics.setColor(13/255, 31/255, 37/255, 1)
    end
    love.graphics.printf('Main Menu', 0, VIRTUAL_HEIGHT / 2 + y + 22, VIRTUAL_WIDTH, 'center')
end

function GameOverState:drawTextShadow(text, y)
    love.graphics.setColor(13/255, 5/255, 0/255, 1)
    love.graphics.printf(text, 2, y + 1, VIRTUAL_WIDTH, 'center')
    love.graphics.printf(text, 1, y + 1, VIRTUAL_WIDTH, 'center')
    love.graphics.printf(text, 0, y + 1, VIRTUAL_WIDTH, 'center')
    love.graphics.printf(text, 1, y + 2, VIRTUAL_WIDTH, 'center')
end
