-- sleepless_inventory provides ox_inventory, so that name is started too. Check sleepless first.
local function isStarted(resource)
    local state = GetResourceState(resource)

    return state == 'started' or state == 'starting'
end

local resourceName = isStarted('sleepless_inventory') and 'sleepless_inventory' or 'ox_inventory'
local inventoryExports = exports[resourceName]

assert(inventoryExports, ('[%s] No inventory exports for %s'):format(GetCurrentResourceName(), resourceName))

if IsDuplicityVersion() then
    lib.print.info(('Using %s'):format(resourceName))
end

return {
    name = resourceName,
    exports = inventoryExports,
    updateInventory = ('%s:updateInventory'):format(resourceName),
    currentWeapon = ('%s:currentWeapon'):format(resourceName),
    itemCount = ('%s:itemCount'):format(resourceName),
    closeInventory = ('%s:closeInventory'):format(resourceName),
}
