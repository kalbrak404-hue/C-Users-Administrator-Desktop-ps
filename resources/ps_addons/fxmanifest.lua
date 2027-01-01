fx_version 'cerulean'
game 'gta5'
lua54 'yes'

description 'Headshot rules and putting downed players in / out of vehicles'
version '1.0.0'

dependency 'qb-core'

shared_script 'config.lua'

client_scripts {
    'client/headshot.lua',
    'client/vehicle.lua'
}

server_scripts {
    'server/headshot.lua',
    'server/vehicle.lua'
}

-- radial.lua runs inside qb-radialmenu, see README.md
files {
    'radial.lua'
}
