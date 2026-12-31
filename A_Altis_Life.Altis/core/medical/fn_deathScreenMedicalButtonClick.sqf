// File: fn_deathScreenMedicalButtonClick.sqf
// Author: Tonic
// Desc: This file is the pre-amptive checkup to the request (basically the menu button click)

params [
	["_doRequest",false,[false]]
];

// Sanity checks
if (time < (player getVariable ["ga_next_revive", -1000])) then {
	titleText [format ["You were recently revived and cannot be revived again for %1 seconds.", ceil ((player getVariable ["ga_next_revive", -1000]) - time)], "PLAIN DOWN"];
};

if !(life_corpse getVariable ["ga_revivable", false]) then {
	life_corpse setVariable ["ga_revivable", true, true];
	life_corpse setVariable ["ga_faction", playerSide, true];
};

// retrieve all medics and send the request to them (hence medicRequests)
private _toSend = (allPlayers - [allDeadMen] - [player]) select {(side _x isEqualTo west && _x getVariable ["ga_copRole", ""] in ["medic", "all"]) || side _x isEqualTo independent};

if (_doRequest) then {
	private _action = ["You are going to request a Medic to your location. Are you sure you want to continue?", "Request Medic", "Yes", "No"] call BIS_fnc_GUIMessage;
	if !(_action) exitWith {};

	[[player, life_corpse], "life_fnc_sendRequestToMedic", _toSend] spawn life_fnc_MP;
};

// Create a thread to monitor duration since last request (prevent spammage).
[_doRequest] spawn{
	params ["_doRequest"];
	private _requestBtn = (findDisplay 7300) displayCtrl 7303;
	private _allowBtn = (findDisplay 7300) displayCtrl 7306;

	if (_doRequest) then {
		player setVariable ["ga_medRequest", true];
		_requestBtn ctrlEnable false;
	};

	_allowBtn ctrlEnable false;
	uiSleep (2 * 60);

	player setVariable ["ga_medRequest", false];
	_requestBtn ctrlEnable true;
	_allowBtn ctrlEnable true;
};
