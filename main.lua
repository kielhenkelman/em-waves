if not love.filesystem.getInfo then
    local lf = love.filesystem

    function lf.getInfo(path, filtertype)
        local info = {}

        if lf.isFile(path) then
            info.type = "file"
        elseif lf.isDirectory(path) then
            info.type = "directory"
        else
            return nil
        end

        if filtertype and info.type ~= filtertype then
            return nil
        end

        return info
    end
end

local loaders = package.searchers or package.loaders

local function loveFilesystemLoader(modname)
    local path = modname:gsub("%.", "/") .. ".lua"

    local hasFile = false
    if love.filesystem.getInfo then
        hasFile = love.filesystem.getInfo(path) ~= nil
    elseif love.filesystem.exists then
        hasFile = love.filesystem.exists(path)
    end

    if not hasFile then
        return ("\n\tno file '%s' in LOVE paths."):format(path)
    end

    local contents, err = love.filesystem.read(path)
    if not contents then
        return ("\n\tError loading module '%s' from file '%s':\n\t%s")
            :format(modname, path, tostring(err))
    end

    local chunk, loadErr = loadstring(contents, "@" .. path)
    if not chunk then
        return ("\n\tError loading module '%s' from file '%s':\n\t%s")
            :format(modname, path, tostring(loadErr))
    end

    return chunk
end

if loaders then
    table.insert(loaders, 2, loveFilesystemLoader)
end



local Viewport = require("core.viewport")
local Scene    = require("core.scene")
local Assets  = require("core.assets")

local titleScene = require("scenes.title")

function love.load()
    love.graphics.setDefaultFilter("nearest", "nearest")
    Viewport.init()
    Scene.set(titleScene, "title")
    if Assets.musicStratosphere and not Assets.musicStratosphere:isPlaying() then
        Assets.musicStratosphere:play()
    end
end

function love.update(dt)
    Scene.update(dt)
end

function love.draw()
    love.graphics.clear(0, 0, 0, 1)

    Viewport.begin()
    Scene.draw()
    Viewport.finish()
end

function love.keypressed(key)
    if key == "escape" then
        love.event.quit()
        return
    end
    Scene.keypressed(key)
end

function love.mousepressed(x, y, button)
    local vx, vy = Viewport.toVirtual(x, y)
    Scene.mousepressed(vx, vy, button)
end

function love.mousereleased(x, y, button)
    local vx, vy = Viewport.toVirtual(x, y)
    Scene.mousereleased(vx, vy, button)
end