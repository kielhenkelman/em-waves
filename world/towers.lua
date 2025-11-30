

local Grid = require("world.grid")

local Towers = {}

local dirCycle = { "UPRIGHT", "DOWNRIGHT", "DOWNLEFT", "UPLEFT" }
local dirIndex = {}

local allDirs = { "UPRIGHT", "DOWNRIGHT", "DOWNLEFT", "UPLEFT" }

local oppositeDir = {
    UPRIGHT   = "DOWNLEFT",
    DOWNLEFT  = "UPRIGHT",
    DOWNRIGHT = "UPLEFT",
    UPLEFT    = "DOWNRIGHT",
}

local function randomChoice(list)
    return list[math.random(#list)]
end

local function randomDir()
    return randomChoice(allDirs)
end


for i, name in ipairs(dirCycle) do
    dirIndex[name] = i
end

local function rotateDirName(name, step)
    if not name then return nil end
    local idx = dirIndex[name]
    if not idx then return name end
    local n = #dirCycle
    idx = ((idx - 1 + step) % n) + 1
    return dirCycle[idx]
end

Towers.types = {
    red_source = {
        id         = "red_source",
        color      = "red",
        power      = 1,
        defaultDir = "DOWNRIGHT",
        spriteQuad = "redSource",
        category   = "source",
        spriteKey  = "source_red",
    },
    green_source = {
        id         = "green_source",
        color      = "green",
        power      = 1,
        defaultDir = "DOWNRIGHT",
        spriteQuad = "greenSource",
        category   = "source",
        spriteKey  = "source_green",
    },
    blue_source = {
        id         = "blue_source",
        color      = "blue",
        power      = 1,
        defaultDir = "DOWNRIGHT",
        spriteQuad = "blueSource",
        category   = "source",
        spriteKey  = "source_blue",
    },

    mirrorer = {
        id          = "mirrorer",
        color       = nil,
        power       = 0,
        defaultDir  = nil,
        spriteQuad  = "mirrorer",
        category    = "mirrorer",
        spriteKey   = "mirrorer",
    },

    multiplier = {
        id         = "multiplier",
        color      = nil,
        power      = 0,
        category   = "multiplier",
        spriteQuad = "multiplier",
        spriteKey  = "multiplier",
    },

    splitter = {
        id          = "splitter",
        color       = nil,
        power       = 0,
        defaultDir  = nil,
        spriteQuad  = "splitter",
        category    = "splitter",
        spriteKey   = "splitter",
    },
    harvester_red = {
        id         = "harvester_red",
        color      = "red",
        power      = 0,
        defaultDir = nil,
        spriteQuad = "harvester_red",
        category   = "harvester",
        spriteKey  = "harvester_red",
    },
    harvester_green = {
        id         = "harvester_green",
        color      = "green",
        power      = 0,
        defaultDir = nil,
        spriteQuad = "harvester_green",
        category   = "harvester",
        spriteKey  = "harvester_green",
    },
    harvester_blue = {
        id         = "harvester_blue",
        color      = "blue",
        power      = 0,
        defaultDir = nil,
        spriteQuad = "harvester_blue",
        category   = "harvester",
        spriteKey  = "harvester_blue",
    },
    harvester_cyan = {
        id         = "harvester_cyan",
        color      = "cyan",
        power      = 0,
        defaultDir = nil,
        spriteQuad = "harvester_cyan",
        category   = "harvester",
        spriteKey  = "harvester_cyan",
    },
    harvester_magenta = {
        id         = "harvester_magenta",
        color      = "magenta",
        power      = 0,
        defaultDir = nil,
        spriteQuad = "harvester_magenta",
        category   = "harvester",
        spriteKey  = "harvester_magenta",
    },
    harvester_yellow = {
        id         = "harvester_yellow",
        color      = "yellow",
        power      = 0,
        defaultDir = nil,
        spriteQuad = "harvester_yellow",
        category   = "harvester",
        spriteKey  = "harvester_yellow",
    },
    harvester_white = {
        id         = "harvester_white",
        color      = "white",
        power      = 0,
        defaultDir = nil,
        spriteQuad = "harvester_white",
        category   = "harvester",
        spriteKey  = "harvester_white",
    },
    harvester_chartreuse = {
        id         = "harvester_chartreuse",
        color      = "chartreuse",
        power      = 0,
        defaultDir = nil,
        spriteQuad = "harvester_chartreuse",
        category   = "harvester",
        spriteKey  = "harvester_chartreuse",
    },
    harvester_amber = {
        id         = "harvester_amber",
        color      = "amber",
        power      = 0,
        defaultDir = nil,
        spriteQuad = "harvester_amber",
        category   = "harvester",
        spriteKey  = "harvester_amber",
    },
    harvester_azure = {
        id         = "harvester_azure",
        color      = "azure",
        power      = 0,
        defaultDir = nil,
        spriteQuad = "harvester_azure",
        category   = "harvester",
        spriteKey  = "harvester_azure",
    },
    harvester_mint = {
        id         = "harvester_mint",
        color      = "mint",
        power      = 0,
        defaultDir = nil,
        spriteQuad = "harvester_mint",
        category   = "harvester",
        spriteKey  = "harvester_mint",
    },
    harvester_fuchsia = {
        id         = "harvester_fuchsia",
        color      = "fuchsia",
        power      = 0,
        defaultDir = nil,
        spriteQuad = "harvester_fuchsia",
        category   = "harvester",
        spriteKey  = "harvester_fuchsia",
    },
    harvester_purple = {
        id         = "harvester_purple",
        color      = "purple",
        power      = 0,
        defaultDir = nil,
        spriteQuad = "harvester_purple",
        category   = "harvester",
        spriteKey  = "harvester_purple",
    },
}

function Towers.randomPortsForType(typeId)
    local def = Towers.types[typeId]
    if not def then
        return {}
    end

    if def.category == "source" then
        local exit = randomDir()
        return {
            exit = exit,
        }
    end

    if typeId == "mirrorer" then
        local entrance = randomDir()
        local forbidden = oppositeDir[entrance]

        local choices = {}
        for _, d in ipairs(allDirs) do
            if d ~= forbidden then
                table.insert(choices, d)
            end
        end
        local exit = randomChoice(choices)

        return {
            entrance = entrance,
            exit     = exit,
        }
    end

    if typeId == "splitter" then
        local entrance = randomDir()

        local candidates = {}
        for _, d in ipairs(allDirs) do
            if d ~= entrance then
                table.insert(candidates, d)
            end
        end

        local exit1 = candidates[math.random(#candidates)]
        local exit2 = exit1
        while exit2 == exit1 do
            exit2 = candidates[math.random(#candidates)]
        end

        return {
            entrance = entrance,
            exit1    = exit1,
            exit2    = exit2,
        }
    end

    if def.category == "multiplier" then
        local entrance = randomDir()
        local exit     = oppositeDir[entrance] or entrance
        return {
            entrance = entrance,
            exit     = exit,
        }
    end

    if def.category == "harvester" then
        return {}
    end

    return {}
end


Towers._all    = {}
Towers._byNode = {}

function Towers.init()
    Towers._all    = {}
    Towers._byNode = {}
end

function Towers.getAtNode(nodeId)
    return Towers._byNode[nodeId]
end

function Towers.place(typeId, nodeId, ports)
    local def  = Towers.types[typeId]
    local node = Grid.nodes[nodeId]
    if not def or not node or not node.canPlace then
        return nil
    end

    if Towers._byNode[nodeId] then
        Towers.remove(nodeId)
    end

    local tower = {
        typeId     = def.id,
        nodeId     = nodeId,
        row        = node.row,
        slot       = node.slot,
        dir        = def.defaultDir,
        color      = def.color,
        power      = def.power,
        spriteQuad = def.spriteQuad,
        spriteKey  = def.spriteKey,
        category   = def.category,
        yellowStacks = 0,
    }

    local p = ports or Towers.randomPortsForType(typeId)
    tower.entranceDir = p.entrance
    tower.exitDir     = p.exit
    tower.exitDir1    = p.exit1 or p.exitDir1
    tower.exitDir2    = p.exit2 or p.exitDir2

    if def.category == "source" and tower.exitDir then
        tower.dir = tower.exitDir
    end

    if def.category == "multiplier" then
        tower.multiplierLevel = 1 
    end

    table.insert(Towers._all, tower)
    Towers._byNode[nodeId] = tower
    return tower
end

function Towers.remove(nodeId)
    local t = Towers._byNode[nodeId]
    if not t then return end

    Towers._byNode[nodeId] = nil
    for i = #Towers._all, 1, -1 do
        if Towers._all[i] == t then
            table.remove(Towers._all, i)
            break
        end
    end
end

function Towers.addYellowUpgrade(nodeId, stacks)
    stacks = stacks or 1
    local t = Towers._byNode[nodeId]
    if not t then
        return false
    end

    t.yellowStacks = (t.yellowStacks or 0) + stacks

    if t.category == "source" then
        t.power = (t.power or 1) + stacks

    elseif t.category == "multiplier" then
        t.multiplierLevel = (t.multiplierLevel or 1) + stacks
    end

    return true
end

function Towers.rotate(nodeId, mode)
    local t = Towers._byNode[nodeId]
    if not t then return end

    local step = (mode == "ccw") and -1 or 1

    t.dir        = rotateDirName(t.dir, step)
    t.entranceDir = rotateDirName(t.entranceDir, step)
    t.exitDir     = rotateDirName(t.exitDir, step)
    t.exitDir1    = rotateDirName(t.exitDir1, step)
    t.exitDir2    = rotateDirName(t.exitDir2, step)

    return t
end

function Towers.each()
    local i = 0
    local n = #Towers._all
    return function()
        i = i + 1
        if i <= n then
            return Towers._all[i]
        end
    end
end

function Towers.getSources()
    local list = {}
    for _, t in ipairs(Towers._all) do
        if t.category == "source" then
            table.insert(list, {
                nodeId = t.nodeId,
                row    = t.row,
                slot   = t.slot,
                dir    = t.dir,
                color  = t.color,
                power  = t.power,
            })
        end
    end
    return list
end

return Towers
