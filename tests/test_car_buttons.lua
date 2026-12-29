-- Buttons and keys changed from the menu (HAND.BTN: the Buttons page and its Keyboard page), and the quick switch
-- between automatic and manual (pad_toggle: R1 held, then L1). His ask, Dec 24: "Changing buttons from the menu, which
-- users ask for on a rival mod's page" and "a quick switch between automatic and manual".
-- What the game gets of the pad is the plugin's mask (w.st.hide): a button's bit set there is kept from the game.
local H = dofile("tests/support/carsim.lua")
local PLUGIN = '{"version":2,"build":"1.6.0","hooked":true,"native":true,"inside":true,"back":true,"chase":true,' ..
  '"rule":true,"looks":true,"brief":true}'
local BIT = {a = 1 << 0, b = 1 << 1, x = 1 << 2, y = 1 << 3, ls = 1 << 7, rs = 1 << 8, lb = 1 << 9, rb = 1 << 10,
  up = 1 << 11, down = 1 << 12, left = 1 << 13, right = 1 << 14}

local function run(w, n, throttle)
  for _ = 1, n do
    fake.game_time = fake.game_time + 16
    w.step(1, throttle or 0.6)
  end
end
local function drive(changes, opts)
  fake.reset()
  opts = opts or {}
  opts.config, opts.pluginJson = H.with(changes or {}), opts.pluginJson or PLUGIN
  local w = H.sim(opts)
  fake.pad_state = {}
  fake.enter(w.car)
  run(w, 60)
  w.hand = 0.6
  return w
end
-- one button pressed for N frames and let go
local function tap(w, b, n)
  fake.pad_state[b] = true
  run(w, n or 3)
  fake.pad_state[b] = nil
  run(w, 3)
end
-- FIRST held, LAST tapped, both let go
local function pair(w, first, last)
  fake.pad_state[first] = true
  run(w, 4)
  fake.pad_state[last] = true
  run(w, 4)
  fake.pad_state[last] = nil
  run(w, 2)
  fake.pad_state[first] = nil
  run(w, 4)
end
local function key(w, k)
  fake.key(k, true) run(w, 2) fake.key(k, false) run(w, 2)
end
local function menu(w)
  fake.press("F12")
  run(w, 3)
end
local function press(w, label)
  local got = w.click(label)
  run(w, 2)
  return got
end
-- the menu's Buttons page (KEYS: its Keyboard page)
local function page(w, keys)
  menu(w)
  ok(press(w, "Buttons >"), "the menu has a Buttons row")
  run(w, 3)
  if keys then
    ok(press(w, "Keyboard >"), "and that page a Keyboard row")
    run(w, 3)
  end
end
-- the row that begins with NAME, whole
local function row(w, name)
  for _, t in ipairs(w.rows()) do if t:sub(1, #name + 2) == name .. ": " then return t end end
end
local function click(w, name) ok(press(w, assert(row(w, name), "no row " .. name)), name .. " pressed") run(w, 2) end
local function waits(w, name) local t = row(w, name) return t ~= nil and t:find("%(%d%)$") ~= nil end
-- the line at the page's foot
local function foot(w) return (w.foot()) end
local function said(w, text)
  return w.text(function(d) return d.text == text end) ~= nil
end
local function shift(w, b)
  local was = w.gear()
  tap(w, b)
  run(w, 20)
  return was, w.gear()
end
-- standing out of the menu, driving in 2nd or so
local function upWorks(w, b)
  local was, is = shift(w, b)
  return tonumber(was) ~= nil and tonumber(is) == tonumber(was) + 1
end
-- what the menu has kept for a setting, nil for nothing
local function kept(w, k)
  local t = fake.mod_vh.json.decode(w.store())
  if type(t) == "table" and type(t.menu) == "table" then return t.menu[k] end
end
local function claims()
  local t = {}
  for _, c in pairs(fake.key_claims) do t[#t + 1] = c.keys .. " " .. c.label end
  table.sort(t)
  return table.concat(t, ", ")
end

-- ---- the page ------------------------------------------------------------------------------------------------------

-- ---- one button -----------------------------------------------------------------------------------------------------

test("press the row, press L3: L3 shifts up from then on, Circle doesn't, the game is kept from the new one; kept " ..
  "over a reload", function()
  local w = drive()
  ok(w.st.hide & BIT.b ~= 0 and w.st.hide & BIT.ls == 0, "before: Circle is kept from the game, L3 isn't")
  page(w)
  click(w, "Shift up")
  ok(waits(w, "Shift up"), "the row waits: " .. tostring(row(w, "Shift up")))
  tap(w, "ls")
  eq(row(w, "Shift up"), "Shift up: L3", "taken")
  eq(kept(w, "pad_up"), "ls", "and kept")
  menu(w)
  run(w, 10)
  ok(not w.label("Shift up: L3"), "the menu closed")
  ok(w.st.hide & BIT.ls ~= 0, "L3 is kept from the game now")
  ok(w.st.hide & BIT.b == 0, "and Circle is the game's again")
  ok(upWorks(w, "ls"), "L3 shifts up")
  local was, is = shift(w, "b")
  eq(is, was, "Circle shifts no more")
  fake.reload()
  run(w, 60)
  ok(upWorks(w, "ls"), "after a reload L3 still shifts up")
end)

test("the press that chose a button shifts nothing and does nothing else in the menu", function()
  local w = drive()
  local gear = w.gear()
  page(w)
  click(w, "Shift up")
  tap(w, "b")  -- Circle: what it was
  eq(row(w, "Shift up"), "Shift up: Circle", "Circle, as it was")
  ok(w.label("Keyboard >"), "Circle didn't leave the page")
  click(w, "Shift down")
  tap(w, "rs")
  eq(row(w, "Shift down"), "Shift down: R3", "another button for down")
  menu(w)
  run(w, 20)
  eq(w.gear(), gear, "no gear changed for any of it")
end)

test("nothing pressed: after eight seconds the row is as it was; so it is with the menu closed or the game paused",
  function()
  local w = drive()
  page(w)
  click(w, "Shift down")
  run(w, 400)
  ok(waits(w, "Shift down"), "six seconds: it waits")
  run(w, 130)
  eq(row(w, "Shift down"), "Shift down: Square", "after eight it is as it was")
  ok(said(w, "Nothing pressed: as it was"), "and the page says so")
  tap(w, "ls")
  eq(row(w, "Shift down"), "Shift down: Square", "a button pressed after that is nobody's")
  click(w, "Shift down")
  menu(w)
  ok(not row(w, "Shift down"), "the menu's key closes the menu")
  tap(w, "ls")
  page(w)
  eq(row(w, "Shift down"), "Shift down: Square", "and ended the wait")
  click(w, "Shift down")
  fake.pad_state.start = true  -- (Options: the pause menu)
  run(w, 5)
  fake.pad_state.ls = true
  run(w, 5)
  fake.pad_state.start, fake.pad_state.ls = nil, nil
  run(w, 200)
  eq(kept(w, "pad_down"), nil, "a pause ended it as well")
  ok(w.st.hide & BIT.lb == 0 and w.st.hide & BIT.ls == 0, "and the buttons are the game's")
end)

test("while a row waits the game gets none of the buttons, until they are let go; L1 and R1 are its own otherwise",
  function()
  local w = drive()
  page(w)
  ok(w.st.hide & BIT.lb == 0, "the page open: L1 is the game's")
  click(w, "Shift up")
  for _, b in ipairs({"lb", "rb", "ls", "rs", "a", "b", "x", "y", "up", "down", "left", "right"}) do
    ok(w.st.hide & BIT[b] ~= 0, "waiting: " .. b .. " is kept from the game")
  end
  fake.pad_state.ls = true
  run(w, 5)
  eq(row(w, "Shift up"), "Shift up: L3", "taken at the press")
  ok(w.st.hide & BIT.ls ~= 0, "still held: still kept from the game")
  fake.pad_state.ls = nil
  run(w, 5)
  ok(w.st.hide & BIT.lb == 0, "let go: L1 is the game's again")
end)

-- ---- pairs ----------------------------------------------------------------------------------------------------------

test("the menu's own pair: the new one opens the menu, and the press that chose it doesn't close it", function()
  local w = drive()
  page(w)
  click(w, "This menu")
  fake.pad_state.lb = true
  run(w, 3)
  fake.pad_state.rs = true
  run(w, 60)  -- (held a whole second, twice the menu's half)
  eq(row(w, "This menu"), "This menu: L1 + R3", "taken, and the menu is still open")
  fake.pad_state.lb, fake.pad_state.rs = nil, nil
  run(w, 3)
  menu(w)
  run(w, 3)
  fake.pad_state.rb, fake.pad_state.right = true, true
  run(w, 60)
  ok(not w.label("Cars >"), "the old pair opens nothing")
  fake.pad_state.rb, fake.pad_state.right = nil, nil
  run(w, 3)
  fake.pad_state.lb, fake.pad_state.rs = true, true
  run(w, 60)
  ok(w.label("Cars >"), "the new one opens the menu")
  fake.pad_state.lb, fake.pad_state.rs = nil, nil
  run(w, 3)
  fake.pad_state.lb, fake.pad_state.rs = true, true
  run(w, 60)
  ok(not w.label("Cars >"), "and closes it")
end)

test("R1 made a shift button: the page says the pairs begin with it; L1 or R3 made one: that pair goes off", function()
  local w = drive()
  page(w)
  click(w, "Shift up")
  tap(w, "rb")
  eq(row(w, "Shift up"), "Shift up: R1", "taken")
  ok(said(w, "R1 also begins a pair: it shifts then too"), "with a warning: " .. tostring(foot(w)))
  click(w, "Shift down")
  tap(w, "lb")
  eq(row(w, "Shift down"), "Shift down: L1", "L1 for down")
  eq(row(w, "Automatic/manual"), "Automatic/manual: R1 + L1 (off)", "R1 + L1 can't be a pair now")
  ok(said(w, "Automatic/manual: its pair is off, L1 shifts"), "and the page says so: " .. tostring(foot(w)))
  menu(w)
  run(w, 5)
  ok(upWorks(w, "rb"), "R1 shifts up")
  w.st.speed = 6  -- (slow enough for first)
  run(w, 2)
  local was, is = shift(w, "lb")
  eq(tonumber(is), tonumber(was) - 1, "L1 shifts down")
  eq(w.count("the gears were switched"), 0, "and nothing switches to automatic")
end)

-- ---- keys -----------------------------------------------------------------------------------------------------------

test("a key: press the row, press K: K shifts up and Page Up doesn't, here and for the other mods' page", function()
  local w = drive()
  page(w, true)
  click(w, "Shift up")
  ok(waits(w, "Shift up"), "the row waits")
  key(w, "K")
  eq(row(w, "Shift up"), "Shift up: K", "taken")
  eq(kept(w, "key_up"), "K", "kept")
  local c = claims()
  ok(c:find("75 shift up", 1, true) and not c:find("33 shift up", 1, true), "said to ViceHook: " .. c)
  menu(w)
  run(w, 3)
  local gear = tonumber(w.gear())
  ok(fake.press("K"), "K is bound")
  run(w, 20)
  eq(tonumber(w.gear()), gear + 1, "K shifts up")
  fake.press("PAGEUP")
  run(w, 20)
  eq(tonumber(w.gear()), gear + 1, "Page Up is nobody's")
  fake.reload()
  run(w, 60)
  ok(fake.press("K"), "after a reload K is still it")
end)

test("Delete: no key; Escape: as it was; the menu's own key ends the wait and leaves the menu open", function()
  local w = drive()
  page(w, true)
  click(w, "Shift up")
  key(w, "ESCAPE")
  eq(row(w, "Shift up"), "Shift up: PAGEUP", "Escape: as it was, and the page is still there")
  click(w, "Shift up")
  key(w, "DELETE")
  eq(row(w, "Shift up"), "Shift up: none", "Delete: no key")
  menu(w)
  local gear = w.gear()
  fake.press("PAGEUP")
  run(w, 20)
  eq(w.gear(), gear, "Page Up shifts no more")
  page(w, true)
  click(w, "This menu")
  key(w, "DELETE")
  ok(said(w, "The menu needs a key"), "the menu's key can't be none: " .. tostring(foot(w)))
  key(w, "F11")
  eq(row(w, "This menu"), "This menu: F11", "another key for it")
  ok(w.label("Back"), "the menu stays open")
  fake.press("F11")
  run(w, 3)
  ok(not w.label("Back"), "F11 closes it")
  fake.press("F12")
  run(w, 3)
  ok(not w.label("Cars >"), "F12 opens nothing")
  fake.press("F11")
  run(w, 3)
  ok(w.label("Cars >"), "F11 does")
end)

test("a key pressed for a row does nothing else: no shift, no menu; two shift keys change places", function()
  local w = drive()
  local gear = w.gear()
  page(w, true)
  click(w, "Shift up")
  fake.press("PAGEDOWN")  -- (its hotkey, which ViceHook runs at the same press)
  key(w, "PAGEDOWN")
  eq(row(w, "Shift up"), "Shift up: PAGEDOWN", "Page Down for up")
  eq(row(w, "Shift down"), "Shift down: PAGEUP", "so Page Up for down")
  eq(w.gear(), gear, "and no gear changed")
  menu(w)
  run(w, 3)
  fake.press("PAGEDOWN")
  run(w, 20)
  eq(tonumber(w.gear()), tonumber(gear) + 1, "Page Down shifts up")
end)

test("a key ViceHook has no name for isn't taken: the old one stays", function()
  local w = drive()
  page(w, true)
  click(w, "This menu")
  local real = fake.mod_vh.key_down
  fake.mod_vh.key_down = function(k) if k:upper() == "K" then error("unknown key") end return real(k) end
  key(w, "K")
  ok(said(w, "ViceHook can't use that key"), "said: " .. tostring(foot(w)))
  fake.mod_vh.key_down = real
  key(w, "ESCAPE")
  eq(row(w, "This menu"), "This menu: F12", "the old one")
  menu(w)
  ok(not row(w, "This menu"), "and it still works the menu")
end)

test("a key or pair another mod has said it uses is taken, with that mod's name in a line that fits", function()
  local w = drive()
  fake.key_claims[900] = {keys = "75", label = "a very long name of another mod's own key for its menu"}
  page(w, true)
  click(w, "Shift up")
  key(w, "K")
  eq(row(w, "Shift up"), "Shift up: K", "taken")
  local t = foot(w)
  ok(t and t:find("^Also used by ") and #t <= 50, "said, and cut to fit: " .. tostring(t))
end)

-- ---- back to config.lua ---------------------------------------------------------------------------------------------

test("the main page's Reset to config.lua takes the buttons back as well, and binds them again", function()
  local w = drive()
  page(w)
  click(w, "Shift up")
  tap(w, "ls")
  press(w, "Keyboard >")
  run(w, 3)
  click(w, "Shift up")
  key(w, "K")
  menu(w)
  menu(w)
  ok(press(w, "Reset all settings"), "reset, once")
  run(w, 3)
  press(w, "Sure? Press again")
  run(w, 5)
  menu(w)
  run(w, 3)
  ok(upWorks(w, "b"), "Circle shifts up again")
  local gear = tonumber(w.gear())
  fake.press("PAGEUP")
  run(w, 20)
  eq(tonumber(w.gear()), gear + 1, "and Page Up")
  fake.press("K")
  run(w, 20)
  eq(tonumber(w.gear()), gear + 1, "K is nobody's")
end)

-- ---- automatic / manual, R1 held and then L1 ------------------------------------------------------------------------

local function switched(w) return w.count("the gears were switched to") end

test("L1 by itself is the game's; so is an L1 the game had before R1, and one with a weapon out or while aiming",
  function()
  local w = drive()
  tap(w, "lb", 10)
  eq(switched(w), 0, "L1 alone")
  ok(w.st.hide & BIT.lb == 0, "the game's")
  fake.pad_state.lb = true
  run(w, 3)
  fake.pad_state.rb = true
  run(w, 20)
  eq(switched(w), 0, "L1 first, then R1: the game had that L1")
  fake.pad_state.lb, fake.pad_state.rb = nil, nil
  run(w, 3)
  fake.natives["PLAYER::IS_PLAYER_FREE_AIMING"] = function() return true end
  fake.pad_state.rb = true
  run(w, 3)
  ok(w.st.hide & BIT.lb == 0, "aiming, R1 held (a shot): L1 stays the game's")
  fake.pad_state.lb = true
  run(w, 5)
  eq(switched(w), 0, "and switches nothing")
end)

test("not on foot, not with the menu, the phone or another mod's menu up, not over a pause", function()
  local w = drive()
  fake.phone_open = true
  run(w, 3)
  pair(w, "rb", "lb")
  eq(switched(w), 0, "the phone up")
  fake.phone_open = false
  fake.event("menu_opened", "{}")
  run(w, 3)
  pair(w, "rb", "lb")
  eq(switched(w), 0, "another mod's menu")
  fake.event("menu_closed", "{}")
  run(w, 3)
  menu(w)
  pair(w, "rb", "lb")
  eq(switched(w), 0, "the mod's own menu")
  menu(w)
  fake.paused = true
  run(w, 5)
  fake.pad_state.rb, fake.pad_state.lb = true, true
  run(w, 5)
  fake.paused = false
  run(w, 10)
  eq(switched(w), 0, "held through a pause")
  fake.pad_state.rb, fake.pad_state.lb = nil, nil
  run(w, 5)
  fake.enter(nil)
  run(w, 10)
  fake.pad_state.rb = true
  run(w, 5)
  eq(w.st.hide & BIT.lb, 0, "on foot L1 is the game's")
  fake.pad_state.lb = true
  run(w, 5)
  eq(switched(w), 0, "and switches nothing")
end)

test("the clutch on L1: L1 alone is the clutch, R1 coming down after it too; with R1 held first it switches the " ..
  "gears and is no clutch", function()
  local w = drive({clutch = true})
  for _ = 1, 3 do tap(w, "b") run(w, 20) end  -- (a high gear: far from its limiter)
  local function pulls()  -- the car gains speed on the throttle, or it coasts: the clutch is in
    local at = w.st.speed
    run(w, 20, 1)
    return w.st.speed > at
  end
  ok(pulls(), "it pulls")
  fake.pad_state.lb = true
  run(w, 3, 1)
  ok(not pulls(), "L1 alone: the clutch is in")
  fake.pad_state.rb = true
  run(w, 3, 1)
  ok(not pulls(), "R1 pressed after it: the clutch is still in")
  eq(switched(w), 0, "and nothing is switched")
  fake.pad_state.lb, fake.pad_state.rb = nil, nil
  run(w, 60, 1)
  ok(pulls(), "let go: it pulls again")
  fake.pad_state.rb = true
  run(w, 5, 1)
  fake.pad_state.lb = true
  run(w, 5, 1)
  eq(switched(w), 1, "R1 held, then L1: switched to the automatic")
  ok(pulls(), "and it pulls on")
  fake.pad_state.lb, fake.pad_state.rb = nil, nil
  run(w, 5)
  fake.pad_state.rb = true
  run(w, 5, 1)
  fake.pad_state.lb = true
  run(w, 5, 1)
  eq(switched(w), 2, "and back to manual, L1 still held")
  ok(pulls(), "that L1 is no clutch either")
  fake.pad_state.rb = nil
  run(w, 5, 1)
  ok(pulls(), "nor is it with R1 let go first")
  fake.pad_state.lb = nil
  run(w, 5, 1)
  fake.pad_state.lb = true
  run(w, 3, 1)
  ok(not pulls(), "pressed afresh, L1 is the clutch")
end)

-- ---- R1 is the game's -----------------------------------------------------------------------------------------------

test("R1 is never kept from the game, alone or in a pair", function()
  local w = drive()
  local R1 = 1 << 10
  for _, mate in ipairs({"none", "rs", "lb"}) do
    fake.pad_state.rb = true
    for _ = 1, 30 do
      run(w, 1)
      eq(w.st.hide & R1, 0, "R1 goes to the game, with " .. mate)
    end
    fake.pad_state[mate] = true
    for _ = 1, 30 do
      run(w, 1)
      eq(w.st.hide & R1, 0, "R1 still goes to the game, with " .. mate)
    end
    fake.pad_state[mate], fake.pad_state.rb = nil, nil
    run(w, 20)
  end
end)
