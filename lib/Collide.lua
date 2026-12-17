require("math-ext")
local Couple = require("Couple")
local Coord, Vector = Couple.Coord, Couple.Vector
local C = require("Const")
local EVENT = C.EVENT
-- local debug = require("Debug").debug

local IACollide = {
  __constructors = {
    IACollide = function(self)
      self.__whiteList = {}
      self.__whiteListN = 0
      self.__blackList = {}
    end,
  },
  _isRightOut = function(self, o)
    return self:d().x >= (o:c().x + o.w)
  end,
  _isLeftOut = function(self, o)
    return (self:d().x + self.w) <= o:c().x
  end,
  _isUnderOut = function(self, o)
    return self:d().y >= (o:c().y + o.h)
  end,
  _isTopOut = function(self, o)
    return (self:d().y + self.h) <= o:c().y
  end,
  _wasRightOut = function(self, o)
    return self:c().x >= (o:c().x + o.w)
  end,
  _wasLeftOut = function(self, o)
    return (self:c().x + self.w) <= o:c().x
  end,
  _wasUnderOut = function(self, o)
    return self:c().y >= (o:c().y + o.h)
  end,
  _wasTopOut = function(self, o)
    return (self:c().y + self.h) <= o:c().y
  end,
  _isPassingX = function(self, o)
    return (self:_wasFromRight(o) and self:_isFromLeft(o))
      or (self:_wasFromLeft(o) and self:_isFromRight(o))
  end,
  _isCrossingX = function(self, o)
    return (not self:_isTopOut(o) and not self:_isUnderOut(o)) and self:_isPassingX(o)
  end,
  _isPassingY = function(self, o)
    return (self:_wasFromTop(o) and self:_isFromUnder(o))
      or (self:_wasFromUnder(o) and self:_isFromTop(o))
  end,
  _isCrossingY = function(self, o)
    return (not self:_isRightOut(o) and not self:_isLeftOut(o)) and self:_isPassingY(o)
  end,
  _mayCross = function(self, o)
    return self:_isPassingX(o) and self:_isPassingY(o)
  end,
  _isFromLeft = function(self, o)
    return self:d().x + self.w / 2 <= o:c().x + o.w / 2
  end,
  _isFromRight = function(self, o)
    return self:d().x + self.w / 2 > o:c().x + o.w / 2
  end,
  _isFromTop = function(self, o)
    return self:d().y + self.h / 2 <= o:c().y + o.h / 2
  end,
  _isFromUnder = function(self, o)
    return self:d().y + self.h > o:c().y + o.h / 2
  end,
  _wasFromLeft = function(self, o)
    return self:c().x + self.w / 2 <= o:c().x + o.w / 2
  end,
  _wasFromRight = function(self, o)
    return self:c().x + self.w / 2 > o:c().x + o.w / 2
  end,
  _wasFromTop = function(self, o)
    return self:c().y + self.h / 2 <= o:c().y + o.h / 2
  end,
  _wasFromUnder = function(self, o)
    return self:c().y + self.h > o:c().y + o.h / 2
  end,

  whiteList = function(self, list)
    if list ~= nil then
      self.__whiteList = {}
      self.__whiteListN = 0
      for _, id in pairs(list) do
        self.__whiteList[id] = true
        self.__whiteListN = self.__whiteListN + 1
      end
    end
    return self
  end,

  blackList = function(self, list)
    if list ~= nil then
      self.__blackList = {}
      for _, id in pairs(list) do
        self.__blackList[id] = true
      end
    end
    return self
  end,

  isCollidableWith = function(self, o)
    if self.__blackList[o.id] == true then
      return false
    end
    return self.__whiteListN == 0 or self.__whiteList[o.id] == true
  end,

  resolve = function(self, id, o, ...)
    local effect = false
    local skip = o == self
    skip = skip or not o._collide
    skip = skip or not o:isCollidableWith(self) or not self:isCollidableWith(o)
    local previous = { ... }
    if not skip then
      for _, _o in ipairs(previous) do
        skip = skip or _o == self
        if skip then
          break
        end
      end
    end
    skip = skip or (o:_isRightOut(self) and not o:_isPassingX(self))
    skip = skip or (o:_isLeftOut(self) and not o:_isPassingX(self))
    skip = skip or (o:_isUnderOut(self) and not o:_isPassingY(self))
    skip = skip or (o:_isTopOut(self) and not o:_isPassingY(self))
    if not skip then
      effect = o:_collide(id, self, ...)
    end
    return effect
  end,

  blockedX = function(self, id, by, prevPusher, ...)
    local x
    if self:v().x > 0 then
      x = by:d().x - self.w
    else
      x = by:d().x + by.w
    end
    self:v(Vector:new({ x = 0, y = self:v().y }), true)
    self:d(Coord:new({ x = x, y = self:d().y }), true)
    if prevPusher then
      return prevPusher:blockedX(id, self, ...)
    else
      return true
    end
  end,

  blockedY = function(self, id, by, prevPusher, ...)
    local y
    if self:v().y > 0 then
      y = by:d().y - self.h
    else
      y = by:d().y + by.h
    end
    self:v(Vector:new({ x = self:v().x, y = 0 }), true)
    self:d(Coord:new({ x = self:d().x, y = y }), true)
    if prevPusher then
      return prevPusher:blockedY(id, self, ...)
    else
      return true
    end
  end,

  pushX = function(self, id, o, ...)
    if self._pushX then
      return self:_pushX(id, o, ...)
    else
      return false
    end
  end,

  pushY = function(self, id, o, ...)
    if self._pushY then
      return self:_pushY(id, o, ...)
    else
      return false
    end
  end,

  pushedX = function(self, id, by, ...)
    if self._pushedX then
      return self:_pushedX(id, by, ...)
    else
      return false
    end
  end,

  pushedY = function(self, id, by, ...)
    if self._pushedY then
      return self:_pushedY(id, by, ...)
    else
      return false
    end
  end,
}

local _collide = function(self, id, o, ...)
  if o._group then
    return false
  end
  local effectX = false
  local effectY = false
  if
    self:_isCrossingX(o)
    or (
      (not self:_isTopOut(o) and not self:_isUnderOut(o))
      and ((self:v().x > 0 and self:_wasFromLeft(o)) or (self:v().x < 0 and self:_wasFromRight(o)))
    )
  then
    effectX = true
  end

  if
    self:_isCrossingY(o)
    or (
      (not self:_isRightOut(o) and not self:_isLeftOut(o))
      and ((self:v().y > 0 and self:_wasFromTop(o)) or (self:v().y < 0 and self:_wasFromUnder(o)))
    )
  then
    effectY = true
  end

  if effectX and effectY then
    local intX = math.min(self:d().x + self.w - o:d().x, self.w, o.w, o:d().x + o.w - self:d().x)
    local intY = math.min(self:d().y + self.h - o:d().y, self.h, o.h, o:d().y + o.h - self:d().y)
    if intX > intY then
      effectX = false
    elseif intY > intX then
      effectY = false
    end
  end
  local effect = false
  if effectX then
    if self.__eventManager then
      self.__eventManager:fire(
        EVENT.HIT,
        id,
        self,
        o,
        Vector:new({
          x = -math.sign(self:v().x),
          y = 0,
        })
      )
      self.__eventManager:fire(
        EVENT.HIT,
        id,
        o,
        self,
        Vector:new({
          x = math.sign(self:v().x),
          y = 0,
        })
      )
    end
    effect = self:pushX(id, o, ...) or effect
  end
  if effectY then
    if self.__eventManager then
      self.__eventManager:fire(
        EVENT.HIT,
        id,
        self,
        o,
        Vector:new({
          x = 0,
          y = -math.sign(self:v().y),
        })
      )
      self.__eventManager:fire(
        EVENT.HIT,
        id,
        o,
        self,
        Vector:new({
          x = 0,
          y = math.sign(self:v().y),
        })
      )
    end
    effect = self:pushY(id, o, ...) or effect
  end

  if not effectX and not effectY then
    if not self:dichotomyState() then
      if self:_mayCross(o) then
        if self:dichotomyStart() then
          effect = self:_collide(id, o, ...)
          if effect then
            self:dichotomyCommit()
          else
            self:dichotomyAbort()
          end
        end
      end
    else
      if self:_mayCross(o) then
        if self:dichotomyRear() then
          effect = self:_collide(id, o, ...)
        end
      else
        if self:dichotomyFront() then
          effect = self:_collide(id, o, ...)
        end
      end
    end
  end

  return effect
end

local _moveWithPusherX = function(self, id, by, ...)
  if not by.pv then
    return false
  end
  local vx = by:pv().x
  local force = self.group and self.group ~= by.group
  self:v(Vector:new({ x = vx, y = self:v().y }), force)
  -- penetration
  local _x
  if vx < 0 then -- moving left
    _x = by:d().x - self.w
  else
    _x = by:d().x + by.w
  end
  if _x ~= self:d().x then
    self:d(Coord:new({ x = _x, y = self:d().y }), force)
    return self:fireMove(id, by, ...)
  else
    return false
  end
end

local _moveWithPusherY = function(self, id, by, ...)
  if not by.pv then
    return false
  end
  local vy = by:pv().y
  local force = self.group and self.group ~= by.group
  self:v(Vector:new({ x = self:v().x, y = vy }), force)
  -- penetration
  local _y
  if vy < 0 then -- moving up
    _y = by:d().y - self.h
  else
    _y = by:d().y + by.h
  end
  if _y ~= self:d().y then
    self:d(Coord:new({ x = self:d().x, y = _y }), force)
    return self:fireMove(id, by, ...)
  else
    return false
  end
end

local _blockPusherX = function(self, id, by, ...)
  return by:blockedX(id, self, ...)
end

local _blockPusherY = function(self, id, by, ...)
  return by:blockedY(id, self, ...)
end

local ICollideBlocker = {
  _pushedX = _blockPusherX,
  _pushedY = _blockPusherY,
}

local ICollideBlockerX = {
  _pushedX = _blockPusherX,
}

local ICollideBlockerY = {
  _pushedY = _blockPusherY,
}

local ICollidePushable = {
  _pushedX = _moveWithPusherX,
  _pushedY = _moveWithPusherY,
}

local ICollidePushableX = {
  _pushedX = _moveWithPusherX,
}

local ICollidePushableY = {
  _pushedY = _moveWithPusherY,
}

local ICollideBlockable = {
  _pushX = function(self, id, o, ...)
    return o:pushedX(id, self, ...)
  end,
  _pushY = function(self, id, o, ...)
    return o:pushedY(id, self, ...)
  end,
}

local ICollidePusher = {
  pv = function(self)
    return self:v()
  end,
  _pushX = function(self, id, o, ...)
    return o:pushedX(id, self, ...)
  end,
  _pushY = function(self, id, o, ...)
    return o:pushedY(id, self, ...)
  end,
}

local ICollider = {
  _collide = _collide,
}

return {
  IACollide = IACollide,
  ICollider = ICollider,
  ICollideBlockable = ICollideBlockable,
  ICollideBlocker = ICollideBlocker,
  ICollideBlockerX = ICollideBlockerX,
  ICollideBlockerY = ICollideBlockerY,
  ICollidePushable = ICollidePushable,
  ICollidePushableX = ICollidePushableX,
  ICollidePushableY = ICollidePushableY,
  ICollidePusher = ICollidePusher,
}
