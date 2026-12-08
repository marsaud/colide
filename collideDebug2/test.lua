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
local ICollideBlocker, ICollidePusher = Collide.ICollideBlocker, Collide.ICollidePusher
local Control = require("Control")
local IControlMove = Control.IControlMove
local IStateMove = require("State").IStateMove
local TextBox = require("ui.TextBox").TextBox
local Data = require("Data")
local DataManager, IADataBroadcaster, IADataListener =
  Data.DataManager, Data.IADataBroadcaster, Data.IADataListener

local function test()
  love.graphics.setLineWidth(1)
  love.graphics.setLineStyle("rough")

  local Rect2D = AGameUIObject:extend(IControlMove, IMove, ICollidePusher, IRectLine)
  local RectPassive = AGameUIObject:extend(ICollidePusher, IRectLine)
  local RectStatic = AGameUIObject:extend(ICollideBlocker, IRectFill)

  local objects = {
    -- RectStatic:new({
    --   id = "ceil",
    --   x = 0,
    --   y = 50,
    --   w = 800,
    --   h = 5,
    --   color = COLOR.BLUE,
    -- }),
    RectStatic:new({
      id = "left",
      x = 0,
      y = 0,
      w = 200,
      h = 600,
      color = COLOR.BLUE,
    }),
    RectStatic:new({
      id = "right",
      x = 600,
      y = 0,
      w = 200,
      h = 600,
      color = COLOR.BLUE,
    }),
    -- RectStatic:new({
    --   id = "floor",
    --   x = 0,
    --   y = 595,
    --   w = 800,
    --   h = 5,
    --   color = COLOR.BLUE,
    -- }),
    RectStatic:new({
      id = "wall",
      x = 398,
      y = 0,
      w = 4,
      h = 600,
      color = COLOR.BLUE,
    }),
  }

  local AutoBounce = {
    autoVector = moveVectors[MOVE.RIGHT]:copy(),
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

  for y = 50, 550, 25 do
    table.insert(
      objects,
      Rect2D:new({
        id = "bouncer" .. y,
        x = 250,
        y = y,
        w = 5,
        h = 5,
        speed = 50 + y,
        vector = moveVectors[MOVE.NONE]:copy(),
        color = COLOR.ORANGE,
        z = 50,
      }, AutoBounce, IStateMove)
    )
  end

  return objects
end

return test
