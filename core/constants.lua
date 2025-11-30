local C = {}

local function hexColor(hex)
    hex = hex:gsub("#", "")
    local r = tonumber(hex:sub(1, 2), 16) / 255
    local g = tonumber(hex:sub(3, 4), 16) / 255
    local b = tonumber(hex:sub(5, 6), 16) / 255
    return { r, g, b, 1 }
end

C.VIRTUAL_W = 640
C.VIRTUAL_H = 360

C.COLOR = {
    bg          = hexColor("#000000"),
    grid        = hexColor("#353435"),
    panelBorder = hexColor("#12151B"),
    panelCorner = hexColor("#26686D"),
    panelSlot   = hexColor("#232935"),
    uiText      = { 1, 1, 1, 1 },
}

C.BEAM_COLOR = {
    red   = { 1, 0, 0, 1 },
    green = { 0, 1, 0, 1 },
    blue  = { 0, 0, 1, 1 },
    white  = { 1, 1, 1, 1 },
    magenta  = { 1, 0, 1, 1 },
    cyan  = { 0, 1, 1, 1 },
    yellow  = { 1, 1, 0, 1 },
    fuchsia  = { 1, 0, 0.5, 1 },
    purple  = { 0.5, 0, 1, 1 },
    mint  = { 0, 1, 0.5, 1 },
    azure  = { 0, 0.5, 1, 1 },
    chartreuse  = { 0.5, 1, 0, 1 },
    amber  = { 1, 0.5, 0, 1 },
}


C.LAYOUT = {
    itemsPanel   = { x = 465, y = 87,  w = 137, h = 110 },
    aspectsPanel = { x = 465, y = 221, w = 137, h = 69  },

    waveButton   = { x = 20,  y = 292, w = 80,  h = 18 },
    roundsButton = { x = 490, y = 10,  w = 100,  h = 18 },
}


return C