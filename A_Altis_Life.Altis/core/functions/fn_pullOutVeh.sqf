// File: fn_pullOutVeh.sqf
// Author: Tonic

params [
	["_unit",objNull,[objNull]]
];

if ((playerSide isEqualTo west && !((player getVariable["ga_restrained",false]) || (player getVariable["ga_downed",false]))) || (isNull objectParent player)) exitWith {};
if (player getVariable ["ga_downed",false]) then {
	player setUnconscious false;
};

if (player getVariable ["ga_restrained",false]) then {
	detach player;
	player setVariable ["ga_escorting",nil,true];
	player setVariable ["ga_transporting",nil,true];
};

player action ["Eject", vehicle player];
player action ["GetOut", vehicle player];
//life_in_vehicle = false;

waitUntil {isNull objectParent player};

if (player getVariable ["ga_downed",false]) then {
	player setUnconscious true;
	player setVelocity [0,0,0];
};

titleText["You have been pulled out of the vehicle","PLAIN DOWN"];
titleFadeOut 4;
