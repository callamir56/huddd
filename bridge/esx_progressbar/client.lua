-- Same exports as the original esx_progressbar.
exports('Progressbar', function(message, length, options)
    if GetResourceState('rs-hud') ~= 'started' then return false end
    return exports['rs-hud']:Progressbar(message, length, options)
end)

exports('CancelProgressbar', function()
    if GetResourceState('rs-hud') ~= 'started' then return end
    exports['rs-hud']:CancelProgressbar()
end)
