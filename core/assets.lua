local Assets = {}

local imagePath = "assets/"
local enemiesImagePath = "assets/enemies/"

Assets.mainBitmap = love.graphics.newImage(imagePath .. "main_bitmap.png")
Assets.mainBitmap:setFilter("nearest", "nearest")

local audioPath = "assets/"

do
    local ok, src = pcall(love.audio.newSource, audioPath .. "stratosphere.ogg", "static")
    if ok and src then
        src:setLooping(true)
        Assets.musicStratosphere = src
    else
        print("Failed to load music:", audioPath .. "stratosphere.wav", ok, src)
    end
end


local function makeQuad(col, row, tileSize)
    tileSize = tileSize or 16
    local x = (col - 1) * tileSize
    local y = (row - 1) * tileSize
    local w, h = Assets.mainBitmap:getWidth(), Assets.mainBitmap:getHeight()
    return love.graphics.newQuad(x, y, tileSize, tileSize, w, h)
end

Assets.quads = {
    nodeBlip = makeQuad(7, 6),
    eraser = makeQuad(8, 2),
}

Assets.enemySprites = {}

local enemyColors = {
    "red", "green", "blue",
    "yellow", "magenta", "cyan",
    "mint", "azure", "purple",
    "fuchsia", "amber", "chartreuse",
    "white",
}

local phases = { "walk", "melt" }

for _, color in ipairs(enemyColors) do
    local colorSprites = { walk = {}, melt = {} }

    for _, phase in ipairs(phases) do
        for frame = 1, 4 do
            local filename = string.format("%s_%s_%d.png", color, phase, frame)
            local path     = enemiesImagePath .. filename

            if love.filesystem.getInfo(path) then
                local img = love.graphics.newImage(path)
                img:setFilter("nearest", "nearest")
                colorSprites[phase][frame] = img
            end
        end
    end

    Assets.enemySprites[color] = colorSprites
end

return Assets