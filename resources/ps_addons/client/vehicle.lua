local QBCore = exports['qb-core']:GetCoreObject()

local function notify(key, kind)
    QBCore.Functions.Notify(Config.Text[key], kind or 'error')
end

local function waitFor(condition, timeout)
    local deadline = GetGameTimer() + timeout
    while not condition() do
        if GetGameTimer() > deadline then return false end
        Wait(50)
    end
    return true
end

-- Requester side

-- Distance to the body of the vehicle, so long vehicles work from any side.
local function distanceToVehicle(vehicle, coords)
    local min, max = GetModelDimensions(GetEntityModel(vehicle))
    local offset = GetOffsetFromEntityGivenWorldCoords(vehicle, coords.x, coords.y, coords.z)
    local x = math.max(min.x - offset.x, 0.0, offset.x - max.x)
    local y = math.max(min.y - offset.y, 0.0, offset.y - max.y)
    local z = math.max(min.z - offset.z, 0.0, offset.z - max.z)
    return math.sqrt(x * x + y * y + z * z)
end

local function getVehicle()
    local ped = PlayerPedId()
    local current = GetVehiclePedIsIn(ped, false)
    if current ~= 0 then return current end

    local coords = GetEntityCoords(ped)
    local closest, closestDistance = nil, Config.VehicleDistance
    for _, vehicle in ipairs(GetGamePool('CVehicle')) do
        if NetworkGetEntityIsNetworked(vehicle) then
            local distance = distanceToVehicle(vehicle, coords)
            if distance <= closestDistance then
                closest, closestDistance = vehicle, distance
            end
        end
    end
    return closest
end

-- Server ids of the matching players, closest first. The server picks the first downed one.
local function getPlayers(filter)
    local coords = GetEntityCoords(PlayerPedId())
    local found = {}
    for _, player in ipairs(GetActivePlayers()) do
        local ped = GetPlayerPed(player)
        if player ~= PlayerId() and ped ~= 0 then
            local distance = #(GetEntityCoords(ped) - coords)
            if filter(ped, distance) then
                found[#found + 1] = { id = GetPlayerServerId(player), distance = distance }
            end
        end
    end
    table.sort(found, function(a, b) return a.distance < b.distance end)

    local ids = {}
    for i, entry in ipairs(found) do ids[i] = entry.id end
    return ids
end

local function request(action, missing, filter)
    local vehicle = getVehicle()
    if not vehicle then return notify('no_vehicle') end
    if GetEntitySpeed(vehicle) > 1.0 then return notify('vehicle_moving') end

    local players = getPlayers(function(ped, distance) return filter(ped, distance, vehicle) end)
    if #players == 0 then return notify(missing) end

    TriggerServerEvent('ps_addons:server:vehicle', action, NetworkGetNetworkIdFromEntity(vehicle), players)
end

AddEventHandler('ps_addons:client:putInVehicle', function()
    request('put', 'no_body_near', function(ped, distance)
        return distance <= Config.BodyDistance and not IsPedInAnyVehicle(ped, false)
    end)
end)

AddEventHandler('ps_addons:client:takeOutVehicle', function()
    request('take', 'no_body_inside', function(ped, _, vehicle)
        return GetVehiclePedIsIn(ped, false) == vehicle
    end)
end)

-- Downed player side

-- Back seats first, then the front passenger, then any extra seats. Never the driver (-1).
local function getSeats(vehicle)
    local last = GetVehicleModelNumberOfSeats(GetEntityModel(vehicle)) - 2
    local seats = {}
    for _, seat in ipairs({ 1, 2, 0 }) do
        if seat <= last then seats[#seats + 1] = seat end
    end
    for seat = 3, last do seats[#seats + 1] = seat end
    return seats
end

local function putIn(netId)
    if not waitFor(function() return NetworkDoesEntityExistWithNetworkId(netId) end, 2000) then return 'failed' end
    local vehicle = NetworkGetEntityFromNetworkId(netId)

    -- The medical script resurrects the ped a moment after death, a dead ped can not be seated.
    if not waitFor(function() return not IsEntityDead(PlayerPedId()) end, 5000) then return 'failed' end
    local ped = PlayerPedId()

    TriggerEvent('police:client:DeEscort')
    DetachEntity(ped, true, false)
    ClearPedTasks(ped)
    Wait(100)

    local result = 'no_seat'
    for _, seat in ipairs(getSeats(vehicle)) do
        if IsVehicleSeatFree(vehicle, seat) then
            SetPedIntoVehicle(ped, vehicle, seat)
            if waitFor(function() return GetVehiclePedIsIn(ped, false) == vehicle end, 500) then return 'put_in' end
            result = 'failed'
        end
    end
    return result
end

local function getSeat(vehicle, ped)
    for seat = -1, GetVehicleModelNumberOfSeats(GetEntityModel(vehicle)) - 2 do
        if GetPedInVehicleSeat(vehicle, seat) == ped then return seat end
    end
    return 0
end

local function getDoorPosition(vehicle, seat)
    local door = GetEntryPositionOfDoor(vehicle, seat + 1)
    if #(door - GetEntityCoords(vehicle)) < 10.0 then return door end

    -- Seats without their own door: next to the vehicle on the side of the seat.
    local min, max = GetModelDimensions(GetEntityModel(vehicle))
    local isLeft = seat % 2 == 1
    return GetOffsetFromEntityInWorldCoords(vehicle, isLeft and min.x - 0.6 or max.x + 0.6, 0.0, 0.0)
end

local function takeOut()
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)
    if vehicle == 0 then return 'failed' end

    local position = getDoorPosition(vehicle, getSeat(vehicle, ped))
    local foundGround, groundZ = GetGroundZFor_3dCoord(position.x, position.y, position.z + 1.0, false)
    local z = foundGround and groundZ + 1.0 or position.z + 0.5

    ClearPedTasksImmediately(ped)
    SetEntityCoordsNoOffset(ped, position.x, position.y, z, false, false, false)
    if not waitFor(function() return not IsPedInAnyVehicle(ped, false) end, 1000) then return 'failed' end

    SetPedToRagdoll(ped, 1500, 2000, 0, false, false, false)
    return 'taken_out'
end

RegisterNetEvent('ps_addons:client:applyVehicle', function(action, netId)
    local result = action == 'put' and putIn(netId) or action == 'take' and takeOut()
    TriggerServerEvent('ps_addons:server:vehicleResult', result)
end)
