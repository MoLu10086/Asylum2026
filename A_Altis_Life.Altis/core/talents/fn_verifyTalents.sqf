// File: fn_verifyTalents.sqf
// Author: Solarmender
// Verifies that player talents exist

if !(playerSide isEqualTo civilian) exitWith {};

// Verify player talents are valid
private _talentsToRemove = life_side_talents select {["getRowByID", _x] call life_fnc_talentCfg isEqualTo []};

if (_talentsToRemove isNotEqualTo []) then {
	// Cant delete array element while looping through that array. This loop will delete
	{
		private _talent = _x;
		life_side_talents deleteAt (life_side_talents findIf {_x isEqualTo _talent});
	} forEach _talentsToRemove;

	[4] call life_fnc_ClupdatePartial;
};
