require("workHelpers")

local refMemory

local function _debug(prefix, ...)
  local arg = { ... }
  local r = ""
  for _, i in ipairs(arg) do
    if i == true or i == false or type(i) == "number" then
      i = tostring(i) .. " "
    elseif type(i) == "string" then
      i = '"' .. i .. '"'
    elseif type(i) == "function" then
      i = "function "
    elseif i.id then
      i = "id=" .. i.id .. " "
    elseif i.c and type(i.c) == "function" then
      i = "(" .. i:c().x .. "," .. i:c().y .. ") "
    elseif i.x and i.y then
      i = "(" .. i.x .. "," .. i.y .. ") "
    elseif type(i) == "table" then
      if refMemory[i] then
        i = prefix .. "  REF[" .. tostring(i) .. "]"
      else
        refMemory[i] = true
        local _i = tostring(i) .. "\n"
        for k, v in pairs(i) do
          _i = _i .. prefix .. "  " .. _debug(prefix .. "  ", k, v) .. "\n"
        end
        _i = _i .. prefix .. "END " .. tostring(i) .. "\n"
        i = _i
      end
    else
      i = tostring(i) .. " "
    end
    r = r .. tostring(i)
  end
  return r
end

local function debug(...)
  refMemory = {}
  local r = _debug("", ...)
  print(r)
end

return {
  debug = debug,
}
