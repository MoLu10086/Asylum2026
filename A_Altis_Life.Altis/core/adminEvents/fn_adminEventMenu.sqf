#include "..\..\macro.h"
// File: fn_adminEventMenu.sqf
// Author: Henry
// Description: Opens admin event menu

disableSerialization;

// Open menu
createDialog "life_admin_event_menu";

// Exit check
if ((call life_adminLevel) <= 2 && (call life_eventCoordinatorLevel) <= 0) exitWith {closeDialog 0;};

waitUntil {!isNull (findDisplay 3900)};
private _display = findDisplay 3900;
private _eventList = _display displayCtrl 3901;
private _eventLocationsList = _display displayCtrl 3902;

// Hide chat
showChat false;

private _eventData = ["getEvents"] call life_fnc_eventCfg;

lbClear _eventList;
private _index = -1;
{
	if (_x select 4 && (call life_adminLevel) < 4) then { Continue };
	_index = _eventList lbAdd format ["%1", _x select 1];
	_eventList lbSetData [_index, str (_x select 0)];
} forEach _eventData;

private _action = if ((call life_eventCoordinatorLevel) > 0) then {"-ECACTION-"} else {"-ADMINACTION-"};
[[_action, player, (profileName), format ["accessed the event menu."]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

waitUntil {isNull _display};

// Enable chat
showChat true;
