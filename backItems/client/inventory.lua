local Utils = require 'backItems.imports.utils'
local Config = require 'backItems.config'
local Inventory = require 'shared.inventory'
local setReplicatedPlayerState = require 'backItems.imports.playerState'
local PlayerState = LocalPlayer.state

InvCache = {}
CurrentWeapon = nil

function UpdateBackItems()
    local formattedData = Utils.formatCachedInventory(InvCache)

    if not lib.table.matches(formattedData, PlayerState.backItems) then
        setReplicatedPlayerState('backItems', formattedData)
    end
end

local function shouldUpdate(slot, change)
    local backitems = Config.BackItems
    local last = InvCache[slot]
    local update = (last and backitems[last.name]) or change and backitems[change.name]

    return update
end

AddEventHandler(Inventory.updateInventory, function(changes)
    if not changes then return end

    local needsUpdate = false


    for slot, change in pairs(changes) do
        if not needsUpdate then
            needsUpdate = shouldUpdate(slot, change)
        end

        InvCache[slot] = change or nil
    end

    if needsUpdate then
        UpdateBackItems()
    end
end)

local function flashlightLoop()
    if not CurrentWeapon then return end

    local state = CurrentWeapon.metadata.flashlight

    if state then
        SetFlashLightEnabled(cache.ped, true)
    end

    while CurrentWeapon do
        local currentState = IsFlashLightOn(cache.ped)
        if state ~= currentState then
            state = currentState
            setReplicatedPlayerState('flashlightState', state)
        end
        Wait(100)
    end
end

AddEventHandler(Inventory.currentWeapon, function(weapon)
    CurrentWeapon = weapon
    UpdateBackItems()

    if weapon and Utils.hasFlashLight(weapon.metadata.components) then
        flashlightLoop()
    end
end)

lib.onCache('ped', RefreshBackItems)

lib.onCache('vehicle', function(vehicle)
    local toggle = vehicle ~= false

    if toggle and Config.allowedVehicleClasses[GetVehicleClass(vehicle)] then
        return
    end

    setReplicatedPlayerState('hideAllBackItems', toggle)
    UpdateBackItems()
end)

local function load()
    Wait(3000)
    InvCache = Inventory.exports:GetPlayerItems()
    CurrentWeapon = Inventory.exports:getCurrentWeapon()
    RefreshBackItems()
end

AddEventHandler('onResourceStart', function(resource)
    if resource == GetCurrentResourceName() then
        load()
    end
end)


AddEventHandler("Characters:Client:Spawn", load)

AddEventHandler('esx:playerLoaded', load)

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', load)
