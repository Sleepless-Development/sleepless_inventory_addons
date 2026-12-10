local Inventory = require 'shared.inventory'

local MAX_BACK_ITEMS = 24
local MAX_PACKED = 8192

local function isFiniteNumber(value)
    return type(value) == 'number' and value == value and value ~= math.huge and value ~= -math.huge
end

local function validBackItems(value)
    if value == false or value == nil then return true end
    if type(value) ~= 'table' then return false end

    local packedOk, packed = pcall(msgpack.pack, value)
    if not packedOk or #packed > MAX_PACKED then return false end

    local count = 0

    for _, item in pairs(value) do
        count += 1
        if count > MAX_BACK_ITEMS then return false end
        if type(item) ~= 'table' then return false end
        if type(item.name) ~= 'string' or item.name == '' or #item.name > 64 then return false end
        if item.model ~= nil and not isFiniteNumber(item.model) then return false end
        if item.hash ~= nil and not isFiniteNumber(item.hash) then return false end
    end

    return true
end

RegisterNetEvent('sleepless_inventory_addons:server:changedPlayerState', function(key, value)
    if GetInvokingResource() then return end

    if key == 'backItems' then
        if not validBackItems(value) then return end
    elseif key == 'hideAllBackItems' or key == 'flashlightState' then
        if type(value) ~= 'boolean' then return end
    else
        return
    end

    Player(source).state:set(key, value, true)
end)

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