# Flight HUD Additions for ACE COMBAT 8

Formerly **Third-Person Flight HUD** and **Third-Person HUD Compass**.

![A hard pull: HIGH OVERLOAD flashes while the G meter reads over 11, then steady OVERLOAD as it eases](media/overg.gif)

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
- **Over-G warning** under the crosshair: `OVERLOAD 9G` once you hold a hard pull, then a
  flashing `HIGH OVERLOAD 11G` if you pull even harder. Thresholds, hold times and style are
  adjustable, and F7 moves it.
- **Weapon and flare status** under ALT, read from the game's weapon panel: `MSL RDY 2/2`,
  `QAAM RLD 4.1`, `FLR RDY 1/2 12.4`, `LACM OUT`. OUT flashes when you use the last one.
  Optionally all weapons at once (`> MSL RDY 2/2`, `QAAM RDY 2/2`, `4AAM RLD 8.5`), each with its
  real name, count and reload timer from the start of the mission, and your own weapon names
  (see [Custom weapon names](#custom-weapon-names)).
- **Everything can be switched on or off**, in `config.ini` or in-game with the
  [Simple Mod Settings](#in-game-settings-menu-optional-highly-recommended) menu (optional, but
  highly recommended). Lines that are switched off leave no gap: the rest move up.
- **Your settings survive updates** (from 1.3.0 on): see [Updating](#updating).

![Third-person view: the compass above the crosshair, the pitch ladder around it, A/B lit, Mach, α and G next to SPEED, VS and weapon status next to ALT](media/screenshot_thirdperson.jpg)

| First-person view | Cockpit view |
|---|---|
| ![First-person view with every part switched on for that view](media/screenshot_firstperson.jpg) | ![Cockpit view with every part switched on for that view](media/screenshot_cockpit.jpg) |

The cockpit and first-person views show nothing from the mod by default. These two have every part
switched on for that view (see [Camera views](#camera-views)).

## Requirements

- ACE COMBAT 8 (PC, Steam). Tested on game version 1.1.2.0, Steam build 26581806. Later game
  updates may change the HUD and break the mod.
- [UE4SS](https://github.com/UE4SS-RE/RE-UE4SS) installed for ACE COMBAT 8. Tested with UE4SS v3.0.1.
- Optional, but highly recommended: **[Simple Mod Settings](https://www.nexusmods.com/acecombat8wingsoftheve/mods/165)** (AC8ModSettings) from Nexus Mods, for
  the in-game settings menu: the main settings in one place, applied straight away, without
  restarting or editing files.
  Tested with version 0.11.0. Without it, everything still works from `config.ini`.

## Installation

### With ACE8 Mod Launcher

Drag the downloaded zip onto the [ACE8 Mod Launcher](https://www.nexusmods.com/acecombat8wingsoftheve/mods/64) window, then play Modded. Updating works the same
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

### Official downloads

The only official downloads are on [Nexus Mods](https://www.nexusmods.com/acecombat8wingsoftheve/mods/434)
and in this repository's
[Releases](https://github.com/09ball/ac8-flight-hud-additions/releases). Any other copy isn't from
me. Each release lists the zip's SHA-256 checksum.

The mod contains only text files: `LICENSE`, `README.md`, and in `ue4ss\Mods\AC8Compass\` the
files `config.ini`, `enabled.txt` and `Scripts\main.lua`. A copy with an `.exe`, `.dll` or other
extra files isn't genuine.

### Updating

Install the new version the same way (with the launcher, or by copying over the old one). An
update brings a fresh `config.ini`, but from 1.3.0 on the mod keeps your settings anyway: every
value you change in `config.ini` (by hand, or with F7 / F8 / F9) is also saved in

`%LOCALAPPDATA%\BANDAI NAMCO Entertainment\ACE COMBAT 8\Saved\Config\FlightHUDAdditions.ini`

which updates never touch. When the mod finds a fresh `config.ini`, it writes your values back
into it and logs `restored N of your settings from the backup`. The `SettingsStamp` line at the
end of `config.ini` ties the two files together; leave it alone. To go back to the defaults,
delete that file and the `SettingsStamp` line. Choices made in the Simple Mod Settings menu are
kept by the menu itself.

**Updating from 1.2.0 or earlier:** those versions didn't keep a backup yet, so this one update
still brings the default `config.ini`. If you changed it, copy your old lines across or set them
again (F7 for the compass position). From then on, updates keep them.

## Keys

All keys work while doing a mission.

### Showing and hiding

| Key | Action |
|---|---|
| **F8** | Show / hide the pitch ladder |
| **F9** | Show / hide the compass |

Without Simple Mod Settings, F8 and F9 save the choice to `config.ini`. With it, the menu keeps
the saved choice and F8 / F9 only switch for the current session.

### Moving and resizing the compass and the over-G warning

F7 moves the **compass**, and with a second press the **over-G warning**. The pitch ladder always
stays centred on the crosshair, and the flight data stays next to SPEED and ALT.

| Key | Action |
|---|---|
| **F7** | 1st press: place the compass. 2nd press: place the over-G warning (shown as a preview). 3rd press: save both to `config.ini` |
| **Hold T / G** | Move up / down |
| **Hold F / H** | Move left / right |
| **Hold + / -** | Bigger / smaller |
| **R** | Back to the default spot and size (for the one being placed) |

T/F/G/H, + / - and R only do something while placement mode is on. If the compass is hidden, F7
brings it back. If the over-G warning is switched off, F7 saves after the compass.

![Placement mode, with the help line under the compass](media/screenshot_placement.png)

## In-game settings menu (optional, highly recommended)

If **[Simple Mod Settings](https://www.nexusmods.com/acecombat8wingsoftheve/mods/165)** is installed, the mod shows up under **Mod Settings** in the main
menu and the pause menu, in six sections:

| Section | Settings |
|---|---|
| Compass and pitch ladder | Compass, pitch ladder, "W" marker, ladder opacity |
| Flight data | Mach, angle of attack (and α or "AOA" label), G meter, vertical speed and its units, A/B, text size |
| G meter and over-G | G meter scale, "exact up to", ceiling and smoothing; over-G warning on / off, style, both thresholds and hold times, flash speed |
| Weapons | Weapon status, show all weapons, count on unselected weapons, hide empty weapons, count while reloading, custom weapon names, flare status, text size, how long OUT flashes |
| Cockpit view | Each part on or off in the cockpit view, and whether it sways with the HUD |
| First-person view | The same for the first-person (HUD only) view |

Numbers move in steps of 0.1 or finer (the G meter scale in 0.01), text sizes in steps of 1.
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
| `CockpitOverG` | `FirstPersonOverG` | 0 | Over-G warning |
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
| `ShowAllWeapons` | 0 | 1 = MSL and each special weapon the aircraft carries on its own line, `>` on the selected one; each keeps counting down its reload while another is selected. 0 = the selected weapon only. |
| `UnselectedCount` | 1 | With ShowAllWeapons: 1 = every line shows its count, 0 = only the selected weapon's line. |
| `HideEmptyWeapons` | 0 | With ShowAllWeapons: 1 = an empty weapon's line disappears once it isn't selected (after its OUT warning). |
| `ReloadCount` | 0 | 1 = `RLD 0/2 3.2` (the count stays while reloading), 0 = `RLD 3.2`. Also for flares. |
| `CustomWeaponNames` | 1 | 1 = use your names from `[WeaponNames]`, 0 = the game's names. |
| `CueInfoX` / `CueMarkerWidth` | 162 / 40 | Where the status starts, right of the name / how far the names move right for the `>` (with ShowAllWeapons). |
| `AoALabel` | 1 | 1 = "α", 0 = "AOA". |
| `SideLabelAlign` | 1 | 1 = the M / α / G labels centred on one column, 0 = right-aligned. |
| `GMeterSize` / `WeaponCueSize` | 36 / 36 | Text size of the flight data / of the weapon and flare status. |
| `FlightDataX` / `FlightDataY` | -532 / 1125 | Where the lines under SPEED end (the SPEED box's tip) / the first line's top. |
| `WeaponsX` / `WeaponsY` | 532 / 1125 | Where the lines under ALT start (the ALT box's tip) / the first line's top. |
| `LineSpacing` | 60 | From one line to the next, both sides. |
| `FlashSeconds` / `FlashRate` | 3 / 3 | How long OUT flashes, and how fast. FlashSeconds = 0 turns it off. |
| `AfterburnerOnDelay` / `AfterburnerOffDelay` | 2.7 / 1.5 | A/B timing in the cockpit and first-person views (see the notes). |

### Custom weapon names

The `[WeaponNames]` section at the end of `config.ini` sets your own names for the weapon and
flare lines: on the left the name the HUD shows, on the right yours. Remove the `;` in front of
an example, or add your own lines, then restart the game:

```ini
[WeaponNames]
QAAM = 9M
4AAM = 120D
FLR = CM
```

One list covers every aircraft: a name only shows when that weapon is on the aircraft. Capitals
don't matter on the left. Keep names to about 4 letters, or raise `CueInfoX`. "Custom weapon
names" in the menu (or `CustomWeaponNames = 0`) switches back to the game's names. Your names are
kept across updates like the other settings.

### G meter and over-G warning

| Setting | Default | What it does |
|---|---|---|
| `GMeterScale` | 0.18 | How much of the game's manoeuvring G is shown (see below). |
| `GMeterKnee` / `GMeterMax` | 9 / 14 | Exact up to `GMeterKnee`, then bends smoothly toward `GMeterMax` and never passes it. |
| `GMeterSmoothing` | 0.30 | Seconds; higher reads calmer but follows changes later. |
| `ShowOverG` | 1 | The over-G warning (0 = off). Works even with the G meter line switched off. |
| `OverGThreshold` / `OverGHoldSeconds` | 9 / 1 | `OVERLOAD` once the G meter has read at least this for this long. |
| `OverGStyle` | 3 | 0 = steady, 1 = flashing, 2 = steady then flashing, 3 = steady then a flashing `HIGH OVERLOAD`. |
| `OverGSevere` / `OverGSevereHoldSeconds` | 11 / 0 | The second stage (styles 2 and 3): from this G, held this long. |
| `OverGFlashRate` | 3 | Flashes per second. |
| `OverGPosX` / `OverGPosY` / `OverGScale` | 0 / 1480 / 1 | The text's centre (from the screen centre / from the top, in HUD units) and size. Easiest to set with F7. |
| `OverGSize` | 40 | Base text size. |

The warning uses the same approximate G as the G meter, so thresholds at or above `GMeterMax`
never trigger. It goes away 0.3 G below its threshold, so it doesn't flicker at the edge.

### Other

| Setting | Default | What it does |
|---|---|---|
| `UpdateMs` | 16 | Refresh interval in milliseconds. Raise to 33 on slower PCs. |

## About the G meter

ACE COMBAT's arcade flight model turns far harder than a real aircraft, so its raw G reaches
20 G and more in hard turns. That's why the G meter shows an **approximate**, scaled value instead. It
doesn't aim to be realistic or accurate: it only gives a rough sense of how hard you're pulling,
in a familiar range. It keeps gravity's part as it is (level flight reads 1.0, inverted -1.0),
scales the manoeuvring part by `GMeterScale` (0.18 by default), and above 9 G bends smoothly
toward 14 G without passing it. With the defaults, normal combat turns read about 3 to 6 G and
hard turns about 6 to 10 G; the over-G warning comes up when you hold one of the hardest.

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
   | `Ready v1.4.0 ...` but no `Compass built` | The mod is running but hasn't found the flight HUD | Start a mission and fly for a few seconds. If it still doesn't appear, a game update may have changed the HUD. |
   | `HUD root panel not found` | The game's HUD layout is different from the tested version | Most likely a game update. Please report it. |
   | `Mod Settings integration failed: ...` | Simple Mod Settings is installed but couldn't connect | The mod still works from `config.ini`. Please report it, with the line. |
   | `Error: ...` | Something went wrong | Please report it, with the error line. |

3. To report a problem, open an issue at
   [github.com/09ball/ac8-flight-hud-additions/issues](https://github.com/09ball/ac8-flight-hud-additions/issues)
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

- **1.4.0:** Show all weapons (optional): MSL and each special weapon on its own line, with `>`
  on the selected one, real names and launcher counts from the start of the mission, and reload
  timers that keep counting while another weapon is selected (based on work by Beaglerush).
  New options: count on unselected weapons, hide empty weapons, count while reloading
  (`RLD 0/2 3.2`), and custom weapon names in `config.ini`, switchable in the menu. Each weapon's
  OUT flashes on its own. Reload timers reset when a mission is restarted. Shorter menu
  descriptions with [ON] / [OFF].
- **1.3.0:** Your settings now survive updates: they're also kept in the game's save folder and
  written back into a fresh `config.ini`. New over-G warning under the crosshair (`OVERLOAD`,
  then a flashing `HIGH OVERLOAD`; suggested by MasterMiller84 on Nexus), with four styles, adjustable thresholds and hold times, and
  F7 placement. G meter retuned (exact up to 9 G, ceiling 14 G) and fully adjustable in a new
  "G meter and over-G" menu section. Menu numbers now move in steps of 0.1 or finer. The M / α / G
  labels are centred on one column. With Simple Mod Settings, F7 no longer writes the menu's
  compass and ladder switches into `config.ini`.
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
- Over-G/Overload warning idea: **MasterMiller84**
- Show all weapons, reload timers for unselected weapons and custom weapon names: based on work by **Beaglerush**
- Optional settings menu: **[Simple Mod Settings](https://www.nexusmods.com/acecombat8wingsoftheve/mods/165)** (AC8ModSettings) by **neuclyd**, a separate mod on Nexus Mods
- Thanks to [ACE8 Mod Launcher and Loader](https://www.nexusmods.com/acecombat8wingsoftheve/mods/64) by **NotalieNNA** for making installing and updating mods easy
- Built with [UE4SS](https://github.com/UE4SS-RE/RE-UE4SS)

## License

MIT. See `LICENSE`.
