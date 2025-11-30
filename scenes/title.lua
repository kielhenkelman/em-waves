local Scene    = require("core.scene")
local Widgets  = require("ui.widgets")
local Text     = require("ui.textrender")
local C        = require("core.constants")
local Viewport = require("core.viewport")

local title = {}

local startButton = {
    x = 260,
    y = 210,
    w = 120,
    h = 30,
    hovered = false,
    pressed = false,
}

function title:enter(prev)
end

function title:update(dt)
    local wx, wy = love.mouse.getPosition()
    local mx, my = Viewport.toVirtual(wx, wy)
    startButton.hovered = Widgets.isPointInRect(
        mx, my,
        startButton.x, startButton.y,
        startButton.w, startButton.h
    )
end

function title:draw()
    local bg = C.COLOR.bg
    love.graphics.setColor(bg[1], bg[2], bg[3], 1)
    love.graphics.rectangle("fill", 0, 0, C.VIRTUAL_W, C.VIRTUAL_H)

    local titleText = "EM WAVES"
    local tw, th = Text.measure(titleText, 3)
    local tx = (C.VIRTUAL_W - tw) / 2
    local ty = 80
    Text.draw(titleText, tx, ty, 3)

    Widgets.button(
        startButton.x, startButton.y,
        startButton.w, startButton.h,
        startButton.hovered, startButton.pressed
    )

    local label = "START"
    local lw, lh = Text.measure(label, 2)
    local lx = startButton.x + (startButton.w - lw) / 2
    local ly = startButton.y + (startButton.h - lh) / 2
    Text.draw(label, lx, ly, 2)

    local optY = startButton.y + 40
    Widgets.panel(startButton.x, optY, startButton.w, startButton.h)
    local optLabel = "OPTIONS"
    local ow, oh = Text.measure(optLabel, 2)
    local ox = startButton.x + (startButton.w - ow) / 2
    local oy = optY + (startButton.h - oh) / 2
    Text.draw(optLabel, ox, oy, 2)
end

function title:keypressed(key)
    if key == "return" or key == "space" then
        local gameplay = require("scenes.gameplay")
        Scene.set(gameplay, "gameplay")
    end
end

function title:mousepressed(x, y, button)
    if button ~= 1 then return end
    if Widgets.isPointInRect(x, y, startButton.x, startButton.y, startButton.w, startButton.h) then
        startButton.pressed = true
    end
end

function title:mousereleased(x, y, button)
    if button ~= 1 then return end
    if startButton.pressed
       and Widgets.isPointInRect(x, y, startButton.x, startButton.y, startButton.w, startButton.h)
    then
        local gameplay = require("scenes.gameplay")
        Scene.set(gameplay, "gameplay")
    end
    startButton.pressed = false
end

return title
