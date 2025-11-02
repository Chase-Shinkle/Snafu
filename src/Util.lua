function GenerateQuads(atlas,tilewidth, tileheight)
    local sheetWidth = atlas:getWidth() / tilewidth
    local sheetHeight = atlas:getHeight() / tileheight

    local sheetCounter = 1
    local spritesheet = {}

    for y = 0, sheetHeight - 1 do
        for x = 0, sheetWidth - 1 do
            spritesheet[sheetCounter] =  love.graphics.newQuad(x*tilewidth, y *tileheight, tilewidth,tileheight, atlas:getDimensions())
            sheetCounter = sheetCounter+1
        end
    end
    return spritesheet
end

function table.slice(table,first,last,step)
    local sliced = {}

    for i = first or 1, last or #table, step or 1 do
        sliced[#sliced+1] = table[i]
    end

    return sliced
end

function GenerateQuadsEvilPumpkins(atlas)
    local pumpkins = {}
    local x = 0
    local y = 0 

    local counter = 1
    for i = 0,4 do
        pumpkins[counter] = love.graphics.newQuad(x, y, 16, 16, atlas:getDimensions())
        x = x + 16
        counter = counter + 1
    end

    return pumpkins
end

function GenerateQuadsPumpkins(atlas)
    local pumpkins = {}

    local x = 0
    local y = 0

    local counter = 1
    


    for i = 0,3 do

        pumpkins[counter] = {}

        for i = 0, 5 do
            table.insert(pumpkins[counter], love.graphics.newQuad(x, y, 16, 16, atlas:getDimensions()))
            x = x + 16
        end

        counter = counter + 1

        y = y + 16
        x = 0
    end
    

    return pumpkins
end

function GenerateQuadsTutorial(atlas)
    local bubbles = {}
    local x = 7
    local y = 8 

    local counter = 1

    for i = 0,2 do
        bubbles[counter] = love.graphics.newQuad(x, y, 15, 13, atlas:getDimensions())
        x = 7
        y = 42
        counter = counter + 1
    end

    return bubbles
    
end


