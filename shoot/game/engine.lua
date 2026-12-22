local Class = require("OOP").Class
local L = require("lib")
local IAState = require("State").IAState

local Engine = Class({
  __constructors = {
    Engine = function(self)
      if not L.x(self.eventManager) then
        error("Engine requires EventManager")
      end
      self.__eventManager = self.eventManager
      self.eventManager = nil
      self.__time = 0
      self.__index = 0
    end,
  },
  _update = function(self, ctrl, dt)
    self.__time = self.__time + dt
    if self.__time > 5 then
      self.__index = (self.__index + 1) % 5
      self.__time = self.__time - 5
    end
  end,
}, IAState)

local Seq1 = Class({
  __constructors = function(self)
    if not L.x(self.eventManager) then
      error("Engine requires EventManager")
    end
    self.__eventManager = self.eventManager
    self.eventManager = nil
  end,
  _update = function(self, ctrl, dt) end,
})
