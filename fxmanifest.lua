--[[ FX Information ]] --
fx_version 'cerulean'
lua54 'yes'
game 'gta5'

version '2.2.11'


shared_scripts {
	'@ox_lib/init.lua',
}

server_scripts {
	'version.lua',
	'**/server/*.lua',
}

client_scripts {
	'**/client/*.lua',
}

files {
	'shared/inventory.lua',
	'**/config.lua',
	'**/imports/*.lua'
}

dependencies {
	'ox_lib',
	-- satisfied by ox_inventory, or by sleepless_inventory because it provides ox_inventory
	'ox_inventory',
}
