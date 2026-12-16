local GAME = require("bricks.GAME")

local C = require("Const")
local COLOR, MOVE = C.COLOR, C.MOVE
local Collide = require("Collide")
local ICollider, ICollidePushable, ICollidePusher =
  Collide.ICollider, Collide.ICollidePushable, Collide.ICollidePusher
local Draw = require("Draw")
local IRectFill = Draw.IRectFill
local moveVectors = require("Move").moveVectors
local IStateMove = require("State").IStateMove
local AGameUIObject = require("AGameUIObject").AGameUIObject

local BRICKFALL_HEALTH = 100

-- the falling brick move
local BrickFallMove = {
  _time = 0,
  _update = function(self, _, dt)
    self._time = self._time + dt
    if self._time > 0.2 then
      self.speed = self.speed + 9
      self._time = self._time - 0.2
    end
  end,
  _move = function(self, id, _, _)
    return moveVectors[MOVE.DOWN]:copy()
  end,
  _hit = function(self, _id, who, by, _vector)
    if
      who.id == GAME.ID.BAT
      or who.id == GAME.ID.BOUND_CLOSE
      or by.id == GAME.ID.BAT
      or by.id == GAME.ID.BOUND_CLOSE
      or who.id == GAME.ID.BOUND_OUT
      or by.id == GAME.ID.BOUND_OUT
      or who.id == GAME.ID.BRICKFALL
      or by.id == GAME.ID.BRICKFALL
    then
      self.speed = 0
    end
  end,
}

local BrickFall =
  AGameUIObject:extend(BrickFallMove, ICollider, ICollidePushable, ICollidePusher, IRectFill, {
    color = COLOR.BLUE,
  })

local BrickFallGenerator = {
  _destroy = function(self, _id, _who, _by, _vector)
    local c = self:c()
    local brickFall = BrickFall:new({
      id = GAME.ID.BRICKFALL,
      x = c.x,
      y = c.y,
      w = 45,
      h = 35,
      health = BRICKFALL_HEALTH,
      speed = 0,
      vector = moveVectors[MOVE.DOWN]:copy(),
    })
    brickFall:addPostPlugin("_update", IStateMove)
    brickFall:blackList({ GAME.ID.BRICK })
    self.__eventManager:addObjects(brickFall)
  end,
}

return {
  BrickFall = BrickFall,
  BrickFallGenerator = BrickFallGenerator,
}
