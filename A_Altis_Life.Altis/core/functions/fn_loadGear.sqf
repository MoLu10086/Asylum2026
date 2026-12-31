// File: fn_loadGear.sqf
// Author: Tonic
// Description: Loads saved civilian gear, this is limited for a reason and that's balance.

params [
	["_inJail", false]
];

waitUntil {!(isNull (findDisplay 46))};
private _itemArray = life_gear;
private _handle = [] spawn life_fnc_stripDownPlayer;
waitUntil {scriptDone _handle};

if (_itemArray isEqualTo []) exitWith {
	switch (playerSide) do {
		case west: {[] call life_fnc_copLoadout;};
		case civilian: {[] call life_fnc_civLoadout;};
		case independent: {[] call life_fnc_medicLoadout;};
	};
};

_itemArray params [
	["_armaItems",[]],
	["_virtualInv",[],[[]]],
	["_textures",[-1,-1]]
];

player setUnitLoadout _armaItems;

if !(_virtualInv isEqualTo []) then {
	if ((_virtualInv select 0) isEqualType [] && {!((_virtualInv select 0) isEqualTo [])}) then {
		// Anything seized on the way into jail must not come back out with them.
		private _seized = if !(_inJail) then {[]} else {
			private _illegalExempt = if (SRV_governorData param [3, false]) then {life_governorLegalisableItems} else {[]};
			((["getIllegalItems"] call life_fnc_virtItemCfg) apply {_x select 0}) - _illegalExempt;
		};

		{
			_x params ["_item", "_amount"];
			if !(_item in _seized) then {
				[true, _item, _amount] call life_fnc_handleInv;
			};
		} forEach (_virtualInv select 0);
	};
};

life_uniformBackpack_skins = _textures;
[_textures] spawn{
	params ["_textures"];
	uiSleep 0.5;
	
	//Check gang skin
	if ((_textures select 0) >= 500 && {!([uniform player, "checkGangSkin", _textures select 0] call life_fnc_clothingTextures)}) then {_textures set [0, -1];};
	if ((_textures select 1) >= 500 && {!([uniform player, "checkGangSkin", _textures select 1] call life_fnc_clothingTextures)}) then {_textures set [1, -1];};

	if !((_textures select 0) isEqualTo -1) then {[uniform player, "setIdx", _textures select 0] call life_fnc_clothingTextures;};
	if !((_textures select 1) isEqualTo -1) then {[backpack player, "setIdx", _textures select 1] call life_fnc_clothingTextures;};
};

if (_inJail && {!(weapons player isEqualTo [])}) then {removeAllWeapons player;};