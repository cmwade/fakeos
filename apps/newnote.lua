return {
  name = "NOTES.EXE",

  canvas = love.graphics.newCanvas(250, 60),

  load = function(win)
    win.data.filename = ""
    win.data.cursor = 0
    win.data.maxlength = 24
    win.data.hidecursor = false
    win.data.time = 0
  end,

  update = function(win, dt)
    win.data.time = win.data.time + (dt*3)
    if math.floor(win.data.time)%2 == 0 then win.data.hidecursor = false end
    if math.floor(win.data.time)%2 == 1 then win.data.hidecursor = true end
    if not (fakeos.focus == win.id) then win.data.hidecursor = true end
  end,

  draw = function(win)
    love.graphics.clear(1,1,0.8,1)

    love.graphics.setColor(1,1,1,1)
    love.graphics.rectangle("fill",8,0,win.data.maxlength*8,20)
    
    love.graphics.setColor(0,0,0,1)
    love.graphics.print(win.data.filename, 8, 2)
    love.graphics.print(".txt", win.data.maxlength*8+8, 2)

    if not win.data.hidecursor then love.graphics.rectangle("fill", win.data.cursor*8+8, 0, 2, 20) end

    love.graphics.setColor(1*0.9, 1*0.9, 0.8*0.9, 1)
    love.graphics.rectangle("fill",0,20,250/2,40)
    love.graphics.rectangle("fill",250/2,20,250/2,40)

    love.graphics.setColor(1*0.7, 1*0.7, 0.8*0.7, 1)
    love.graphics.rectangle("fill",5,25,250/2-5,35)
    love.graphics.rectangle("fill",250/2+5,25,250/2-5,35)

    love.graphics.setColor(1*0.8, 1*0.8, 0.8*0.8, 1)
    love.graphics.rectangle("fill",5,25,250/2-10,30)
    love.graphics.rectangle("fill",250/2+5,25,250/2-10,30)

    love.graphics.setColor(0,0,0,1)
    if not fakeos.appdata.readme_present then
      love.graphics.printf("CREATE", 5, 30, 250/2-10, "center")
      love.graphics.printf("DELETE", 250/2+5, 30, 250/2-10, "center")
    else
      love.graphics.printf("Create", 5, 30, 250/2-10, "center")
      love.graphics.printf("Delete", 250/2+5, 30, 250/2-10, "center")
    end
  end,

  keyup = function(win, key) end,

  keydown = function(win, key)
    win.data.time = 0
    if key == "left" then
      win.data.cursor = win.data.cursor - 1
      if win.data.cursor < 0 then win.data.cursor = 0 end
    elseif key == "right" then
      win.data.cursor = win.data.cursor + 1
      if win.data.cursor > #(win.data.filename) then win.data.cursor = #(win.data.filename) end
    elseif key == "backspace" and win.data.cursor > 0 then
      win.data.filename = win.data.filename:sub(1,win.data.cursor-1)..win.data.filename:sub(win.data.cursor+1)
      win.data.cursor = win.data.cursor - 1
    end
  end,

  textinput = function(win, text)
    if (#(win.data.filename) == win.data.maxlength) then return end
    win.data.filename = win.data.filename:sub(1,win.data.cursor)..text..win.data.filename:sub(win.data.cursor+1)
    win.data.cursor = win.data.cursor + 1
  end,

  onclick = function(win, x, y, button, pressed)
    if button == 1 and y > 20 and not (win.data.filename == "") then
      if x < 250/2 then
        for index,app in pairs(fakeos.apps) do
          if app.args.name == win.data.filename..".txt" then
            fakeos.focus = launchApp(app.app, app.args).id
            win:unload()
            fakeos.windows[win.id] = nil
            return
          end
        end

        app = addApp("notes", win.x+(250/2)-(64/2), win.y-100)
        app.args.name = win.data.filename..".txt"
        fakeos.appdata[app.args.name] = {}
        fakeos.appdata[app.args.name][1] = ""
        app.args.lines = fakeos.appdata[app.args.name]
        fakeos.focus = launchApp(app.app, app.args).id
        win:unload()
        fakeos.windows[win.id] = nil
      else
        for index,app in pairs(fakeos.apps) do
          if app.args.name == win.data.filename..".txt" then
            fakeos.apps[index] = nil
            win:unload()
            fakeos.windows[win.id] = nil
            fakeos.focus = -1
            return
          end
        end
        if fakeos.appdata.readme_present then
          fakeos.focus = launchApp("bluescreen").id
        else
          fakeos.focus = -1
        end
        win:unload()
        fakeos.windows[win.id] = nil
      end
    end
  end,

  unload = function(win) end 
}
