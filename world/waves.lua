
local Waves = {}

local baseDiff = {
    red     = 1,
    green   = 2,
    blue    = 3,
    yellow  = 4,
    magenta = 5,
    cyan    = 6,
}

local function randInt(a, b)
    return love.math.random(a, b)
end

local function pickLane(usedLanes)
    local lane = randInt(1, 8)
    local tries = 0
    while usedLanes[lane] and tries < 10 do
        lane = randInt(1, 8)
        tries = tries + 1
    end
    usedLanes[lane] = true
    return lane
end

local function generateNormalWave(index, cfg)
    local target     = cfg.targetDifficulty
    local maxHp      = cfg.maxHp
    local allowed    = cfg.allowedColors
    local remaining  = target
    local groups     = {}
    local usedLanes  = {}

    while remaining >= 5 and #groups < 3 do
        local color = allowed[randInt(1, #allowed)]
        local base  = baseDiff[color] or 1

        local minGroup = base * 1 * 5
        if remaining < minGroup then
            break
        end

        local maxHpAffordable = math.min(
            maxHp,
            math.max(1, math.floor(remaining / (base * 5)))
        )
        if maxHpAffordable < 1 then break end

        local hp = randInt(1, maxHpAffordable)

        local maxCount = math.min(
            10,
            math.max(5, math.floor(remaining / (base * hp)))
        )
        if maxCount < 5 then break end

        local count = randInt(5, maxCount)
        local groupDifficulty = base * hp * count

        remaining = remaining - groupDifficulty

        table.insert(groups, {
            color      = color,
            hp         = hp,
            count      = count,
            lane       = pickLane(usedLanes),
            shellInner = nil,
            shellOuter = nil,
            doubleDamage = false,
        })
    end

    return {
        index           = index,
        isBoss          = false,
        totalDifficulty = target - remaining,
        groups          = groups,
    }
end

local function generateBossWave(index)
    local bossDef

    if index == 5 then
        local choice = randInt(1, 2)
        if choice == 1 then
            bossDef = {
                color = "mint",
                hp    = 1,
            }
        else
            bossDef = {
                color = "purple",
                hp    = 1,
            }
        end
    elseif index == 10 then
        local choice = randInt(1, 2)
        if choice == 1 then
            bossDef = {
                color = "fuchsia",
                hp    = 2,
            }
        else
            bossDef = {
                color = "amber",
                hp    = 2,
            }
        end
    elseif index == 15 then
        local choice = randInt(1, 2)
        if choice == 1 then
            bossDef = {
                color = "azure",
                hp    = 3,
            }
        else
            bossDef = {
                color = "chartreuse",
                hp    = 3,
            }
        end
    elseif index == 20 then
        bossDef = {
            color = "white",
            hp    = 4,
        }
    end

    local lane = randInt(1, 8)

    return {
        index           = index,
        isBoss          = true,
        totalDifficulty = nil,
        groups          = {
            {
                color        = bossDef.color,
                hp           = bossDef.hp,
                count        = 1,
                lane         = lane,
                doubleDamage = true,
            }
        },
    }
end


local function generateWaveByIndex(index)
    if index == 1 then
        return generateNormalWave(1, {
            targetDifficulty = 5,
            maxHp            = 1,
            allowedColors    = { "red" },
        })
    elseif index == 2 then
        return generateNormalWave(2, {
            targetDifficulty = 10,
            maxHp            = 2,
            allowedColors    = { "red", "green" },
        })
    elseif index == 3 then
        return generateNormalWave(3, {
            targetDifficulty = 15,
            maxHp            = 3,
            allowedColors    = { "red", "green", "blue" },
        })
    elseif index == 4 then
        return generateNormalWave(4, {
            targetDifficulty = 20,
            maxHp            = 3,
            allowedColors    = { "red", "green", "blue" },
        })
    elseif index == 5 then
        return generateBossWave(5)
    elseif index >= 6 and index <= 9 then
        local cfg = {
            [6] = { targetDifficulty = 30, maxHp = 4 },
            [7] = { targetDifficulty = 40, maxHp = 4 },
            [8] = { targetDifficulty = 50, maxHp = 4 },
            [9] = { targetDifficulty = 60, maxHp = 4 },
        }
        return generateNormalWave(index, {
            targetDifficulty = cfg[index].targetDifficulty,
            maxHp            = cfg[index].maxHp,
            allowedColors    = { "red", "green", "blue", "yellow", "magenta", "cyan" },
        })
    elseif index == 10 then
        return generateBossWave(10)
    elseif index >= 11 and index <= 14 then
        local cfg = {
            [11] = { targetDifficulty = 80  },
            [12] = { targetDifficulty = 100 },
            [13] = { targetDifficulty = 120 },
            [14] = { targetDifficulty = 140 },
        }
        return generateNormalWave(index, {
            targetDifficulty = cfg[index].targetDifficulty,
            maxHp            = 5,
            allowedColors    = { "red", "green", "blue", "yellow", "magenta", "cyan" },
        })
    elseif index == 15 then
        return generateBossWave(15)
    elseif index >= 16 and index <= 19 then
        local cfg = {
            [16] = { targetDifficulty = 180 },
            [17] = { targetDifficulty = 220 },
            [18] = { targetDifficulty = 260 },
            [19] = { targetDifficulty = 280 },
        }
        return generateNormalWave(index, {
            targetDifficulty = cfg[index].targetDifficulty,
            maxHp            = 5,
            allowedColors    = { "red", "green", "blue", "yellow", "magenta", "cyan" },
        })
    elseif index == 20 then
        return generateBossWave(20)
    end
end

function Waves.generateAll(seed)
    seed = seed or os.time()
    love.math.setRandomSeed(seed)

    local waves = {}
    for i = 1, 20 do
        waves[i] = generateWaveByIndex(i)
    end
    return waves
end

function Waves.rerollInPlace(waves, index)
    if not waves or index < 1 or index > 20 then return end
    waves[index] = generateWaveByIndex(index)
end

return Waves
