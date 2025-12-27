return {
  canvas = nil,

  name = "SHUTDOWN",

  load = function(win) love.event.quit() end,

  draw = nil,

  update = nil,

  unload = nil,

  keydown = nil,
  keyup = nil
}
