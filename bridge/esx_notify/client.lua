-- Same export and event as the original esx_notify (note: length comes before the message).
local function notify(kind, length, message, title)
    if GetResourceState('rs-hud') ~= 'started' then return end
    exports['rs-hud']:Notify(kind, message, length, title)
end

exports('Notify', notify)
RegisterNetEvent('ESX:Notify', notify)
