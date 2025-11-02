require 'src/Dependencies'

-- Load the Halloween glitch shader system
postfx = require 'postfx'

function love.load()
    love.graphics.setDefaultFilter('nearest','nearest')

    seed = os.time()
    math.randomseed(seed)

    love.window.setTitle('snafu')

    love.graphics.setFont(gFonts['large'])

    push:setupScreen(VIRTUAL_WIDTH, VIRTUAL_HEIGHT, WINDOW_WIDTH, WINDOW_HEIGHT,{
        vscyc = true,
        fullscreen = false,
        resizable = true
    })

    -- Initialize Halloween glitch shader with default medium settings
    postfx.load({
        intensity = 0.35,
        line_density = 24.0,
        line_thickness = 2.0,
        flicker_amount = 0.25,
        flicker_speed = 8.0,
        rgb_split = 0.5,
        scanline_strength = 0.2
    })

       gStateMachine = StateMachine{
        ['start'] = function() return StartState() end,
        ['begin'] = function() return  BeginGameState() end,
        ['play'] = function() return PlayState() end,
        ['game-over'] = function() return GameOverState() end
    }

    gStateMachine:change('start')

    love.keyboard.keysPressed = {}
    love.mouse.buttonsPressed = {}
end



function love.mousepressed(x, y, button)
    love.mouse.buttonsPressed[button] = true
end

function love.mouse.wasPressed(button)
    return love.mouse.buttonsPressed[button]
end

function love.resize(w,h)
    push:resize(w,h)
end

function love.keypressed(key)
    love.keyboard.keysPressed[key] = true
end

function love.keyboard.wasPressed(key)
    if love.keyboard.keysPressed[key] then
        return true
    else
        return false
    end
end

function love.update(dt)
    -- Update the post-fx system (handles flicker timing)
    postfx.update(dt)
    
    gStateMachine:update(dt)
    love.keyboard.keysPressed = {}
    love.mouse.buttonsPressed = {}
end

function love.draw()
    push:apply('start')

    -- Begin post-fx rendering (renders to canvas)
    postfx.begin()
    
    -- Draw main game (this will be rendered to the canvas)
    local currentState = gStateMachine.current
    if currentState and currentState.renderGame then
        -- If state has renderGame method, use it for game elements only
        currentState:renderGame()
    else
        -- Otherwise render everything normally
        gStateMachine:render()
    end
    
    -- Finish post-fx (applies shader and draws to screen)
    postfx.finish()

    -- Draw UI elements outside shader effect (not affected by glitch)
    if currentState and currentState.renderUI then
        currentState:renderUI()
    end

    push:apply('end')
end
