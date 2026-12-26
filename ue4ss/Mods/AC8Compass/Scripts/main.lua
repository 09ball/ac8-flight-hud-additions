--[[
    Flight HUD Additions for ACE COMBAT 8 (formerly Third-Person Flight HUD)     v1.4.0
    A UE4SS Lua mod.

    Adds a sliding heading tape to the flight HUD:

                              |
         |  '  '  |  '  '  |  '  '  |  '  '  |
         SE     150     165     S      195
                             180

    and a pitch ladder around the crosshair (a horizon line and a rung every 10 degrees, tilting
    with the bank; rungs below the horizon are dashed), so you can tell where the ground is.

    - Built inside the game's own HUD widget, using the ALT readout's font, colour and shadow,
      so it looks native and hides/scales together with the rest of the HUD.
    - Read-only: it only reads the aircraft's flight data and the game's HUD, and changes nothing
      in the game itself.
    - Player placement: press F7 in flight, hold T/F/G/H to move, hold + / - to resize,
      R to reset, F7 again to save. F8 shows / hides the pitch ladder, F9 the compass.
    - Flight data by SPEED (Mach, angle of attack, G, A/B) and ALT (vertical speed), and weapon /
      flare status under ALT.
    - Settings live in config.ini next to this folder. If "Simple Mod Settings" (AC8ModSettings)
      is installed, the main switches can also be changed in-game under Mod Settings.
]]

local MOD_NAME = 'AC8Compass'
local MOD_DIR  = assert(debug.getinfo(1, 'S').source:sub(2):match('^(.*[/\\])'))
local CONFIG   = MOD_DIR .. '../config.ini'

local function log(msg) print('[' .. MOD_NAME .. '] ' .. msg .. '\n') end

-- UMG ESlateVisibility values
local VIS_COLLAPSED = 1
local VIS_HIT_TEST_INVISIBLE = 3

--------------------------------------------------------------------------------------------------
-- Configuration
--------------------------------------------------------------------------------------------------

-- Default spot: centred, just above the crosshair.
local DEFAULT_PLACEMENT = { PosX = 0, PosY = 580, Scale = 1 }

local cfg = {
    NorthOffset  = 90,    -- the game's world X axis points east; +90 makes the tape match the mini map
    Width        = 760,   -- tape width (HUD pixels)
    SpanDeg      = 100,   -- degrees visible across the tape
    PosX         = DEFAULT_PLACEMENT.PosX,
    PosY         = DEFAULT_PLACEMENT.PosY,
    Scale        = DEFAULT_PLACEMENT.Scale,
    MoveSpeed    = 150,   -- placement: HUD pixels per second while a key is held
    MoveStep     = 10,    -- placement: per-press step, only if held keys can't be detected
    LabelSize    = 22,
    CardinalSize = 30,
    HeadingSize  = 28,
    ShowHeading  = 1,
    -- Per camera view (the cockpit and first-person views have a HUD of their own, so nothing
    -- shows there by default): 1 = also show that part in that view. ...Sway = move with the
    -- game's HUD sway there, like SPEED / ALT.
    CockpitCompass = 0, CockpitLadder = 0, CockpitMach = 0, CockpitAoA = 0, CockpitGMeter = 0, CockpitOverG = 0,
    CockpitVSI = 0, CockpitAB = 0, CockpitWeapons = 0, CockpitFlares = 0, CockpitSway = 1,
    FirstPersonCompass = 0, FirstPersonLadder = 0, FirstPersonMach = 0, FirstPersonAoA = 0,
    FirstPersonGMeter = 0, FirstPersonOverG = 0, FirstPersonVSI = 0, FirstPersonAB = 0, FirstPersonWeapons = 0,
    FirstPersonFlares = 0, FirstPersonSway = 1,
    ShowCompass       = 1,   -- heading tape (F9 switches it in-game)
    ShowLadder        = 1,   -- pitch ladder around the crosshair (F8 switches it in-game)
    LadderPxPerDeg    = 12,  -- HUD pixels per degree of pitch
    LadderGap         = 70,  -- empty space each side of the crosshair
    LadderRung        = 110, -- length of each half-rung
    LadderHeight      = 420, -- height of the window the ladder shows through
    LadderOffsetY     = 0,   -- move the ladder's centre up (-) / down (+) onto the crosshair
    LadderLabelSize   = 20,
    LadderOpacity     = 0.85,
    LadderCameraRoll  = 1,   -- 1 = tilt with the camera (matches the screen), 0 = with the aircraft
    -- Side stacks: the lines on each side fill from the top, so switched-off ones leave no gap.
    FlightDataX       = -532,-- SPEED side: the numbers' RIGHT edge (SPEED box tip), from the screen centre
    FlightDataY       = 1125,-- SPEED side: top of the first line, from the top of the screen (HUD units)
    WeaponsX          = 532, -- ALT side: where the names start (ALT box tip), from the screen centre
    WeaponsY          = 1125,-- ALT side: top of the first line
    LineSpacing       = 60,  -- from one line's top to the next, both sides
    ShowMach          = 1,   -- Mach number (SPEED side, line 1)
    ShowAoA           = 1,   -- Angle of attack (SPEED side, next line)
    AoASmoothing      = 0.20,-- seconds
    AoALabel          = 1,   -- 1 = the Greek alpha, 0 = "AOA" (if the HUD font lacks alpha)
    SideLabelGap      = 140, -- "M" / alpha end this far left of the number's right edge
    SideLabelAlign    = 1,   -- 1 = M / alpha / G centred on one column, 0 = right-aligned
    CueInfoX          = 162, -- weapon/flare status starts this far right of the name's start
    ShowGMeter        = 1,   -- G meter (SPEED side, next line; scaled)
    GMeterSize        = 36,  -- text size of the SPEED side lines and A/B
    GMeterSmoothing   = 0.30,-- seconds
    GMeterScale       = 0.18, -- scales the manoeuvring part only; 1 = the game's raw G
    GMeterCurve       = 1,   -- 1 = soft limit below, 0 = none
    GMeterKnee        = 9,   -- exact up to here...
    GMeterMax         = 14,  -- ...then bends toward this, never past it
    GMeterKneeNeg     = -1,  -- the same for negative G
    GMeterMin         = -3,
    ShowOverG         = 1,   -- "OVERLOAD 9G" under the crosshair at high G
    OverGStyle        = 3,   -- 0 steady, 1 flashing, 2 steady then flashing, 3 like 2 + "HIGH OVERLOAD"
    OverGThreshold    = 9,   -- from this G (on the approximate G meter)...
    OverGHoldSeconds  = 1,   -- ...held for this long (0 = straight away)
    OverGSevere       = 11,  -- the flashing (2) / HIGH OVERLOAD (3) stage from this G...
    OverGSevereHoldSeconds = 0, -- ...held for this long
    OverGPosX         = 0,   -- its centre, from the screen centre (HUD units; F7 twice to place it)
    OverGPosY         = 1480,-- its centre, from the top of the screen (HUD units; 740 px at 1080p)
    OverGScale        = 1,   -- size multiplier (F7 placement, + / -)
    OverGSize         = 40,  -- text size
    OverGFlashRate    = 3,   -- flashes per second (0 = steady)
    ShowThrottle      = 1,   -- Boxed "A/B" above the SPEED label while on afterburner
    ShowVSI           = 1,   -- Vertical speed (m/s) above the ALT label
    VSIPosX           = 532, -- where "VS" starts (ALT box tip), from the screen centre (HUD units)
    VSIPosY           = 930, -- its top, from the top of the screen (HUD units)
    VSIUnits          = 0,   -- 0 = metres per second, 1 = feet per minute
    VSIValueX         = 190, -- where the number ends, right of VSIPosX (m/s)
    VSIValueXFeet     = 270, -- the same for ft/min (longer numbers)
    VSISmoothing      = 0.30,-- seconds
    AfterburnerOnDelay  = 2.7, -- cockpit / first-person: seconds of accelerate before A/B lights
    AfterburnerOffDelay = 1.5, -- and seconds after letting go before it goes out
    ThrottlePosX      = -532,-- its RIGHT edge (SPEED box tip), from the screen centre (HUD units)
    ThrottlePosY      = 922, -- its top, from the top of the screen (HUD units): above SPEED
    ThrottleBoxWidth  = 100,
    ThrottleBoxHeight = 56,
    ThrottleBoxLine   = 3,   -- outline thickness
    ShowWeaponCue     = 1,   -- MSL RDY 2/2 / RLD 3.2 (ALT side, line 1)
    ShowAllWeapons    = 0,   -- 1 = MSL, SP1 and SP2 on their own lines, the selected one marked ">"
    CueMarkerWidth    = 40,  -- with ShowAllWeapons, the names move this far right to make room for ">"
    ReloadCount       = 0,   -- 1 = keep the count while reloading (RLD 0/2 3.2), 0 = RLD 3.2
    UnselectedCount   = 1,   -- with ShowAllWeapons: 1 = count on every line, 0 = only the selected one
    HideEmptyWeapons  = 0,   -- with ShowAllWeapons: 1 = an empty weapon's line goes when not selected
    CustomWeaponNames = 1,   -- 1 = use the labels from [WeaponNames], 0 = the game's names
    WeaponCueSize     = 36,  -- text size of the ALT side lines
    ShowFlareCue      = 1,   -- FLR RDY 2/2 / RLD 12.4 (ALT side, next line)
    FlashRate         = 3,   -- warning flashes per second (FLR OUT)
    FlashSeconds      = 3,   -- how long it flashes before staying on; 0 = never flash
    ShowWaterline     = 1,   -- the fixed "W" marking where the nose points
    WaterlineOffsetY  = 0,   -- move it below (+) / above (-) the ladder's centre (the crosshair)
    UpdateMs     = 16,
}

--------------------------------------------------------------------------------------------------
-- Settings that survive updates
--
-- An update (by hand or with ACE8 Mod Launcher, which replaces the whole mod folder) brings a fresh
-- config.ini. So every value that differs from the defaults is also kept in a small backup file in
-- the game's own save folder, which updates never touch. The two are tied together by a stamp
-- (SettingsStamp in both files):
--   same stamp      -> this is the player's own config.ini: it counts (also for values set back
--                      to their default), and the backup is refreshed from it.
--   different stamp -> a fresh config.ini (it ships with 0): the backup's values are applied and
--                      written into it, so config.ini shows the player's settings again.
--------------------------------------------------------------------------------------------------

local DEFAULTS = {}
for k, v in pairs(cfg) do DEFAULTS[k] = v end

local BACKUP = nil
do
    local appData = os.getenv('LOCALAPPDATA')
    if appData then
        BACKUP = appData .. '\\BANDAI NAMCO Entertainment\\ACE COMBAT 8\\Saved\\Config\\FlightHUDAdditions.ini'
    end
end

local fileValues = {}   -- what config.ini says (not the Mod Settings menu): the base for the backup
local stamp = 0

-- Custom weapon labels from the [WeaponNames] section (in-game code -> label, e.g. QAAM -> 9M).
-- Kept in the backup like the other settings.
local weaponNames = {}
local function displayWeaponName(raw)
    if not raw or raw == '' or cfg.CustomWeaponNames == 0 then return raw end
    return weaponNames[raw:upper()] or raw
end

-- Reads config.ini or the backup: the settings (from anywhere but [WeaponNames]), the stamp, the
-- lines it couldn't use, and the [WeaponNames] entries.
local function readIni(path)
    local f = path and io.open(path, 'r')
    if not f then return nil end
    local text = f:read('*a'):gsub('^\239\187\191', '')   -- strip a UTF-8 BOM if present
    f:close()
    local values, fileStamp, unknown, names = {}, 0, {}, {}
    local section = 'general'
    for raw in text:gmatch('[^\r\n]+') do
        local line = raw:match('^%s*(.-)%s*$')
        local sec = line:match('^%[%s*(.-)%s*%]$')
        if sec then
            section = sec:lower()
        elseif line ~= '' and not line:match('^[#;]') then
            local key, value = line:match('^(%w+)%s*=%s*(%-?[%d%.]+)$')
            if key == 'SettingsStamp' then
                fileStamp = tonumber(value) or 0
            elseif key and cfg[key] ~= nil and tonumber(value) then
                values[key] = tonumber(value)
            elseif section == 'weaponnames' then
                local code, label = line:match('^([%w_%-]+)%s*=%s*(.-)$')
                label = label and label:gsub('%s*;.*$', '')
                if code and label ~= '' then names[code:upper()] = label else unknown[#unknown + 1] = line end
            else
                unknown[#unknown + 1] = line
            end
        end
    end
    return values, fileStamp, unknown, names
end

local function formatNumber(v)
    if v == math.floor(v) then return string.format('%d', v) end
    return (string.format('%.4f', v):gsub('0+$', ''):gsub('%.$', ''))
end

-- Sets "Key = value" lines in config.ini, keeping every other line and comment as is; keys that
-- aren't there yet are added at the end of the settings, before any [WeaponNames] section.
-- names (optional): [WeaponNames] entries to set the same way, added to that section (which is
-- created at the end if it's missing).
local function writeConfigValues(values, order, names)
    local text = ''
    local f = io.open(CONFIG, 'r')
    if f then text = f:read('*a'); f:close() end

    local lines, written, namesWritten = {}, {}, {}
    local section, generalEnd, namesEnd = 'general', nil, nil
    for line in (text .. '\n'):gmatch('([^\n]*)\n') do
        line = line:gsub('\r$', '')
        local sec = line:match('^%s*%[%s*(.-)%s*%]%s*$')
        if sec then
            local nextSection = sec:lower()
            if nextSection ~= 'general' and not generalEnd then generalEnd = #lines end
            if section == 'weaponnames' then namesEnd = #lines end
            section = nextSection
        else
            local key = line:match('^%s*(%w+)%s*=')
            local code = line:match('^%s*([%w_%-]+)%s*=')
            if key and values[key] then
                line = key .. ' = ' .. values[key]
                written[key] = true
            elseif section == 'weaponnames' and names and code and names[code:upper()] then
                line = code .. ' = ' .. names[code:upper()]
                namesWritten[code:upper()] = true
            end
        end
        lines[#lines + 1] = line
    end
    while #lines > 0 and lines[#lines] == '' do lines[#lines] = nil end
    if section == 'weaponnames' then namesEnd = #lines end
    -- Inserting at a section's end goes before the blank lines that close it.
    local function sectionEnd(i)
        while i > 0 and lines[i] == '' do i = i - 1 end
        return i
    end

    if names then   -- first, as it's further down than the settings
        local missing = {}
        for code, label in pairs(names) do
            if not namesWritten[code] then missing[#missing + 1] = code .. ' = ' .. label end
        end
        table.sort(missing)
        if #missing > 0 and namesEnd then
            local at = sectionEnd(namesEnd)
            for i, l in ipairs(missing) do table.insert(lines, at + i, l) end
        elseif #missing > 0 then
            lines[#lines + 1] = ''
            lines[#lines + 1] = '[WeaponNames]'
            for _, l in ipairs(missing) do lines[#lines + 1] = l end
        end
    end
    local at = generalEnd and sectionEnd(generalEnd) or #lines
    for _, key in ipairs(order) do
        if values[key] and not written[key] then
            at = at + 1
            table.insert(lines, at, key .. ' = ' .. values[key])
        end
    end

    local out = io.open(CONFIG, 'w')
    if not out then log('Could not write config.ini'); return false end
    out:write(table.concat(lines, '\n'), '\n')   -- text mode: Windows adds the \r itself
    out:close()
    return true
end

-- Writes the backup: the stamp and every config.ini value that differs from the default.
local function writeBackup()
    if not BACKUP then return end
    local keys = {}
    for k, v in pairs(fileValues) do
        if DEFAULTS[k] ~= nil and v ~= DEFAULTS[k] then keys[#keys + 1] = k end
    end
    table.sort(keys)
    local out = io.open(BACKUP, 'w')
    if not out then log('Could not write the settings backup: ' .. BACKUP); return end
    out:write('; Flight HUD Additions (AC8Compass): your settings, kept here so mod updates don\'t\n')
    out:write('; reset them. Written by the mod; edit config.ini instead. Delete this file to go\n')
    out:write('; back to the defaults the next time config.ini is replaced.\n')
    out:write('SettingsStamp = ', formatNumber(stamp), '\n')
    for _, k in ipairs(keys) do out:write(k, ' = ', formatNumber(fileValues[k]), '\n') end
    local codes = {}
    for code in pairs(weaponNames) do codes[#codes + 1] = code end
    if #codes > 0 then
        table.sort(codes)
        out:write('[WeaponNames]\n')
        for _, code in ipairs(codes) do out:write(code, ' = ', weaponNames[code], '\n') end
    end
    out:close()
end

local function loadConfig()
    local values, iniStamp, unknown, names = readIni(CONFIG)
    if not values then log('config.ini not found, using defaults'); values, iniStamp, unknown, names = {}, 0, {}, {} end
    for _, line in ipairs(unknown) do log('Ignoring unknown config line: ' .. line) end
    local saved, savedStamp, _, savedNames = readIni(BACKUP)

    for k, v in pairs(values) do fileValues[k] = v end
    for code, label in pairs(names) do weaponNames[code] = label end
    if saved and savedStamp ~= 0 and savedStamp == iniStamp then
        stamp = iniStamp                       -- the player's own config.ini: it counts
    else
        stamp = (saved and savedStamp ~= 0) and savedStamp or (os.time() % 1000000000)
        local restore, order = { SettingsStamp = formatNumber(stamp) }, { 'SettingsStamp' }
        local count = 0
        for k, v in pairs(saved or {}) do
            fileValues[k] = v
            restore[k], order[#order + 1] = formatNumber(v), k
            count = count + 1
        end
        local restoreNames = nil
        for code, label in pairs(savedNames or {}) do
            if weaponNames[code] ~= label then
                restoreNames = restoreNames or {}
                weaponNames[code], restoreNames[code] = label, label
                count = count + 1
            end
        end
        writeConfigValues(restore, order, restoreNames)
        if count > 0 then log(string.format('New config.ini: restored %d of your settings from the backup', count)) end
    end
    for k, v in pairs(fileValues) do cfg[k] = v end
    writeBackup()
end

-- What's on screen right now. F8 / F9 switch these; settings (config.ini or the Mod Settings
-- menu) set them. With Mod Settings connected, F8 / F9 only last for the session, because the
-- menu owns the saved choice.
local live = { compass = true, ladder = true }
local function syncLive()
    live.compass, live.ladder = cfg.ShowCompass ~= 0, cfg.ShowLadder ~= 0
end

-- The optional Mod Settings menu (see the end of this file). Connected = its saved values have
-- been delivered, so it, not config.ini, owns the settings it shows.
local settingsHandle = nil
local function settingsConnected()
    if not settingsHandle then return false end
    local ok, state = pcall(settingsHandle.status)
    return ok and state == 'ready'
end

-- Writes the compass's PosX / PosY / Scale and the over-G warning's (F7) and ShowCompass / ShowLadder (F8 / F9) into config.ini, keeping
-- every other line and comment, and refreshes the backup. With Mod Settings connected the menu owns
-- ShowCompass / ShowLadder, so only the placement is written.
local function saveSettings()
    cfg.PosX  = math.floor(cfg.PosX + 0.5)
    cfg.PosY  = math.floor(cfg.PosY + 0.5)
    cfg.Scale = math.floor(cfg.Scale * 100 + 0.5) / 100
    cfg.OverGPosX  = math.floor(cfg.OverGPosX + 0.5)
    cfg.OverGPosY  = math.floor(cfg.OverGPosY + 0.5)
    cfg.OverGScale = math.floor(cfg.OverGScale * 100 + 0.5) / 100
    local order = { 'PosX', 'PosY', 'Scale', 'OverGPosX', 'OverGPosY', 'OverGScale' }
    if not settingsConnected() then
        order[#order + 1], order[#order + 2] = 'ShowCompass', 'ShowLadder'
    end
    local values = {}
    for _, k in ipairs(order) do
        local v = cfg[k]
        if k == 'ShowCompass' or k == 'ShowLadder' then v = (v ~= 0) and 1 or 0 end
        fileValues[k] = v
        values[k] = k == 'Scale' and string.format('%.2f', v) or formatNumber(v)
    end
    if writeConfigValues(values, order) then
        writeBackup()
        log(string.format('Settings saved: PosX=%d PosY=%d Scale=%.2f, over-G at %d,%d x%.2f',
            cfg.PosX, cfg.PosY, cfg.Scale, cfg.OverGPosX, cfg.OverGPosY, cfg.OverGScale))
    end
end

loadConfig()
syncLive()

--------------------------------------------------------------------------------------------------
-- Helpers
--------------------------------------------------------------------------------------------------

local function valid(obj)
    local ok, result = pcall(function() return obj and obj:IsValid() end)
    return ok and result
end

-- Runs fn and returns its result, or nil if it raised an error.
local function try(fn)
    local ok, result = pcall(fn)
    if ok then return result end
end

local function findClass(path)
    return assert(StaticFindObject(path), 'class not found: ' .. path)
end

-- Frame counter; also used to rate-limit expensive searches.
local frame = 0

--------------------------------------------------------------------------------------------------
-- Player aircraft
--
-- FindAllOf has to walk every object in memory on this game, so the player controller is found
-- once and reused, and searched for again (at most once a second) only after it's gone.
--------------------------------------------------------------------------------------------------

local player = { controller = nil, lastSearch = -1000, pawnAddress = nil, pawnIsPlane = false }

-- Returns the player's pawn and whether it's an aircraft (not a menu or cutscene pawn).
local function getPlayerPlane()
    if not valid(player.controller) then
        player.controller = nil
        if frame - player.lastSearch < 60 then return nil end
        player.lastSearch = frame
        for _, pc in ipairs(FindAllOf('PlayerController') or {}) do
            if valid(pc) and not pc:GetFullName():find('Default__', 1, true) then
                player.controller = pc
                break
            end
        end
        if not player.controller then return nil end
    end

    local pawn = try(function() return player.controller.Pawn end)
    if not valid(pawn) then return nil end

    local address = pawn:GetAddress()
    if address ~= player.pawnAddress then
        player.pawnAddress = address
        player.pawnIsPlane = pawn:GetFullName():find('PlayerPlane', 1, true) ~= nil
    end
    return pawn, player.pawnIsPlane
end

--------------------------------------------------------------------------------------------------
-- Camera view
--
-- The aircraft's LiveCameraViewComponent holds its three flight cameras (third-person, cockpit and
-- first-person "HUD only"); the active one has bIsActive set. The cockpit and first-person views
-- have a compass of their own, so the tape is only shown where it's missing.
--------------------------------------------------------------------------------------------------

local camera = { view = nil, pawnAddress = nil, lastSearch = -1000 }

local function findCameraView(pawn)
    local class = StaticFindObject('/Script/Live.LiveCameraViewComponent')
    local view = valid(class) and try(function() return pawn:GetComponentByClass(class) end)
    if valid(view) then return view end
    -- Fallback: search all of them once and match the owner.
    local address = pawn:GetAddress()
    for _, v in ipairs(FindAllOf('LiveCameraViewComponent') or {}) do
        local owner = try(function() return v:GetOwner() end)
        if valid(v) and valid(owner) and owner:GetAddress() == address then return v end
    end
end

-- 'ThirdPerson', 'Cockpit', 'FirstPerson', or nil if it can't be told.
local function getCameraMode(pawn)
    if camera.pawnAddress ~= player.pawnAddress or not valid(camera.view) then
        if camera.pawnAddress == player.pawnAddress and frame - camera.lastSearch < 120 then return nil end
        camera.pawnAddress, camera.lastSearch = player.pawnAddress, frame
        camera.view = findCameraView(pawn)
        if not valid(camera.view) then return nil end
    end
    local view = camera.view
    local function active(field)
        return try(function()
            local cam = view[field]
            return cam:IsValid() and cam.bIsActive
        end)
    end
    if active('CachedCockpitCamera') then return 'Cockpit' end
    if active('CachedFirstPersonCamera') then return 'FirstPerson' end
    if active('CachedThirdPersonCamera') then return 'ThirdPerson' end
end

-- Each part of the HUD has its own switch for the cockpit and the first-person view:
-- Cockpit<Name> / FirstPerson<Name> in config.ini (e.g. CockpitMach). The third-person view (and
-- any view that can't be told) shows everything that's switched on. ui key -> setting name.
local VIEW_ITEMS = {
    { key = 'compass', name = 'Compass', label = 'Compass' },
    { key = 'ladder', name = 'Ladder', label = 'Pitch ladder and W' },
    { key = 'mach', name = 'Mach', label = 'Mach number' },
    { key = 'aoa', name = 'AoA', label = 'Angle of attack' },
    { key = 'gmeter', name = 'GMeter', label = 'G meter' },
    { key = 'overg', name = 'OverG', label = 'Over-G warning' },
    { key = 'vsi', name = 'VSI', label = 'Vertical speed' },
    { key = 'throttle', name = 'AB', label = 'Afterburner (A/B)' },
    { key = 'cue', name = 'Weapons', label = 'Weapon status' },
    { key = 'flare', name = 'Flares', label = 'Flare status' },
}
local VIEW_PREFIX = { Cockpit = 'Cockpit', FirstPerson = 'FirstPerson' }

local function shownInView(item, mode)
    local prefix = VIEW_PREFIX[mode]
    return not prefix or cfg[prefix .. item.name] ~= 0
end

-- Compass heading of the aircraft's nose, 0-360 (0 = north, 90 = east).
-- Unreal yaw is 0 along +X and grows clockwise seen from above, like a compass.
local function getHeading(pawn)
    local f = pawn:GetActorForwardVector()
    return (math.deg(math.atan(f.Y, f.X)) + cfg.NorthOffset) % 360
end

-- Nose pitch (degrees, + = up) and the bank the ladder should tilt by (degrees, + = right wing
-- down). The bank comes from the camera when it can be read, because the ladder has to line up
-- with what's on screen; otherwise from the aircraft.
local cameraRollWorks = nil   -- nil until the first try, then true / false
local function getAttitude(pawn)
    local f = pawn:GetActorForwardVector()
    local pitch = math.deg(math.asin(math.max(-1, math.min(1, f.Z))))

    local roll
    if cfg.LadderCameraRoll ~= 0 and cameraRollWorks ~= false then
        roll = try(function()
            return player.controller.PlayerCameraManager:GetCameraRotation().Roll
        end)
        if cameraRollWorks == nil then
            cameraRollWorks = type(roll) == 'number'
            log('Ladder bank from ' .. (cameraRollWorks and 'camera' or 'aircraft'))
        end
    end
    if type(roll) ~= 'number' then
        roll = try(function() return pawn:K2_GetActorRotation().Roll end) or 0
    end
    return pitch, roll
end

--------------------------------------------------------------------------------------------------
-- Tape layout (in HUD pixels, inside the compass box)
--------------------------------------------------------------------------------------------------

local WIDTH          = cfg.Width
local HALF_SPAN      = cfg.SpanDeg / 2
local PX_PER_DEGREE  = WIDTH / cfg.SpanDeg
local Y_POINTER      = 0
local Y_TICK         = 24
local Y_LABEL        = 44
local Y_HEADING      = Y_LABEL + cfg.CardinalSize + 10
local HEIGHT         = Y_HEADING + cfg.HeadingSize + 12
local CARDINALS      = { [0] = 'N', [45] = 'NE', [90] = 'E', [135] = 'SE',
                         [180] = 'S', [225] = 'SW', [270] = 'W', [315] = 'NW' }
local PLACEMENT_HELP = 'COMPASS PLACEMENT   T/F/G/H: move   + / -: size   R: reset   F7: save'

--------------------------------------------------------------------------------------------------
-- Building the tape inside the game's HUD
--------------------------------------------------------------------------------------------------

local ui = {}            -- box, boxSlot, anchor, marks, heading, hint, hintSlot, visible, ...
local style = {}         -- font / colour / shadow copied from the HUD's ALT label
local builds, lastBuildAttempt = 0, -1000

-- The "ALT" label of the flight HUD: used as the style reference and to find the HUD's root panel.
local function findAltitudeLabel()
    for _, tb in ipairs(FindAllOf('TextBlock') or {}) do
        if valid(tb) and try(function() return tb:GetFName():ToString() end) == 'AltitudeText' then
            local name = tb:GetFullName()
            if name:find('WBP_ChroniclePersistent', 1, true) and not name:find('Default__', 1, true) then
                return tb
            end
        end
    end
end

-- The topmost CanvasPanel above the label in the same HUD widget: the HUD's full-screen root.
local function findHudRoot(label)
    local root, widget = nil, label
    for _ = 1, 12 do
        local slot = try(function() return widget.Slot end)
        if not valid(slot) then break end
        local parent = try(function() return slot.Parent end)
        if not valid(parent) then break end
        if try(function() return parent:GetClass():GetFName():ToString() end) == 'CanvasPanel' then
            root = parent
        end
        widget = parent
    end
    return root
end

local function copyStyle(label)
    style.font = label.Font
    style.color = { R = 0.08, G = 1, B = 0.05, A = 1 }   -- HUD green, if the label can't be read
    pcall(function()
        local c = label.ColorAndOpacity.SpecifiedColor
        style.color = { R = c.R, G = c.G, B = c.B, A = c.A }
    end)
    pcall(function()
        local s = label.ShadowOffset
        style.shadowOffset = { X = s.X, Y = s.Y }
    end)
    pcall(function()
        local s = label.ShadowColorAndOpacity
        style.shadowColor = { R = s.R, G = s.G, B = s.B, A = s.A }
    end)
end

local function applyStyle(text, size)
    pcall(function() text:SetFont(style.font) end)
    pcall(function() local f = text.Font; f.Size = size; text:SetFont(f) end)
    pcall(function() text:SetColorAndOpacity({ SpecifiedColor = style.color, ColorUseRule = 0 }) end)
    if style.shadowOffset then pcall(function() text:SetShadowOffset(style.shadowOffset) end) end
    if style.shadowColor then pcall(function() text:SetShadowColorAndOpacity(style.shadowColor) end) end
end

-- Anchors a canvas slot to the top centre of its panel; the slot's position is its top centre.
local function anchorTopCentre(slot)
    pcall(function() slot:SetAnchors({ Minimum = { X = 0.5, Y = 0 }, Maximum = { X = 0.5, Y = 0 } }) end)
    pcall(function() slot:SetAlignment({ X = 0.5, Y = 0 }) end)
end

-- Anchors a canvas slot to the top centre of its panel, but the slot's position is its top-LEFT
-- corner (alignX 0, a left-aligned column) or its top-RIGHT corner (alignX 1, right-aligned).
local function anchorTopEdge(slot, alignX)
    pcall(function() slot:SetAnchors({ Minimum = { X = 0.5, Y = 0 }, Maximum = { X = 0.5, Y = 0 } }) end)
    pcall(function() slot:SetAlignment({ X = alignX, Y = 0 }) end)
end

-- The pitch ladder. A clipping window centred on the crosshair rotates with the bank; inside it a
-- strip holding every rung (-80..80) slides up and down with the pitch, so each frame only moves
-- one widget and turns one.
local LADDER_WIDTH = 2 * (cfg.LadderGap + cfg.LadderRung + 60)

local function buildLadder(root, newWidget)
    local k, gap, rung = cfg.LadderPxPerDeg, cfg.LadderGap, cfg.LadderRung

    local window = newWidget('/Script/UMG.CanvasPanel', 'AC8LadderWindow')
    local windowSlot = root:AddChildToCanvas(window)
    pcall(function() windowSlot:SetAnchors({ Minimum = { X = 0.5, Y = 0.5 }, Maximum = { X = 0.5, Y = 0.5 } }) end)
    pcall(function() windowSlot:SetAlignment({ X = 0.5, Y = 0.5 }) end)
    pcall(function() windowSlot:SetAutoSize(false) end)
    pcall(function() windowSlot:SetSize({ X = LADDER_WIDTH, Y = cfg.LadderHeight }) end)
    pcall(function() windowSlot:SetPosition({ X = 0, Y = cfg.LadderOffsetY }) end)
    pcall(function() window:SetClipping(1) end)                       -- ClipToBounds
    pcall(function() window:SetVisibility(VIS_HIT_TEST_INVISIBLE) end)
    pcall(function() window:SetRenderTransformPivot({ X = 0.5, Y = 0.5 }) end)
    pcall(function() window:SetRenderOpacity(cfg.LadderOpacity) end)

    -- The strip is as tall as the whole ladder, and every rung is placed around its centre. (It has
    -- to be full size: the game skips drawing a panel whose own box is outside the window, along
    -- with everything in it.)
    local strip = newWidget('/Script/UMG.CanvasPanel', 'AC8LadderStrip')
    local stripSlot = window:AddChildToCanvas(strip)
    pcall(function() stripSlot:SetAnchors({ Minimum = { X = 0.5, Y = 0.5 }, Maximum = { X = 0.5, Y = 0.5 } }) end)
    pcall(function() stripSlot:SetAlignment({ X = 0.5, Y = 0.5 }) end)
    pcall(function() stripSlot:SetAutoSize(false) end)
    pcall(function() stripSlot:SetSize({ X = LADDER_WIDTH, Y = 2 * (90 * k + cfg.LadderHeight) }) end)

    local CENTRE = { Minimum = { X = 0.5, Y = 0.5 }, Maximum = { X = 0.5, Y = 0.5 } }
    local count = 0
    local function bar(w, h, x, y, alignY)
        count = count + 1
        local image = newWidget('/Script/UMG.Image', 'AC8LBar' .. count)
        pcall(function() image:SetColorAndOpacity(style.color) end)
        local slot = strip:AddChildToCanvas(image)
        pcall(function() slot:SetAnchors(CENTRE) end)
        pcall(function() slot:SetAutoSize(false) end)
        pcall(function() slot:SetSize({ X = w, Y = h }) end)
        pcall(function() slot:SetAlignment({ X = 0.5, Y = alignY or 0.5 }) end)
        pcall(function() slot:SetPosition({ X = x, Y = y }) end)
    end
    local function label(text, x, y)
        count = count + 1
        local tb = newWidget('/Script/UMG.TextBlock', 'AC8LText' .. count)
        tb:SetText(FText(text))
        applyStyle(tb, cfg.LadderLabelSize)
        local slot = strip:AddChildToCanvas(tb)
        pcall(function() slot:SetAnchors(CENTRE) end)
        pcall(function() slot:SetAutoSize(true) end)
        pcall(function() slot:SetAlignment({ X = 0.5, Y = 0.5 }) end)
        pcall(function() slot:SetPosition({ X = x, Y = y }) end)
    end

    for p = -80, 80, 10 do
        local y = -p * k
        for _, side in ipairs({ -1, 1 }) do
            if p == 0 then
                -- Horizon: longer and thicker than the rungs.
                local len = rung + 50
                bar(len, 4, side * (gap + len / 2), y)
            else
                if p > 0 then
                    bar(rung, 3, side * (gap + rung / 2), y)
                else
                    -- Below the horizon: dashed.
                    local dash = rung / 5
                    for i = 0, 2 do bar(dash, 3, side * (gap + dash / 2 + i * 2 * dash), y) end
                end
                -- Tick at the outer end (next to the number), pointing toward the horizon.
                bar(3, 12, side * (gap + rung - 1), y, p > 0 and 0 or 1)
                label(tostring(math.abs(p)), side * (gap + rung + 30), y)
            end
        end
    end

    -- Waterline "W": marks where the nose points. Fixed (it doesn't tilt); the ladder moves around it.
    --   ____    /\    ____
    --       \  /  \  /
    --        \/    \/
    if cfg.ShowWaterline ~= 0 then pcall(function()
        local w = newWidget('/Script/UMG.CanvasPanel', 'AC8Waterline')
        local wSlot = root:AddChildToCanvas(w)
        pcall(function() wSlot:SetAnchors(CENTRE) end)
        pcall(function() wSlot:SetAlignment({ X = 0.5, Y = 0.5 }) end)
        pcall(function() wSlot:SetAutoSize(false) end)
        pcall(function() wSlot:SetSize({ X = 160, Y = 60 }) end)
        pcall(function() wSlot:SetPosition({ X = 0, Y = cfg.LadderOffsetY + cfg.WaterlineOffsetY }) end)
        pcall(function() w:SetVisibility(VIS_HIT_TEST_INVISIBLE) end)

        local dx, dy, arm, thick = 14, 16, 28, 3
        local points = { { -2 * dx - arm, 0 }, { -2 * dx, 0 }, { -dx, dy }, { 0, 0 },
                         { dx, dy }, { 2 * dx, 0 }, { 2 * dx + arm, 0 } }

        -- A thick-line piece: w x h, centred on (x, y) (W coordinates), turned by angle degrees.
        local function piece(wd, ht, x, y, angle)
            count = count + 1
            local image = newWidget('/Script/UMG.Image', 'AC8LBar' .. count)
            pcall(function() image:SetColorAndOpacity(style.color) end)
            local slot = w:AddChildToCanvas(image)
            pcall(function() slot:SetAnchors(CENTRE) end)
            pcall(function() slot:SetAutoSize(false) end)
            pcall(function() slot:SetSize({ X = wd, Y = ht }) end)
            pcall(function() slot:SetAlignment({ X = 0.5, Y = 0.5 }) end)
            pcall(function() slot:SetPosition({ X = x, Y = y - dy / 2 }) end)
            if angle ~= 0 then pcall(function() image:SetRenderTransformAngle(angle) end) end
        end

        local angles = {}
        for i = 1, #points - 1 do
            local a, b = points[i], points[i + 1]
            local len = math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
            angles[i] = math.deg(math.atan(b[2] - a[2], b[1] - a[1]))
            piece(len, thick, (a[1] + b[1]) / 2, (a[2] + b[2]) / 2, angles[i])
        end
        -- Fill each corner with a small square turned halfway between its two lines, so the
        -- joints are closed without the line ends sticking out past them.
        for i = 2, #points - 1 do
            piece(thick, thick, points[i][1], points[i][2], (angles[i - 1] + angles[i]) / 2)
        end
        pcall(function() w:SetRenderOpacity(cfg.LadderOpacity) end)
        ui.waterline = w
    end) end

    ui.ladder, ui.ladderSlot, ui.ladderStripSlot = window, windowSlot, stripSlot
    ui.ladderPitch, ui.ladderRoll = nil, nil
    log(string.format('Pitch ladder built (%d widgets)', count))
end

local function buildTape()
    if frame - lastBuildAttempt < 120 then return false end   -- search the HUD at most every ~2 s
    lastBuildAttempt = frame

    local label = findAltitudeLabel()
    if not label then return false end
    local root = findHudRoot(label)
    if not root then log('HUD root panel not found'); return false end

    builds = builds + 1
    local outer = root:GetOuter()
    copyStyle(label)

    local function newWidget(classPath, name)
        return StaticConstructObject(findClass(classPath), outer, FName(name .. '_' .. builds))
    end

    -- The box holding the tape. It clips its contents, so marks slide in and out at the edges.
    local box = newWidget('/Script/UMG.CanvasPanel', 'AC8CompassBox')
    local boxSlot = root:AddChildToCanvas(box)
    anchorTopCentre(boxSlot)
    pcall(function() boxSlot:SetAutoSize(false) end)
    pcall(function() boxSlot:SetSize({ X = WIDTH, Y = HEIGHT }) end)
    pcall(function() box:SetClipping(1) end)                          -- ClipToBounds
    pcall(function() box:SetVisibility(VIS_HIT_TEST_INVISIBLE) end)
    pcall(function() box:SetRenderTransformPivot({ X = 0.5, Y = 0 }) end)  -- scale from top centre

    local function addText(name, size, x, y)
        local text = newWidget('/Script/UMG.TextBlock', name)
        text:SetText(FText(''))
        applyStyle(text, size)
        local slot = box:AddChildToCanvas(text)
        pcall(function() slot:SetAutoSize(true) end)
        pcall(function() slot:SetAlignment({ X = 0.5, Y = 0 }) end)
        pcall(function() slot:SetPosition({ X = x, Y = y }) end)
        return text, slot
    end

    local function addBar(name, w, h, x, y)
        local image = newWidget('/Script/UMG.Image', name)   -- an Image with no texture is a solid box
        pcall(function() image:SetColorAndOpacity(style.color) end)
        local slot = box:AddChildToCanvas(image)
        pcall(function() slot:SetAutoSize(false) end)
        pcall(function() slot:SetSize({ X = w, Y = h }) end)
        pcall(function() slot:SetAlignment({ X = 0.5, Y = 0 }) end)
        pcall(function() slot:SetPosition({ X = x, Y = y }) end)
        return image, slot
    end

    -- A tick every 5 degrees; every 15 degrees a longer tick with a number or direction letter.
    ui.marks = {}
    for deg = 0, 355, 5 do
        local major = deg % 15 == 0 or CARDINALS[deg] ~= nil
        local mark = { deg = deg }
        mark.barY = Y_TICK + (major and 0 or 3)
        mark.bar, mark.barSlot = addBar('AC8CTick' .. deg, major and 3 or 2, major and 14 or 8, -100, mark.barY)
        pcall(function() mark.bar:SetVisibility(VIS_COLLAPSED) end)
        if major then
            local cardinal = CARDINALS[deg]
            mark.labelY = cardinal and Y_LABEL - 4 or Y_LABEL
            mark.label, mark.labelSlot = addText('AC8CLabel' .. deg,
                cardinal and cfg.CardinalSize or cfg.LabelSize, -100, mark.labelY)
            mark.label:SetText(FText(cardinal or tostring(deg)))
            pcall(function() mark.label:SetVisibility(VIS_COLLAPSED) end)
        end
        ui.marks[#ui.marks + 1] = mark
    end

    -- Centre pointer, and the current heading underneath.
    addBar('AC8CPointer', 4, Y_TICK + 16 - Y_POINTER, WIDTH / 2, Y_POINTER)
    ui.heading = nil
    if cfg.ShowHeading ~= 0 then
        ui.heading = addText('AC8CHeading', cfg.HeadingSize, WIDTH / 2, Y_HEADING)
    end

    -- Placement-mode help line. Lives outside the box so it isn't clipped; hidden until F7.
    pcall(function()
        local hint = newWidget('/Script/UMG.TextBlock', 'AC8CHint')
        hint:SetText(FText(PLACEMENT_HELP))
        applyStyle(hint, 18)
        local slot = root:AddChildToCanvas(hint)
        anchorTopCentre(slot)
        pcall(function() slot:SetAutoSize(true) end)
        hint:SetVisibility(VIS_COLLAPSED)
        ui.hint, ui.hintSlot, ui.hintText = hint, slot, PLACEMENT_HELP
    end)

    -- A readout row in fixed columns, so labels and words stay put while the numbers change.
    -- The row is an empty (0 x 0) panel at (x, y); each column is a text placed relative to it:
    -- cols[i] = { x = offset, align = 0 (text starts there) or 1 (text ends there) }.
    -- Showing, hiding and flashing act on the panel, so on the whole row at once.
    local function newRow(name, x, y, size, cols)
        local panel = newWidget('/Script/UMG.CanvasPanel', name)
        local slot = root:AddChildToCanvas(panel)
        anchorTopEdge(slot, 0)
        pcall(function() slot:SetAutoSize(false) end)
        pcall(function() slot:SetSize({ X = 0, Y = 0 }) end)
        pcall(function() slot:SetPosition({ X = x, Y = y }) end)
        local parts = {}
        for i, c in ipairs(cols) do
            local t = newWidget('/Script/UMG.TextBlock', name .. 'Col' .. i)
            t:SetText(FText(c.text or ''))
            applyStyle(t, size)
            local s = panel:AddChildToCanvas(t)
            pcall(function() s:SetAnchors({ Minimum = { X = 0, Y = 0 }, Maximum = { X = 0, Y = 0 } }) end)
            pcall(function() s:SetAlignment({ X = c.align, Y = c.alignY or 0 }) end)
            pcall(function() s:SetAutoSize(true) end)
            pcall(function() s:SetPosition({ X = c.x, Y = 0 }) end)
            parts[i] = { w = t, text = c.text or '' }
        end
        return panel, parts, slot
    end

    -- Mach number and angle of attack under the SPEED box: the label ("M", alpha)
    -- ends SideLabelGap units left of the SPEED tip, the number ends at the tip.
    ui.mach, ui.machParts, ui.aoa, ui.aoaParts = nil, nil, nil, nil
    local function sideRow(name, label, x, y)
        -- Labels centred on one column (its right edge SideLabelGap left of the tip, its width
        -- about one "M"), or with SideLabelAlign = 0 right-aligned to that edge.
        local labelCol = cfg.SideLabelAlign ~= 0
            and { x = -cfg.SideLabelGap - cfg.GMeterSize * 0.47, align = 0.5, text = label }
            or { x = -cfg.SideLabelGap, align = 1, text = label }
        return newRow(name, x, y, cfg.GMeterSize, {
            labelCol,
            { x = 0, align = 1 },
        })
    end
    -- The lines on each side stack from the top: whatever is switched off leaves no gap.
    local flightY, weaponsY = cfg.FlightDataY, cfg.WeaponsY
    local function nextFlightY() local y = flightY; flightY = flightY + cfg.LineSpacing; return y end
    local function nextWeaponsY() local y = weaponsY; weaponsY = weaponsY + cfg.LineSpacing; return y end

    if cfg.ShowMach ~= 0 then pcall(function()
        ui.mach, ui.machParts = sideRow('AC8Mach', 'M', cfg.FlightDataX, nextFlightY())
    end) end
    if cfg.ShowAoA ~= 0 then pcall(function()
        ui.aoa, ui.aoaParts = sideRow('AC8AoA', cfg.AoALabel == 1 and '\u{3B1}' or 'AOA', cfg.FlightDataX, nextFlightY())
    end) end

    -- G meter under the angle of attack, in the same two columns ("G", number).
    ui.gmeter, ui.gmeterParts = nil, nil
    if cfg.ShowGMeter ~= 0 then pcall(function()
        ui.gmeter, ui.gmeterParts = sideRow('AC8GMeter', 'G', cfg.FlightDataX, nextFlightY())
    end) end

    -- Over-G warning under the crosshair: one centred text, empty until the G gets high.
    ui.overg, ui.overgParts, ui.overgOn, ui.overgText, ui.overgOpacity = nil, nil, false, '', nil
    ui.overgSince, ui.overgSevere, ui.overgFlashing, ui.overgSevereSince = nil, false, false, nil
    if cfg.ShowOverG ~= 0 then pcall(function()
        ui.overg, ui.overgParts, ui.overgSlot = newRow('AC8OverG', cfg.OverGPosX, cfg.OverGPosY, cfg.OverGSize, {
            { x = 0, align = 0.5, alignY = 0.5 },   -- OverGPosX / OverGPosY = the text's centre
        })
    end) end

    -- Afterburner indicator: a boxed "A/B" above the SPEED label, like the cockpit's.
    -- ui.throttle (the outer panel) follows the HUD's show/hide; ui.throttleInner is switched on
    -- and off with the afterburner.
    ui.throttle, ui.throttleInner = nil, nil
    if cfg.ShowThrottle ~= 0 then pcall(function()
        local w, h, b = cfg.ThrottleBoxWidth, cfg.ThrottleBoxHeight, cfg.ThrottleBoxLine
        local outerPanel = newWidget('/Script/UMG.CanvasPanel', 'AC8Throttle')
        local slot = root:AddChildToCanvas(outerPanel)
        anchorTopEdge(slot, 1)
        pcall(function() slot:SetAutoSize(false) end)
        pcall(function() slot:SetSize({ X = w, Y = h }) end)
        pcall(function() slot:SetPosition({ X = cfg.ThrottlePosX, Y = cfg.ThrottlePosY }) end)

        local inner = newWidget('/Script/UMG.CanvasPanel', 'AC8ThrottleInner')
        local innerSlot = outerPanel:AddChildToCanvas(inner)
        pcall(function() innerSlot:SetAnchors({ Minimum = { X = 0, Y = 0 }, Maximum = { X = 1, Y = 1 } }) end)
        pcall(function() innerSlot:SetOffsets({ Left = 0, Top = 0, Right = 0, Bottom = 0 }) end)

        local function edge(name, x, y, ew, eh)
            local image = newWidget('/Script/UMG.Image', name)
            pcall(function() image:SetColorAndOpacity(style.color) end)
            local s = inner:AddChildToCanvas(image)
            pcall(function() s:SetAutoSize(false) end)
            pcall(function() s:SetSize({ X = ew, Y = eh }) end)
            pcall(function() s:SetPosition({ X = x, Y = y }) end)
        end
        edge('AC8ThrottleTop', 0, 0, w, b)
        edge('AC8ThrottleBottom', 0, h - b, w, b)
        edge('AC8ThrottleLeft', 0, 0, b, h)
        edge('AC8ThrottleRight', w - b, 0, b, h)

        local t = newWidget('/Script/UMG.TextBlock', 'AC8ThrottleText')
        t:SetText(FText('A/B'))
        applyStyle(t, cfg.GMeterSize)
        local ts = inner:AddChildToCanvas(t)
        pcall(function() ts:SetAnchors({ Minimum = { X = 0.5, Y = 0.5 }, Maximum = { X = 0.5, Y = 0.5 } }) end)
        pcall(function() ts:SetAlignment({ X = 0.5, Y = 0.5 }) end)
        pcall(function() ts:SetAutoSize(true) end)
        pcall(function() ts:SetPosition({ X = 0, Y = 0 }) end)

        inner:SetVisibility(VIS_COLLAPSED)
        ui.throttle, ui.throttleInner, ui.throttleOn = outerPanel, inner, false
    end) end

    -- Vertical speed above the ALT label, mirroring A/B above SPEED: "VS" at the ALT box's tip,
    -- the signed number right-aligned VSIValueX further right, so the digits stay put.
    ui.vsi, ui.vsiParts = nil, nil
    if cfg.ShowVSI ~= 0 then pcall(function()
        ui.vsi, ui.vsiParts = newRow('AC8VSI', cfg.VSIPosX, cfg.VSIPosY, cfg.GMeterSize, {
            { x = 0, align = 0, text = 'VS' },
            { x = cfg.VSIUnits == 1 and cfg.VSIValueXFeet or cfg.VSIValueX, align = 1 },
        })
    end) end

    -- Weapon cue under the ALT box, fed by the game's own weapon panel
    -- (WBP_PlayerStateWidget): one reload bar per launcher of the selected weapon (MissilePB*),
    -- the selection markers (NormalWeaponSel / SpecialWeaponSel / SpecialWeaponSel2), and the
    -- weapon-switch message (e.g. "SP WEAPON1: QAAM") for the name.
    -- The weapon panel is scanned straight away (retried every ~2 s if it isn't there yet).
    ui.cue, ui.cueSp1, ui.cueSp2, ui.cueRows = nil, nil, nil, nil
    ui.cueBars, ui.cueSel, ui.cueMsg, ui.cueScans, ui.cueScanFrame = {}, {}, nil, 0, -1000
    ui.cueCounts, ui.cueEquipped, ui.cueEquipFrame = {}, nil, nil
    ui.cueNameWidgets, ui.cueNameFrame, ui.cuePanelNames, ui.cueHidden = {}, nil, nil, nil
    -- Weapon and flare cues in two columns: the name at the ALT box's tip, and the rest
    -- ("RLD 4.1", "RDY 1/2 3.0", "OUT") starting CueInfoX further right, so it lines up.
    -- With ShowAllWeapons there's a ">" column first, and the other two move CueMarkerWidth right.
    local allWeapons = cfg.ShowAllWeapons ~= 0
    local markerWidth = allWeapons and cfg.CueMarkerWidth or 0
    local function cueRow(name, x, y)
        local cols = { { x = markerWidth, align = 0 }, { x = markerWidth + cfg.CueInfoX, align = 0 } }
        if allWeapons then table.insert(cols, 1, { x = 0, align = 0 }) end
        return newRow(name, x, y, cfg.WeaponCueSize, cols)
    end
    if cfg.ShowWeaponCue ~= 0 then pcall(function()
        -- One row for the selected weapon, or with ShowAllWeapons one per slot (ui.cue = MSL).
        local rows = allWeapons
            and { { 'cue', 'AC8WeaponCue', 'normal' }, { 'cueSp1', 'AC8WeaponCueSp1', 'sp1' }, { 'cueSp2', 'AC8WeaponCueSp2', 'sp2' } }
            or { { 'cue', 'AC8WeaponCue', nil } }
        ui.cueRows = {}
        for _, r in ipairs(rows) do
            local panel, parts = cueRow(r[2], cfg.WeaponsX, nextWeaponsY())
            ui[r[1]] = panel
            ui.cueRows[#ui.cueRows + 1] = { panel = panel, parts = parts, slot = r[3] }
        end
        -- The weapon names (ui.cueNames) and reload states (ui.cueSlots) are kept across
        -- rebuilds; they're only cleared for a new aircraft. The last message is read again, in
        -- case it's still the current weapon's.
        ui.cueLastMsg = nil
        ui.cueNames = ui.cueNames or {}
        ui.cueSlots = ui.cueSlots or {}
    end) end

    -- Flare cue under the weapon cue, fed by the same panel (FlarePB0/1).
    ui.flare, ui.flareBars, ui.flareCount = nil, {}, nil
    if cfg.ShowFlareCue ~= 0 then pcall(function()
        ui.flare, ui.flareParts = cueRow('AC8FlareCue', cfg.WeaponsX, nextWeaponsY())
        ui.flareText, ui.flareFlash, ui.flareOut = nil, { opacity = 1 }, false
    end) end

    -- Always built, so F8 can show it at any time; ShowLadder only decides whether it's visible.
    ui.ladder, ui.waterline = nil, nil
    local ok, err = pcall(buildLadder, root, newWidget)
    if not ok then log('Pitch ladder failed: ' .. tostring(err)) end

    -- The panel holding SPEED and ALT ("Altimeter"). In the cockpit and first-person views the
    -- game sways it with the camera by moving its render translation; followHudSway copies that.
    ui.swayPanel, ui.swayApplied = nil, nil
    do
        local w = label
        for _ = 1, 10 do
            local slot = try(function() return w.Slot end)
            w = valid(slot) and try(function() return slot.Parent end)
            if not valid(w) then break end
            if try(function() return w:GetFName():ToString() end) == 'Altimeter' then ui.swayPanel = w; break end
        end
        if not ui.swayPanel then
            for _, p in ipairs(FindAllOf('CanvasPanel') or {}) do
                if valid(p) and try(function() return p:GetFName():ToString() end) == 'Altimeter' then
                    local full = p:GetFullName()
                    if full:find('WBP_ChroniclePersistent', 1, true) and not full:find('Default__', 1, true) then
                        ui.swayPanel = p; break
                    end
                end
            end
        end
        if not ui.swayPanel then log('HUD sway panel not found; readouts stay still in cockpit / first-person') end
    end

    ui.box, ui.boxSlot, ui.anchor = box, boxSlot, label
    -- nil = new widgets whose visibility hasn't been set yet: the main loop's next show / hide
    -- applies everything, including the F8 / F9 choices.
    ui.visible, ui.lastHeading, ui.headingText = nil, nil, nil
    log(string.format('Compass built (%d marks)', #ui.marks))
    return true
end

--------------------------------------------------------------------------------------------------
-- Drawing
--------------------------------------------------------------------------------------------------

local function setMarkVisible(mark, on)
    if mark.shown == on then return end
    mark.shown = on
    local v = on and VIS_HIT_TEST_INVISIBLE or VIS_COLLAPSED
    pcall(function() mark.bar:SetVisibility(v) end)
    if mark.label then pcall(function() mark.label:SetVisibility(v) end) end
end

-- Slides every mark to its place for the given heading. Widgets are only touched when their
-- position, opacity or visibility actually changes.
local function drawTape(heading)
    for _, mark in ipairs(ui.marks) do
        local offset = (mark.deg - heading + 540) % 360 - 180   -- -180..180, positive = right
        if math.abs(offset) > HALF_SPAN + 3 then
            setMarkVisible(mark, false)
        else
            local x = math.floor(WIDTH / 2 + offset * PX_PER_DEGREE + 0.5)
            if x ~= mark.x then
                mark.x = x
                pcall(function() mark.barSlot:SetPosition({ X = x, Y = mark.barY }) end)
                if mark.labelSlot then
                    pcall(function() mark.labelSlot:SetPosition({ X = x, Y = mark.labelY }) end)
                end
            end

            -- Fade out towards both ends of the tape.
            local opacity = math.max(0, math.min(1, (HALF_SPAN - math.abs(offset)) / (HALF_SPAN * 0.35)))
            opacity = math.floor(opacity * 10 + 0.5) / 10
            if opacity ~= mark.opacity then
                mark.opacity = opacity
                pcall(function() mark.bar:SetRenderOpacity(opacity) end)
                if mark.label then pcall(function() mark.label:SetRenderOpacity(opacity) end) end
            end
            setMarkVisible(mark, true)
        end
    end

    if ui.heading then
        local text = string.format('%03d', math.floor(heading + 0.5) % 360)
        if text ~= ui.headingText then
            ui.heading:SetText(FText(text))
            ui.headingText = text
        end
    end
end

-- Slides the rung strip to the pitch and turns the window against the bank, only when they change.
local function drawLadder(pitch, roll)
    if not ui.ladder then return end
    if not ui.ladderPitch or math.abs(pitch - ui.ladderPitch) >= 0.05 then
        ui.ladderPitch = pitch
        pcall(function() ui.ladderStripSlot:SetPosition({ X = 0, Y = pitch * cfg.LadderPxPerDeg }) end)
    end
    if not ui.ladderRoll or math.abs(roll - ui.ladderRoll) >= 0.1 then
        ui.ladderRoll = roll
        pcall(function() ui.ladder:SetRenderTransformAngle(-roll) end)
    end
end

-- Joins a cue's parts into one line, skipping empty ones: "RLD 4.1", "RDY 1/2 3.0".
local function cueLine(...)
    local out = {}
    for _, s in ipairs({ ... }) do if s ~= '' then out[#out + 1] = s end end
    return table.concat(out, ' ')
end

-- Sets the columns of a readout row (see newRow); only texts that changed are written.
-- A nil text leaves that column as it is.
local function setRow(parts, ...)
    if not parts then return end
    local texts = table.pack(...)
    for i, p in ipairs(parts) do
        local text = texts[i]
        if text ~= nil and text ~= p.text then
            p.text = text
            pcall(function() p.w:SetText(FText(text)) end)
        end
    end
end

-- Sets a weapon or flare row: marker (">" or ""), name, and status line. Rows without a marker
-- column (ShowAllWeapons off) just get the name and status.
local function setCueRow(parts, marker, name, info)
    if parts and #parts == 3 then setRow(parts, marker, name, info) else setRow(parts, name, info) end
end

-- G meter. Load factor along the aircraft's up direction, in two parts:
--   gravity part:     up.Z (1 level, -1 inverted level, 0 on a knife edge or vertical)
--   manoeuvring part: (change in velocity per second) . up / g
-- The game's G is their sum. Unreal units are cm/s.
--
-- The arcade flight model exaggerates manoeuvres (hard turns reach 20-30 G, spikes past 100), so
-- only the manoeuvring part is scaled (GMeterScale); the gravity part stays real. The result
-- then goes through a soft limit: unchanged between GMeterKneeNeg and GMeterKnee, then bending
-- smoothly toward GMeterMax / GMeterMin (10 / -3 by default), never past them.
local GRAVITY = 980.665
local gstate = { t = nil, v = nil, m = 0 }

-- F7 placement mode (see "Placement mode" below); declared here for the over-G preview.
-- placeTarget: 'compass', then 'overg' after a second F7.
local placing, placeTarget = false, 'compass'

local function tanh(x)                          -- Lua 5.4 has no math.tanh
    if x > 20 then return 1 end
    local e = math.exp(2 * x)
    return (e - 1) / (e + 1)
end

local function softLimit(x, knee, limit)
    local room = limit - knee                   -- same sign as the direction we're going
    if room == 0 then return knee end
    local over = (x - knee) / room              -- > 0 past the knee
    return knee + room * tanh(over)
end

local function gCurve(n)
    if cfg.GMeterCurve == 0 then return n end   -- 0 = no soft limit
    if n > cfg.GMeterKnee then   -- a ceiling at or below the knee just caps the reading there
        return softLimit(n, cfg.GMeterKnee, math.max(cfg.GMeterKnee, cfg.GMeterMax))
    end
    if n < cfg.GMeterKneeNeg then return softLimit(n, cfg.GMeterKneeNeg, cfg.GMeterMin) end
    return n
end

local function resetGMeter() gstate.t, gstate.v, gstate.m, gstate.shown = nil, nil, 0, nil end

-- Works out the (approximate) G once per frame into gstate.shown; used by the G meter line and
-- the over-G warning.
local function computeG(pawn)
    local t = try(function() return pawn:GetGameTimeSinceCreation() end)
    local v = try(function() return pawn:GetVelocity() end)
    local up = try(function() return pawn:GetActorUpVector() end)
    if type(t) ~= 'number' or not v or not up then return end
    local vx, vy, vz = v.X, v.Y, v.Z
    if gstate.t then
        local dt = t - gstate.t
        if dt > 0 and dt <= 0.25 then
            local ax = (vx - gstate.v[1]) / dt
            local ay = (vy - gstate.v[2]) / dt
            local az = (vz - gstate.v[3]) / dt
            local raw = (ax * up.X + ay * up.Y + az * up.Z) / GRAVITY
            local k = math.min(1, dt / math.max(0.01, cfg.GMeterSmoothing))
            gstate.m = gstate.m + (raw - gstate.m) * k
        elseif dt > 0.25 then
            gstate.m = 0   -- paused or skipped: start again without manoeuvring
        end
    end
    gstate.t, gstate.v = t, { vx, vy, vz }

    gstate.shown = gCurve(up.Z + gstate.m * cfg.GMeterScale)
end

local function updateGMeter()
    if not valid(ui.gmeter) or not gstate.shown then return end
    local text = string.format('%.1f', gstate.shown)
    if text == '-0.0' then text = '0.0' end
    setRow(ui.gmeterParts, nil, text)
end

-- Over-G warning: "OVERLOAD 8G" under the crosshair once the G meter's value has stayed at or above
-- OverGThreshold for OverGHoldSeconds (so quick spikes don't set it off). The number follows the G
-- (whole G, rounded down). It goes away 0.3 G below the threshold, so it doesn't flicker right at
-- the edge. OverGStyle: 0 = steady, 1 = flashing, 2 = steady, flashing from OverGSevere,
-- 3 = like 2 but "HIGH OVERLOAD" from OverGSevere.
local function overGSevere(g, now)
    if cfg.OverGStyle < 2 then return false end
    if ui.overgSevere and g >= cfg.OverGSevere - 0.3 then return true end
    if g < cfg.OverGSevere then ui.overgSevereSince = nil; return false end
    ui.overgSevereSince = ui.overgSevereSince or now
    return now - ui.overgSevereSince >= cfg.OverGSevereHoldSeconds
end

local function updateOverG(now)
    if not valid(ui.overg) then return end
    if placing and placeTarget == 'overg' then   -- F7 placement: a steady preview at its widest
        local text = cfg.OverGStyle == 3 and string.format('HIGH OVERLOAD %dG', math.floor(cfg.OverGSevere))
            or string.format('OVERLOAD %dG', math.floor(cfg.OverGThreshold))
        if text ~= ui.overgText then ui.overgText = text; setRow(ui.overgParts, text) end
        ui.overgOn, ui.overgSince, ui.overgSevere, ui.overgFlashing, ui.overgSevereSince = true, nil, false, false, nil
        if ui.overgOpacity ~= 1 then ui.overgOpacity = 1; pcall(function() ui.overg:SetRenderOpacity(1) end) end
        return   -- afterwards the next frame clears it again (unless the G is really that high)
    end
    local g = gstate.shown
    local above = g ~= nil and g >= cfg.OverGThreshold
    if above then
        ui.overgSince = ui.overgSince or now
    elseif not (ui.overgOn and g ~= nil and g >= cfg.OverGThreshold - 0.3) then
        ui.overgSince = nil
    end
    local held = ui.overgSince ~= nil and now - ui.overgSince >= cfg.OverGHoldSeconds
    local on = g ~= nil and ((above and held) or (ui.overgOn and g >= cfg.OverGThreshold - 0.3))
    local severe = on and overGSevere(g, now)
    if not on then ui.overgSevereSince = nil end
    if on then
        local word = (severe and cfg.OverGStyle == 3) and 'HIGH OVERLOAD' or 'OVERLOAD'
        local text = string.format('%s %dG', word, math.floor(math.max(cfg.OverGThreshold, g)))
        if text ~= ui.overgText then
            ui.overgText = text
            setRow(ui.overgParts, text)
        end
    elseif ui.overgOn then
        ui.overgText = ''
        setRow(ui.overgParts, '')
    end
    local flashing = on and (cfg.OverGStyle == 1 or severe)
    if flashing and not ui.overgFlashing then ui.overgStart = now end   -- each flash stage starts visible
    ui.overgOn, ui.overgSevere, ui.overgFlashing = on, severe, flashing

    local opacity = 1
    if flashing and cfg.OverGFlashRate > 0 and ((now - (ui.overgStart or now)) * cfg.OverGFlashRate) % 1 >= 0.5 then
        opacity = 0
    end
    if opacity ~= ui.overgOpacity then
        ui.overgOpacity = opacity
        pcall(function() ui.overg:SetRenderOpacity(opacity) end)
    end
end

-- Mach number: true airspeed over the speed of sound at the aircraft's altitude
-- (International Standard Atmosphere: temperature falls 6.5 K per km up to 11 km, then stays at
-- 216.65 K). Velocity is in cm/s and the height in cm, matching the HUD's SPEED and ALT.
local function speedOfSound(altitudeM)
    local temp = 288.15 - 0.0065 * math.max(0, math.min(altitudeM, 11000))
    return math.sqrt(1.4 * 287.05 * temp)   -- m/s; 340.3 at sea level
end

local function updateMach(pawn)
    if not valid(ui.mach) then return end
    local v = try(function() return pawn:GetVelocity() end)
    local z = try(function() return pawn:K2_GetActorLocation().Z end)
    if not v or type(z) ~= 'number' then return end
    local speed = math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z) / 100
    setRow(ui.machParts, nil, string.format('%.2f', speed / speedOfSound(z / 100)))
end

-- Vertical speed in m/s (the game's ALT is in metres): the climb / sink rate, smoothed over
-- VSISmoothing seconds. "+" = climbing. Velocity is in cm/s.
local vsiState = { value = nil, t = nil }
local function updateVSI(pawn)
    if not valid(ui.vsi) then return end
    local v = try(function() return pawn:GetVelocity() end)
    local t = try(function() return pawn:GetGameTimeSinceCreation() end)
    if not v or type(t) ~= 'number' then return end
    local raw = v.Z / 100
    if vsiState.value and vsiState.t and t > vsiState.t and t - vsiState.t <= 0.25 then
        local k = math.min(1, (t - vsiState.t) / math.max(0.01, cfg.VSISmoothing))
        vsiState.value = vsiState.value + (raw - vsiState.value) * k
    else
        vsiState.value = raw
    end
    vsiState.t = t
    local n
    if cfg.VSIUnits == 1 then   -- feet per minute, to the nearest 10
        n = math.floor(math.abs(vsiState.value) * 196.85 / 10 + 0.5) * 10
    else
        n = math.floor(math.abs(vsiState.value) + 0.5)
    end
    local text = n == 0 and '0' or ((vsiState.value > 0 and '+' or '-') .. n)
    setRow(ui.vsiParts, nil, text)
end

-- Angle of attack: the angle between the nose and the direction of flight, seen
-- from the side (positive = nose above the flight path), smoothed over AoASmoothing seconds.
local aoaState = { value = nil, t = nil }
local function updateAoA(pawn)
    if not valid(ui.aoa) then return end
    local v = try(function() return pawn:GetVelocity() end)
    local f = try(function() return pawn:GetActorForwardVector() end)
    local up = try(function() return pawn:GetActorUpVector() end)
    local t = try(function() return pawn:GetGameTimeSinceCreation() end)
    if not (v and f and up and type(t) == 'number') then return end
    local along = v.X * f.X + v.Y * f.Y + v.Z * f.Z
    local upward = v.X * up.X + v.Y * up.Y + v.Z * up.Z
    if along < 100 then return end   -- (almost) not moving forward: no meaningful angle
    local raw = math.deg(math.atan(-upward, along))
    if aoaState.value and aoaState.t and t > aoaState.t and t - aoaState.t <= 0.25 then
        local k = math.min(1, (t - aoaState.t) / math.max(0.01, cfg.AoASmoothing))
        aoaState.value = aoaState.value + (raw - aoaState.value) * k
    else
        aoaState.value = raw
    end
    aoaState.t = t
    local text = string.format('%.1f', aoaState.value)
    if text == '-0.0' then text = '0.0' end
    setRow(ui.aoaParts, nil, text)
end

-- Afterburner indicator: "A/B" while the afterburner is actually lit, nothing
-- otherwise. The third-person camera's AfterburnerFOVSceneID turns non-zero ~2.7 s after
-- accelerate is held (engine spooled up) and back to 0 ~1.5 s after release, like the cockpit
-- A/B light. That camera only updates while it's the active view, so in the cockpit and
-- first-person views (or if it can't be read) the same timing is rebuilt from the accelerate
-- input instead: on after it's held AfterburnerOnDelay s, off AfterburnerOffDelay s after release.
local burner = { on = false, held = 0, released = 0, t = nil, pawn = nil }
local function updateThrottle(pawn)
    if not valid(ui.throttle) then return end
    local now = try(function() return pawn:GetGameTimeSinceCreation() end) or os.clock()
    if burner.pawn ~= player.pawnAddress then   -- new aircraft: start from "off"
        burner.pawn, burner.on, burner.held, burner.released, burner.t = player.pawnAddress, false, 0, 0, nil
    end
    local dt = burner.t and math.max(0, math.min(0.25, now - burner.t)) or 0
    burner.t = now

    -- Accelerate input timing (always kept up to date, so switching views carries on smoothly).
    local accel = try(function() return pawn.InputThrottle end)
    local pressed = type(accel) == 'number' and accel > 0.5
    if pressed then
        burner.held, burner.released = burner.held + dt, 0
        if burner.held >= cfg.AfterburnerOnDelay then burner.on = true end
    else
        burner.held, burner.released = 0, burner.released + dt
        if burner.released >= cfg.AfterburnerOffDelay then burner.on = false end
    end

    -- Third-person: the camera's own value is exact; the timing above follows it.
    -- Only touch the camera found for THIS aircraft: after a mission change camera.view can still
    -- point at the previous aircraft's camera, which may already be freed (reading it crashes).
    if ui.cameraMode == 'ThirdPerson' and camera.pawnAddress == player.pawnAddress and valid(camera.view) then
        local cam = try(function() return camera.view.CachedThirdPersonCamera end)
        local scene = valid(cam) and try(function() return cam.AfterburnerFOVSceneID end)
        if type(scene) == 'number' then
            burner.on = scene ~= 0
            if burner.on and pressed then burner.held = math.max(burner.held, cfg.AfterburnerOnDelay) end
        end
    end
    local on = burner.on
    if on ~= ui.throttleOn and valid(ui.throttleInner) then
        ui.throttleOn = on
        pcall(function() ui.throttleInner:SetVisibility(on and VIS_HIT_TEST_INVISIBLE or VIS_COLLAPSED) end)
    end
end

-- Weapon cue. Reads the game's weapon panel and repeats it under the ALT box.
local function shownWidget(w)
    local v = try(function() return w:GetVisibility() end)
    return type(v) == 'number' and v ~= VIS_COLLAPSED and v ~= 2   -- 2 = Hidden
end

-- Finds the live weapon panel's widgets (not the game's templates). FindAllOf scans every object,
-- so this runs once per mission, retrying every ~2 s (at most 12 times) until the panel exists.
local function scanWeaponPanel()
    ui.cueScans, ui.cueScanFrame = ui.cueScans + 1, frame
    local function live(w)
        local n = w:GetFullName()
        return n:find('/Engine/Transient', 1, true) and n:find('WBP_HUD_Chronicle_MainFlight', 1, true)
    end
    local bars, flares, sel, msg, flareCount, counts, names = {}, {}, {}, nil, nil, {}, {}
    for _, pb in ipairs(FindAllOf('ProgressBar') or {}) do
        if valid(pb) then pcall(function()
            local name = pb:GetFName():ToString()
            if (name:match('^MissilePB%d+$') or name:match('^FlarePB%d+$')) and live(pb)
                and pb:GetFullName():find('WBP_PlayerStateWidget', 1, true) then
                local list = name:match('^Flare') and flares or bars
                list[#list + 1] = { w = pb, name = name }
            end
        end) end
    end
    table.sort(bars, function(a, b) return a.name < b.name end)
    table.sort(flares, function(a, b) return a.name < b.name end)
    for _, tb in ipairs(FindAllOf('TextBlock') or {}) do
        if valid(tb) then pcall(function()
            local name = tb:GetFName():ToString()
            if (name == 'NormalWeaponSel' or name == 'SpecialWeaponSel' or name == 'SpecialWeaponSel2'
                or name == 'WeaponMessageText' or name == 'FlareCountTextBP' or name == 'MainWeaponCountTextBP'
                or name == 'SpecialWeaponCountTextBP' or name == 'SpecialWeaponCountTextBP2'
                or name == 'MainWeaponTextBP' or name == 'SpecialWeaponTextBP' or name == 'SpecialWeaponTextBP2') and live(tb) then
                if name == 'NormalWeaponSel' then sel.normal = tb
                elseif name == 'MainWeaponTextBP' then names.normal = tb
                elseif name == 'SpecialWeaponTextBP' then names.sp1 = tb
                elseif name == 'SpecialWeaponTextBP2' then names.sp2 = tb
                elseif name == 'MainWeaponCountTextBP' then counts.normal = tb
                elseif name == 'SpecialWeaponCountTextBP' then counts.sp1 = tb
                elseif name == 'SpecialWeaponCountTextBP2' then counts.sp2 = tb
                elseif name == 'SpecialWeaponSel' then sel.sp1 = tb
                elseif name == 'SpecialWeaponSel2' then sel.sp2 = tb
                elseif name == 'FlareCountTextBP' then flareCount = tb
                else msg = tb end
            end
        end) end
    end
    ui.cueBars, ui.cueSel, ui.cueMsg, ui.flareBars, ui.flareCount, ui.cueCounts = bars, sel, msg, flares, flareCount, counts
    ui.cueNameWidgets = names
    log(string.format('Weapon cue: %d reload bars (%s), %d flare bars, selection %s/%s/%s, message %s (scan %d)', #bars,
        table.concat((function() local n = {} for _, b in ipairs(bars) do n[#n + 1] = b.name end return n end)(), ','),
        #flares, tostring(sel.normal ~= nil), tostring(sel.sp1 ~= nil), tostring(sel.sp2 ~= nil), tostring(msg ~= nil),
        ui.cueScans))
end

-- Reload bars (each refills from ~0 to `full`): "<label> RDY 2/2" while any is full (plus the
-- seconds until the next one is back, "RDY 1/2 3.0", while another is reloading), otherwise
-- "<label> RLD 3.2" with the seconds until the first is full again (from each bar's fill rate),
-- or with ReloadCount "RLD 0/2 3.2", so the timer sits in the same place as in "RDY 1/2 3.0".
local function cueStatus(ready, total, eta)
    local timer = eta and string.format('%.1f', eta) or ''
    local count = string.format('%d/%d', ready, total)
    if ready > 0 then return 'RDY', count, ready < total and timer or '' end
    if cfg.ReloadCount ~= 0 then return 'RLD', count, timer end
    return 'RLD', timer, ''
end

local function barsText(label, bars, now, full)
    local total, ready, eta = 0, 0, nil
    for _, b in ipairs(bars) do
        if valid(b.w) and shownWidget(b.w) then
            local p = try(function() return b.w.Percent end)
            if type(p) == 'number' then
                total = total + 1
                if p >= full - 0.001 then
                    ready = ready + 1
                else
                    if b.p and b.t and now > b.t and p > b.p then
                        local rate = (p - b.p) / (now - b.t)
                        b.rate = b.rate and (b.rate * 0.7 + rate * 0.3) or rate
                    elseif b.p and p < b.p then
                        b.rate = nil   -- just fired: start measuring again
                    end
                    if b.rate and b.rate > 0 then
                        local left = (full - p) / b.rate
                        eta = eta and math.min(eta, left) or left
                    end
                end
                if not b.t or now - b.t >= 0.2 or p < (b.p or 0) then b.p, b.t = p, now end
            end
        end
    end
    -- Returned as the cue row's columns: name, status, value, timer.
    if total == 0 then return '', '', '', '' end
    return label, cueStatus(ready, total, eta)
end

-- Warning flash (for "OUT"): FlashRate times a second for FlashSeconds, then steady.
-- flash = { start = time or nil, opacity = current }.
local function setWarning(flash, start, keep, now)
    if start and cfg.FlashSeconds > 0 and cfg.FlashRate > 0 then
        flash.start = now
    elseif not keep then
        flash.start = nil
    end
end

-- The opacity a flash has right now (1 or 0); clears it once FlashSeconds are over. For a flash
-- shared by several widgets, which each keep their own last opacity.
local function flashOpacity(flash, now)
    if not flash.start then return 1 end
    local t = now - flash.start
    if t >= cfg.FlashSeconds or t < 0 then flash.start = nil; return 1 end
    return ((t * cfg.FlashRate) % 1 >= 0.5) and 0 or 1
end

local function updateFlash(widget, flash, now)
    local opacity = 1
    if flash.start then
        local t = now - flash.start
        if t >= cfg.FlashSeconds or t < 0 then
            flash.start = nil
        elseif (t * cfg.FlashRate) % 1 >= 0.5 then
            opacity = 0   -- the "off" half of each flash
        end
    end
    if opacity ~= flash.opacity then
        flash.opacity = opacity
        pcall(function() widget:SetRenderOpacity(opacity) end)
    end
end

-- Each weapon slot (normal = MSL, sp1, sp2) keeps its own reload state, because the game's panel
-- has one set of reload bars, for the selected weapon only. A slot's state remembers each
-- launcher's last fill and fill rate, so after switching away its reload keeps counting (in game
-- time, so it stops while paused), and after switching back the timer is there straight away.
-- Idea and first version: Beaglerush.
local CUE_DEFAULT_NAMES = { normal = 'MSL', sp1 = 'SP1', sp2 = 'SP2' }

local function newSlotState(info)
    info = info or {}
    return {
        known = false,      -- true once it has been selected (and its bars seen)
        total = info.count or 0,   -- launchers (from the weapon data until its bars are seen)
        bars = {},          -- per launcher: { p = fill, t = time, rate, sampleP, sampleT }
        rate = nil,         -- the slot's fill rate (fraction per second), from any launcher
        loadTime = info.loadTime,
        out = nil,
        flash = {},         -- its OUT flash ({ start = time } while flashing)
    }
end

-- Each equipped weapon's launcher count (MaxLoadedCount: MSL 2, QAAM 2, 4AAM 4) and base reload
-- time (LoadTime), from the aircraft's weapon list, by slot: { count, loadTime }. The count lets
-- a weapon show "RDY 4/4" before it's first selected; the reload time is a fallback for a slot
-- whose fill rate hasn't been seen yet (fired and switched away at once). Once a weapon's own
-- reload bars have been seen, they count instead.
local function readSlotInfo(pawn)
    local out = {}
    pcall(function()
        local act = pawn.PlayerWeaponActivator
        local eq = valid(act) and act.EquippedWeapons
        local configs = eq and eq.Configs
        if not configs then return end
        local n = configs:GetArrayNum()
        if type(n) ~= 'number' or n <= 0 or n > 16 then return end
        local sp1Id = try(function() return pawn.PlaneSpWeaponID1 end)
        local sp2Id = try(function() return pawn.PlaneSpWeaponID2 end)
        configs:ForEach(function(_, elem)
            pcall(function()
                local item = elem:get()
                local cdo = item and item.WeaponClassDefaultObject
                if not valid(cdo) then return end
                local id = cdo.WeaponID
                local lt = try(function() return cdo.LoadTime end)
                local count = try(function() return cdo.MaxLoadedCount end)
                local info = {
                    loadTime = (type(lt) == 'number' and lt > 0) and lt or nil,
                    count = (type(count) == 'number' and count >= 1 and count <= 12) and math.floor(count) or nil,
                }
                if not (info.loadTime or info.count) then return end
                if id == 2 or tostring(id):find('WID_msl', 1, true) then out.normal = out.normal or info end
                if sp1Id ~= nil and id == sp1Id then out.sp1 = out.sp1 or info end
                if sp2Id ~= nil and id == sp2Id then out.sp2 = out.sp2 or info end
            end)
        end)
    end)
    return out
end

local function enumIdNonZero(v)
    if type(v) == 'number' then return v ~= 0 end
    if type(v) == 'string' then return v ~= '' and not v:find('NONE', 1, true) end
    if type(v) == 'userdata' then
        local s = try(function() return v:ToString() end)
        if type(s) == 'string' then return s ~= '' and not s:find('NONE', 1, true) end
    end
    return nil
end

local function widgetTreeShown(w)
    local cur = w
    for _ = 1, 8 do
        if not (valid(cur) and shownWidget(cur)) then return false end
        local slot = try(function() return cur.Slot end)
        local parent = valid(slot) and try(function() return slot.Parent end)
        if not valid(parent) then break end
        cur = parent
    end
    return true
end

-- Whether the aircraft carries a special weapon in this slot (sp1 / sp2).
local function slotEquipped(pawn, slot, selected)
    if slot == selected then return true end
    local id = try(function() return pawn[slot == 'sp1' and 'PlaneSpWeaponID1' or 'PlaneSpWeaponID2'] end)
    local nonZero = enumIdNonZero(id)
    if nonZero ~= nil then return nonZero end
    local countWidget = ui.cueCounts[slot]   -- fallback: the panel shows a count for it
    if valid(countWidget) and widgetTreeShown(countWidget) then
        local text = try(function() return countWidget:GetText():ToString() end)
        return text ~= nil and tonumber(text) ~= nil
    end
    return false
end

-- One slot's status, value and timer ("RDY", "1/2", "3.0"): from the live reload bars while
-- it's selected, otherwise worked out from what they last showed.
local function slotStatus(state, selected, justSwitched, now, out)
    if out then return 'OUT', '', '' end
    local fallbackRate = (state.loadTime and state.loadTime > 0) and (1 / state.loadTime) or nil
    local total, ready, eta = 0, 0, nil
    if selected then
        local fills = {}
        for _, bar in ipairs(ui.cueBars) do
            if valid(bar.w) and shownWidget(bar.w) then
                local p = try(function() return bar.w.Percent end)
                if type(p) == 'number' then fills[#fills + 1] = p end
            end
        end
        total = #fills
        if total == 0 then return '', '', '' end
        state.known, state.total = true, total
        for i, p in ipairs(fills) do
            local b = state.bars[i]
            if not b then b = {}; state.bars[i] = b end
            if p >= 0.999 then
                ready = ready + 1
                b.p, b.t, b.sampleP, b.sampleT = 1, now, nil, nil
            else
                if not justSwitched and b.sampleP and now - b.sampleT >= 0.05 then
                    if p > b.sampleP + 0.0005 then
                        local r = (p - b.sampleP) / (now - b.sampleT)
                        if r > 0.005 and r < 5 then
                            b.rate = b.rate and (b.rate * 0.7 + r * 0.3) or r
                            state.rate = state.rate and (state.rate * 0.7 + r * 0.3) or r
                        end
                    elseif p < b.sampleP - 0.01 then
                        b.sampleP, b.sampleT = nil, nil   -- just fired: start measuring again
                    end
                end
                local rate = b.rate or state.rate or fallbackRate
                if rate and rate > 0 then
                    local left = (1 - p) / rate
                    eta = eta and math.min(eta, left) or left
                end
                b.p, b.t = p, now
                if justSwitched or not b.sampleT or now - b.sampleT >= 0.2 or p < (b.sampleP or 0) then
                    b.sampleP, b.sampleT = p, now
                end
            end
        end
        for j = total + 1, #state.bars do state.bars[j] = nil end
    else
        -- Not selected since this aircraft spawned: it can't have been fired, so it's fully
        -- loaded ("RDY 4/4" with the count from the weapon data, or just "RDY" without it).
        if state.total == 0 then return 'RDY', '', '' end
        if not state.known then return cueStatus(state.total, state.total, nil) end
        total = state.total
        for i = 1, total do
            local b = state.bars[i]
            local rate = (b and b.rate) or state.rate or fallbackRate
            local p = (b and b.p) or 1
            if p < 0.999 and rate and rate > 0 and b and b.t and now > b.t then
                p = math.min(1, p + rate * (now - b.t))
            end
            if p >= 0.999 then
                ready = ready + 1
            elseif rate and rate > 0 then
                local left = (1 - p) / rate
                eta = eta and math.min(eta, left) or left
            end
        end
    end
    return cueStatus(ready, total, eta)
end

local function updateWeaponCue(pawn)
    if not ui.cueRows then return end
    if #ui.cueBars == 0 then
        if ui.cueScans < 12 and frame - ui.cueScanFrame >= 120 then pcall(scanWeaponPanel) end
        if #ui.cueBars == 0 then return end
    end
    local now = try(function() return pawn:GetGameTimeSinceCreation() end) or os.clock()

    -- Names (from the weapon-switch messages) and reload states belong to this aircraft: a new
    -- one (next mission, respawn) starts without them.
    -- A restarted mission can bring back an aircraft at the same address, but its clock starts
    -- again from 0, so time going backwards counts as a new aircraft too.
    local pawnAddress = try(function() return pawn:GetAddress() end)
    local restarted = ui.cueLastNow ~= nil and now < ui.cueLastNow - 0.5
    ui.cueLastNow = now
    if pawnAddress ~= ui.cueNamesPawn or restarted then
        ui.cueNamesPawn, ui.cueNames, ui.cueLastMsg = pawnAddress, {}, nil
        ui.cueSlots, ui.cueSelected, ui.cueEquipped, ui.cueEquipFrame = {}, nil, nil, nil
        ui.cueNameFrame, ui.cuePanelNames, ui.cueHidden = nil, nil, nil
        ui.cueSlotInfo = readSlotInfo(pawn)
    end
    -- The weapon list can still be empty right at spawn: try again about once a second.
    if next(ui.cueSlotInfo or {}) == nil and frame % 60 == 0 then ui.cueSlotInfo = readSlotInfo(pawn) end
    local selected = (ui.cueSel.sp1 and shownWidget(ui.cueSel.sp1) and 'sp1')
        or (ui.cueSel.sp2 and shownWidget(ui.cueSel.sp2) and 'sp2') or 'normal'
    local prevSelected = ui.cueSelected
    local justSwitched = selected ~= prevSelected
    ui.cueSelected = selected
    local msg = ui.cueMsg and try(function() return ui.cueMsg:GetText():ToString() end)
    if msg and msg ~= ui.cueLastMsg then
        ui.cueLastMsg = msg
        local name = msg:match('([%w%-]+)%s*$')
        local which = msg:find('WEAPON2', 1, true) and 'sp2' or msg:find('WEAPON1', 1, true) and 'sp1'
            or (msg:find('MSL', 1, true) and 'normal')
        if name and which then ui.cueNames[which] = name end
    end
    -- The names the game's weapon panel shows for each slot (MSL, QAAM, 4AAM) are there from the
    -- start, so special weapons are named before they're first selected. Read every ~0.5 s; the
    -- weapon-switch message above is the fallback.
    if justSwitched or not ui.cueNameFrame or frame - ui.cueNameFrame >= 30 then
        ui.cueNameFrame, ui.cuePanelNames = frame, {}
        for slot, w in pairs(ui.cueNameWidgets or {}) do
            local text = valid(w) and try(function() return w:GetText():ToString() end)
            if text and text:match('^[%w%-]+$') then ui.cuePanelNames[slot] = text end
        end
    end

    -- With ShowAllWeapons: which special weapons this aircraft carries (checked every ~0.5 s).
    -- A change shows / hides their rows and restacks the side on the next frame.
    local allWeapons = cfg.ShowAllWeapons ~= 0
    if allWeapons and (justSwitched or not ui.cueEquipFrame or frame - ui.cueEquipFrame >= 30) then
        ui.cueEquipFrame = frame
        local sp1, sp2 = slotEquipped(pawn, 'sp1', selected), slotEquipped(pawn, 'sp2', selected)
        if not ui.cueEquipped or ui.cueEquipped.sp1 ~= sp1 or ui.cueEquipped.sp2 ~= sp2 then
            ui.cueEquipped = { sp1 = sp1, sp2 = sp2 }
            ui.visible = nil
        end
    end

    -- OUT warning: each weapon flashes on its own when it runs out while selected (fired the last
    -- one), not when it's first seen empty.
    for _, row in ipairs(ui.cueRows) do
        local slot = row.slot or selected
        row.isOut, row.hideWhenSteady = false, false
        if valid(row.panel) and (slot == 'normal' or not row.slot or (ui.cueEquipped and ui.cueEquipped[slot])) then
            local state = ui.cueSlots[slot]
            if not state then
                state = newSlotState(ui.cueSlotInfo and ui.cueSlotInfo[slot])
                ui.cueSlots[slot] = state
            end
            local info = ui.cueSlotInfo and ui.cueSlotInfo[slot]
            if info and not state.known then   -- weapon data that arrived after the state was made
                if state.total == 0 then state.total = info.count or 0 end
                state.loadTime = state.loadTime or info.loadTime
            end
            local isSelected = slot == selected
            -- Out of this weapon (its count in the panel is 0): "<name> OUT".
            local countWidget = ui.cueCounts[slot]
            local count = countWidget and try(function() return countWidget:GetText():ToString() end)
            local out = count ~= nil and tonumber(count) == 0
            -- Ammo going up means a restarted mission (which can keep the same aircraft, HUD and
            -- clock) or a resupply: the weapon is fully loaded again, so forget its old reloads.
            local ammo = tonumber(count)
            if ammo and state.ammo and ammo > state.ammo then
                state.bars, state.known, state.out = {}, false, nil
                if state.flash then state.flash.start = nil end
            end
            if ammo then state.ammo = ammo end
            local status, value, timer = slotStatus(state, isSelected, justSwitched, now, out)
            -- UnselectedCount = 0: the count ("2/2") only on the selected weapon's line; the
            -- others keep their status and reload timer.
            if allWeapons and not isSelected and cfg.UnselectedCount == 0 and value:find('/', 1, true) then
                value = ''
            end
            if out ~= state.out then
                if out and state.out == false and isSelected then setWarning(state.flash, true, true, now) end
                state.out = out
            end
            local raw = (ui.cuePanelNames and ui.cuePanelNames[slot]) or ui.cueNames[slot] or CUE_DEFAULT_NAMES[slot]
            local name = status ~= '' and displayWeaponName(raw) or ''
            local marker = (allWeapons and isSelected and status ~= '') and '>' or ''
            local info = cueLine(status, value, timer)
            local text = marker .. '|' .. name .. '|' .. info
            if text ~= row.text then
                row.text = text
                setCueRow(row.parts, marker, name, info)
            end
            row.isOut, row.flash = status == 'OUT', state.flash
            -- HideEmptyWeapons: an empty weapon's line goes once it isn't selected and its OUT
            -- flash is over (the selected one stays, so "> QAAM OUT" is still seen).
            row.hideWhenSteady = allWeapons and cfg.HideEmptyWeapons ~= 0 and out and not isSelected
        end
    end

    local hiddenNow = {}
    for _, row in ipairs(ui.cueRows) do
        local want = (row.isOut and row.flash) and flashOpacity(row.flash, now) or 1
        if valid(row.panel) and row.opacity ~= want then
            row.opacity = want
            pcall(function() row.panel:SetRenderOpacity(want) end)
        end
        if row.hideWhenSteady and not (row.flash and row.flash.start) then hiddenNow[row.slot] = true end
    end
    local was = ui.cueHidden or {}
    if was.normal ~= hiddenNow.normal or was.sp1 ~= hiddenNow.sp1 or was.sp2 ~= hiddenNow.sp2 then
        ui.cueHidden = hiddenNow
        ui.visible = nil   -- show / hide those lines and restack on the next frame
    end
end

-- Flare cue: the weapon panel's two flare bars (FlarePB0/1) refill to 0.95, not 1.
local function updateFlareCue(pawn)
    if not valid(ui.flare) then return end
    if #ui.flareBars == 0 then
        if ui.cueScans < 12 and frame - ui.cueScanFrame >= 120 then pcall(scanWeaponPanel) end
        if #ui.flareBars == 0 then return end
    end
    local now = try(function() return pawn:GetGameTimeSinceCreation() end) or os.clock()
    local count = ui.flareCount and try(function() return ui.flareCount:GetText():ToString() end)
    local out = count ~= nil and tonumber(count) == 0
    local label = displayWeaponName('FLR')
    local name, status, value, timer
    if out then
        name, status, value, timer = label, 'OUT', '', ''
    else
        name, status, value, timer = barsText(label, ui.flareBars, now, 0.95)
    end
    local text = name .. '|' .. status .. '|' .. value .. '|' .. timer
    if text ~= ui.flareText then
        setWarning(ui.flareFlash, out and ui.flareText ~= nil and not ui.flareOut, out, now)
        ui.flareText, ui.flareOut = text, out
        setCueRow(ui.flareParts, '', name, cueLine(status, value, timer))
    end

    -- Pressing flare with none left flashes FLR OUT again. The aircraft's bActivateFlareL/R
    -- switch on with every press, even when no flare comes out. On a controller each one follows
    -- one stick click (flares = both sticks together), so only both at once counts as a press.
    local pressed = try(function() return pawn.bActivateFlareL and pawn.bActivateFlareR end) == true
    if pressed and not ui.flarePressed and out then setWarning(ui.flareFlash, true, true, now) end
    ui.flarePressed = pressed

    updateFlash(ui.flare, ui.flareFlash, now)
end

-- Shows or hides the compass tape.
local function setTapeVisible(on)
    if valid(ui.box) then
        pcall(function() ui.box:SetVisibility(on and VIS_HIT_TEST_INVISIBLE or VIS_COLLAPSED) end)
    end
end

-- Shows or hides the ladder together with its W.
local function setLadderVisible(on)
    local v = on and VIS_HIT_TEST_INVISIBLE or VIS_COLLAPSED
    if valid(ui.ladder) then pcall(function() ui.ladder:SetVisibility(v) end) end
    if valid(ui.waterline) then pcall(function() ui.waterline:SetVisibility(v) end) end
end

--------------------------------------------------------------------------------------------------
-- Placement mode
--------------------------------------------------------------------------------------------------

-- What F7 moves: the compass first, then (F7 again) the over-G warning; F7 once more saves.
local PLACE_KEYS = {
    compass = { x = 'PosX', y = 'PosY', s = 'Scale' },
    overg   = { x = 'OverGPosX', y = 'OverGPosY', s = 'OverGScale' },
}
local OVERG_HELP = 'OVER-G WARNING PLACEMENT   T/F/G/H: move   + / -: size   R: reset   F7: save'

local function applyPlacement()
    if valid(ui.boxSlot) then
        pcall(function() ui.boxSlot:SetPosition({ X = cfg.PosX, Y = cfg.PosY }) end)
    end
    if valid(ui.box) then
        pcall(function() ui.box:SetRenderScale({ X = cfg.Scale, Y = cfg.Scale }) end)
    end
    if valid(ui.overgSlot) then
        pcall(function() ui.overgSlot:SetPosition({ X = cfg.OverGPosX, Y = cfg.OverGPosY }) end)
    end
    if valid(ui.overg) then
        pcall(function() ui.overg:SetRenderScale({ X = cfg.OverGScale, Y = cfg.OverGScale }) end)
    end

    -- The help line sits under whatever is being placed.
    local onOverG = placing and placeTarget == 'overg'
    local help = onOverG and OVERG_HELP
        or (valid(ui.overg) and PLACEMENT_HELP:gsub('F7: save', 'F7: next (over-G warning)') or PLACEMENT_HELP)
    if valid(ui.hint) and help ~= ui.hintText then
        ui.hintText = help
        pcall(function() ui.hint:SetText(FText(help)) end)
    end
    if valid(ui.hintSlot) then
        local x, y = cfg.PosX, cfg.PosY + HEIGHT * cfg.Scale + 6
        if onOverG then x, y = cfg.OverGPosX, cfg.OverGPosY + cfg.OverGSize * 0.9 * cfg.OverGScale + 10 end
        pcall(function() ui.hintSlot:SetPosition({ X = x, Y = y }) end)
    end
    if valid(ui.hint) then
        local on = placing and (onOverG or not ui.shown or ui.shown.compass ~= false)
        pcall(function() ui.hint:SetVisibility(on and VIS_HIT_TEST_INVISIBLE or VIS_COLLAPSED) end)
    end
end

local function clampScale(s) return math.max(0.5, math.min(2, s)) end

-- Held keys are read every frame through the game's own input state, so holding a key keeps the
-- compass moving (3x faster after holding for a moment).
local HELD_KEYS = {
    { name = 'T', dy = -1 }, { name = 'G', dy = 1 }, { name = 'F', dx = -1 }, { name = 'H', dx = 1 },
    { name = 'Equals', ds = 1 }, { name = 'Add', ds = 1 },
    { name = 'Hyphen', ds = -1 }, { name = 'Subtract', ds = -1 },
}
for _, k in ipairs(HELD_KEYS) do k.key = { KeyName = FName(k.name) } end

local heldInputWorks = false   -- becomes true once the game answers a held-key query
local heldFrames = 0

local function updateHeldKeys()
    if not placing then heldFrames = 0; return end
    local pc = player.controller
    if not valid(pc) then return end

    local dx, dy, ds = 0, 0, 0
    for _, k in ipairs(HELD_KEYS) do
        local down = try(function() return pc:IsInputKeyDown(k.key) end)
        if type(down) == 'boolean' then heldInputWorks = true end
        if down then
            dx, dy, ds = dx + (k.dx or 0), dy + (k.dy or 0), ds + (k.ds or 0)
        end
    end
    if dx == 0 and dy == 0 and ds == 0 then heldFrames = 0; return end

    heldFrames = heldFrames + 1
    local dt = cfg.UpdateMs / 1000
    local speed = cfg.MoveSpeed * (heldFrames * dt > 0.6 and 3 or 1)
    local k = PLACE_KEYS[placeTarget]
    cfg[k.x] = cfg[k.x] + dx * speed * dt
    cfg[k.y] = cfg[k.y] + dy * speed * dt
    if ds ~= 0 then cfg[k.s] = clampScale(cfg[k.s] + ds * 0.6 * dt) end
    applyPlacement()
end

-- Key binds run outside the game thread; hop onto it before touching widgets.
local function onKey(fn)
    return function()
        ExecuteInGameThread(function()
            local ok, err = pcall(fn)
            if not ok then log('Placement error: ' .. tostring(err)) end
        end)
    end
end

local function togglePlacement()
    if not valid(ui.box) then log('F7: start a mission first, the compass is not on screen yet'); return end
    if not placing then
        placing, placeTarget = true, 'compass'
        if not live.compass then   -- can't place it while it's hidden: bring it back
            live.compass, ui.lastHeading = true, nil
            if not settingsConnected() then cfg.ShowCompass = 1 end
        end
    elseif placeTarget == 'compass' and valid(ui.overg) then
        placeTarget = 'overg'      -- shown as a preview even in a view where it's switched off
    else
        placing, placeTarget = false, 'compass'
        saveSettings()
    end
    ui.visible = nil   -- re-applied on the next tick, for the current view
    applyPlacement()
end

local function resetPlacement()
    if not placing then return end
    local k = PLACE_KEYS[placeTarget]
    cfg[k.x], cfg[k.y], cfg[k.s] = DEFAULTS[k.x], DEFAULTS[k.y], DEFAULTS[k.s]
    applyPlacement()
end

-- One step per key press: only used when held keys can't be read.
local function stepMove(dx, dy)
    return onKey(function()
        if not placing or heldInputWorks then return end
        local k = PLACE_KEYS[placeTarget]
        cfg[k.x] = cfg[k.x] + dx * cfg.MoveStep
        cfg[k.y] = cfg[k.y] + dy * cfg.MoveStep
        applyPlacement()
    end)
end

local function stepResize(d)
    return onKey(function()
        if not placing or heldInputWorks then return end
        local k = PLACE_KEYS[placeTarget]
        cfg[k.s] = clampScale(math.floor((cfg[k.s] + d) * 20 + 0.5) / 20)
        applyPlacement()
    end)
end

-- F8: show / hide the pitch ladder. Saved in config.ini; with Mod Settings, for this session.
local function toggleLadder()
    live.ladder = not live.ladder
    ui.visible = nil   -- re-applied on the next tick, for the current view
    ui.ladderPitch, ui.ladderRoll = nil, nil   -- redraw from scratch when it comes back
    if settingsConnected() then
        log('F8: pitch ladder ' .. (live.ladder and 'shown' or 'hidden') .. ' for this session (Mod Settings keeps the saved choice)')
    else
        cfg.ShowLadder = live.ladder and 1 or 0
        saveSettings()
    end
end

-- F9: show / hide the compass, saved like F8. Hiding it also leaves placement mode.
local function toggleCompass()
    live.compass = not live.compass
    if not live.compass and placing then
        placing, placeTarget = false, 'compass'
        saveSettings()
        applyPlacement()   -- hides the help line
    end
    ui.visible = nil   -- re-applied on the next tick, for the current view
    ui.lastHeading = nil   -- redraw from scratch when it comes back
    if settingsConnected() then
        log('F9: compass ' .. (live.compass and 'shown' or 'hidden') .. ' for this session (Mod Settings keeps the saved choice)')
    else
        cfg.ShowCompass = live.compass and 1 or 0
        saveSettings()
    end
end

RegisterKeyBind(Key.F7, onKey(togglePlacement))
RegisterKeyBind(Key.F8, onKey(toggleLadder))
RegisterKeyBind(Key.F9, onKey(toggleCompass))
RegisterKeyBind(Key.R, onKey(resetPlacement))
RegisterKeyBind(Key.T, stepMove(0, -1))
RegisterKeyBind(Key.G, stepMove(0, 1))
RegisterKeyBind(Key.F, stepMove(-1, 0))
RegisterKeyBind(Key.H, stepMove(1, 0))
pcall(function() RegisterKeyBind(Key.OEM_PLUS, stepResize(0.05)) end)
pcall(function() RegisterKeyBind(Key.OEM_MINUS, stepResize(-0.05)) end)
pcall(function() RegisterKeyBind(Key.ADD, stepResize(0.05)) end)
pcall(function() RegisterKeyBind(Key.SUBTRACT, stepResize(-0.05)) end)

--------------------------------------------------------------------------------------------------
-- Main loop
--------------------------------------------------------------------------------------------------

-- The side stacks: the lines that are shown fill each side from the top, so a line hidden in
-- this view (or switched off) leaves no gap. Re-applied only when what's shown changes.
local STACKS = {
    { keys = { 'mach', 'aoa', 'gmeter' }, x = 'FlightDataX', y = 'FlightDataY' },
    { keys = { 'cue', 'cueSp1', 'cueSp2', 'flare' }, x = 'WeaponsX', y = 'WeaponsY' },
}
local function layoutStacks(shown)
    for _, stack in ipairs(STACKS) do
        local y = cfg[stack.y]
        for _, key in ipairs(stack.keys) do
            local w = ui[key]
            if valid(w) and shown[key] then
                local slot = try(function() return w.Slot end)
                if valid(slot) then
                    local x, top = cfg[stack.x], y
                    pcall(function() slot:SetPosition({ X = x, Y = top }) end)
                end
                y = y + cfg.LineSpacing
            end
        end
    end
end

local function setPartVisible(key, on)
    local v = on and VIS_HIT_TEST_INVISIBLE or VIS_COLLAPSED
    if key == 'compass' then
        setTapeVisible(on)
        if valid(ui.hint) then
            local hint = placing and (on or placeTarget == 'overg')
            pcall(function() ui.hint:SetVisibility(hint and VIS_HIT_TEST_INVISIBLE or VIS_COLLAPSED) end)
        end
    elseif key == 'ladder' then
        setLadderVisible(on)
    else
        local w = ui[key]
        if valid(w) then pcall(function() w:SetVisibility(v) end) end
    end
end

-- ui.visible: nil = not applied yet, false = everything hidden, otherwise a string naming what's
-- shown, so nothing is touched while it stays the same. ui.shown[key] = shown right now.
-- The SP weapon rows (ShowAllWeapons) follow the weapon status's switch, and show only for a
-- special weapon the aircraft carries.
local SP_ROWS = { cueSp1 = 'sp1', cueSp2 = 'sp2' }

local function hideCompass()
    if ui.visible ~= false then
        for _, item in ipairs(VIEW_ITEMS) do setPartVisible(item.key, false) end
        for key in pairs(SP_ROWS) do setPartVisible(key, false) end
    end
    resetGMeter()
    ui.visible, ui.shown = false, {}
end

local function showCompass(mode)
    local shown, parts = {}, {}
    for _, item in ipairs(VIEW_ITEMS) do
        local on = shownInView(item, mode)
        if item.key == 'compass' then on = on and live.compass end
        if item.key == 'ladder' then on = on and live.ladder end
        if item.key == 'overg' and placing and placeTarget == 'overg' then on = true end   -- preview
        shown[item.key] = on
        parts[#parts + 1] = on and '1' or '0'
    end
    -- Weapon lines hidden while empty (HideEmptyWeapons, see updateWeaponCue). shown.cue stays the
    -- weapon status's own switch, so the lines keep updating; only what's on screen changes.
    local hidden = ui.cueHidden or {}
    for key, slot in pairs(SP_ROWS) do
        local on = (shown.cue and ui.cueEquipped and ui.cueEquipped[slot] and not hidden[slot]) and true or false
        shown[key] = on
        parts[#parts + 1] = on and (key .. '1') or (key .. '0')
    end
    local mslLine = (shown.cue and not hidden.normal) and true or false
    parts[#parts + 1] = mslLine and 'm1' or 'm0'
    local key = table.concat(parts) .. (placing and ('p' .. placeTarget) or '')
    if ui.visible == key then return end
    for _, item in ipairs(VIEW_ITEMS) do
        setPartVisible(item.key, (item.key == 'cue') and mslLine or shown[item.key])
    end
    for k in pairs(SP_ROWS) do setPartVisible(k, shown[k]) end
    local layout = {}
    for k, v in pairs(shown) do layout[k] = v end
    layout.cue = mslLine
    layoutStacks(layout)
    if not shown.gmeter and not shown.overg then resetGMeter() end
    if shown.compass and not (ui.shown and ui.shown.compass) then ui.lastHeading = nil end
    if shown.ladder and not (ui.shown and ui.shown.ladder) then ui.ladderPitch, ui.ladderRoll = nil, nil end
    ui.visible, ui.shown = key, shown
end

-- Takes every widget this mod added out of the HUD, so the next tick builds them again with the
-- current settings (used after a change in the Mod Settings menu).
local function removeHud()
    for _, key in ipairs({ 'box', 'hint', 'ladder', 'waterline', 'mach', 'aoa', 'gmeter', 'overg', 'throttle', 'vsi', 'cue', 'cueSp1', 'cueSp2', 'flare' }) do
        local w = ui[key]
        if valid(w) then pcall(function() w:RemoveFromParent() end) end
        ui[key] = nil
    end
    ui.cueRows = nil
    ui.anchor, ui.visible, ui.lastHeading, ui.ladderPitch, ui.ladderRoll = nil, nil, nil, nil, nil
    lastBuildAttempt = -1000   -- rebuild straight away, not after the usual ~2 s wait
end

-- Moves the readouts (and the compass) with the game's HUD sway in the cockpit and first-person
-- views, so they stay lined up with SPEED / ALT. The sway panel's resting translation is the one
-- it has in third-person (the screen centre, 1920 x 1080 HUD units at 16:9), where it never moves.
-- The pitch ladder is left out: it's tied to the real horizon, not to the HUD.
local SWAY_WIDGETS = { 'mach', 'aoa', 'gmeter', 'overg', 'throttle', 'vsi', 'cue', 'cueSp1', 'cueSp2', 'flare', 'box', 'hint' }
local function followHudSway(mode)
    local dx, dy = 0, 0
    local prefix = VIEW_PREFIX[mode]
    local follow = prefix and cfg[prefix .. 'Sway'] ~= 0
    if (follow or mode == 'ThirdPerson') and valid(ui.swayPanel) then
        local t = try(function() local v = ui.swayPanel.RenderTransform.Translation; return { X = v.X, Y = v.Y } end)
        if t then
            if mode == 'ThirdPerson' then ui.swayRest = t end   -- where it rests (it never sways here)
            local rest = ui.swayRest or { X = 1920, Y = 1080 }
            if follow then dx, dy = t.X - rest.X, t.Y - rest.Y end
        end
    end
    local a = ui.swayApplied
    if a and math.abs(a.X - dx) < 0.05 and math.abs(a.Y - dy) < 0.05 then return end
    local offset = { X = dx, Y = dy }
    for _, key in ipairs(SWAY_WIDGETS) do
        local w = ui[key]
        if valid(w) then pcall(function() w:SetRenderTranslation(offset) end) end
    end
    ui.swayApplied = offset
end

local function tick()
    frame = frame + 1

    if ui.rebuild then
        ui.rebuild = false
        removeHud()
    end

    local pawn, isPlane = getPlayerPlane()
    if not (pawn and isPlane) then
        if placing then placing, placeTarget = false, 'compass'; saveSettings() end   -- mission ended mid-placement
        hideCompass()
        return
    end

    updateHeldKeys()

    -- The HUD is rebuilt for every mission; rebuild the tape whenever it's gone.
    if not (valid(ui.box) and valid(ui.anchor)) then
        ui.box = nil
        if not buildTape() then return end
        applyPlacement()
    end

    -- What shows depends on the camera view (checked every 3rd frame) and its settings.
    if frame % 3 == 0 or not ui.cameraMode then ui.cameraMode = getCameraMode(pawn) end
    showCompass(ui.cameraMode)
    local shown = ui.shown
    followHudSway(ui.cameraMode)   -- every frame, so the readouts move in step with SPEED / ALT

    if ui.mach and shown.mach then updateMach(pawn) end
    if ui.aoa and shown.aoa then updateAoA(pawn) end
    if (ui.gmeter and shown.gmeter) or (ui.overg and shown.overg) then computeG(pawn) end
    if ui.gmeter and shown.gmeter then updateGMeter() end
    if ui.overg and shown.overg then updateOverG(gstate.t or os.clock()) end
    if ui.throttle then updateThrottle(pawn) end   -- always, so its timing carries across views
    if ui.vsi and shown.vsi then updateVSI(pawn) end
    if ui.cueRows and shown.cue then updateWeaponCue(pawn) end
    if ui.flare and shown.flare then updateFlareCue(pawn) end

    if ui.ladder and shown.ladder then drawLadder(getAttitude(pawn)) end
    if not shown.compass then return end
    local heading = getHeading(pawn)
    if ui.lastHeading and math.abs(heading - ui.lastHeading) < 0.05 then return end
    ui.lastHeading = heading
    drawTape(heading)
end

do
    local lastError
    LoopInGameThreadWithDelay(math.max(1, math.floor(cfg.UpdateMs)), function()
        local ok, err = pcall(tick)
        if not ok and tostring(err) ~= lastError then
            lastError = tostring(err)
            log('Error: ' .. lastError)
        end
    end)
end

--------------------------------------------------------------------------------------------------
-- Optional in-game settings menu: "Simple Mod Settings" (AC8ModSettings).
-- If it's installed, this mod's main switches appear under Mod Settings in the main menu and the
-- pause menu; choices are saved by that framework, not in config.ini. Without it, nothing here
-- runs and config.ini works as before. Position and placement stay in config.ini / F7.
--------------------------------------------------------------------------------------------------

-- Menu field -> config.ini key. Booleans are stored as 1 / 0 in cfg.
local MENU_FIELDS = {
    { id = 'compass', key = 'ShowCompass', section = 'navigation', type = 'boolean', label = 'Compass',
      description = 'Heading tape above the crosshair. F9 toggles it for this session.' },
    { id = 'ladder', key = 'ShowLadder', section = 'navigation', type = 'boolean', label = 'Pitch ladder',
      description = 'Horizon and pitch rungs around the crosshair. F8 toggles it for this session.' },
    { id = 'waterline', key = 'ShowWaterline', section = 'navigation', type = 'boolean', label = 'Waterline (W)',
      description = 'Fixed W marking where the nose points.' },
    { id = 'ladder_opacity', key = 'LadderOpacity', section = 'navigation', type = 'number', label = 'Pitch ladder opacity',
      min = 0.2, max = 1, step = 0.05, control = 'slider' },

    { id = 'mach', key = 'ShowMach', section = 'flight', type = 'boolean', label = 'Mach number',
      description = 'Under SPEED. Your speed compared with the speed of sound at your altitude.' },
    { id = 'aoa', key = 'ShowAoA', section = 'flight', type = 'boolean', label = 'Angle of attack',
      description = 'Under Mach. Angle between the nose and where you are actually flying.' },
    { id = 'aoa_label', key = 'AoALabel', section = 'flight', type = 'enum', label = 'Angle of attack label',
      choices = { { value = 'alpha', label = 'Alpha symbol' }, { value = 'aoa', label = 'AOA' } },
      toCfg = function(v) return v == 'alpha' and 1 or 0 end,
      fromCfg = function(n) return n == 1 and 'alpha' or 'aoa' end },
    { id = 'gmeter', key = 'ShowGMeter', section = 'flight', type = 'boolean', label = 'G meter',
      description = 'Approximate, scaled for the arcade flight model. Not realistic, and not the game\'s raw G.' },
    { id = 'gmeter_scale', key = 'GMeterScale', section = 'gforce', type = 'number', label = 'G meter scale',
      description = 'Higher = more G shown for the same turn.',
      min = 0.05, max = 1, step = 0.01, control = 'slider' },
    { id = 'gmeter_knee', key = 'GMeterKnee', section = 'gforce', type = 'number', label = 'G meter exact up to',
      description = 'Exact up to this G, then bends smoothly toward the ceiling.',
      min = 3, max = 15, step = 0.1, control = 'slider' },
    { id = 'gmeter_max', key = 'GMeterMax', section = 'gforce', type = 'number', label = 'G meter ceiling',
      description = 'The G meter never reads above this. Keep it above "exact up to".',
      min = 5, max = 20, step = 0.1, control = 'slider' },
    { id = 'gmeter_smoothing', key = 'GMeterSmoothing', section = 'gforce', type = 'number', label = 'G meter smoothing (seconds)',
      description = 'Higher = steadier but slower. 0 = raw.',
      min = 0, max = 1, step = 0.05, control = 'slider' },
    { id = 'overg', key = 'ShowOverG', section = 'gforce', type = 'boolean', label = 'Over-G warning',
      description = 'OVERLOAD under the crosshair when the G meter holds the threshold.' },
    { id = 'overg_style', key = 'OverGStyle', section = 'gforce', type = 'enum', label = 'Over-G warning style',
      description = 'Steady, flashing, or steady first and then flashing (or HIGH OVERLOAD).',
      choices = { { value = 'steady', label = 'Steady' }, { value = 'flashing', label = 'Flashing' },
                  { value = 'two_stage', label = 'Steady, then flashing' },
                  { value = 'two_stage_high', label = 'Steady, then HIGH OVERLOAD' } },
      toCfg = function(v) return ({ steady = 0, flashing = 1, two_stage = 2, two_stage_high = 3 })[v] or 3 end,
      fromCfg = function(n) return ({ [0] = 'steady', [1] = 'flashing', [2] = 'two_stage' })[n] or 'two_stage_high' end },
    { id = 'overg_threshold', key = 'OverGThreshold', section = 'gforce', type = 'number', label = 'Over-G warning from (G)',
      description = 'G at which OVERLOAD appears. Keep it below the ceiling.',
      min = 3, max = 19.5, step = 0.1, control = 'slider' },
    { id = 'overg_hold', key = 'OverGHoldSeconds', section = 'gforce', type = 'number', label = 'Over-G warning after (seconds)',
      description = 'How long the G must stay there first. 0 = at once.',
      min = 0, max = 5, step = 0.1, control = 'slider' },
    { id = 'overg_severe', key = 'OverGSevere', section = 'gforce', type = 'number', label = 'Second stage from (G)',
      description = 'Two-stage styles. G at which it flashes / turns into HIGH OVERLOAD.',
      min = 3, max = 19.5, step = 0.1, control = 'slider' },
    { id = 'overg_severe_hold', key = 'OverGSevereHoldSeconds', section = 'gforce', type = 'number', label = 'Second stage after (seconds)',
      description = 'How long the G must stay there first. 0 = at once.',
      min = 0, max = 5, step = 0.1, control = 'slider' },
    { id = 'overg_flash_rate', key = 'OverGFlashRate', section = 'gforce', type = 'number', label = 'Over-G flashes per second',
      min = 0.5, max = 8, step = 0.1, control = 'slider' },
    { id = 'vsi', key = 'ShowVSI', section = 'flight', type = 'boolean', label = 'Vertical speed',
      description = 'Above ALT. Climbing (+) or sinking (-).' },
    { id = 'vsi_units', key = 'VSIUnits', section = 'flight', type = 'enum', label = 'Vertical speed units',
      choices = { { value = 'mps', label = 'm/s' }, { value = 'fpm', label = 'ft/min' } },
      toCfg = function(v) return v == 'fpm' and 1 or 0 end,
      fromCfg = function(n) return n == 1 and 'fpm' or 'mps' end },
    { id = 'afterburner', key = 'ShowThrottle', section = 'flight', type = 'boolean', label = 'Afterburner (A/B)',
      description = 'Boxed A/B above SPEED while the afterburner is lit.' },
    { id = 'flight_size', key = 'GMeterSize', section = 'flight', type = 'integer', label = 'Flight data text size',
      min = 20, max = 60, step = 1 },

    { id = 'weapon_cue', key = 'ShowWeaponCue', section = 'weapons', type = 'boolean', label = 'Weapon status',
      description = 'Under ALT. RDY / RLD with the reload time, or OUT.' },
    { id = 'all_weapons', key = 'ShowAllWeapons', section = 'weapons', type = 'boolean', label = 'Show all weapons',
      description = '[ON] MSL and each special weapon on its own line, > on the selected one. [OFF] Selected weapon only.' },
    { id = 'unselected_count', key = 'UnselectedCount', section = 'weapons', type = 'boolean', label = 'Count on unselected weapons',
      description = 'Needs Show all weapons. [ON] Every line shows its count. [OFF] Only the selected weapon.' },
    { id = 'hide_empty', key = 'HideEmptyWeapons', section = 'weapons', type = 'boolean', label = 'Hide empty weapons',
      description = 'Needs Show all weapons. [ON] Empty weapons disappear when not selected. [OFF] They show OUT.' },
    { id = 'reload_count', key = 'ReloadCount', section = 'weapons', type = 'boolean', label = 'Count while reloading',
      description = '[ON] RLD 0/2 12.4   [OFF] RLD 12.4' },
    { id = 'custom_names', key = 'CustomWeaponNames', section = 'weapons', type = 'boolean', label = 'Custom weapon names',
      description = '[ON] Your names from [WeaponNames] in config.ini. [OFF] The game\'s names.' },
    { id = 'flare_cue', key = 'ShowFlareCue', section = 'weapons', type = 'boolean', label = 'Flare status',
      description = 'Under the weapons. RDY / RLD with the reload time, or OUT.' },
    { id = 'weapon_size', key = 'WeaponCueSize', section = 'weapons', type = 'integer', label = 'Weapon text size',
      min = 20, max = 60, step = 1 },
    { id = 'flash_seconds', key = 'FlashSeconds', section = 'weapons', type = 'number', label = 'OUT warning flash (seconds)',
      description = 'How long OUT flashes. 0 = no flashing.', min = 0, max = 10, step = 0.1, control = 'slider' },

}

-- One section per camera view, with a switch for each part (see VIEW_ITEMS) and for the sway.
for _, view in ipairs({
    { prefix = 'Cockpit', id = 'cockpit', name = 'cockpit view' },
    { prefix = 'FirstPerson', id = 'first_person', name = 'first-person (HUD only) view' },
}) do
    for _, item in ipairs(VIEW_ITEMS) do
        MENU_FIELDS[#MENU_FIELDS + 1] = {
            id = view.id .. '_' .. item.key, key = view.prefix .. item.name, section = view.id,
            type = 'boolean', label = item.label,
            description = 'Also show it in the ' .. view.name .. '. It must be on in its own section too.',
        }
    end
    MENU_FIELDS[#MENU_FIELDS + 1] = {
        id = view.id .. '_sway', key = view.prefix .. 'Sway', section = view.id, type = 'boolean',
        label = 'Sway with the HUD',
        description = '[ON] Sways with SPEED / ALT, like the game\'s HUD. [OFF] Stays still.',
    }
end

local function menuValue(f, n)
    if f.fromCfg then return f.fromCfg(n) end
    if f.type == 'boolean' then return n ~= 0 end
    if f.type == 'number' or f.type == 'integer' then
        -- The menu only accepts values inside its range and on its step grid.
        local steps = math.floor((math.max(f.min, math.min(f.max, n)) - f.min) / f.step + 0.5)
        local v = f.min + steps * f.step
        if f.type == 'integer' then return math.floor(v + 0.5) end
        return math.floor(v * 1000 + 0.5) / 1000
    end
    return n
end

local function cfgValue(f, v)
    if f.toCfg then return f.toCfg(v) end
    if f.type == 'boolean' then return v and 1 or 0 end
    return v
end

local function attachSettings()
    local ok, Settings = pcall(require, 'AC8ModSettings')
    if not ok or type(Settings) ~= 'table' then return end   -- not installed: config.ini only
    local compatible = Settings.apiVersion == 1
        or (type(Settings.supportsApi) == 'function' and Settings.supportsApi(1))
    if not compatible then log('Mod Settings found, but its API version is not supported; using config.ini'); return end

    local features = Settings.features or {}
    local applyMode = features.runtimeApplyMode and 'runtime' or 'mainMenu'
    -- Bring config.ini values the menu can't show (out of range / between steps) onto its grid,
    -- so what read() reports is what the mod uses.
    for _, f in ipairs(MENU_FIELDS) do cfg[f.key] = cfgValue(f, menuValue(f, cfg[f.key])) end
    local settings = {}
    for _, f in ipairs(MENU_FIELDS) do
        local s = { id = f.id, label = f.label, description = f.description, type = f.type,
                    default = menuValue(f, cfg[f.key]), applyMode = applyMode,
                    pauseEditable = features.pauseMenu == true or nil,
                    section = features.sections and f.section or nil }
        if f.type == 'number' or f.type == 'integer' then
            s.min, s.max, s.step = f.min, f.max, f.step
            if f.control and features.sliders then s.control = f.control end
        elseif f.type == 'enum' then
            s.choices = f.choices
        end
        settings[#settings + 1] = s
    end

    local sections = features.sections and {
        { id = 'navigation', label = 'COMPASS AND PITCH LADDER' },
        { id = 'flight', label = 'FLIGHT DATA' },
        { id = 'gforce', label = 'G METER AND OVER-G' },
        { id = 'weapons', label = 'WEAPONS' },
        { id = 'cockpit', label = 'COCKPIT VIEW' },
        { id = 'first_person', label = 'FIRST-PERSON VIEW' },
    } or nil

    local attached, result = pcall(Settings.attach, {
        id = 'ball09.third_person_flight_hud',
        name = 'Flight HUD Additions',
        schemaVersion = 1,
        sections = sections,
        settings = settings,
        read = function()
            local values = {}
            for _, f in ipairs(MENU_FIELDS) do values[f.id] = menuValue(f, cfg[f.key]) end
            return values
        end,
        onChanged = function(values, context)
            local changed = false
            for _, f in ipairs(MENU_FIELDS) do
                local v = values[f.id]
                if v ~= nil then
                    local n = cfgValue(f, v)
                    if cfg[f.key] ~= n then cfg[f.key], changed = n, true end
                end
            end
            -- The menu is the saved choice now: the compass / ladder follow it again, even if
            -- F8 / F9 hid them for this session.
            syncLive()
            ui.visible = nil                        -- re-apply what's shown on the next tick
            if changed then ui.rebuild = true end   -- rebuilt on the game thread's next tick
            return 'Applied'
        end,
    })
    if attached then
        settingsHandle = result
        log('Mod Settings menu connected')
    else
        log('Mod Settings integration failed: ' .. tostring(result))
    end
end

do
    local ok, err = pcall(attachSettings)
    if not ok then log('Mod Settings integration failed: ' .. tostring(err)) end
end

log(string.format('Ready v1.4.0 (%d px tape, %d degrees visible, F7 to place)', WIDTH, cfg.SpanDeg))
