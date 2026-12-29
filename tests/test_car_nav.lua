-- The game's Quick Navigation (the D-pad's down arrow held): the right stick, L1, R1 and R3 are the game's there.
local H = dofile("tests/support/carsim.lua")
local CAM = H.with({drift_cam = true})
local CLUTCH = H.with({drift_cam = true, clutch = true})
local L1, R1, R3, UPDOWN = 1 << 9, 1 << 10, 1 << 8, (1 << 11) | (1 << 12)

local function letGo()
  for _, b in ipairs({"down", "up", "left", "right", "lb", "rb", "rs"}) do fake.pad_state[b] = false end
  fake.pad_state.rx = 0
end

test("the arrow first, then L1: no spawn point, the arrows and L1 stay the game's, and L1 is no clutch", function()
  -- (L1 after the arrow used to arm the spawn point: the arrows were taken from the game, which saw the arrow let
  -- go, the pad was blocked, and a second later the spawn point was set)
  local w = H.sim({config = CLUTCH})
  fake.enter(w.car)
  w.step(60 * 3, 1)
  eq(w.st.hide & L1, L1, "L1 is the clutch: kept from the game while driving")
  local blocked, speed = #fake.blocked, w.st.speed
  fake.pad_state.down = true
  w.step(2, 1)
  eq(w.st.hide & (L1 | R1 | R3), 0, "the arrow down: L1, R1 and R3 are the game's")
  fake.pad_state.lb = true
  for i = 1, 90 do
    w.step(1, 1)
    if w.st.hide & (UPDOWN | L1 | R1 | R3) ~= 0 then error("frame " .. i .. ": kept from the game: " .. w.st.hide) end
  end
  ok(not fake.noted("Spawn point set"), "no spawn point after a second and a half")
  eq(#fake.blocked, blocked, "the pad never blocked")
  eq(#fake.draws, 0, "nothing of the mod's on screen under the game's menu (HAND.holdTick)")
  ok(w.st.speed >= speed - 0.5, "the car kept its drive (no clutch): " .. w.kmh())
  fake.pad_state.rb = true
  w.step(30, 1)
  eq(w.st.hide & (UPDOWN | L1 | R1 | R3), 0, "R1 with them: still all the game's")
  ok(not w.st.menuOpen, "no menu of the mod's")
  -- the arrow let go with L1 still held: L1 is the clutch again, and no spawn point comes of it
  fake.pad_state.rb, fake.pad_state.down = false, false
  w.step(3, 0)
  eq(w.st.hide & L1, L1, "the arrow let go: L1 is kept again")
  w.step(32, 0)  -- (the panel is back half a second after the arrow)
  ok(w.label("CLUTCH"), "and is the clutch")
  w.step(80, 0)
  ok(not fake.noted("Spawn point set"), "still no spawn point")
  letGo()
end)

test("shift buttons set on R1 and L1 don't shift while the arrow is held, and do again after", function()
  local w = H.sim({config = H.with({pad_up = '"rb"', pad_down = '"lb"', spawn_point = false})})
  fake.enter(w.car)
  w.step(60 * 3, 1)
  local g = w.gear()
  fake.pad_state.down = true
  w.step(2, 1)
  eq(w.st.hide & (L1 | R1), 0, "the arrow down: R1 and L1 are the game's")
  fake.pad_state.rb = true
  w.step(5, 1)
  fake.pad_state.rb = false
  w.step(5, 1)
  fake.pad_state.down = false
  w.step(3, 1)
  eq(w.st.hide & (L1 | R1), L1 | R1, "let go: kept from the game again")
  w.step(12, 1)  -- (the panel, which shows the gear, is back as long after the arrow as it was held)
  eq(w.gear(), g, "R1 shifted nothing while the arrow was held")
  fake.pad_state.rb = true
  w.step(5, 1)
  fake.pad_state.rb = false
  w.step(30, 1)
  ok(w.gear() ~= g, "and R1 shifts: " .. tostring(w.gear()))
  letGo()
end)

test("R1 with the right arrow still opens the mod's menu, and the arrows work it", function()
  local w = H.sim({config = CAM})
  fake.enter(w.car)
  w.step(60, 1)
  fake.pad_state.right = true
  w.step(3, 1)
  fake.pad_state.rb = true
  w.step(40, 1)
  fake.pad_state.right, fake.pad_state.rb = false, false
  w.step(3, 1)
  ok(w.menuUp(), "the menu is open")
  letGo()
end)

