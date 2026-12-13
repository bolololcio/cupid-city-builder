local build = {}
build.buildings = {}
build.uiY = 384
build.selected = "factory"
build.selectedCategory = "industry"


build.resource_list = {
  { id = "money", start = 0 },
  { id = "metal", start = 20 },
  { id = "population", start = 5 },
}

build.categories = {
  { id = "industry", name = "Industry" },
  { id = "mining", name = "Resources" },
  { id = "homes", name = "Homes" },
}


build.building_list = {
  factory = {
    name = "Factory",
    category = "industry",
    cost = { metal = 10 },
    workers = 2,
    income = { money = 1 },
    color = { .6, .3, .2 },
  },
  mine = {
    name = "Mine",
    category = "mining",
    cost = { money = 25 },
    workers = 3,
    income = { metal = 1 },
    color = { .8, .8, .8 },
  },
  home = {
    name = "Home",
    category = "homes",
    cost = { money = 20 },
    once = { population = 3 },
    color = { .4, .7, .9 },
  },
}

local INFO_W = 160
local TAB_W, TAB_H = 110, 28
local BTN_W, BTN_H = 150, 80
local GAP = 8

local function getTabs()
  local tabs = {}
  for i, cat in ipairs(build.categories) do
    table.insert(tabs, {
      id = cat.id,
      name = cat.name,
      x = INFO_W + (i - 1) * (TAB_W + GAP),
      y = build.uiY + 10,
      w = TAB_W,
      h = TAB_H,
    })
  end
  return tabs
end

local function getButtons()
  local ids = {}
  for id, data in pairs(build.building_list) do
    if data.category == build.selectedCategory then
      table.insert(ids, id)
    end
  end
  table.sort(ids)

  local perRow = math.max(1, math.floor((love.graphics.getWidth() - INFO_W) / (BTN_W + GAP)))
  local buttons = {}

  for i, id in ipairs(ids) do
    local col = (i - 1) % perRow
    local row = math.floor((i - 1) / perRow)

    table.insert(buttons, {
      id = id,
      x = INFO_W + col * (BTN_W + GAP),
      y = build.uiY + 10 + TAB_H + GAP + row * (BTN_H + GAP),
      w = BTN_W,
      h = BTN_H,
    })
  end
  return buttons
end

local function isHit(r, x, y)
  return x >= r.x and x < r.x + r.w and y >= r.y and y < r.y + r.h
end

local function resourcesText(list)
  local parts = {}
  for res, amount in pairs(list) do
    table.insert(parts, amount .. " " .. res)
  end
  table.sort(parts)
  return table.concat(parts, ", ")
end


local function addResources(list)
  for res, amount in pairs(list or {}) do
    resources[res] = (resources[res] or 0) + amount
  end
end

function build.initResources()
  local result = {}
  for _, res in ipairs(build.resource_list) do
    result[res.id] = res.start
  end
  return result
end


function build.employed()
  local total = 0
  for _, b in ipairs(build.buildings) do
    total = total + b.workers
  end
  return total
end

function build.unemployed()
  return resources.population - build.employed()
end

function build.draw()
  for _, b in ipairs(build.buildings) do
    love.graphics.setColor(build.building_list[b.type].color)
    love.graphics.rectangle("fill", b.x * world.grid, b.y * world.grid, world.grid, world.grid)
  end
  love.graphics.setColor(1, 1, 1)
end

function build.ui_draw()
  love.graphics.setColor(.4, .4, .8)
  love.graphics.rectangle("fill", 0, build.uiY, love.graphics.getWidth(), love.graphics.getHeight() - build.uiY)


  love.graphics.setColor(1, 1, 1)
  local y = build.uiY + 10
  for _, res in ipairs(build.resource_list) do
    love.graphics.print(res.id .. ": " .. resources[res.id], 10, y)
    y = y + 20
  end
  love.graphics.print("free: " .. build.unemployed(), 10, y)
  love.graphics.print("day " .. clock.day .. ", hour " .. clock.hour, 10, y + 20)


  for _, tab in ipairs(getTabs()) do
    if tab.id == build.selectedCategory then
      love.graphics.setColor(.2, .2, .5)
    else
      love.graphics.setColor(.3, .3, .65)
    end
    love.graphics.rectangle("fill", tab.x, tab.y, tab.w, tab.h)

    love.graphics.setColor(1, 1, 1)
    love.graphics.printf(tab.name, tab.x, tab.y + 7, tab.w, "center")
  end


  for _, btn in ipairs(getButtons()) do
    local data = build.building_list[btn.id]

    love.graphics.setColor(.25, .25, .55)
    love.graphics.rectangle("fill", btn.x, btn.y, btn.w, btn.h)

    love.graphics.setColor(data.color)
    love.graphics.rectangle("fill", btn.x + 6, btn.y + 6, 14, 14)


    if build.canAfford(btn.id) and build.hasWorkers(btn.id) then
      love.graphics.setColor(1, 1, 1)
    else
      love.graphics.setColor(1, .5, .5)
    end
    love.graphics.print(data.name or btn.id, btn.x + 26, btn.y + 6)
    if data.workers then
      love.graphics.printf("jobs: " .. data.workers, btn.x, btn.y + 6, btn.w - 6, "right")
    end
    love.graphics.print("cost: " .. resourcesText(data.cost), btn.x + 6, btn.y + 26)

    local lineY = btn.y + 43
    if data.income then
      love.graphics.print(resourcesText(data.income) .. " /h", btn.x + 6, lineY)
      lineY = lineY + 17
    end
    if data.once then
      love.graphics.print("+ " .. resourcesText(data.once), btn.x + 6, lineY)
    end

    if btn.id == build.selected then
      love.graphics.setColor(1, .9, .2)
      love.graphics.rectangle("line", btn.x, btn.y, btn.w, btn.h)
    end
  end

  love.graphics.setColor(1, 1, 1)
end

function build.canAfford(name)
  for res, amount in pairs(build.building_list[name].cost) do
    if (resources[res] or 0) < amount then return false end
  end
  return true
end

function build.hasWorkers(name)
  return build.unemployed() >= (build.building_list[name].workers or 0)
end

function build.isOccupied(x, y)
  for _, b in ipairs(build.buildings) do
    if b.x == x and b.y == y then return true end
  end
  return false
end

function build.build(name, x, y)
  if build.isOccupied(x, y) then return end
  if not build.canAfford(name) or not build.hasWorkers(name) then return end

  local data = build.building_list[name]
  for res, amount in pairs(data.cost) do
    resources[res] = resources[res] - amount
  end

  addResources(data.once)


  table.insert(build.buildings, { type = name, x = x, y = y, workers = data.workers or 0 })
end

function build.hourPassed()
  for _, b in ipairs(build.buildings) do
    addResources(build.building_list[b.type].income)
  end
end

function build.mousepressed(x, y, button)
  if button ~= 1 then return end


  if y >= build.uiY then
    for _, tab in ipairs(getTabs()) do
      if isHit(tab, x, y) then
        build.selectedCategory = tab.id
        return
      end
    end

    for _, btn in ipairs(getButtons()) do
      if isHit(btn, x, y) then
        build.selected = btn.id
        return
      end
    end
    return
  end

  local cx, cy = world.mouseToCell()
  if world.isInside(cx, cy) then
    build.build(build.selected, cx, cy)
  end
end

return build
