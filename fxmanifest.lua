fx_version 'cerulean'
game 'gta5'

name 'misc'
description 'NYRA-I misc'
version '1.0.0'

dependencies {
    'ox_lib',
}

shared_scripts {
    '@ox_lib/init.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/podiums.lua',
}

client_scripts {
    '@core/client/init.lua',
    '@devmenu/client/warmenu.lua',
    'spawn-hub/config.lua',
    'spawn-hub/layout.lua',
    'spawn-hub/geometry.lua',
    '**/client.lua',
}

files {
    '**/config.lua',
}

lua54 'yes'
use_experimental_fxv2_oal 'yes'
