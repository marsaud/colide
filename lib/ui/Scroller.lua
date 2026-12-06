local L = require("lib")
local Class = require("OOP").Class
local IAState = require("State").IAState
local IADraw = require("Draw").IADraw

local Scroller = Class({
  __constructors = {
    Scroller = function(self)
      if not L.s(self.path) then
        error("Missing Image/Texture Path")
      end
      self._texture = love.graphics.newImage(self.path)
      self.path = nil
      self.x = self.x or 0
      self.y = self.y or 0
      self.w = self.w or 0
      self.h = self.h or 0
      self.hSpeed = self.hSpeed or 0
      self.vSpeed = self.vSpeed or 0
      self._texture:setWrap("repeat", "repeat")
      self._offsetX = 0
      self._offsetY = 0
      self._quad = love.graphics.newQuad(0, 0, self.w, self.h, self._texture)
    end,
  },

  _update = function(self, _, dt)
    self._offsetX = (self._offsetX + (self.hSpeed * dt)) % self._texture:getWidth()
    self._offsetY = (self._offsetY + (self.vSpeed * dt)) % self._texture:getHeight()
  end,

  _draw = function(self)
    self._quad:setViewport(
      self._offsetX,
      self._offsetY,
      self.w,
      self.h,
      self._texture:getWidth(),
      self._texture:getHeight()
    )
    love.graphics.draw(self._texture, self._quad, self.x, self.y, 0, 1, 1)
  end,
}, IAState, IADraw)

return {
  Scroller = Scroller,
}
