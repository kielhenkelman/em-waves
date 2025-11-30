local Grid      = require("world.grid")
local Hud       = require("ui.hud")
local Text      = require("ui.textrender")
local C         = require("core.constants")
local Assets    = require("core.assets")
local Beams     = require("world.beams")
local Towers    = require("world.towers")
local PixelLine = require("gfx.pixel_line")
local Enemies   = require("world.enemies")
local BeamColor = require("world.beamcolor")
local Waves     = require("world.waves")
local Viewport  = require("core.viewport")
local Player    = require("core.player")
local Items     = require("world.items")
local Inventory = require("core.inventory")
local MainBitmap = require("gfx.main_bitmap")
local Scene     = require("core.scene")

local Phase = {
    PLACE    = "placement",
    WAVE     = "wave",
    SHOP     = "shop",
    GAMEOVER = "gameover",
}

local HARVESTER_QUALIA = {
    red        = "qualia_red",
    green      = "qualia_green",
    blue       = "qualia_blue",
    cyan       = "qualia_cyan",
    magenta    = "qualia_magenta",
    yellow     = "qualia_yellow",
    amber      = "qualia_amber",
    chartreuse = "qualia_chartreuse",
    mint       = "qualia_mint",
    azure      = "qualia_azure",
    purple     = "qualia_purple",
    fuchsia    = "qualia_fuchsia",
    white      = "qualia_white",
}


local DEV_MODE = false


local gameplay = {}

local function snap(v)
    return math.floor(v + 0.5)
end

local beamsByEdge = nil

local layout      = C.LAYOUT
local waveButton  = layout.waveButton
local roundsButton = layout.roundsButton


local INV_X, INV_Y = 469, 99
local INV_COLS, INV_ROWS = 7, 5  
local INV_SLOT_W, INV_SLOT_H = 18, 20


local waves        = nil
local currentRound = 1
local maxRounds    = 20
local phase        = Phase.PLACE

local runOutcome   = nil

local roundsPanelOpen = false
local selectedInventoryIndex = nil

local gameoverReason = nil

local shopItems      = {}
local shopItemRects  = {}
local shopNextButton = { x = 0, y = 0, w = 0, h = 0 }
local shopRerollButton = { x = 0, y = 0, w = 0, h = 0 }

local BLIP_OFFSET = 6

local dirOffsets = {
    UPRIGHT   = { dx =  BLIP_OFFSET, dy = -BLIP_OFFSET },
    DOWNRIGHT = { dx =  BLIP_OFFSET, dy =  BLIP_OFFSET },
    DOWNLEFT  = { dx = -BLIP_OFFSET, dy =  BLIP_OFFSET },
    UPLEFT    = { dx = -BLIP_OFFSET, dy = -BLIP_OFFSET },
}

local function drawPortBlipWorld(blipKey, cx, cy, dir)
    if not blipKey or not dir then return end
    local off = dirOffsets[dir]
    if not off then return end
    local px = cx + off.dx
    local py = cy + off.dy
    MainBitmap.drawKey(blipKey, px - 8, py - 8)
end

local function drawPortBlipIcon(blipKey, x, y, dir)
    if not blipKey or not dir then return end
    local off = dirOffsets[dir]
    if not off then return end
    local px = x + 8 + off.dx
    local py = y + 8 + off.dy
    MainBitmap.drawKey(blipKey, px - 8, py - 8)
end

local function drawPortBlip(blipKey, x, y, dir)
    if not blipKey or not dir then return end
    local off = dirOffsets[dir]
    if not off then return end
    local px = x + off.dx
    local py = y + off.dy
    MainBitmap.drawKey(blipKey, px - 8, py - 8)
end


local function hitRoundsButton(x, y)
    return x >= roundsButton.x and x <= roundsButton.x + roundsButton.w
       and y >= roundsButton.y and y <= roundsButton.y + roundsButton.h
end

local eraserButton = {
    x = 465,
    y = 50,
    w = 16,
    h = 16,
}

local eraserActive = false

local function hitEraserButton(x, y)
    return x >= eraserButton.x and x <= eraserButton.x + eraserButton.w
       and y >= eraserButton.y and y <= eraserButton.y + eraserButton.h
end

local devButtons = {
    {
        typeId = "red_source",
        label  = "R",
        x      = 20,
        y      = 260,
        w      = 24,
        h      = 24,
    },
    {
        typeId = "green_source",
        label  = "G",
        x      = 50,
        y      = 260,
        w      = 24,
        h      = 24,
    },
    {
        typeId = "blue_source",
        label  = "B",
        x      = 80,
        y      = 260,
        w      = 24,
        h      = 24,
    },
    {
        typeId = "mirrorer",
        label  = "M",
        x      = 110,
        y      = 260,
        w      = 24,
        h      = 24,
    },
    {
        typeId = "splitter",
        label  = "S",
        x      = 140,
        y      = 260,
        w      = 24,
        h      = 24,
    },
    {
        typeId = "multiplier",
        label  = "X2",
        x      = 170,
        y      = 260,
        w      = 24,
        h      = 24,
    },
}

local function useQualia(slotIndex)
    local slots = Inventory.getSlots()
    local slot  = slots[slotIndex]
    if not slot then return false end

    local def = Items.get(slot.id)
    if not def or def.kind ~= "qualia" then return false end

    local effect = def.effect
    local amount = def.amount or 0

    Inventory.removeAt(slotIndex)
    if effect == "heal" then
        Player.heal(amount)

    elseif effect == "base_money" then
        Player.addBaseMoney(amount)

    elseif effect == "rotator" then
        for i = 1, amount do
            local roll  = love.math.random(1, 2)
            local rotId = (roll == 1) and "rot_cw" or "rot_ccw"
            Inventory.add(rotId)
        end

    elseif effect == "max_hp" then
        Player.increaseMaxHp(amount)

    elseif effect == "regen" then
        Player.addRegen(amount)

    elseif effect == "buffer" then
        Player.addBuffer(amount)

    elseif effect == "revive_passive" then
        Inventory.removeAt(slotIndex)
        return true
    
    elseif effect == "reroll_coupon" then
        Inventory.removeAt(slotIndex)
        return true
    
    elseif effect == "unlock_inventory" then
    local ok, Inventory = pcall(require, "core.inventory")
    if ok and Inventory and Inventory.unlockSlot then
        Inventory.unlockSlot(amount)
    end

    elseif effect == "unlock_shop" then
        Player.addShopSlots(amount)

    elseif effect == "future_waves" then
        Player.addFutureVisible(amount)

    elseif effect == "random_aspect" then
        local ok, Aspects = pcall(require, "core.aspects")
        if ok and Aspects and Aspects.addRandom then
            Aspects.addRandom()
        end

    else
        return false
    end

    return true
end

local function hitShopItem(x, y)
    for i, rect in ipairs(shopItemRects) do
        if x >= rect.x and x <= rect.x + rect.w
        and y >= rect.y and y <= rect.y + rect.h then
            return i
        end
    end
    return nil
end

local function handleWaveEnd()
    local leaked = Enemies.leakedDamage or 0
    if leaked > 0 then
        Player.takeDamage(leaked)
        Enemies.leakedDamage = 0
    end

    if Player.hp <= 0 then
        phase = Phase.GAMEOVER
        runOutcome = "loss"
        return
    end

    if currentRound >= maxRounds then
        phase = Phase.GAMEOVER
        runOutcome = "win"
        return
    end

    currentRound = currentRound + 1

    phase = Phase.SHOP

    if Player.resetMoney then
        Player.resetMoney()
    end
    if Player.onRoundEnd then
        Player.onRoundEnd()
    end

    if buildShopForCurrentRound then
        buildShopForCurrentRound()
    end
end


local function hitButtonRect(btn, x, y)
    return x >= btn.x and x <= btn.x + btn.w
       and y >= btn.y and y <= btn.y + btn.h
end

local function buyShopItem(index)
    local entry = shopItems[index]
    if not entry or entry.sold then return end

    local def = Items.get(entry.id)
    if not def then return end

    local price = def.price or 1
    if not Player.canAfford(price) then
        return
    end

    if not Inventory.addInstance(entry) then
        return
    end

    Player.spend(price)
    entry.sold = true
end



local function drawShop()
    local px, py, pw, ph = 60, 40, 540, 240

    love.graphics.setColor(0, 0, 0, 0.85)
    love.graphics.rectangle("fill", px, py, pw, ph)
    love.graphics.setColor(0.2, 0.4, 0.5, 1)
    love.graphics.rectangle("line", px + 0.5, py + 0.5, pw - 1, ph - 1)

    love.graphics.setColor(1, 1, 1, 1)
    Text.draw(string.format("SHOP - WAVE %d", currentRound), px + 4, py + 4, 1)

    local money, baseMoney = Player.getMoney()
    Text.draw(string.format(" MONEY: $%d  (base $%d)", money, baseMoney), px + 4, py + 14, 1)

    shopItemRects = {}
    local startX = px + 10
    local startY = py + 32
    local cardW  = 80
    local cardH  = 60
    local gapX   = 8
    local perRow = 6

    for i, entry in ipairs(shopItems) do
        local col = (i - 1) % perRow
        local row = math.floor((i - 1) / perRow)

        local cardX = startX + col * (cardW + gapX)
        local cardY = startY + row * cardH

        shopItemRects[i] = { x = cardX, y = cardY, w = cardW, h = cardH }

        love.graphics.setColor(0.08, 0.08, 0.12, 0.5)
        love.graphics.rectangle("fill", cardX, cardY, cardW, cardH)
        love.graphics.setColor(0.3, 0.5, 0.8, 1)
        love.graphics.rectangle("line", cardX + 0.5, cardY + 0.5, cardW - 1, cardH - 1)

        local def = Items.get(entry.id)
        if def then
            local iconX = cardX + math.floor((cardW - 16) / 2)
            local iconY = cardY + 6

            if def.spriteKey then
                love.graphics.setColor(1, 1, 1, 1)
                MainBitmap.drawKey(def.spriteKey, iconX, iconY)
            end

            local ports = entry.ports
            if ports then
                local dirs = {}

                if ports.entrance then
                    dirs[ports.entrance] = dirs[ports.entrance] or {}
                    dirs[ports.entrance].entrance = true
                end
                if ports.exit then
                    dirs[ports.exit] = dirs[ports.exit] or {}
                    dirs[ports.exit].exit = true
                end
                if ports.exit1 then
                    dirs[ports.exit1] = dirs[ports.exit1] or {}
                    dirs[ports.exit1].exit = true
                end
                if ports.exit2 then
                    dirs[ports.exit2] = dirs[ports.exit2] or {}
                    dirs[ports.exit2].exit = true
                end

                for dir, flags in pairs(dirs) do
                    local key
                    if flags.entrance and flags.exit then
                        key = "blip_yellow"
                    elseif flags.entrance then
                        key = "blip_green"
                    elseif flags.exit then
                        key = "blip_red"
                    end
                    if key then
                        drawPortBlipIcon(key, iconX, iconY, dir)
                    end
                end
            end

            love.graphics.setColor(1, 1, 1, 1)
            local nameText  = def.shortName or def.name or def.id
            local nameText2  = def.shortName2
            local priceText = string.format("$%d", def.price or 0)
            Text.draw(nameText,  cardX + 4, cardY + 30, 1)
            Text.draw(nameText2,  cardX + 4, cardY + 39, 1)
            Text.draw(priceText, cardX + 4, cardY + 48, 1)

            if entry.sold then
                love.graphics.setColor(0, 0, 0, 0.6)
                love.graphics.rectangle("fill", cardX, cardY, cardW, cardH)
                love.graphics.setColor(1, 1, 1, 1)
                Text.draw("SOLD", cardX + 4, cardY + 4, 1)
            end
        end
    end

    local nbx, nby, nbw, nbh = px + pw - 100, py + ph - 24, 90, 16
    shopNextButton.x, shopNextButton.y = nbx, nby
    shopNextButton.w, shopNextButton.h = nbw, nbh

    love.graphics.setColor(0.1, 0.16, 0.1, 1)
    love.graphics.rectangle("fill", nbx, nby, nbw, nbh)
    love.graphics.setColor(0.5, 0.9, 0.5, 1)
    love.graphics.rectangle("line", nbx + 0.5, nby + 0.5, nbw - 1, nbh - 1)
    love.graphics.setColor(1, 1, 1, 1)
    Text.draw("NEXT (PLACE)", nbx + 4, nby + 4, 1)

    local rbx, rby, rbw, rbh = px + 10, py + ph - 24, 70, 16
    shopRerollButton.x, shopRerollButton.y = rbx, rby
    shopRerollButton.w, shopRerollButton.h = rbw, rbh

    love.graphics.setColor(0.12, 0.12, 0.18, 1)
    love.graphics.rectangle("fill", rbx, rby, rbw, rbh)
    love.graphics.setColor(0.6, 0.8, 0.6, 1)
    love.graphics.rectangle("line", rbx + 0.5, rby + 0.5, rbw - 1, rbh - 1)
    love.graphics.setColor(1, 1, 1, 1)
    Text.draw("REROLL ($2)", rbx + 4, rby + 4, 1)

    local invY = py + ph - 40
    Text.draw("Hints:", px + 4, invY - 100, 1)
    Text.draw("Enemies can be killed by beams of the same color", px + 4, invY - 90, 1)
    Text.draw("Red dots are tower outputs. Green dots are tower inputs.", px + 4, invY - 80, 1)
    Text.draw("You can place towers on white dots.", px + 4, invY - 70, 1)
    Text.draw("Bosses deal double damage.", px + 4, invY - 60, 1)
    Text.draw("Lasers pass through most towers.", px + 4, invY - 50, 1)
    Text.draw("Harvesters provide Qualia if fed their respective colors.", px + 4, invY - 40, 1)
    Text.draw("Every Qualia has a different ability.", px + 4, invY - 30, 1)
    Text.draw("Win by beating all 20 levels.", px + 4, invY - 20, 1)
end


local function buildShopForCurrentRound()

    shopItems = Items.rollShopSet(currentRound)

    shopItemRects = {}
end

local function collectHarvesterFeeds()
    if not beamsByEdge then
        return {}
    end

    local fedCounts = {}

    for t in Towers.each() do
        if t.category == "harvester" then
            local nodeId = t.nodeId

            for aId, bId in Grid.eachEdge() do
                if aId == nodeId or bId == nodeId then
                    local key  = Beams.edgeKey(aId, bId)
                    local beam = beamsByEdge[key]

                    if beam and beam.drops then
                        local colorName = BeamColor.classifyBeam(beam)
                        if colorName == t.color then
                            fedCounts[t.color] = (fedCounts[t.color] or 0) + 1
                            break
                        end
                    end
                end
            end
        end
    end

    return fedCounts
end

local function recomputeBeams()
    beamsByEdge = Beams.compute()
end

function gameplay:enter(prev)
    Grid.init()
    Towers.init()
    recomputeBeams()

    Enemies.init()
    Player.init()
    Player.reset()

    Inventory.reset()

    waves        = Waves.generateAll()
    currentRound = 1
    gameoverReason = nil
    if Player.resetMoney then
        Player.resetMoney()
    end
    buildShopForCurrentRound()
    phase = Phase.SHOP
end

local function applyLeakedDamageToPlayer()
    local leaked = Enemies.leakedDamage or 0
    if leaked <= 0 then
        return
    end

    Enemies.leakedDamage = 0

    local hp, maxHp, buffer = Player.hp, Player.maxHp, Player.buffer or 0

    local absorbed = math.min(buffer, leaked)
    buffer = buffer - absorbed
    leaked = leaked - absorbed

    if leaked > 0 then
        hp = hp - leaked
    end

    Player.buffer = buffer
    Player.hp     = hp
end


function gameplay:update(dt)
    if beamsByEdge then
        Enemies.update(dt, beamsByEdge)
    end

    if phase == "wave" and not Enemies.isActive() then
        local leaked = Enemies.popLeakedDamage()
        if leaked > 0 then
            Player.takeDamage(leaked)
        end

        if Player.hp <= 0 then
            phase          = Phase.GAMEOVER
            gameoverReason = "lose"
            return
        end

        local fed = collectHarvesterFeeds()
        for color, count in pairs(fed) do
            local itemId = HARVESTER_QUALIA[color]
            if itemId then
                for i = 1, count do
                    if not Inventory.add(itemId) then
                        break
                    end
                end
            end
        end

        if currentRound < maxRounds then
            currentRound = currentRound + 1
            if Player.resetMoney then
                Player.resetMoney()
            end
            buildShopForCurrentRound()
            phase = Phase.SHOP
        else
            phase = Phase.GAMEOVER
            gameoverReason = "win"
        end
    end
end





local function hitInventorySlot(x, y)
    local slots = Inventory.getSlots()
    if not slots or #slots == 0 then return nil end

    for index, _ in ipairs(slots) do
        if index > INV_COLS * INV_ROWS then break end

        local col = (index - 1) % INV_COLS
        local row = math.floor((index - 1) / INV_COLS)

        local sx = INV_X + col * INV_SLOT_W
        local sy = INV_Y + row * INV_SLOT_H

        if x >= sx and x <= sx + 16 and y >= sy and y <= sy + 16 then
            return index
        end
    end
    return nil
end

local function useInventoryOnNode(slotIndex, nodeId)
    local slots = Inventory.getSlots()
    local slot  = slots[slotIndex]
    if not slot then return false end

    local def = Items.get(slot.id)
    if not def then return false end

    if def.kind == "tower" then
        local towerTypeId = def.towerTypeId

        if not towerTypeId and def.towerColor then
            towerTypeId = def.towerColor .. "_source"
        end

        towerTypeId = towerTypeId or def.id

        local typeId  = slot.towerTypeId or slot.id
        local ports   = slot.ports
        local placed = Towers.place(typeId, nodeId, ports)
        
        if placed then
            Inventory.removeAt(slotIndex)
            recomputeBeams()
            return true
        else
            return false
        end
    end


    if def.kind == "rotator" then
        local tower = Towers.getAtNode(nodeId)
        if not tower then return false end
        local mode = def.rotDir or "cw"
        Towers.rotate(nodeId, mode)
        Inventory.removeAt(slotIndex)
        recomputeBeams()
        return true
    end

    if def.kind == "qualia" and def.effect == "upgrade_tower" then
        if not nodeId then
            return false
        end

        local tower = Towers.getAtNode(nodeId)
        if not tower then
            return false
        end

        local stacks = def.amount or 1

        local ok, Aspects = pcall(require, "core.aspects")
        if ok and Aspects and Aspects.has and Aspects.has("Focus") then
            stacks = stacks * 2
        end

        if Towers.addYellowUpgrade(nodeId, stacks) then
            Inventory.removeAt(slotIndex)
            beamsByEdge = Beams.compute()
            return true
        else
            return false
        end
    end

    return false
end



local function findBeamUnderMouse()
    if not beamsByEdge then return nil end

    local sx, sy = love.mouse.getPosition()
    local mx, my

    if Viewport and Viewport.screenToWorld then
        mx, my = Viewport.screenToWorld(sx, sy)
    else
        local scale = C.SCALE or 2
        mx, my = sx / scale, sy / scale
    end

    local bestKey, bestBeam, bestX, bestY
    local bestDist2 = nil
    local threshold = 6

    for aId, bId in Grid.eachEdge() do
        local key  = Beams.edgeKey(aId, bId)
        local beam = beamsByEdge[key]
        if beam and beam.drops then
            local na = Grid.nodes[aId]
            local nb = Grid.nodes[bId]
            local x1, y1 = na.x, na.y
            local x2, y2 = nb.x, nb.y
            local mxSeg  = (x1 + x2) * 0.5
            local mySeg  = (y1 + y2) * 0.5

            local dx = mx - mxSeg
            local dy = my - mySeg
            local d2 = dx * dx + dy * dy

            if d2 <= threshold * threshold and (not bestDist2 or d2 < bestDist2) then
                bestDist2 = d2
                bestKey   = key
                bestBeam  = beam
                bestX     = mxSeg
                bestY     = mySeg
            end
        end
    end

    if bestBeam then
        return bestBeam, bestX, bestY, bestKey
    else
        return nil
    end
end


local function drawBeamTooltip()
    local beam, bx, by = findBeamUnderMouse()
    if not beam then return end

    local name = BeamColor.classifyBeam(beam) or "(none)"
    local d    = beam.drops or {}
    local inf  = beam.infiniteDrops or {}

    local text1 = "Beam: " .. name
    local text2 = string.format("drops r/g/b: %d / %d / %d",
        d.r or 0, d.g or 0, d.b or 0)

    local parts = {}
    if inf.r then table.insert(parts, "R∞") end
    if inf.g then table.insert(parts, "G∞") end
    if inf.b then table.insert(parts, "B∞") end
    local infText = (#parts > 0) and table.concat(parts, " ") or "none"
    local text3 = "infinite: " .. infText

    local w = 160
    local h = 30
    local x = bx + 8
    local y = by - h - 4

    love.graphics.setColor(0, 0, 0, 0.8)
    love.graphics.rectangle("fill", x, y, w, h)
    love.graphics.setColor(0.3, 0.7, 0.9, 1)
    love.graphics.rectangle("line", x + 0.5, y + 0.5, w - 1, h - 1)

    love.graphics.setColor(1, 1, 1, 1)
    Text.draw(text1, x + 3, y + 3, 1)
    Text.draw(text2, x + 3, y + 11, 1)
    Text.draw(text3, x + 3, y + 19, 1)
end

local function drawInventoryOverlay()
    local slots = Inventory.getSlots() or {}
    local unlocked, maxSlots = Inventory.getUnlockedSlots()
    unlocked = unlocked or #slots

    for index = 1, INV_COLS * INV_ROWS do
        local col = (index - 1) % INV_COLS
        local row = math.floor((index - 1) / INV_COLS)

        local x = INV_X + col * INV_SLOT_W
        local y = INV_Y + row * (INV_SLOT_H - 2) + 2

        love.graphics.setColor(1, 1, 1, 1)

        if index > unlocked then
            MainBitmap.drawKey("lock", x, y)
        else
            local slot = slots[index]
            if slot then
                local def = Items.get(slot.id)
                if def and def.spriteKey then
                    MainBitmap.drawKey(def.spriteKey, x, y)

                    local ports = slot.ports
                    if ports then
                        local dirs = {}

                        if ports.entrance then
                            dirs[ports.entrance] = dirs[ports.entrance] or {}
                            dirs[ports.entrance].entrance = true
                        end
                        if ports.exit then
                            dirs[ports.exit] = dirs[ports.exit] or {}
                            dirs[ports.exit].exit = true
                        end
                        if ports.exit1 then
                            dirs[ports.exit1] = dirs[ports.exit1] or {}
                            dirs[ports.exit1].exit = true
                        end
                        if ports.exit2 then
                            dirs[ports.exit2] = dirs[ports.exit2] or {}
                            dirs[ports.exit2].exit = true
                        end

                        for dir, flags in pairs(dirs) do
                            local key
                            if flags.entrance and flags.exit then
                                key = "blip_yellow"
                            elseif flags.entrance then
                                key = "blip_green"
                            elseif flags.exit then
                                key = "blip_red"
                            end
                            if key then
                                drawPortBlipIcon(key, x, y, dir)
                            end
                        end
                    end
                else
                end

            end
        end

        if index == selectedInventoryIndex then
            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.rectangle("line", x, y, 16, 16)
        end
    end
end


local function spawnCurrentRound()
    local wave = waves and waves[currentRound]
    if wave then
        eraserActive = false
        Enemies.spawnFromWave(wave)
        phase = Phase.WAVE
    end
end

local function hitRoundsReroll(x, y)
    local b = gameplay._roundsRerollButton
    if not b then return false end
    return x >= b.x and x <= b.x + b.w
       and y >= b.y and y <= b.y + b.h
end


local function drawRoundsPanel()
    if not roundsPanelOpen or not waves then return end

    local px, py, pw, ph = 80, 40, 540, 260
    love.graphics.setColor(0, 0, 0, 0.8)
    love.graphics.rectangle("fill", px, py, pw, ph)
    love.graphics.setColor(0.2, 0.4, 0.5, 1)
    love.graphics.rectangle("line", px + 0.5, py + 0.5, pw - 1, ph - 1)

    love.graphics.setColor(1, 1, 1, 1)
    Text.draw("WAVES TABLE", px + 4, py + 4, 1)

    local headerY = py + 16
    Text.draw("Idx",       px +  4, headerY, 1)
    Text.draw("Type",      px + 28, headerY, 1)
    Text.draw("Groups",    px + 120, headerY, 1)

    local rowY = headerY + 10

    for i = 1, maxRounds do
        local wv = waves[i]
        if wv then
            local y = rowY + (i - 1) * 10
            if y > py + ph - 12 then break end

            local labelType = wv.isBoss and "BOSS" or "Norm"

            local visibleCount = (Player.getFutureVisible and Player.getFutureVisible()) or 3
            local visibleFrom  = currentRound
            local visibleTo    = math.min(maxRounds, currentRound + visibleCount - 1)
            if i < visibleFrom then
                love.graphics.setColor(0.6, 0.6, 0.6, 1)
            elseif i <= visibleTo then
                love.graphics.setColor(1, 1, 1, 1)
            else
                love.graphics.setColor(0.8, 0.8, 0.9, 1)
            end

            Text.draw(string.format("%2d", i), px + 4, y, 1)
            Text.draw(labelType, px + 28, y, 1)

            local gx = px + 120
            local groupText = ""
            for gi, g in ipairs(wv.groups or {}) do
                if gi > 1 then groupText = groupText .. "  " end
                groupText = groupText .. string.format(
                    "%s %d@ x%d Lane %d",
                    g.color, g.hp or 1, g.count or 1, g.lane or 1
                )
            end
            Text.draw(groupText, gx, y, 1)
        end
    end

    local rrX, rrY, rrW, rrH = px + pw - 105, py + ph - 24, 80, 16
    love.graphics.setColor(0.1, 0.1, 0.15, 1)
    love.graphics.rectangle("fill", rrX, rrY, rrW, rrH)
    love.graphics.setColor(0.6, 0.9, 0.6, 1)
    love.graphics.rectangle("line", rrX + 0.5, rrY + 0.5, rrW - 1, rrH - 1)
    love.graphics.setColor(1, 1, 1, 1)
    Text.draw("REROLL NEXT ($2)", rrX + 4, rrY + 4, 1)

    gameplay._roundsRerollButton = { x = rrX, y = rrY, w = rrW, h = rrH }
end

local function drawRunEndScreen()
    love.graphics.setColor(0, 0, 0, 0.9)
    love.graphics.rectangle("fill", 0, 0, C.VIRTUAL_W, C.VIRTUAL_H)

    local msg
    if runOutcome == "win" then
        msg = "YOU WIN"
    else
        msg = "GAME OVER"
    end

    love.graphics.setColor(1, 1, 1, 1)
    local cx = math.floor(C.VIRTUAL_W / 2 - 60)
    local cy = math.floor(C.VIRTUAL_H / 2 - 20)

    Text.draw(msg, cx, cy, 3)
    Text.draw("Click to return to title", cx - 40, cy + 30, 2)
end


local function drawGridAndBeams()

    local gridColor = C.COLOR.grid
    love.graphics.setColor(gridColor[1], gridColor[2], gridColor[3], 1)

    for aId, bId in Grid.eachEdge() do
        local na = Grid.nodes[aId]
        local nb = Grid.nodes[bId]
        local x1, y1 = snap(na.x), snap(na.y)
        local x2, y2 = snap(nb.x), snap(nb.y)
        PixelLine.draw(x1, y1, x2, y2)
    end

    local bounds = Grid.bounds
    local topY   = snap(bounds.minY - Grid.slotDy)
    local botY   = snap(bounds.maxY + Grid.slotDy * 0.5)
    for k = 1, #Grid.channels do
        local cx = snap(Grid.channels[k])
        PixelLine.draw(cx, topY, cx, botY)
    end

    if beamsByEdge then
        for aId, bId in Grid.eachEdge() do
            local key  = Beams.edgeKey(aId, bId)
            local beam = beamsByEdge[key]
            if beam and beam.drops then
                local name = BeamColor.classifyBeam(beam)
                local col
                if name and C.BEAM_COLOR[name] then
                    col = C.BEAM_COLOR[name]
                else
                    col = { 1, 1, 1, 1 }
                end

                local na = Grid.nodes[aId]
                local nb = Grid.nodes[bId]
                local x1, y1 = snap(na.x), snap(na.y)
                local x2, y2 = snap(nb.x), snap(nb.y)
                love.graphics.setColor(col[1], col[2], col[3], col[4])
                PixelLine.draw(x1, y1, x2, y2)

                if beam.infinite then
                    local mx = snap((x1 + x2) / 2)
                    local my = snap((y1 + y2) / 2)
                    love.graphics.setColor(1, 1, 1, 1)
                    love.graphics.rectangle("fill", mx - 1, my - 1, 3, 3)
                end
            end
        end
    end
    
    love.graphics.setColor(1, 1, 1, 1)
    local img = Assets.mainBitmap
    for tower in Towers.each() do
        local node = Grid.nodes[tower.nodeId]
        if node then
            local x, y = snap(node.x), snap(node.y)
            if tower.spriteKey then
                MainBitmap.drawKey(tower.spriteKey, x - 8, y - 8)
            else
                local col = C.BEAM_COLOR[tower.color] or {1,1,1,1}
                love.graphics.setColor(col[1], col[2], col[3], 1)
                love.graphics.rectangle("fill", x - 3, y - 3, 6, 6)
                love.graphics.setColor(1, 1, 1, 1)
            end

            if tower.category == "source"
            or tower.category == "mirrorer"
            or tower.category == "splitter"
            or tower.category == "multiplier" then

                local dirs = {}

                if tower.entranceDir then
                    dirs[tower.entranceDir] = dirs[tower.entranceDir] or {}
                    dirs[tower.entranceDir].entrance = true
                end

                if tower.exitDir then
                    dirs[tower.exitDir] = dirs[tower.exitDir] or {}
                    dirs[tower.exitDir].exit = true
                end

                if tower.exitDir1 then
                    dirs[tower.exitDir1] = dirs[tower.exitDir1] or {}
                    dirs[tower.exitDir1].exit = true
                end

                if tower.exitDir2 then
                    dirs[tower.exitDir2] = dirs[tower.exitDir2] or {}
                    dirs[tower.exitDir2].exit = true
                end

                for dir, flags in pairs(dirs) do
                    local key
                    if flags.entrance and flags.exit then
                        key = "blip_yellow"
                    elseif flags.entrance then
                        key = "blip_green"
                    elseif flags.exit then
                        key = "blip_red"
                    end

                    if key then
                        drawPortBlipWorld(key, x, y, dir)
                    end
                end
            end
            if tower.category == "harvester" then
                for _, dir in ipairs({ "UPRIGHT", "DOWNRIGHT", "DOWNLEFT", "UPLEFT" }) do
                    drawPortBlipWorld("blip_green", x, y, dir)
                end
            end
        end
    end


    love.graphics.setColor(1, 1, 1, 1)
    local nodeQuad = Assets.quads.nodeBlip
    for node in Grid.eachNode() do
        if node.row >= 1 then
            local x, y = snap(node.x), snap(node.y)
            love.graphics.draw(img, nodeQuad, x - 8, y - 8)
        end
    end
end

local function drawDevPalette()
    for _, b in ipairs(devButtons) do
        local isSelected = (b.typeId == selectedTypeId)

        love.graphics.setColor(0.1, 0.1, 0.15, 1)
        love.graphics.rectangle("fill", b.x, b.y, b.w, b.h)
        love.graphics.setColor(0.5, 0.7, 0.9, 1)
        love.graphics.rectangle("line", b.x + 0.5, b.y + 0.5, b.w - 1, b.h - 1)

        if isSelected then
            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.rectangle("line", b.x + 2.5, b.y + 2.5, b.w - 5, b.h - 5)
        end

        local def = Towers.types[b.typeId]
        if def and Assets.quads[def.spriteQuad] then
            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.draw(
                Assets.mainBitmap,
                Assets.quads[def.spriteQuad],
                b.x + b.w/2 - 8,
                b.y + b.h/2 - 8
            )
        else
            love.graphics.setColor(1, 1, 1, 1)
            Text.draw(b.label, b.x + 7, b.y + 7, 1)
        end
    end
end

function gameplay:draw()
    local bg = C.COLOR.bg
    love.graphics.setColor(bg[1], bg[2], bg[3], 1)
    love.graphics.rectangle("fill", 0, 0, C.VIRTUAL_W, C.VIRTUAL_H)

    if phase == Phase.GAMEOVER then
        local sw, sh = C.VIRTUAL_W, C.VIRTUAL_H

        love.graphics.setColor(0, 0, 0, 0.8)
        love.graphics.rectangle("fill", 0, 0, sw, sh)

        love.graphics.setColor(1, 1, 1, 1)
        local msg
        if gameoverReason == "win" then
            msg = "YOU WIN!"
        else
            msg = "GAME OVER"
        end

        local cx = math.floor(sw / 2 - 60)
        local cy = math.floor(sh / 2 - 20)

        Text.draw(msg, cx, cy, 3)
        Text.draw("Click to return to title", cx - 10, cy + 30, 1)

        return
    end

    if phase == Phase.SHOP then
        drawGridAndBeams()
        drawInventoryOverlay()
    else
        drawGridAndBeams()
        Hud.draw()
        if DEV_MODE then
            drawDevPalette()
        end
        Enemies.draw()

        drawInventoryOverlay()

        if phase == "placement" then
            love.graphics.setColor(1, 1, 1, 1)
            Text.draw("ERASER", eraserButton.x, eraserButton.y - 10, 1)

            love.graphics.setColor(0, 0, 0, 0.8)
            love.graphics.rectangle("fill",
                eraserButton.x - 1,
                eraserButton.y - 1,
                eraserButton.w + 2,
                eraserButton.h + 2
            )

            if eraserActive then
                love.graphics.setColor(1, 0.4, 0.4, 1)
            else
                love.graphics.setColor(0.5, 0.8, 0.8, 1)
            end
            love.graphics.rectangle("line",
                eraserButton.x - 1 + 0.5,
                eraserButton.y - 1 + 0.5,
                eraserButton.w + 2 - 1,
                eraserButton.h + 2 - 1
            )

            local quad = Assets.quads.eraser
            if quad then
                love.graphics.setColor(1, 1, 1, 1)
                love.graphics.draw(Assets.mainBitmap, quad, eraserButton.x, eraserButton.y)
            end
        end

        if phase == Phase.PLACE then
            love.graphics.setColor(0.1, 0.1, 0.15, 1)
            love.graphics.rectangle("fill", waveButton.x, waveButton.y, waveButton.w, waveButton.h)
            love.graphics.setColor(0.5, 0.8, 0.5, 1)
            love.graphics.rectangle("line",
                waveButton.x + 0.5, waveButton.y + 0.5,
                waveButton.w - 1, waveButton.h - 1
            )
            love.graphics.setColor(1, 1, 1, 1)
            Text.draw("NEXT WAVE", waveButton.x + 2, waveButton.y + 4, 1)
        end

        Text.draw("GAMEPLAY (place RGB sources)", 10, 10, 1)
        drawBeamTooltip()
    end

    if phase == Phase.SHOP then
        drawShop()
    end

    love.graphics.setColor(0.1, 0.1, 0.15, 0.95)
    love.graphics.rectangle("fill", roundsButton.x, roundsButton.y, roundsButton.w, roundsButton.h)
    love.graphics.setColor(0.5, 0.8, 0.8, 1)
    love.graphics.rectangle("line",
        roundsButton.x + 0.5, roundsButton.y + 0.5,
        roundsButton.w - 1, roundsButton.h - 1
    )
    love.graphics.setColor(1, 1, 1, 1)
    Text.draw("FUTURE WAVES", roundsButton.x + 4, roundsButton.y + 4, 1)

    drawRoundsPanel()

    love.graphics.setColor(1, 1, 1, 1)
    Text.draw(string.format("ROUND %d / %d (%s)", currentRound, maxRounds, phase), 10, 30, 1)

    local hp, maxHp = Player.getHp()
    Text.draw(string.format("%d/%d@", hp, maxHp), 465, 305, 2)

    local money, baseMoney = Player.getMoney()
    Text.draw(string.format("$%d/$%d", money, baseMoney), 540, 325, 2)

    local regen  = Player.regen or 0
    local buffer = Player.buffer or 0

    Text.draw(string.format("REGEN:%d", regen),  465, 295, 1)
    Text.draw(string.format("BUFFER:%d", buffer), 540, 295, 1)
end



local function findNodeAt(x, y, radius)
    radius = radius or 6
    local r2 = radius * radius
    local closestId = nil
    local closestDist2 = nil

    for node in Grid.eachNode() do
        if node.row >= 1 then
            local dx = x - node.x
            local dy = y - node.y
            local d2 = dx*dx + dy*dy
            if d2 <= r2 and (not closestDist2 or d2 < closestDist2) then
                closestDist2 = d2
                closestId = node.id
            end
        end
    end


    return closestId
end

local function hitWaveButton(x, y)
    return x >= waveButton.x and x <= waveButton.x + waveButton.w
       and y >= waveButton.y and y <= waveButton.y + waveButton.h
end

local function hitDevButton(x, y)
    for _, b in ipairs(devButtons) do
        if x >= b.x and x <= b.x + b.w and y >= b.y and y <= b.y + b.h then
            return b
        end
    end
    return nil
end

function gameplay:keypressed(key)
end

function gameplay:mousepressed(x, y, button)
    if phase == Phase.GAMEOVER then
        if button == 1 then
            Player.reset()

            local titleScene = require("scenes.title")
            Scene.set(titleScene, "title")
        end
        return
    end

    if button == 1 then
        if roundsPanelOpen and hitRoundsReroll(x, y)
            and phase == Phase.PLACE and not Enemies.isActive() then

            local usedCoupon = false
            local ok, Inventory = pcall(require, "core.inventory")
            if ok and Inventory and Inventory.consumeFirst then
                usedCoupon = Inventory.consumeFirst("qualia_chartreuse")
            end

            if usedCoupon then
                Waves.rerollInPlace(waves, currentRound)
            else
                local Player = require("core.player")
                if Player.spend(2) then
                    Waves.rerollInPlace(waves, currentRound)
                else
                end
            end

            return
        end

        if phase == Phase.PLACE and hitWaveButton(x, y) and not Enemies.isActive() then
            spawnCurrentRound()
            return
        end

        if (phase == Phase.PLACE or phase == Phase.SHOP) and hitRoundsButton(x, y) then
            roundsPanelOpen = not roundsPanelOpen
            return
        end

        if phase == Phase.SHOP then
            if hitButtonRect(shopNextButton, x, y) then
                phase = Phase.PLACE
                return
            end

            if hitButtonRect(shopRerollButton, x, y) then
                local usedCoupon = false
                local ok, Inventory = pcall(require, "core.inventory")
                if ok and Inventory and Inventory.consumeFirst then
                    usedCoupon = Inventory.consumeFirst("qualia_chartreuse")
                end

                if usedCoupon then
                    buildShopForCurrentRound()
                else
                    local Player = require("core.player")
                    if Player.spend(2) then
                        buildShopForCurrentRound()
                    else
                    end
                end

                return
            end

            local idx = hitShopItem(x, y)
            if idx then
                buyShopItem(idx)
                return
            end

            return
        end

        if phase ~= Phase.PLACE then
            return
        end
        
        if hitEraserButton(x, y) then
            eraserActive = not eraserActive
            if eraserActive then
                selectedInventoryIndex = nil
                selectedTypeId         = nil
            end
            return
        end

        local invIndex = hitInventorySlot(x, y)
        if invIndex then
            local slots = Inventory.getSlots()
            local slot  = slots[invIndex]
            local def   = slot and Items.get(slot.id)

            if def and def.kind == "qualia" then
                if def.effect == "upgrade_tower" then
                    if selectedInventoryIndex == invIndex then
                        selectedInventoryIndex = nil
                    else
                        selectedInventoryIndex = invIndex
                    end
                    return
                else
                    useQualia(invIndex)
                    return
                end
            else
                eraserActive = false
                if selectedInventoryIndex == invIndex then
                    selectedInventoryIndex = nil
                else
                    selectedInventoryIndex = invIndex
                end
                return
            end
        end

        if DEV_MODE then
            local b = hitDevButton(x, y)
            if b then
                selectedTypeId = b.typeId
                eraserActive   = false
                return
            end
        end

        local nodeId = findNodeAt(x, y, 8)
        if nodeId then
            if eraserActive then
                Towers.remove(nodeId)
                recomputeBeams()
                return
            end

            if selectedInventoryIndex then
                local used = useInventoryOnNode(selectedInventoryIndex, nodeId)
                if used then
                    selectedInventoryIndex = nil
                    return
                end
            end

            if selectedTypeId then
                local existing = Towers.getAtNode(nodeId)
                if existing and existing.typeId == selectedTypeId then
                    local mode = (love.keyboard.isDown("lshift", "rshift") and "ccw") or "cw"
                    Towers.rotate(nodeId, mode)
                else
                    Towers.place(selectedTypeId, nodeId)
                end
                recomputeBeams()
            end
        end
    end
end


function gameplay:mousereleased(x, y, button)
end

return gameplay
