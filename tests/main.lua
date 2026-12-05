package.path = "./lib/?.lua;./lib/?/init.lua;" .. package.path

local tests = {
  -- "protocol-test",
  -- "control-test",
  -- "serializable-test",
  -- "oop-test",
  -- "time-test",
  "debug-test",
}

for _, test in ipairs(tests) do
  local r = require(test)
  print("--- RUNNING : " .. test .. "----\n")
  r()
end

love.event.quit(0)
