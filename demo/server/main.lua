package.path = "lib/?.lua;lib/?/init.lua;assets/?.lua;" .. package.path

-- CONFORT TWEAKS
require("workHelpers")
-- END CONFORT TWEAKS

-- local debug = require("Debug").debug
local EventManager = require("Event").EventManager
local speedFactor = require("Move").speedFactor
local Control = require("Control")

local MESSAGE = require("Const").MESSAGE
local L = require("lib")
local s = require("network.server")
local Server = s.Server
local setKeyMap = require("Serializable").setKeyMap
local AServerListener = s.AServerListener
local SERVER_EVENTS = s.SERVER_EVENTS
local parse = require("network.protocol").parse
local AController = Control.AController

local KEY = require("assets.MAP").KEY

local contexts = {}
local contextIndex
local currentContextIndex

local fullScreen
local currentFullScreen = fullScreen
local gameWidth = 800
local gameHeight = 600
local scale = 1
local offsetX = 0
local offsetY = 0

local pause

local ServerController = AController:extend({
  __constructors = {
    ServerController = function(self)
      if not L.x(self.server) then
        error("Server instance required")
      end
      self._server = self.server
      self.server = nil
    end,
  },

  fetch = function(self)
    local messages = self._server:poll()
    for _, message in ipairs(messages) do
      local id, body = parse(message, MESSAGE.ID_SEPARATOR)
      if body == nil then
        body, id = id, ""
      end
      local ctrlms = parse(body, MESSAGE.SEPARATOR, true)
      local ctrls = {}
      for _, ctrlm in pairs(ctrlms) do
        local ctrl, channel = parse(ctrlm, MESSAGE.VALUE_SEPARATOR)
        ctrl = tonumber(ctrl)
        if ctrl ~= nil and channel ~= nil then
          ctrls[channel .. id] = ctrl
        end
      end
      local next = next
      if next(ctrls) ~= nil then
        table.insert(self._pile, ctrls)
      end
    end
  end,

  poll = function(self)
    return table.remove(self._pile, 1)
  end,
})

local mainServer = Server:new()

setKeyMap({
  _uid_ = true,
  _KEY_ = true,
  _DEL_ = true,
  h = true,
  w = true,
  _c = true,
  _state = true,
})

---@diagnostic disable-next-line: duplicate-set-field
function love.load()
  local demo = require("demo")

  local objects, factories = demo()

  local ServerListener = AServerListener:extend({
    __constructors = {
      ServerListener = function(self)
        if not L.x(self.eventManager) then
          error("EventManager instance required")
        end
        self.__eventManager = self.eventManager
        self.eventManager = nil
        self.__objectsByClientId = {}
      end,
    },
    [SERVER_EVENTS.CLIENT_CREATED] = function(self, server, client)
      local o1, o2 =
          self.__eventManager:spawn(client.id, KEY.BOY),
          self.__eventManager:spawn(client.id, KEY.BOY2)
      self.__objectsByClientId[client.id] = { o1, o2 }
      local stateDiff = self.__eventManager:fullDiff()
      if #stateDiff > 0 then
        server:sendToClient(client, table.concat(stateDiff, MESSAGE.SEPARATOR))
      end
    end,
    [SERVER_EVENTS.CLIENT_REMOVED] = function(self, _, client)
      local objs = self.__objectsByClientId[client.id]
      if L.t(objs) then
        for _, obj in ipairs(objs) do
          self.__eventManager:delete(obj)
        end
        self.__objectsByClientId[client.id] = nil
      end
    end,
  })

  local sc = ServerController:new({ server = mainServer })

  local c = EventManager:new({
    controller = sc,
  })

  c:startDiff()
  c:addObjects(table.unpack(objects))
  c:addFactories(factories)
  mainServer:addListener(ServerListener:new({ eventManager = c }))
  table.insert(contexts, c)

  contextIndex = 1
  pause = false
  fullScreen = false

  love.graphics.setLineWidth(1)
  love.graphics.setLineStyle("rough")
  mainServer:open()
end

---@diagnostic disable-next-line: duplicate-set-field
function love.update(dt)
  currentContextIndex = contextIndex
  if pause then
    return
  end
  contexts[currentContextIndex]:tick(dt)
  local _, gameStateDiff = contexts[currentContextIndex]:flush()
  if #gameStateDiff > 0 then
    local ok, err = mainServer:broadCast(table.concat(gameStateDiff, MESSAGE.SEPARATOR))
    if not ok then
      error(err)
    end
  end
end

---@diagnostic disable-next-line: duplicate-set-field
function love.draw()
  if currentFullScreen ~= fullScreen then
    currentFullScreen = fullScreen
    if currentFullScreen then
      local _, _, flags = love.window.getMode()
      local display = flags.display
      local screenW, screenH = love.window.getDesktopDimensions(display)
      scale = math.floor(math.min(screenW / gameWidth, screenH / gameHeight))
      offsetX = (screenW - gameWidth * scale) / 2
      offsetY = (screenH - gameHeight * scale) / 2
    else
      scale = 1
      offsetX = 0
      offsetY = 0
    end
    love.window.setFullscreen(fullScreen)
  end

  if currentFullScreen then
    love.graphics.push()
    love.graphics.translate(offsetX, offsetY)
    love.graphics.scale(scale, scale)
  end

  contexts[currentContextIndex]:draw()

  if currentFullScreen then
    love.graphics.pop()
  end
end

---@diagnostic disable-next-line: duplicate-set-field
function love.keypressed(key)
  if key == "*" then
    speedFactor(true)
  end
  if key == "f" then
    fullScreen = not fullScreen
  end
  if key == "p" then
    pause = not pause
  end
  if key == "r" then
    love.event.quit("restart")
    mainServer:close()
  end
  if key == "escape" then
    love.event.quit(0)
    mainServer:close()
  end

  if key == "c" then
    contextIndex = contextIndex + 1
  end
  if contextIndex > #contexts then
    contextIndex = 1
  end
end
