return {
  canvas = love.graphics.newCanvas(400,300),
  name = "",

  load = function(win)
    win.data.time = 0
    win.data.scramble = 1
    if (fakeos.appdata.errors == nil) then fakeos.appdata.errors = 0 end
    fakeos.appdata.errors = fakeos.appdata.errors + 1
    if fakeos.appdata.errors == 1 then
      love.audio.play(fakeos.fx.err)
    end
  end,

  update = function(win, dt)
    win.data.time = win.data.time + (dt * 2)
    win.data.scramble = win.data.scramble + (dt * 16)
    if math.floor(win.data.scramble) > 1 then
      win.data.scramble = 0
      win.name = ""
      hex = "0123456789abcdef"
      for i=1,32,1 do
        index = (math.floor(math.random(1,#hex)) % #hex) + 1
        win.name = win.name..hex:sub(index,index)
      end
    end
  end,

  draw = function(win)
    love.graphics.setColor(1,1,1,1)
    love.graphics.clear(0, 0, 1, 1)
    if fakeos.appdata.pong then
      love.graphics.print("ISN'T PONG A TWO-PLAYER GAME?", 10, 10)
      return
    end
    if math.floor(win.data.time) % 2 == 0 then
      love.graphics.print("FATAL ERROR <3", 10, 10)
    else
      love.graphics.print("FATAL ERROR", 10, 10)
    end
  end,

  keydown = function(win, key)
    newwin = launchApp("bluescreen")
    fakeos.focus = newwin.id
  end,

  keyup = function(win, key) end,

  unload = function(win)
    fakeos.appdata.errors = fakeos.appdata.errors - 1
    if fakeos.appdata.errors == 0 then
      love.audio.stop(fakeos.fx.err)
      fakeos.appdata.errors = nil
    end
  end,
}
