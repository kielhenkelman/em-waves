
local Grid   = require("world.grid")
local Towers = require("world.towers")

local Beams = {}

local dirDelta = {
    DOWNRIGHT = { dr =  1, ds =  1 },
    DOWNLEFT  = { dr =  1, ds = -1 },
    UPRIGHT   = { dr = -1, ds =  1 },
    UPLEFT    = { dr = -1, ds = -1 },
}

local oppositeDir = {
    UPRIGHT   = "DOWNLEFT",
    DOWNLEFT  = "UPRIGHT",
    DOWNRIGHT = "UPLEFT",
    UPLEFT    = "DOWNRIGHT",
}

local function sameEdgeOrientation(a, b)
    return a == b
end


local function edgeKey(aId, bId)
    if aId < bId then
        return aId .. ":" .. bId
    else
        return bId .. ":" .. aId
    end
end

Beams.edgeKey = edgeKey


local function nodeIdAt(row, slot)
    local rowTable = Grid.rows[row]
    if not rowTable then return nil end
    return rowTable[slot]
end

local function addDrops(target, source)
    target.r = (target.r or 0) + (source.r or 0)
    target.g = (target.g or 0) + (source.g or 0)
    target.b = (target.b or 0) + (source.b or 0)
end

local function scaleDrops(drops, factor)
    if not factor or factor == 1 then
        return drops
    end
    return {
        r = (drops.r or 0) * factor,
        g = (drops.g or 0) * factor,
        b = (drops.b or 0) * factor,
    }
end


local function hasAnyDrops(d)
    return (d.r or 0) > 0 or (d.g or 0) > 0 or (d.b or 0) > 0
end

local function dropsSignature(d)
    return (d.r or 0) .. "," .. (d.g or 0) .. "," .. (d.b or 0)
end

local function stateKey(family, nodeId, dir, drops)
    return family .. "|" .. nodeId .. ":" .. dir .. ":" .. dropsSignature(drops)
end

local function routeDirs(tower, inDir)
    if not inDir then
        return {}
    end

    if not tower or tower.category == "source" then
        return { inDir }
    end

    if tower.category == "harvester" then
        return {}
    end

    if tower.category == "mirrorer" then
        if tower.entranceDir and tower.exitDir
        and oppositeDir[inDir] == tower.entranceDir then
            return { tower.exitDir }
        else
            return { inDir }
        end
    end

    if tower.category == "splitter" then
        if tower.entranceDir and tower.exitDir1 and tower.exitDir2
        and oppositeDir[inDir] == tower.entranceDir then
            return { tower.exitDir1, tower.exitDir2 }
        else
            return { inDir }
        end
    end


    if tower.category == "multiplier" then
        return { inDir }
    end

    return { inDir }
end



function Beams.compute()
    local beams = {}


    local states  = {}
    local visited = {}
    local queue   = {}

    local function pushState(st)
        local idx = #states + 1
        states[idx] = st
        queue[#queue + 1] = idx
        return idx
    end

    local function popState()
        if #queue == 0 then return nil end
        local idx = table.remove(queue, 1)
        return idx, states[idx]
    end

    local function addEdgeContribution(aId, bId, drops)
        local eKey = edgeKey(aId, bId)
        local edgeBeam = beams[eKey]
        if not edgeBeam then
            edgeBeam = {
                drops         = { r = 0, g = 0, b = 0 },
                infinite      = false,
                infiniteDrops = { r = false, g = false, b = false },
            }
            beams[eKey] = edgeBeam
        end
        addDrops(edgeBeam.drops, drops)
        return eKey, edgeBeam
    end

    local function markEdgeInfinite(edgeBeam, drops)
        edgeBeam.infinite = true
        if (drops.r or 0) > 0 then edgeBeam.infiniteDrops.r = true end
        if (drops.g or 0) > 0 then edgeBeam.infiniteDrops.g = true end
        if (drops.b or 0) > 0 then edgeBeam.infiniteDrops.b = true end
    end

    local function markCycleInfinite(currentIdx, entryIdx)
        local cur = currentIdx
        while cur and cur ~= entryIdx do
            local cs = states[cur]
            if cs.edgeFromPrev then
                local eb = beams[cs.edgeFromPrev]
                if eb then
                    markEdgeInfinite(eb, cs.drops)
                end
            end
            cur = cs.prev
        end
    end

    local sources = Towers.getSources()
    local familyCounter = 0

    for _, src in ipairs(sources) do
        if src.dir and src.color then
            local drops
            if src.color == "red" then
                drops = { r = src.power or 1, g = 0, b = 0 }
            elseif src.color == "green" then
                drops = { r = 0, g = src.power or 1, b = 0 }
            elseif src.color == "blue" then
                drops = { r = 0, g = 0, b = src.power or 1 }
            else
                drops = { r = 0, g = 0, b = 0 }
            end

            if (drops.r or 0) > 0 or (drops.g or 0) > 0 or (drops.b or 0) > 0 then
                familyCounter = familyCounter + 1
                local family = familyCounter
                local key = stateKey(family, src.nodeId, src.dir, drops)
                if not visited[key] then
                    local st = {
                        family       = family,
                        nodeId       = src.nodeId,
                        row          = src.row,
                        slot         = src.slot,
                        dir          = src.dir,
                        drops        = drops,
                        prev         = nil,
                        edgeFromPrev = nil,
                    }
                    local idx = pushState(st)
                    visited[key] = idx
                end
            end
        end
    end

    while true do
        local idx, st = popState()
        if not idx then break end

        local nodeId = st.nodeId
        local node   = Grid.nodes[nodeId]

        local hasDrops = (st.drops.r or 0) > 0
                    or (st.drops.g or 0) > 0
                    or (st.drops.b or 0) > 0

        if node and hasDrops then
            local tower   = Towers.getAtNode(nodeId)
            local outDirs = routeDirs(tower, st.dir)

            for _, outDir in ipairs(outDirs) do
                local d = dirDelta[outDir]
                if d then
                    local nextRow  = node.row  + d.dr
                    local nextSlot = node.slot + d.ds
                    local nextId   = nodeIdAt(nextRow, nextSlot)

                    if nextId then
                        local outgoingDrops = st.drops

                        if tower and tower.category == "multiplier"
                        and oppositeDir[st.dir] == tower.entranceDir then
                            local level  = tower.multiplierLevel or 1
                            local factor = 1 + level
                            outgoingDrops = scaleDrops(st.drops, factor)
                        end
                        local eKey, edgeBeam = addEdgeContribution(nodeId, nextId, outgoingDrops)

                        local fam = st.family
                        local key = stateKey(fam, nextId, outDir, outgoingDrops)
                        local existingIdx = visited[key]

                        if existingIdx then
                            markEdgeInfinite(edgeBeam, outgoingDrops)
                            markCycleInfinite(idx, existingIdx)
                        else
                            local newState = {
                                family       = st.family,
                                nodeId       = nextId,
                                row          = nextRow,
                                slot         = nextSlot,
                                dir          = outDir,
                                drops        = outgoingDrops,
                                prev         = idx,
                                edgeFromPrev = eKey,
                            }
                            local newIdx = pushState(newState)
                            visited[key] = newIdx
                        end
                    end
                end
            end
        end
    end

    return beams
end



return Beams
