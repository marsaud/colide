local FKEY = {
  PLAYER_MISSILE_1 = "__playerMissile1",
  PLAYER_SHIP_1 = "__playership1",
  ENEMY_SHIP_1 = "__enemyShip1",
  ENEMY_SHIP_2 = "__enemyShip2",
}

local ID = {
  DATA_MANAGER = "__dataManager",
  MISSILE = "__missile",
  MISSILE_DSTR = "__missile_dstr",
  PLAYER_1 = "__player1",
  ENEMY_1 = "__enemy1",
}

local HEALTH_BASE = 120

local HEALTH = {
  BASE = HEALTH_BASE,
}

local DAMAGE = {
  BASE = HEALTH_BASE,
  LETHAL = 1024 * HEALTH_BASE,
}

local DATA = {
  SCORE = "__score",
}

return {
  FKEY = FKEY,
  ID = ID,
  HEALTH = HEALTH,
  DAMAGE = DAMAGE,
  DATA = DATA,
}
