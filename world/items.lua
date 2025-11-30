
local Items = {}
local Towers = require("world.towers")

Items.defs = {
    source_red = {
        id        = "source_red",
        name      = "Red Laser Source",
        shortName = "Red",
        shortName2 = "Source",
        kind      = "tower",
        price     = 6,
        towerColor = "red",
        spriteKey = "source_red",
    },
    source_green = {
        id        = "source_green",
        name      = "Green Laser Source",
        shortName = "Green",
        shortName2 = "Source",
        kind      = "tower",
        price     = 6,
        towerColor = "green",
        spriteKey = "source_green",
    },
    source_blue = {
        id        = "source_blue",
        name      = "Blue Laser Source",
        shortName = "Blue",
        shortName2 = "Source",
        kind      = "tower",
        price     = 6,
        towerColor = "blue",
        spriteKey = "source_blue",
    },

    rot_cw = {
        id        = "rot_cw",
        name      = "Clockwise Rotator",
        shortName = "Clockwise",
        shortName2 = "Rotator",
        kind      = "rotator",
        rotDir    = "cw",
        price     = 2,
        spriteKey = "rot_cw",
    },
    rot_ccw = {
        id        = "rot_ccw",
        name      = "Counterclockwise Rotator",
        shortName = "Counterclockwise",
        shortName2 = "Rotator",
        kind      = "rotator",
        rotDir    = "ccw",
        price     = 2,
        spriteKey = "rot_ccw",
    },

        multiplier = {
        id        = "multiplier",
        name      = "Multiplier",
        shortName = "Multiplier",
        shortName2 = "Tower",
        kind      = "tower",
        price     = 4,
        spriteKey = "multiplier",
    },
    splitter = {
        id        = "splitter",
        name      = "Splitter",
        shortName = "Splitter",
        shortName2 = "Tower",
        kind      = "tower",
        price     = 4,
        spriteKey = "splitter",
    },

    mirrorer = {
        id        = "mirrorer",
        name      = "Mirrorer",
        shortName = "Mirrorer",
        shortName2 = "Tower",
        kind      = "tower",
        price     = 4,
        spriteKey = "mirrorer",
    },

    harvester_red = {
        id        = "harvester_red",
        name      = "Red Harvester",
        shortName = "Red",
        shortName2 = "Harvester",
        kind      = "tower",
        price     = 4,
        spriteKey = "harvester_red",
    },

    harvester_green = {
        id        = "harvester_green",
        name      = "Green Harvester",
        shortName = "Green",
        shortName2 = "Harvester",
        kind      = "tower",
        price     = 4,
        spriteKey = "harvester_green",
    },

    harvester_blue = {
        id        = "harvester_blue",
        name      = "Blue Harvester",
        shortName = "Blue",
        shortName2 = "Harvester",
        kind      = "tower",
        price     = 4,
        spriteKey = "harvester_blue",
    },
    harvester_yellow = {
        id        = "harvester_yellow",
        name      = "Yellow Harvester",
        shortName = "Yellow",
        shortName2 = "Harvester",
        kind      = "tower",
        price     = 4,
        spriteKey = "harvester_yellow",
    },

    harvester_cyan = {
        id        = "harvester_cyan",
        name      = "Cyan Harvester",
        shortName = "Cyan",
        shortName2 = "Harvester",
        kind      = "tower",
        price     = 4,
        spriteKey = "harvester_cyan",
    },

    harvester_magenta = {
        id        = "harvester_magenta",
        name      = "Magenta Harvester",
        shortName = "Magenta",
        shortName2 = "Harvester",
        kind      = "tower",
        price     = 4,
        spriteKey = "harvester_magenta",
    },
    harvester_white = {
        id        = "harvester_white",
        name      = "White Harvester",
        shortName = "White",
        shortName2 = "Harvester",
        kind      = "tower",
        price     = 4,
        spriteKey = "harvester_white",
    },

    harvester_azure = {
        id        = "harvester_azure",
        name      = "Azure Harvester",
        shortName = "Azure",
        shortName2 = "Harvester",
        kind      = "tower",
        price     = 4,
        spriteKey = "harvester_azure",
    },

    harvester_chartreuse = {
        id        = "harvester_chartreuse",
        name      = "Chartreuse Harvester",
        shortName = "Chartreuse",
        shortName2 = "Harvester",
        kind      = "tower",
        price     = 4,
        spriteKey = "harvester_chartreuse",
    },
    harvester_purple = {
        id        = "harvester_purple",
        name      = "Purple Harvester",
        shortName = "Purple",
        shortName2 = "Harvester",
        kind      = "tower",
        price     = 4,
        spriteKey = "harvester_purple",
    },

    harvester_fuchsia = {
        id        = "harvester_fuchsia",
        name      = "Fuchsia Harvester",
        shortName = "Fuchsia",
        shortName2 = "Harvester",
        kind      = "tower",
        price     = 4,
        spriteKey = "harvester_fuchsia",
    },
    harvester_mint = {
        id        = "harvester_mint",
        name      = "Mint Harvester",
        shortName = "Mint",
        shortName2 = "Harvester",
        kind      = "tower",
        price     = 4,
        spriteKey = "harvester_mint",
    },

    harvester_amber = {
        id        = "harvester_amber",
        name      = "Amber Harvester",
        shortName = "Amber",
        shortName2 = "Harvester",
        kind      = "tower",
        price     = 4,
        spriteKey = "harvester_amber",
    },

    qualia_red = {
        id        = "qualia_red",
        name      = "Red Qualia",
        shortName = "Red",
        shortName2 = "Qualia",
        kind      = "qualia",
        price     = 2,
        spriteKey = "qualia_red",
        effect    = "heal",
        amount    = 4,
    },
    qualia_green = {
        id        = "qualia_green",
        name      = "Green Qualia",
        shortName = "Green",
        shortName2 = "Qualia",
        kind      = "qualia",
        price     = 2,
        spriteKey = "qualia_green",
        effect    = "base_money",
        amount    = 1,
    },
    qualia_blue = {
        id        = "qualia_blue",
        name      = "Blue Qualia",
        shortName = "Blue",
        shortName2 = "Qualia",
        kind      = "qualia",
        price     = 2,
        spriteKey = "qualia_blue",
        effect    = "rotator",
        amount    = 1,
    },
    qualia_magenta = {
        id        = "qualia_magenta",
        name      = "Magenta Qualia",
        shortName = "Magenta",
        shortName2 = "Qualia",
        kind      = "qualia",
        price     = 3,
        spriteKey = "qualia_magenta",

        effect    = "max_hp",
        amount    = 2,
    },
    qualia_cyan = {
        id        = "qualia_cyan",
        name      = "Cyan Qualia",
        shortName = "Cyan",
        shortName2 = "Qualia",
        kind      = "qualia",
        price     = 3,
        spriteKey = "qualia_cyan",

        effect    = "regen",
        amount    = 1,
    },
    qualia_amber = {
        id        = "qualia_amber",
        name      = "Amber Qualia",
        shortName = "Amber",
        shortName2 = "Qualia",
        kind      = "qualia",
        price     = 3,
        spriteKey = "qualia_amber",

        effect    = "buffer",
        amount    = 2,
    },
    qualia_purple = {
        id        = "qualia_purple",
        name      = "Purple Qualia",
        shortName = "Purple",
        shortName2 = "Qualia",
        kind      = "qualia",
        price     = 4,
        spriteKey = "qualia_purple",

        effect    = "revive_passive",
        amount    = 1,
    },
    qualia_yellow = {
        id        = "qualia_yellow",
        name      = "Yellow Qualia",
        shortName = "Yellow",
        shortName2 = "Qualia",
        kind      = "qualia",
        price     = 3,
        spriteKey = "qualia_yellow",

        effect    = "upgrade_tower",
        amount    = 1,
    },
    qualia_white = {
        id        = "qualia_white",
        name      = "White Qualia",
        shortName = "White",
        shortName2 = "Qualia",
        kind      = "qualia",
        price     = 5,
        spriteKey = "qualia_white",

        effect    = "random_aspect",
        amount    = 1,
    },

    qualia_chartreuse = {
        id        = "qualia_chartreuse",
        name      = "Chartreuse Qualia",
        shortName = "Chartreuse",
        shortName2 = "Qualia",
        kind      = "qualia",
        price     = 3,
        spriteKey = "qualia_chartreuse",

        effect    = "reroll_coupon",
        amount    = 1,
    },

    qualia_mint = {
        id        = "qualia_mint",
        name      = "Mint Qualia",
        shortName = "Mint",
        shortName2 = "Qualia",
        kind      = "qualia",
        price     = 3,
        spriteKey = "qualia_mint",

        effect    = "unlock_inventory",
        amount    = 1,
    },

    qualia_fuchsia = {
        id        = "qualia_fuchsia",
        name      = "Fuchsia Qualia",
        shortName = "Fuchsia",
        shortName2 = "Qualia",
        kind      = "qualia",
        price     = 3,
        spriteKey = "qualia_fuchsia",

        effect    = "unlock_shop",
        amount    = 1,
    },

    qualia_azure = {
        id        = "qualia_azure",
        name      = "Azure Qualia",
        shortName = "Azure",
        shortName2 = "Qualia",
        kind      = "qualia",
        price     = 3,
        spriteKey = "qualia_azure",

        effect    = "future_waves",
        amount    = 1,
    },

}


Items.baseShopPool = {
    "rot_cw",
    "rot_ccw",
    "qualia_red",
    "qualia_green",
    "qualia_magenta",
    "qualia_cyan",
    "qualia_yellow",
    "harvester_red",
    "harvester_green",
    "harvester_blue",
    "harvester_magenta",
    "harvester_cyan",
    "harvester_yellow",
    "harvester_white",
    "harvester_amber",
    "harvester_mint",
    "harvester_chartreuse",
    "harvester_azure",
    "harvester_fuchsia",
    "harvester_purple",
    "multiplier",
    "splitter",
    "mirrorer",
}

function Items.get(id)
    return Items.defs[id]
end

local function isTowerItem(def)
    return def.kind == "tower"
end

function Items.createInstance(id)
    local def = Items.get(id)
    if not def then return nil end

    local inst = {
        id = def.id,
    }

    if isTowerItem(def) then
        local towerTypeId
        if id == "source_red"   then towerTypeId = "red_source"
        elseif id == "source_green" then towerTypeId = "green_source"
        elseif id == "source_blue"  then towerTypeId = "blue_source"
        elseif id == "splitter"     then towerTypeId = "splitter"
        elseif id == "mirrorer"     then towerTypeId = "mirrorer"
        elseif id == "multiplier"   then towerTypeId = "multiplier"
        elseif id:match("^harvester_") then
            towerTypeId = "harvester_" .. id:match("^harvester_(.+)$")
        end

        if towerTypeId and Towers.randomPortsForType then
            inst.ports = Towers.randomPortsForType(towerTypeId)
            inst.towerTypeId = towerTypeId
        end
    end

    return inst
end

local function randInt(a, b)
    return love.math.random(a, b)
end

function Items.rollShopSet(roundIndex)
    local entries = {}

    local function addEntry(id)
        local inst = Items.createInstance(id)
        if not inst then
            inst = { id = id }
        end
        table.insert(entries, inst)
    end

    addEntry("source_red")
    addEntry("source_green")
    addEntry("source_blue")

    local used = {
        source_red   = true,
        source_green = true,
        source_blue  = true,
    }

    for i = 1, 3 do
        local id = nil
        for _ = 1, 10 do
            local candidate = Items.baseShopPool[randInt(1, #Items.baseShopPool)]
            if not used[candidate] then
                id = candidate
                used[id] = true
                break
            end
        end
        if id then
            addEntry(id)
        end
    end

    return entries
end


return Items
