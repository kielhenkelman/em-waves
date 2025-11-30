local Viewport = {}

Viewport.VIRTUAL_W = 640
Viewport.VIRTUAL_H = 360

Viewport.scale   = 1
Viewport.offsetX = 0
Viewport.offsetY = 0

function Viewport.init()
    local w, h = love.graphics.getDimensions()

    local sx = w / Viewport.VIRTUAL_W
    local sy = h / Viewport.VIRTUAL_H
    local scale = math.min(sx, sy)

    scale = math.max(1, math.floor(scale + 0.0001))
    Viewport.scale = scale

    Viewport.offsetX = math.floor((w - Viewport.VIRTUAL_W * scale) / 2)
    Viewport.offsetY = math.floor((h - Viewport.VIRTUAL_H * scale) / 2)
end

function Viewport.begin()
    love.graphics.push("all")
    love.graphics.translate(Viewport.offsetX, Viewport.offsetY)
    love.graphics.scale(Viewport.scale, Viewport.scale)
end

function Viewport.finish()
    love.graphics.pop()
end

function Viewport.toVirtual(x, y)
    local vx = (x - Viewport.offsetX) / Viewport.scale
    local vy = (y - Viewport.offsetY) / Viewport.scale
    return vx, vy
end

return Viewport