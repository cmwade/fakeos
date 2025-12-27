return {
canvas = love.graphics.newCanvas(800,600),
name = "BOSS_FIGHT.EXE",


load = function(win)
    win.data.screen = {}
    win.data.screen.width = 800
    win.data.screen.height = 600
    win.data.imageFile = love.graphics.newImage("icons/Mascots/Erasey Base.PNG")
    win.data.enemy = {}
    win.data.enemy.invincible = false
    win.data.enemy.iFrames = 1
    win.data.enemy.x = 0
    win.data.enemy.y = 0
    win.data.enemy.speed = 100
    win.data.enemy.angle = math.pi/-2 + (math.pi/32 * math.random(-6, 6))
    win.data.enemy.dx = win.data.enemy.speed * math.cos(win.data.enemy.angle)
    win.data.enemy.dy = win.data.enemy.speed * math.sin(win.data.enemy.angle)
    win.data.hitSpeedAdder = 1.5
    win.data.enemy.width = 125
    win.data.enemy.height = 150
    win.data.scaleX = win.data.enemy.width / win.data.imageFile:getWidth()
    win.data.scaleY = win.data.enemy.height / win.data.imageFile:getHeight()
    win.data.enemy.width = win.data.imageFile:getWidth() * win.data.scaleX
    win.data.enemy.height = win.data.imageFile:getHeight() * win.data.scaleY
    win.data.score = 0
    win.data.timer = 60
    win.data.endtimer = 5
    win.data.winScore = 15

    win.data.marker = {}
    win.data.marker.y = win.data.screen.height / 2
    win.data.marker.x = win.data.screen.width / 2
    win.data.marker.dx = 0
    win.data.marker.dy = 0
    win.data.marker.speed = 300
    win.data.marker.radius = 10
    win.data.marker.timer = 0
    win.data.marker.shot = false

    win.data.hitcheck = function()
        if (win.data.enemy.x + win.data.enemy.width > win.data.marker.x + win.data.marker.radius) and (win.data.marker.x - win.data.marker.radius > win.data.enemy.x) 
        and (win.data.enemy.y + win.data.enemy.height > win.data.marker.y + win.data.marker.radius) and (win.data.marker.y - win.data.marker.radius > win.data.enemy.y)
        and win.data.enemy.invincible == false 
        then 
            win.data.score = win.data.score + 1
            win.data.enemy.speed = win.data.enemy.speed + 100
            win.data.enemy.dy = -win.data.enemy.dy
            win.data.enemy.dx = -win.data.enemy.dx
            win.data.enemy.angle = math.atan2(win.data.enemy.dy, win.data.enemy.dx) + (math.pi/32 * math.random(-6, 6))
            win.data.enemy.invincible = true
        end
    end
end,



update = function(win, dt)  
    win.data.timer = win.data.timer - dt

    if (win.data.marker.shot) then win.data.marker.timer = win.data.marker.timer + dt * 6 end
    if (win.data.marker.timer >= 1) then win.data.marker.shot = false win.data.marker.timer = 0 win.data.hitcheck() end
    

    win.data.enemy.dx = win.data.enemy.speed * math.cos(win.data.enemy.angle)
    win.data.enemy.dy = win.data.enemy.speed * math.sin(win.data.enemy.angle)
    win.data.enemy.x = win.data.enemy.x + win.data.enemy.dx * dt
    win.data.enemy.y = win.data.enemy.y + win.data.enemy.dy  * dt

    win.data.marker.x = win.data.marker.x + win.data.marker.dx * dt
    win.data.marker.y = win.data.marker.y + win.data.marker.dy * dt

    if (win.data.marker.x < 0) then win.data.marker.x = 0 
    elseif (win.data.marker.x + win.data.marker.radius> win.data.screen.width) 
    then win.data.marker.x = win.data.screen.width - win.data.marker.radius
    end

    if (win.data.marker.y < 0) then win.data.marker.y = 0
    elseif (win.data.marker.y + win.data.marker.radius > win.data.screen.height)
    then win.data.marker.y = win.data.screen.height - win.data.marker.radius
    end


    if (win.data.enemy.x < 0) then
            win.data.enemy.dx = -win.data.enemy.dx

            win.data.enemy.x = 0

    elseif (win.data.enemy.x + win.data.enemy.width > win.data.screen.width) then
            win.data.enemy.dx = -win.data.enemy.dx
    
            win.data.enemy.x = win.data.screen.width - win.data.enemy.width
        end 

        if (win.data.enemy.y < 0) then
            win.data.enemy.dy = -win.data.enemy.dy

            win.data.enemy.y = 0

    elseif (win.data.enemy.y + win.data.enemy.height  > win.data.screen.height) then
        win.data.enemy.dy = -win.data.enemy.dy

        win.data.enemy.y = win.data.screen.height - win.data.enemy.height

    end
    win.data.enemy.angle = math.atan2(win.data.enemy.dy, win.data.enemy.dx)

    if win.data.enemy.iFrames <= 0 then win.data.enemy.iFrames = 1 win.data.enemy.invincible = false end

    if win.data.enemy.invincible then win.data.enemy.iFrames = win.data.enemy.iFrames - dt end

    if (win.data.timer <= 0) or (win.data.score >= win.data.winScore) then 
        win.data.endtimer = win.data.endtimer - dt
        win.data.enemy.speed = 100
        if (win.data.endtimer <= 0) then      
            if fakeos.focus == win.id then fakeos.focus = -1 end
        win:unload()
        fakeos.windows[win.id] = nil end 
    end
end,





keydown = function(win, key)
    if (win.data.timer > 0) then
    if key == "left" then win.data.marker.dx = -win.data.marker.speed end
    if key == "right" then win.data.marker.dx = win.data.marker.speed end
    if key == "up" then win.data.marker.dy = -win.data.marker.speed end
    if key == "down" then win.data.marker.dy = win.data.marker.speed end
    if key == "space" and win.data.marker.shot == false then win.data.marker.shot = true end
    end 
end,

keyup = function(win, key)
    if (win.data.timer > 0) then
    if key == "left" and win.data.marker.dx == -win.data.marker.speed then win.data.marker.dx = 0 end
    if key == "right" and win.data.marker.dx == win.data.marker.speed then win.data.marker.dx = 0 end
    if key == "up" and win.data.marker.dy == -win.data.marker.speed then win.data.marker.dy = 0 end
    if key == "down" and win.data.marker.dy == win.data.marker.speed then win.data.marker.dy = 0 end
    end
end,


draw = function(win)
    love.graphics.clear()
    love.graphics.setFont(love.graphics.newFont(30))
    if (win.data.timer > 0) and (win.data.score < win.data.winScore) then
    love.graphics.setColor(1, 1, 1) 
    love.graphics.draw(win.data.imageFile, win.data.enemy.x, win.data.enemy.y, 0, win.data.scaleX, win.data.scaleY)
    love.graphics.print(string.format("%.2f", win.data.timer), win.data.screen.width/2 - 40, 0)
    love.graphics.print(win.data.score, 0, 0)
    love.graphics.setColor(0, 1, 0)
    love.graphics.circle("line", win.data.marker.x, win.data.marker.y, win.data.marker.radius)
    love.graphics.setColor(1, 1, 1)
    love.graphics.circle("fill", win.data.marker.x, win.data.marker.y, win.data.marker.radius * win.data.marker.timer)
    elseif (win.data.timer <= 0) and (win.data.score < win.data.winScore) then
    love.graphics.setColor(1, 1, 1)
    love.graphics.draw(win.data.imageFile, win.data.enemy.x, win.data.enemy.y, 0, win.data.scaleX, win.data.scaleY)
    love.graphics.print("Game Over", win.data.screen.width/2 - 80, win.data.screen.height/2 - 10)
    elseif (win.data.score >= win.data.winScore) then
    love.graphics.print("You Won", win.data.screen.width/2 - 80, win.data.screen.height/2 - 10) end
    love.graphics.setColor(1, 1, 1)
end,


unload = function(win)

end,
}
