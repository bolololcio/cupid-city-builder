local world = {}

world.grid = 32     -- rozmiar kratki w pikselach
world.width = 50    -- szerokosc mapy w kratkach
world.height = 50   -- wysokosc mapy w kratkach

world.camX = 0      -- lewy gorny rog widoku (we wspolrzednych swiata)
world.camY = 0
world.speed = 400   -- predkosc kamery w pikselach ekranu na sekunde

world.zoom = 1
world.minZoom = 0.5
world.maxZoom = 2

-- pilnuje, zeby kamera nie wyjechala poza mape
local function clampAxis(cam, mapSize, viewSize)
  if mapSize <= viewSize then
    return (mapSize - viewSize) / 2 -- mapa mniejsza niz widok: wycentruj
  end
  return math.max(0, math.min(cam, mapSize - viewSize))
end

function world.clamp()
  local viewW = love.graphics.getWidth() / world.zoom
  local viewH = build.uiY / world.zoom -- dolny pasek UI zaslania reszte

  world.camX = clampAxis(world.camX, world.width * world.grid, viewW)
  world.camY = clampAxis(world.camY, world.height * world.grid, viewH)
end

function world.update(dt)
  local dx, dy = 0, 0

  if love.keyboard.isDown("a") then dx = dx - 1 end
  if love.keyboard.isDown("d") then dx = dx + 1 end
  if love.keyboard.isDown("w") then dy = dy - 1 end
  if love.keyboard.isDown("s") then dy = dy + 1 end

  -- zeby po skosie nie bylo szybciej
  if dx ~= 0 and dy ~= 0 then
    dx, dy = dx * 0.7071, dy * 0.7071
  end

  world.camX = world.camX + dx * world.speed * dt / world.zoom
  world.camY = world.camY + dy * world.speed * dt / world.zoom
  world.clamp()
end

-- wszystko narysowane miedzy attach i detach porusza sie z kamera
function world.attach()
  love.graphics.push()
  love.graphics.scale(world.zoom)
  love.graphics.translate(-world.camX, -world.camY)
end

function world.detach()
  love.graphics.pop()
end

function world.draw()
  local w = world.width * world.grid
  local h = world.height * world.grid

  love.graphics.setColor(0, 0, 0, .2)
  for x = 0, world.width do
    love.graphics.line(x * world.grid, 0, x * world.grid, h)
  end
  for y = 0, world.height do
    love.graphics.line(0, y * world.grid, w, y * world.grid)
  end
  love.graphics.setColor(1, 1, 1)
end

function world.screenToWorld(x, y)
  return x / world.zoom + world.camX, y / world.zoom + world.camY
end

function world.mouseToCell()
  local wx, wy = world.screenToWorld(love.mouse.getPosition())
  return math.floor(wx / world.grid), math.floor(wy / world.grid)
end

function world.isInside(cx, cy)
  return cx >= 0 and cx < world.width and cy >= 0 and cy < world.height
end

-- przesuwanie mapy prawym przyciskiem (lewy stawia budynki)
function world.mousemoved(dx, dy)
  if not love.mouse.isDown(2) then return end

  world.camX = world.camX - dx / world.zoom
  world.camY = world.camY - dy / world.zoom
  world.clamp()
end

-- zoom w strone kursora
function world.wheelmoved(wheelY)
  local mx, my = love.mouse.getPosition()
  local beforeX, beforeY = world.screenToWorld(mx, my)

  world.zoom = world.zoom * (1.1 ^ wheelY)
  world.zoom = math.max(world.minZoom, math.min(world.zoom, world.maxZoom))

  local afterX, afterY = world.screenToWorld(mx, my)
  world.camX = world.camX + beforeX - afterX
  world.camY = world.camY + beforeY - afterY
  world.clamp()
end

return world
