local C = require("Const")
local COLOR, MOVE = C.COLOR, C.MOVE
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
local IControlMove = Control.IControlMove
local IStateMove = require("State").IStateMove
local Boy = require("Boy").Boy
local SmallTextBlock = require("ui.SmallTextBlock").SmallTextBlock
local Data = require("Data")
local DataManager, IADataBroadcaster, IADataListener =
  Data.DataManager, Data.IADataBroadcaster, Data.IADataListener
local KEY = require("assets.MAP").KEY

local function demo()
  local Rect2D = AGameUIObject:extend(ICollidePusher, IRectLine)
  local RectPassive = AGameUIObject:extend(ICollidePusher, IRectLine)
  local Rect1DX = AGameUIObject:extend(IControlMove, IMoveX, ICollidePusher, IRectLine)
  local Rect1DY = AGameUIObject:extend(IControlMove, IMoveY, ICollidePusher, IRectLine)
  local RectStatic = AGameUIObject:extend(ICollideBlocker, IRectFill)
  local PusherBoy = AGameUIObject:extend(IControlMove, IMove, ICollidePusher, Boy)

  local dataManager = DataManager:new({ id = "DM" })

  local AutoMove = {
    stateIndex = 1,
    stateTimer = 0,
    states = {
      moveVectors[MOVE.UP],
      moveVectors[MOVE.RIGHT],
      moveVectors[MOVE.DOWN],
      moveVectors[MOVE.LEFT],
    },
    _move = function(self, id, _, dt)
      self.stateTimer = self.stateTimer + dt
      if self.stateTimer > 2 then
        self.stateTimer = 0
        self.stateIndex = self.stateIndex + 1
        if self.stateIndex > #self.states then
          self.stateIndex = 1
        end
      end
      return self.states[self.stateIndex]:copy()
    end,
  }

  local AutoBounce = {
    autoVector = moveVectors[MOVE.UP]:copy() + moveVectors[MOVE.RIGHT]:copy(),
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

  local factories = {}

  factories[KEY.RECT1] = function(o)
    return Rect2D:new({
      -- id = "red",
      x = o._c.x,
      y = o._c.y,
      w = o.w,
      h = o.h,
      -- speed = 120,
      -- vector = moveVectors[MOVE.NONE]:copy(),
      color = COLOR.RED,
    })
  end

  factories[KEY.RECT2] = function(o)
    return Rect1DX:new({
      -- id = "green",
      x = o._c.x,
      y = o._c.y,
      w = o.w,
      h = o.h,
      -- speed = 50,
      -- vector = moveVectors[MOVE.NONE]:copy(),
      color = COLOR.GREEN,
    })
  end

  factories[KEY.RECT3] = function(o)
    return Rect1DY:new({
      -- id = "blue",
      x = o._c.x,
      y = o._c.y,
      w = o.w,
      h = o.h,
      -- speed = 40,
      -- vector = moveVectors[MOVE.NONE]:copy(),
      color = COLOR.BLUE,
    })
  end
  -- rect3:whiteList({ "boy" })

  factories[KEY.RECT4] = function(o)
    return RectPassive:new({
      -- id = "magenta",
      x = o._c.x,
      y = o._c.y,
      w = o.w,
      h = o.h,
      -- speed = 90,
      -- vector = moveVectors[MOVE.NONE]:copy(),
      color = COLOR.MAGENTA,
    })
  end

  factories[KEY.RECT5] = function(o)
    return Rect2D:new({
      -- id = "yellow",
      x = o._c.x,
      y = o._c.y,
      w = o.w,
      h = o.h,
      -- speed = 110,
      -- vector = moveVectors[MOVE.NONE]:copy(),
      color = COLOR.YELLOW,
    } --[[, AutoMove, IStateMove]])
  end

  factories[KEY.RECT6] = function(o)
    return RectStatic:new({
      -- id = "cyan",
      x = o._c.x,
      y = o._c.y,
      w = o.w,
      h = o.h,
      -- speed = 110,
      -- vector = moveVectors[MOVE.NONE]:copy(),
      color = COLOR.CYAN,
    })
  end

  factories[KEY.RECT7] = function(o)
    return Rect2D:new({
      -- id = "bouncer",
      x = o._c.x,
      y = o._c.y,
      w = o.w,
      h = o.h,
      -- speed = 240,
      -- vector = moveVectors[MOVE.NONE]:copy(),
      color = COLOR.ORANGE,
    } --[[, AutoBounce, IStateMove]])
  end

  local EXAMPLE_KEY = "abcdef"

  factories[KEY.BOY] = function(o)
    return PusherBoy:new({
      -- id = "boy",
      x = o._c.x,
      y = o._c.y,
      w = o.w,
      h = o.h,
      -- speed = 120,
      -- vector = moveVectors[MOVE.NONE]:copy(),
      -- _getData = function(self, key)
      --   if key ~= EXAMPLE_KEY then
      --     error("UNKNOWN DATA KEY")
      --   end
      --   return self:c().x .. "," .. self:c().y
      -- end,
      -- _getKeys = function(self)
      --   return { EXAMPLE_KEY }
      -- end,
    } --[[, IADataBroadcaster]])
  end

  -- boy:whiteList({ "blue" })

  factories[KEY.BOY2] = function(o)
    return PusherBoy:new({
      -- id = "boy2",
      -- channel = "boy2",
      x = o._c.x,
      y = o._c.y,
      w = o.w,
      h = o.h,
      -- speed = 120,
      -- vector = moveVectors[MOVE.NONE]:copy(),
    })
  end

  local textBlock = SmallTextBlock:new({
    _getKeys = function(self)
      return { EXAMPLE_KEY }
    end,
    _pushData = function(self, value, key)
      if key ~= EXAMPLE_KEY then
        error("UNKNOWN DATA KEY")
      end
      self:print(value)
    end,
  }, IADataListener)

  -- dataManager:register(boy)
  -- dataManager:subscribe(textBlock)

  factories[KEY.WALL] = function(o)
    return RectStatic:new({
      -- id = "wall",
      x = o._c.x,
      y = o._c.y,
      w = o.w,
      h = o.h,
    })
  end

  local objects = {}

  -- local objects = {
  --   dataManager,
  --   -- rect1,
  --   rect2,
  --   rect3,
  --   rect4,
  --   rect5,
  --   rect6,
  --   rect7,
  --   boy,
  --   boy2,
  --   textBlock,
  --   RectStatic:new({
  --     id = "wall",
  --     x = 0,
  --     y = 0,
  --     w = 800,
  --     h = 3,
  --   }),
  --   RectStatic:new({
  --     id = "wall",
  --     x = 0,
  --     y = 3,
  --     w = 3,
  --     h = 594,
  --   }),
  --   RectStatic:new({
  --     id = "wall",
  --     x = 797,
  --     y = 3,
  --     w = 3,
  --     h = 594,
  --   }),
  --   RectStatic:new({
  --     id = "wall",
  --     x = 0,
  --     y = 597,
  --     w = 800,
  --     h = 3,
  --   }),
  -- }

  return objects, factories
end

return demo
