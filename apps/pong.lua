return {
  canvas = love.graphics.newCanvas(800,600),
  name = "PONG.EXE",

  load = function(win)
    fakeos.appdata.pong = true
    math.randomseed(os.time())
    win.data.screen = {}
    win.data.screen.width = 800
    win.data.screen.height = 600

    win.data.paddle = {}
    win.data.paddle.y = 550
    win.data.paddle.dx = 0
    win.data.paddle.width = 170
    win.data.paddle.height = 20
    win.data.paddle.speed = 600
    win.data.paddle.x = (win.data.screen.width/2)-(win.data.paddle.width/2)

    win.data.ball = {}
    win.data.ball.width = 30
    win.data.ball.height = 30
    win.data.ball.x = (win.data.screen.width/2)-(win.data.ball.width/2) + 10 -- If it's on-center you can bounce indefinitely
    win.data.ball.y = (win.data.screen.height/2)-(win.data.ball.height/2)
    win.data.ball.speed = 450
    win.data.ball.angle = math.pi/-2 + (math.pi/32 * math.random(-6, 6))
    win.data.ball.dx = win.data.ball.speed * math.cos(win.data.ball.angle)
    win.data.ball.dy = win.data.ball.speed * math.sin(win.data.ball.angle)
    win.data.ball.shouldcollide = true

    win.data.hits = 0
    win.data.flashtimer = 0

    win.data.fx = {}
    win.data.fx.bonk = love.audio.newSource("sounds/bonk.wav", "static")
    win.data.fx.whack = love.audio.newSource("sounds/whack.wav", "static")
  end,

  update = function(win, dt)
    win.name = "PONG.EXE ("..win.data.hits..")"
    if win.data.flashtimer > 0 then
      win.titlecolor = {r = 0, g = 1, b = 0}
      win.data.flashtimer = win.data.flashtimer - dt
    else
      win.titlecolor = {r = 0.8, g = 0.8, b = 0.8}
    end

    fakeos.appdata.pong = true
    win.data.paddle.x = win.data.paddle.x + win.data.paddle.dx * dt

    if win.data.paddle.x + win.data.paddle.width > win.data.screen.width then win.data.paddle.x = win.data.screen.width - win.data.paddle.width end
    if win.data.paddle.x < 0 then win.data.paddle.x = 0 end


    win.data.ball.dx = win.data.ball.speed * math.cos(win.data.ball.angle)
    win.data.ball.dy = win.data.ball.speed * math.sin(win.data.ball.angle)
    win.data.ball.x = win.data.ball.x + win.data.ball.dx * dt
    win.data.ball.y = win.data.ball.y + win.data.ball.dy * dt

    if win.data.ball.x + win.data.ball.width > win.data.screen.width then
      win.data.ball.x = win.data.screen.width - win.data.ball.width
      win.data.ball.dx = -win.data.ball.dx
      win.data.ball.shouldcollide = true
      love.audio.play(win.data.fx.whack:clone())
    elseif win.data.ball.x < 0 then
      win.data.ball.x = 0
      win.data.ball.dx = -win.data.ball.dx
      win.data.ball.shouldcollide = true
      love.audio.play(win.data.fx.whack:clone())
    end

    if win.data.ball.y < 0 then
      win.data.ball.y = 0
      win.data.ball.dy = -win.data.ball.dy
      win.data.ball.shouldcollide = true
      love.audio.play(win.data.fx.whack:clone())
    end

    if  win.data.ball.shouldcollide
    and win.data.ball.x + win.data.ball.width > win.data.paddle.x
    and win.data.ball.x < win.data.paddle.x + win.data.paddle.width
    and win.data.ball.y + win.data.ball.height > win.data.paddle.y then
      win.data.hits = win.data.hits + 1
      fakeos.appdata.keystatus:repair("left") --Hitting the ball repairs the left key (don't need to leave this in, just for testing)
      win.data.flashtimer = 0.5
      if fakeos.appdata.errors == nil then love.audio.play(win.data.fx.bonk) end
      win.data.ball.shouldcollide = false
      win.data.ball.speed = win.data.ball.speed + 100
      if win.data.ball.y > win.data.paddle.y then win.data.ball.y = win.data.paddle.y - win.data.ball.height end -- Don't glitch through the paddle
      win.data.ball.dy = (win.data.ball.y + (win.data.ball.height/2)) - (win.data.paddle.y + (win.data.paddle.height/2))
      win.data.ball.dx = (win.data.ball.x + (win.data.ball.width/2)) - (win.data.paddle.x + (win.data.paddle.width/2))
      if win.data.ball.dy > 0 then win.data.ball.dy = -win.data.ball.dy end -- Don't send the ball down, it doesn't feel right
    end

    if win.data.ball.y + win.data.ball.height > win.data.screen.height then
      if fakeos.focus == win.id then fakeos.focus = -1 end
      win:unload()
      fakeos.windows[win.id] = nil
    end

    win.data.ball.angle = math.atan2(win.data.ball.dy, win.data.ball.dx)
  end,

  draw = function(win)
    love.graphics.clear(0.1,0.1,0,1)
    love.graphics.setColor(0, 0, 255)
    love.graphics.rectangle("fill", win.data.paddle.x, win.data.paddle.y, win.data.paddle.width, win.data.paddle.height)

    love.graphics.setColor(255, 0, 255)
    love.graphics.ellipse("fill", win.data.ball.x+win.data.ball.width/2, win.data.ball.y+win.data.ball.height/2, win.data.ball.width/2, win.data.ball.height/2)
  end,

  keydown = function(win,key)
    if key == "left" then win.data.paddle.dx = -win.data.paddle.speed end
    if key == "right" then win.data.paddle.dx = win.data.paddle.speed end
  end,

  keyup = function(win,key)
    if key == "left" and win.data.paddle.dx == -win.data.paddle.speed then win.data.paddle.dx = 0 end
    if key == "right" and win.data.paddle.dx == win.data.paddle.speed then win.data.paddle.dx = 0 end
  end,

  unload = function(win) 
    fakeos.appdata.pong = nil

    if fakeos.appdata.readme_present == nil and win.data.hits >= 10 then
      fakeos.appdata.readme_present = true
      readme = addApp("notes",win.x+win.canvas:getWidth()/2-32, win.y+win.canvas:getHeight()/2-32)
      readme.args = {name = "README.TXT", lines = fakeos.appdata["README.TXT"]}
      fakeos.buzztarget = 0
    end
  end
}
