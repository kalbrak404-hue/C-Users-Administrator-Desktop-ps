-- Loaded by qb-radialmenu after its config.lua: replaces the animations entry with the vehicle one.

local REMOVE = { 'حركات', 'animations', 'emotes' }

local vehicleItem = {
    id = 'downedvehicle',
    title = 'المركبة',
    icon = 'car',
    items = {
        {
            id = 'downedputin',
            title = 'ادخال للمركبة',
            icon = 'right-to-bracket',
            type = 'client',
            event = 'ps_addons:client:putInVehicle',
            shouldClose = true
        },
        {
            id = 'downedtakeout',
            title = 'اخراج من المركبة',
            icon = 'right-from-bracket',
            type = 'client',
            event = 'ps_addons:client:takeOutVehicle',
            shouldClose = true
        }
    }
}

local function isAnimations(item)
    local title = tostring(item.title or ''):lower()
    for _, word in ipairs(REMOVE) do
        if title:find(word, 1, true) then return true end
    end
    return false
end

local placed = false

local function replaceIn(items)
    for i = #items, 1, -1 do
        if isAnimations(items[i]) then
            if placed then
                table.remove(items, i)
            else
                items[i] = vehicleItem
                placed = true
            end
        elseif items[i].items then
            replaceIn(items[i].items)
        end
    end
end

replaceIn(Config.MenuItems)

if not placed then
    Config.MenuItems[#Config.MenuItems + 1] = vehicleItem
    print('[ps_addons] no animations entry found in Config.MenuItems, the vehicle entry was added at the end')
end
