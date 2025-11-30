local FontSheet = {}
FontSheet.__index = FontSheet

function FontSheet.new(imagePath, delimPath, charset)
    local self = setmetatable({}, FontSheet)

    local imgData = love.image.newImageData(imagePath)

    local w, h = imgData:getWidth(), imgData:getHeight()

    imgData:mapPixel(function(x, y, r, g, b, a)
        if a > 0 then
            return 1, 1, 1, a
        else
            return 0, 0, 0, 0
        end
    end)

    self.image = love.graphics.newImage(imgData)
    self.image:setFilter("nearest", "nearest")

    local delimData = love.image.newImageData(delimPath)
    local dw, dh = delimData:getWidth(), delimData:getHeight()

    local starts = {}
    for x = 0, dw - 1 do
        local r, g, b, a = delimData:getPixel(x, 0)
        if r > 0.5 and a > 0.5 then
            table.insert(starts, x)
        end
    end

    self.glyphs = {}
    self.height = h
    self.charset = charset

    for i, startX in ipairs(starts) do
        local endX = (i < #starts) and (starts[i + 1] - 1) or (w - 1)
        local gw = endX - startX + 1
        local ch = charset:sub(i, i)
        if ch ~= "" then
            local quad = love.graphics.newQuad(
                startX, 0, gw, h,
                self.image:getWidth(), self.image:getHeight()
            )
            self.glyphs[ch] = { quad = quad, w = gw }
        end
    end

    return self
end

function FontSheet:measure(text, scale)
    scale = scale or 1
    local width = 0
    for i = 1, #text do
        local ch = text:sub(i, i)
        local g = self.glyphs[ch]
        if g then
            width = width + (g.w + 1) * scale
        else
            width = width + (5 + 1) * scale
        end
    end
    return width, self.height * scale
end

function FontSheet:draw(text, x, y, scale)
    scale = scale or 1
    local cx = x
    for i = 1, #text do
        local ch = text:sub(i, i)
        local g = self.glyphs[ch]
        if g then
            love.graphics.draw(self.image, g.quad, cx, y, 0, scale, scale)
            cx = cx + (g.w + 1) * scale
        else
            cx = cx + (5 + 1) * scale
        end
    end
end

return FontSheet