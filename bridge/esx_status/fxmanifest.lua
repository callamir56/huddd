fx_version 'cerulean'
game 'gta5'

-- Stand-in for esx_status. rs-hud does hunger and thirst itself and answers the
-- esx_status events; this only keeps resources that list esx_status as a
-- dependency starting. Use it instead of the original esx_status, never with it.
name 'esx_status'
description 'Stand-in for esx_status (rs-hud does hunger and thirst)'
version '1.0.0'

rs_hud_bridge 'yes'
