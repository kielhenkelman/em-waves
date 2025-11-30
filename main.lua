local Viewport = require("core.viewport")
local Scene    = require("core.scene")
local Assets  = require("core.assets")

local titleScene = require("scenes.title")

function love.load()
    love.graphics.setDefaultFilter("nearest", "nearest")
    Viewport.init()
    Scene.set(titleScene, "title")
    if Assets.musicStratosphere and not Assets.musicStratosphere:isPlaying() then
        Assets.musicStratosphere:play()
    end
end

function love.update(dt)
    Scene.update(dt)
end

function love.draw()
    love.graphics.clear(0, 0, 0, 1)

    Viewport.begin()
    Scene.draw()
    Viewport.finish()
end

function love.keypressed(key)
    if key == "escape" then
        love.event.quit()
        return
    end
    Scene.keypressed(key)
end

function love.mousepressed(x, y, button)
    local vx, vy = Viewport.toVirtual(x, y)
    Scene.mousepressed(vx, vy, button)
end

function love.mousereleased(x, y, button)
    local vx, vy = Viewport.toVirtual(x, y)
    Scene.mousereleased(vx, vy, button)
end