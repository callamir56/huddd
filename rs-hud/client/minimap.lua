-- Radar visibility, optional square shape, and hiding GTA's own HUD bits.

local truthy = HUD.truthy

-- { posX, posY, sizeX, sizeY } for components aligned left / bottom
local DEFAULT_LAYOUT = {
    minimap      = { -0.0045, 0.002, 0.150, 0.188888 },
    minimap_mask = { 0.020, 0.032, 0.111, 0.159 },
    minimap_blur = { -0.03, 0.022, 0.266, 0.237 },
}

-- square map positions that are widely used in the FiveM community (credit: Dalrae)
local SQUARE_LAYOUT = {
    minimap      = { 0.0, -0.047, 0.1638, 0.183 },
    minimap_mask = { 0.0, 0.0, 0.128, 0.20 },
    minimap_blur = { -0.01, 0.025, 0.262, 0.300 },
}

local maskTxd = nil
local squareApplied = false

local function applyLayout(layout, offsetX)
    for name, p in pairs(layout) do
        SetMinimapComponentPosition(name, 'L', 'B', p[1] + offsetX, p[2], p[3], p[4])
    end
end

local function wideScreenOffset()
    local width, height = GetActiveScreenResolution()
    local reference, aspect = 16 / 9, width / height
    if aspect > reference then return (reference - aspect) / 3.6 - 0.008 end
    return 0.0
end

function HUD.loadMinimap()
    if not Config.Minimap.square or Config.Minimap.show == 'never' then return end

    if not maskTxd then
        maskTxd = ('rshud_map_%d'):format(GetGameTimer())
        CreateRuntimeTextureFromImage(CreateRuntimeTxd(maskTxd), 'mask', 'assets/minimap_mask.png')
    end

    AddReplaceTexture('platform:/textures/graphics', 'radarmasksm', maskTxd, 'mask')
    AddReplaceTexture('platform:/textures/graphics', 'radarmask1g', maskTxd, 'mask')
    SetMinimapClipType(0)
    applyLayout(SQUARE_LAYOUT, wideScreenOffset())
    SetBlipAlpha(GetNorthRadarBlip(), 0)
    squareApplied = true

    -- toggling the big map makes the game re-read the positions
    SetBigmapActive(true, false)
    Wait(50)
    SetBigmapActive(false, false)
end

function HUD.restoreMinimap()
    if not squareApplied then return end
    RemoveReplaceTexture('platform:/textures/graphics', 'radarmasksm')
    RemoveReplaceTexture('platform:/textures/graphics', 'radarmask1g')
    applyLayout(DEFAULT_LAYOUT, 0.0)
    SetBlipAlpha(GetNorthRadarBlip(), 255)
    SetBigmapActive(true, false)
    SetBigmapActive(false, false)
    squareApplied = false
end

function HUD.updateRadar()
    if not HUD.loaded then return end
    local mode = Config.Minimap.show
    DisplayRadar(HUD.visible and (mode == 'always' or (mode == 'vehicle' and HUD.inVehicle)))
end

CreateThread(function()
    local scaleform = RequestScaleformMovie('minimap')
    while not truthy(HasScaleformMovieLoaded(scaleform)) do Wait(100) end

    while true do
        if HUD.loaded and HUD.visible then
            -- GTA's vehicle, area, vehicle class and street name popups
            HideHudComponentThisFrame(6)
            HideHudComponentThisFrame(7)
            HideHudComponentThisFrame(8)
            HideHudComponentThisFrame(9)
            -- health and armour bars under the minimap (the HUD shows them itself)
            BeginScaleformMovieMethod(scaleform, 'SETUP_HEALTH_ARMOUR')
            ScaleformMovieMethodAddParamInt(3)
            EndScaleformMovieMethod()
            Wait(0)
        else
            Wait(500)
        end
    end
end)
