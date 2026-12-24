# Flight HUD Additions for ACE COMBAT 8

Formerly **Third-Person Flight HUD** and **Third-Person HUD Compass**.

![Rolling into a dive through a cloud: the dashed rungs keep showing which way is down](media/flight_hud.gif)

The third-person view in ACE COMBAT 8 has no compass (directions are only on the mini map), no
pitch ladder and very little flight data. This mod adds them to the game's HUD, in its own font
and colour. Everything shows in the third-person view, and each part can be turned on for the
cockpit and first-person views too.

- **Compass:** a sliding heading tape just above the crosshair, so you can read your heading at a
  glance, the same way you read speed and altitude. Press **F9** to show or hide it.
- **Pitch ladder:** a horizon line and a rung every 10°, tilting with your bank, with a fixed "W"
  marking where your nose points. Rungs below the horizon are dashed, so even inside a cloud or
  upside down you can tell where the ground is. Press **F8** to show or hide it.
- **Flight data** next to SPEED and ALT:
  - **M:** Mach number, from your speed and the speed of sound at your altitude.
  - **α:** angle of attack, the angle between your nose and the direction you're actually flying.
  - **G:** G meter, approximate (see [the note below](#about-the-g-meter)).
  - **A/B:** a boxed light above SPEED while the afterburner is lit.
  - **VS:** vertical speed above ALT, in m/s or ft/min.
- **Weapon and flare status** under ALT, read from the game's weapon panel: `MSL RDY 2/2`,
  `QAAM RLD 4.1`, `FLR RDY 1/2 12.4`, `LACM OUT`. OUT flashes when you use the last one.
- **Everything can be switched on or off**, in `config.ini` or in-game with the optional
  [Simple Mod Settings](#in-game-settings-menu-optional) menu. Lines that are switched off leave no
  gap: the rest move up.

![Level flight: the compass above the crosshair, the pitch ladder around it](media/screenshot_flight.png)

| Inside a cloud | Banked hard |
|---|---|
| ![Diving inside a cloud, the dashed rungs showing the nose is below the horizon](media/screenshot_cloud.png) | ![A steep bank, with the ladder tilted to match the horizon](media/screenshot_bank.png) |

## Requirements

- ACE COMBAT 8 (PC, Steam). Tested on game version 1.1.2.0, Steam build 26581806. Later game
  updates may change the HUD and break the mod.
- [UE4SS](https://github.com/UE4SS-RE/RE-UE4SS) installed for ACE COMBAT 8. Tested with UE4SS v3.0.1.
- Optional: **Simple Mod Settings** (AC8ModSettings) from Nexus Mods, for the in-game settings
  menu. Tested with version 0.11.0. Without it, everything works from `config.ini`.

## Installation

### With ACE8 Mod Launcher

Drag the downloaded zip onto the launcher window, then play Modded. Updating works the same
way: drag the newer zip onto the launcher.

### Manually

1. Install UE4SS for ACE COMBAT 8 if you haven't already.
2. Copy the `ue4ss` folder from this download into
   `ACE COMBAT 8\Game\Binaries\Win64\` and allow it to merge.
   The mod should end up in `Game\Binaries\Win64\ue4ss\Mods\AC8Compass\`.
3. Start the game and fly a mission. The compass appears just above the crosshair, with the pitch
   ladder around it and the flight data next to SPEED and ALT.

To uninstall, delete the `AC8Compass` folder, or delete `enabled.txt` inside it to turn the
mod off.

The mod's folder is still called `AC8Compass` from its first version, so updates replace it cleanly.

**Updating from 1.1.0:** the new `config.ini` replaces the old one. If you moved the compass with
F7, move it again or copy your old `PosX`, `PosY` and `Scale` lines across.

## Keys

All keys work while doing a mission.

### Showing and hiding

| Key | Action |
|---|---|
| **F8** | Show / hide the pitch ladder |
| **F9** | Show / hide the compass |

Without Simple Mod Settings, F8 and F9 save the choice to `config.ini`. With it, the menu keeps
the saved choice and F8 / F9 only switch for the current session.

### Moving and resizing the compass

F7 only moves the **compass**. The pitch ladder always stays centred on the crosshair, and the
flight data stays next to SPEED and ALT.

| Key | Action |
|---|---|
| **F7** | Enter / leave placement mode (leaving saves to `config.ini`) |
| **Hold T / G** | Move up / down |
| **Hold F / H** | Move left / right |
| **Hold + / -** | Bigger / smaller |
| **R** | Back to the default spot and size |

T/F/G/H, + / - and R only do something while placement mode is on. If the compass is hidden, F7
brings it back.

![Placement mode, with the help line under the compass](media/screenshot_placement.png)

## In-game settings menu (optional)

If **Simple Mod Settings** is installed, the mod shows up under **Mod Settings** in the main
menu and the pause menu, in five sections:

| Section | Settings |
|---|---|
| Compass and pitch ladder | Compass, pitch ladder, "W" marker, ladder opacity |
| Flight data | Mach, angle of attack (and α or "AOA" label), G meter and its scale, vertical speed and its units, A/B, text size |
| Weapons | Weapon status, flare status, text size, how long OUT flashes |
| Cockpit view | Each part on or off in the cockpit view, and whether it sways with the HUD |
| First-person view | The same for the first-person (HUD only) view |

Changes apply straight away, also from the pause menu mid-mission. The menu saves its own
choices (in its `Overrides` folder), and they take priority over the same lines in `config.ini`.
Positions and F7 placement stay in `config.ini`.

Simple Mod Settings is a separate mod by another author. It's not included in this download.

## Camera views

The third-person view shows everything you have switched on. The cockpit and first-person views
have a HUD of their own, so by default nothing from this mod shows there. Each view has its own
switch for every part, so you can, for example, show Mach and the weapon status in the cockpit
but not the compass. A part also has to be switched on itself (`ShowMach` and so on) to show
anywhere. In each view, the lines that show still stack without gaps.

| Cockpit view | First-person view | Default | Part |
|---|---|---|---|
| `CockpitCompass` | `FirstPersonCompass` | 0 | Compass |
| `CockpitLadder` | `FirstPersonLadder` | 0 | Pitch ladder and "W" |
| `CockpitMach` | `FirstPersonMach` | 0 | Mach number |
| `CockpitAoA` | `FirstPersonAoA` | 0 | Angle of attack |
| `CockpitGMeter` | `FirstPersonGMeter` | 0 | G meter |
| `CockpitVSI` | `FirstPersonVSI` | 0 | Vertical speed |
| `CockpitAB` | `FirstPersonAB` | 0 | A/B |
| `CockpitWeapons` | `FirstPersonWeapons` | 0 | Weapon status |
| `CockpitFlares` | `FirstPersonFlares` | 0 | Flare status |
| `CockpitSway` | `FirstPersonSway` | 1 | In those views the game sways its HUD with the camera. 1 = this mod's parts sway with SPEED / ALT, 0 = they stay still. The pitch ladder follows the real horizon, so it never sways. |

## Settings (`config.ini`)

Restart the game after editing `config.ini` by hand. Each line is explained in the file itself.

### Compass

| Setting | Default | What it does |
|---|---|---|
| `NorthOffset` | 90 | Heading calibration. Already matches the mini map. |
| `Width` | 760 | Tape width in HUD pixels. |
| `SpanDeg` | 100 | How many degrees are visible across the tape. |
| `PosX` / `PosY` | 0 / 580 | Position from the screen centre / from the top, in the game's HUD units (not exactly screen pixels). Easiest to set in-game with F7. |
| `Scale` | 1 | Overall size, 0.5 to 2. |
| `MoveSpeed` | 150 | Placement speed when holding a key (pixels per second). |
| `LabelSize` / `CardinalSize` / `HeadingSize` | 22 / 30 / 28 | Text sizes. |
| `ShowCompass` | 1 | Show the compass (0 = hide). |
| `ShowHeading` | 1 | Show the heading number under the tape (0 = hide). |

### Pitch ladder

| Setting | Default | What it does |
|---|---|---|
| `ShowLadder` | 1 | Show the pitch ladder (0 = hide). |
| `LadderPxPerDeg` | 12 | Ladder spacing: HUD pixels per degree of pitch. |
| `LadderGap` / `LadderRung` | 70 / 110 | Gap each side of the crosshair / length of each half-rung. |
| `LadderHeight` | 420 | Height of the window the ladder shows through. |
| `LadderOffsetY` | 0 | Moves the ladder up (negative) or down (positive) if it isn't on the crosshair. |
| `LadderLabelSize` / `LadderOpacity` | 20 / 0.85 | Rung number size / ladder opacity. |
| `LadderCameraRoll` | 1 | 1 = tilt with the camera (lines up with the screen), 0 = with the aircraft. |
| `ShowWaterline` / `WaterlineOffsetY` | 1 / 0 | Show the "W" nose marker / move it below (+) or above (-) the crosshair. |

### Flight data and weapons

| Setting | Default | What it does |
|---|---|---|
| `ShowMach` / `ShowAoA` / `ShowGMeter` | 1 / 1 / 1 | Mach, angle of attack and G under SPEED (0 = hide). |
| `ShowVSI` / `VSIUnits` | 1 / 0 | Vertical speed above ALT; 0 = m/s, 1 = ft/min. |
| `ShowThrottle` | 1 | The A/B light above SPEED. |
| `ShowWeaponCue` / `ShowFlareCue` | 1 / 1 | Weapon and flare status under ALT. |
| `AoALabel` | 1 | 1 = "α", 0 = "AOA". |
| `GMeterScale` | 0.25 | How much of the game's manoeuvring G is shown (see below). |
| `GMeterSize` / `WeaponCueSize` | 36 / 36 | Text size of the flight data / of the weapon and flare status. |
| `FlightDataX` / `FlightDataY` | -532 / 1125 | Where the lines under SPEED end (the SPEED box's tip) / the first line's top. |
| `WeaponsX` / `WeaponsY` | 532 / 1125 | Where the lines under ALT start (the ALT box's tip) / the first line's top. |
| `LineSpacing` | 60 | From one line to the next, both sides. |
| `FlashSeconds` / `FlashRate` | 3 / 3 | How long OUT flashes, and how fast. FlashSeconds = 0 turns it off. |
| `AfterburnerOnDelay` / `AfterburnerOffDelay` | 2.7 / 1.5 | A/B timing in the cockpit and first-person views (see the notes). |

### Other

| Setting | Default | What it does |
|---|---|---|
| `UpdateMs` | 16 | Refresh interval in milliseconds. Raise to 33 on slower PCs. |

## About the G meter

ACE COMBAT's arcade flight model turns far harder than a real aircraft, so its raw G reaches
20 G and more in hard turns. That's why the G meter shows an **approximate**, scaled value instead. It
doesn't aim to be realistic or accurate: it only gives a rough sense of how hard you're pulling,
in a familiar range. It keeps gravity's part as it is (level flight reads 1.0, inverted -1.0),
scales the manoeuvring part by `GMeterScale` (0.25 by default), and above 5 G bends smoothly
toward 9 G without passing it.

It doesn't try to match what a real aircraft would pull in the same manoeuvre, and it's **not the
game's raw G**. Set `GMeterScale = 1` and `GMeterCurve = 0` to see the raw value.

Mach, angle of attack and vertical speed aren't scaled: they're calculated directly from the
game's own flight data (Mach uses the standard atmosphere's speed of sound). They describe how
your aircraft moves in the game, which isn't always how a real aircraft would fly.

## Notes

- Intended for the single-player campaign. Use mods in online modes at your own risk.
- The weapon names come from the game's weapon-switch message (`SP WEAPON1: QAAM`). Until you've
  switched to a special weapon once in a mission, it shows as `SP1` / `SP2`.
- In the cockpit and first-person views the game doesn't report the afterburner, so A/B there
  follows the accelerate button with the game's timing: on after 2.7 s held, off 1.5 s after
  letting go. In third-person it's exact.

## If something doesn't appear

1. Make sure you're in the **third-person view**. By default everything hides itself in the
   cockpit and first-person views (see [Camera views](#camera-views)). If only the ladder or the
   compass is missing, press **F8** or **F9**.
2. Open `Game\Binaries\Win64\ue4ss\UE4SS.log` in a text editor and look for lines starting with
   `[AC8Compass]`:

   | What the log says | What it means | What to do |
   |---|---|---|
   | No `[AC8Compass]` lines at all | UE4SS didn't load the mod | Check that `enabled.txt` is in `ue4ss\Mods\AC8Compass\`, or that the mod is switched on in ACE8 Mod Launcher. |
   | `Ready v1.2.0 ...` but no `Compass built` | The mod is running but hasn't found the flight HUD | Start a mission and fly for a few seconds. If it still doesn't appear, a game update may have changed the HUD. |
   | `HUD root panel not found` | The game's HUD layout is different from the tested version | Most likely a game update. Please report it. |
   | `Mod Settings integration failed: ...` | Simple Mod Settings is installed but couldn't connect | The mod still works from `config.ini`. Please report it, with the line. |
   | `Error: ...` | Something went wrong | Please report it, with the error line. |

3. To report a problem, open an issue at
   [github.com/09ball/ac8-third-person-flight-hud/issues](https://github.com/09ball/ac8-third-person-flight-hud/issues)
   or post in the Nexus comments. Include the `[AC8Compass]` lines from the log, your game
   version, and how you installed the mod (launcher or manually).

## How it works

The mod is a single UE4SS Lua script. When a mission's HUD appears, it finds the HUD's "ALT"
label and walks up the widget tree to the HUD's full-screen root panel. It then builds the tape
there from standard UMG widgets: a clipping canvas, thin `Image` bars for the ticks and `TextBlock`s
for the labels. Every frame it reads the aircraft's forward vector, turns it into a compass heading
and slides the marks into place. It only touches a widget when its position, opacity or visibility
actually changes.

The pitch ladder is a clipping window centred on the crosshair that rotates against the bank. Inside
it, a strip holding every rung slides up and down with the pitch, so each frame moves one widget
and turns one. The bank comes from the camera, so the ladder lines up with what's on screen.

The flight data comes from the aircraft's velocity, orientation and altitude: Mach uses the
standard atmosphere's speed of sound at your height, the angle of attack is the angle between the
nose and the velocity seen from the side, and the G meter measures the change in velocity along
the aircraft's up direction. The weapon and flare status copy the game's own weapon panel (its
reload bars, selection markers and counters). In the cockpit and first-person views, the readouts
copy the offset of the panel holding SPEED and ALT, so they sway with it.

UE4SS's object lookup has to scan every object in memory in this game, so the player controller
and the weapon panel are looked up once and cached rather than searched for every frame.

## Changelog

- **1.2.0:** Flight data next to SPEED and ALT: Mach, angle of attack, G meter, A/B light and
  vertical speed (m/s or ft/min). Weapon and flare status under ALT, with a flashing OUT warning.
  Optional in-game settings menu with Simple Mod Settings. Every part can be switched on or off
  separately for the cockpit and first-person views, and sways with the game's HUD there. Switched-off lines leave
  no gap. Renamed to Flight HUD Additions, since it's no longer limited to the third-person view.
- **1.1.0:** Pitch ladder and "W" nose marker around the crosshair (suggested by MidnightRider00 on Nexus).
  F8 shows / hides the ladder, F9 the compass. Renamed to Third-Person Flight HUD.
- **1.0.0:** First release.

## Credits

- Mod by **09ball**
- Pitch ladder idea: **MidnightRider00**
- Optional settings menu: **Simple Mod Settings** (AC8ModSettings), a separate mod on Nexus Mods
- Built with [UE4SS](https://github.com/UE4SS-RE/RE-UE4SS)

## License

MIT. See `LICENSE`.
