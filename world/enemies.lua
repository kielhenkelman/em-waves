
local Grid      = require("world.grid")
local C         = require("core.constants")
local Text      = require("ui.textrender")
local BeamColor = require("world.beamcolor")
local Assets   = require("core.assets")

local Enemies = {}

Enemies.list = {}
Enemies.leakedDamage = 0

function Enemies.init()
    Enemies.list = {}
    Enemies.leakedDamage = 0
end

local function spawnOne(args)
    local lane   = args.lane   or 4
    local color  = args.color  or "red"
    local hp     = args.hp     or 3
    local speed  = args.speed  or 1.0
    local offset = args.offset or 0.0

    local enemy = {
        lane    = lane,
        color   = color,
        maxHp   = hp,
        hp      = hp,
        speed   = speed,
        pos     = -offset,
        segment = -1,
        dead    = false,
        escaped = false,
    }

    table.insert(Enemies.list, enemy)
end

function Enemies.popLeakedDamage()
    local dmg = Enemies.leakedDamage or 0
    Enemies.leakedDamage = 0
    return dmg
end

function Enemies.isActive()
    for _, e in ipairs(Enemies.list) do
        if not e.dead and not e.escaped then
            return true
        end
    end
    return false
end

function Enemies.spawnTestWave()
    Enemies.list = {}
    Enemies.leakedDamage = 0

    for i = 0, 4 do
        spawnOne({ lane = 4, color = "red", hp = 3, speed = 1.2, offset = i * 1.2 })
    end

    for i = 0, 2 do
        spawnOne({ lane = 2, color = "green", hp = 2, speed = 1.0, offset = i * 1.5 })
    end

    for i = 0, 1 do
        spawnOne({ lane = 6, color = "blue", hp = 4, speed = 0.9, offset = i * 2.0 })
    end
end

local function applyDamageAtSegment(enemy, beams, segRow)
    local laneCells = Grid.damageCells[enemy.lane]
    if not laneCells then return end
    local edgeKeys = laneCells[segRow]
    if not edgeKeys then return end

    local shellOuterHit = false
    local shellInnerHit = false
    local infiniteCoreHit = false
    local coreDamage = 0

    for _, key in ipairs(edgeKeys) do
        local beam = beams[key]
        if beam and beam.drops then
            local color = BeamColor.classifyBeam(beam)
            if color then
                if enemy.shellOuter and color == enemy.shellOuter then
                    shellOuterHit = true

                elseif (not enemy.shellOuter) and enemy.shellInner and color == enemy.shellInner then
                    shellInnerHit = true

                elseif (not enemy.shellOuter) and (not enemy.shellInner) and color == enemy.color then
                    if beam.infinite then
                        infiniteCoreHit = true
                    else
                        local d = beam.drops
                        coreDamage = coreDamage + (d.r or 0) + (d.g or 0) + (d.b or 0)
                    end
                end
            end
        end
    end

    if shellOuterHit and enemy.shellOuter then
        enemy.shellOuter = nil
        return
    end

    if (not enemy.shellOuter) and shellInnerHit and enemy.shellInner then
        enemy.shellInner = nil
        return
    end

    if infiniteCoreHit then
        enemy.hp = 0
    elseif coreDamage > 0 then
        enemy.hp = enemy.hp - coreDamage
    end
end


function Enemies.spawnFromWave(wave)
    Enemies.init()
    if not wave or not wave.groups then return end

    for _, g in ipairs(wave.groups) do
        for i = 0, g.count - 1 do
            local enemy = {
                animTime = 0,
                melting  = false,
                meltTime = 0,
                dead     = false,
                lane    = g.lane or 4,
                color   = g.color or "red",
                maxHp   = g.hp or 1,
                hp      = g.hp or 1,
                speed   = 1.0,
                pos     = -i * 1.2,
                segment = math.floor(-i * 1.2),
                dead    = false,
                escaped = false,
                shellInner   = g.shellInner,
                shellOuter   = g.shellOuter,
                doubleDamage = g.doubleDamage or false,
                isBoss       = wave.isBoss or false,
            }
            table.insert(Enemies.list, enemy)
        end
    end
end


function Enemies.update(dt, beams)
    if not beams then return end

    for _, e in ipairs(Enemies.list) do
        if not e.dead and not e.escaped then

            if not e.melting then
                e.pos = e.pos + e.speed * dt
                e.animTime = (e.animTime or 0) + dt

                local newSeg = math.floor(e.pos - 0.65)
                while e.segment < newSeg and e.segment < 10 do
                    e.segment = e.segment + 1
                    if e.segment >= 0 and e.segment <= 9 then
                        applyDamageAtSegment(e, beams, e.segment)
                    end
                end

                if e.hp <= 0 then
                    e.melting  = true
                    e.meltTime = 0
                elseif e.pos >= 10 then
                    e.escaped = true

                    local baseLeak = math.max(e.hp, 0)
                    if e.doubleDamage or
                    e.color == "mint" or e.color == "azure" or e.color == "purple" or
                    e.color == "fuchsia" or e.color == "amber" or e.color == "chartreuse" or
                    e.color == "white" then
                        baseLeak = baseLeak * 2
                    end

                    Enemies.leakedDamage = Enemies.leakedDamage + baseLeak
                end
            end

            if e.melting then
                e.meltTime = (e.meltTime or 0) + dt

                local sprites = Assets.enemySprites[e.color]
                local frames  = sprites and sprites.melt
                local fps     = 12
                local duration

                if frames and #frames > 0 then
                    duration = #frames / fps
                else
                    duration = 0.3
                end

                if e.meltTime >= duration then
                    e.dead = true
                end
            end
        end
    end

    for i = #Enemies.list, 1, -1 do
        local e = Enemies.list[i]
        if e.dead or e.escaped then
            table.remove(Enemies.list, i)
        end
    end

end

function Enemies.draw()
    local bounds = Grid.bounds
    local baseY  = bounds.minY - Grid.slotDy * 0.5

    for _, e in ipairs(Enemies.list) do
        if not e.dead then
            local laneX = Grid.channels[e.lane]
            local y     = baseY + e.pos * Grid.slotDy

            local sprites = Assets.enemySprites[e.color]
            local drawn   = false

            if sprites then
                local phase, frames

                if e.melting and sprites.melt and #sprites.melt > 0 then
                    phase  = "melt"
                    frames = sprites.melt
                    local frameCount = #frames

                    if frameCount > 0 then
                        local fps = 12
                        local t   = e.meltTime or 0
                        local frameIndex = math.floor(t * fps)
                        if frameIndex < 0 then frameIndex = 0 end
                        if frameIndex >= frameCount then
                            frameIndex = frameCount - 1
                        end
                        local img = frames[frameIndex + 1]
                        if img then
                            local w, h = img:getWidth(), img:getHeight()
                            love.graphics.setColor(1, 1, 1, 1)
                            love.graphics.draw(
                                img,
                                math.floor(laneX - w / 2),
                                math.floor(y     - h / 2)
                            )
                            drawn = true
                        end
                    end
                elseif sprites.walk and #sprites.walk > 0 then
                    phase  = "walk"
                    frames = sprites.walk
                    local frameCount = #frames

                    if frameCount > 0 then
                        local fps = 8
                        local t   = e.animTime or 0
                        local frameIndex = math.floor(t * fps) % frameCount
                        local img = frames[frameIndex + 1]
                        if img then
                            local w, h = img:getWidth(), img:getHeight()
                            love.graphics.setColor(1, 1, 1, 1)
                            love.graphics.draw(
                                img,
                                math.floor(laneX - w / 2),
                                math.floor(y     - h / 2)
                            )
                            drawn = true
                        end
                    end
                end
            end

            if not drawn then
                local col = C.BEAM_COLOR[e.color] or {1,1,1,1}
                love.graphics.setColor(col[1], col[2], col[3], 1)
                love.graphics.rectangle("fill", laneX - 6, y - 6, 12, 12)
            end

            love.graphics.setColor(1, 1, 1, 1)
            local hpText = tostring(math.max(e.hp, 0))
            Text.draw(hpText, laneX - 3, y - 14, 1)

        end
    end
end

return Enemies
