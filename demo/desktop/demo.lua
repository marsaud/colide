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
local ICollider, ICollideBlockable, ICollideBlocker, ICollidePusher, ICollidePushable =
  Collide.ICollider,
  Collide.ICollideBlockable,
  Collide.ICollideBlocker,
  Collide.ICollidePusher,
  Collide.ICollidePushable
local Control = require("Control")
local IControlMove = Control.IControlMove
local IStateMove = require("State").IStateMove
local Boy = require("Boy").Boy
local TextBox = require("ui.TextBox").TextBox
local Scroller = require("ui.Scroller").Scroller
local Data = require("Data")
local DataStore, IADataBroadcaster, IADataListener, IAData =
  Data.DataStore, Data.IADataBroadcaster, Data.IADataListener, Data.IAData
local IEventCatcher = require("Event").IEventCatcher

local source = debug.getinfo(1, "S").source
local dir = source:match("^@(.*/)") or ""

local function demo()
  local RectSoft = AGameUIObject:extend(ICollider, ICollideBlockable, IRectLine)
  local Rect2D = AGameUIObject:extend(ICollider, ICollidePushable, ICollidePusher, IRectLine)
  local RectPassive = AGameUIObject:extend(ICollider, ICollidePushable, ICollidePusher, IRectLine)
  local Rect1DX = AGameUIObject:extend(
    IControlMove,
    IMoveX,
    ICollider,
    ICollidePushable,
    ICollidePusher,
    IRectLine
  )
  local Rect1DY = AGameUIObject:extend(
    IControlMove,
    IMoveY,
    ICollider,
    ICollidePushable,
    ICollidePusher,
    IRectLine
  )
  local RectStatic = AGameUIObject:extend(ICollideBlocker, IRectFill)
  local PusherBoy = AGameUIObject:extend(IControlMove, IMove, ICollider, ICollidePusher, Boy)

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

  local rect2 = Rect1DX:new({
    id = "green",
    x = 125,
    y = 300,
    w = 140,
    h = 100,
    speed = 50,
    vector = moveVectors[MOVE.NONE]:copy(),
    color = COLOR.GREEN,
    z = 50,
  })

  local rect3 = Rect1DY:new({
    id = "blue",
    x = 265,
    y = 300,
    w = 110,
    h = 25,
    speed = 40,
    vector = moveVectors[MOVE.NONE]:copy(),
    color = COLOR.BLUE,
    z = 50,
  })

  local rect4 = RectPassive:new({
    id = "magenta",
    x = 385,
    y = 300,
    w = 40,
    h = 120,
    speed = 90,
    vector = moveVectors[MOVE.NONE]:copy(),
    color = COLOR.MAGENTA,
    z = 50,
  })

  local rect5 = Rect2D:new({
    id = "yellow",
    x = 505,
    y = 300,
    w = 60,
    h = 90,
    speed = 110,
    vector = moveVectors[MOVE.NONE]:copy(),
    color = COLOR.YELLOW,
    z = 50,
  }, AutoMove, IStateMove)

  local rect6 = RectStatic:new({
    id = "cyan",
    x = 625,
    y = 300,
    w = 100,
    h = 100,
    speed = 110,
    vector = moveVectors[MOVE.NONE]:copy(),
    color = COLOR.CYAN,
    z = 50,
  })

  local rect7 = RectSoft:new({
    id = "bouncer",
    x = 25,
    y = 400,
    w = 60,
    h = 90,
    speed = 240,
    vector = moveVectors[MOVE.NONE]:copy(),
    color = COLOR.ORANGE,
    z = 50,
  }, AutoBounce, IStateMove)

  local boy = PusherBoy:new({
    id = "boy",
    x = 200,
    y = 50,
    w = 60,
    h = 92,
    speed = 120,
    vector = moveVectors[MOVE.NONE]:copy(),
    z = 100,
  })

  local boy2 = PusherBoy:new({
    id = "boy2",
    channel = "boy2",
    x = 400,
    y = 150,
    w = 60,
    h = 92,
    speed = 120,
    vector = moveVectors[MOVE.NONE]:copy(),
    z = 100,
  })

  local textBlock1 = TextBox:new({ z = 30 })
  local textBlock2 = TextBox:new({ x = 300, z = 30 })

  local store = DataStore:new()
  store:subscribe("boy", textBlock1)
  store:subscribe("boy2", textBlock2)

  local objects = {
    rect2,
    rect3,
    rect4,
    rect5,
    rect6,
    rect7,
    boy,
    boy2,
    store,
    textBlock1,
    textBlock2,
    RectStatic:new({
      id = "wall",
      x = 0,
      y = 0,
      w = 800,
      h = 3,
      z = 10,
    }),
    RectStatic:new({
      id = "wall",
      x = 0,
      y = 3,
      w = 3,
      h = 594,
      z = 10,
    }),
    RectStatic:new({
      id = "wall",
      x = 797,
      y = 3,
      w = 3,
      h = 594,
      z = 10,
    }),
    RectStatic:new({
      id = "wall",
      x = 0,
      y = 597,
      w = 800,
      h = 3,
      z = 10,
    }),
    Scroller:new({
      path = dir .. "assets/2D_starfield_1.png",
      x = 0,
      y = 0,
      w = 800,
      h = 600,
      hSpeed = 60,
      vSpeed = 60,
    }),
  }

  return objects
end

return demo
