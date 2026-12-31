// File: fn_applyLoadoutDiff.sqf
// Author: Asylum
// Description: Hands over the plan life_fnc_loadoutDiff worked out - only missing pieces are added, nothing the player already had is stripped.
// The exception is spent magazines of a type the loadout carries, which are binned so the fresh ones take their place.
// Must be spawned, not called - it waits on life_fnc_handleItem between steps.
// Params:
//   0: ARRAY - the plan returned by life_fnc_loadoutDiff

params [
	["_plan", [], [[]]]
];

_plan params [
	["_give", [], [[]]],
	["_magRemove", [], [[]]],
	["_magRefill", [], [[]]],
	["_virtualGive", [], [[]]]
];

// Bin the spent spares first so the fresh ones have somewhere to land.
{
	_x params ["_class", "_ammo"];
	player removeMagazine [_class, _ammo];
} forEach _magRemove;

// Split by item type, because order matters: containers must exist before anything goes in them, and weapons must be held before life_fnc_accType can tell which gun an attachment belongs to.
private _uniform = [];
private _vest = [];
private _backpack = [];
private _worn = [];
private _assigned = [];
private _weapons = [];
private _attachments = [];
private _magazines = [];
private _misc = [];

{
	_x params ["_class", "_count"];
	private _details = [_class] call life_fnc_fetchCfgDetails;

	if !(_details isEqualTo []) then {
		private _entry = [_class, _count];

		switch (_details select 6) do {
			case "CfgVehicles": {_backpack pushBack _entry};
			case "CfgGlasses": {_worn pushBack _entry};
			case "CfgMagazines": {_magazines pushBack _entry};

			case "CfgWeapons": {
				private _isGun = false;
				if ((_details select 4) in [1, 2, 4, 5, 4096]) then {
					_isGun = if ((_details select 4) isEqualTo 4096) then {(_details select 5) isEqualTo -1} else {true};
				};

				if (_isGun) then {
					_weapons pushBack _entry;
				} else {
					private _itemInfo = _details select 5;

					switch (true) do {
						case (_itemInfo isEqualTo 801): {_uniform pushBack _entry};
						case (_itemInfo isEqualTo 701): {_vest pushBack _entry};
						case (_itemInfo isEqualTo 605): {_worn pushBack _entry};
						case (_itemInfo in [101, 201, 301]): {_attachments pushBack _entry};
						case (_itemInfo in [0, 616, 621]): {_assigned pushBack _entry};
						default {_misc pushBack _entry};
					};
				};
			};
		};
	};
} forEach _give;

private _fnc_handOver = {
	params ["_list", ["_onGun", false], ["_override", false]];

	{
		_x params ["_class", "_count"];
		for "_i" from 1 to _count do {
			private _handle = [_class, true, false, _onGun, _override] spawn life_fnc_handleItem;
			waitUntil {scriptDone _handle};
		};
	} forEach _list;
};

// Swapping a uniform, vest or backpack moves the old contents across inside life_fnc_handleItem, which spawns those transfers without waiting - give it a moment to settle.
[_uniform] call _fnc_handOver;
[_vest] call _fnc_handOver;
[_backpack] call _fnc_handOver;
if !(_uniform isEqualTo [] && {_vest isEqualTo []} && {_backpack isEqualTo []}) then {uiSleep 0.5};

[_worn] call _fnc_handOver;
[_assigned] call _fnc_handOver;
[_weapons] call _fnc_handOver;
[_attachments, true] call _fnc_handOver;
[_magazines] call _fnc_handOver;
[_misc, false, true] call _fnc_handOver;

// Top up the magazine already in the weapon instead of leaving them with a half-spent one.
{
	private _weapon = _x;

	if !(_weapon isEqualTo "") then {
		private _mag = switch (_forEachIndex) do {
			case 0: {(primaryWeaponMagazine player) param [0, ""]};
			case 1: {(secondaryWeaponMagazine player) param [0, ""]};
			default {(handgunMagazine player) param [0, ""]};
		};

		if (_mag in _magRefill) then {
			player setAmmo [_weapon, getNumber (configFile >> "CfgMagazines" >> _mag >> "count")];
		};
	};
} forEach [primaryWeapon player, secondaryWeapon player, handgunWeapon player];

// core\fn_survival.sqf only refreshes this on its own loop, so a fresh backpack would still be sized against the old one and life_fnc_handleInv would refuse Y items already paid for. Cops and medics run a fixed cap it never touches.
if (playerSide isEqualTo civilian) then {
	private _bp = backpack player;

	if (_bp isEqualTo "") then {
		life_maxWeight = 64;
	} else {
		life_maxWeight = 64 + round ((getNumber (configFile >> "CfgVehicles" >> _bp >> "maximumload")) / 10);
		if ("Carryall" in _bp) then {life_maxWeight = 96};
		if ("B_Bergen" in _bp && {"_F" in _bp}) then {life_maxWeight = 120};
	};
};

{
	_x params ["_shortName", "_count"];
	[true, _shortName, _count] call life_fnc_handleInv;
} forEach _virtualGive;

[] spawn {
	uiSleep 0.5;
	if !(backpack player isEqualTo "") then {
		[backpack player, "setBackpack", ""] call life_fnc_clothingTextures;
	};

	if !(uniform player isEqualTo "") then {
		[uniform player, "setUniform", ""] call life_fnc_clothingTextures;
	};
};

[false] call life_fnc_saveGear;
