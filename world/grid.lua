

local Grid = {}


Grid.slotDx = 56
Grid.slotDy = 32

Grid.originX = 230
Grid.originY = 40

Grid.nodes = {}
Grid.edges = {}
Grid.adj   = {}

Grid.rows  = {}

Grid.channels = {}
Grid.bounds   = { minX = 0, maxX = 0, minY = 0, maxY = 0 }

Grid.boundary = {
    top    = {},
    bottom = {},
    left   = {},
    right  = {},
}

Grid.edgeLaneRow = {}
Grid.damageCells = {}

local function rowSlotToWorld(row, slot)
    local x = Grid.originX + (slot - 4) * Grid.slotDx
    local y = Grid.originY + (row - 1) * Grid.slotDy
    return x, y
end

function Grid.nodeToWorld(i, j)
    return rowSlotToWorld(j, i)
end

local function clear()
    Grid.nodes = {}
    Grid.edges = {}
    Grid.adj   = {}
    Grid.rows  = {}
    Grid.channels = {}
    Grid.bounds.minX, Grid.bounds.maxX = 0, 0
    Grid.bounds.minY, Grid.bounds.maxY = 0, 0
    Grid.boundary.top    = {}
    Grid.boundary.bottom = {}
    Grid.boundary.left   = {}
    Grid.boundary.right  = {}
    Grid.edgeLaneRow = {}
    Grid.damageCells = {}
end

function Grid.edgeKey(aId, bId)
    if aId < bId then
        return aId .. ":" .. bId
    else
        return bId .. ":" .. aId
    end
end

local function buildNodes()
    clear()

    local nextId = 1

    for row = 0, 10 do
        Grid.rows[row] = {}

        local slots
        if row % 2 == 1 then
            slots = { 0, 2, 4, 6, 8 }
        else
            slots = { 1, 3, 5, 7 }
        end

        for _, slot in ipairs(slots) do
            local x, y = rowSlotToWorld(row, slot)
            local node = {
                id       = nextId,
                row      = row,
                slot     = slot,
                x        = x,
                y        = y,
                canPlace = (row >= 1),
            }
            Grid.nodes[nextId] = node
            Grid.rows[row][slot] = nextId
            nextId = nextId + 1
        end
    end
end

local function addEdge(idA, idB)
    if idA == idB then return end
    table.insert(Grid.edges, { a = idA, b = idB })
    Grid.adj[idA] = Grid.adj[idA] or {}
    Grid.adj[idB] = Grid.adj[idB] or {}
    table.insert(Grid.adj[idA], idB)
    table.insert(Grid.adj[idB], idA)

    local na = Grid.nodes[idA]
    local nb = Grid.nodes[idB]
    if na and nb then
        local minSlot = math.min(na.slot, nb.slot)
        local lane    = minSlot + 1

        local segRow  = math.min(na.row, nb.row)

        local key = Grid.edgeKey(idA, idB)

        Grid.edgeLaneRow[key] = { lane = lane, row = segRow }

        Grid.damageCells[lane] = Grid.damageCells[lane] or {}
        local rowList = Grid.damageCells[lane][segRow]
        if not rowList then
            rowList = {}
            Grid.damageCells[lane][segRow] = rowList
        end
        table.insert(rowList, key)
    end
end


local function buildEdges()
    for row = 0, 9 do
        local rowA = Grid.rows[row]
        local rowB = Grid.rows[row + 1]

        for slot = 0, 7 do
            local id1 = rowA[slot]     or rowB[slot]
            local id2 = rowA[slot + 1] or rowB[slot + 1]
            if id1 and id2 then
                addEdge(id1, id2)
            end
        end
    end
end

local function computeBounds()
    local minX, maxX = math.huge, -math.huge
    local minY, maxY = math.huge, -math.huge

    for _, node in ipairs(Grid.nodes) do
        if node.x < minX then minX = node.x end
        if node.x > maxX then maxX = node.x end
        if node.y < minY then minY = node.y end
        if node.y > maxY then maxY = node.y end
    end

    Grid.bounds.minX, Grid.bounds.maxX = minX, maxX
    Grid.bounds.minY, Grid.bounds.maxY = minY, maxY
end

local function computeChannels()
    Grid.channels = {}
    for k = 1, 8 do
        local midSlot = (k - 0.5)
        local x = Grid.originX + (midSlot - 4) * Grid.slotDx
        Grid.channels[k] = x
    end
end

local function computeBoundaries()
    Grid.boundary.top = {}
    for slot, id in pairs(Grid.rows[1]) do
        table.insert(Grid.boundary.top, Grid.nodes[id])
    end

    Grid.boundary.bottom = {}
    for slot, id in pairs(Grid.rows[10]) do
        table.insert(Grid.boundary.bottom, Grid.nodes[id])
    end

    Grid.boundary.left  = {}
    Grid.boundary.right = {}

    for _, row in ipairs({1, 3, 5, 7, 9}) do
        local rowTable = Grid.rows[row]
        if rowTable then
            local minSlot, maxSlot, minId, maxId = nil, nil, nil, nil
            for slot, id in pairs(rowTable) do
                if not minSlot or slot < minSlot then
                    minSlot, minId = slot, id
                end
                if not maxSlot or slot > maxSlot then
                    maxSlot, maxId = slot, id
                end
            end
            if minId then
                table.insert(Grid.boundary.left, Grid.nodes[minId])
            end
            if maxId then
                table.insert(Grid.boundary.right, Grid.nodes[maxId])
            end
        end
    end
end

function Grid.init()
    buildNodes()
    buildEdges()
    computeBounds()
    computeChannels()
    computeBoundaries()
end

function Grid.eachNode()
    local i = 0
    local n = #Grid.nodes
    return function()
        i = i + 1
        if i <= n then
            return Grid.nodes[i]
        end
    end
end

function Grid.eachEdge()
    local i = 0
    local n = #Grid.edges
    return function()
        i = i + 1
        if i <= n then
            local e = Grid.edges[i]
            return e.a, e.b
        end
    end
end

return Grid
