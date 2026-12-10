local CARRY_DATA = require 'itemCarry.config'
local Inventory = require 'shared.inventory'

local carryObjects = {}
local carryNames = {}
local pendingCarry = {}
local ownerItem = nil
local ownerControls = nil

local function deleteObject(serverId)
    pendingCarry[serverId] = nil
    local obj = carryObjects[serverId]
    if obj and DoesEntityExist(obj) then
        DeleteEntity(obj)
    end
    carryObjects[serverId] = nil
    carryNames[serverId] = nil
end

local function setOwnerControls(carryData)
    if ownerControls then
        lib.disableControls:Remove(ownerControls)
        ownerControls = nil
    end

    if carryData and carryData.walkOnly then
        ownerControls = { 21, 22 }
        lib.disableControls:Add(ownerControls)
    end
end

local function stopOwner(clearTasks)
    if not ownerItem and not ownerControls then return end
    ownerItem = nil
    setOwnerControls(nil)
    SetPlayerSprint(cache.playerId, true)
    if clearTasks then
        ClearPedTasks(cache.ped)
    end
end

local function ensureCarry(serverId, ped, itemName, carryData)
    local obj = carryObjects[serverId]
    if obj and carryNames[serverId] == itemName and DoesEntityExist(obj) and IsEntityAttachedToEntity(obj, ped) then
        if serverId == cache.serverId and ownerItem ~= itemName then
            ownerItem = itemName
            setOwnerControls(carryData)
        end
        return
    end

    if pendingCarry[serverId] then return end
    pendingCarry[serverId] = true

    if obj and DoesEntityExist(obj) then
        DeleteEntity(obj)
    end

    lib.requestModel(carryData.prop.model, 1000)
    if pendingCarry[serverId] ~= true then return end

    local pos = GetEntityCoords(ped)
    obj = CreateObject(carryData.prop.model, pos.x, pos.y, pos.z + 0.2, false, false, false)
    pendingCarry[serverId] = nil
    if not obj or obj == 0 then
        carryObjects[serverId] = nil
        carryNames[serverId] = nil
        return
    end

    SetEntityCollision(obj, false, false)
    local placement = carryData.prop.placement
    AttachEntityToEntity(
        obj,
        ped,
        GetPedBoneIndex(ped, carryData.prop.bone),
        placement.pos.x, placement.pos.y, placement.pos.z,
        placement.rot.x, placement.rot.y, placement.rot.z,
        true, true, false, true, 1, true
    )
    carryObjects[serverId] = obj
    carryNames[serverId] = itemName

    if serverId ~= cache.serverId then return end

    ownerItem = itemName
    setOwnerControls(carryData)
end

local function clearCarry(serverId)
    local hadObject = carryObjects[serverId] ~= nil
    deleteObject(serverId)
    if serverId == cache.serverId then
        stopOwner(hadObject)
    end
end

local function syncPlayer(serverId, ped, carryItem)
    local carryData = carryItem and CARRY_DATA[carryItem]
    if not carryData then
        clearCarry(serverId)
        return
    end
    if not ped or ped == 0 then return end
    ensureCarry(serverId, ped, carryItem, carryData)
end

local function onLoad()
    TriggerServerEvent('carryItem:server:requestedRefresh')
end

AddEventHandler('Characters:Client:Spawn', onLoad)
RegisterNetEvent('esx:playerLoaded', onLoad)
RegisterNetEvent('QBCore:Client:OnPlayerLoaded', onLoad)
RegisterNetEvent('ox:playerLoaded', onLoad)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end
    for serverId in pairs(carryObjects) do
        deleteObject(serverId)
    end
    stopOwner(true)
end)

AddStateBagChangeHandler('carryItem', nil, function(bagName, _, carryItem, _, replicated)
    if replicated then return end

    local playerId = GetPlayerFromStateBagName(bagName)
    if playerId == 0 then return end

    local serverId = GetPlayerServerId(playerId)
    local ped = playerId == cache.playerId and cache.ped or GetPlayerPed(playerId)
    syncPlayer(serverId, ped, carryItem)
end)

AddEventHandler(Inventory.itemCount, function(itemName, totalCount)
    if not CARRY_DATA[itemName] then return end
    local myCarryItem = LocalPlayer.state.carryItem
    if not myCarryItem or itemName == myCarryItem then
        TriggerServerEvent('carryItem:updateCarryItem', itemName, totalCount)
    end
end)

CreateThread(function()
    while true do
        local itemName = ownerItem
        local carryData = itemName and CARRY_DATA[itemName]

        if not carryData then
            Wait(200)
        else
            if carryData.walkOnly then
                lib.disableControls()
            end

            if carryData.blockVehicle then
                if DoesEntityExist(GetVehiclePedIsTryingToEnter(cache.ped)) then
                    ClearPedTasks(cache.ped)
                end

                if IsPedInAnyVehicle(cache.ped, false) then
                    ClearPedTasksImmediately(cache.ped)
                end
            end

            if not IsEntityPlayingAnim(cache.ped, carryData.anim.dict, carryData.anim.clip, 3)
                and not LocalPlayer.state.isdead
                and not LocalPlayer.state.isDead then
                lib.playAnim(cache.ped, carryData.anim.dict, carryData.anim.clip, 2.0, 2.0, -1, carryData.anim.flag, 0)
            end

            Wait(carryData.walkOnly and 1 or 100)
        end
    end
end)

CreateThread(function()
    while true do
        Wait(1000)
        local seen = {}
        local players = GetActivePlayers()

        for i = 1, #players do
            local playerId = players[i]
            local serverId = GetPlayerServerId(playerId)
            seen[serverId] = true
            local ped = playerId == cache.playerId and cache.ped or GetPlayerPed(playerId)
            syncPlayer(serverId, ped, Player(serverId).state.carryItem)
        end

        for serverId in pairs(carryObjects) do
            if not seen[serverId] then
                clearCarry(serverId)
            end
        end
    end
end)
