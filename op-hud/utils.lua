-- =====================================================
--  decrypted by https://discord.gg/6NCbAv2VNK 𝐀𝐤 𝐋𝐞𝐚𝐤𝐬 
--      Cleaned By Said Ak Using Claude Sonnet 4.6
-- =====================================================

-- Stamina: 0 = full, 100 = empty (matches bar fill direction)
function getPlayerStamina(playerId)
    local stamina = math.max(0, GetPlayerSprintStaminaRemaining(playerId))
    local maxStamina = GetPlayerMaxStamina(playerId)
    return (1 - (stamina / maxStamina)) * 100
end

-- Here add your alcohol script (Alcohol is showing only when more than 20% / Max value 100!!!!)
function getPlayerAlcohol(playerId)

    return 0

end

--FUNCTION TO OXYGEN (edit if you have custom script or other reason)
function getOxygen(playerId)
    return GetPlayerUnderwaterTimeRemaining(playerId) * 10
end

--FUNCTION TO ARMOR (edit if you have custom script or other reason)
function getArmour(playerPed)
    return GetPedArmour(playerPed)
end

---------------------------------------------------
-- DOORLOCK
---------------------------------------------------

RegisterNetEvent('op-hud:doorLock')
AddEventHandler('op-hud:doorLock', function(state)
    SendNUIMessage({action = 'doorlock', state = state})
end)

-- Events

RegisterNetEvent("op-hud:startProgress")
RegisterNetEvent('op-hud:cancelProgressbar')
RegisterNetEvent('op-hud:showNotification')