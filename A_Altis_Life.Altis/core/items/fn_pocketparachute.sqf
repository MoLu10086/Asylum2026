// File: fn_pocketparachute.sqf
// Author: Mitch
// Description: Deploys a parachute for the player

// Exit checks
if ((getPosATL player) select 2 < 50) exitWith {["You do not have enough altitude to deploy a parachute. (50m)", "basic"] spawn life_fnc_handleMessage;};
if (isTouchingGround (vehicle player)) exitWith {["You are not falling. What could you possibly want with a parachute?", "basic"] spawn life_fnc_handleMessage;};

// Use redgull
if ([false, "pparachute", 1] call life_fnc_handleInv) then {

	_parachute = "Steerable_Parachute_F" createVehicle (getpos player); 
	_parachute setPos (player ModelToWorld [0,0,3]); 
	_parachute setDir (getDir player); 
	player moveInDriver _parachute;
} else {
	["You don't have a pocket parachute, RIP", "basic"] spawn life_fnc_handleMessage;
};
