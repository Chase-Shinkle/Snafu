--[[
    postfx.lua
    Halloween Glitch Post-Processing Effect Module
    
    Handles shader loading, canvas management, and uniform control
    for the Halloween glitch screen effect.
    
    Usage:
        local postfx = require 'postfx'
        
        function love.load()
            postfx.load({ intensity = 0.35, ... })
        end
        
        function love.update(dt)
            postfx.update(dt)
        end
        
        function love.draw()
            postfx.begin()
                -- draw game content
            postfx.finish()
        end
]]

local postfx = {}

-- Dependencies
local Timer = require 'lib/knife/timer'

-- Private state
local shader = nil
local canvas = nil
local shaderTime = 0
local flickerTimer = nil
local currentFlickerIntensity = 0
local baseFlickerAmount = 0

-- Default shader parameters
local params = {
    intensity = 0.35,
    line_density = 24.0,
    line_thickness = 2.0,
    flicker_amount = 0.25,
    flicker_speed = 8.0,
    seed = 0,
    rgb_split = 0.5,
    scanline_strength = 0.2,
    
    -- Halloween palette (0-1 normalized)
    palette_black = {0.0, 0.0, 0.0},
    palette_orange = {1.0, 0.42, 0.0},  -- #ff6a00
    palette_yellow = {1.0, 0.835, 0.29} -- #ffd54a
}

-- Flicker burst configuration
local flickerConfig = {
    enabled = true,
    burstMin = 0.2,      -- min burst duration
    burstMax = 0.5,      -- max burst duration
    intervalMin = 2.0,   -- min time between bursts
    intervalMax = 6.0,   -- max time between bursts
    burstIntensity = 0.8 -- intensity during burst
}

--[[
    Initialize the post-processing system
    
    @param options table - Optional parameter overrides
        intensity, line_density, line_thickness, flicker_amount,
        flicker_speed, rgb_split, scanline_strength
]]
function postfx.load(options)
    options = options or {}
    
    -- Merge options with defaults
    for k, v in pairs(options) do
        if params[k] ~= nil then
            params[k] = v
        end
    end
    
    -- Set random seed
    params.seed = love.math.random() * 1000.0
    
    -- Load shader
    local success, result = pcall(love.graphics.newShader, 'shaders/halloween_glitch.glsl')
    if not success then
        print("ERROR: Failed to load shader: " .. tostring(result))
        return false
    end
    shader = result
    
    -- Create canvas at virtual resolution
    local vw, vh = push:getDimensions()
    canvas = love.graphics.newCanvas(vw, vh)
    canvas:setFilter('nearest', 'nearest')
    
    -- Initialize shader uniforms
    updateUniforms()
    
    -- Initialize flicker system
    baseFlickerAmount = params.flicker_amount
    scheduleNextFlicker()
    
    print("PostFX: Loaded Halloween glitch shader (" .. vw .. "x" .. vh .. ")")
    return true
end

--[[
    Update post-fx time and flicker system
]]
function postfx.update(dt)
    shaderTime = shaderTime + dt
    
    -- Update knife timer for flicker bursts
    Timer.update(dt)
end

--[[
    Begin rendering to the post-fx canvas
    Call this before drawing your game content
]]
function postfx.begin()
    if canvas then
        love.graphics.setCanvas(canvas)
        love.graphics.clear()
    end
end

--[[
    Finish rendering and apply shader effect
    Call this after drawing your game content
]]
function postfx.finish()
    if not canvas or not shader then
        love.graphics.setCanvas()
        return
    end
    
    -- Reset to screen
    love.graphics.setCanvas()
    
    -- Update uniforms with current time and flicker
    updateUniforms()
    
    -- Get virtual and window dimensions for scaling
    local vw, vh = push:getDimensions()
    local ww, wh = love.graphics.getDimensions()
    local scale = math.min(ww / vw, wh / vh)
    local offsetX = (ww - vw * scale) / 2
    local offsetY = (wh - vh * scale) / 2
    
    -- Draw canvas with shader applied, scaled to fill window
    love.graphics.setShader(shader)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(canvas, offsetX, offsetY, 0, scale, scale)
    love.graphics.setShader()
end

--[[
    Update all shader uniforms
]]
function updateUniforms()
    if not shader then return end
    
    local vw, vh = push:getDimensions()
    
    -- Apply current flicker burst intensity
    local flickerAmount = math.max(params.flicker_amount, currentFlickerIntensity)
    
    shader:send('time', shaderTime)
    shader:send('intensity', params.intensity)
    shader:send('line_density', params.line_density)
    shader:send('line_thickness', params.line_thickness)
    shader:send('flicker_amount', flickerAmount)
    shader:send('flicker_speed', params.flicker_speed)
    shader:send('seed', params.seed)
    shader:send('rgb_split', params.rgb_split)
    shader:send('scanline_strength', params.scanline_strength)
    shader:send('resolution', {vw, vh})
    shader:send('palette_black', params.palette_black)
    shader:send('palette_orange', params.palette_orange)
    shader:send('palette_yellow', params.palette_yellow)
end

--[[
    Schedule the next random flicker burst
]]
function scheduleNextFlicker()
    if not flickerConfig.enabled then return end
    
    local interval = love.math.random() * (flickerConfig.intervalMax - flickerConfig.intervalMin) + flickerConfig.intervalMin
    
    Timer.after(interval, function()
        triggerFlickerBurst()
        scheduleNextFlicker()
    end)
end

--[[
    Trigger a flicker burst effect
]]
function triggerFlickerBurst()
    local duration = love.math.random() * (flickerConfig.burstMax - flickerConfig.burstMin) + flickerConfig.burstMin
    
    -- Use a simple approach with manual interpolation
    local startValue = currentFlickerIntensity
    local targetValue = flickerConfig.burstIntensity
    local fadeInTime = duration * 0.2
    local fadeOutTime = duration * 0.8
    
    -- Fade in using Timer.prior (continuous update until cutoff)
    Timer.prior(fadeInTime, function(dt, elapsed)
        local t = elapsed / fadeInTime
        currentFlickerIntensity = startValue + (targetValue - startValue) * t
    end):finish(function()
        -- Fade in complete, now fade out
        Timer.prior(fadeOutTime, function(dt, elapsed)
            local t = elapsed / fadeOutTime
            currentFlickerIntensity = targetValue * (1.0 - t)
        end)
    end)
end

--[[
    Trigger a flash effect (useful for game events like hits)
    
    @param options table
        intensity: float (0-1) - spike intensity during flash
        rgb_split: float (0-2) - RGB split amount during flash
        duration: float - flash duration in seconds
]]
function postfx.flash(options)
    options = options or {}
    local flashIntensity = options.intensity or 0.8
    local flashRGB = options.rgb_split or 1.5
    local duration = options.duration or 0.25
    
    -- Store original values
    local origIntensity = params.intensity
    local origRGB = params.rgb_split
    
    -- Spike values immediately
    params.intensity = flashIntensity
    params.rgb_split = flashRGB
    currentFlickerIntensity = 0.9
    
    -- Restore over duration using Timer.tween on params table
    Timer.tween(duration, {[params] = {intensity = origIntensity, rgb_split = origRGB}})
    
    -- Fade out flicker intensity using Timer.prior
    Timer.prior(duration, function(dt, elapsed)
        local t = elapsed / duration
        currentFlickerIntensity = 0.9 * (1.0 - t)
    end)
end

--[[
    Set overall effect intensity
]]
function postfx.setIntensity(value)
    params.intensity = math.max(0.0, math.min(1.0, value))
end

--[[
    Get current intensity
]]
function postfx.getIntensity()
    return params.intensity
end

--[[
    Set flicker amount
]]
function postfx.setFlicker(value)
    params.flicker_amount = math.max(0.0, math.min(1.0, value))
    baseFlickerAmount = params.flicker_amount
end

--[[
    Set RGB split amount (chromatic aberration)
]]
function postfx.setRGBSplit(pixels)
    params.rgb_split = math.max(0.0, math.min(2.0, pixels))
end

--[[
    Set line density (number of glitch bands)
]]
function postfx.setLineDensity(value)
    params.line_density = math.max(8.0, math.min(60.0, value))
end

--[[
    Set line thickness
]]
function postfx.setLineThickness(value)
    params.line_thickness = math.max(0.5, math.min(6.0, value))
end

--[[
    Set scanline strength
]]
function postfx.setScanlines(value)
    params.scanline_strength = math.max(0.0, math.min(1.0, value))
end

--[[
    Enable/disable automatic flicker bursts
]]
function postfx.setAutoFlicker(enabled)
    flickerConfig.enabled = enabled
end

--[[
    Configure flicker burst timings
    
    @param config table
        burstMin, burstMax: duration range for bursts (seconds)
        intervalMin, intervalMax: time range between bursts (seconds)
        burstIntensity: intensity during burst (0-1)
]]
function postfx.configureFlicker(config)
    for k, v in pairs(config) do
        if flickerConfig[k] ~= nil then
            flickerConfig[k] = v
        end
    end
end

--[[
    Apply a preset configuration
    
    Presets: 'subtle', 'medium', 'intense', 'off'
]]
function postfx.applyPreset(preset)
    if preset == 'subtle' then
        params.intensity = 0.2
        params.line_density = 15.0
        params.line_thickness = 1.5
        params.flicker_amount = 0.15
        params.rgb_split = 0.3
        params.scanline_strength = 0.1
        
    elseif preset == 'medium' then
        params.intensity = 0.4
        params.line_density = 24.0
        params.line_thickness = 2.0
        params.flicker_amount = 0.3
        params.rgb_split = 0.6
        params.scanline_strength = 0.2
        
    elseif preset == 'intense' then
        params.intensity = 0.7
        params.line_density = 40.0
        params.line_thickness = 3.0
        params.flicker_amount = 0.5
        params.rgb_split = 1.2
        params.scanline_strength = 0.35
        
    elseif preset == 'off' then
        params.intensity = 0.0
        params.flicker_amount = 0.0
    end
    
    baseFlickerAmount = params.flicker_amount
end

--[[
    Get all current parameters (for debugging)
]]
function postfx.getParams()
    return params
end

--[[
    Randomize the seed (creates different glitch patterns)
]]
function postfx.randomizeSeed()
    params.seed = love.math.random() * 1000.0
end

return postfx
