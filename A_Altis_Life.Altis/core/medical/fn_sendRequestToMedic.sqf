// File: fn_sendRequestToMedic.sqf
// Author: Tonic
// Description: Notifies the medics that someone has requested emergency and prompts them if they want to take the request or not.

params [
  ["_caller", objNull, [objNull]],
  ["_corpse", objNull, [objNull]]
];

// sanity checks
if (isNull _caller || isNull _corpse) exitWith {};
if (playerSide isEqualTo west && !(life_coprole in ["medic", "all"])) exitWith {};

// retrieve name of player
private _deadPlayerUID = _corpse getVariable ["ga_steamid", (getPlayerUID _corpse)];
private _deadPlayerName = _corpse getVariable ["ga_name", [name _corpse] call life_fnc_cleanName];

// append to request queue for this medic
life_medicLastRequest = +[_caller, _corpse, _deadPlayerUID, _deadPlayerName];

// New corpse or second request on corpse?
private _oldCorpseIDX = life_medicRequestedCorpses findIf {(_x param [1, objNull]) isEqualTo _corpse};
if (_oldCorpseIDX isNotEqualTo -1) then {
    life_medicRequestedCorpses set [_oldCorpseIDX, [_caller, _corpse, _deadPlayerUID, _deadPlayerName, time]];
} else {
    life_medicRequestedCorpses pushBack [_caller, _corpse, _deadPlayerUID, _deadPlayerName, time];
};

// inform medic about the request
["MedicalRequestEmerg", [format ["%1 is requesting a paramedic.", [name _caller] call life_fnc_cleanName]]] call BIS_fnc_showNotification;
[format ["You have received a new paramedic request from %1 who is %2 meters away. Press 8 to accept.", name _caller, [floor (player distance _corpse)] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;

// this doesn't make any sense therefor ill comment it out right now
// if !(isNull (findDisplay 352000)) then {
//     [] spawn life_fnc_medicRespondMenu;
// };
