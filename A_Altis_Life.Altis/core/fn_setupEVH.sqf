// File: fn_setupEVH.sqf
// Master eventhandler file
player addEventHandler ["HandleDamage", {
	if (ASY_Server isEqualTo 2) then {
		_this call life_fnc_handleDamageDomination;
	} else {
		_this call life_fnc_handleDamage;
	};
}];
player addEventHandler ["Respawn", {_this call life_fnc_onPlayerRespawn}];
player addEventHandler ["Take", {_this call life_fnc_onTakeItem}];
player addEventHandler ["FiredMan", {_this call life_fnc_onFired}];
player addEventHandler ["Put", {_this spawn life_fnc_onPutItem;}];
player addEventHandler ["InventoryClosed", {_this call life_fnc_in1ventoryClosed}];
player addEventHandler ["InventoryOpened", {_this call life_fnc_inven1toryOpened}];
player addEventHandler ["GetInMan", {_this call life_fnc_getInMan}];
player addEventHandler ["GetOutMan", {_this call life_fnc_getOutMan}];
player addEventHandler ["HandleRating", {0}];
player addEventHandler ["FiredNear", {if ((call life_adminLevel) <= 1) then {life_inCombat = true; life_inCombatTime = diag_tickTime;};}];

addMissionEventHandler ["EachFrame", {call life_fnc_onEachFrame}];
addMissionEventHandler ["HandleChatMessage", {call life_fnc_handleChatMessage}];

addMissionEventHandler ["ProjectileCreated", {
	params ["_projectile"];

	if ((netId _projectile) isEqualTo "0:0") then {
		private _projectileClass = typeOf _projectile;

		if (_projectileClass isEqualTo "SmokeShellVehicle") exitWith {
			if (missionNamespace getVariable ["ASY_customVehicleSmoke", false]) then {
				deleteVehicle _projectile;
			};
		};

		if (getNumber (configFile >> "CfgAmmo" >> _projectileClass >> "explosive") isEqualTo 1 && {(_projectileClass find "Smoke") isEqualTo -1}) then {
			private _distanceToExplosion = player distance2D _projectile;

			//report_me = format ["%1 (%2) created explosion: %3, %4 meters away.", profileName, getPlayerUID player, _projectileClass, _distanceToExplosion];
			//publicVariableServer "report_me";
			if (getPos _projectile inPolygon life_polygonDomination) exitWith {};
			if (SRV_dominationEvent select 5) exitWith {deleteVehicle _projectile;};

			[player, [69, _projectileClass, str (getPosATL _projectile), str (getPosATL player), _distanceToExplosion]] remoteExec ["TON_fnc_wacClient", 2];
			deleteVehicle _projectile;
		};
	};
}];

if (playerSide isEqualTo civilian) then {
	player addEventHandler ["SeatSwitchedMan", {_this call life_fnc_seatSwitchedMan}];
};

if (call life_fnc_isDominationActive) then {player addEventHandler ["Reloaded", {call life_fnc_dominationRepack}];};
if (call life_fnc_isDominationActive) then {((findDisplay 12) displayCtrl 51) ctrlAddEventHandler ["Draw", "_this call life_fnc_mapDraw"];};
if (call life_fnc_isDominationActive) then {player addEventHandler ["Killed", {_this spawn life_fnc_onPlayerKilledDomination}];} else {player addEventHandler ["Killed", {_this spawn life_fnc_onPlayerKilled}];};

(findDisplay 46) displayAddEventHandler ["MouseButtonDown", "_this call life_fnc_mouseDownHandler"];
(findDisplay 46) displayAddEventHandler ["MouseButtonUp", "_this call life_fnc_mouseUpHandler"];
(findDisplay 46) displayAddEventHandler ["KeyDown", "_this call life_fnc_keyDownHandler"];
(findDisplay 46) displayAddEventHandler ["KeyUp", "_this call life_fnc_keyUpHandler"];
(findDisplay 46) displayAddEventHandler ["MouseZchanged", "_this spawn life_fnc_enableActions"];

if (hasInterface) then {
	(findDisplay 46) displayAddEventHandler ["KeyDown", {_this call RWT_fnc_chatcomVerify}];
};

// Prevent commander view
[
	{
		if (cameraView isEqualTo "GROUP") then {
			player switchCamera "EXTERNAL";
		};
	},
	[],
	10
] call life_fnc_addPerFrameHandler;

// APB
"life_allPointsBulletin" addPublicVariableEventHandler {
	if (life_allPointsBulletin isEqualTo [] && playerSide isEqualTo west) exitWith { ["The current APB has been lifted!", "copalert"] spawn life_fnc_handleMessage; [] call life_fnc_hudUpdate; };
	if (life_allPointsBulletin isEqualTo []) exitWith {};
	if (getPlayerUID player isEqualTo (life_allPointsBulletin select 1)) exitWith { ["AllPointsBulletin", ["An APB has been issued for your arrest!"]] call BIS_fnc_showNotification; ["An APB has been issued for your arrest!", "basic"] spawn life_fnc_handleMessage; [] call life_fnc_hudUpdate; };
	if !(playerSide isEqualTo west) exitWith {};
	["AllPointsBulletin", [format ["APB issued for the arrest of %1!", life_allPointsBulletin select 0]]] call BIS_fnc_showNotification;
	[format ["APB issued for the arrest of %1, their last known location has been marked on your map!", life_allPointsBulletin select 0], "copalert"] spawn life_fnc_handleMessage;
	[] call life_fnc_hudUpdate;
	[] call life_fnc_trackAPB;
};

// Police marked illegal areas
"SRV_marked_illegal_areas" addPublicVariableEventHandler life_fnc_updateMarkedIllegalAreas;

// Admin event circle - markers are drawn client side, see fn_adminCircleClient
"life_adminCircle" addPublicVariableEventHandler {["sync"] spawn life_fnc_adminCircleClient};
["sync"] spawn life_fnc_adminCircleClient;