local QBCore = exports['qb-core']:GetCoreObject()

local MAX_DISTANCE = 20.0 -- loose on purpose, the client already applied the real distances
local PENDING_TIME = 10   -- seconds

local pending = {} -- [downed player] = { requester, expires }

local function notify(src, key, kind)
    TriggerClientEvent('QBCore:Notify', src, Config.Text[key], kind or 'error')
end

local function getMetadata(src)
    local player = QBCore.Functions.GetPlayer(src)
    return player and player.PlayerData.metadata
end

local function isDowned(src)
    local metadata = getMetadata(src)
    return metadata and (metadata.isdead or metadata.inlaststand) or false
end

local function isNear(src, entity)
    local ped = GetPlayerPed(src)
    return ped ~= 0 and #(GetEntityCoords(ped) - GetEntityCoords(entity)) <= MAX_DISTANCE
end

RegisterNetEvent('ps_addons:server:vehicle', function(action, netId, players)
    local src = source
    if (action ~= 'put' and action ~= 'take') or type(netId) ~= 'number' or type(players) ~= 'table' then return end

    local metadata = getMetadata(src)
    if not metadata or isDowned(src) or metadata.ishandcuffed then return end

    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if vehicle == 0 or not DoesEntityExist(vehicle) or GetEntityType(vehicle) ~= 2 or not isNear(src, vehicle) then return end

    for i = 1, math.min(#players, 32) do
        local target = tonumber(players[i])
        if target and target ~= src and isDowned(target) and isNear(target, vehicle) then
            local request = pending[target]
            if request and request.expires > os.time() then return end

            pending[target] = { requester = src, expires = os.time() + PENDING_TIME }
            TriggerClientEvent('ps_addons:client:applyVehicle', target, action, netId)
            return
        end
    end

    notify(src, action == 'put' and 'no_body_near' or 'no_body_inside')
end)

RegisterNetEvent('ps_addons:server:vehicleResult', function(result)
    local request = pending[source]
    pending[source] = nil
    if not request or not Config.Text[result] then return end

    notify(request.requester, result, (result == 'put_in' or result == 'taken_out') and 'success' or 'error')
end)

AddEventHandler('playerDropped', function()
    pending[source] = nil
end)
