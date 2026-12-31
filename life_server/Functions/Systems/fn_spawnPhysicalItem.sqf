/*
    File: fn_spawnPhysicalItem.sqf
    Author: Kurt Reanolds

    Description:
    Removes a specific piece of gear from the player and drops it to the ground.
*/

params [
  ["_classname","",[""]],
  ["_count",0,[0]],
  ["_playertarget",objNull,[objNull]],
  ["_player",objNull,[objNull]],
  ["_holder",objNull,[objNull]]
];

if !(isNull _holder) then {
    // Check to make sure the distance between the player and the nearest ground weapon holder on the ground is less than 5 meters.
    private _distance = _player distance2D _holder;
    if (_distance > 5) then {
         _holder = createVehicle ["groundWeaponHolder", getPosATL _player, [], 0, "CAN_COLLIDE"] ;
         // serv_weaponholder_cleanup pushBack [_holder,(serverTime + (900))];
    };
} else {
    // -- code for creating a new ground holder
    _holder = createVehicle ["groundWeaponHolder", getPosATL _player, [], 0, "CAN_COLLIDE"] ;
    // serv_weaponholder_cleanup pushBack [_holder,(serverTime + (900))];
};

// Get the item class for different adds
private _itemClass = ([_classname] call BIS_fnc_itemType) select 1;

// Switch for different amounts
switch _itemClass do {
    case "Backpack": {
        _holder addBackpackCargoGlobal [_classname, _count];
    };
    default {
        if ((_itemClass isKindOf ["Rifle", configFile >> "CfgWeapons"]) || (_itemClass isKindOf ["Launcher", configFile >> "CfgWeapons"]) || (_itemClass isKindOf ["Pistol", configFile >> "CfgWeapons"])) then {
            _holder addWeaponCargoGlobal [_classname, _count];
        } else {
            _holder addItemCargoGlobal [_classname, _count];
        };
    };
};

// Save the gear on the player
[true] remoteExecCall ["life_fnc_saveGear", _player, false];
