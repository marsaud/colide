local L = require("lib")
local OOP = require("OOP")
local Class = OOP.Class
local C = require("Const")
local EVENT = C.EVENT
local CONTROL = C.CONTROL
local DEFAULT_CONTROL_CHANNEL = C.DEFAULT_CONTROL_CHANNEL
local NotSerializable = require("Serializable").NotSerializable
-- local debug = require("Debug").debug
local Coord = require("Couple").Coord

local eventId = 0
local eventCount = 0

local next = next -- perf hack

local getEventId = function(id)
  if id == nil then
    eventId = eventId + 1
    eventCount = 0
  else
    eventCount = eventCount + 1
  end
  return "e" .. eventId .. "." .. eventCount
end

local EventManager = Class({
  __constructors = {
    EventManager = function(self)
      if not L.x(self.controller) then
        error("AController instance required")
      end
      self.__controller = self.controller
      self.controller = nil
      self.__factories = {}
      self.__objects = {}
      self.__objectIndex = {}
      for _, e in pairs(EVENT) do
        self.__objects[e] = {}
      end
      self._ID = 0
    end,
  },

  _id = function(self)
    self._ID = self._ID + 1
    return self._ID
  end,

  startDiff = function(self)
    self.__diff = true
    self.__diffs = {}
    return self
  end,

  fullDiff = function(self)
    local _diff = {}
    for _, map in pairs(self.__objects) do
      for _, o in pairs(map) do
        if L.x(o.serialize) and not L.x(_diff[o]) then
          _diff[o] = o:serialize()
        end
      end
    end
    local diff = {}
    for _, v in pairs(_diff) do
      table.insert(diff, v)
    end
    return diff
  end,

  tick = function(self, dt, dry)
    self.__controller:fetch()
    local lastControl = {}
    local ctrls = self.__controller:poll()
    if dry then
      return self
    end
    while ctrls ~= nil do
      for channel, ctrl in pairs(ctrls) do
        for _, c in pairs(self.__objects[EVENT.CONTROL]) do
          c:control(ctrl, dt, channel)
        end
        lastControl[channel] = ctrl
      end
      ctrls = self.__controller:poll()
    end
    for _, u in pairs(self.__objects[EVENT.UPDATE]) do
      local ch = u.channel or DEFAULT_CONTROL_CHANNEL
      u:update(lastControl[ch] or CONTROL.NONE, dt, ch)
    end
    return self
  end,

  flush = function(self)
    local stateDiff = {}
    if self.__diff then
      for o, _ in pairs(self.__diffs) do
        table.insert(stateDiff, o:serialize())
        self.__diffs[o] = nil
      end
    end
    self:purge()
    for _, f in pairs(self.__objects[EVENT.FLUSH]) do
      f:flush()
    end
    return self, stateDiff
  end,

  draw = function(self)
    for _, d in ipairs(self.__drawables or {}) do
      d:draw()
    end
    return self
  end,

  getObjects = function(self)
    return self.__objects
  end,

  _resetDrawables = function(self)
    if next(self.__objects[EVENT.DRAW]) ~= nil then
      self.__drawables = {}
      for _, _o in pairs(self.__objects[EVENT.DRAW]) do
        table.insert(self.__drawables, _o)
      end
      table.sort(self.__drawables, function(o1, o2)
        return (o1.z or 0) < (o2.z or 0)
      end)
    else
      self.__drawables = {}
    end
  end,

  _insert = function(self, o)
    if L.x(o.__eventManager) then
      error("Object " .. o.id .. " already managed")
    end
    o.__EV_INDEX = {}
    local inserted = false
    for _, e in pairs(EVENT) do
      if o[e] then
        o.__EV_INDEX[e] = self:_id()
        self.__objects[e][o.__EV_INDEX[e]] = o
        inserted = true
      end
    end
    if inserted then
      o.__eventManager = self
      if L.x(o._uid_) then
        self.__objectIndex[o._uid_] = o
      end
      self:registerDiff(o)
    else
      o.__EV_INDEX = nil
    end
    return inserted
  end,

  _remove = function(self, o)
    for e, id in pairs(o.__EV_INDEX) do
      self.__objects[e][id] = nil
    end
    o.__eventManager = nil
    o.__EV_INDEX = nil
    if L.x(o._uid_) then
      self.__objectIndex[o._uid_] = nil
    end
  end,

  addObjects = function(self, ...)
    local arg = { ... }
    for _, o in ipairs(arg) do
      if L.x(o.group) then
        error("EventManager: do not add objects belonging to groups")
      end
      self:_insert(o)
      if L.x(o._group) then
        self:_addObjects(table.unpack(o._group))
      end
    end
    self:_resetDrawables()
    return ...
  end,

  _addObjects = function(self, ...)
    local arg = { ... }
    for _, o in ipairs(arg) do
      self:_insert(o)
    end
  end,

  removeObjects = function(self, ...)
    local args = { ... }
    for _, v in ipairs(args) do
      if not L.x(v.group) then
        if L.x(v._group) then
          self:_removeObjects(table.unpack(v._group))
        end
        self:_remove(v)
      end
    end
    self:_resetDrawables()
    return self
  end,

  _removeObjects = function(self, ...)
    local args = { ... }
    for _, v in ipairs(args) do
      self:_remove(v)
    end
  end,

  addFactories = function(self, factories)
    if L.t(factories) then
      for k, f in pairs(factories) do
        self.__factories[k] = f
      end
    end
    return self
  end,

  spawn = function(self, postfix, key, params)
    local f = self.__factories[key]
    if L.f(f) then
      local o = self:addObjects(f(postfix, params))
      return o
    else
      return false
    end
  end,

  fire = function(self, e, id, o, ...)
    id = getEventId(id)
    -- debug('IN', id, e, o, ...)
    local effect = false
    if e == EVENT.MOVE and o and o._group then
      for _, go in ipairs(o._group) do
        effect = self:fire(e, id, go, ...) or effect
      end
    end
    for _, c in pairs(self.__objects[e]) do
      if c.catch then
        local _effect = c:catch(e, id, o, ...)
        effect = _effect or effect
        if e == EVENT.COMMIT and _effect then
          self:registerDiff(c)
        end
      end
    end
    if e == EVENT.MOVE and not o.group and #{ o, ... } <= 1 then
      self:fire(EVENT.COMMIT, id)
    end
    -- debug('OUT', id, e, o, ...)
    return effect
  end,

  updateObject = function(self, o)
    if not L.x(o._uid_) then
      return
    end
    local _o = self.__objectIndex[o._uid_]
    if not L.x(_o) then
      if not L.x(o._KEY_) then
        return
      end
      local f = self.__factories[o._KEY_]
      if not L.f(f) then
        return
      end
      local obj = f(o)
      if L.x(obj) then
        obj._uid_ = o._uid_
        self:addObjects(obj)
        _o = self.__objectIndex[o._uid_]
        if not L.x(_o) then
          error("Client Factory Failure 2")
        end
      else
        error("Client Factory Failure 1")
      end
    elseif o._DEL_ then
      self:removeObjects(_o)
    else
      _o.h = o.h
      _o.w = o.w
      _o._health = o._health
      _o._c = Coord:new({ x = o._c.x, y = o._c.y })
      _o._state = o._state
    end
  end,

  delete = function(self, o)
    if not L.x(self.__deleted) then
      self.__deleted = {}
    end
    o._DEL_ = true
    table.insert(self.__deleted, o)
    self:registerDiff(o)
  end,

  purge = function(self)
    if self.__deleted then
      for _, o in ipairs(self.__deleted) do
        if o.group then
          o.group:remove(o)
        end
        self:removeObjects(o)
      end
    end
    self.__deleted = nil
    return self
  end,

  registerDiff = function(self, o)
    if not self.__diff or not L.x(o.serialize) then
      return
    end
    if not L.x(o.__eventManager) or o.__eventManager ~= self then
      error("EventManager: unexpected object for diff register")
    end
    self.__diffs[o] = true
    return self
  end,
}, NotSerializable)

local IEventCatcher = {
  catch = function(self, e, id, ...)
    if not self[e] then
      return false
    end
    -- debug('CATCH', id, self, e, ...)
    return self[e](self, id, ...)
  end,
}

return {
  EventManager = EventManager,
  IEventCatcher = IEventCatcher,
}
