fakeos = {
  windows = {},
  apps = {},
  appdata = {},
  focus = -1,
  appgrabbed = -1,
  mousedown = false
}


border = 20

-- Boot up

function love.load()
  love.keyboard.setKeyRepeat(true)
  love.graphics.setNewFont("fonts/8x16.ttf",18)
  love.graphics.setBackgroundColor(0.8, 0.8, 1, 1)
  love.graphics.setDefaultFilter("nearest")
  background = love.graphics.newImage("backgrounds/background1.png")
  currentBackground = background
  fakeos.canvas = love.graphics.newCanvas(love.graphics.getWidth(), love.graphics.getHeight())

  -- Set up looping sound assets
  fakeos.fx = {}
  fakeos.fx.buzz = love.audio.newSource("sounds/buzz.wav","stream")
  fakeos.fx.err = love.audio.newSource("sounds/err.wav","stream")
  fakeos.fx.buzz:setLooping(true)
  fakeos.fx.err:setLooping(true)
  fakeos.buzzlevel = 0
  fakeos.buzztarget = 1
  fakeos.fx.buzz:setVolume(fakeos.buzzlevel)
  fakeos.fx.err:setVolume(0.1)

  -- Background hum
  love.audio.play(fakeos.fx.buzz)

  -- Set up keys being broken
  fakeos.appdata.keystatus = require("keystatus") -- Loads table in from keystatus.lua
  
  -- Destroy some keys >:3
  -- We need to specify both the key and the string it might type, so that windows with keypress listeners and textinput listeners
  --   both work correctly
  fakeos.appdata.keystatus:destroy("left")
  fakeos.appdata.keystatus:destroy("e","e")
  fakeos.appdata.keystatus:destroy("space"," ")


  addApp("pong",100,100)
  addApp("newnote",100,200)
  addApp("keydiagnostics",100,300)
  addApp("gravity", 216, 100)
  addApp("boss", 216, 200)
  addApp("shootem",216,300)
  addApp("flappy",216,400)

  fakeos.appdata["README.TXT"] = {}
  fakeos.appdata["README.TXT"][1] = "You may not take"
  fakeos.appdata["README.TXT"][2] = "what is not here"

  addApp("power",love.graphics.getWidth()-64, love.graphics.getHeight()-64).ui = true
end

-- Update all the windows

function love.update(dt)
  for index,window in pairs(fakeos.windows) do 
    window:update(dt)
  end 

  -- Buzz like a computer
  if fakeos.buzzlevel < fakeos.buzztarget-0.1 then fakeos.buzzlevel = fakeos.buzzlevel + dt end
  if fakeos.buzzlevel > fakeos.buzztarget then fakeos.buzzlevel = fakeos.buzzlevel - dt end
  fakeos.fx.buzz:setVolume(fakeos.buzzlevel)
end

-- Draw everything

function love.draw()
  love.graphics.setCanvas(fakeos.canvas)
  love.graphics.clear(0.8, 0.8, 1, 1)
  local bgscalex = love.graphics.getWidth() / currentBackground:getWidth()
  local bgscaley = love.graphics.getHeight() / currentBackground:getHeight()
  love.graphics.draw(currentBackground,0,0,0,bgscalex,bgscaley)
  -- Draw app icons
  for index,app in pairs(fakeos.apps) do
    love.graphics.setColor(1,1,1,1)
    love.graphics.draw(app.icon,app.x,app.y)
    love.graphics.setColor(0,0,0,1)
    name = app.name
    if app.args.name then name = app.args.name end
    if not app.ui then love.graphics.printf(name,app.x-32,app.y+app.icon:getHeight(),128,"center") end
  end
  -- Draw windows
  for index,window in pairs(fakeos.windows) do
    love.graphics.setCanvas(window.canvas)
    window:draw()
    love.graphics.setNewFont("fonts/8x16.ttf",18)
    love.graphics.setCanvas(fakeos.canvas)

    if not (fakeos.index == index) then
      love.graphics.setColor(0,0,0,1)
      love.graphics.rectangle("fill",window.x-border,window.y-border,
                                     window.canvas:getWidth()+2*border,
                                     window.canvas:getHeight()+2*border)
      love.graphics.setColor(0.7, 0.7, 0.7, 1)
      love.graphics.draw(window.canvas, window.x, window.y)
      love.graphics.setColor(window.titlecolor.r,window.titlecolor.g,window.titlecolor.b,1)
      love.graphics.printf(window.name,window.x,window.y-border+2,window.canvas:getWidth(),"center")
      love.graphics.setColor(1,0,0,1)
      love.graphics.print("X",window.x+window.canvas:getWidth(),window.y-border,0,1.5,1.5)
    end

  end
  if not (fakeos.focus == -1) then
    window = fakeos.windows[fakeos.focus]
    love.graphics.setColor(0.2, 0.2, 0.2, 1)
    love.graphics.rectangle("fill",window.x-border,window.y-border,
                                   window.canvas:getWidth()+2*border,
                                   window.canvas:getHeight()+2*border)
    love.graphics.setColor(1,1,1,1)
    love.graphics.draw(window.canvas, window.x, window.y)
    love.graphics.setColor(window.titlecolor.r,window.titlecolor.g,window.titlecolor.b,1)
    love.graphics.printf(window.name,window.x,window.y-border+2,window.canvas:getWidth(),"center")

    love.graphics.setColor(1,0,0,1)
    love.graphics.print("X",window.x+window.canvas:getWidth(),window.y-border,0,1.5,1.5)

  end
  love.graphics.setCanvas()
  love.graphics.setColor(1,1,1,1)
  love.graphics.draw(fakeos.canvas)
end

-- How to create new windows

function launchApp(name, args)
  if not args then args = {} end
  chunk, err = love.filesystem.load("apps/"..name..".lua")
  funcs = chunk()
  window = {
    x = 100,
    y = 100,
    id = #(fakeos.windows)+1,
    load = funcs.load,
    unload = funcs.unload,
    update = funcs.update,
    draw = funcs.draw,
    keydown = funcs.keydown,
    keyup = funcs.keyup,
    canvas = funcs.canvas,
    name = funcs.name,
    data = {},
    args = args,
    titlecolor = {r = 1, g = 1, b = 1}
  }
  if funcs.onclick then window.onclick = funcs.onclick end
  if funcs.textinput then window.textinput = funcs.textinput end
  if not (fakeos.focus == -1) then
    window.x = fakeos.windows[fakeos.focus].x + 100
    window.y = fakeos.windows[fakeos.focus].y + 100
  end
  window:load()
  fakeos.windows[window.id] = window
  return window
end

-- How to add apps

function addApp(name, x, y)
  appname = love.filesystem.load("apps/"..name..".lua")().name
  icon = love.graphics.newImage("icons/"..name..".png")

  app = {
    x = x,
    y = y,
    name = appname,
    icon = icon,
    app = name,
    args = {}
  }

  fakeos.apps[#(fakeos.apps)+1] = app
  return app
end

-- Keyboard handling

function love.keypressed(key)
  if not (fakeos.focus == -1) then
    if key == "escape" then
      fakeos.windows[fakeos.focus]:unload()
      fakeos.windows[fakeos.focus] = nil
      fakeos.focus = -1
      return
    end
    if fakeos.appdata.keystatus.repaired[key] or not fakeos.appdata.keystatus.broken[key] then
      fakeos.windows[fakeos.focus]:keydown(key)
    end
  end
end

function love.keyreleased(key)
  if not (fakeos.focus == -1) then
    fakeos.windows[fakeos.focus]:keyup(key)
  end
end

function love.textinput(text)
  if not (fakeos.focus == -1) then
    if fakeos.appdata.keystatus.repairedtext[string.lower(text)] or not fakeos.appdata.keystatus.brokentext[string.lower(text)] then
      if fakeos.windows[fakeos.focus].textinput then fakeos.windows[fakeos.focus]:textinput(text) end
    end
  end
end

-- Mouse handling

function love.mousepressed(x, y, button, istouch, presses)
  fakeos.mousedown = true
  
  -- Focus on a window if we clicked one
  oldfocus = fakeos.focus
  fakeos.focus = -1
  for index,window in pairs(fakeos.windows) do
    -- Check to see if we x'd anything out
    if  x > window.x + window.canvas:getWidth()
    and x < window.x + window.canvas:getWidth() + border
    and y > window.y - border
    and y < window.y then
      fakeos.windows[index]:unload()
      fakeos.windows[index] = nil
      fakeos.focus = -1
      return
    end
    -- Check to see if we clicked a window
    if  x > window.x - border
    and x < window.x + window.canvas:getWidth() + border
    and y > window.y - border
    and y < window.y + window.canvas:getHeight() + border then
      fakeos.focus = index
      if fakeos.focus == oldfocus then 
        if window.onclick then window:onclick(x-window.x, y-window.y, button, pressed) end
        return
      end
    end
  end
  -- Check to see if we clicked an app
  fakeos.appgrabbed = -1
  for index,app in pairs(fakeos.apps) do
    if  x > app.x
    and x < app.x + app.icon:getWidth()
    and y > app.y
    and y < app.y + app.icon:getWidth() then
      if presses == 2 then
        window = launchApp(app.app, app.args)
        window.x = x
        window.y = y
        fakeos.focus = window.id
        return
      else
        if not (fakeos.apps[index].ui) then fakeos.appgrabbed = index end
      end
    end
  end
end

function love.mousereleased(x, y, button, istouch, pressed)
  fakeos.mousedown = false
  fakeos.appgrabbed = -1
end

function love.mousemoved(x, y, dx, dy, istouch)
  if (not (fakeos.focus == -1)) and (fakeos.mousedown) then
    fakeos.windows[fakeos.focus].x = fakeos.windows[fakeos.focus].x + dx
    fakeos.windows[fakeos.focus].y = fakeos.windows[fakeos.focus].y + dy
  end
  if (not (fakeos.appgrabbed == -1)) and (fakeos.mousedown) then
    fakeos.apps[fakeos.appgrabbed].x = fakeos.apps[fakeos.appgrabbed].x + dx
    fakeos.apps[fakeos.appgrabbed].y = fakeos.apps[fakeos.appgrabbed].y + dy
  end
end
