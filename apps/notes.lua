return {
  canvas = love.graphics.newCanvas(400,400),

  name = "NOTES.EXE",

  load = function(win)
    win.data.fontsize = 20
    win.data.wraplength = 48
    win.data.maxlines = 19
    win.data.time = 0
    win.data.hidecursor = false
    win.data.line = #(win.args.lines)
    win.data.cursor = #(win.args.lines[win.data.line])
    win.name = win.args.name
  end,

  update = function(win, dt)
    win.data.time = win.data.time + (dt*3)
    if math.floor(win.data.time)%2 == 0 then win.data.hidecursor = false end
    if math.floor(win.data.time)%2 == 1 then win.data.hidecursor = true end
    if not (fakeos.focus == win.id) then win.data.hidecursor = true end
  end,

  draw = function(win)
    love.graphics.clear(1,1,0.8,1)
    love.graphics.setColor(0,0,0,1)
    for index,line in pairs(win.args.lines) do
      love.graphics.print(line, 10, win.data.fontsize*(index-1) + win.data.fontsize/2)
    end
    if not win.data.hidecursor then
      love.graphics.setColor(0,0,0,1)
      love.graphics.rectangle("fill", win.data.fontsize/2 + (8*win.data.cursor), win.data.fontsize*(win.data.line-1)+win.data.fontsize/2, 2, 16)
    end
  end,

  keydown = function(win, key)
    win.data.time = 0
    if key == "left" then
      win.data.cursor = win.data.cursor - 1
      if win.data.cursor < 0 then win.data.cursor = 0 end
    elseif key == "right" then
      win.data.cursor = win.data.cursor + 1
      if win.data.cursor > #(win.args.lines[win.data.line]) then win.data.cursor = #(win.args.lines[win.data.line]) end
    elseif key == "down" and win.args.lines[win.data.line+1] then
      win.data.line = win.data.line + 1
      if win.data.cursor > #(win.args.lines[win.data.line]) then win.data.cursor = #(win.args.lines[win.data.line]) end
    elseif key == "up" and win.data.line > 1 then
      win.data.line = win.data.line - 1
      if win.data.cursor > #(win.args.lines[win.data.line]) then win.data.cursor = #(win.args.lines[win.data.line]) end
    elseif key == "return" and #(win.args.lines) < win.data.maxlines then
      win.data.line = win.data.line + 1
      table.insert(win.args.lines, win.data.line, win.args.lines[win.data.line-1]:sub(win.data.cursor+1))
      win.args.lines[win.data.line-1] = win.args.lines[win.data.line-1]:sub(1,win.data.cursor)
      win.data.cursor = 0
    elseif key == "backspace" and (win.data.line > 1 or win.data.cursor > 0) then
      if win.data.line > 0 and #(win.args.lines[win.data.line]) == 0 then
        table.remove(win.args.lines, win.data.line)
        win.data.line = win.data.line - 1
        win.data.cursor = #(win.args.lines[win.data.line])
      elseif win.data.cursor > 0 then
        win.args.lines[win.data.line] = win.args.lines[win.data.line]:sub(1,win.data.cursor-1)..win.args.lines[win.data.line]:sub(win.data.cursor+1)
        win.data.cursor = win.data.cursor - 1
      elseif win.data.line > 0 and #(win.args.lines[win.data.line]) + #(win.args.lines[win.data.line-1]) < win.data.wraplength then
        win.data.cursor = #(win.args.lines[win.data.line-1])
        win.args.lines[win.data.line-1] = win.args.lines[win.data.line-1]..win.args.lines[win.data.line]
        table.remove(win.args.lines, win.data.line)
        win.data.line = win.data.line - 1
      end
    end
  end,

  textinput = function(win, text)
    if #(win.args.lines[win.data.line]) >= win.data.wraplength then
      if win.data.cursor == #(win.args.lines[win.data.line]) and #(win.args.lines) < win.data.maxlines then
        table.insert(win.args.lines, win.data.line+1, text)
        win.data.line = win.data.line+1
        win.data.cursor = 1
      end
      return -- Yeah I'm lazy, hit RET and do the line feed yourself if you're typing in the middle
    end
    win.args.lines[win.data.line] = win.args.lines[win.data.line]:sub(1,win.data.cursor)..text..win.args.lines[win.data.line]:sub(win.data.cursor+1)
    win.data.cursor = win.data.cursor + 1
  end,

  keyup = function(win) end,

  onclick = function(win,x,y,button,pressed)
    if button == 1 then
      win.data.line = math.floor((y - win.data.fontsize/2) / win.data.fontsize)+1
      win.data.cursor = math.floor((x - win.data.fontsize/2) / 8)
      if win.data.line < 1 then win.data.line = 1 end
      if win.data.line > #(win.args.lines) then win.data.line = #(win.args.lines) end
      if win.data.cursor > #(win.args.lines[win.data.line]) then win.data.cursor = #(win.args.lines[win.data.line]) end
    end
  end,

  unload = function(win) end
}
