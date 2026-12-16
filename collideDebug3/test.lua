local C = require("Const")
local COLOR, MOVE = C.COLOR, C.MOVE
local AGameUIObject = require("AGameUIObject").AGameUIObject
local Draw = require("Draw")
local IRectFill, IRectLine = Draw.IRectFill, Draw.IRectLine
local Move = require("Move")
local moveVectors, IMove = Move.moveVectors, Move.IMove
local Couple = require("Couple")
local Vector = Couple.Vector
local Collide = require("Collide")
local ICollider, ICollideBlocker, ICollidePushable, ICollidePusher =
  Collide.ICollider, Collide.ICollideBlocker, Collide.ICollidePushable, Collide.ICollidePusher
local Control = require("Control")
local IControlMove = Control.IControlMove
local IStateMove = require("State").IStateMove

local function test()
  love.graphics.setLineWidth(1)
  love.graphics.setLineStyle("rough")

  local Rect2D = AGameUIObject:extend(ICollider, ICollidePushable, ICollidePusher, IRectLine)
  local RectStatic = AGameUIObject:extend(ICollideBlocker, IRectFill)

  local objects = {
    RectStatic:new({
      id = "left",
      x = 0,
      y = 0,
      w = 20,
      h = 600,
      color = COLOR.BLUE,
    }),
    RectStatic:new({
      id = "right",
      x = 780,
      y = 0,
      w = 20,
      h = 600,
      color = COLOR.BLUE,
    }),
    RectStatic:new({
      id = "ceil",
      x = 20,
      y = 0,
      w = 760,
      h = 20,
      color = COLOR.BLUE,
    }),
    RectStatic:new({
      id = "floor",
      x = 20,
      y = 580,
      w = 760,
      h = 20,
      color = COLOR.BLUE,
    }),
  }

  for x = 50, 350, 25 do
    table.insert(
      objects,
      RectStatic:new({
        id = "stop",
        x = x + 200,
        y = x,
        w = 5,
        h = 5,
        color = COLOR.BLUE,
      })
    )
  end

  for x = 50, 350, 25 do
    table.insert(
      objects,
      RectStatic:new({
        id = "stop",
        x = x,
        y = x + 200,
        w = 5,
        h = 5,
        color = COLOR.BLUE,
      })
    )
  end

  local AutoBounce = {
    autoVector = moveVectors[MOVE.RIGHT]:copy() + moveVectors[MOVE.UP]:copy(),
    _hit = function(self, id, _, _, vector)
      if vector then
        local x = self.autoVector.x
        if vector.x ~= 0 then
          x = x * math.sign(x) * math.sign(vector.x)
        end
        local y = self.autoVector.y
        if vector.y ~= 0 then
          y = y * math.sign(y) * math.sign(vector.y)
        end
        self.autoVector = Vector:new({
          x = x,
          y = y,
        })
        return true
      else
        return false
      end
    end,
    _move = function(self, id, _, _)
      return self.autoVector:copy()
    end,
  }

  for x = 275, 350, 25 do
    table.insert(
      objects,
      Rect2D:new({
        id = "bouncer" .. x,
        x = x + 100,
        y = x + 100,
        w = 5,
        h = 5,
        speed = 0 + x / 4,
        vector = moveVectors[MOVE.NONE]:copy(),
        color = COLOR.ORANGE,
        z = 50,
      }, AutoBounce, IStateMove)
    )
  end

  return objects
end

return test
