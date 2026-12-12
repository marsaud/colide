local C = require("Const")
local L = require("lib")
local D = require("Debug")
local COLOR, CONTROL, MOVE = C.COLOR, C.CONTROL, C.MOVE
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
local testControl, IControlMove = Control.testControl, Control.IControlMove
local IStateMove = require("State").IStateMove
local TextBox = require("ui.TextBox").TextBox
local Data = require("Data")
local Scroller = require("ui.Scroller").Scroller
local DataManager, DataStore, IADataBroadcaster, IADataListener =
  Data.DataManager, Data.DataStore, Data.IADataBroadcaster, Data.IADataListener

local source = debug.getinfo(1, "S").source
local dir = source:match("^@(.*/)") or ""

local KEY = require("game.MAP").KEY

local SP = require("game.lib.ShipPlayer")
local ShipPlayer, shipFire = SP.ShipPlayer, SP.shipFire
local SE = require("game.lib.ShipEnemy")
local ShipEnemy = SE.ShipEnemy

local SCORE_DATA_KEY = "_scoreData_"
local scoreBox = TextBox:new({
  _getKeys = function(self)
    return { SCORE_DATA_KEY }
  end,
  _pushData = function(self, value, key)
    if key ~= SCORE_DATA_KEY then
      error("UNKNOWN DATA KEY")
    end
    self:print(value)
  end,
  z = 30,
}, IADataListener)

local dataStore = DataStore:new({ "score" })

local dataManager = DataManager:new({ id = "DM" })
dataManager:register(dataStore)
dataManager:subscribe(scoreBox)

local Missile_DEST = AGameUIObject:extend(ICollideBlocker, {
  _getDamage = function(_, target)
    if target and target.id == "missile" then
      return 500
    end
  end,
})

local function shoot()
  local objects = {
    Missile_DEST:new({
      id = "DEST",
      x = 0,
      y = -3,
      w = 800,
      h = 3,
    }),
    Scroller:new({
      path = dir .. "game/lib/assets/2D_starfield_1.png",
      x = 0,
      y = 0,
      w = 800,
      h = 600,
      hSpeed = 0,
      vSpeed = -400,
    }),
    dataManager,
    scoreBox,
  }

  local factories = {
    [KEY.PLAYER_SHIP_1] = function(postfix)
      if not L.x(postfix) then
        postfix = ""
      end
      return ShipPlayer:new({
        _KEY_ = KEY.PLAYER_SHIP_1,
        id = "player1",
        x = 50,
        y = 50,
        w = 48,
        h = 74,
        speed = 100,
        z = 100,
      }):addPlugin("_control", shipFire)
    end,
    [KEY.ENEMY_SHIP_1] = function(postfix)
      if not L.x(postfix) then
        postfix = ""
      end
      return ShipEnemy:new({
        _KEY_ = KEY.ENEMY_SHIP_1,
        id = "enemy1",
        x = 200,
        y = 200,
        w = 48,
        h = 74,
        speed = 100,
        z = 100,
      })
    end,
  }

  table.insert(objects, factories[KEY.PLAYER_SHIP_1]())
  table.insert(objects, factories[KEY.ENEMY_SHIP_1]())

  return objects, factories
end

return shoot
