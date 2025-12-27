return {
  canvas = love.graphics.newCanvas(800, 500),
  name = "SHOOTEM.EXE",

  load = function(win)
    -- Initialize win.data storage
    win.data = {}
    
    -- Store canvas for reference
    win.canvas = win.canvas
    win.data.width = win.canvas:getWidth()
    win.data.height = win.canvas:getHeight()
    
    -- Player class
    win.data.Player = {}
    function win.data.Player:new()
      local obj = {}
      setmetatable(obj, {__index = win.data.Player})

      obj.width = 50
      obj.height = 60
      obj.hp = 5
      obj.speed = 350
      obj.dx = 0
      obj.dy = 0
      obj.x = (win.data.width / 2) - 25
      obj.y = win.data.height - 100
      obj.height_limit = win.data.height - 200
      obj.canShoot = true
      obj.shootCooldown = 0.3
      obj.shootTimer = 0
      obj.invulnerable = false
      obj.invulTimer = 0
      obj.invulDuration = 1.0

      return obj
    end

    function win.data.Player:update(dt, projectileManager)
      if self.invulnerable then
        self.invulTimer = self.invulTimer - dt
        if self.invulTimer <= 0 then
          self.invulnerable = false
          self.invulTimer = 0
        end
      end
      
      if not self.invulnerable and self.hp <= 0 then 
        win.data.gameOver = true
      end

      if self.x + self.width > win.data.width then 
        self.x = win.data.width - self.width 
      end
      if self.x < 0 then 
        self.x = 0 
      end

      if self.y + self.height > win.data.height then 
        self.y = win.data.height - self.height 
      end
      if self.y < self.height_limit then 
        self.y = self.height_limit 
      end

      self.dx = self.speed * dt
      self.dy = self.speed * dt
      
      if win.data.keys.right then 
        self.x = self.x + self.dx 
      end
      if win.data.keys.left then 
        self.x = self.x - self.dx 
      end
      if win.data.keys.up then 
        self.y = self.y - self.dy 
      end
      if win.data.keys.down then 
        self.y = self.y + self.dy 
      end

      if not self.canShoot then
        self.shootTimer = self.shootTimer - dt
        if self.shootTimer <= 0 then
          self.canShoot = true
          self.shootTimer = 0
        end
      end
      
      if win.data.keys.space and self.canShoot then
        self:shoot(projectileManager)
        self.canShoot = false
        self.shootTimer = self.shootCooldown
      end
    end

    function win.data.Player:draw()
      if self.invulnerable then
        if math.floor(love.timer.getTime() * 5) % 2 == 0 then
          love.graphics.setColor(1, 1, 1)
        else
          love.graphics.setColor(1, 0.5, 0.5)
        end
      else
        love.graphics.setColor(1, 1, 1)
      end
      
      love.graphics.rectangle("fill", self.x, self.y, self.width, self.height)
      love.graphics.setColor(1, 1, 1)
    end

    function win.data.Player:shoot(projectileManager)
      if projectileManager then
        projectileManager:addProjectile(
          self.x + self.width / 2 - 2.5,
          self.y,
          20, 10,
          500,
          -1,
          "player"
        )
      end
    end

    function win.data.Player:takeDamage()
      if not self.invulnerable then
        self.hp = self.hp - 1
        self.invulnerable = true
        self.invulTimer = self.invulDuration
        return true
      end
      return false
    end
    
    -- Enemy class
    win.data.Enemy = {}
    function win.data.Enemy:new()
      local obj = {}
      setmetatable(obj, {__index = win.data.Enemy})
      
      obj.width = 25
      obj.height = 25
      obj.dx = 0
      obj.speed = love.math.random(50, 200)
      obj.x = love.math.random(0, win.data.width - 25)
      obj.y = love.math.random(50, 150)
      obj.canShoot = true
      obj.shootCooldown = love.math.random(3, 5)
      obj.shootTimer = 0
      obj.direction = love.math.random(0, 1) * 2 - 1
      obj.active = true

      return obj
    end

    function win.data.Enemy:update(dt, health_box, projectileManager)
      if not self.active then return end
      
      self.dx = self.speed * dt
      self.x = self.x + self.dx * self.direction

      if self.x <= -25 then
        self.direction = 1
        self.y = self.y + 50
      end

      if self.x >= win.data.width then
        self.direction = -1
        self.y = self.y + 50
      end

      if not self.canShoot then
        self.shootTimer = self.shootTimer - dt
        if self.shootTimer <= 0 then
          self.canShoot = true
          self.shootTimer = 0
        end
      end

      if self.canShoot then
        self:shoot(projectileManager)
        self.canShoot = false
        self.shootTimer = self.shootCooldown
      end
    end

    function win.data.Enemy:shoot(projectileManager)
      if projectileManager then
        projectileManager:addProjectile(
          self.x + self.width / 2 - 2.5,
          self.y + self.height,
          5, 5,
          100,
          1,
          "enemy"
        )
      end
    end

    function win.data.Enemy:draw()
      if not self.active then return end
      love.graphics.setColor(1, 0, 0)  -- Red enemies
      love.graphics.rectangle("fill", self.x, self.y, self.width, self.height)
      love.graphics.setColor(1, 1, 1)
    end
    
    -- EnemyManager class
    win.data.EnemyManager = {}
    function win.data.EnemyManager:new()
      local obj = {}
      setmetatable(obj, {__index = win.data.EnemyManager})

      obj.enemies = {}
      obj.spawnTimer = 0
      obj.spawnCooldown = 3.5
      obj.canSpawn = true

      return obj
    end

    function win.data.EnemyManager:update(dt, health_box, projectileManager)
      if not self.canSpawn then
        self.spawnTimer = self.spawnTimer - dt
        if self.spawnTimer <= 0 then
          self.canSpawn = true
          self.spawnTimer = 0
        end
      end

      if self.canSpawn then
        self:spawn()
        self.canSpawn = false
        self.spawnTimer = self.spawnCooldown
      end
      
      for i = #self.enemies, 1, -1 do
        local enemy = self.enemies[i]
        enemy:update(dt, health_box, projectileManager)
        
        if enemy.y + enemy.height >= health_box then 
          table.remove(self.enemies, i) 
          win.data.player:takeDamage()  -- Player takes damage if enemy reaches bottom
        end
      end
    end

    function win.data.EnemyManager:spawn()
      local enemy = win.data.Enemy:new()
      table.insert(self.enemies, enemy)
    end

    function win.data.EnemyManager:draw()
      for _, enemy in ipairs(self.enemies) do
        enemy:draw()
      end
    end
    
    -- Projectile class
    win.data.Projectile = {}
    function win.data.Projectile:new(x, y, width, height, speed, direction, type)
      local obj = {}
      setmetatable(obj, {__index = win.data.Projectile})
      
      obj.x = x
      obj.y = y
      obj.width = width
      obj.height = height
      obj.speed = speed
      obj.direction = direction
      obj.type = type
      obj.active = true
      
      return obj
    end

    function win.data.Projectile:update(dt)
      if not self.active then return end
      
      self.y = self.y + (self.speed * self.direction * dt)
      
      if self.direction == 1 and self.y > win.data.height then
        self.active = false
      elseif self.direction == -1 and self.y < -self.height then
        self.active = false
      end
    end

    function win.data.Projectile:draw()
      if not self.active then return end
      
      if self.type == "player" then
        love.graphics.setColor(0, 1, 0)
      else
        love.graphics.setColor(1, 0, 0)
      end
      
      love.graphics.rectangle("fill", self.x, self.y, self.width, self.height)
      love.graphics.setColor(1, 1, 1)
    end

    function win.data.Projectile:checkCollision(other)
      if not self.active or not other.active then return false end
      
      return self.x < other.x + other.width and
             self.x + self.width > other.x and
             self.y < other.y + other.height and
             self.y + self.height > other.y
    end
    
    -- ProjectilesManager class
    win.data.ProjectilesManager = {}
    function win.data.ProjectilesManager:new()
      local obj = {}
      setmetatable(obj, {__index = win.data.ProjectilesManager})
      
      obj.allProjectiles = {}
      obj.playerProjectiles = {}
      obj.enemyProjectiles = {}
      obj.score = 0
      
      return obj
    end

    function win.data.ProjectilesManager:addProjectile(x, y, width, height, speed, direction, type)
      local projectile = win.data.Projectile:new(x, y, width, height, speed, direction, type)
      table.insert(self.allProjectiles, projectile)
      
      if type == "player" then
        table.insert(self.playerProjectiles, projectile)
      else
        table.insert(self.enemyProjectiles, projectile)
      end
      
      return projectile
    end

    function win.data.ProjectilesManager:update(dt)
      for i = #self.allProjectiles, 1, -1 do
        local projectile = self.allProjectiles[i]
        projectile:update(dt)
        
        if not projectile.active then
          table.remove(self.allProjectiles, i)
          
          if projectile.type == "player" then
            for j = #self.playerProjectiles, 1, -1 do
              if self.playerProjectiles[j] == projectile then
                table.remove(self.playerProjectiles, j)
                break
              end
            end
          else
            for j = #self.enemyProjectiles, 1, -1 do
              if self.enemyProjectiles[j] == projectile then
                table.remove(self.enemyProjectiles, j)
                break
              end
            end
          end
        end
      end
      
      self:checkProjectileCollisions()
    end

    function win.data.ProjectilesManager:checkPlayerProjectilesToEnemies(enemies)
      for i = #self.playerProjectiles, 1, -1 do
        local projectile = self.playerProjectiles[i]
        
        for j = #enemies, 1, -1 do
          local enemy = enemies[j]
          
          if self:checkCollision(projectile, enemy) then
            projectile.active = false
            
            table.remove(enemies, j)
            
            self.score = self.score + 100
            win.name = "SHOOTEM.EXE (" .. self.score .. ")"
            
            break
          end
        end
      end
    end

    function win.data.ProjectilesManager:checkEnemyProjectilesToPlayer(player)
      for i = #self.enemyProjectiles, 1, -1 do
        local projectile = self.enemyProjectiles[i]
        
        if self:checkCollision(projectile, player) then
          projectile.active = false
          
          if player:takeDamage() then
            win.name = "SHOOTEM.EXE (" .. self.score .. ") HP: " .. player.hp
          end
          
          break
        end
      end
    end

    function win.data.ProjectilesManager:checkCollision(projectile, target)
      if not projectile.active then return false end
      
      return projectile.x < target.x + target.width and
             projectile.x + projectile.width > target.x and
             projectile.y < target.y + target.height and
             projectile.y + projectile.height > target.y
    end

    function win.data.ProjectilesManager:checkProjectileCollisions()
      for i = #self.playerProjectiles, 1, -1 do
        local playerProj = self.playerProjectiles[i]
        
        for j = #self.enemyProjectiles, 1, -1 do
          local enemyProj = self.enemyProjectiles[j]
          
          if playerProj:checkCollision(enemyProj) then
            playerProj.active = false
            enemyProj.active = false
            break
          end
        end
      end
    end

    function win.data.ProjectilesManager:draw()
      for _, projectile in ipairs(self.allProjectiles) do
        projectile:draw()
      end
    end

    function win.data.ProjectilesManager:clearAll()
      self.allProjectiles = {}
      self.playerProjectiles = {}
      self.enemyProjectiles = {}
    end
    
    -- Initialize game objects
    win.data.player = win.data.Player:new()
    win.data.enemymanager = win.data.EnemyManager:new()
    win.data.projectilemanager = win.data.ProjectilesManager:new()
    win.data.health_box = win.data.height - 210
    
    -- Game state
    win.data.keys = {
      left = false,
      right = false,
      up = false,
      down = false,
      space = false
    }
    
    win.data.gameStarted = true
    win.data.gameOver = false
  end,

  update = function(win, dt)
    if not win.data.gameStarted or win.data.gameOver then return end
    
    win.data.player:update(dt, win.data.projectilemanager)
    win.data.enemymanager:update(dt, win.data.health_box, win.data.projectilemanager)
    win.data.projectilemanager:update(dt)
    
    win.data.projectilemanager:checkPlayerProjectilesToEnemies(win.data.enemymanager.enemies)
    win.data.projectilemanager:checkEnemyProjectilesToPlayer(win.data.player)
    
    if win.data.player.hp <= 0 then
      win.data.gameOver = true
    end
  end,

  draw = function(win)
    -- Draw background
    love.graphics.setColor(0, 0, 0.1)
    love.graphics.rectangle("fill", 0, 0, win.data.width, win.data.height)
    
    if not win.data.gameOver then
      win.data.player:draw()
      win.data.enemymanager:draw()
      win.data.projectilemanager:draw()
    end
    
    -- Draw health bar area
    love.graphics.setColor(0.5, 0.8, 1, 0.3)
    love.graphics.rectangle("fill", 0, win.data.health_box, win.data.width, 10)
    
    -- Draw player health
    love.graphics.setColor(1, 0, 0)
    love.graphics.rectangle("fill", 10, 10, win.data.player.hp * 20, 20)
    love.graphics.setColor(1, 1, 1)
    love.graphics.setNewFont(16)
    love.graphics.print("Health: " .. win.data.player.hp, 10, 35)
    
    -- Draw score
    love.graphics.print("Score: " .. win.data.projectilemanager.score, win.data.width - 150, 10)
    
    -- Draw game over screen
    if win.data.gameOver then
      love.graphics.setColor(1, 0, 0, 0.7)
      love.graphics.rectangle("fill", 0, 0, win.data.width, win.data.height)
      
      love.graphics.setColor(1, 1, 1)
      love.graphics.setNewFont(48)
      love.graphics.printf("GAME OVER", 0, win.data.height / 3, win.data.width, "center")
      
      love.graphics.setNewFont(24)
      love.graphics.printf("Final Score: " .. win.data.projectilemanager.score, 0, win.data.height / 2, win.data.width, "center")
      love.graphics.printf("Press R to restart", 0, win.data.height / 2 + 40, win.data.width, "center")
    end
    
    love.graphics.setColor(1, 1, 1)
  end,

  keydown = function(win, key)
    if key == "r" and win.data.gameOver then
      -- Restart game
      win.data.player = win.data.Player:new()
      win.data.enemymanager = win.data.EnemyManager:new()
      win.data.projectilemanager = win.data.ProjectilesManager:new()
      win.data.gameOver = false
      win.name = "SHOOTEM.EXE (0)"
    end
    
    if key == "space" then
      win.data.keys.space = true
    elseif key == "left" then
      win.data.keys.left = true
    elseif key == "right" then
      win.data.keys.right = true
    elseif key == "up" then
      win.data.keys.up = true
    elseif key == "down" then
      win.data.keys.down = true
    elseif key == "escape" then
      -- Optional: Close window on escape
      if fakeos and fakeos.windows and win.id then
        fakeos.windows[win.id] = nil
      end
    end
  end,

  keyup = function(win, key)
    if key == "space" then
      win.data.keys.space = false
    elseif key == "left" then
      win.data.keys.left = false
    elseif key == "right" then
      win.data.keys.right = false
    elseif key == "up" then
      win.data.keys.up = false
    elseif key == "down" then
      win.data.keys.down = false
    end
  end,

  unload = function(win)
    -- Cleanup
    win.data = nil
  end
}
