// // File: fn_initGangBoatClient.sqf
// Author: ObiWoki

params [
	["_caseType", "", [""]]
];

if (_caseType == "drawHud" && !(player getVariable ["gangBoatClientInitialized", false])) exitWith {[format ["The gang boat hasn't initialized you yet, try again later!"], "warning"] call life_fnc_handleMessage;};


private _drawGangBoatClient = {
	if (!isNil "SRV_tempGangRebel") then {
		{
			_x params ["_weaponShop","_vehicleShop","_spawnPoints"];

			[_weaponShop,'STAND'] call NPC_fnc_civRebelWeapon;
			[_vehicleShop,_spawnPoints,'REPAIR_VEH_KNEEL','ground'] call NPC_fnc_civRebelVehicles;
		} forEach SRV_tempGangRebel;
	};
	
	waitUntil {uiSleep 15; (player distance2D (getMarkerPos "gangboat_label") <= 500) || !(SRV_gangBoatFortressData select 0)};
	
	if (SRV_gangBoatFortressData select 0) then {
		player setVariable ["gangBoatParticipant", true];
		[] spawn life_fnc_gangBoatHud;
	};
};

switch (_caseType) do {
	case ("initGangShops"): {
		if (isNil "SRV_gangBoatShops") exitWith {};

		// Keyed on the shop object, not a flag - a new capture spawns new NPCs that still need actions
		private _weaponShop = SRV_gangBoatShops param [0, objNull];
		if (isNull _weaponShop) exitWith {};
		if ((missionNamespace getVariable ["life_gangBoatShopInit", objNull]) isEqualTo _weaponShop) exitWith {};
		life_gangBoatShopInit = _weaponShop;

		// Build the shops for everyone and gate them on live gang ownership instead, so joining
		// or leaving the owning gang takes effect right away rather than only on connect
		private _ownsBoat = "!isNil 'life_gangBoatFortressObject' && {(life_gang_data isNotEqualTo []) && {((life_gangBoatFortressObject getVariable ['ga_gang_fortress_data', [-1, 'Uncontrolled', false]]) param [0, -1]) isEqualTo (life_gang_data param [0, -1])}}";

		[_weaponShop,'STAND',_ownsBoat] call NPC_fnc_civRebelWeapon;
		[(SRV_gangBoatShops select 1),(SRV_gangBoatShops select 2),'STAND_U1','air',_ownsBoat] call NPC_fnc_civRebelVehicles;
	};

	case ("initMessages"): {
		if !(SRV_gangBoatFortressData select 0) exitWith {};
		player setVariable ["gangBoatClientInitialized", true];
		["The Gang Boat can now be captured for the next hour! The gang with the longest time holding will win! Two temporary safezone Rebel Outposts have been setup near the boat!", "gang_fortress_long"] spawn life_fnc_handleMessage;
		[4, format ["Gang Boat Is Ready For Capture!"]] call life_fnc_broadcast;
		[objNull, "fortressStart", true] call life_fnc_playSound;
		
		[] call _drawGangBoatClient;
	};

	case ("missedMessages"): {
		if !(SRV_gangBoatFortressData select 0) exitWith {};
		if (player getVariable ["gangBoatClientInitialized", false]) exitWith {};
		player setVariable ["gangBoatClientInitialized", true];
		
		["The Gang Boat can now be captured, it started whilst you were offline but you still have a chance! Two temporary safezone Rebel Outposts have been setup near the boat!", "gang_fortress_long"] spawn life_fnc_handleMessage;
		[objNull, "fortressStart", true] call life_fnc_playSound;

		[] call _drawGangBoatClient;
	};
	
	case ("drawHud"): {
		if !(SRV_gangBoatFortressData select 0) exitWith {};
		player setVariable ["gangBoatParticipant", true];
		[] spawn life_fnc_gangBoatHud;
	};
};
