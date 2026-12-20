local CONTROL = {
  ACT3 = 64,
  ACT2 = 32,
  ACT1 = 16,
  UP = 8,
  DOWN = 4,
  LEFT = 2,
  RIGHT = 1,
  NONE = 0,
}

local DEFAULT_CONTROL_CHANNEL = "_dcc_"

local COLOR = {
  WHITE = { 1, 1, 1 },
  BLACK = { 0, 0, 0 },
  RED = { 1, 0, 0 },
  GREEN = { 0, 1, 0 },
  BLUE = { 0, 0, 1 },
  MAGENTA = { 1, 0, 1 },
  YELLOW = { 1, 1, 0 },
  CYAN = { 0, 1, 1 },
  ORANGE = { 1, 0.5, 0 },
}
COLOR.DEFAULT = COLOR.WHITE

local EVENT = {
  COMMIT = "commit",
  CONTROL = "control",
  DATA = "publish",
  DRAW = "draw",
  FLUSH = "flush",
  HIT = "hit",
  MOVE = "resolve",
  UPDATE = "update",
}

local MOVE = {
  UP = "up",
  DOWN = "down",
  LEFT = "left",
  RIGHT = "right",
  NONE = "none",
}

local PLUGIN = {
  PRE = "__pre",
  POST = "__post",
}

local STYLE = {
  FILL = "fill",
  LINE = "line",
}

local MESSAGE = {
  SEPARATOR = "%",
  VALUE_SEPARATOR = "|",
  ID_SEPARATOR = "$",
}

local SERIAL = {
  KEYMAP = {
    _uid_ = true,
    _KEY_ = true,
    _DEL_ = true,
    x = true,
    y = true,
    h = true,
    w = true,
    c = true,
    _state = true,
    _data = true,
  },
}

return {
  COLOR = COLOR,
  CONTROL = CONTROL,
  DEFAULT_CONTROL_CHANNEL = DEFAULT_CONTROL_CHANNEL,
  EVENT = EVENT,
  MESSAGE = MESSAGE,
  MOVE = MOVE,
  PLUGIN = PLUGIN,
  SERIAL = SERIAL,
  STYLE = STYLE,
}
