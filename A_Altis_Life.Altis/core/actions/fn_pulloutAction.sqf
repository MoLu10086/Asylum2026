// File: fn_pulloutAction.sqf
// Author: Tonic
// Description: Pulls civilians out of a car if it's stopped.

params [
	["_vehicle",objNull,[objNull]]
];

if (player distance _vehicle > 8) exitWith {};

private _crew = crew _vehicle;
private _toPull = 0;

{
	if !(alive _x) then {
		private _asy_pos = (vehicle _x) modelToWorld [-2,0,0];
		_x setPos _asy_pos;
	} else {
		if ((_x getVariable ["ga_restrained",false]) || (_x getVariable ["ga_downed",false]) || playerSide isEqualTo west || ((playerSide isEqualTo civilian) && {cursorTarget in life_vehicles})) then {
			_x setVariable ["ga_transporting",nil,true];
			_x setVariable ["ga_escorting",nil,true];
			[[player],"life_fnc_pullOutVeh",_x,false,false] spawn life_fnc_MP;
			_toPull = _toPull + 1;
		};
	}
} forEach _crew;

if (_toPull isEqualTo 0) then {["There is nobody in this vehicle who you're able to remove!", "basic"] spawn life_fnc_handleMessage;};
