local AGameUIObject = require("AGameUIObject").AGameUIObject
local Collide = require("Collide")
local ICollider = Collide.ICollider
local L = require("lib")
local C = require("Const")
local CONTROL, EVENT, MOVE = C.CONTROL, C.EVENT, C.MOVE
local Control = require("Control")
local testControl, IControlMove = Control.testControl, Control.IControlMove
local Draw = require("Draw")
local IRectFill, IRectLine = Draw.IRectFill, Draw.IRectLine
local Move = require("Move")
local moveVectors, IMove = Move.moveVectors, Move.IMove
local IStateMove = require("State").IStateMove

local source = debug.getinfo(1, "S").source
local dir = source:match("^@(.*/)") or ""

local GAME = require("game.GAME")

local spriteSheet = love.graphics.newImage(dir .. "assets/ships.png")

local AShipEnemy = AGameUIObject:extend(ICollider, {
  __constructors = {
    AShipEnemy = function(self)
      if not L.x(self._state) then
        self._state = {}
      end
      self._state.thrust = 1
      self._state.view = 2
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
    local v = self.v and self:v()
    local x = v and v.x or 0
    if x > 0 then
      self.__view = 4
    elseif x < 0 then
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
    love.graphics.draw(spriteSheet, self.__quad, c.x, c.y + 74, 0, 1, -1)
    IRectLine._draw(self)
  end,

  _getDamage = function(_, _)
    return GAME.DAMAGE.BASE
  end,

  _destroy = function(self, _id, _who, by, _vector)
    if by.__source == GAME.ID.PLAYER_1 then
      if self.__eventManager then
        self.__eventManager:fire(EVENT.DATA, _id, self, GAME.DATA.SCORE, 100)
      end
    end
  end,
})

local shipMove = function(self, ctrl, dt)
  if self.__mState == 1 and self._c.x > 700 then
    self.__mState = 2
  elseif self.__mState == 2 and self._c.x < 100 then
    self.__mState = 1
  end
  self.__vector = self.__moves[self.__mState]
end

local ShipEnemy = AShipEnemy:extend(IStateMove, {
  __constructors = {
    ShipEnemy = function(self)
      if not L.x(self._state) then
        self._state = {}
      end
      self.__mState = 1
      self.__moves = {
        moveVectors[MOVE.DOWN] + (2 * moveVectors[MOVE.RIGHT]),
        moveVectors[MOVE.DOWN] + (2 * moveVectors[MOVE.LEFT]),
      }
      self:addPlugin("_update", shipMove)
    end,
  },

  _move = function(self, id, ctrl, dt)
    return self.__vector:copy()
  end,
})

return {
  ShipEnemy = ShipEnemy,
}
