BeginGameState = Class{__includes = BaseState}


local postions = {}

function BeginGameState:init()
    self.opacity = 1
end

function BeginGameState:enter(params)
    

    Timer.tween(1,{
        [self] = {opacity = 0}
    })  
    :finish(function ()
        gStateMachine:change('play')
    end)
    
end

function BeginGameState:update(dt)
    Timer.update(dt)
end

function BeginGameState:render()
    love.graphics.setColor(1,1,1,self.opacity)
    love.graphics.rectangle('fill',0,0,VIRTUAL_WIDTH,VIRTUAL_HEIGHT)
end