return {
  canvas = love.graphics.newCanvas(400,300),
  name = "KEY_DIAGNOSTICS.EXE",

  load = function(win) end,
  update = function(win, dt) end,

  draw = function(win)
    love.graphics.clear(1,1,1,1)
    love.graphics.setColor(0,0,1,1)
    love.graphics.rectangle("fill",0,0,win.canvas:getWidth(),40)
    love.graphics.setColor(1,1,1,1)
    love.graphics.printf("KEYBOARD STATUS",0,5,win.canvas:getWidth()/2,"center",0,2,2)

    local y = 45
    for key,_ in pairs(fakeos.appdata.keystatus.broken) do
      love.graphics.setColor(0,0,0,1)
      love.graphics.print(string.upper(key),5,y)

      love.graphics.print(">",win.canvas:getWidth()/2,y)
      if fakeos.appdata.keystatus.repaired[key] then
        love.graphics.setColor(0,0.5,0,1)
        love.graphics.rectangle("fill",win.canvas:getWidth()/2+10,y,64,20)
        love.graphics.setColor(1,1,1,1)
        love.graphics.print("REPAIRED",win.canvas:getWidth()/2+10,y)
      else
        love.graphics.setColor(1,0,0,1)
        love.graphics.rectangle("fill",win.canvas:getWidth()/2+10,y,48,20)
        love.graphics.setColor(1,1,1,1)
        love.graphics.print("BROKEN",win.canvas:getWidth()/2+10,y)
      end
      y = y+20
    end
  end,

  keydown = function(win, key) end,
  keyup = function(win, key) end,

  unload = function(win) end,
}
