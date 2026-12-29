-- Standing aside in a shop or a garage: the game's camera, no panel, no shifting, and Circle is the game's again.
local H = dofile("tests/support/carsim.lua")
local CAM = H.with({drift_cam = true})

local function parked(opts)
  local w = H.sim(opts or {config = CAM})
  fake.enter(w.car)
  w.step(60 * 3, 1)   -- drive
  for _ = 1, 400 do   -- and stop
    if w.st.speed < 0.05 then break end
    w.step(1, 0, 1)
  end
  w.st.speed = 0
  return w
end

test("a respawn without a fade (the car is put back on the road, standing): first gear, the mod never left", function()
  local w = H.sim({config = CAM})
  fake.enter(w.car)
  w.step(60 * 2, 1)
  for _ = 1, 3 do w.press("b") w.step(20, 1) end
  eq(w.gear(), "4", "in fourth at speed")
  w.car.pos.x, w.car.pos.y = w.car.pos.x + 40, w.car.pos.y - 120
  w.st.speed = 0
  w.step(2, 0)
  eq(w.gear(), "1", "first, at once")
  ok(w.logged("the car was put back on the road"), "the log says why")
  ok(not w.logged("stands aside until the car drives off"), "without standing aside")
  w.step(60 * 2, 1)
  ok(w.st.speed > 5, "and the car pulls away: " .. w.kmh())
  eq(w.count("the car was put back on the road"), 1, "said once")
end)

test("a respawn that leaves the car rolling gives the gear for its speed; hard driving is not taken for one", function()
  local w = H.sim({config = CAM})
  fake.enter(w.car)
  w.step(60 * 2, 1)
  for _ = 1, 4 do w.press("b") w.step(40, 1) end
  eq(w.gear(), "5", "in fifth")
  w.step(60 * 8, 1)
  ok(not w.logged("the car was put back on the road"), "driving flat out isn't a respawn: " .. w.kmh())
  w.car.pos.y = w.car.pos.y + 300
  w.st.speed = 12
  w.step(2, 0.2)
  ok(w.gear() == "1" or w.gear() == "2", "a low gear for 43 km/h: " .. tostring(w.gear()))
  ok(w.logged("the car was put back on the road"), "seen")
end)

test("standing with a camera of the game's own up (a race's pop-up): no panel, no button kept, back when it is gone", function()
  local w = parked()
  fake.natives["CAM::IS_GAMEPLAY_CAM_RENDERING"] = function() return false end
  w.step(60, 0)
  eq(w.gear(), nil, "no panel")
  eq(w.st.hide, 0, "no button kept")
  w.press("b")
  w.step(5, 0)
  ok(w.logged("a camera of the game's own"), "the log says why")
  fake.natives["CAM::IS_GAMEPLAY_CAM_RENDERING"] = function() return true end
  w.step(60, 0)
  eq(w.gear(), "1", "the panel is back, and Circle didn't shift")
  ok(w.st.hide & 6 == 6, "the buttons are kept again")
end)

test("Circle held at a standstill is the game's until it is let go, and the shift is taken back; a tap isn't", function()
  local w = parked()
  w.press("b")
  w.step(10, 0)
  eq(w.gear(), "2", "a tap shifts")
  ok(w.st.hide & 2 == 2, "and is kept from the game")
  fake.pad_state.b = true
  w.step(12, 0)
  ok(w.st.hide & 2 == 2, "held for a moment: still kept")
  w.step(30, 0)
  eq(w.st.hide & 2, 0, "held on: the game's")
  eq(w.st.hide & 4, 4, "Square isn't")
  eq(w.gear(), "2", "its shift taken back")
  fake.pad_state.b = nil
  w.step(5, 0)
  ok(w.st.hide & 2 == 2, "let go: kept again")
  fake.pad_state.b = true
  w.step(60, 1)
  ok(w.st.hide & 2 == 2, "with the throttle in it stays the mod's")
  fake.pad_state.b = nil
end)

test("the map asked for and the car stays where it is: Circle and Square are the game's until it moves", function()
  local w = parked()
  ok(w.st.hide & 6 == 6, "kept, before it")
  fake.pad_state.back = true
  w.step(5, 0)
  fake.pad_state.back = nil
  w.step(60, 0)
  eq(w.st.hide, 0, "no button kept")
  local gear = w.gear()
  eq(gear, nil, "no panel")
  w.step(60 * 5, 0)
  eq(w.st.hide, 0, "however long it is up")
  w.step(60 * 2, 1)
  ok(w.st.hide & 6 == 6, "driving: kept again")
  eq(w.gear(), "1", "the panel is back")
end)

test("the pause button at speed changes nothing when no screen comes", function()
  local w = H.sim({config = CAM})
  fake.enter(w.car)
  w.step(60 * 3, 1)
  fake.pad_state.back = true
  w.step(5, 1)
  fake.pad_state.back = nil
  w.step(60, 1)
  ok(w.st.hide & 6 == 6, "Circle and Square still the mod's")
end)

test("rolling with no pedal down (after the finish line) Circle held for 0.8 s is the game's; on the throttle never",
function()
  local w = parked()
  w.step(60 * 3, 1)
  ok(w.st.speed > 5, "driving")
  fake.pad_state.b = true
  w.step(30, 0)
  eq(w.st.hide & 2, 2, "half a second: a shift button")
  w.step(30, 0)
  eq(w.st.hide & 2, 0, "a second: the game has it")
  fake.pad_state.b = nil
  w.step(3, 0)
  eq(w.st.hide & 2, 2, "let go: the mod's again")
  fake.pad_state.b = true
  w.step(90, 1)
  eq(w.st.hide & 2, 2, "on the throttle: never")
  fake.pad_state.b = nil
end)
