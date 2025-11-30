local Aspects = {}

Aspects.active = {}

Aspects.allIds = {
    "Measure",
    "Proof",
    "Chaos",
    "Bit",
    "Phase",
}

function Aspects.reset()
    Aspects.active = {}
end

function Aspects.add(id)
    Aspects.active[id] = true
end

function Aspects.remove(id)
    Aspects.active[id] = nil
end

function Aspects.has(id)
    return Aspects.active[id] == true
end

function Aspects.addRandom()
    local list = Aspects.allIds
    if not list or #list == 0 then return end
    local idx = love.math.random(1, #list)
    local id  = list[idx]
    Aspects.add(id)
end

return Aspects
