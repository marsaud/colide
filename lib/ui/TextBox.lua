local L = require("lib")
local OOP = require("OOP")
local Class = OOP.Class
local IADataSubscriber = require("Data").IADataSubscriber
local Serializable = require("Serializable").Serializable
local Draw = require("Draw")
local IADraw = Draw.IADraw
local C = require("Const")
local STYLE = C.STYLE

local TextBox = Class({
  __constructors = {
    TextBox = function(self)
      if not L.x(self.x) then
        self.x = 0
      end
      if not L.x(self.y) then
        self.y = 0
      end
      if not L.x(self.w) then
        self.w = 200
      end
      if not L.x(self.h) then
        self.h = 50
      end
    end,
  },

  _draw = function(self)
    love.graphics.rectangle(STYLE.LINE, self.x, self.y, self.w, self.h)
    love.graphics.print(self._data or "", self.x + 5, self.y + 5)
  end,
}, IADraw, IADataSubscriber, Serializable)

return {
  TextBox = TextBox,
}
