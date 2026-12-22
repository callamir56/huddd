Config = {}

-- HUD language: 'en' or 'fa'
Config.Locale = 'en'

-- Server card (top right corner)
Config.ServerName = 'Red Stars'
Config.Discord = 'discord.gg/yourserver'
-- Image URL, or a file you put in html/img/ (e.g. 'img/logo.png'). Empty = star emblem.
Config.Logo = ''

Config.SettingsCommand = 'hud'     -- opens the settings panel
Config.ToggleCommand = 'togglehud' -- hides / shows the whole HUD

-- Starting values of the settings panel. Players can change them in game.
Config.Defaults = {
    units = 'kmh',      -- 'kmh' or 'mph'
    card = true,        -- server card
    location = true,    -- compass and street name
    lowOnly = false,    -- show health / hunger / thirst only when low
    lowThreshold = 30,  -- what "low" means, in percent
}

Config.Colors = {
    accent  = '#ff3b4e',
    health  = '#ff4d5e',
    armor   = '#5b8cff',
    hunger  = '#ffb020',
    thirst  = '#22b8ff',
    stamina = '#3ee6a8',
    oxygen  = '#7dd3fc',
    drunk   = '#c084fc',
    voice   = '#f4f4f5',
}

Config.Minimap = {
    show = 'vehicle',   -- 'vehicle', 'always' or 'never'
    square = true,      -- false keeps the default GTA shape
}

-- 'auto' uses ox_fuel, LegacyFuel, cdn-fuel or okokGasStation if one is running,
-- otherwise the GTA fuel level. You can also name one of them, or 'native' / 'none'.
Config.FuelSystem = 'auto'

Config.Seatbelt = {
    enabled = true,     -- false if another resource (e.g. esx_cruisecontrol) handles seatbelts
    key = 'B',
    ejectSpeed = 70,    -- km/h: above this an unbuckled player can fly through the windscreen
    warnSpeed = 40,     -- km/h: the belt icon blinks above this while unbuckled
    blockExit = true,   -- a buckled player has to unbuckle before getting out
}

Config.VoiceModes = 3                 -- number of pma-voice proximity modes
Config.HideWhenInventoryOpen = true   -- ox_inventory

Config.ProgressCancelKey = 'X'
