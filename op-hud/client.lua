-- =====================================================
--  decrypted by https://discord.gg/6NCbAv2VNK 𝐀𝐤 𝐋𝐞𝐚𝐤𝐬 
--      Cleaned By Said Ak Using Claude Sonnet 4.6
-- =====================================================

local QBCore = exports["qb-core"]:GetCoreObject()

-- Global state
local hudHidden        = false   -- true when HUD is manually hidden
local hudInitialized   = false   -- true once the HUD has been set up for the player
local hunger           = nil
local thirst           = nil
local streetName       = nil
local stamina          = nil
local oxygen           = nil
local alcoholLevel     = nil
local isOxygenVisible  = false
local inVehicle        = false   -- tracks whether minimap is in vehicle mode
local seatbeltOn       = false   -- seatbelt toggle state
local inCarVehicle     = false   -- whether ped is in a land vehicle

-- Seatbelt speed tracking: [1]=current speed, [2]=previous speed
local speedHistory    = {}
-- Velocity tracking: [1]=current velocity, [2]=previous velocity
local velocityHistory = {}

-- Progress bar state
local progressActive  = false
local progressOptions = nil
local progressProp    = nil

-- ============================================================
-- INITIALIZATION
-- ============================================================

-- Wait for the resource to fully start before setting up the HUD
AddEventHandler("onResourceStart", function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end

    Wait(1500)

    -- Poll until the player has a valid server ID
    while not hudInitialized do
        local serverId = GetPlayerServerId(PlayerId())
        if serverId ~= nil then
            PlayerData = QBCore.Functions.GetPlayerData()

            SendNUIMessage({
                action        = "settings_apply",
                fuelDisp      = Config.FuelDisplay,
                cornerTop     = Config.ServerName,
                cornerDiscord = Config.DiscordLink,
                defSettings   = Config.DefaultSettings,
                logo          = Config.ServerLogo,
                id            = PlayerData.identifier,
                language      = Config.Language,
                alcohol       = Config.AlcoholStatus,
                url           = Config.fontAwesomeUrl,
                seatbelt      = Config.SeatBelt,
            })

            SendNUIMessage({ action = "hud_display" })

            hudInitialized = true
            LoadMinimap()
        end
        Wait(500)
    end
end)

-- Player loaded event: refresh player data and re-apply HUD settings
AddEventHandler("QBCore:Client:OnPlayerLoaded", function()
    PlayerData = QBCore.Functions.GetPlayerData()

    SendNUIMessage({
        action        = "settings_apply",
        fuelDisp      = Config.FuelDisplay,
        cornerTop     = Config.ServerName,
        cornerDiscord = Config.DiscordLink,
        defSettings   = Config.DefaultSettings,
        logo          = Config.ServerLogo,
        id            = PlayerData.citizenid,
        language      = Config.Language,
        alcohol       = Config.AlcoholStatus,
        url           = Config.fontAwesomeUrl,
        seatbelt      = Config.SeatBelt,
    })

    SendNUIMessage({ action = "hud_display" })

    hudInitialized = true

    Wait(3200)
    LoadMinimap()
end)

-- Real-time hunger/thirst updates (same as jg-hud)
RegisterNetEvent("hud:client:UpdateNeeds")
AddEventHandler("hud:client:UpdateNeeds", function(newHunger, newThirst)
    hunger = math.max(0, math.min(100, newHunger or 0))
    thirst = math.max(0, math.min(100, newThirst or 0))
end)

-- ============================================================
-- MINIMAP
-- ============================================================

-- Set up the square minimap, replace mask textures, and position components
function LoadMinimap()
    RequestStreamedTextureDict("squaremap", false)

    if not HasStreamedTextureDictLoaded("squaremap") then
        Wait(150)
    end

    SetMinimapClipType(0)
    AddReplaceTexture("platform:/textures/graphics", "radarmasksm",  "squaremap", "radarmasksm")
    AddReplaceTexture("platform:/textures/graphics", "radarmask1g",  "squaremap", "radarmasksm")

    SetMinimapComponentPosition("minimap",      "L", "B", -0.0045, -0.02,  0.15,    0.188888)
    SetMinimapComponentPosition("minimap_mask", "L", "B",  0.02,    0.032, 0.111,   0.159)
    SetMinimapComponentPosition("minimap_blur", "L", "B", -0.03,    0.022, 0.266,   0.237)

    SetBlipAlpha(GetNorthRadarBlip(), 0)

    SetRadarBigmapEnabled(true, false)
    SetMinimapClipType(0)
    Wait(0)
    SetRadarBigmapEnabled(false, false)
    Wait(50)

    setMiniMapUI()
end

-- Send minimap anchor/dimensions to NUI so the UI can align itself
function setMiniMapUI()
    local anchor = GetMinimapAnchor()
    local screenW, screenH = GetActiveScreenResolution()

    anchor.width  = anchor.width  * screenW
    anchor.height = anchor.height * screenH
    anchor.x      = anchor.x     * screenW
    anchor.y      = anchor.y     * screenH

    SendNUIMessage({ action = "aspectRatio", minimap = anchor })
end

-- Periodically recalculate minimap position (e.g. on resolution/safe-zone changes)
Citizen.CreateThread(function()
    while true do
        Wait(5000)
        setMiniMapUI()
    end
end)

-- ============================================================
-- GetMinimapAnchor - compute minimap bounds in normalised coords
-- ============================================================
function GetMinimapAnchor()
    local safeZone         = GetSafeZoneSize()
    local safeOffsetX      = 0.05
    local safeOffsetY      = 0.05
    local aspectRatio      = GetAspectRatio(0)
    local screenW, screenH = GetActiveScreenResolution()

    local scaleX = 1.0 / screenW
    local scaleY = 1.0 / screenH

    local anchor = {
        scalesX = scaleX,
        scalesY = scaleY,
    }

    anchor.width  = scaleX * (screenW / (4 * aspectRatio))
    anchor.height = scaleY * (screenH / 5.674)

    local safeDelta = math.abs(safeZone - 1.0) * 10
    anchor.left_x  = scaleX * screenW * (safeOffsetX * safeDelta)
    anchor.bottom_y = 1.0 - (scaleY * screenH * (safeOffsetY * safeDelta))
    anchor.right_x  = anchor.left_x  + anchor.width
    anchor.top_y    = anchor.bottom_y - anchor.height

    anchor.x     = anchor.left_x
    anchor.y     = anchor.top_y
    anchor.xunit = scaleX
    anchor.yunit = scaleY

    return anchor
end

-- ============================================================
-- STATUS UPDATE (health, armour, food, water, stamina, alcohol)
-- ============================================================

Citizen.CreateThread(function()
    while true do
        local playerId = PlayerId()
        local ped      = PlayerPedId()

        PlayerData = QBCore.Functions.GetPlayerData()

        -- Hunger & thirst from metadata
        if PlayerData.metadata ~= nil then
            hunger = PlayerData.metadata.hunger
            thirst = PlayerData.metadata.thirst
        else
            hunger = 20
            thirst = 20
        end

        -- Alcohol (optional)
        if Config.AlcoholStatus then
            alcoholLevel = getPlayerAlcohol(playerId)
        else
            alcoholLevel = false
        end

        SendNUIMessage({
            action  = "status_update",
            hp      = GetEntityHealth(ped) - 100,
            armour  = getArmour(ped),
            food    = hunger,
            water   = thirst,
            stamina = getPlayerStamina(playerId),
            alcohol = alcoholLevel,
        })

        -- Toggle HUD visibility with pause menu
        if IsPauseMenuActive() then
            if not hudHidden then
                hudHidden = true
                SendNUIMessage({ action = "hide_hud" })
            end
        else
            if hudHidden then
                hudHidden = false
                SendNUIMessage({ action = "show_hud" })
            end
        end

        Wait(2000)
    end
end)

-- ============================================================
-- OXYGEN (shown when player is in water)
-- ============================================================

Citizen.CreateThread(function()
    while true do
        local delay = 1500
        local ped   = PlayerPedId()

        if IsEntityInWater(ped) == 1 then
            delay = 1

            SendNUIMessage({
                action = "update_oxygen",
                value  = getOxygen(PlayerId()),
            })

            if not isOxygenVisible then
                isOxygenVisible = true
                SendNUIMessage({ action = "show_oxygen" })
            end
        else
            if isOxygenVisible then
                isOxygenVisible = false
                SendNUIMessage({ action = "hide_oxygen" })
            end
        end

        Wait(delay)
    end
end)

-- ============================================================
-- HIDE DEFAULT GTA HUD COMPONENTS
-- Hides the built-in street name, area name, vehicle name etc.
-- so they don't overlap with the custom op-hud display
-- ============================================================

CreateThread(function()
    while true do
        HideHudComponentThisFrame(6)  -- VEHICLE_NAME
        HideHudComponentThisFrame(7)  -- AREA_NAME
        HideHudComponentThisFrame(9)  -- STREET_NAME
        Wait(0)
    end
end)

-- ============================================================
-- VOICE / PROXIMITY
-- ============================================================

CreateThread(function()
    while true do
        local playerId = PlayerId()

        SendNUIMessage({
            action   = "voice_update",
            talking  = NetworkIsPlayerTalking(playerId),
            voicelev = LocalPlayer.state.proximity.mode,
        })

        Wait(300)
    end
end)

-- ============================================================
-- VEHICLE SPEED & RPM
-- ============================================================

CreateThread(function()
    while true do
        local ped   = PlayerPedId()
        local delay = 1000

        if IsPedInAnyVehicle(ped) then
            delay = 60
            local vehicle = GetVehiclePedIsUsing(ped)

            SendNUIMessage({
                action = "speed_update",
                speed  = GetEntitySpeed(vehicle),
                rpm    = GetVehicleCurrentRpm(vehicle),
            })
        end

        Wait(delay)
    end
end)

-- ============================================================
-- VEHICLE HUD (street name, fuel, engine state, radar toggle)
-- ============================================================

CreateThread(function()
    while true do
        local ped   = PlayerPedId()
        local delay = 1000

        if IsPedInAnyVehicle(ped) then
            delay = 350

            -- Show/hide radar based on camera mode
            if hudHidden == false then
                DisplayRadar(true)
            else
                DisplayRadar(false)
            end

            SendNUIMessage({ action = "show_vehicle" })

            local vehicle = GetVehiclePedIsUsing(ped)
            local coords  = GetEntityCoords(vehicle)

            -- Get street name
            local streetHash, crossingHash = GetStreetNameAtCoord(coords.x, coords.y, coords.z, 0)
            streetName = GetStreetNameFromHashKey(streetHash)
            local crossingName = GetStreetNameFromHashKey(crossingHash)
            if crossingName and crossingName ~= "" then
                streetName = streetName .. " & " .. crossingName
            end

            -- Get fuel level
            local fuel = 0
            if Config.FuelSystem == "default" then
                fuel = GetVehicleFuelLevel(vehicle)
            elseif Config.FuelSystem == "okokgasstation" then
                fuel = exports.okokGasStation:GetFuel(vehicle)
            end

            SendNUIMessage({
                action = "vehicle_update",
                street = streetName,
                engine = GetIsVehicleEngineRunning(vehicle),
                fuel   = fuel,
            })
        else
            SendNUIMessage({ action = "hide_vehicle" })

            if not Config.AlwaysDisplayRadar then
                DisplayRadar(false)
            end
        end

        Wait(delay)
    end
end)

-- ============================================================
-- CAMERA / HUD TOGGLE COMMAND
-- ============================================================

RegisterCommand("cam", function()
    if hudHidden == false then
        hudHidden = true
        SendNUIMessage({ action = "hide_hud" })
    elseif hudHidden == true then
        hudHidden = false
        SendNUIMessage({ action = "show_hud" })
    end
end)

-- Network event to toggle HUD from server
RegisterNetEvent("op-hud:toggleHud")
AddEventHandler("op-hud:toggleHud", function(show)
    if show then
        hudHidden = false
        SendNUIMessage({ action = "show_hud" })
    else
        hudHidden = true
        SendNUIMessage({ action = "hide_hud" })
    end
end)

-- ============================================================
-- SETTINGS COMMAND
-- ============================================================

RegisterCommand(Config.SettingsCommand, function()
    openSettings()
end, false)

local settingsOpen = false

function openSettings()
    settingsOpen = true
    SendNUIMessage({ action = "show_hud" })
    SendNUIMessage({ action = "open_settings" })
    SetNuiFocus(true, true)
end

function closeSettings()
    settingsOpen = false
    SetNuiFocus(false, false)
end

RegisterNUICallback("close_settings", function(data, cb)
    closeSettings()
    cb("ok")
end)

-- ============================================================
-- OX INVENTORY INTEGRATION
-- Detects when NUI focus is taken (inventory open) and released
-- (inventory close) to properly show/hide the HUD
-- ============================================================

CreateThread(function()
    local wasFocused = false
    while true do
        Wait(300)
        if settingsOpen then goto continue end
        local isFocused = IsNuiFocused()
        if isFocused and not wasFocused then
            -- Something (e.g. ox_inventory) took NUI focus
            wasFocused = true
            SendNUIMessage({ action = "hide_hud" })
        elseif not isFocused and wasFocused then
            -- NUI focus released (inventory closed)
            wasFocused = false
            if not hudHidden then
                SendNUIMessage({ action = "show_hud" })
            end
        end
        ::continue::
    end
end)

-- ============================================================
-- SEATBELT HELPERS
-- ============================================================

-- Returns true if the vehicle class supports a seatbelt
local seatbeltClasses = {
    [0]=true,[1]=true,[2]=true,[3]=true,[4]=true,
    [5]=true,[6]=true,[7]=true,[9]=true,[10]=true,
    [11]=true,[12]=true,[17]=true,[18]=true,[19]=true,[20]=true
}

function IsCar(vehicle)
    return seatbeltClasses[GetVehicleClass(vehicle)] or false
end

-- Sets GTA's built-in fly-through-windscreen flag on the ped
local function setEjectable(ped, ejectable)
    local minSpeed = ejectable and 15.0 or 9999.0
    local minConverted = minSpeed / 2.237
    SetFlyThroughWindscreenParams(minConverted, 0.0, 0.0, 10.0)
    SetPedConfigFlag(ped, 32, ejectable)
end

-- ============================================================
-- SEATBELT SYSTEM
-- ============================================================

Citizen.CreateThread(function()
    if not Config.SeatBelt then return end

    while true do
        local delay   = 1000
        local ped     = PlayerPedId()
        local vehicle = GetVehiclePedIsIn(ped, false)

        if vehicle ~= 0 and IsCar(vehicle) then
            delay = 1
            inCarVehicle = true

            -- Disable exit-vehicle controls when seatbelt is on
            if seatbeltOn then
                DisableControlAction(0,  75, true)
                DisableControlAction(27, 75, true)
            end

            -- Toggle seatbelt with the B key
            if IsControlJustReleased(0, 29) then
                seatbeltOn = not seatbeltOn
                setEjectable(ped, not seatbeltOn)
                if seatbeltOn then
                    SendNUIMessage({ action = "seatbelt_on" })
                else
                    SendNUIMessage({ action = "seatbelt_off" })
                end
            end
        else
            if inCarVehicle then
                -- Player left vehicle: reset state
                inCarVehicle = false
                seatbeltOn   = false
                setEjectable(ped, false)
            end
        end

        Wait(delay)
    end
end)

-- ============================================================
-- PROGRESS BAR
-- ============================================================

progressActive  = false
progressOptions = nil
progressProp    = nil

-- Start a progress bar
AddEventHandler("op-hud:startProgress", function(duration, label, options)
    if progressActive == false then
        progressActive  = true
        progressOptions = options
        progressOptions.time = duration

        local ped = PlayerPedId()

        SendNUIMessage({
            action      = "start_progressbar",
            time        = duration,
            description = label,
        })

        -- Play animation if provided
        if progressOptions.anim then
            RequestAnimDict(progressOptions.anim.dict)
            while not HasAnimDictLoaded(progressOptions.anim.dict) do
                Citizen.Wait(1)
            end

            local animDuration = tonumber(duration) * 1000
            TaskPlayAnim(ped,
                progressOptions.anim.dict,
                progressOptions.anim.lib,
                1.0, 1.0,
                animDuration,
                1, 1.0,
                false, false, false)

            RemoveAnimDict(progressOptions.anim.dict)
        end

        -- Attach prop if provided
        if progressOptions.prop then
            progressProp = CreateObject(
                GetHashKey(progressOptions.prop),
                0, 0, 0,
                true, true, true)

            AttachEntityToEntity(
                progressProp, ped,
                GetPedBoneIndex(ped, 57005),
                0.4, 0, 0,
                0, 270.0, 60.0,
                true, true, false, true, 1, true)

            SetModelAsNoLongerNeeded(progressProp)
        end

        -- Freeze player if requested
        if progressOptions.freeze then
            FreezeEntityPosition(ped, progressOptions.freeze)
        end
    end
end)

-- Cancel the active progress bar
AddEventHandler("op-hud:cancelProgressbar", function()
    if progressActive == true then
        local ped = PlayerPedId()
        progressActive = false

        if progressOptions.onCancel then progressOptions.onCancel() end

        if progressOptions.freeze then
            FreezeEntityPosition(ped, false)
        end

        if progressOptions.prop then
            DeleteEntity(progressProp)
        end

        if progressOptions.anim then
            ClearPedTasks(ped)
        end

        progressOptions = nil
        SendNUIMessage({ action = "stop_progressbar" })
    end
end)

-- NUI callback: progress bar finished naturally
RegisterNUICallback("progressbarFinish", function(data, cb)
    local ped = PlayerPedId()

    if progressOptions.onFinish then progressOptions.onFinish() end

    ClearPedTasks(ped)

    if progressOptions.freeze then
        FreezeEntityPosition(ped, false)
    end

    if progressOptions.prop then
        DeleteEntity(progressProp)
    end

    progressActive  = false
    progressOptions = nil

    cb("ok")
end)

-- Command to cancel the progress bar
RegisterCommand("cancelprogressbar", function()
    TriggerEvent("op-hud:cancelProgressbar")
end, false)

RegisterKeyMapping(
    "cancelprogressbar",
    Config.Translate.CancelProgressbar,
    "keyboard",
    Config.ProgressBarCancelKey)

-- Export: start a progress bar
local function startProgress(duration, label, options)
    TriggerEvent("op-hud:startProgress", duration, label, options)
end
exports("startProgress", startProgress)

-- ============================================================
-- TEST COMMANDS (remove when done testing)
-- ============================================================

RegisterCommand("notifytest", function()
    TriggerEvent("op-hud:showNotification", "success", 5, "This is a SUCCESS notification!")
    TriggerEvent("op-hud:showNotification", "error", 5, "This is an ERROR notification!")
    TriggerEvent("op-hud:showNotification", "info", 5, "This is an INFO notification!")
end, false)

RegisterCommand("progresstest", function()
    TriggerEvent("op-hud:startProgress", 10, "Loading test progress bar...", {
        freeze = false,
    })
end, false)

-- ============================================================
-- NOTIFICATION SYSTEM
-- ============================================================

AddEventHandler("op-hud:showNotification", function(notifType, duration, message)
    -- Normalise duration: nil/bool → 8 seconds; milliseconds → seconds
    if duration == nil or duration == false or duration == true then
        duration = 8
    elseif duration > 1000 then
        duration = duration / 1000
    end

    SendNUIMessage({
        action = "add_notify",
        time   = duration,
        text   = message,
        type   = notifType,
    })
end)

-- Export: show a notification
local function showNotification(notifType, duration, message)
    TriggerEvent("op-hud:showNotification", notifType, duration, message)
end
exports("showNotification", showNotification)