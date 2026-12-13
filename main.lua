world = require("world")
build = require("build")

local secondsPerHour = 1
local timer = 0

function love.load()
  love.graphics.setBackgroundColor(.5, .8, .5)

  resources = build.initResources()

  clock = { day = 1, hour = 0 }
end

function love.update(dt)
  world.update(dt)

  timer = timer + dt

  while timer >= secondsPerHour do
    timer = timer - secondsPerHour

    clock.hour = clock.hour + 1
    if clock.hour >= 24 then
      clock.hour = 0
      clock.day = clock.day + 1
    end

    build.hourPassed()
  end
end

function love.draw()
  world.attach()
  world.draw()
  build.draw()
  world.detach()

  build.ui_draw()
end

function love.keypressed(key)
  if key == "escape" then
    love.event.quit()
  end
end

function love.mousepressed(x, y, button, istouch, presses)
  build.mousepressed(x, y, button)
end

function love.mousemoved(x, y, dx, dy)
  world.mousemoved(dx, dy)
end

function love.wheelmoved(x, y)
  world.wheelmoved(y)
end
