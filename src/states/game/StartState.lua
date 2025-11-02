StartState = Class{__includes = BaseState}


local postions = {}

function StartState:init()
    self.currentMenuItem = 1

    gSounds['menu-music']:setLooping(true)
    gSounds['menu-music']:setVolume(0.5)
    gSounds['menu-music']:play()

    self.opacity = 0
end

function StartState:update(dt)

    if love.keyboard.wasPressed('enter') or love.keyboard.wasPressed('return') then

        gSounds['select']:setVolume(2)
        gSounds['select']:play()
            if self.currentMenuItem == 1 then 
                gSounds['menu-music']:stop()

                gSounds['transition']:setVolume(2)
                gSounds['transition']:play()
                Timer.tween(1,{
                    [self] = {opacity = 1}
                }):finish(function ()
                    gStateMachine:change('begin')
                end)
                
            else
                love.event.quit()
            end
    end

    if love.keyboard.wasPressed('escape') then
        love.event.quit()
    end

    if love.keyboard.wasPressed('w') then
        gSounds['menu-switch']:play()
        if self.currentMenuItem == 2 then
            self.currentMenuItem = 1
        else
            self.currentMenuItem = 2
        end
    elseif love.keyboard.wasPressed('s') then
        gSounds['menu-switch']:play()

        if self.currentMenuItem == 1 then
            self.currentMenuItem = 2
        else
            self.currentMenuItem = 1
        end
    end
    
    Timer.update(dt)
end


function StartState:render()

    love.graphics.draw(gTextures['title'], 0, 0,0,0.28125,0.28125)

    love.graphics.setFont(gFonts['title'])
    self:drawTextShadow('Snafu', VIRTUAL_HEIGHT / 2 - 90)
    love.graphics.setColor(288/255, 146/255, 1/255, 1)
    love.graphics.printf('Snafu', 0, VIRTUAL_HEIGHT / 2 - 90, VIRTUAL_WIDTH, 'center')

    self:drawOptions(12)

    love.graphics.setColor(1,1,1,self.opacity)
    love.graphics.rectangle('fill',0,0,VIRTUAL_WIDTH,VIRTUAL_HEIGHT)
end

function StartState:drawOptions(y)

    love.graphics.setFont(gFonts['medium'])
    self:drawTextShadow('Start', VIRTUAL_HEIGHT / 2 + y + 8)

    if self.currentMenuItem == 1 then
        love.graphics.setColor(288/255, 146/255, 1/255, 1)
    else
        love.graphics.setColor(13/255, 31/255, 37/255, 1)
    end

    love.graphics.printf('Start',0,VIRTUAL_HEIGHT / 2 + y + 8, VIRTUAL_WIDTH, 'center')

    love.graphics.setFont(gFonts['medium'])
    self:drawTextShadow('Quit Game', VIRTUAL_HEIGHT / 2 + y + 30)

    if self.currentMenuItem == 2 then
        love.graphics.setColor(288/255, 146/255, 1/255, 1)
    else
        love.graphics.setColor(13/255, 31/255, 37/255, 1)
    end

    love.graphics.printf('Quit Game',0,VIRTUAL_HEIGHT / 2 + y + 30, VIRTUAL_WIDTH, 'center')
end

function StartState:drawTextShadow(text, y)
    love.graphics.setColor(13/255, 5/255, 0/255, 1)
    love.graphics.printf(text, 2, y + 1, VIRTUAL_WIDTH, 'center')
    love.graphics.printf(text, 1, y + 1, VIRTUAL_WIDTH, 'center')
    love.graphics.printf(text, 0, y + 1, VIRTUAL_WIDTH, 'center')
    love.graphics.printf(text, 1, y + 2, VIRTUAL_WIDTH, 'center')
end