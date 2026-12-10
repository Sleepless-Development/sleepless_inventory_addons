local Inventory = require 'shared.inventory'
local inventory = Inventory.exports
local CARRY_ITEMS = require 'itemCarry.config'

local carryItemFilter = {}

for itemName in pairs(CARRY_ITEMS) do
    carryItemFilter[itemName] = true
end

-- Value key. sleepless_inventory marshals a new table on each hook crossing, so the payload is not a stable reference.
local pendingCarryRejects = {}

local function carryRejectKey(payload)
    local playerId = type(payload.inventoryId) == 'number' and payload.inventoryId or nil
    local item = payload.item

    if not playerId or type(item) ~= 'table' or type(item.name) ~= 'string' then return end

    return ('%s:%s:%s'):format(playerId, item.name, payload.count)
end

local function rejectIfAlreadyCarrying(payload)
    local playerId = type(payload.inventoryId) == 'number' and payload.inventoryId

    if not playerId then return end
    if not Player(playerId).state.carryItem then return end

    local key = carryRejectKey(payload)

    if not key then return end

    pendingCarryRejects[key] = (pendingCarryRejects[key] or 0) + 1
end

local function dropRejectedCarryItem(success, payload)
    local key = carryRejectKey(payload)

    if not key or not pendingCarryRejects[key] then return end

    pendingCarryRejects[key] -= 1

    if pendingCarryRejects[key] < 1 then
        pendingCarryRejects[key] = nil
    end

    if not success then return end

    local item = payload.item
    local carryData = item and CARRY_ITEMS[item.name]
    local playerId = payload.inventoryId

    if not carryData or type(playerId) ~= 'number' then return end

    local ped = GetPlayerPed(playerId)

    if ped == 0 then return end

    local removed = inventory:RemoveItem(playerId, item.name, payload.count, payload.metadata)

    if not removed then return end

    lib.notify(playerId, {
        title = 'Inventory',
        description = 'You are already carrying something!',
        type = 'error'
    })

    inventory:CustomDrop(item.label, {
        { item.name, payload.count, payload.metadata }
    }, GetEntityCoords(ped), 1, false, false, carryData.prop.model)
end

local createCarryItemHook = inventory:registerHook('createItem', rejectIfAlreadyCarrying, {
    itemFilter = carryItemFilter,
})

AddEventHandler(createCarryItemHook, dropRejectedCarryItem)

inventory:registerHook('swapItems', function(payload)
    if payload.toInventory == 'newdrop' and payload.fromInventory == payload.source then
        local item = payload.fromSlot
        local carryData = type(item) == 'table' and CARRY_ITEMS[item.name]

        if type(carryData) == 'table' and type(carryData.prop) == 'table' and carryData.prop.model then
            if Inventory.name == 'sleepless_inventory' then
                return { model = carryData.prop.model }
            end

            local count = payload.count

            if type(count) ~= 'number' or count < 1 then return false end

            local coords = payload.coords

            if not coords then
                local ped = GetPlayerPed(payload.source)

                if ped == 0 then return end

                coords = GetEntityCoords(ped)
            end

            local removed = inventory:RemoveItem(payload.source, item.name, count, item.metadata)

            if not removed then return end

            local instance = payload.instance

            if type(instance) ~= 'number' and type(instance) ~= 'string' then
                instance = false
            end

            inventory:CustomDrop(item.label or item.name, {
                { item.name, count, item.metadata }
            }, coords, 1, false, instance, carryData.prop.model)

            return false
        end
    end

    if payload.toInventory ~= payload.fromInventory then
        local isCarryItem = false

        if payload.toInventory == payload.source then
            local item = payload.fromSlot

            if type(item) == 'table' and CARRY_ITEMS[item.name] then
                isCarryItem = true
            end
        elseif payload.fromInventory == payload.source then
            local item = payload.toSlot

            if type(item) == 'table' and CARRY_ITEMS[item.name] then
                isCarryItem = true
            end
        end

        if isCarryItem then
            local plyState = Player(payload.source).state

            if plyState.carryItem then
                lib.notify(payload.source, {
                    title = 'Inventory',
                    description = 'You are already carrying something!',
                    type = 'error'
                })
                return false
            end
        end
    end
end, {})

local function findCarryItem(source)
    local playerState = Player(source).state
    local playerItems = inventory:GetInventoryItems(source)

    if playerItems then
        for _, itemData in pairs(playerItems) do
            if itemData and CARRY_ITEMS[itemData.name] then
                if playerState.carryItem ~= itemData.name then
                    playerState:set('carryItem', itemData.name, true)
                end
                return
            end
        end
    end

    if playerState.carryItem and CARRY_ITEMS[playerState.carryItem] then
        playerState:set('carryItem', nil, true)
    end
end

CreateThread(function()
    Wait(500)
    for _, serverId in ipairs(GetPlayers()) do
        findCarryItem(tonumber(serverId))
    end
end)


RegisterNetEvent('carryItem:server:requestedRefresh', function()
    if GetInvokingResource() then return end
    findCarryItem(source)
end)

RegisterNetEvent('carryItem:updateCarryItem', function(item, amount)
    if GetInvokingResource() then return end
    if type(item) ~= 'string' or not CARRY_ITEMS[item] then return end
    if type(amount) ~= 'number' then return end

    local plyState = Player(source).state
    local count = inventory:GetItemCount(source, item) or 0

    if count > 0 then
        if not plyState.carryItem then
            plyState:set('carryItem', item, true)
        end
        return
    end

    if amount <= 0 and plyState.carryItem == item then
        findCarryItem(source)
    end
end)
