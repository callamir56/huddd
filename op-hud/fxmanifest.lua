-- =====================================================
--  decrypted by https://discord.gg/6NCbAv2VNK 𝐀𝐤 𝐋𝐞𝐚𝐤𝐬 
--      Cleaned By Said Ak Using Claude Sonnet 4.6
-- =====================================================

fx_version 'cerulean'
game 'gta5'

author 'Bagieta'

description 'OTHERPLANET BAGIETA. // OP-HUD [QBCORE VERSION]'

lua54 'yes'

ui_page 'ui/index.html'
 

files {
	'ui/**'
}

shared_scripts {
    'config.lua',
	'utils.lua'
}

client_scripts {
	'client.lua'
}

escrow_ignore {
	'config.lua',
	'utils.lua'
}
dependency '/assetpacks'