// File: fn_spectateSwitchTarget.sqf
// Description: onLBSelChanged handler for the in-spectate player list. Re-targets the live
// spectate session to the clicked player without leaving spectate mode (no F10/re-open needed).

params [["_ctrl", controlNull, [controlNull]], ["_index", -1, [0]]];

if ((call life_adminLevel) <= 1) exitWith {};
if (isNil "suspectESP_suspectObj") exitWith {};
if (isNull _ctrl || {_index < 0}) exitWith {};

private _dataStr = _ctrl lbData _index;
if (_dataStr isEqualTo "") exitWith {};

private _newTarget = missionNamespace getVariable _dataStr;
if (isNil "_newTarget") exitWith {};
if (isNull _newTarget || {!isPlayer _newTarget}) exitWith {};

if (_newTarget isEqualTo suspectESP_suspectObj) exitWith {};

[["-ADMINACTION-", player, profileName, format ["switched spectate target to %1 (%2).", _newTarget getVariable ["ga_name", [name _newTarget] call life_fnc_cleanName], getPlayerUID _newTarget]], "TON_fnc_logIt", 2] spawn life_fnc_MP;

suspectESP_suspectObj = _newTarget;
_newTarget switchCamera "INTERNAL";

// Re-arm bullet tracing on the new target
if (!(isNil "suspectESP_tracingBulletsOn") && suspectESP_tracingBulletsOn) then {
	if !(isNil "suspectESP_traceHandle") then {terminate suspectESP_traceHandle;};
	BIS_tracedShooter = nil;
	suspectESP_traceHandle = [_newTarget, 3600] spawn BIS_fnc_traceBullets;
};

[[player, getPlayerUID player, _newTarget, getPlayerUID _newTarget], "TON_fnc_adminPlayerQuerySRV", 2] spawn life_fnc_MP;

[format ["<t color='#FF0000'><t size='1.5'><t align='center'>Spectating Suspect<br/><br/></t></t></t>You are now spectating: %1", _newTarget getVariable ["ga_name", [name _newTarget] call life_fnc_cleanName]], "shortwarning"] spawn life_fnc_handleMessage;

[1] call life_fnc_spectatePlayerList;
