// File: fn_pardon.sqf
// Author: Paratus
// Description: Pardons the selected player.

params [
	["_pardonUID", "", [""]]
];

disableSerialization;

// Error checks
if (((player getVariable ["ga_surrendered",false]) || (player getVariable ["ga_downed",false]) || (player getVariable ["ga_restrained",false])) && ((call life_adminLevel) <= 2)) exitWith {["How could you possibly pardon someone right now?", "basic"] spawn life_fnc_handleMessage;};

// Init
private _unit = objNull;
private _exit = false;
private _bountyPrice = 0;

// Check if player is the governor
if (((getPlayerUID player) isEqualTo (SRV_governorData param [0, "GovUID"])) && !(playerSide isEqualTo west) && ((call life_adminlevel) <= 2)) then {
	if (life_govClientData param [3, false]) exitWith {_exit = true};
};

// Check to exit
if (_exit) exitWith {["As the governor, you may only pardon once per world session!", "basic"] spawn life_fnc_handleMessage;};

// Check for param
if (_pardonUID isEqualTo "") then {

	// Find display
	private _display = findDisplay 2400;
	if (isNull _display) exitWith {_exit = true;};
	private _wantedList = _display displayCtrl 2402;
	private _wantedAmount = _display displayCtrl 2404;

	// Check to exit
	if ((lbCurSel _wantedList) isEqualTo -1) exitWith {_exit = true;};

	// Find data
	private _wantedData = _wantedList lbData (lbCurSel _wantedList);
	private _wantedData = parseSimpleArray _wantedData;
	_bountyPrice = parseNumber (ctrlText _wantedAmount);

	// Init
	if !(_wantedData isEqualType []) exitWith {_exit = true;};
	if !(_wantedData params ["_name", "_unitUID"]) exitWith {_exit = true;};

	// Exit
	_pardonUID = _unitUID;
};

// Find target
private _players = allPlayers;
private _unit = _players param [_players findIf {(getPlayerUID _x) isEqualTo _pardonUID}, objNull];
if (isNull _unit) exitWith {_exit = true;};
if (_bountyPrice isEqualTo 0) then {_bountyPrice = _unit getVariable ["ga_wantedAmt", 0]};

// Check to exit
if (_exit) exitWith {closeDialog 0;};

// Check if player is trying to pardon himself
if (((getPlayerUID player) isEqualTo _pardonUID) && ((call life_adminLevel) <= 2)) exitWith {["You cannot pardon yourself. Corruption only goes so far!", "basic"] spawn life_fnc_handleMessage;};

private _action = [
	format ["Are you sure you want to pardon %1 with a bounty of $%2?", name _unit, [_bountyPrice] call life_fnc_numberText],
	"Pardon Selected Player?",
	"Pardon",
	"Cancel"
] call BIS_fnc_guiMessage;

if (_action) then {

	closeDialog 0;

	// Exit with governor pardon process
	if ((getPlayerUID player) isEqualTo (SRV_governorData param [0, ""]) && !(playerSide isEqualTo west)) exitWith {
		[["recievePardon", [player, getPlayerUID player, profileName]], "life_fnc_govPardon", _unit] call life_fnc_MP;
		[format ["You are attempting to pardon %1, please wait while they accept or decline your offer.", [name _unit] call life_fnc_cleanName]] spawn life_fnc_handleMessage;
		life_govClientData set [3, true];
		[21] call life_fnc_ClUpdatePartial;
	};

	// Pardon player
	[[_pardonUID], "TON_fnc_wantedPardon", 2] call life_fnc_MP;
	[[0, format ["%1 has been pardoned by %2", [name _unit] call life_fnc_cleanName, [profileName] call life_fnc_cleanName]],"life_fnc_broadcast",-2] call life_fnc_MP;

	[["-PARDON-", player, profileName, format ["pardoned %1 (%2) with a bounty of $%3.", name _unit, _pardonUID, _bountyPrice]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

	// HandleQuestActions (Search me to find all handlers)
	[["action", "getpardonbycop", 1], "life_fnc_handleQuest", _unit] spawn life_fnc_MP;
	["action", "pardon", 1] call life_fnc_handleQuest;
	
	private _bountyHunters = allPlayers select {!(((_x getVariable ["ga_myBounties", []]) findIf {_pardonUID in _x}) isEqualTo -1)};
	if !(_bountyHunters isEqualTo []) then {
		[_pardonUID, false] remoteExec ["life_fnc_removeBounty", _bountyHunters];
	};

	if (life_allPointsBulletin param [1, "hehe"] isEqualTo _pardonUID) then {
		life_allPointsBulletin = [];
		publicVariable "life_allPointsBulletin";
	};
};
