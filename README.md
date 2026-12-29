# Vice Manual

Manual gears for cars, motorbikes and quads in GTA VI story mode, and nothing else. No camera and no score: the game's own
camera stays, or the one of another mod. You turn the key, hear the starter and shift for yourself.

If you want the drift camera and the drift score with it, take Vice Shift instead. It has these gears too.

## Requirements

- GTA VI (PC build 1.0.2.1) under a runner that ViceHook supports: VODKA, larp, VIctory or darner.
- [ViceHook](https://github.com/0x000NULL/vicehook/releases) **0.24.0 or newer**, with `ViceLua.asi` or ViceMenu.
- **SDL3, if you play with a PlayStation controller under VODKA. This is required.**
  1. In VODKA's launcher, install **SDL3** under *System > Runtimes*.
  2. Set *Controls > Controller > PlayStation controller input* to **SDL**.
  3. Start the game again.

  Without it the mod can't keep your shift buttons from the game, and every shift with Circle or Square also does what that
  button normally does.

## Install

Close the game first. With ViceHook's installer:

```
install.bat -Mod path\to\ViceManual-1.0.0.zip
```

By hand: copy `asi\ViceManual.asi` into the mods folder (the one with `ViceHook.dll`) and the `scripts\vice-manual` folder into that
mods folder's `scripts` folder. `install.bat -RemoveMod vice-manual` takes it out again.

An update keeps what you set in the menu. `config.lua` is replaced, so copy any edits you made to it first.

## Controls

| Pad | Keyboard | |
|---|---|---|
| R1 + D-pad up, held half a second | Delete | The menu |
| Circle / Square | Page Up / Page Down | Shift up / down |
| Left stick round half a circle | `key_ignition` | Turn the key (cars) |
| Standing, pedals out: left stick round a full circle | `key_ignition` | Switch the engine off |
| R1 held, then L1 | `key_toggle` | Automatic or manual |
| L1, held (when it is on) | `key_clutch` | Clutch |
| Standing in first: brake + throttle held, then the brake let go | the same | Launch control |

The keys in `this type` have none until you give them one. Every button and key can be changed in the menu, under
**Options > Buttons**, or in `config.lua`.

## With my other mods

You can run Vice Manual next to the other Vice mods, in any mix. They work out between them who does what:

- **Vice Shift** and **Vice Rally** have these gears built in, so Vice Manual rests beside them.
- **Vice Drift Cam** goes well with it: its cameras, these gears.
- **Vice Wheelie**: the bike waits for its kick, and the gears leave its engine alone.
- **ViceDrag**: its launch works with the gears.
- **ViceUnleashed** has everything in one mod. With it installed, Vice Manual does nothing and says so.

Only one of their menus is open at a time. If Vice Drift Cam's menu is open, close it before you open another.

## If something's off

| You see | It means |
|---|---|
| *ViceManual.asi missing* | `ViceManual.asi` isn't next to `ViceHook.dll`, or the game wasn't restarted since it was copied in. |
| *ViceManual.asi is old: update it* | Copy in the plugin from the same zip as the scripts. |
| A car is taken for a bike, or the other way round | Put its name from `ViceHook.log` under `car_models` or `bike_models` in `config.lua`. |
| The menu's key does nothing | Another window has the keyboard: click into the game. |

If you report a problem, please add the `Vice Manual` lines from `ViceHook.log`, your runner, and the car or bike.

## Building from source

On Linux, WSL or MSYS2, with Lua 5.4, luacheck, g++, MinGW-w64 and zip, `scripts/build.sh` lints, tests, builds
`ViceManual.asi` and writes `dist/ViceManual-1.0.0.zip`.

## Credits and licence

Made by Claus. Built on [ViceHook](https://github.com/0x000NULL/vicehook) by Ethan Aldrich. MIT, see `LICENSE`; third-party
material is listed in `NOTICE.md`. Vice Manual is a fan-made mod, not made by, endorsed by or affiliated with Rockstar Games or
Take-Two Interactive.
