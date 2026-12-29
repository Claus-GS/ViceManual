-- Vice Manual: starting values. The menu (Delete, or R1 + D-pad up held) changes most of these too, and what you
-- change there is kept on top of this file ("Reset all settings" in the menu goes back to it). Save this file while
-- the game runs and the mod reloads. Leave a line out to get its default. Speeds are in metres per second (km/h
-- divided by 3.6), lengths in metres, angles in degrees.
return {
  mod_on = true,             -- the whole mod: false is the game as it comes (the menu's top switch)

  -- ==== STARTING THE ENGINE =========================================================================================
  -- Cars only. (Vice Wheelie, beside this mod, gives motorbikes a kickstart.)
  ignition = true,           -- the engine really turns off when it stalls, and when you get into a standing car
                             -- (the panel says ENGINE OFF). Turn the left stick half a circle, like a key, to start
                             -- it: it catches in first or second, or with the clutch in. false: as before
  key_ignition = "",         -- keyboard: a key that starts it too, e.g. "I". With no pad and no key set here there
                             -- is no key to turn: the engine stays the game's own
  starter_sound = true,      -- the key's start is the game's own start: the starter turns and is heard, and the
                             -- engine runs when the game has it running (about a second). false: on at once, silent
  ignition_off = true,       -- the left stick turned a full circle switches a running engine off (key_ignition
                             -- too), when the car stands still with both pedals out and the stick was let go
                             -- first. Not in a rally stage. false: never

  -- ==== GEARS (cars, motorbikes and quads) ==========================================================================
  manual_cars = true,        -- cars start in manual
  manual_bikes = true,       -- motorbikes and quads start in manual (bicycles have no gears)
  gears = 6,                 -- cars (2 to 10)
  bike_gears = 5,            -- motorbikes and quads (2 to 10)
  car_gears = false,         -- true: the mod's gears, but as many as each car has of its own in the game (also a
                             -- switch in the menu, on the Cars page). The count is read through ViceManual.asi
                             -- as you sit down (game build 1.0.2.1); a car it can't be read for gets the number
                             -- above. A count set for a model below comes first
  gears_by_model = {         -- per model, by its spawn-list name (ViceHook.log names each car you get in)
    -- banshee = 7,
  },
  spacing = 0.75,            -- gear spread: lower = shorter, punchier low gears (0.4 to 1.2)
  top_speed_scale = 1.0,     -- 0.9 makes every gear a bit shorter, 1.1 a bit longer (0.5 to 1.5); every car gets the
                             -- same gears (6th to 247 km/h at 1.0)
  race = false,              -- race mode, for grip driving: no extra pull below (no drift torque), and wheelspin
                             -- that reaches the limiter gains no more speed.
                             -- Off (drift): in a slide the limiter only comes sooner
  low_gear_torque = 1.4,     -- extra pull of a short gear over the game's automatic, for holding revs in a drift
                             -- (1.0 = none, up to 2.5; drift mode only)
  lug = true,                -- too high a gear for the speed bogs
  stall = true,              -- with lug: far too high a gear stalls the engine (third or higher, almost standing,
                             -- for half a second; the panel says STALLED). It starts again in first or second, or
                             -- with the clutch in, after a moment's cranking
  neutral = false,           -- Neutral under first (also in the menu): with the car stopped in first, a shift down is
                             -- N: the engine revs freely, the car stays. A shift up is first again. Never while
                             -- driving, nor as you brake to a stop. Needs ViceManual.asi
  native_gears = false,      -- the game's own gearbox instead of the mod's gears (only here, not in the menu). Each
                             -- car keeps its own gear count, ratios and shifts; you pick the gear by hand. Reverse
                             -- is from first, as in the game; braking to a stop in a higher gear drops to first.
                             -- Needs ViceManual.asi and game build 1.0.2.1 (anything else: the mod's own gears, and
                             -- ViceHook.log says why)
  protect_downshift = true,  -- refuse a downshift that would over-rev (the gear flashes red)
  rev_match = true,          -- a downshift blips the throttle up to the new gear's revs: no gap in the drive and no
                             -- jolt. Off: the shift has its gap, then a short jolt as the wheels drag the engine up
  downshift_braking = 7.0,   -- with that off: how fast the limit comes down after a downshift past it (m/s per s)
  shift_time = 0.12,         -- seconds without drive on each shift (0 = instant, up to 0.5)
  engine_braking = 1.5,      -- slowing off the throttle, most in a low gear near its top (m/s per s, up to 6);
                             -- 0 = off, and no jolt from an unmatched downshift either. A small push against the
                             -- car each frame; ViceHook.log says what it asked for and what the car did
  launch_control = true,     -- standing in first, hold the brake and full throttle: the revs hold and the panel says
                             -- LAUNCH; let the brake go and the car launches
  launch_boost = 1.6,        -- the launch's power at first, fading out over a second and a half (1 = no more than
                             -- usual, up to 3)
  power = 1.0,               -- engine power on top of that (1.0 = the game's own; only above 1 does anything)

  -- Clutch (also in the menu): held, the engine is out of gear (no drive, the revs follow the throttle, shifts are
  -- instant); let it out with the revs up and it kicks, for starting a drift or a launch
  clutch = false,
  clutch_kick = 1.5,         -- how hard the kick is (0 = none, up to 3)

  -- ==== DRIFTING AND BRAKES (cars only) =============================================================================
  handbrake_assist = true,   -- drift mode: with the steering over, the handbrake turns the car in a little more, and
                             -- letting it go with the throttle in gives a short kick (also in the menu)
  left_foot_brake = 3.5,     -- drift mode, left-foot braking: in a slide with the throttle held, the brake slows the
                             -- car gently (this many m/s per s at the full pedal, up to 8) without ending the
                             -- slide; the panel says LEFT FOOT. Lift the throttle for the full brake. 0 = off
  brake_strength = 1.0,      -- the brakes against the game's own (1.0), 0.5 to 2: above, a push slows the car more;
                             -- below, a push takes some braking away (in the menu too)

  -- ==== WHAT IS SHOWN ===============================================================================================
  units = "kmh",             -- or "mph"
  gear_panel = true,
  panel_style = 1,           -- the gear indicator (in the menu too): 1 Sunset, 2 Analog, 3 Rev arc, 4 Minimal,
                             -- 5 Retro LCD, 6 Rally bar
  panel_x = 0.80,            -- where the panel's top left corner sits, 0 to 0.95 of the screen
  panel_y = 0.80,
  panel_scale = 1.0,         -- the panel's size (0.5 to 2)

  -- ==== KEYS AND BUTTONS ============================================================================================
  -- Keys and buttons. The menu's Buttons page changes them too: press a row there, then the new button or key.
  -- (pad: b = Circle, x = Square, y = Triangle, a = Cross, lb = L1, rb = R1, ls = L3, rs = R3,
  -- up / down / left / right = the d-pad; "" for none)
  pad_up = "b",
  pad_down = "x",
  key_up = "PAGEUP",         -- keyboard shifting, "" for none
  key_down = "PAGEDOWN",
  pad_clutch = "lb",         -- L1, as in Forza; kept from the game while the clutch is on
  key_clutch = "",           -- a keyboard key too, e.g. "C" or "0x10" (Shift); "" for none
  key_menu = "DELETE",       -- opens the menu
  pad_menu = "rb+up",        -- on the pad: R1 and D-pad up held together for half a second open and close the menu.
                             -- Together or R1 first: D-pad up alone is the phone. Other buttons
                             -- with + between them (ls+rs: both sticks clicked in), or "" for none
  pad_toggle = "rb+lb",      -- between your own gears and the automatic: hold R1, then press L1. R1 first: L1 alone is
                             -- the game's (or the clutch's). Other buttons the same way, or "" for none
  key_toggle = "",           -- a key for the same, if you want one
  block_buttons = true,      -- keep the shift buttons (and the clutch's) from the game while in manual (needs
                             -- ViceManual.asi, and SDL3 for a PlayStation controller under VODKA: see the README)
  limiter_buzz = true,       -- the pad rumbles, held, from the shift point until you shift up
  buzz_strength = 3.0,       -- how strong ("Shift rumble" in the menu, where 0 is off): 0.25 to 3, and 3 is the
                             -- whole of buzz_peak
  buzz_peak = 180,           -- the game's rumble number at full strength, 1 to 255: 180 is the heavy motor in the
                             -- pad's left grip (255 lands on the light one)

  -- ==== VEHICLES ====================================================================================================
  -- By their spawn-list names (ViceHook.log names each one you get in)
  skip_models = {            -- these the whole mod leaves alone
    -- "bus", "faggio",
  },
  car_models = {             -- a car the mod isn't sure of, or took for a bike: with the key
    -- "newbuggy",
  },
  bike_models = {            -- a motorbike it doesn't know: no key, its engine starts by itself
    -- "newbike",
  },
  quad_models = {            -- quads it doesn't know
    -- "newquad",
  },
  unknown_models = true,     -- false: vehicles ViceHook's lists don't name are left alone

  -- ==== FOR REPORTS =================================================================================================
  perf_log = false,          -- the mod's time per frame in ViceHook.log, every 30 s of driving
  hard_limiter = false,      -- only if ViceManual.asi is missing: holds the car's speed at the limit by setting
                             -- it, which fights the physics (kills slides)
}
