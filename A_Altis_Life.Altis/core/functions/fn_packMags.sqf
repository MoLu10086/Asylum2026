// File: fn_packMags.sqf
// Author: Jesse "tkcjesse"
// Credits to Exilemod for the base of this
// Description: Consolidates partially filled magazines of the same type into full ones, leaving a single remainder mag. Replaces the outlw_magRepack addon. Bound to Ctrl+R in fn_keyDownHandler.

if !(alive player) exitWith {};
if (life_action_in_use) exitWith {["You are already performing another action.", "basic"] spawn life_fnc_handleMessage;};

// Nothing to do unless at least one type has two or more stacks
private _magTypes = [];
{
	if (!(_x in _magTypes) && {(getNumber (configFile >> "CfgMagazines" >> _x >> "count")) > 1}) then {
		_magTypes pushBack _x;
	};
} forEach (magazines player);

if (_magTypes isEqualTo []) exitWith {["You have no magazines that can be repacked.", "basic"] spawn life_fnc_handleMessage;};

life_action_in_use = true;

// Create the progress bar
disableSerialization;
private _text = "Combining Magazines";
private _control_group = [] call life_fnc_createProgressBar;
private _progress = _control_group controlsGroupCtrl 100;
private _pgText = _control_group controlsGroupCtrl 200;
_pgText ctrlSetText format ["%2 (1%1)...", "%", _text];
_progress progressSetPosition 0.01;

private _cP = 0.01;
private _exit = false;

while {true} do {
	uiSleep 0.1;
	_cP = _cP + 0.01;
	_progress progressSetPosition _cP;
	_pgText ctrlSetText format ["%3 (%1%2)...", round (_cP * 100), "%", _text];

	if (_cP >= 1) exitWith {};
	if !(alive player) exitWith {_exit = true;};
	if (life_interrupted) exitWith {_exit = true; life_interrupted = false;};
};

// Always tear the bar down, on every exit path
[_control_group] call life_fnc_deleteProgressBar;
life_action_in_use = false;
player playActionNow "stop";

if (_exit) exitWith {["Magazine repacking stopped.", "basic"] spawn life_fnc_handleMessage;};

// Pool every round of a given type, then hand back full mags plus one remainder
private _fnc_repackMags = {
	params ["_magClassname"];

	private _ammoPerMagazine = getNumber (configFile >> "CfgMagazines" >> _magClassname >> "count");
	if (_ammoPerMagazine <= 1) exitWith {};

	private _equippedAmmo = 0;
	{
		if ((_x param [0, ""]) isEqualTo _magClassname) then {
			_equippedAmmo = _equippedAmmo + (_x param [1, 0]);
		};
	} forEach (magazinesAmmo player);

	player removeMagazines _magClassname;

	private _ammoToRefund = _equippedAmmo;
	while {_ammoToRefund > 0} do {
		private _ammoToRefundThisRound = _ammoToRefund min _ammoPerMagazine;
		player addMagazine [_magClassname, _ammoToRefundThisRound];
		_ammoToRefund = _ammoToRefund - _ammoToRefundThisRound;
	};
};

{[_x] call _fnc_repackMags;} forEach _magTypes;

// Repacking rewrites the player's magazines, so persist it like the take/put handlers do: refresh the life_gear cache, then push a partial update. saveGear's own flag only syncs for civilians, so call ClupdatePartial directly.
[false] call life_fnc_saveGear;
[3] call life_fnc_ClupdatePartial;

["All magazines have been repacked.", "basic"] spawn life_fnc_handleMessage;
