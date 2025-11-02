# Halloween Glitch Shader - Usage Guide

This guide explains how to use the Halloween glitch post-processing shader in your LÖVE game.

## Setup Complete

The shader has already been integrated into your `main.lua`. It will automatically:
- Apply a Halloween-themed glitch effect to your entire game
- Create random flicker bursts every 2-6 seconds
- Show animated broken-screen style glitch lines
- Apply subtle scanlines and chromatic aberration

## File Structure

```
/shaders/halloween_glitch.glsl   - The GLSL shader code
/postfx.lua                      - Lua module for shader control
/main.lua                        - Integration (already done)
```

## Basic Usage (Already Integrated)

The shader is already set up in `main.lua`:

```lua
require 'src/Dependencies'
postfx = require 'postfx'

function love.load()
    -- ... your existing setup ...
    
    -- Initialize shader
    postfx.load({
        intensity = 0.35,        -- 0-1, overall effect strength
        line_density = 24.0,     -- 8-60, number of glitch bands
        line_thickness = 2.0,    -- 0.5-6, thickness of glitch lines
        flicker_amount = 0.25,   -- 0-1, flicker intensity
        flicker_speed = 8.0,     -- 3-20, flicker speed
        rgb_split = 0.5,         -- 0-2, chromatic aberration
        scanline_strength = 0.2  -- 0-1, scanline visibility
    })
end

function love.update(dt)
    postfx.update(dt)  -- Updates time and flicker system
    -- ... your game update ...
end

function love.draw()
    push:apply('start')
    
    postfx.begin()
        -- Everything drawn here gets the shader effect
        gStateMachine:render()
    postfx.finish()
    
    push:apply('end')
end
```

## Triggering Flash Effects on Game Events

You can trigger intense flash effects when important events happen. Here are examples:

### Example 1: Flash When Pumpkin is Hit

In your `PlayState.lua` or wherever you handle pumpkin damage:

```lua
function PlayState:onPumpkinHit()
    -- Your existing damage logic...
    
    -- Trigger glitch flash effect
    postfx.flash({
        intensity = 0.75,    -- Spike to 75% intensity
        rgb_split = 1.2,     -- Strong chromatic aberration
        duration = 0.3       -- 0.3 second flash
    })
end
```

### Example 2: Flash When Enemy Spawns

```lua
function PlayState:spawnEnemy()
    -- Your enemy spawn logic...
    
    -- Quick glitch burst
    postfx.flash({
        intensity = 0.6,
        rgb_split = 0.8,
        duration = 0.2
    })
end
```

### Example 3: Intense Flash on Game Over

```lua
function PlayState:onGameOver()
    -- Your game over logic...
    
    -- Strong glitch effect
    postfx.flash({
        intensity = 0.9,
        rgb_split = 2.0,
        duration = 0.5
    })
end
```

## Runtime Shader Control

You can adjust shader parameters at any time:

### Change Overall Intensity
```lua
-- Ramp up intensity during a boss fight
postfx.setIntensity(0.7)

-- Reduce for calm moments
postfx.setIntensity(0.2)

-- Or animate it with knife.timer
Timer.tween(2.0, postfx, {intensity = 0.8}, 'in-out-quad')
```

### Control Flicker
```lua
-- Increase flicker amount
postfx.setFlicker(0.5)

-- Disable automatic flicker bursts
postfx.setAutoFlicker(false)

-- Re-enable
postfx.setAutoFlicker(true)
```

### Adjust RGB Split (Chromatic Aberration)
```lua
-- Subtle effect
postfx.setRGBSplit(0.3)

-- Strong glitch
postfx.setRGBSplit(1.5)
```

### Change Line Appearance
```lua
-- More glitch lines
postfx.setLineDensity(40.0)

-- Thicker lines
postfx.setLineThickness(3.5)
```

### Scanline Control
```lua
-- Stronger CRT effect
postfx.setScanlines(0.4)

-- Disable scanlines
postfx.setScanlines(0.0)
```

## Preset Configurations

Quickly switch between preset configurations:

```lua
-- Subtle effect (good for menu screens)
postfx.applyPreset('subtle')

-- Default medium effect
postfx.applyPreset('medium')

-- Intense effect (good for climactic moments)
postfx.applyPreset('intense')

-- Turn off effect
postfx.applyPreset('off')
```

## Advanced: Configure Flicker Timing

Customize how the automatic flicker bursts work:

```lua
postfx.configureFlicker({
    burstMin = 0.15,        -- Minimum burst duration (seconds)
    burstMax = 0.4,         -- Maximum burst duration (seconds)
    intervalMin = 3.0,      -- Minimum time between bursts (seconds)
    intervalMax = 8.0,      -- Maximum time between bursts (seconds)
    burstIntensity = 0.9    -- How intense the burst is (0-1)
})
```

## Randomize Patterns

Generate a new random glitch pattern:

```lua
postfx.randomizeSeed()
```

This creates a completely different arrangement of glitch lines while keeping your other settings.

## Debugging

Get current shader parameters:

```lua
local params = postfx.getParams()
print("Current intensity:", params.intensity)
print("Current line density:", params.line_density)
-- ... etc
```

## Performance

The shader is optimized for 60fps at your virtual resolution (288×288). It uses:
- No external textures (all patterns generated procedurally)
- Efficient hash functions for pseudo-random values
- Minimal texture lookups (3-4 samples per pixel for RGB split)

## Tips & Best Practices

1. **Start Subtle**: Begin with lower intensity (0.2-0.4) and increase for dramatic moments
2. **Flash on Impact**: Use `postfx.flash()` for hits, explosions, screen shakes
3. **Preset Switching**: Use presets for different game states (menu, gameplay, game over)
4. **Flicker Control**: Disable auto-flicker during cutscenes if needed
5. **RGB Split**: Keep it subtle (< 1.0) normally, spike it (1.5-2.0) for impacts

## Keyboard Shortcuts (Add These If Desired)

Add to your `love.keypressed` for testing:

```lua
function love.keypressed(key)
    love.keyboard.keysPressed[key] = true
    
    -- Testing shortcuts (remove in production)
    if key == '1' then postfx.applyPreset('subtle') end
    if key == '2' then postfx.applyPreset('medium') end
    if key == '3' then postfx.applyPreset('intense') end
    if key == '0' then postfx.applyPreset('off') end
    if key == 'f' then postfx.flash() end  -- Manual flash test
    if key == 'r' then postfx.randomizeSeed() end  -- New pattern
end
```

## Color Palette

The shader uses a Halloween color scheme:
- **Black**: #000000 (background, some glitch lines)
- **Orange**: #FF6A00 (primary glitch lines)
- **Yellow**: #FFD54A (accent glitch lines, highlights)

These colors are applied to glitch artifacts and flicker effects, giving your game a consistent Halloween aesthetic.

## Troubleshooting

### Shader not appearing
- Check console for shader compilation errors
- Ensure `shaders/halloween_glitch.glsl` exists
- Verify `postfx.load()` is called after `push:setupScreen()`

### Performance issues
- Reduce `line_density` (try 15-20 instead of 24)
- Lower `rgb_split` to 0.0 to disable chromatic aberration
- Use `postfx.applyPreset('subtle')` for better performance

### Effect too strong/weak
- Adjust `intensity` parameter (0-1)
- Try different presets to find your sweet spot
- Use `postfx.setIntensity()` to fine-tune

## Example: Complete Event Integration

Here's a complete example of integrating the shader with game events:

```lua
-- In your PlayState or game state

function PlayState:init()
    -- ... your init code ...
    self.baseIntensity = 0.35  -- Remember base intensity
end

function PlayState:enter()
    -- Set shader to base intensity when entering gameplay
    postfx.setIntensity(self.baseIntensity)
    postfx.setAutoFlicker(true)
end

function PlayState:onPumpkinDamaged(pumpkin, damage)
    -- Flash proportional to damage
    local flashIntensity = 0.5 + (damage / 100) * 0.3
    postfx.flash({
        intensity = flashIntensity,
        rgb_split = 1.0,
        duration = 0.25
    })
end

function PlayState:onWaveStart(waveNumber)
    -- Increase intensity with each wave
    local newIntensity = math.min(0.35 + (waveNumber * 0.05), 0.7)
    Timer.tween(1.0, postfx.getParams(), {intensity = newIntensity}, 'in-out-quad')
end

function PlayState:onBossSpawn()
    -- Dramatic effect
    postfx.randomizeSeed()  -- New glitch pattern
    postfx.flash({
        intensity = 0.9,
        rgb_split = 1.8,
        duration = 0.5
    })
    
    -- Keep intensity high during boss fight
    postfx.setIntensity(0.6)
end

function PlayState:onVictory()
    -- Fade out effect
    Timer.tween(2.0, postfx.getParams(), {intensity = 0.0}, 'out-quad')
end
```

---

## Summary

The Halloween glitch shader is now active and working. It will:
- ✅ Automatically apply to all game rendering
- ✅ Create random flicker bursts
- ✅ Show Halloween-colored glitch lines
- ✅ Work with your existing push/knife setup

Use `postfx.flash()` when important events happen to make the game feel more reactive and intense!
