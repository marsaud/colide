local C = require("Const")
local COLOR = C.COLOR
local AGameUIObject = require("AGameUIObject").AGameUIObject
local Draw = require("Draw")
local IRectFill, IRectLine = Draw.IRectFill, Draw.IRectLine
local Move = require("Move")
local IMove, IMoveX, IMoveY = Move.IMove, Move.IMoveX, Move.IMoveY
local Collide = require("Collide")
local ICollideBlocker, ICollidePusher = Collide.ICollideBlocker, Collide.ICollidePusher
local Control = require("Control")
local IControlMove = Control.IControlMove
local Boy = require("Boy").Boy
local TextBox = require("ui.TextBox").TextBox
local KEY = require("assets.MAP").KEY

local function demo()
  local Rect2D = AGameUIObject:extend(ICollidePusher, IRectLine)
  local RectPassive = AGameUIObject:extend(ICollidePusher, IRectLine)
  local Rect1DX = AGameUIObject:extend(IControlMove, IMoveX, ICollidePusher, IRectLine)
  local Rect1DY = AGameUIObject:extend(IControlMove, IMoveY, ICollidePusher, IRectLine)
  local RectStatic = AGameUIObject:extend(ICollideBlocker, IRectFill)
  local PusherBoy = AGameUIObject:extend(IControlMove, IMove, ICollidePusher, Boy)

  local factories = {}

  factories[KEY.RECT1] = function(o)
    return Rect2D:new({
      x = o.c.x,
      y = o.c.y,
      w = o.w,
      h = o.h,
      color = COLOR.RED,
    })
  end

  factories[KEY.RECT2] = function(o)
    return Rect1DX:new({
      x = o.c.x,
      y = o.c.y,
      w = o.w,
      h = o.h,
      color = COLOR.GREEN,
    })
  end

  factories[KEY.RECT3] = function(o)
    return Rect1DY:new({
      x = o.c.x,
      y = o.c.y,
      w = o.w,
      h = o.h,
      color = COLOR.BLUE,
    })
  end

  factories[KEY.RECT4] = function(o)
    return RectPassive:new({
      x = o.c.x,
      y = o.c.y,
      w = o.w,
      h = o.h,
      color = COLOR.MAGENTA,
    })
  end

  factories[KEY.RECT5] = function(o)
    return Rect2D:new({
      x = o.c.x,
      y = o.c.y,
      w = o.w,
      h = o.h,
      color = COLOR.YELLOW,
    })
  end

  factories[KEY.RECT6] = function(o)
    return RectStatic:new({
      x = o.c.x,
      y = o.c.y,
      w = o.w,
      h = o.h,
      color = COLOR.CYAN,
    })
  end

  factories[KEY.RECT7] = function(o)
    return Rect2D:new({
      x = o.c.x,
      y = o.c.y,
      w = o.w,
      h = o.h,
      color = COLOR.ORANGE,
    })
  end

  factories[KEY.BOY] = function(o)
    return PusherBoy:new({
      x = o.c.x,
      y = o.c.y,
      w = o.w,
      h = o.h,
    })
  end

  factories[KEY.TEXTBOX] = function(o)
    return TextBox:new({
      x = o.x,
      y = o.y,
      w = o.w,
      h = o.h,
      _data = o._data,
    })
  end

  factories[KEY.WALL] = function(o)
    return RectStatic:new({
      x = o.c.x,
      y = o.c.y,
      w = o.w,
      h = o.h,
    })
  end

  local objects = {}

  return objects, factories
end

return demo
