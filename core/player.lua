local Player = {}

function Player.reset()
    Player.maxHp = 20
    Player.hp    = 20

    Player.buffer = 0
    Player.maxBuffer = 0

    Player.regen  = 0
    Player.baseMoney = 10
    Player.money     = Player.baseMoney

    Player.extraVisibleWaves = 0
    Player.shopUpgrades      = 0
end

function Player.addFutureVisible(count)
    count = math.floor(count or 0)
    if count == 0 then return end
    Player.extraVisibleWaves = (Player.extraVisibleWaves or 0) + count
end

function Player.getFutureVisible()
    local base = 3
    return base + (Player.extraVisibleWaves or 0)
end

function Player.addShopSlots(count)
    count = math.floor(count or 0)
    if count == 0 then return end
    Player.shopUpgrades = (Player.shopUpgrades or 0) + count
end


function Player.heal(amount)
    amount = math.floor(amount or 0)
    if amount <= 0 then return end
    Player.hp = math.min(Player.maxHp or 0, (Player.hp or 0) + amount)
end

function Player.addBaseMoney(delta)
    delta = math.floor(delta or 0)
    if delta == 0 then return end
    Player.baseMoney = math.max(0, (Player.baseMoney or 0) + delta)
end

function Player.increaseMaxHp(amount)
    amount = math.floor(amount or 0)
    if amount <= 0 then return end
    Player.maxHp = (Player.maxHp or 0) + amount
end

function Player.addRegen(amount)
    amount = math.floor(amount or 0)
    if amount == 0 then return end
    Player.regen = (Player.regen or 0) + amount
end

function Player.addBuffer(amount)
    amount = math.floor(amount or 0)
    if amount == 0 then return end
    Player.maxBuffer = (Player.maxBuffer or 0) + amount
    Player.buffer = Player.maxBuffer
end


function Player.resetMoney()
    Player.money = Player.baseMoney or 10
end

function Player.getMoney()
    return Player.money or 0, Player.baseMoney or 10
end

function Player.canAfford(cost)
    cost = math.floor(cost or 0)
    return cost <= (Player.money or 0)
end

function Player.spend(cost)
    cost = math.floor(cost or 0)
    if cost <= 0 then return true end
    if not Player.canAfford(cost) then return false end
    Player.money = (Player.money or 0) - cost
    return true
end


function Player.init()
    if not Player.hp then
        Player.reset()
    end
end

function Player.getHp()
    return Player.hp, Player.maxHp
end

function Player.heal(amount)
    amount = math.floor(amount or 0)
    if amount <= 0 then return end

    Player.hp = (Player.hp or 0) + amount
    if Player.hp > (Player.maxHp or 0) then
        Player.hp = Player.maxHp
    end
end

function Player.addBaseMoney(delta)
    delta = math.floor(delta or 0)
    if delta == 0 then return end

    Player.baseMoney = (Player.baseMoney or 0) + delta
    if Player.baseMoney < 0 then
        Player.baseMoney = 0
    end
end


function Player.getBuffer()
    return Player.buffer
end

function Player.getRegen()
    return Player.regen
end

function Player.takeDamage(amount)
    amount = math.floor(amount or 0)
    if amount <= 0 then return end

    if Player.buffer and Player.buffer > 0 then
        local used = math.min(amount, Player.buffer)
        Player.buffer = Player.buffer - used
        amount = amount - used
        if amount <= 0 then
            return
        end
    end

    Player.hp = (Player.hp or 0) - amount

    if Player.hp <= 0 then
        local ok, Inventory = pcall(require, "core.inventory")
        if ok and Inventory and Inventory.consumeFirst then
            local consumed = Inventory.consumeFirst("qualia_purple")
            if consumed then
                Player.hp = 1
                return
            end
        end

        Player.hp = 0
    end
end


function Player.onRoundStart()
    if Player.regen and Player.regen > 0 and Player.hp < Player.maxHp then
        Player.hp = math.min(Player.maxHp, Player.hp + Player.regen)
    end

    if Player.maxBuffer and Player.maxBuffer > 0 then
        Player.buffer = Player.maxBuffer
    end
end


function Player.onRoundEnd()
end

return Player
