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
    }, GetEntityCoords(ped), 1, nil, nil, carryData.prop.model)
end

local createCarryItemHook = inventory:registerHook('createItem', rejectIfAlreadyCarrying, {
    itemFilter = carryItemFilter,
})

AddEventHandler(createCarryItemHook, dropRejectedCarryItem)

inventory:registerHook('swapItems', function(payload)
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
    playerState:set("carryItem", nil, true)

    local playerItems = inventory:GetInventoryItems(source)

    if not playerItems then return end

    for _, itemData in pairs(playerItems) do
        if itemData and CARRY_ITEMS[itemData.name] then
            playerState:set("carryItem", itemData.name, true)
            return
        end
    end
end

CreateThread(function()
    Wait(500)
    for _, serverId in ipairs(GetPlayers()) do
        findCarryItem(tonumber(serverId))
    end
end)


RegisterNetEvent("carryItem:updateCarryItem", function(item, amount)
    local plyState = Player(source).state

    plyState:set("carryItem", (amount > 0 and item) or nil, true)
end)
