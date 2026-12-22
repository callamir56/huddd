fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'rs-hud'
description 'HUD for ESX Legacy: status, speedometer, seatbelt, location, notifications and progress bar'
version '1.0.0'

shared_scripts {
    'config.lua',
    'locales/*.lua',
}

client_scripts {
    'client/main.lua',
    'client/notify.lua',
    'client/minimap.lua',
    'client/vehicle.lua',
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/icons.js',
    'html/app.js',
    'html/fonts/Vazirmatn.woff2',
    'html/img/*',
    'assets/minimap_mask.png',
}

dependencies {
    'es_extended',
}
