// File: fn_loadDeadGear.sqf
// Author: Tonic

params [
	["_loadout",[],[[]]]
];

_loadout params [
	"_primary",
	"_launcher",
	"_handgun",
	"_magazines",
	"_uniform",
	"_vest",
	"_backpack",
	"_items",
	"_primitems",
	"_secitems",
	"_handgunitems",
	"_uitems",
	"_vitems",
	"_bitems",
	"_headgear",
	"_goggles"
];

//Strip the unit down
RemoveAllWeapons player;
{player removeMagazine _x;} forEach (magazines player);
removeUniform player;
removeVest player;
removeBackpack player;
removeGoggles player;
removeHeadGear player;
{
	player unassignItem _x;
	player removeItem _x;
} forEach (assignedItems player);

private "_handle";
//Add the gear
if (_uniform != "") then {_handle = [_uniform,true,false,false,false] spawn life_fnc_handleItem; waitUntil {scriptDone _handle};};
if (_vest != "") then {_handle = [_vest,true,false,false,false] spawn life_fnc_handleItem; waitUntil {scriptDone _handle};};
if (_backpack != "") then {_handle = [_backpack,true,false,false,false] spawn life_fnc_handleItem; waitUntil {scriptDone _handle};};

{_handle = [_x,true,false,false,false] spawn life_fnc_handleItem; waitUntil {scriptDone _handle};} forEach _items;
if (_headgear != "") then {player addHeadGear _headgear};
if (_goggles != "") then {player addGoggles _goggles};

if (_primary != "") then {[_primary,true,false,false,false] spawn life_fnc_handleItem;};
if (_launcher != "") then {[_launcher,true,false,false,false] spawn life_fnc_handleItem;};
if (_handgun != "") then {[_handgun,true,false,false,false] spawn life_fnc_handleItem;};

{_handle = [_x,true,false,true,false] spawn life_fnc_handleItem; waitUntil {scriptDone _handle};} forEach _primitems;
{_handle = [_x,true,false,true,false] spawn life_fnc_handleItem; waitUntil {scriptDone _handle};} forEach _secitems;
{_handle = [_x,true,false,true,false] spawn life_fnc_handleItem; waitUntil {scriptDone _handle};} forEach _handgunitems;

{_handle = [_x,true,false,false,false] spawn life_fnc_handleItem; waitUntil {scriptDone _handle};} forEach _magazines;
{[_x,true,false,false,true] call life_fnc_handleItem;} forEach (_uitems);
{[_x,true,false,false,true] call life_fnc_handleItem;} forEach (_vitems);
{[_x,true,true,false,false] call life_fnc_handleItem;} forEach (_bitems);

private _TracerMag = {
	if (("tracer" find _x) != -1) exitWith {_x}; ""
} forEach magazines player;
if (!isNil "_TracerMag" && {_TracerMag != ""} && {(("tracer" find currentMagazine player) isEqualTo -1)}) then {
	player removeMagazine _TracerMag;
	player addMagazine currentMagazine player;
	player addPrimaryWeaponItem _TracerMag;
};

[] spawn{
	uiSleep 0.5;
	if !(backpack player isEqualTo "") then {
		[backpack player, "setBackpack", ""] call life_fnc_clothingTextures;
	};

	if !(uniform player isEqualTo "") then {
		[uniform player, "setUniform", ""] call life_fnc_clothingTextures;
	};
};

[false] call life_fnc_saveGear;
