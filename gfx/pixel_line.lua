local PixelLine = {}

function PixelLine.draw(x1, y1, x2, y2)
    x1 = math.floor(x1 + 0.5)
    y1 = math.floor(y1 + 0.5)
    x2 = math.floor(x2 + 0.5)
    y2 = math.floor(y2 + 0.5)

    local dx = math.abs(x2 - x1)
    local dy = math.abs(y2 - y1)
    local sx = (x1 < x2) and 1 or -1
    local sy = (y1 < y2) and 1 or -1
    local err = dx - dy

    while true do
        love.graphics.rectangle("fill", x1, y1, 1, 1)

        if x1 == x2 and y1 == y2 then
            break
        end

        local e2 = 2 * err
        if e2 > -dy then
            err = err - dy
            x1 = x1 + sx
        end
        if e2 < dx then
            err = err + dx
            y1 = y1 + sy
        end
    end
end

return PixelLine
