// File: fn_onPutItem.sqf
// Author: Tonic
// Description: Syncs changes to containers in houses?

params [
	["_unit", objNull, [objNull]],
	["_container", objNull, [objNull]],
	["_item", "", [""]]
];

if (life_laser_inprogress) exitWith {deleteVehicle _container};
if (isNull _unit || _item isEqualTo "") exitWith {};

// Can't stash the free event loadout gear anywhere, undo the move and hand the item back
if ((player getVariable ["ga_eventSpawn", false]) && {_item in (player getVariable ["ga_eventLoadoutGear", []])}) exitWith {
	switch (true) do {
		// Backpacks
		case (_item isKindOf ["Bag_Base", configFile >> "CfgVehicles"]): {
			_container addBackpackCargoGlobal [_item, -1];
			if (backpack player isEqualTo "") then {player addBackpack _item};
		};
		// Weapons and binoculars
		case ((getNumber (configFile >> "CfgWeapons" >> _item >> "type")) in [1, 2, 4, 4096]): {
			private _weaponItems = ((weaponsItemsCargo _container) select {(_x param [0, ""]) isEqualTo _item}) param [0, []];
			_container addWeaponCargoGlobal [_item, -1];
			if !(_item in (weapons player)) then {
				player addWeapon _item;
				// Hand back whatever was attached to or loaded in it
				{
					if !(_x isEqualTo "" || {_x isEqualTo []}) then {player addWeaponItem [_item, _x, true]};
				} forEach (_weaponItems select [1]);
			};
		};
		// Uniforms, vests, headgear and goggles
		default {
			_container addItemCargoGlobal [_item, -1];
			switch (getNumber (configFile >> "CfgWeapons" >> _item >> "ItemInfo" >> "type")) do {
				case 801: {if (uniform player isEqualTo "") then {player forceAddUniform _item}};
				case 701: {if (vest player isEqualTo "") then {player addVest _item}};
				case 605: {if (headgear player isEqualTo "") then {player addHeadgear _item}};
				default {if (goggles player isEqualTo "") then {player addGoggles _item}};
			};
		};
	};

	// Ground holders only exist to hold what was dropped into them, clean the holder up once it is empty
	if (_container isKindOf "WeaponHolderSimulated" || {_container isKindOf "GroundWeaponHolder"}) then {
		uiSleep 0.25;
		if ((weaponCargo _container) isEqualTo [] && {(itemCargo _container) isEqualTo []} && {(magazineCargo _container) isEqualTo []} && {(backpackCargo _container) isEqualTo []}) then {
			deleteVehicle _container;
		};
	};

	["You cannot store or drop your event loadout gear.", "basic"] spawn life_fnc_handleMessage;
};

if (life_eviSpawn || life_activeSWAT || life_activeEnhancedResponse) exitWith {};
if (playerSide isEqualTo independent) exitWith {};

if (typeOf _container == "GroundWeaponHolder") then {
	[[_container,450], "TON_fnc_setCleanTime", 2] spawn life_fnc_MP;
};

[["-STOREDITEM-", player, profileName, format["Stored %1 in %2 | Owners: %3 :: %4 - %5 - %6 - %7. Position: %8", _item, typeOf _container, _container getVariable ["ga_vehOwners", ["No Owner"]], getWeaponCargo _container, getItemCargo _container, getBackpackCargo _container, getMagazineCargo _container, getPosATL player]],"TON_fnc_logIt",false] call life_fnc_MP;

[false] call life_fnc_saveGear;
[3] call life_fnc_ClupdatePartial;
