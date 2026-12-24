--[[
    Third-Person Flight HUD for ACE COMBAT 8                                     v1.1.0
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
    - Read-only: it only reads the aircraft's direction and changes nothing in the game.
    - Player placement: press F7 in flight, hold T/F/G/H to move, hold + / - to resize,
      R to reset, F7 again to save. F8 shows / hides the pitch ladder, F9 the compass.
      Settings live in config.ini next to this folder.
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
    ShowInCockpit     = 0,   -- the cockpit view has its own compass
    ShowInFirstPerson = 0,   -- so does the first-person (HUD only) view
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
    ShowWaterline     = 1,   -- the fixed "W" marking where the nose points
    WaterlineOffsetY  = 0,   -- move it below (+) / above (-) the ladder's centre (the crosshair)
    UpdateMs     = 16,
}

local function loadConfig()
    local f = io.open(CONFIG, 'r')
    if not f then log('config.ini not found, using defaults'); return end
    local text = f:read('*a'):gsub('^\239\187\191', '')   -- strip a UTF-8 BOM if present
    f:close()
    for raw in text:gmatch('[^\r\n]+') do
        local line = raw:match('^%s*(.-)%s*$')
        if line ~= '' and not line:match('^[#;%[]') then
            local key, value = line:match('^(%w+)%s*=%s*(%-?[%d%.]+)$')
            if key and cfg[key] ~= nil and tonumber(value) then
                cfg[key] = tonumber(value)
            else
                log('Ignoring unknown config line: ' .. line)
            end
        end
    end
end

-- Writes PosX / PosY / Scale / ShowCompass / ShowLadder back into config.ini, keeping every other
-- line and comment as is.
local SAVED_KEYS = { 'PosX', 'PosY', 'Scale', 'ShowCompass', 'ShowLadder' }
local function saveSettings()
    cfg.PosX  = math.floor(cfg.PosX + 0.5)
    cfg.PosY  = math.floor(cfg.PosY + 0.5)
    cfg.Scale = math.floor(cfg.Scale * 100 + 0.5) / 100
    local values = {
        PosX       = string.format('%d', cfg.PosX),
        PosY       = string.format('%d', cfg.PosY),
        Scale      = string.format('%.2f', cfg.Scale),
        ShowCompass = cfg.ShowCompass ~= 0 and '1' or '0',
        ShowLadder = cfg.ShowLadder ~= 0 and '1' or '0',
    }

    local text = ''
    local f = io.open(CONFIG, 'r')
    if f then text = f:read('*a'); f:close() end

    local lines, written = {}, {}
    for line in (text .. '\n'):gmatch('([^\n]*)\n') do
        line = line:gsub('\r$', '')
        local key = line:match('^%s*(%w+)%s*=')
        if key and values[key] then
            line = key .. ' = ' .. values[key]
            written[key] = true
        end
        lines[#lines + 1] = line
    end
    while #lines > 0 and lines[#lines] == '' do lines[#lines] = nil end
    for _, key in ipairs(SAVED_KEYS) do
        if not written[key] then lines[#lines + 1] = key .. ' = ' .. values[key] end
    end

    local out = io.open(CONFIG, 'w')
    if not out then log('Could not write config.ini'); return end
    out:write(table.concat(lines, '\n'), '\n')   -- text mode: Windows adds the \r itself
    out:close()
    log(string.format('Settings saved: PosX=%d PosY=%d Scale=%.2f ShowCompass=%s ShowLadder=%s',
        cfg.PosX, cfg.PosY, cfg.Scale, values.ShowCompass, values.ShowLadder))
end

loadConfig()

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

local function hiddenInView(mode)
    return (mode == 'Cockpit' and cfg.ShowInCockpit == 0)
        or (mode == 'FirstPerson' and cfg.ShowInFirstPerson == 0)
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
        ui.hint, ui.hintSlot = hint, slot
    end)

    -- Always built, so F8 can show it at any time; ShowLadder only decides whether it's visible.
    ui.ladder, ui.waterline = nil, nil
    local ok, err = pcall(buildLadder, root, newWidget)
    if not ok then log('Pitch ladder failed: ' .. tostring(err)) end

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

local placing = false

local function applyPlacement()
    if valid(ui.boxSlot) then
        pcall(function() ui.boxSlot:SetPosition({ X = cfg.PosX, Y = cfg.PosY }) end)
    end
    if valid(ui.box) then
        pcall(function() ui.box:SetRenderScale({ X = cfg.Scale, Y = cfg.Scale }) end)
    end
    if valid(ui.hintSlot) then
        pcall(function() ui.hintSlot:SetPosition({ X = cfg.PosX, Y = cfg.PosY + HEIGHT * cfg.Scale + 6 }) end)
    end
    if valid(ui.hint) then
        pcall(function() ui.hint:SetVisibility(placing and VIS_HIT_TEST_INVISIBLE or VIS_COLLAPSED) end)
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
    cfg.PosX = cfg.PosX + dx * speed * dt
    cfg.PosY = cfg.PosY + dy * speed * dt
    if ds ~= 0 then cfg.Scale = clampScale(cfg.Scale + ds * 0.6 * dt) end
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
    placing = not placing
    if placing and cfg.ShowCompass == 0 then   -- can't place it while it's hidden: bring it back
        cfg.ShowCompass, ui.lastHeading = 1, nil
        if ui.visible then setTapeVisible(true) end
    end
    if not placing then saveSettings() end
    applyPlacement()
end

local function resetPlacement()
    if not placing then return end
    cfg.PosX, cfg.PosY, cfg.Scale = DEFAULT_PLACEMENT.PosX, DEFAULT_PLACEMENT.PosY, DEFAULT_PLACEMENT.Scale
    applyPlacement()
end

-- One step per key press: only used when held keys can't be read.
local function stepMove(dx, dy)
    return onKey(function()
        if not placing or heldInputWorks then return end
        cfg.PosX = cfg.PosX + dx * cfg.MoveStep
        cfg.PosY = cfg.PosY + dy * cfg.MoveStep
        applyPlacement()
    end)
end

local function stepResize(d)
    return onKey(function()
        if not placing or heldInputWorks then return end
        cfg.Scale = clampScale(math.floor((cfg.Scale + d) * 20 + 0.5) / 20)
        applyPlacement()
    end)
end

-- F8: show / hide the pitch ladder (saved, so it stays that way next time).
local function toggleLadder()
    cfg.ShowLadder = cfg.ShowLadder ~= 0 and 0 or 1
    if ui.visible then setLadderVisible(cfg.ShowLadder ~= 0) end
    ui.ladderPitch, ui.ladderRoll = nil, nil   -- redraw from scratch when it comes back
    saveSettings()
end

-- F9: show / hide the compass (saved). Hiding it also leaves placement mode.
local function toggleCompass()
    cfg.ShowCompass = cfg.ShowCompass ~= 0 and 0 or 1
    if cfg.ShowCompass == 0 and placing then
        placing = false
        applyPlacement()   -- hides the help line
    end
    if ui.visible then setTapeVisible(cfg.ShowCompass ~= 0) end
    ui.lastHeading = nil   -- redraw from scratch when it comes back
    saveSettings()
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

local function hideCompass()
    if ui.visible ~= false then
        if valid(ui.box) then pcall(function() ui.box:SetVisibility(VIS_COLLAPSED) end) end
        if valid(ui.hint) then pcall(function() ui.hint:SetVisibility(VIS_COLLAPSED) end) end
        setLadderVisible(false)
    end
    ui.visible = false
end

local function showCompass()
    if ui.visible == true then return end
    setTapeVisible(cfg.ShowCompass ~= 0)
    setLadderVisible(cfg.ShowLadder ~= 0)
    if placing and valid(ui.hint) then pcall(function() ui.hint:SetVisibility(VIS_HIT_TEST_INVISIBLE) end) end
    ui.visible = true
end

local function tick()
    frame = frame + 1

    local pawn, isPlane = getPlayerPlane()
    if not (pawn and isPlane) then
        if placing then placing = false; saveSettings() end   -- mission ended mid-placement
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

    -- Hidden in camera views that already have a compass (checked every 3rd frame).
    if frame % 3 == 0 then ui.hiddenByView = hiddenInView(getCameraMode(pawn)) end
    if ui.hiddenByView then hideCompass(); return end
    showCompass()

    if ui.ladder and cfg.ShowLadder ~= 0 then drawLadder(getAttitude(pawn)) end

    if cfg.ShowCompass == 0 then return end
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

log(string.format('Ready v1.1.0 (%d px tape, %d degrees visible, F7 to place)', WIDTH, cfg.SpanDeg))
