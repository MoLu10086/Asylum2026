// File: fn_dominationEventGearCheck.sqf
// Author: ObiWoki
params [
	["_caseType", "", [""]],
    ["_preText", "", [""]]
];

// Banned items list (Add the classnames of the items you want to ban)
private _bannedItems = [
    // 9M135 Vorona
    "launch_O_Vorona_brown_F",
    "launch_O_Vorona_green_F",

    // ASP-1 Kir 12.7 mm
    "srifle_DMR_04_F",
    "srifle_DMR_04_Tan_F",
    "10Rnd_127x54_Mag",

    // Cyrus 9.3 mm
    "srifle_DMR_05_blk_F",
    "srifle_DMR_05_hex_F",
    "10Rnd_93x64_DMR_05_Mag",

    // GM6 Lynx 12.7 mm
    "srifle_GM6_F",
    "srifle_GM6_camo_F",
    "srifle_GM6_ghex_F",
    "5Rnd_127x108_Mag",
    "5Rnd_127x108_APDS_Mag",

    // M320 LRR .408
    "srifle_LRR_F",
    "srifle_LRR_camo_F",
    "srifle_LRR_tna_F",
    "7Rnd_408_Mag",

    // MAAWS Mk4 Mod 1
    "launch_MRAWS_green_F",
    "launch_MRAWS_olive_F",
    "launch_MRAWS_sand_F",
    "MRAWS_HEAT_F",
    "MRAWS_HE_F",
    "MRAWS_HEAT55_F",

    // MAR-10 .338
    "srifle_DMR_02_F",
    "srifle_DMR_02_camo_F",
    "srifle_DMR_02_sniper_F",
    "10Rnd_338_Mag",

    // Navid 9.3
    "MMG_01_hex_F",
    "MMG_01_tan_F",
    "150Rnd_93x64_Mag",

    // PCML
    "launch_NLAW_F",
    "NLAW_F",

    // SPMG .338
    "MMG_02_black_F",
    "MMG_02_camo_F",
    "MMG_02_sand_F",
    "130Rnd_338_Mag",

    // Titan MPRL Compact
    "launch_Titan_short_F",
    "launch_O_Titan_short_ghex_F",
    "launch_I_Titan_short_F",
    "launch_B_Titan_short_F",
    "launch_B_Titan_short_tna_F",
    "Titan_AT",
    "Titan_AP"
];

// Get the player unit
private _player = player;

// Combine all items (weapons, equipment, and items in containers) into a single array
_allItems = weapons _player +
            items _player +
            assignedItems _player +
            uniformItems _player +
            vestItems _player +
            backpackItems _player +
            [primaryWeapon _player, secondaryWeapon _player, handgunWeapon _player, uniform _player, vest _player, backpack _player, headgear _player, goggles _player];

switch (_caseType) do {
	case ("deleteGear"): {
        if (player inPolygon life_polygonDomination && (SRV_dominationEvent select 0) && (SRV_dominationEvent select 5)) exitWith {};

        // Loop through all items on the player
        private _succes = false;
        {
            _item = _x;

            // If the item is found in the banned list, remove it
            if (_item in _bannedItems) then {
                _succes = true;
                // Remove the item from the player based on its type
                _player removeWeapon _item;        // Remove any weapons
                _player removeItem _item;          // Remove general items (uniforms, vests, equipment)
                _player unassignItem _item;        // Unassign any assigned items (e.g., GPS)

                // Remove from storage containers (uniform, vest, backpack)
                _player removeItemFromUniform _item;
                _player removeItemFromVest _item;
                _player removeItemFromBackpack _item;

            };
        } forEach _allItems;

        if (_succes) then {
            _postText = "Some items in your inventory related to strife domination have been removed from your inventory because they are banned in normal life gameplay";
            private _text = if (_preText == "") then {_postText} else {format ["%1<br /><br />%2", _preText, _postText]};
            [_text, "dom_event_short"] spawn life_fnc_handleMessage;
        };
    };
    case ("checkGear"): {
        private _succes = false;
        // Loop through all items on the player
        {
            if (_x in _bannedItems) exitWith {_succes = true;};
        } forEach _allItems;
        _succes;
    };
};

