// File: fn_saveGear.sqf
// Author: Tonic
// Description: Saves the players gear for syncing to the database for persistence..

params [
	["_save", false, [false]]
];

if (((life_is_arrested select 0) isEqualTo 1) || player getVariable ["ga_SRTActive",false] || (player distance (getMarkerPos "respawn_west") < 1000) || life_isDead) exitWith {};

private _loadout = getUnitLoadout player;
private _formatedInv = [];
private _formatedWeight = 0;

{
	private _val = missionNameSpace getVariable format ["life_inv_%1", _x];

	if (_val > 0) then {
		private _itemWeight = (["getItemWeight", _x] call life_fnc_virtItemCfg) * _val;
		_formatedInv pushBack [_x, _val];
		_formatedWeight = _formatedWeight + _itemWeight;
	};
} forEach ([2] call life_fnc_virtItemCfg);

private _return = [_loadout, [_formatedInv, _formatedWeight], life_uniformBackpack_skins];

life_gear = _return;
if (_save && {playerSide isEqualTo civilian}) then {[3] call life_fnc_ClupdatePartial;};
