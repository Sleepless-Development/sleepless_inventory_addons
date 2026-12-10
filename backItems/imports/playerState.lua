local function setReplicatedPlayerState(key, value)
    if key == 'hideAllBackItems' then
        LocalPlayer.state:set(key, value, false)
    end

    TriggerServerEvent('sleepless_inventory_addons:server:changedPlayerState', key, value)
end

return setReplicatedPlayerState
