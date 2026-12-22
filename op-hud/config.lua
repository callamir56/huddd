-- =====================================================
--  decrypted by https://discord.gg/6NCbAv2VNK 𝐀𝐤 𝐋𝐞𝐚𝐤𝐬 
--      Cleaned By Said Ak Using Claude Sonnet 4.6
-- =====================================================

Config = {}

Config.Language = "en" -- UI Language (en/pl/de/fr/sv/nl/es)
Config.fontAwesomeUrl = "https://kit.fontawesome.com/bbb738372b.js" -- change it to your own kit to avoid icons not showing

Config.FuelDisplay = true -- change to false if you don't need fuel level status
Config.FuelSystem = "default" -- set to okokgasstation if you are using it!
Config.ServerName = "Red Stars" --change colore in op-hud/ui/style.css line 198
Config.DiscordLink = "discord.gg/6NCbAv2VNK"
Config.ServerLogo = "https://r2.fivemanage.com/KVSItqY184YvPYT4SbDnO/myLogo.png"
Config.SeatBelt = true
Config.AlwaysDisplayRadar = false

Config.SettingsCommand = "hud" -- Command for hud settings

Config.ProgressBarCancelKey = "X" -- Default Key to cancel progressbar

Config.AlcoholStatus = false -- See how to configure alcohol status on https://docs.otherplanet.dev

Config.DefaultSettings = {
    water = "#0486ff", -- Thirst status color
    food = "#ffba26", -- Food status color
    health = "#f70000", -- Health status color
    mic = "#ffffff", -- Voice status color
    armour = "#9400f7", -- Armour status color
    staminacolor = "#34ebb7", -- Stamina Color
    alcoholcolor = "#34b7eb", -- Alcohol Color
    barshadow = "#ffffff", -- Speedometer shadow color
    barcolor = "#ffffff", -- Speedometer Color
    measurement = "KMH", -- Measurement "KMH" or "MPH"
    displayCorner = false, -- Displaying corner logo 
    displayLess = false -- Display icons only when less than 20%
}

Config.Translate = {
    CancelProgressbar = "Cancel Progressbar"
}

-- DOCS: https://docs.otherplanet.dev/scripts/hud
-- SUPPORT: https://discord.gg/otherplanet