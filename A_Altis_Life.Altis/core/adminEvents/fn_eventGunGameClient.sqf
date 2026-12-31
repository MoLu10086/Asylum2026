// File: fn_eventGunGameClient.sqf
// Author: Henry
// Description: Setup gun game clientside

// Error check
if !(playerSide isEqualTo civilian) exitWith {};
if (SRV_adminEvent select 1) exitWith {["You cannot join the admin event in progress.", "basic"] spawn life_fnc_handleMessage;};
if (player getVariable ["ga_downed", false] || player getVariable ["ga_restrained", false] || ((life_is_arrested select 0) isEqualTo 1)) exitWith {["You cannot join the admin event at this time.", "basic"] spawn life_fnc_handleMessage;};

// Init variables
life_inEvent = true;
life_gunGameKills = 0;
private _preEventLoadout = getUnitLoadout player;
private _preEventSkins = life_uniformBackpack_skins;
private _preEventPos = if (surfaceIsWater (getPosATL player)) then {getPosASL player} else {getPosATL player};
private _asy_player = player;
private _location = (["getLocationByID", (SRV_adminEvent select 3)] call life_fnc_eventCfg) select 2;

// Add player as an event participant
[[true, player], "TON_fnc_eventParticipants", 2] spawn life_fnc_MP;

// Blackout screen
[_location, 0, {SRV_adminEvent select 1 || !(SRV_adminEvent select 0)}, "Gun Game Admin Event"] spawn life_fnc_uavCinematic;
titleText ["Welcome to the Gun Game Admin Event<br/>To win, you must get a kill with each of the 15 weapons<br/>A kill will advance you to the next weapon<br/>Leaving the play area will kill you<br/>May the best shooter win!", "PLAIN DOWN", -1, true, true];
disableUserInput true;
[player] join grpNull;

// Vehicle check
if !(isNull objectParent player) then {moveOut player;};

uiSleep 2;

// Init spawns
private _asy_pos = _location;
while {_asy_pos isEqualTo _location} do {
	_asy_pos = [_location, 1, 250, 1, 0, 0, 0, [], _location] call BIS_fnc_findSafePos;
};
player setPos _asy_pos;

// Play area trigger
[_asy_player] spawn{

	params [
		["_asy_player", objNull, [objNull]]
	];

	private _location = (["getLocationByID", (SRV_adminEvent select 3)] call life_fnc_eventCfg) select 2;

	while {!isNil "SRV_adminEvent" && SRV_adminEvent select 0 && ((SRV_adminEvent select 2) isEqualTo 1)} do {
		if (player distance _location > 300 && !(player distance (getMarkerPos "Respawn_west") < 1000)) then {
			_asy_player setDamage 1;
			systemChat "You stepped out of the play area!";
		};
		uiSleep 1;
	};
};

// Wait for event start
waitUntil {SRV_adminEvent select 1 || !(SRV_adminEvent select 0)};

// Release player
disableUserInput false;
player switchMove "AmovPercMstpSnonWnonDnon";
if (sunOrMoon < 0.5) then {player action ["nvGoggles", player];};

if (SRV_adminEvent select 1) then {
	// Default setUnitLoadout
	private _defaultGear = [["arifle_RPK12_F","","","",["75rnd_762x39_AK12_Mag_F",150],[],""],[],[],["U_B_Wetsuit",[]],["V_TacVest_oli",[]],["B_Carryall_cbr",[["75rnd_762x39_AK12_Mag_F",2,150]]],"H_HelmetB_light","",[],["ItemMap","","","ItemCompass","ItemWatch","Integrated_NVG_F"]];
	player setUnitLoadout _defaultGear;

	{
		// Remove Y
		_x params ["_item"];
		private _num = missionNamespace getVariable (format ["life_inv_%1", _item]);
		if (_num > 0) then {[false, _item, _num] call life_fnc_handleInv};
	} forEach ["defib", "bloodbag", "cocainep", "redgull"];

	// Wait for event end
	waitUntil {!(SRV_adminEvent select 0) && !life_isDead && !(player distance (getMarkerPos "respawn_west") < 1000)};
	uiSleep 10;
};


// Remove player as an event participant
[[false, player], "TON_fnc_eventParticipants", 2] spawn life_fnc_MP;

if (life_isDead) then {
	["You have 45 seconds to respawn, in order to keep your pre-event position and loadout!", "warning"] spawn life_fnc_handleMessage;
	uiSleep 45;
};

// Reset player
life_inEvent = false;
life_gunGameKills = 0;
player setUnitLoadout _preEventLoadout;
life_uniformBackpack_skins = _preEventSkins;
if (surfaceIsWater _preEventPos) then {player setPosASL _preEventPos} else {player setPosATL _preEventPos};
player setDamage 0;
[player] joinSilent life_old_group;
titleText ["You have been given back your previous loadout", "PLAIN DOWN"];
[] call life_fnc_hudUpdate;

[] spawn{
  uiSleep 0.5;
  [uniform player, "setUniform", ""] call life_fnc_clothingTextures;
  [backpack player, "setBackpack", ""] call life_fnc_clothingTextures;
  [] call life_fnc_hudUpdate;
};
