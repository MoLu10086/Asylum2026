// // File: fn_initGangFortClient.sqf
// Author: ObiWoki

params [
	["_caseType", "", [""]]
];

if (_caseType == "drawHud" && !(player getVariable ["gangFortClientInitialized", false])) exitWith {[format ["The gang fortress hasn't initialized you yet, try again later!"], "warning"] call life_fnc_handleMessage;};
if (((gang_fortress_flag getVariable ["ga_gang_fortress_data", [-1, "Unknown", false]]) param [2] == false)) exitWith {};

private _drawGangFortClient = {
	createMarkerLocal ["gangfort_capturezone", getPosATL gang_fortress_flag];
	"gangfort_capturezone" setMarkerSizeLocal [80, 80];
	"gangfort_capturezone" setMarkerBrushLocal "Border";
	"gangfort_capturezone" setMarkerColorLocal "colorRed";
	"gangfort_capturezone" setMarkerShapeLocal "ELLIPSE";
	"gangfort_capturezone" setMarkerAlphaLocal 1;

	if (!isNil "SRV_tempGangRebel") then {
		{
			_x params ["_weaponShop","_vehicleShop","_spawnPoints"];

			[_weaponShop,'STAND'] call NPC_fnc_civRebelWeapon;
			[_vehicleShop,_spawnPoints,'REPAIR_VEH_KNEEL','ground'] call NPC_fnc_civRebelVehicles;
		} forEach SRV_tempGangRebel;
	};

	waitUntil {uiSleep 15; (player distance2D (getMarkerPos "gang_fortress_marker") <= 500) || ((gang_fortress_flag getVariable ["ga_gang_fortress_data", [-1, "Unknown", false]]) param [2] == false)};
	
	if ((gang_fortress_flag getVariable ["ga_gang_fortress_data", [-1, "Unknown", false]]) param [2]) then {
		player setVariable ["gangFortParticipant", true];
		[] spawn life_fnc_gangFortHud;
	};
};

switch (_caseType) do {
	case ("initMessages"): {
		player setVariable ["gangFortClientInitialized", true];
		["The Gang Fortress can now be captured for the next hour! The gang with the longest time holding will win! Two temporary safezone Rebel Outposts have been setup near the Gang Fortress!", "gang_fortress_long"] spawn life_fnc_handleMessage;
		[4, format ["Gang Fortress Is Ready For Capture!"]] call life_fnc_broadcast;
		[objNull, "fortressStart", true] call life_fnc_playSound;
		
		[] call _drawGangFortClient;
	};

	case ("missedMessages"): {
		if (player getVariable ["gangFortClientInitialized", false]) exitWith {};
		player setVariable ["gangFortClientInitialized", true];
		
		["The Gang Fortress can now be captured, it started whilst you were offline but you still have a chance! The gang with the longest time holding will win! Two temporary safezone Rebel Outposts have been setup near the Gang Fortress!", "gang_fortress_long"] spawn life_fnc_handleMessage;
		[objNull, "fortressStart", true] call life_fnc_playSound;

		[] call _drawGangFortClient;
	};

	case ("drawHud"): {
		player setVariable ["gangFortParticipant", true];
		[] spawn life_fnc_gangFortHud;
	};
};


// // check if gang fort active
// if ((gang_fortress_flag getVariable ["ga_gang_fortress_data", [-1, "Unknown", false]]) param [2] == false) exitWith {};

// [] spawn {
// 	waitUntil {uiSleep 15; (player distance2D (getMarkerPos "gang_fortress_marker") <= 500) || ((gang_fortress_flag getVariable ["ga_gang_fortress_data", [-1, "Unknown", false]]) param [2] == false)};
// 	if ((gang_fortress_flag getVariable ["ga_gang_fortress_data", [-1, "Unknown", false]]) param [2] == true && !life_drawGangFortHud) then {
// 		life_drawGangFortHud = true;
// 		[] call life_fnc_gangFortHud;
// 	};
// };