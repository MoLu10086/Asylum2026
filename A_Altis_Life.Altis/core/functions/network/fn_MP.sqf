// File: fn_MP.sqf
// Modified to use remoteExec instead of BIS_fnc_MP variation

/*
if (count life_mpCalls >= 40) then {
	private _mpCalls = +life_mpCalls;
	life_mpCalls = [];
	[[8, player, _mpCalls], "TON_fnc_hackDetection", 2] call life_fnc_MP;
};
*/

//life_mpCalls pushBack (_this select 1);

with missionNamespace do {
	params [
		["_params", [], [[]]],
		["_functionName", "" , [""]],
		["_target", false, [objnull,false,0,[],sideUnknown,grpNull,""]],
		["_isPersistent", false, [false,""]],
		["_isCall", false, [false]]
	];

	if (_target isEqualType 0) then {
		if (isServer && !isDedicated) then {
			if (_target isEqualTo -2) then {_target = 0;};
		};
	};

	if (_target isEqualType true) then {
		_target = [2,0] select _target;
	};

	if (_target isEqualType [] && {(count _target) isEqualTo 0}) exitWith {};

	if (_isCall) then {
		_params remoteExecCall [_functionName, _target, _isPersistent];
	} else {
		_params remoteExec [_functionName, _target, _isPersistent];
	};
};
