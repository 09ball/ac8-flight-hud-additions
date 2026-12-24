# Third-Person Flight HUD for ACE COMBAT 8

![Rolling into a dive through a cloud: the dashed rungs keep showing which way is down](media/flight_hud.gif)

The third-person view in ACE COMBAT 8 has no compass (directions are only on the mini map) and no
pitch ladder. This mod adds both to the third-person HUD, in the game's own font and colour.

- **Compass:** a sliding heading tape just above the crosshair, so you can read your heading at a
  glance, the same way you read speed and altitude. Press **F9** to show or hide it.
- **Pitch ladder:** a horizon line and a rung every 10°, tilting with your bank, with a fixed "W"
  marking where your nose points. Rungs below the horizon are dashed, so even inside a cloud or
  upside down you can tell where the ground is. Press **F8** to show or hide it.

![Level flight: the compass above the crosshair, the pitch ladder around it](media/screenshot_flight.png)

| Inside a cloud | Banked hard |
|---|---|
| ![Diving inside a cloud, the dashed rungs showing the nose is below the horizon](media/screenshot_cloud.png) | ![A steep bank, with the ladder tilted to match the horizon](media/screenshot_bank.png) |

## Requirements

- ACE COMBAT 8 (PC, Steam). Tested on game version 1.1.2.0, Steam build 26581806. Later game
  updates may change the HUD and break the mod.
- [UE4SS](https://github.com/UE4SS-RE/RE-UE4SS) installed for ACE COMBAT 8. Tested with UE4SS v3.0.1.

## Installation

### With ACE8 Mod Launcher

Drag the downloaded zip onto the launcher window, then play Modded. Updating works the same
way: drag the newer zip onto the launcher.

### Manually

1. Install UE4SS for ACE COMBAT 8 if you haven't already.
2. Copy the `ue4ss` folder from this download into
   `ACE COMBAT 8\Game\Binaries\Win64\` and allow it to merge.
   The mod should end up in `Game\Binaries\Win64\ue4ss\Mods\AC8Compass\`.
3. Start the game and fly a mission. The compass appears just above the crosshair, with the pitch`n   ladder around it.

To uninstall, delete the `AC8Compass` folder, or delete `enabled.txt` inside it to turn the
mod off.

The mod's folder is still called `AC8Compass` from its first version, so updates replace it cleanly.

## Keys

All keys work while doing a mission, and every change is saved to `config.ini`.

### Showing and hiding

| Key | Action |
|---|---|
| **F8** | Show / hide the pitch ladder |
| **F9** | Show / hide the compass |

### Moving and resizing the compass

F7 only moves the **compass**. The pitch ladder always stays centred on the crosshair.

| Key | Action |
|---|---|
| **F7** | Enter / leave placement mode (leaving saves) |
| **Hold T / G** | Move up / down |
| **Hold F / H** | Move left / right |
| **Hold + / -** | Bigger / smaller |
| **R** | Back to the default spot and size |

T/F/G/H, + / - and R only do something while placement mode is on. If the compass is hidden, F7
brings it back.

![Placement mode, with the help line under the compass](media/screenshot_placement.png)

## Settings (`config.ini`)

| Setting | Default | What it does |
|---|---|---|
| `NorthOffset` | 90 | Heading calibration. Already matches the mini map. |
| `Width` | 760 | Tape width in HUD pixels. |
| `SpanDeg` | 100 | How many degrees are visible across the tape. |
| `PosX` / `PosY` | 0 / 580 | Position from the screen centre / from the top, in the game's HUD units (not exactly screen pixels). Easiest to set in-game with F7. |
| `Scale` | 1 | Overall size, 0.5 to 2. |
| `MoveSpeed` | 150 | Placement speed when holding a key (pixels per second). |
| `LabelSize` / `CardinalSize` / `HeadingSize` | 22 / 30 / 28 | Text sizes. |
| `ShowCompass` | 1 | Show the compass (0 = hide). F9 switches it in-game and updates this line. |
| `ShowHeading` | 1 | Show the heading number under the tape (0 = hide). |
| `ShowInCockpit` / `ShowInFirstPerson` | 0 / 0 | Also show the compass and ladder in those camera views (1 = show). |
| `ShowLadder` | 1 | Show the pitch ladder (0 = hide). F8 switches it in-game and updates this line. |
| `LadderPxPerDeg` | 12 | Ladder spacing: HUD pixels per degree of pitch. |
| `LadderGap` / `LadderRung` | 70 / 110 | Gap each side of the crosshair / length of each half-rung. |
| `LadderHeight` | 420 | Height of the window the ladder shows through. |
| `LadderOffsetY` | 0 | Moves the ladder up (negative) or down (positive) if it isn't on the crosshair. |
| `LadderLabelSize` / `LadderOpacity` | 20 / 0.85 | Rung number size / ladder opacity. |
| `LadderCameraRoll` | 1 | 1 = tilt with the camera (lines up with the screen), 0 = with the aircraft. |
| `ShowWaterline` / `WaterlineOffsetY` | 1 / 0 | Show the "W" nose marker / move it below (+) or above (-) the crosshair. |
| `UpdateMs` | 16 | Refresh interval in milliseconds. Raise to 33 on slower PCs. |

Restart the game after editing `config.ini` by hand.

## Notes

- Intended for the single-player campaign. Use mods in online modes at your own risk.

## If the compass or ladder doesn't appear

1. Make sure you're in the **third-person view**. The compass and ladder hide themselves in the
   cockpit and first-person views on purpose. If only the ladder or the compass
   is missing, press **F8** or **F9**.
2. Open `Game\Binaries\Win64\ue4ss\UE4SS.log` in a text editor and look for lines starting with
   `[AC8Compass]`:

   | What the log says | What it means | What to do |
   |---|---|---|
   | No `[AC8Compass]` lines at all | UE4SS didn't load the mod | Check that `enabled.txt` is in `ue4ss\Mods\AC8Compass\`, or that the mod is switched on in ACE8 Mod Launcher. |
   | `Ready v1.1.0 ...` but no `Compass built` | The mod is running but hasn't found the flight HUD | Start a mission and fly for a few seconds. If it still doesn't appear, a game update may have changed the HUD. |
   | `HUD root panel not found` | The game's HUD layout is different from the tested version | Most likely a game update. Please report it. |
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

UE4SS's object lookup has to scan every object in memory in this game, so the player controller
is looked up once and cached rather than searched for every frame.

## Changelog

- **1.1.0:** Pitch ladder and "W" nose marker around the crosshair (suggested by MidnightRider00 on Nexus).
  F8 shows / hides the ladder, F9 the compass. Renamed to Third-Person Flight HUD.
- **1.0.0:** First release.

## Credits

- Mod by **09ball**
- Pitch ladder idea: **MidnightRider00**
- Built with [UE4SS](https://github.com/UE4SS-RE/RE-UE4SS)

## License

MIT. See `LICENSE`.
