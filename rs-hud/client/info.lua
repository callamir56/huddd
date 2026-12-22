-- Cash, bank, job and the weapon in your hands, for the panel under the server card.

local ESX = exports['es_extended']:getSharedObject()

local UNARMED = GetHashKey('WEAPON_UNARMED')

local data = {} -- cash, bank, job, grade

local function read(playerData)
    if type(playerData) ~= 'table' then return end
    if type(playerData.accounts) == 'table' then
        for _, account in ipairs(playerData.accounts) do
            if account.name == 'money' then
                data.cash = account.money
            elseif account.name == 'bank' then
                data.bank = account.money
            end
        end
    end
    if type(playerData.job) == 'table' then
        data.job = playerData.job.label or playerData.job.name
        data.grade = playerData.job.grade_label
    end
end

local function readWeapon(ped)
    local hash = GetSelectedPedWeapon(ped)
    if hash == UNARMED then return nil end

    if GetResourceState('ox_inventory') == 'started' then
        local item = exports.ox_inventory:getCurrentWeapon()
        if not item then return nil end
        local weapon = { show = true, name = item.metadata and item.metadata.label or item.label }
        if item.ammo then
            -- ox keeps the loaded rounds in the weapon, spare rounds are ammo items
            weapon.clip = GetAmmoInPedWeapon(ped, hash)
            weapon.reserve = exports.ox_inventory:GetItemCount(item.ammo)
        elseif item.throwable then
            weapon.clip = exports.ox_inventory:GetItemCount(item.name)
        end
        return weapon
    end

    -- default ESX loadout
    local info = ESX.GetWeaponFromHash(hash)
    if not info then return nil end
    local weapon = { show = true, name = info.label }
    if info.ammo then
        local _, clip = GetAmmoInClip(ped, hash)
        weapon.clip = clip
        weapon.reserve = math.max(0, GetAmmoInPedWeapon(ped, hash) - clip)
    end
    return weapon
end

RegisterNetEvent('esx:playerLoaded', function(playerData)
    data = {}
    read(playerData)
end)

-- money, bank and job changes all pass through this es_extended event
AddEventHandler('esx:setPlayerData', function(key, value)
    if key == 'accounts' or key == 'job' then read({ [key] = value }) end
end)

RegisterNetEvent('esx:onPlayerLogout', function()
    data = {}
end)

CreateThread(function()
    if ESX.IsPlayerLoaded() then read(ESX.GetPlayerData()) end -- resource restarted mid-session

    while true do
        local wait = 500
        if HUD.loaded and HUD.visible then
            HUD.push('info', { cash = data.cash, bank = data.bank, job = data.job, grade = data.grade })
            local weapon = readWeapon(PlayerPedId())
            HUD.push('weapon', weapon or { show = false })
            if weapon then wait = 120 end -- keeps the ammo count live while shooting
        end
        Wait(wait)
    end
end)
