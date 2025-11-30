local C = require("core.constants")

local Widgets = {}

local border   = C.COLOR.panelBorder
local corner   = C.COLOR.panelCorner

local function setColorTable(t)
    love.graphics.setColor(t[1], t[2], t[3], t[4] or 1)
end

function Widgets.panel(x, y, w, h)
    love.graphics.setColor(0, 0, 0, 1)
    love.graphics.rectangle("fill", x + 1, y + 1, w - 2, h - 2)

    setColorTable(border)
    love.graphics.setLineWidth(1)
    love.graphics.rectangle("line", x + 0.5, y + 0.5, w - 1, h - 1)

    setColorTable(corner)

    love.graphics.rectangle("fill", x, y, 3, 1)
    love.graphics.rectangle("fill", x, y, 1, 3)
    love.graphics.rectangle("fill", x + w - 3, y, 3, 1)
    love.graphics.rectangle("fill", x + w - 1, y, 1, 3)
    love.graphics.rectangle("fill", x, y + h - 1, 3, 1)
    love.graphics.rectangle("fill", x, y + h - 3, 1, 3)
    love.graphics.rectangle("fill", x + w - 3, y + h - 1, 3, 1)
    love.graphics.rectangle("fill", x + w - 1, y + h - 3, 1, 3)
end

function Widgets.button(x, y, w, h, hovered, pressed)
    if pressed then
        love.graphics.setColor(0.1, 0.1, 0.1, 1)
    elseif hovered then
        love.graphics.setColor(0.06, 0.06, 0.06, 1)
    else
        love.graphics.setColor(0, 0, 0, 1)
    end
    love.graphics.rectangle("fill", x + 1, y + 1, w - 2, h - 2)

    setColorTable(border)
    love.graphics.setLineWidth(1)
    love.graphics.rectangle("line", x + 0.5, y + 0.5, w - 1, h - 1)

    setColorTable(corner)
    love.graphics.rectangle("fill", x, y, 3, 1)
    love.graphics.rectangle("fill", x, y, 1, 3)
    love.graphics.rectangle("fill", x + w - 3, y, 3, 1)
    love.graphics.rectangle("fill", x + w - 1, y, 1, 3)
    love.graphics.rectangle("fill", x, y + h - 1, 3, 1)
    love.graphics.rectangle("fill", x, y + h - 3, 1, 3)
    love.graphics.rectangle("fill", x + w - 3, y + h - 1, 3, 1)
    love.graphics.rectangle("fill", x + w - 1, y + h - 3, 1, 3)
end

function Widgets.isPointInRect(px, py, x, y, w, h)
    return px >= x and px <= x + w and py >= y and py <= y + h
end

return Widgets