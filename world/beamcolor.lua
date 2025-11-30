
local BeamColor = {}

local function gcd(a, b)
    a = math.abs(a)
    b = math.abs(b)
    if a == 0 then return b end
    if b == 0 then return a end
    while b ~= 0 do
        local t = a % b
        a = b
        b = t
    end
    return a
end

local function gcd3(a, b, c)
    local g = gcd(a, b)
    g = gcd(g, c)
    return g
end

local function norm(r, g, b)
    local R = r or 0
    local G = g or 0
    local B = b or 0
    local g = gcd3(R, G, B)
    if g == 0 then
        return 0, 0, 0
    end
    return R / g, G / g, B / g
end


function BeamColor.classify(drops, infiniteDrops)
    drops = drops or {}
    infiniteDrops = infiniteDrops or {}

    local r = drops.r or 0
    local g = drops.g or 0
    local b = drops.b or 0

    local infR = infiniteDrops.r or false
    local infG = infiniteDrops.g or false
    local infB = infiniteDrops.b or false

    if infR or infG or infB then
        local countInf = (infR and 1 or 0) + (infG and 1 or 0) + (infB and 1 or 0)

        if countInf == 1 then
            if infR then return "red" end
            if infG then return "green" end
            if infB then return "blue" end
        elseif countInf == 2 then
            if infR and infG then return "yellow"  end
            if infR and infB then return "magenta" end
            if infG and infB then return "cyan"    end
        else
            return "white"
        end

    end

    if r <= 0 and g <= 0 and b <= 0 then
        return nil
    end

    local nr, ng, nb = norm(r, g, b)

    if nr == 1 and ng == 0 and nb == 0 then return "red"   end
    if nr == 0 and ng == 1 and nb == 0 then return "green" end
    if nr == 0 and ng == 0 and nb == 1 then return "blue"  end

    if nr == 1 and ng == 1 and nb == 0 then return "yellow"  end
    if nr == 1 and ng == 0 and nb == 1 then return "magenta" end
    if nr == 0 and ng == 1 and nb == 1 then return "cyan"    end

    if nr == 1 and ng == 1 and nb == 1 then return "white" end

    if nr == 2 and ng == 1 and nb == 0 then return "amber"      end
    if nr == 1 and ng == 2 and nb == 0 then return "chartreuse" end
    if nr == 0 and ng == 2 and nb == 1 then return "mint"       end
    if nr == 0 and ng == 1 and nb == 2 then return "azure"      end
    if nr == 1 and ng == 0 and nb == 2 then return "purple"     end
    if nr == 2 and ng == 0 and nb == 1 then return "fuchsia"    end

    return nil
end

function BeamColor.classifyBeam(beam)
    if not beam then return nil end
    return BeamColor.classify(beam.drops, beam.infiniteDrops)
end

return BeamColor
