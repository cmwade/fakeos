return {
  canvas = love.graphics.newCanvas(800, 600),
  name = "FLAPPY.EXE",

  load = function(win)
    -- Game state variables stored in win.data
    win.data = {}
    
    -- Player class
    win.data.Player = {}
    function win.data.Player:new()
      local obj = {}
      setmetatable(obj, {__index = win.data.Player})
    
      obj.radius = 20
      obj.x = 100
      obj.y = win.canvas:getHeight() / 2
      obj.velocity = 0
      obj.gravity = 800
      obj.lift = -300
      obj.alive = true
    
      return obj
    end
    
    function win.data.Player:jump()
      if self.alive then
        self.velocity = self.lift
      end
    end
    
    function win.data.Player:update(dt)
      if not self.alive then return end
      
      -- Apply gravity
      self.velocity = self.velocity + self.gravity * dt
      self.y = self.y + self.velocity * dt
    
      -- Prevent player from going off the bottom of the screen
      if self.y + self.radius > win.canvas:getHeight() then
        self.y = win.canvas:getHeight() - self.radius
        self:die()
      end
    
      -- Prevent player from going off the top of the screen
      if self.y - self.radius < 0 then
        self.y = self.radius
        self.velocity = 0
      end
    end
    
    function win.data.Player:die()
      self.alive = false
      self.velocity = 0
    end
    
    function win.data.Player:reset()
      self.y = win.canvas:getHeight() / 2
      self.velocity = 0
      self.alive = true
    end
    
    function win.data.Player:draw()
      if self.alive then
        love.graphics.setColor(1, 1, 0) -- Yellow color
      else
        love.graphics.setColor(0.5, 0.5, 0) -- Dark yellow when dead
      end
      love.graphics.circle("fill", self.x, self.y, self.radius)
      
      -- Draw eye
      love.graphics.setColor(0, 0, 0)
      love.graphics.circle("fill", self.x + 8, self.y - 5, 4)
    end
    
    -- Obstacle class
    win.data.Obstacle = {}
    function win.data.Obstacle:new(x, gapY, gapSize, speed)
      local obj = {}
      setmetatable(obj, {__index = win.data.Obstacle})
      
      obj.x = x
      obj.gapY = gapY
      obj.gapSize = gapSize or 150
      obj.width = 60
      obj.speed = speed or 200
      obj.passed = false
      
      return obj
    end
    
    function win.data.Obstacle:update(dt)
      self.x = self.x - self.speed * dt
    end
    
    function win.data.Obstacle:draw()
      -- Top pipe
      love.graphics.setColor(0, 0.6, 0) -- Green
      love.graphics.rectangle("fill", 
        self.x, 
        0, 
        self.width, 
        self.gapY - self.gapSize / 2)
      
      -- Bottom pipe
      love.graphics.rectangle("fill", 
        self.x, 
        self.gapY + self.gapSize / 2, 
        self.width, 
        win.canvas:getHeight())
      
      -- Pipe caps (darker green)
      love.graphics.setColor(0, 0.4, 0)
      love.graphics.rectangle("fill", 
        self.x - 5, 
        self.gapY - self.gapSize / 2 - 15, 
        self.width + 10, 
        15)
      
      love.graphics.rectangle("fill", 
        self.x - 5, 
        self.gapY + self.gapSize / 2, 
        self.width + 10, 
        15)
    end
    
    function win.data.Obstacle:isOffScreen()
      return self.x + self.width < 0
    end
    
    function win.data.Obstacle:checkCollision(playerObj)
      if not playerObj.alive then return false end
      
      local playerLeft = playerObj.x - playerObj.radius
      local playerRight = playerObj.x + playerObj.radius
      local playerTop = playerObj.y - playerObj.radius
      local playerBottom = playerObj.y + playerObj.radius
      
      local pipeLeft = self.x
      local pipeRight = self.x + self.width
      local gapTop = self.gapY - self.gapSize / 2
      local gapBottom = self.gapY + self.gapSize / 2
      
      -- Check if player is within pipe horizontally
      if playerRight > pipeLeft and playerLeft < pipeRight then
        -- Check if player is outside the gap vertically
        if playerTop < gapTop or playerBottom > gapBottom then
          return true
        end
      end
      
      return false
    end
    
    -- Obstacle Manager class
    win.data.ObstacleManager = {}
    function win.data.ObstacleManager:new()
      local obj = {}
      setmetatable(obj, {__index = win.data.ObstacleManager})
      
      obj.obstacles = {}
      obj.timer = 0
      obj.spawnInterval = 2  -- seconds
      obj.gapSize = 150
      obj.minGapY = 100
      obj.maxGapY = win.canvas:getHeight() - 100
      obj.speed = 200
      obj.score = 0
      
      return obj
    end
    
    function win.data.ObstacleManager:update(dt, playerObj)
      self.timer = self.timer + dt
      
      -- Spawn new obstacle
      if self.timer > self.spawnInterval then
        self.timer = 0
        
        local gapY = love.math.random(self.minGapY, self.maxGapY)
        table.insert(self.obstacles, win.data.Obstacle:new(
          win.canvas:getWidth(),
          gapY,
          self.gapSize,
          self.speed
        ))
      end
      
      -- Update obstacles
      for i = #self.obstacles, 1, -1 do
        local obstacle = self.obstacles[i]
        obstacle:update(dt)
        
        -- Check collision
        if obstacle:checkCollision(playerObj) then
          playerObj:die()
        end
        
        -- Check if player passed the obstacle
        if not obstacle.passed and obstacle.x + obstacle.width < playerObj.x then
          obstacle.passed = true
          self.score = self.score + 1
        end
        
        -- Remove obstacles that are off screen
        if obstacle:isOffScreen() then
          table.remove(self.obstacles, i)
        end
      end
    end
    
    function win.data.ObstacleManager:draw()
      -- Draw obstacles
      for _, obstacle in ipairs(self.obstacles) do
        obstacle:draw()
      end
      
      -- Draw score
      love.graphics.setColor(1, 1, 1)
      love.graphics.setNewFont(36)
      love.graphics.print("Score: " .. self.score, 10, 10)
    end
    
    function win.data.ObstacleManager:reset()
      self.obstacles = {}
      self.timer = 0
      self.score = 0
    end
    
    -- Initialize game objects
    win.data.player = win.data.Player:new()
    win.data.obstacleManager = win.data.ObstacleManager:new()
    win.data.gameStarted = false
    win.data.gameOver = false
    
    -- Store canvas reference for later use
    win.canvas = win.canvas
  end,

  update = function(win, dt)
    -- Update window title with score
    win.name = "FLAPPY.EXE (" .. win.data.obstacleManager.score .. ")"
    
    if not win.data.gameStarted then
      return
    end
    
    if not win.data.gameOver then
      win.data.player:update(dt)
      win.data.obstacleManager:update(dt, win.data.player)
      
      if not win.data.player.alive then
        win.data.gameOver = true
      end
    end
  end,

  draw = function(win)
    -- Draw background
    love.graphics.setColor(0.1, 0.1, 0.3)
    love.graphics.rectangle("fill", 0, 0, 
      win.canvas:getWidth(), win.canvas:getHeight())
    
    -- Draw ground
    love.graphics.setColor(0.5, 0.3, 0.1)
    love.graphics.rectangle("fill", 0, 
      win.canvas:getHeight() - 50, 
      win.canvas:getWidth(), 50)
    
    -- Draw player and obstacles
    win.data.player:draw()
    win.data.obstacleManager:draw()
    
    -- Draw game messages
    if not win.data.gameStarted then
      love.graphics.setColor(1, 1, 1)
      love.graphics.setNewFont(48)
      love.graphics.printf("FLAPPY", 0, win.canvas:getHeight() / 3, 
        win.canvas:getWidth(), "center")
      love.graphics.setNewFont(24)
      love.graphics.printf("Press SPACE to start and jump", 0, 
        win.canvas:getHeight() / 2, 
        win.canvas:getWidth(), "center")
    elseif win.data.gameOver then
      love.graphics.setColor(1, 0.2, 0.2)
      love.graphics.setNewFont(48)
      love.graphics.printf("GAME OVER", 0, win.canvas:getHeight() / 3, 
        win.canvas:getWidth(), "center")
      love.graphics.setNewFont(24)
      love.graphics.printf("Final Score: " .. win.data.obstacleManager.score, 0, 
        win.canvas:getHeight() / 2, 
        win.canvas:getWidth(), "center")
      love.graphics.printf("Press R to restart", 0, 
        win.canvas:getHeight() / 2 + 40, 
        win.canvas:getWidth(), "center")
    end
  end,

  keydown = function(win, key)
    if key == "space" then
      if not win.data.gameStarted then
        win.data.gameStarted = true
      end
      if not win.data.gameOver then
        win.data.player:jump()
      end
    elseif key == "r" and win.data.gameOver then
      -- Reset game
      win.data.player:reset()
      win.data.obstacleManager:reset()
      win.data.gameStarted = true
      win.data.gameOver = false
    end
  end,

  keyup = function(win, key)
    -- Not used in this game, but required by fakeos
  end,

  unload = function(win)
    win.data = nil
  end
}
