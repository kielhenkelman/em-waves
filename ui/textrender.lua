local FontSheet = require("gfx.fontsheet")
local C         = require("core.constants")

local charset = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789.,!: /#@?-'~$"

local font = FontSheet.new("assets/text.png", "assets/text_delimiters.png", charset)

local Text = {}

function Text.draw(text, x, y, scale, color)
    scale = scale or 1
    color = color or C.COLOR.uiText

    x = math.floor(x + 0.5)
    y = math.floor(y + 0.5)

    love.graphics.setColor(color[1], color[2], color[3], color[4] or 1)
    font:draw(text, x, y, scale)
end

function Text.measure(text, scale)
    return font:measure(text, scale or 1)
end

return Text