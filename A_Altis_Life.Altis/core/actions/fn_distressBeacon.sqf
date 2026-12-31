#include "..\..\macro.h"
if (scriptAvailable(90)) exitWith {["You can only request backup once every 90 seconds"] spawn life_fnc_handleMessage;};
// File: fn_requestSuperior.sqf
// Author: Mitch
// Description: Request a superior

//if ([false, "distressBeacon", 1] call life_fnc_handleInv) then {
//	([true, "distressBeacon", 1] call life_fnc_handleInv);};


private _message = "A Union Member has activated their distress beacon.";
private _playerName = name player;

[[2,player,call life_copLevel,_message],"TON_fnc_handleDispatch",false] call life_fnc_MP;
["You have pinged the APD with your distress beacon", "basic"] spawn life_fnc_handleMessage;