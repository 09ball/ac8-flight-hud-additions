# Flight HUD Additions for ACE COMBAT 8

[![Latest release](https://img.shields.io/github/v/release/09ball/ac8-flight-hud-additions?label=release)](https://github.com/09ball/ac8-flight-hud-additions/releases/latest)
[![GitHub downloads](https://img.shields.io/github/downloads/09ball/ac8-flight-hud-additions/total?label=GitHub%20downloads)](https://github.com/09ball/ac8-flight-hud-additions/releases)
[![Nexus Mods](https://img.shields.io/badge/Nexus%20Mods-download-d98f40)](https://www.nexusmods.com/acecombat8wingsoftheve/mods/434)
[![License: MIT](https://img.shields.io/github/license/09ball/ac8-flight-hud-additions)](LICENSE)
[![UE4SS](https://img.shields.io/badge/UE4SS-v3.0.1-blue)](https://github.com/UE4SS-RE/RE-UE4SS)
![Game: ACE COMBAT 8, PC (Steam)](https://img.shields.io/badge/ACE%20COMBAT%208-PC%20%28Steam%29-555)

## About this mod

The third-person view in ACE COMBAT 8 has no heading tape, no pitch ladder and very little
flight data. This mod adds them to the game's own HUD, in the same font and colour.

All parts show in the third-person view. You can also turn on each part for the cockpit view and
the first-person view. You can turn every part on or off.

Formerly **Third-Person Flight HUD** and **Third-Person HUD Compass**.

> [!NOTE]
> This mod is for the single-player campaign. Use mods in online modes at your own risk.

## Features

| Feature | What it shows | Key |
|---|---|---|
| **Heading tape** | Your heading on a sliding tape above the crosshair, with the heading number below it. | F9 |
| **Pitch ladder** | A horizon line and a pitch line every 10°. It rolls with your bank. Lines below the horizon are dashed, so you can find the ground in cloud or when inverted. The "W" waterline symbol shows where the nose points. | F8 |
| **Mach number (M)** | Next to SPEED. | |
| **Angle of attack (α)** | Next to SPEED. | |
| **G load (G)** | Next to SPEED. Approximate, see [About the G meter](#about-the-g-meter). | |
| **Afterburner (A/B)** | A boxed light above SPEED while the afterburner is on. | |
| **Vertical speed (VS)** | Above ALT. Rate of climb or descent, in m/s or ft/min. | |
| **Over-G warning** | Below the crosshair: `OVERLOAD 9G` during a hard pull, then a flashing `HIGH OVERLOAD 11G` if you pull harder. | F7 to move |
| **Weapon and flare status** | Below ALT, from the game's weapon panel: `MSL RDY 2/2`, `QAAM RLD 4.1`, `FLR RDY 1/2 12.4`, `LACM OUT`. OUT flashes when you fire the last one. | |
| **All weapons at once** (optional) | MSL and each special weapon on its own line, with `>` on the selected weapon. Each line shows its count and reload timer from the start of the mission. Has its own switch for each view. | |
| **Custom weapon names** (optional) | Your own names for the weapon lines, for example `9M` for QAAM. | |
| **Weapon display options** (optional) | Hide salvo counts such as `2/2`, hide reload timers, or hide the flare count. | |
| **Enhanced Cockpit HUD support** (optional) | With [Enhanced Cockpit HUD](https://www.nexusmods.com/acecombat8wingsoftheve/mods/198) installed, the cockpit flight data sits inside the visor and stays on screen while you look around. | |

Also:

- **In-game settings menu** with [Simple Mod Settings](#in-game-settings) (optional, highly
  recommended).
- **No gaps:** when you turn off a line, the other lines move up.
- **Your settings stay after an update** (from 1.3.0). See [Updating](#updating).

## Screenshots

![A hard pull: HIGH OVERLOAD flashes while the G meter reads over 11, then steady OVERLOAD as it eases](media/overg.gif)

![Third-person view: the heading tape above the crosshair, the pitch ladder around it, A/B on, Mach, α and G next to SPEED, VS and weapon status next to ALT](media/screenshot_thirdperson.jpg)

| First-person view | Cockpit view |
|---|---|
| ![First-person view with every part turned on for that view](media/screenshot_firstperson.jpg) | ![Cockpit view with every part turned on for that view](media/screenshot_cockpit.jpg) |

By default, the cockpit view and the first-person view show nothing from this mod. In these two
screenshots, every part is turned on for that view (see [Camera views](#camera-views)).

## Requirements

| | Version tested |
|---|---|
| ACE COMBAT 8, PC (Steam) | 1.1.2.0, Steam build 26581806 |
| [UE4SS](https://github.com/UE4SS-RE/RE-UE4SS) for ACE COMBAT 8 | v3.0.1 |
| Optional: [Simple Mod Settings](https://www.nexusmods.com/acecombat8wingsoftheve/mods/165) (AC8ModSettings) | 0.11.0 |
| Optional: [Enhanced Cockpit HUD](https://www.nexusmods.com/acecombat8wingsoftheve/mods/198) (AC8EnhancedHUD) | 0.11.0 |

Game updates can change the HUD and stop the mod from working.

Simple Mod Settings gives you an in-game menu for the main settings. Changes apply immediately.
Without it, all settings are in `config.ini`.

Enhanced Cockpit HUD is a separate mod with extra cockpit layout options. This mod detects it
when installed and adapts to its cockpit visor layout and look-around. It is not required.

## Installation

### With ACE8 Mod Launcher

1. Drag the zip onto the [ACE8 Mod Launcher](https://www.nexusmods.com/acecombat8wingsoftheve/mods/64) window.
2. Click **Play Modded**.

### Manually

1. Install UE4SS for ACE COMBAT 8.
2. Copy the `ue4ss` folder from the zip into `ACE COMBAT 8\Game\Binaries\Win64\`. Let it merge
   with the existing folder.
3. Make sure that this folder exists: `Game\Binaries\Win64\ue4ss\Mods\AC8Compass\`.
4. Start the game and start a mission. The heading tape shows above the crosshair.

### Uninstall

Delete the `ue4ss\Mods\AC8Compass` folder. To turn the mod off but keep it, delete
`enabled.txt` in that folder.

The folder name `AC8Compass` comes from the first version. It stays the same, so updates replace
the old files correctly.

### Official downloads

> [!WARNING]
> The only official downloads are on
> [Nexus Mods](https://www.nexusmods.com/acecombat8wingsoftheve/mods/434) and in the
> [GitHub releases](https://github.com/09ball/ac8-flight-hud-additions/releases). Any other copy
> is not from me, so please be careful and only download from trustworthy sources. Each release
> lists the SHA-256 checksum of its zip.
>
> The zip contains only text files: `LICENSE`, `README.txt`, and in `ue4ss\Mods\AC8Compass\` the
> files `config.ini`, `enabled.txt` and `Scripts\main.lua`. If a copy has an `.exe`, a `.dll` or
> other files, it is not genuine.

## Controls

All keys work during a mission.

| Key | Action |
|---|---|
| **F9** | Show or hide the heading tape |
| **F8** | Show or hide the pitch ladder |
| **F7** | Placement mode: 1st press moves the heading tape. Each next press moves the over-G warning (in the forward cockpit with Enhanced Cockpit HUD and in the first-person view, that view's own copy) and, with Enhanced Cockpit HUD in the forward cockpit, the cockpit A/B box. The next press saves. |
| **Hold T / G** | Placement mode: move up / down |
| **Hold F / H** | Placement mode: move left / right |
| **Hold + / -** | Placement mode: bigger / smaller |
| **R** | Placement mode: reset the part to its default position and size |

- T, F, G, H, + / - and R do nothing outside placement mode.
- If the heading tape is hidden, F7 shows it again.
- If the over-G warning is off, F7 skips that step.
- The pitch ladder always stays on the crosshair. The flight data stays next to SPEED and ALT;
  with Enhanced Cockpit HUD, the cockpit layout sits inside the visor (see
  [Camera views](#camera-views)).
- Without Simple Mod Settings, F8 and F9 save your choice in `config.ini`. With Simple Mod
  Settings, the menu keeps your choice, and F8 and F9 change it only until you quit the game.

![Placement mode, with the help line below the heading tape](media/screenshot_placement.png)

## In-game settings

With [Simple Mod Settings](https://www.nexusmods.com/acecombat8wingsoftheve/mods/165) installed,
the mod is in **Mod Settings**, in the main menu and in the pause menu. Changes apply
immediately, also during a mission.

| Section | Settings |
|---|---|
| Compass and pitch ladder | Heading tape, pitch ladder, "W" waterline symbol, ladder opacity |
| Flight data | Mach, angle of attack (label α or AOA), G load, vertical speed and its unit, A/B, text size, side column scale |
| G meter and over-G | G meter scale, exact range, ceiling and smoothing. Over-G warning on or off, style, both thresholds and hold times, flash speed |
| Weapons | Weapon status, salvo counts, reload timers, flare count, all weapons at once, count on unselected weapons, hide empty weapons, count during reload, custom weapon names, flare status, text size, OUT flash time |
| Cockpit view | Each part on or off in the cockpit view, show all weapons, HUD sway |
| First-person view | The same for the first-person (HUD only) view, including show all weapons |
| Enhanced Cockpit HUD | Only shown when Enhanced Cockpit HUD is installed: cockpit flight data position, group spacing and flight row spacing; flight data while looking around in the cockpit and first-person views, with their look-around group spacing and vertical shift |

- Numbers change in steps of 0.1 or less (G meter scale: 0.01). Text sizes change in steps of 1.
- The menu saves its own choices (in its `Overrides` folder). They have priority over the same
  lines in `config.ini`.
- Positions and sizes from F7 stay in `config.ini`.
- Simple Mod Settings and Enhanced Cockpit HUD are separate mods by another author. They are not
  in this download.

### Settings in `config.ini`

All settings are also in `ue4ss\Mods\AC8Compass\config.ini`. Each line has an explanation in the
file. Restart the game after you edit the file.

<details>
<summary><b>Heading tape</b></summary>

| Setting | Default | What it does |
|---|---|---|
| `ShowCompass` | 1 | 1 = show the heading tape, 0 = hide. |
| `ShowHeading` | 1 | 1 = show the heading number below the tape, 0 = hide. |
| `NorthOffset` | 90 | Heading calibration. It already agrees with the mini map. |
| `Width` | 760 | Tape width, in HUD pixels. |
| `SpanDeg` | 100 | Degrees of heading across the tape. |
| `PosX` / `PosY` | 0 / 580 | Position from the screen centre / from the top, in the game's HUD units (not exactly screen pixels). Use F7 to set it in the game. |
| `Scale` | 1 | Size, 0.5 to 2. |
| `MoveSpeed` | 150 | Movement speed in placement mode (pixels per second). |
| `LabelSize` / `CardinalSize` / `HeadingSize` | 22 / 30 / 28 | Text sizes. |

</details>

<details>
<summary><b>Pitch ladder</b></summary>

| Setting | Default | What it does |
|---|---|---|
| `ShowLadder` | 1 | 1 = show the pitch ladder, 0 = hide. |
| `LadderPxPerDeg` | 12 | HUD pixels per degree of pitch. |
| `LadderGap` / `LadderRung` | 70 / 110 | Gap on each side of the crosshair / length of each half of a pitch line. |
| `LadderHeight` | 420 | Height of the area where the ladder shows. |
| `LadderOffsetY` | 0 | Moves the ladder up (negative) or down (positive), if it is not on the crosshair. |
| `LadderLabelSize` / `LadderOpacity` | 20 / 0.85 | Size of the pitch numbers / ladder opacity. |
| `LadderCameraRoll` | 1 | 1 = roll with the camera (aligned with the screen), 0 = roll with the aircraft. |
| `ShowWaterline` / `WaterlineOffsetY` | 1 / 0 | Show the "W" waterline symbol / move it down (+) or up (-) from the crosshair. |

</details>

<details>
<summary><b>Flight data and weapons</b></summary>

| Setting | Default | What it does |
|---|---|---|
| `ShowMach` / `ShowAoA` / `ShowGMeter` | 1 / 1 / 1 | Mach, angle of attack and G load next to SPEED (0 = hide). |
| `ShowVSI` / `VSIUnits` | 1 / 0 | Vertical speed above ALT. 0 = m/s, 1 = ft/min. |
| `ShowThrottle` | 1 | The A/B light above SPEED. |
| `AoALabel` | 1 | 1 = "α", 0 = "AOA". |
| `SideLabelAlign` | 1 | 1 = the M, α and G labels in one centred column, 0 = aligned right. |
| `HudScale` | 0 | Size of the side columns and A/B outside the forward cockpit: 0 = follow the scale of SPEED and ALT (including Enhanced Cockpit HUD's readout size), otherwise a fixed scale such as 0.6. |
| `ShowWeaponCue` / `ShowFlareCue` | 1 / 1 | Weapon status and flare status below ALT. |
| `ShowWeaponCount` | 1 | 0 hides weapon salvo counts such as `2/2` while keeping RDY / RLD status and timers. |
| `ShowReloadTimer` | 1 | 0 hides reload countdowns while keeping RDY / RLD status and counts. |
| `ShowFlareCount` | 1 | 0 hides only the FLR salvo count while keeping its status and timer. |
| `ShowAllWeapons` | 0 | Third-person view: 1 = MSL and each special weapon on its own line, with `>` on the selected weapon. 0 = selected weapon only. The cockpit and first-person views have separate switches: `CockpitAllWeapons` and `FirstPersonAllWeapons` (both default 0). |
| `UnselectedCount` | 1 | With Show all weapons: 1 = all lines show their count, 0 = only the selected weapon shows its count. |
| `HideEmptyWeapons` | 0 | With Show all weapons: 1 = the line of an empty weapon goes away when you select a different weapon (after its OUT warning). |
| `ReloadCount` | 0 | 1 = `RLD 0/2 3.2` (the count stays during reload), 0 = `RLD 3.2`. This also applies to flares. |
| `CustomWeaponNames` | 1 | 1 = use your names from `[WeaponNames]`, 0 = use the game's names. |
| `CueInfoX` / `CueMarkerWidth` | 162 / 40 | Where the status starts, right of the name / how far the names move right for the `>` (with Show all weapons). |
| `GMeterSize` / `WeaponCueSize` | 36 / 36 | Text size of the flight data / of the weapon and flare status. |
| `FlightDataX` / `FlightDataY` | -532 / 1125 | Where the lines next to SPEED end (the tip of the SPEED box) / the top of the first line. |
| `WeaponsX` / `WeaponsY` | 532 / 1125 | Where the lines next to ALT start (the tip of the ALT box) / the top of the first line. |
| `LineSpacing` | 60 | Distance from one line to the next, on both sides. |
| `BottomHudY` | 1200 | With Enhanced Cockpit HUD: vertical position of the cockpit flight data inside the visor. Higher moves it down, lower moves it up. |
| `BottomGroupGap` | 410 | With Enhanced Cockpit HUD: horizontal distance between the flight data group and the VS / weapons group in the cockpit visor. |
| `FlightLineSpacing` | 60 | With Enhanced Cockpit HUD: vertical gap between the Mach, angle of attack and G rows in the cockpit visor. |
| `FlashSeconds` / `FlashRate` | 3 / 3 | How long OUT flashes, and how fast. FlashSeconds = 0 turns off the flash. |
| `AfterburnerOnDelay` / `AfterburnerOffDelay` | 2.7 / 1.5 | A/B timing in the cockpit view and the first-person view. The game does not report the afterburner in these views, so A/B comes on after you hold the accelerate button this long, and goes off this long after you release it. In the third-person view, A/B is exact. |

</details>

<details>
<summary><b>G meter and over-G warning</b></summary>

| Setting | Default | What it does |
|---|---|---|
| `GMeterScale` | 0.18 | How much of the game's manoeuvring G shows (see [About the G meter](#about-the-g-meter)). |
| `GMeterCurve` | 1 | 1 = soft limit above `GMeterKnee`, 0 = no limit. |
| `GMeterKnee` / `GMeterMax` | 9 / 14 | Exact up to `GMeterKnee`. Above it, the value bends smoothly toward `GMeterMax` and never goes past it. |
| `GMeterSmoothing` | 0.30 | Seconds. A higher value is calmer but reacts more slowly. |
| `ShowOverG` | 1 | 1 = over-G warning on, 0 = off. It works also when the G load line is off. |
| `OverGThreshold` / `OverGHoldSeconds` | 9 / 1 | `OVERLOAD` shows when the G meter reads this value or more, for this time. |
| `OverGStyle` | 3 | 0 = steady, 1 = flashing, 2 = steady then flashing, 3 = steady then a flashing `HIGH OVERLOAD`. |
| `OverGSevere` / `OverGSevereHoldSeconds` | 11 / 0 | The second stage (styles 2 and 3): from this G, for this time. |
| `OverGFlashRate` | 3 | Flashes per second. |
| `OverGPosX` / `OverGPosY` / `OverGScale` | 0 / 1480 / 1 | Centre of the text (from the screen centre / from the top, in HUD units) and size. Used in third-person, and as the fallback in the other views. Use F7 to set it in the game. |
| `CockpitOverGPosX` / `CockpitOverGPosY` / `CockpitOverGScale` | 0 / 1618 / 1 | Position and size of the over-G warning in the forward cockpit when Enhanced Cockpit HUD is installed. F7 places it there. |
| `FirstPersonOverGPosX` / `FirstPersonOverGPosY` / `FirstPersonOverGScale` | 0 / 1480 / 1 | Position and size of the over-G warning in the forward first-person view. F7 places it there. |
| `CockpitThrottlePosX` / `CockpitThrottlePosY` / `CockpitThrottleScale` | 53 / 922 / 1 | Position and size of the A/B box in the forward cockpit when Enhanced Cockpit HUD is installed. F7 places it there. |
| `OverGSize` | 40 | Base text size. |

The warning uses the same approximate G as the G meter. Thus a threshold at or above `GMeterMax`
never triggers. The warning goes away 0.3 G below its threshold, so it does not flicker.

</details>

<details>
<summary><b>Enhanced Cockpit HUD (optional)</b></summary>

These settings only take effect when [Enhanced Cockpit HUD](https://www.nexusmods.com/acecombat8wingsoftheve/mods/198) is installed. Its menu section only appears when the mod is detected.

| Setting | Default | What it does |
|---|---|---|
| `CockpitLookAround` | 1 | 1 = keep the cockpit flight data on screen while looking around, when Enhanced Cockpit HUD moves SPEED / ALT to the screen. 0 = show it on the cockpit HUD only. |
| `LookAroundOffsetX` / `LookAroundOffsetY` | 380 / 0 | Extra spacing and vertical shift for the cockpit look-around copy only. Positive X moves the flight group left and the VS / weapons group right (380 clears the screen-fixed SPEED / ALT); positive Y moves down. |
| `FirstPersonLookAround` | 1 | 1 = keep the first-person flight data on screen while looking around. 0 = hide it while looking around. |
| `FirstPersonLookAroundOffsetX` / `FirstPersonLookAroundOffsetY` | 0 / 0 | Extra spacing and vertical shift for the first-person look-around copy only. |

The cockpit visor layout settings (`BottomHudY`, `BottomGroupGap`, `FlightLineSpacing`) are listed under Flight data and weapons above.

</details>

<details>
<summary><b>Other</b></summary>

| Setting | Default | What it does |
|---|---|---|
| `UpdateMs` | 16 | Refresh interval in milliseconds. On a slow PC, set it to 33. |

</details>

### Custom weapon names

The `[WeaponNames]` section at the end of `config.ini` sets your own names for the weapon lines
and the flare line. On the left is the name that the game shows. On the right is your name.

1. Open `config.ini` and go to `[WeaponNames]` at the end.
2. Remove the `;` at the start of an example line, or add a new line.
3. Restart the game.

```ini
[WeaponNames]
QAAM = 9M
4AAM = 120D
FLR = CM
```

- One list is for all aircraft. A name shows only if the aircraft carries that weapon.
- Upper case and lower case are the same on the left.
- Use names of 4 characters or less. For longer names, increase `CueInfoX`.
- To use the game's names again, turn off **Custom weapon names** in the menu (or set
  `CustomWeaponNames = 0`).
- Your names stay after an update, like your other settings.

## Camera views

The third-person view shows all parts that you turned on. The cockpit view and the first-person
view have their own HUD, so by default they show nothing from this mod.

Each view has its own setting for each part. For example, you can show Mach and the weapon status
in the cockpit view, but not the heading tape. The part must also be on in general (`ShowMach`
and so on). In each view, the lines that show stay together without gaps.

| Cockpit view | First-person view | Default | Part |
|---|---|---|---|
| `CockpitCompass` | `FirstPersonCompass` | 0 | Heading tape |
| `CockpitLadder` | `FirstPersonLadder` | 0 | Pitch ladder and "W" |
| `CockpitMach` | `FirstPersonMach` | 0 | Mach number |
| `CockpitAoA` | `FirstPersonAoA` | 0 | Angle of attack |
| `CockpitGMeter` | `FirstPersonGMeter` | 0 | G load |
| `CockpitOverG` | `FirstPersonOverG` | 0 | Over-G warning |
| `CockpitVSI` | `FirstPersonVSI` | 0 | Vertical speed |
| `CockpitAB` | `FirstPersonAB` | 0 | A/B |
| `CockpitWeapons` | `FirstPersonWeapons` | 0 | Weapon status |
| `CockpitAllWeapons` | `FirstPersonAllWeapons` | 0 | Show all weapons (each view has its own switch; `ShowAllWeapons` is for third-person) |
| `CockpitFlares` | `FirstPersonFlares` | 0 | Flare status |
| `CockpitLookAround` | `FirstPersonLookAround` | 1 | With Enhanced Cockpit HUD: keep the flight data on screen while looking around (see the Enhanced Cockpit HUD settings above) |
| `CockpitSway` | `FirstPersonSway` | 1 | In these views, the game's HUD sways with the camera. 1 = the mod's parts sway with SPEED and ALT, 0 = they stay still. The pitch ladder always follows the real horizon, so it never sways. |

With Enhanced Cockpit HUD installed, the cockpit flight data uses the two-group visor layout
inside the glass (`BottomHudY`, `BottomGroupGap`, `FlightLineSpacing`). Without it, the cockpit
keeps the classic side columns next to SPEED and ALT.

## About the flight data

### About the G meter

The G meter shows an **approximate** value. It is **not** the game's raw G.

ACE COMBAT has an arcade flight model. Aircraft turn much harder than real aircraft, so the raw G
goes to 20 G or more in hard turns. The G meter scales this value into a familiar range. It gives
a rough indication of how hard you pull. It is not realistic or accurate, and it does not try
to match what a real aircraft would pull in the same manoeuvre.

How it calculates the value:

- The part from gravity stays as it is. Level flight reads 1.0. Inverted level flight reads -1.0.
- The manoeuvring part is multiplied by `GMeterScale` (default 0.18).
- Above 9 G, the value bends smoothly toward 14 G and never goes past it.

With the default settings, normal combat turns read approximately 3 to 6 G. Hard turns read
approximately 6 to 10 G. The over-G warning comes on during the hardest turns.

To see the game's raw value, set `GMeterScale = 1` and `GMeterCurve = 0`.

### Mach, angle of attack and vertical speed

These values are not scaled. They're calculated directly from the game's own flight data. They
show how your aircraft moves in the game, which is not always how a real aircraft flies.

- **Mach number:** your speed divided by the speed of sound at your altitude (standard
  atmosphere).
- **Angle of attack (α):** the angle between the aircraft's longitudinal axis (the nose) and the
  direction of flight, seen from the side.
- **Vertical speed (VS):** your rate of climb (positive) or descent (negative).

<details>
<summary><b>How the mod works</b></summary>

The mod is one UE4SS Lua script. When the HUD of a mission appears, the mod finds the HUD's
"ALT" label and goes up the widget tree to the HUD's full-screen root panel. It builds its parts
there from standard UMG widgets: a clipping canvas, thin `Image` bars for the ticks and
`TextBlock`s for the labels. Each frame, it reads the aircraft's forward vector, changes it into a
heading and moves the marks. It changes a widget only when its position, opacity or visibility
changes.

The pitch ladder is a clipping window on the crosshair that rotates against the bank. In it, a
strip with all the pitch lines moves up and down with the pitch. Thus each frame moves one widget
and rotates one. The bank comes from the camera, so the ladder aligns with the screen.

The flight data comes from the aircraft's velocity, orientation and altitude. The G meter
measures the change of velocity along the aircraft's vertical axis. The weapon and flare status
copy the game's weapon panel (its reload bars, selection markers and counters). The launcher
counts and reload times come from the aircraft's weapon data. In the cockpit view and the
first-person view, the parts copy the offset of the panel with SPEED and ALT, so they sway with it.

When Enhanced Cockpit HUD is installed, the mod follows its visor layout for the cockpit, scales
the side columns with SPEED and ALT, and keeps a screen-fixed copy of the flight data while
looking around as the stock readouts move to the screen.

In this game, the object search of UE4SS must scan all objects in memory. Thus the mod finds the
player controller and the weapon panel once and keeps them, and does not search each frame.

</details>

## Updating

Install the new version the same way as the first time: with the launcher, or copy the files over
the old ones.

An update brings a new `config.ini`. From 1.3.0, the mod keeps your settings:

1. Each value that you change in `config.ini` (by hand, or with F7, F8 or F9) is also saved in
   `%LOCALAPPDATA%\BANDAI NAMCO Entertainment\ACE COMBAT 8\Saved\Config\FlightHUDAdditions.ini`.
   Updates do not change this file.
2. When the mod finds a new `config.ini`, it writes your values back into it. The log then shows
   `restored N of your settings from the backup`.

- Do not change the `SettingsStamp` line near the end of `config.ini`. It connects the two files.
- To go back to the default settings, delete `FlightHUDAdditions.ini` and the `SettingsStamp`
  line.
- Simple Mod Settings keeps the choices that you made in its menu.
- An update always replaces `main.lua`. If you changed it, keep a copy.

> [!NOTE]
> **Updating from 1.4.0:** **Show all weapons** now has its own switch for each view. Your
> third-person choice is kept, but the cockpit and first-person views start with it off. To use
> it there again, turn on **Show all weapons** in the **Cockpit view** or **First-person view**
> menu section, or set `CockpitAllWeapons = 1` / `FirstPersonAllWeapons = 1` in `config.ini`.

> [!IMPORTANT]
> **Updating from 1.2.0 or earlier:** these versions did not keep a backup. Thus this update
> brings the default `config.ini`. Write down your changed values before you update, then set
> them again (use F7 for positions). After that, updates keep your settings.

## Troubleshooting

1. Make sure that you are in the **third-person view**. By default, the cockpit view and the
   first-person view show nothing from this mod (see [Camera views](#camera-views)).
2. If only the pitch ladder or the heading tape is missing, press **F8** or **F9**.
3. Open `Game\Binaries\Win64\ue4ss\UE4SS.log` in a text editor. Find the lines that start with
   `[AC8Compass]`:

   | The log shows | Cause | What to do |
   |---|---|---|
   | No `[AC8Compass]` lines | UE4SS did not load the mod. | Make sure that `enabled.txt` is in `ue4ss\Mods\AC8Compass\`, or that the mod is on in ACE8 Mod Launcher. |
   | `Ready v1.5.0 ...` but no `Compass built` | The mod runs, but it did not find the flight HUD. | Start a mission and fly for some seconds. If nothing shows, a game update possibly changed the HUD. |
   | `HUD root panel not found` | The HUD layout is different from the tested version, probably because of a game update. | Report the problem. |
   | `Mod Settings integration failed: ...` | Simple Mod Settings is installed, but the connection failed. | The mod continues to work from `config.ini`. Report the problem with this line. |
   | `Error: ...` | An error occurred. | Report the problem with the error line. |

4. To report a problem, open an issue on
   [GitHub](https://github.com/09ball/ac8-flight-hud-additions/issues) or write in the Nexus
   comments. Include:
   - the `[AC8Compass]` lines from the log,
   - your game version,
   - how you installed the mod (launcher or manually).

## Credits

- Mod by **09ball**
- Pitch ladder idea: **MidnightRider00**
- Over-G/Overload warning idea: **MasterMiller84**
- Show all weapons, reload timers for unselected weapons and custom weapon names: adapted from **Beaglerush**'s modified version of this mod
- Enhanced Cockpit HUD compatibility idea: **LiquidGaga** and **FantomKnight**
- Optional settings menu: **[Simple Mod Settings](https://www.nexusmods.com/acecombat8wingsoftheve/mods/165)** (AC8ModSettings) by **neuclyd**, a separate mod on Nexus Mods
- Optional cockpit layout and look-around support: **[Enhanced Cockpit HUD](https://www.nexusmods.com/acecombat8wingsoftheve/mods/198)** (AC8EnhancedHUD) by **neuclyd**, a separate mod on Nexus Mods
- Thanks to [ACE8 Mod Launcher and Loader](https://www.nexusmods.com/acecombat8wingsoftheve/mods/64) by **NotalieNNA** for making installing and updating mods easy
- Built with [UE4SS](https://github.com/UE4SS-RE/RE-UE4SS)

## Changelog

**1.5.0**

- **Enhanced Cockpit HUD support** (optional): with
  [Enhanced Cockpit HUD](https://www.nexusmods.com/acecombat8wingsoftheve/mods/198) installed,
  the cockpit flight data sits in two groups inside the visor. Position, group spacing and
  flight row spacing are adjustable in a new **Enhanced Cockpit HUD** menu section. Thanks to
  **LiquidGaga** and **FantomKnight** for the suggestion!
- **Flight data while looking around:** when Enhanced Cockpit HUD moves SPEED / ALT to the screen
  in the cockpit or first-person view, the mod's flight data stays on screen too. Spacing and
  vertical shift for the look-around copy are adjustable, and it can be turned off.
- **Separate placements:** the over-G warning can be placed separately in the forward cockpit
  (with Enhanced Cockpit HUD) and first-person view, and the cockpit A/B box can be placed in the
  visor with Enhanced Cockpit HUD. F7 steps through them in each view.
- **Weapon display options:** show or hide salvo counts, reload timers, and the flare count.
- **Show all weapons per view:** third-person, cockpit and first-person each have their own
  switch. Cockpit and first-person start with it off.
- **Side column scale:** flight data and weapons follow the HUD scale of SPEED / ALT (for
  example Enhanced Cockpit HUD's readout size); `HudScale` sets a fixed scale instead.

<details>
<summary><b>Earlier versions</b></summary>

**1.4.0**

- All weapons at once (optional): MSL and each special weapon on its own line, with `>` on the
  selected weapon. Real names and launcher counts from the start of the mission. Reload timers
  continue while a different weapon is selected. Adapted from Beaglerush's modified version.
- New options: count on unselected weapons, hide empty weapons, count during reload
  (`RLD 0/2 3.2`).
- Custom weapon names in `config.ini`, with an on/off setting in the menu.
- The OUT warning of each weapon flashes separately.
- Reload timers reset when you restart a mission.
- Shorter menu descriptions with [ON] / [OFF].

**1.3.0**

- Your settings stay after an update: the mod keeps them in the game's save folder and writes
  them back into a new `config.ini`.
- New over-G warning below the crosshair (`OVERLOAD`, then a flashing `HIGH OVERLOAD`), suggested
  by MasterMiller84 on Nexus. Four styles, adjustable thresholds and hold times, F7 placement.
- G meter retuned (exact up to 9 G, ceiling 14 G), with all settings in a new "G meter and
  over-G" menu section.
- Menu numbers change in steps of 0.1 or less.
- The M, α and G labels are in one centred column.
- With Simple Mod Settings, F7 no longer writes the menu's heading tape and ladder settings into
  `config.ini`.

**1.2.0**

- Flight data next to SPEED and ALT: Mach, angle of attack, G meter, A/B light and vertical speed
  (m/s or ft/min).
- Weapon and flare status below ALT, with a flashing OUT warning.
- Optional in-game settings menu with Simple Mod Settings.
- Each part has its own setting for the cockpit view and the first-person view, and sways with
  the game's HUD there.
- Lines that are off leave no gap.
- New name: Flight HUD Additions, because the mod is no longer only for the third-person view.

**1.1.0**

- Pitch ladder and "W" waterline symbol around the crosshair, suggested by MidnightRider00 on
  Nexus.
- F8 shows or hides the ladder, F9 the heading tape.
- New name: Third-Person Flight HUD.

**1.0.0**

- First release.

</details>

## License

MIT. See [LICENSE](LICENSE).
