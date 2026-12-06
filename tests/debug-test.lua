require("workHelpers")
local debug = require("Debug").debug

local cyclingTable = { t = {} }
cyclingTable.t = cyclingTable

local stringPrint = function(...)
  local args = { ... }
  for i, v in ipairs(args) do
    args[i] = "`" .. tostring(v) .. "`"
  end
  print(table.unpack(args))
end

local data = {
  { true },
  { false },
  { 0 },
  { -10.99 },
  { 100.999 },
  { "foo" },
  { "foo", "bar" },
  { { 1, 2, 3 } },
  { { key1 = "value 1" } },
  { { 1, "a" }, { number = 55, string = "Fifty-five" } },
  { cyclingTable },
  { { id = "exampleId", notSee = "must not be printed" } },
  { { c = "C value" }, {
    c = function()
      return { x = "X", y = "Y" }
    end,
  } },
  {
    { x = "x alone" },
    { y = "y alone" },
    { x = "XX", y = "YY" },
  },
  { { t1 = { tt1 = { a1 = 1, b1 = 11 }, tt2 = { a2 = 2, b2 = 22, tt3 = { a3 = 3, b3 = 33 } } } } },
}

local run = function()
  print("Debug.lua")
  for i, v in ipairs(data) do
    print("test " .. i)
    stringPrint(table.unpack(v))
    debug(table.unpack(v))
  end
end

return run, "debug.lua"
