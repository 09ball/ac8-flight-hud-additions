FLIGHT HUD ADDITIONS for ACE COMBAT 8 - v1.5.0
by 09ball

Adds a heading tape, a pitch ladder, flight data, an over-G warning and weapon status
to the game's HUD. For the single-player campaign. Use mods in online modes at your own risk.


REQUIREMENTS
------------
- ACE COMBAT 8, PC (Steam)
- UE4SS for ACE COMBAT 8 (tested with v3.0.1)
- Optional, highly recommended: Simple Mod Settings (AC8ModSettings), for the in-game menu
  https://www.nexusmods.com/acecombat8wingsoftheve/mods/165
- Optional: Enhanced Cockpit HUD (AC8EnhancedHUD, tested with 0.11.0), for the cockpit
  visor layout and flight data while looking around
  https://www.nexusmods.com/acecombat8wingsoftheve/mods/198


INSTALL WITH ACE8 MOD LAUNCHER
------------------------------
1. Drag this zip onto the ACE8 Mod Launcher window.
2. Click "Play Modded".


INSTALL MANUALLY
----------------
1. Install UE4SS for ACE COMBAT 8.
2. Copy the "ue4ss" folder from this zip into:
      ACE COMBAT 8\Game\Binaries\Win64\
   Let it merge with the existing folder.
3. Make sure that this folder exists:
      ACE COMBAT 8\Game\Binaries\Win64\ue4ss\Mods\AC8Compass\
4. Start the game and start a mission. The heading tape shows above the crosshair
   (third-person view).


UPDATE
------
Install the new version the same way. From 1.3.0, the mod keeps your settings.
Updating from 1.4.0: "Show all weapons" now has its own switch for each view.
Your third-person choice is kept; the cockpit and first-person views start with
it off (turn it on in their menu sections, or with CockpitAllWeapons = 1 /
FirstPersonAllWeapons = 1 in config.ini).
Updating from 1.2.0 or earlier: write down your changed config.ini values first,
then set them again after the update.


UNINSTALL
---------
Delete the folder ue4ss\Mods\AC8Compass.
To turn the mod off but keep it, delete enabled.txt in that folder.


KEYS (during a mission)
-----------------------
F9         Show or hide the heading tape
F8         Show or hide the pitch ladder
F7         Placement mode (move the heading tape, then the over-G warning, then the
           cockpit A/B box with Enhanced Cockpit HUD, then save; the forward cockpit
           with Enhanced Cockpit HUD and the first-person view keep their own over-G
           warning position)
T/F/G/H    Placement mode: move up / left / down / right
+ / -      Placement mode: bigger / smaller
R          Placement mode: reset the part


NOTHING SHOWS?
--------------
1. Use the third-person view. By default, the cockpit view and the first-person view
   show nothing from this mod.
2. Open Game\Binaries\Win64\ue4ss\UE4SS.log and find the lines that start with
   [AC8Compass]. Include them when you report a problem.


MORE INFORMATION
----------------
All features, settings and help:
  https://github.com/09ball/ac8-flight-hud-additions
  https://www.nexusmods.com/acecombat8wingsoftheve/mods/434

Official downloads are only on these two pages. Any other copy is not from me.
This zip contains only text files: LICENSE, README.txt, and in ue4ss\Mods\AC8Compass\
the files config.ini, enabled.txt and Scripts\main.lua.

License: MIT (see LICENSE).
