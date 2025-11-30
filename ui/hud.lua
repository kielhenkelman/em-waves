local Widgets = require("ui.widgets")
local Text    = require("ui.textrender")
local C       = require("core.constants")

local Hud = {}

local itemsPanel   = C.LAYOUT.itemsPanel
local aspectsPanel = C.LAYOUT.aspectsPanel

local slotColor = C.COLOR.panelSlot

local function drawSlots(panel, rows, cols)
    local slotSize  = 16
    local slotGap   = 2
    local startX    = panel.x + 4
    local startY    = panel.y + 14

    love.graphics.setColor(slotColor[1], slotColor[2], slotColor[3], 1)

    for row = 0, rows - 1 do
        for col = 0, cols - 1 do
            local sx = startX + col * (slotSize + slotGap)
            local sy = startY + row * (slotSize + slotGap)
            love.graphics.rectangle("fill", sx, sy, slotSize, slotSize)
        end
    end
end

function Hud.draw()
    Widgets.panel(itemsPanel.x, itemsPanel.y, itemsPanel.w, itemsPanel.h)
    Text.draw("ITEMS INVENTORY", itemsPanel.x + 4, itemsPanel.y + 3, 1)
    drawSlots(itemsPanel, 5, 7)
end

return Hud