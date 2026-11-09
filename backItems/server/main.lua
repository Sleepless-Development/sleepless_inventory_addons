local Inventory = require 'shared.inventory'

AddEventHandler("playerDropped", function()
    Player(source).state:set('backItems', false, true)
    TriggerClientEvent('backItems:clearPlayerItems', -1, source)
end)

AddEventHandler('playerJoining', function(source)
    Player(source).state:set('backItems', false, true)
end)


AddStateBagChangeHandler('flashlightState', '', function(bagName, _, state)
    local source = GetPlayerFromStateBagName(bagName)
    local currentWeapon = Inventory.exports:GetCurrentWeapon(source)

    if not currentWeapon then return end

    currentWeapon.metadata.flashlight = state
    Inventory.exports:SetMetadata(source, currentWeapon.slot, currentWeapon.metadata)
end)