Config = {}

-- عدد طلقات الهيد اللي تقتل لاعب دمه كامل
Config.Headshots = {
    light = { noArmor = 1, armor = 2 }, -- المسدسات
    heavy = { noArmor = 3, armor = 4 }, -- الرشاشات
}

-- 20 = الرأس ، 19 = الرقبة (احذف 19 إذا ما تبي الرقبة تنحسب هيد)
Config.HeadComponents = { [20] = true, [19] = true }

-- أي سلاح مو موجود هنا (شوزن، سنايبر...) يبقى ضرره مثل ما هو
Config.Weapons = {
    light = {
        'WEAPON_PISTOL', 'WEAPON_PISTOL_MK2', 'WEAPON_COMBATPISTOL', 'WEAPON_APPISTOL',
        'WEAPON_PISTOL50', 'WEAPON_SNSPISTOL', 'WEAPON_SNSPISTOL_MK2', 'WEAPON_HEAVYPISTOL',
        'WEAPON_VINTAGEPISTOL', 'WEAPON_MARKSMANPISTOL', 'WEAPON_CERAMICPISTOL',
        'WEAPON_GADGETPISTOL', 'WEAPON_PISTOLXM3', 'WEAPON_REVOLVER', 'WEAPON_REVOLVER_MK2',
        'WEAPON_DOUBLEACTION', 'WEAPON_NAVYREVOLVER',
    },
    heavy = {
        -- SMG
        'WEAPON_MICROSMG', 'WEAPON_SMG', 'WEAPON_SMG_MK2', 'WEAPON_ASSAULTSMG', 'WEAPON_COMBATPDW',
        'WEAPON_MACHINEPISTOL', 'WEAPON_MINISMG', 'WEAPON_TECPISTOL',
        -- Rifles
        'WEAPON_ASSAULTRIFLE', 'WEAPON_ASSAULTRIFLE_MK2', 'WEAPON_CARBINERIFLE',
        'WEAPON_CARBINERIFLE_MK2', 'WEAPON_ADVANCEDRIFLE', 'WEAPON_SPECIALCARBINE',
        'WEAPON_SPECIALCARBINE_MK2', 'WEAPON_BULLPUPRIFLE', 'WEAPON_BULLPUPRIFLE_MK2',
        'WEAPON_COMPACTRIFLE', 'WEAPON_MILITARYRIFLE', 'WEAPON_HEAVYRIFLE',
        'WEAPON_TACTICALRIFLE', 'WEAPON_BATTLERIFLE',
        -- Machine guns
        'WEAPON_MG', 'WEAPON_COMBATMG', 'WEAPON_COMBATMG_MK2', 'WEAPON_GUSENBERG',
    },
}

-- الأسلحة المضافة (addon) تتصنف تلقائي من ammotype في qb-core/shared/weapons.lua
Config.AmmoTypes = {
    AMMO_PISTOL = 'light',
    AMMO_SMG = 'heavy',
    AMMO_RIFLE = 'heavy',
    AMMO_MG = 'heavy',
}

-- المسافات بالمتر
Config.VehicleDistance = 3.0 -- بينك وبين جسم السيارة
Config.BodyDistance = 4.0    -- بينك وبين الشخص الميت

Config.Text = {
    no_vehicle = 'ما فيه سيارة قريبة منك',
    vehicle_moving = 'لازم السيارة توقف أول',
    no_body_near = 'ما فيه شخص ميت قريب منك',
    no_body_inside = 'ما فيه شخص ميت داخل السيارة',
    no_seat = 'ما فيه مقعد فاضي',
    failed = 'ما ضبطت، جرب مرة ثانية',
    put_in = 'تم إدخال الشخص للمركبة',
    taken_out = 'تم إخراج الشخص من المركبة',
}
