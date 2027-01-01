local QBCore = exports['qb-core']:GetCoreObject()

local DEAD_HEALTH = 100 -- player peds die at 100, not at 0

local function isDead()
    local metadata = QBCore.Functions.GetPlayerData().metadata
    return metadata and metadata.isdead
end

RegisterNetEvent('ps_addons:client:headshot', function(class)
    local ped = PlayerPedId()
    if IsEntityDead(ped) or isDead() then return end
    if GetPlayerInvincible(PlayerId()) or not GetEntityCanBeDamaged(ped) then return end

    local hits = Config.Headshots[class]
    local needed = GetPedArmour(ped) > 0 and hits.armor or hits.noArmor

    -- One extra point per hit so a bit of health regen does not add another bullet.
    local damage = math.ceil((GetEntityMaxHealth(ped) - DEAD_HEALTH) / needed) + 1
    local health = GetEntityHealth(ped) - damage

    SetEntityHealth(ped, health > DEAD_HEALTH and health or 0)
end)
