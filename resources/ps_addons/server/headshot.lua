local DAMAGE_TYPE_PLAYER = 3

local weaponClass = {}

-- The event reports unsigned hashes while GetHashKey returns signed ones.
local function unsigned(hash)
    return hash & 0xFFFFFFFF
end

local sharedWeapons = exports['qb-core']:GetCoreObject().Shared.Weapons or {}
for hash, weapon in pairs(sharedWeapons) do
    if type(hash) == 'number' then
        weaponClass[unsigned(hash)] = Config.AmmoTypes[weapon.ammotype]
    end
end

-- Set after the shared list so the config wins: the Tec-9 is an SMG that uses pistol ammo.
for class, names in pairs(Config.Weapons) do
    for _, name in ipairs(names) do
        weaponClass[unsigned(GetHashKey(name))] = class
    end
end

AddEventHandler('weaponDamageEvent', function(sender, data)
    if data.damageType ~= DAMAGE_TYPE_PLAYER or not Config.HeadComponents[data.hitComponent] then return end
    -- hasActionResult is a melee hit (pistol whip), hitEntityWeapon hit the gun the player holds.
    if data.hasActionResult or data.hitEntityWeapon then return end

    local class = weaponClass[unsigned(data.weaponType)]
    if not class then return end

    local victims = {}
    for _, netId in ipairs(data.hitGlobalIds or { data.hitGlobalId }) do
        local ped = NetworkGetEntityFromNetworkId(netId)
        if ped ~= 0 and DoesEntityExist(ped) and IsPedAPlayer(ped) then
            victims[#victims + 1] = NetworkGetEntityOwner(ped)
        end
    end
    if #victims == 0 then return end

    -- The game's own headshot damage is replaced, the victim's client applies ours.
    CancelEvent()
    for _, victim in ipairs(victims) do
        TriggerClientEvent('ps_addons:client:headshot', victim, class)
    end
end)
