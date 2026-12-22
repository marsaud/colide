local AGameUIObject = require("AGameUIObject").AGameUIObject
local Collide = require("Collide")
local ICollider, ICollideBlockable = Collide.ICollider, Collide.ICollideBlockable
local C = require("Const")
local CONTROL, MOVE = C.CONTROL, C.MOVE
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
local FKEY, DAMAGE = GAME.FKEY, GAME.DAMAGE

local spriteSheet = love.graphics.newImage(dir .. "assets/ships.png")

local ShipPlayer = AGameUIObject:extend(IControlMove, IMove, ICollider, ICollideBlockable, {
  __constructors = {
    ShipPlayer = function(self)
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
    local v = self.v and self:v()
    local x = v and v.x or 0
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
    return DAMAGE.BASE
  end,
  _move = function(id, _, _, _)
    return moveVectors[MOVE.UP]
  end,
}, IStateMove, IRectFill, ICollider)

local shipFire = function(self, ctrl, dt)
  if testControl(ctrl, CONTROL.ACT1) then
    if self.__eventManager then
      if self._SHIP_FIRE_DELAY and self._SHIP_FIRE_DELAY >= 0 then
        self._SHIP_FIRE_DELAY = self._SHIP_FIRE_DELAY - dt
      else
        local c = self:c()
        self.__eventManager:spawn("", FKEY.PLAYER_MISSILE_1, {
          x = c.x + (self.w / 2) - 2,
          y = c.y - 6,
          __source = self.id,
        })
        self._SHIP_FIRE_DELAY = 0.15
      end
    end
  else
    self._SHIP_FIRE_DELAY = 0
  end
end

return {
  ShipPlayer = ShipPlayer,
  shipFire = shipFire,
  Missile = Missile,
}
