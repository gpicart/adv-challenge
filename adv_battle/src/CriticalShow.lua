-- How a critical capture looks: the ball flies with a golden trail, shuts and
-- stays in the air, wiggles three times, flashes, falls and shakes once.
--
-- The engine moves a thrown ball with one callback a step (CatchSeq._cb); the
-- ones here run the engine's and add to it, or go in between, only for a ball
-- whose throw came out critical.  CriticalSparks draws.
local CriticalSparks = require((...):gsub("[^%.]+$", "CriticalSparks"))
local CriticalShow = {}
CriticalShow.__index = CriticalShow

CriticalShow.LINE = "A critical capture!"
local LINE_FRAMES = 64

-- In the air: a wait, the wiggles, the flash and the fall, in frames.
local WAIT, WIGGLES, WIGGLE, FLASH, FALL = 12, 3, 16, 50, 73
local SWAY = { 1, 2, 3, 3, 2, 0, -2, -3, -3, -2, -1, 0 }
local TILT = 5 * 256
local TURN = 65536
-- The engine's shake counts them in its high byte: starting at the third, it
-- clicks after one.
local LAST_SHAKE = 0x200
-- The click, in frames of the engine's callback, and the dark around it.
local DUSK, CLICK, DAWN = 30, 40, 72

-- `engine`: CatchSeq, BallOpen, BattleUi, Audio, SeIds.
function CriticalShow.new(engine, critical)
  return setmetatable({ engine = engine, critical = critical }, CriticalShow)
end

function CriticalShow:sound(name)
  local id = self.engine.SeIds[name]
  if id then pcall(self.engine.Audio.playSe, id) end
end

function CriticalShow:stop() self.sparks, self.ball = nil, nil end

-- One wiggle more than the last: more sparkles, and faster.
function CriticalShow:wiggle(ball, frame)
  local turn, step = math.floor(frame / WIGGLE), frame % WIGGLE
  if step == 0 then
    self:sound("SE_BALL")
    local spec = { speed = 1.1 + 0.2 * turn, size = 1 + 0.35 * turn, turn = turn / 2 }
    self.sparks:burst(ball.x, ball.y, 4 + 2 * turn, spec)
  end
  ball.x2 = SWAY[step + 1] or 0
  ball.y2 = step < #SWAY and -math.floor(math.sin(step / #SWAY * math.pi) * 2 + 0.5) or 0
  ball.aff.paused, ball.aff.rotation = true, -ball.x2 * TILT % TURN
end

-- The step between the ball shutting and its fall.
function CriticalShow:hang(ball)
  self.hung = self.hung + 1
  local frame = self.hung - WAIT
  if frame >= 0 and frame < WIGGLES * WIGGLE then
    self:wiggle(ball, frame)
  elseif frame == FLASH then
    self:sound("SE_SHINY")
    self.sparks:startFlash()
    self.sparks:burst(ball.x, ball.y, 8, { speed = 1.7, size = 1.5, turn = 0.5 })
  elseif frame >= FALL then
    ball.x2, ball.y2, ball.aff.rotation, ball.aff.paused = 0, 0, 0, false
    self.sparks:darken(0)
    ball.cb = self.engine.CatchSeq._cb.initialFall
  end
end

local AFTER = {}

function AFTER.arcFlight(show, ball)
  show.sparks:follow(ball.x + ball.x2, ball.y + ball.y2)
end

function AFTER.shrinkMon(show, ball)
  if ball.cb ~= show.engine.CatchSeq._cb.initialFall then return end
  show.hung = 0
  show.sparks:darken(10)
  ball.cb = function(own) show:hang(own) end
end

function AFTER.initShake(show, ball)
  if ball.cb == show.engine.CatchSeq._cb.doShake then ball.data[3] = LAST_SHAKE end
end

-- Our stars in the place of the game's little ones.
function AFTER.doClick(show, ball)
  local frame = ball.data[4]
  if frame == DUSK then show.sparks:darken(8) end
  if frame == DAWN then show.sparks:darken(0) end
  if frame ~= CLICK then return end
  show.engine.BallOpen._particles = {}
  show.sparks:startFlash()
  show.sparks:burst(ball.x, ball.y, 8, { speed = 1.5, size = 1.6, turn = 0.5, weight = 0.035 })
end

function CriticalShow:wrapBall()
  local steps = self.engine.CatchSeq._cb
  for name, after in pairs(AFTER) do
    local own = steps[name]
    steps[name] = function(ball)
      own(ball)
      if not self.sparks then return end
      self.ball = ball
      after(self, ball)
    end
  end
end

-- The ball again, over what goes behind it.
function CriticalShow:drawBall()
  local stage, Ui, BallOpen = self.ball.stage, self.engine.BattleUi, self.engine.BallOpen
  local image, quad = Ui.ballQuad(stage.ballId, stage.frame)
  if not (stage.visible and image) then return end
  local blend = stage.blend
  local blended = blend and BallOpen.setBlendShader(blend.coeff, blend.r, blend.g, blend.b)
  love.graphics.setColor(1, 1, 1, stage.alpha or 1)
  love.graphics.draw(image, quad, stage.x, stage.y, stage.rot or 0, 1, 1, 8, 8)
  if blended then love.graphics.setShader() end
  love.graphics.setColor(1, 1, 1, 1)
end

function CriticalShow:wrapDrawing()
  local BallOpen = self.engine.BallOpen
  local ownTick, ownDraw = BallOpen.tick, BallOpen.draw
  BallOpen.tick = function(...)
    ownTick(...)
    if self.sparks then self.sparks:tick() end
  end
  BallOpen.draw = function(...)
    local shows = self.sparks and self.ball and not self.sparks:isOver()
    if shows then
      self.sparks:drawBehind(self.ball.stage.x, self.ball.stage.y)
      self:drawBall()
    end
    ownDraw(...)
    if shows then self.sparks:drawFront() end
  end
end

-- `push`, with the line before "Gotcha!": the second message of a catch.
function CriticalShow.withLine(push)
  local count = 0
  return function(...)
    count = count + 1
    if count == 2 then push(CriticalShow.LINE, LINE_FRAMES) end
    return push(...)
  end
end

function CriticalShow:wrapThrow()
  local CatchSeq = self.engine.CatchSeq
  local own = CatchSeq.begin
  CatchSeq.begin = function(state, item, caught, shakes, opts)
    self:stop()
    if self.critical:take() and caught then
      self.sparks = CriticalSparks.new()
      opts = setmetatable({ pushMsg = opts.pushMsg and CriticalShow.withLine(opts.pushMsg) }, { __index = opts })
    end
    return own(state, item, caught, shakes, opts)
  end
end

function CriticalShow:install()
  self:wrapThrow()
  self:wrapBall()
  self:wrapDrawing()
end

return CriticalShow
