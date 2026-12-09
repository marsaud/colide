-- local debug = require("Debug").debug
local L = require("lib")
local Couple = require("Couple")
local Coord = Couple.Coord

local IAPlace = {
  __constructors = {
    IAPlace = function(self)
      self._c = Coord:new({ x = L.x(self.x) and self.x or 0, y = L.x(self.y) and self.y or 0 }) -- internal coord
      self.x = nil
      self.y = nil
      self._d = self._c:copy() -- internal destination
    end,
  },

  d = function(self, value, forceOrigin)
    local d
    if self._origin then
      if value then
        if forceOrigin then
          self._origin._d = value - self._d
        else
          self._d = value - self._origin._d
        end
      end
      d = self._d + self._origin._d
    else
      if value then
        self._d = value:copy()
      end
      d = self._d:copy()
    end
    return d:round()
  end,

  c = function(self, value)
    local origin = self._origin and self._origin._c
    local c
    if origin then
      if value then
        self._c = value - origin
      end
      c = self._c + origin
    else
      if value then
        self._c = value:copy()
      end
      c = self._c
    end
    return c:round()
  end,

  setOrigin = function(self, origin)
    self._origin = origin
  end,

  removeOrigin = function(self)
    self._origin = nil
  end,

  dichotomyState = function(self)
    return self.__dichotomy
  end,

  dichotomyStart = function(self)
    if self.__dichotomy then
      error("Dichotomy already started")
    end
    self.__bkD = self._d:copy()
    self.__dichotomy = true
    return self:dichotomyRear() or self:dichotomyAbort()
  end,

  dichotomyAbort = function(self)
    if not self.__dichotomy then
      error("No dichotomy to abort")
    end
    self._d = self.__bkD:copy()
    self.__dichotomy = nil
    self.__bkD = nil
    return false
  end,

  dichotomyFront = function(self)
    if not self.__dichotomy then
      error("No dichotomy")
    end
    self._d = (self._d + self.__bkD) / 2
    return math.abs(self.__bkD.x - self._d.x) > self.w
      and math.abs(self.__bkD.y - self._d.y) > self.h
  end,

  dichotomyRear = function(self)
    if not self.__dichotomy then
      error("No dichotomy")
    end
    self._d = (self._c + self._d) / 2
    return math.abs(self._c.x - self._d.x) > self.w and math.abs(self._c.y - self._d.y) > self.h
  end,

  dichotomyCommit = function(self)
    if not self.__dichotomy then
      error("No dichotomy to commit")
    end
    self.__dichotomy = nil
    self.__bkD = nil
  end,
}

return {
  IAPlace = IAPlace,
}
