local C = require("Const")
local L = require("lib")
local D = require("Debug")
local COLOR, CONTROL, MOVE = C.COLOR, C.CONTROL, C.MOVE
local AGameUIObject = require("AGameUIObject").AGameUIObject
local Couple = require("Couple")
local Vector = Couple.Vector
local Draw = require("Draw")
local IRectFill, IRectLine = Draw.IRectFill, Draw.IRectLine
local Move = require("Move")
local moveVectors, IMove, IMoveX, IMoveY = Move.moveVectors, Move.IMove, Move.IMoveX, Move.IMoveY
local Collide = require("Collide")
local ICollideBlocker, ICollidePusher = Collide.ICollideBlocker, Collide.ICollidePusher
local Control = require("Control")
local testControl, IControlMove = Control.testControl, Control.IControlMove
local IStateMove = require("State").IStateMove
local TextBox = require("ui.TextBox").TextBox
local Scroller = require("ui.Scroller").Scroller
local Data = require("Data")
local Scroller = require("ui.Scroller").Scroller
local DataManager, IADataBroadcaster, IADataListener =
  Data.DataManager, Data.IADataBroadcaster, Data.IADataListener

local source = debug.getinfo(1, "S").source
local dir = source:match("^@(.*/)") or ""

local spriteSheet = love.graphics.newImage(dir .. "assets/ships.png")

local KEY = require("game.MAP").KEY

local Ship = AGameUIObject:extend(IControlMove, IMove, {
  __constructors = {
    Ship = function(self)
      self._state = {
        thrust = 1,
        view = 2,
      }
      self.__view = 2
      self.__ttime = 0
      self.__vtime = 0
      self.__shipOffset = 0
      self.__quad = love.graphics.newQuad(
        self._state.thrust * 48,
        self._state.view * 74 + 0,
        48,
        74,
        spriteSheet
      )
    end,
  },

  _update = function(self, ctrl, dt)
    local x = self.v and self:v().x or 0
    if x > 0 or testControl(ctrl, CONTROL.RIGHT) then
      self.__view = 4
    elseif x < 0 or testControl(ctrl, CONTROL.LEFT) then
      self.__view = 0
    else
      self.__view = 2
    end
    self.__ttime = self.__ttime + dt
    if self.__ttime > 0.05 then
      self._state.thrust = (self._state.thrust + 1) % 16
      self.__ttime = self.__ttime - 0.05
    end
    self.__vtime = self.__vtime + dt
    if self.__vtime > 0.08 then
      if self._state.view < self.__view then
        self._state.view = self._state.view + 1
      elseif self._state.view > self.__view then
        self._state.view = self._state.view - 1
      end
      self.__vtime = self.__vtime - 0.08
    end
  end,

  _draw = function(self, _id)
    self.__quad:setViewport(
      self._state.thrust * 48,
      (self._state.view + (self.__shipOffset * 5)) * 74,
      48,
      74
    )
    local c
    if self.c then
      c = self:c()
    else
      c = self
    end
    love.graphics.draw(spriteSheet, self.__quad, c.x, c.y)
    IRectLine._draw(self)
  end,
})

local Missile = AGameUIObject:extend({
  _getDamage = function(_, _)
    return 100
  end,
  _move = function(id, _, _, _)
    return moveVectors[MOVE.UP]
  end,
}, IStateMove, ICollidePusher, IRectFill)

local shipFire = function(self, ctrl, dt)
  if testControl(ctrl, CONTROL.ACT1) then
    if self.__eventManager then
      if self._SHIP_FIRE_DELAY and self._SHIP_FIRE_DELAY >= 0 then
        self._SHIP_FIRE_DELAY = self._SHIP_FIRE_DELAY - dt
      else
        local c = self:c()
        local missile = Missile:new({
          id = "missile",
          x = c.x + (self.w / 2) - 2,
          y = c.y - 6,
          w = 4,
          h = 6,
          speed = 200,
          vector = moveVectors[MOVE.NONE]:copy(),
          health = 100,
          z = 80,
        })
        self.__eventManager:addObjects(missile)
        self._SHIP_FIRE_DELAY = 0.15
      end
    end
  else
    self._SHIP_FIRE_DELAY = 0
  end
end

local Missile_DEST = AGameUIObject:extend(ICollideBlocker, {
  _getDamage = function(_, target)
    if target and target.id == "missile" then
      return 500
    end
  end,
})

local function shoot()
  local objects = {
    Missile_DEST:new({
      id = "DEST",
      x = -3,
      y = 0,
      w = 800,
      h = 3,
    }),
    Scroller:new({
      path = dir .. "assets/2D_starfield_1.png",
      x = 0,
      y = 0,
      w = 800,
      h = 600,
      hSpeed = 0,
      vSpeed = -400,
    }),
  }

  local factories = {
    [KEY.SHIP1] = function(postfix)
      if not L.x(postfix) then
        postfix = ""
      end
      return Ship:new({
        _KEY_ = KEY.SHIP1,
        id = "ship1",
        x = 50,
        y = 50,
        w = 48,
        h = 74,
        speed = 100,
        z = 100,
      }):addPlugin("_control", shipFire)
    end,
  }

  table.insert(objects, factories[KEY.SHIP1]())

  return objects, factories
end

return shoot
