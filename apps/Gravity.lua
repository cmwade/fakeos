return {
canvas = love.graphics.newCanvas(800,600),
name = "LEARNING_TO_JUMP.EXE",


load = function(win)
-- learntojump fixes the spacebar
fakeos.appdata.keystatus:repair("space"," ")

win.data.screen = {}
win.data.screen.width = 800
win.data.screen.height = 600
win.data.ball = {}
win.data.ball.radius = 20
win.data.ball.x = win.data.screen.width/2
win.data.ball.y = win.data.screen.height/2
win.data.ball.dy = 0
win.data.ball.dx = 0
win.data.ball.gravity = 5
win.data.ball.jump = 70
-- win.data.imageFile = love.graphics.newImage("icons/Mascots/RubberBandyAlive.PNG")
-- win.data.scaleX = win.data.ball.width / win.data.imageFile:getWidth()
-- win.data.scaleY = win.data.ball.height / win.data.imageFile:getHeight()
-- win.data.ball.width = win.data.imageFile:getWidth() * win.data.scaleX
-- win.data.ball.height = win.data.imageFile:getHeight() * win.data.scaleY
win.data.killbox = {}
win.data.killbox.width = 15
win.data.timer = 0
win.data.direction = {}
win.data.direction.dir = "Down"
win.data.store = 0
win.data.direction.timer = math.random(7)
win.data.invertbar = {}
win.data.invertbar.inverted = false
win.data.invertbar.width = 70
win.data.invertbar.height = 20
win.data.invertbar.x = win.data.screen.width - win.data.invertbar.width - 20
win.data.invertbar.y = win.data.killbox.width + 5 
win.data.invertbar.timer = 0
win.data.invertbar.timermax = 5
end,


update = function(win, dt) 
win.data.direction.timer = win.data.direction.timer - dt
win.data.timer = win.data.timer + dt
win.data.ball.gravity = win.data.ball.gravity + 10   * dt

if (win.data.direction.timer <= 0) then
    local prev = win.data.store
    win.data.store = math.random(0, 4)
    if(win.data.store == prev) then win.data.store = math.random(0, 3) end 
    if (win.data.timer >= 20) then win.data.direction.timer = math.random(5)
    elseif (win.data.timer >= 40) then win.data.direction.timer = math.random(3)
    else win.data.direction.timer = math.random(7)
    end    
end

if (win.data.invertbar.inverted == true) then win.data.invertbar.timer = win.data.invertbar.timer + dt end
if (win.data.invertbar.timer >= win.data.invertbar.timermax) then win.data.invertbar.timer = 0 win.data.invertbar.inverted = false end

if (win.data.store == 0) then win.data.direction.dir = "Down" end
if (win.data.store == 1) then win.data.direction.dir = "Right" end
if (win.data.store == 2) then win.data.direction.dir = "Up" end
if (win.data.store == 3) then win.data.direction.dir = "Left" end




if (win.data.direction.dir == "Down") then 
win.data.ball.dy = win.data.ball.dy + win.data.ball.gravity * dt
win.data.ball.y = win.data.ball.y + win.data.ball.dy * dt
elseif (win.data.direction.dir == "Up") then
win.data.ball.dy = win.data.ball.dy + win.data.ball.gravity * dt
win.data.ball.y = win.data.ball.y - win.data.ball.dy * dt
elseif (win.data.direction.dir == "Left") then
win.data.ball.dy = win.data.ball.dy + win.data.ball.gravity * dt
win.data.ball.x = win.data.ball.x - win.data.ball.dy * dt
elseif (win.data.direction.dir == "Right") then
win.data.ball.dy = win.data.ball.dy + win.data.ball.gravity * dt
win.data.ball.x = win.data.ball.x + win.data.ball.dy * dt 
end 
if (win.data.ball.y + win.data.ball.radius >= win.data.screen.height - win.data.killbox.width) 
or (win.data.ball.y - win.data.ball.radius <= win.data.killbox.width)
or (win.data.ball.x - win.data.ball.radius <= win.data.killbox.width)
or (win.data.ball.x + win.data.ball.radius >= win.data.screen.width - win.data.killbox.width) then 
      if fakeos.focus == win.id then fakeos.focus = -1 end
      win:unload()
      fakeos.windows[win.id] = nil end 
end,

draw = function(win)
-- ball.y + ball.radius * 2 < love.graphics.getWidth()
love.graphics.clear()
love.graphics.setColor(0.35, 0.55, 0.95)
love.graphics.setFont(love.graphics.newFont(25))
love.graphics.print(string.format("%.2f", win.data.timer), 15, 15)  
love.graphics.print(win.data.direction.dir, win.data.screen.width/2 - 30, 15)
--love.graphics.print(win.data.store, win.data.screen.width - 35, win.data.screen.height - 15)
love.graphics.setColor(1, 1, 1) 
love.graphics.circle("fill", win.data.ball.x, win.data.ball.y, win.data.ball.radius)
-- love.graphics.draw(win.data.imageFile, win.data.ball.x, win.data.ball.y, 0, win.data.scaleX, win.data.scaleY)
love.graphics.setColor(1, 0, 0)
love.graphics.rectangle("fill", 0, 0, win.data.screen.width, win.data.killbox.width)
love.graphics.rectangle("fill", 0, win.data.screen.height - win.data.killbox.width, win.data.screen.width, win.data.killbox.width)
love.graphics.rectangle("fill", 0, 0, win.data.killbox.width, win.data.screen.height)
love.graphics.rectangle("fill", win.data.screen.width - win.data.killbox.width, 0, win.data.killbox.width, win.data.screen.height)
love.graphics.setColor(0.35, 0.55, 0.95)
love.graphics.rectangle("fill", win.data.invertbar.x, win.data.invertbar.y, win.data.invertbar.width * (win.data.invertbar.timer/ win.data.invertbar.timermax), win.data.invertbar.height)
love.graphics.rectangle("line", win.data.invertbar.x, win.data.invertbar.y, win.data.invertbar.width, win.data.invertbar.height )
love.graphics.setColor(1, 1, 1) 
end,

keydown = function(win, key)
    if key == "lshift" or key == "rshift" then win.data.ball.jump = 140 end
  end,


keyup = function(win, key)
    if key == "left" and win.data.invertbar.inverted  == false then win.data.invertbar.inverted = true win.data.store = 3 end
    if key == "down" and win.data.invertbar.inverted  == false then win.data.invertbar.inverted = true win.data.store = 0 end
    if key == "right" and win.data.invertbar.inverted == false then win.data.invertbar.inverted = true win.data.store = 1 end
    if key == "up" and win.data.invertbar.inverted  == false then win.data.invertbar.inverted = true win.data.store = 2 end
    if key == "lshift" or key == "rshift" then win.data.ball.jump = 70 end
    if key == "space" 
    then win.data.ball.dy = win.data.ball.dy - win.data.ball.jump end
end,


unload = function(win)
end,

}
