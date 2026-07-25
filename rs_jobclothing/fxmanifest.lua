fx_version 'cerulean'
game 'gta5'

author 'Raku / RS Development'
description 'Job Clothing System'
version '1.0.0'

client_script 'client/main.lua'
server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua'
}
shared_script 'config.lua'

files {
    'outfits.json'
}

escrow_ignore { 
'config.lua',
} 
dependency '/assetpacks'