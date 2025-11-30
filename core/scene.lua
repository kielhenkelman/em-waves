local Scene = {}

local current
local currentName = "none"

function Scene.set(nextScene, name)
    if current and current.leave then
        current:leave(nextScene)
    end
    local prev = current
    current = nextScene
    currentName = name or "unknown"
    if current and current.enter then
        current:enter(prev)
    end
end

function Scene.get()
    return current, currentName
end

function Scene.update(dt)
    if current and current.update then
        current:update(dt)
    end
end

function Scene.draw()
    if current and current.draw then
        current:draw()
    end
end

local function forward(name)
    return function(...)
        if current and current[name] then
            current[name](current, ...)
        end
    end
end

Scene.keypressed    = forward("keypressed")
Scene.mousepressed  = forward("mousepressed")
Scene.mousereleased = forward("mousereleased")

return Scene