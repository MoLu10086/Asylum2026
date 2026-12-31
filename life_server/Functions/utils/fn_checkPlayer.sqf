// File: fn_checkPlayer.sqf
// Author: Jesse "tkcjesse"
// Description: Checks to see if a player is spoofing a PID

params [
	["_unit",objNull,[objNull]],
	["_pid","",[""]]
];

private _return = false;
if !(_pid isEqualTo (getPlayerUID _unit)) then {
	[99, _unit, format ["Potential PID Spoof: Provided: %1 -- Server: %2", _pid, getPlayerUID _unit], "log"] spawn TON_fnc_logIt;
	(format ["-PID SPOOF- Provided: %1 -- Server: %2", _pid, getPlayerUID _unit]) call TON_fnc_logIt;
	_return = true;
};

if !(isRemoteExecuted) then {
	_return;
};
