local MainBitmap = {}

local image = nil
local quads = {}
local keyToIndex = {}

local TILE_W, TILE_H = 16, 16
local SHEET_COLS = 10
local SHEET_ROWS = 6

local function idx(col, row)
    return (row - 1) * SHEET_COLS + col
end

local function ensureLoaded()
    if image then return end
    image = love.graphics.newImage("assets/main_bitmap.png")
    image:setFilter("nearest", "nearest")

    local w, h = image:getDimensions()
    for row = 0, SHEET_ROWS - 1 do
        for col = 0, SHEET_COLS - 1 do
            local index = row * SHEET_COLS + col + 1
            quads[index] = love.graphics.newQuad(
                col * TILE_W, row * TILE_H,
                TILE_W, TILE_H,
                w, h
            )
        end
    end

    keyToIndex["qualia_red"]      = idx(1, 1)
    keyToIndex["qualia_green"]    = idx(2, 1)
    keyToIndex["qualia_blue"]     = idx(3, 1)
    keyToIndex["qualia_cyan"]     = idx(4, 1)
    keyToIndex["qualia_magenta"]  = idx(5, 1)
    keyToIndex["qualia_yellow"]   = idx(6, 1)
    keyToIndex["qualia_amber"]    = idx(7, 1)
    keyToIndex["qualia_chartreuse"]= idx(8, 1)
    keyToIndex["qualia_mint"]     = idx(9, 1)
    keyToIndex["qualia_azure"]    = idx(10, 1)

    keyToIndex["qualia_purple"]   = idx(1, 2)
    keyToIndex["qualia_fuchsia"]  = idx(2, 2)
    keyToIndex["qualia_white"]    = idx(3, 2)
    keyToIndex["lock"]            = idx(4, 2)
    keyToIndex["black_hole"]      = idx(5, 2)
    keyToIndex["rot_ccw"]         = idx(6, 2)
    keyToIndex["rot_cw"]          = idx(7, 2)
    keyToIndex["eraser"]          = idx(8, 2)
    keyToIndex["source_red"]      = idx(9, 2)
    keyToIndex["source_green"]    = idx(10, 2)

    keyToIndex["source_blue"]     = idx(1, 3)
    keyToIndex["source_cyan"]     = idx(2, 3)
    keyToIndex["source_magenta"]  = idx(3, 3)
    keyToIndex["source_yellow"]   = idx(4, 3)
    keyToIndex["multiplier"]      = idx(5, 3)
    keyToIndex["harvester_red"]   = idx(6, 3)
    keyToIndex["harvester_green"] = idx(7, 3)
    keyToIndex["harvester_blue"]  = idx(8, 3)
    keyToIndex["harvester_cyan"]  = idx(9, 3)
    keyToIndex["harvester_magenta"]=idx(10, 3)

    keyToIndex["harvester_yellow"]= idx(1, 4)
    keyToIndex["harvester_amber"] = idx(2, 4)
    keyToIndex["harvester_chartreuse"]= idx(3, 4)
    keyToIndex["harvester_mint"]  = idx(4, 4)
    keyToIndex["harvester_azure"] = idx(5, 4)
    keyToIndex["harvester_purple"]= idx(6, 4)
    keyToIndex["harvester_fuchsia"]= idx(7, 4)
    keyToIndex["harvester_white"] = idx(8, 4)
    keyToIndex["splitter"]        = idx(9, 4)
    keyToIndex["mirrorer"]        = idx(10, 4)

    keyToIndex["explosion"]       = idx(1, 5)
    keyToIndex["arrow_red"]       = idx(2, 5)
    keyToIndex["arrow_green"]     = idx(3, 5)
    keyToIndex["arrow_blue"]      = idx(4, 5)
    keyToIndex["arrow_cyan"]      = idx(5, 5)
    keyToIndex["arrow_magenta"]   = idx(6, 5)
    keyToIndex["arrow_yellow"]    = idx(7, 5)
    keyToIndex["arrow_amber"]     = idx(8, 5)
    keyToIndex["arrow_chartreuse"]= idx(9, 5)
    keyToIndex["arrow_mint"]      = idx(10, 5)

    keyToIndex["arrow_azure"]     = idx(1, 6)
    keyToIndex["arrow_purple"]    = idx(2, 6)
    keyToIndex["arrow_fuchsia"]   = idx(3, 6)
    keyToIndex["arrow_white"]     = idx(4, 6)
    keyToIndex["blip_green"]      = idx(5, 6)
    keyToIndex["blip_red"]        = idx(6, 6)
    keyToIndex["blip_node"]       = idx(7, 6)
    keyToIndex["blip_yellow"]     = idx(8, 6)
end

function MainBitmap.drawKey(key, x, y)
    if not key then return end
    ensureLoaded()
    local index = keyToIndex[key]
    if not index then return end
    local quad = quads[index]
    if not quad then return end

    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(image, quad, x, y)
end

return MainBitmap
