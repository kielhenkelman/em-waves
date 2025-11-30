local Inventory = {}

Inventory.maxSlots          = 35
Inventory.baseUnlockedSlots = 5
Inventory.unlockedSlots     = Inventory.baseUnlockedSlots
Inventory.slots             = {}

function Inventory.reset()
    Inventory.maxSlots = 35
    Inventory.slots    = {}
    Inventory.unlockedSlots = Inventory.baseUnlockedSlots
end

function Inventory.findFirstById(id)
    if not Inventory.slots then return nil, nil end
    for index, slot in ipairs(Inventory.slots) do
        if slot.id == id then
            return index, slot
        end
    end
    return nil, nil
end

function Inventory.hasSpace()
    local slots    = Inventory.slots or {}
    local unlocked = Inventory.unlockedSlots or Inventory.baseUnlockedSlots
    return #slots < unlocked
end


function Inventory.unlockSlot(count)
    count = count or 1
    Inventory.unlockedSlots = math.min(
        Inventory.maxSlots,
        (Inventory.unlockedSlots or Inventory.baseUnlockedSlots) + count
    )
end

function Inventory.getUnlockedSlots()
    return Inventory.unlockedSlots or Inventory.baseUnlockedSlots, Inventory.maxSlots
end


function Inventory.consumeFirst(id)
    local index = Inventory.findFirstById(id)
    if not index then
        return false
    end
    Inventory.removeAt(index)
    return true
end

function Inventory.addInstance(slot)
    if not Inventory.slots then
        Inventory.reset()
    end

    local unlocked = Inventory.unlockedSlots or Inventory.baseUnlockedSlots
    if #Inventory.slots >= unlocked then
        return false
    end

    table.insert(Inventory.slots, slot)
    return true
end


function Inventory.add(id)
    return Inventory.addInstance({ id = id })
end

function Inventory.getSlots()
    return Inventory.slots or {}
end

function Inventory.removeAt(index)
    if not Inventory.slots then return end
    table.remove(Inventory.slots, index)
end

return Inventory
