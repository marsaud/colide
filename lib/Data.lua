local OOP = require("OOP")
local Class = OOP.Class
local IEventCatcher = require("Event").IEventCatcher
local L = require("lib")
local State = require("State")
local IAState = State.IAState
local NotSerializable = require("Serializable").NotSerializable
-- local debug = require("Debug").debug

local IAData = {
  publish = function(self, id, o, key, value)
    if L.f(self._publish) then
      return self:_publish(id, o, key, value)
    end
  end,
}

local IADataSubscriber = {
  write = function(self, data)
    if data ~= self._data and self.__eventManager then
      self._data = data
      self.__eventManager:registerDiff(self)
    end
  end,
}

local DataStore = Class({
  __constructors = {
    DataStore = function(self)
      self.__store = {}
      self.__subscribers = {}
      self.__processors = {}
    end,
  },

  subscribe = function(self, key, o)
    if not L.f(o.write) then
      return false
    else
      self.__subscribers[key] = o
    end
  end,

  unsubscribe = function(self, key)
    self.__subscribers[key] = nil
  end,

  addProcessor = function(self, key, processor)
    if not L.f(processor) then
      error("Data processor must be a function")
    end
    self.__processors[key] = processor
  end,

  write = function(self, key, value)
    if not self.__subscribers[key] then
      error("Unsubscribed key")
    end
    if self.__processors[key] then
      debug()
      value = self.__processors[key](self, value)
    end
    return self:_write(key, value)
  end,

  _write = function(self, key, value)
    self.__store[key] = value
    if not self.__diff then
      self.__diff = {}
    end
    table.insert(self.__diff, key)
    return true
  end,

  _publish = function(self, _id, _o, key, value)
    return self:write(key, value)
  end,

  read = function(self, key)
    return self.__store[key]
  end,

  _flush = function(self)
    if not L.x(self.__diff) then
      return
    end
    for _, k in pairs(self.__diff) do
      local o = self.__subscribers[k]
      o:write(self:read(k))
    end
    self.__diff = nil
  end,
}, IAData, IAState, IEventCatcher, NotSerializable)

return {
  DataStore = DataStore,
  IAData = IAData,
  IADataSubscriber = IADataSubscriber,
}
