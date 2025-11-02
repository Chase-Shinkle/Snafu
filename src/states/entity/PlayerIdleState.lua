PlayerIdleState = Class{__includes = BaseState}

function PlayerIdleState:init(player)
    self.player = player
    -- No animation system available; keep nil
    self.player.currentAnimation = nil
end

function PlayerIdleState:update(dt)

    -- switch to walking when any movement key is pressed
    if love.keyboard.isDown('w') or love.keyboard.isDown('a') or love.keyboard.isDown('s') or love.keyboard.isDown('d') then
        -- update facing immediately if A/D pressed
        if love.keyboard.isDown('a') then
            self.player.direction = 'left'
        elseif love.keyboard.isDown('d') then
            self.player.direction = 'right'
        end
        self.player:changeState('walking')
    end

    -- ensure standing quad while idle
    if self.player.standingQuad then
        self.player.currentQuad = self.player.standingQuad
    end

end