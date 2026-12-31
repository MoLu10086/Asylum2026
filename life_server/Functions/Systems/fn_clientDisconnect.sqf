// File: fn_clientDisconnect.sqf
// Description: Tidies up a leaving player's server-side state.

params [
	"_unit",
	"_id",
	"_uid",
	"_name"
];

// Kill contract: a target who has left can't be killed, so the contract is voided and every backer still on the server is refunded (no-op if this player had no contract on them).
["cancel", [_uid]] call TON_fnc_bountyContractSRV;

// Casino phone app: a hard disconnect never fires the hilo/blackjack "quit" teardown, so clear both run states here and book the forfeited bet as a house loss; deleteAt is idempotent, so a late client "quit" can't double-log.
if (!isNil "GA_casinoHiLo") then {
	private _run = GA_casinoHiLo getOrDefault [_uid, []];
	if (_run isNotEqualTo []) then {
		["-CASINOHL-", _unit, _name, format ["net $-%1 (hilo forfeited on disconnect at mult %2)", _run param [2, 0], _run param [1, 1]]] call TON_fnc_logIt;
		[_unit, "phone_hilo", (_run param [2, 0]), 0] call TON_fnc_casinoTracker;
	};
	GA_casinoHiLo deleteAt _uid;
};
if (!isNil "GA_bjGames") then {
	private _bg = GA_bjGames getOrDefault [_uid, []];
	if (_bg isNotEqualTo []) then {
		["-CASINOBJ-", _unit, _name, format ["net $-%1 (blackjack forfeited on disconnect)", _bg param [5, 0]]] call TON_fnc_logIt;
		[_unit, "phone_blackjack", (_bg param [5, 0]), 0] call TON_fnc_casinoTracker;
	};
	GA_bjGames deleteAt _uid;
};
missionNamespace setVariable [format ["GA_casinoCD_%1", _uid], nil];
missionNamespace setVariable [format ["GA_bjCD_%1", _uid], nil];
if (!isNil "GA_casinoWheelFreeMem") then { GA_casinoWheelFreeMem deleteAt _uid; };
if (!isNil "GA_casinoVehDay") then { GA_casinoVehDay deleteAt _uid; };
// Stat batch sequence tracker (fn_statTableUpdate) -- housekeeping, since a reconnecting client restarts at 1 anyway.
if (!isNil "GA_statSeq") then { GA_statSeq deleteAt _uid; };

// Sync restart quests
[1, [_unit, _uid]] spawn TON_fnc_syncRestartQuests;

private _bountyHunters = allPlayers select {!(((_x getVariable ["ga_myBounties", []]) findIf {_uid in _x}) isEqualTo -1)};
if !(_bountyHunters isEqualTo []) then {
	[_uid, false] remoteExec ["life_fnc_removeBounty", _bountyHunters];
};

if !((_unit getVariable ["ga_myBounties", []]) isEqualTo []) then {
	private _bountyInfo = _unit getVariable ["ga_myBounties", []];
	private _bountyArray = [];
	{
		_bountyArray pushBack [_x select 0, _x select 1];
	} forEach _bountyInfo;
	private _index = SRV_persistentBounties findIf {(_x select 0) isEqualTo _uid};
	SRV_persistentBounties deleteAt _index;
	SRV_persistentBounties pushBack [_uid, _bountyArray];
};

if !(isNull _unit) then {
	_unit removeWeapon (primaryWeapon _unit);
	_unit removeWeapon (handGunWeapon _unit);
	_unit setVariable ["ga_revivable", nil];

	{deleteVehicle _x} forEach nearestObjects [_unit, ["GroundWeaponHolder"], 5];
	{deleteVehicle _x} forEach nearestObjects [_unit, ["WeaponHolderSimulated"], 5];

	{deleteVehicle _x} forEach nearestObjects [_unit, ["Land_RefuelingHose_01_F"], 2.5];
	{deleteVehicle _x} forEach nearestObjects [_unit, ["Land_Axe_fire_F"], 2.5];

	format ["-DISCONNECTED- %1 (%2) disconnected. POS: %3", _name, _uid, getPos _unit] call TON_fnc_diagLog;
};

if !(isNull objectParent _unit) then {
	private _vehicle = vehicle _unit;
	if (_unit isEqualTo (driver _vehicle)) then {
		if (_vehicle isKindOf "Helicopter") then {
			[[_vehicle],"TON_fnc_enableCoPilot", 2] spawn life_fnc_MP;
		};
	};
};

if (_unit getVariable ["ga_srtActive",false]) then {
	_unit setUnitLoadout [["SMG_01_F","","acc_pointer_IR","optic_Arco_blk_F",["30Rnd_45ACP_Mag_SMG_01",30],[],""],[],[],["U_Rangemaster",[["FirstAidKit",2],["SmokeShellBlue",2,1],["SmokeShell",2,1],["SmokeShellGreen",2,1]]],["V_tacVest_blk_police",[["30Rnd_45ACP_Mag_SMG_01",10,30]]],["B_AssaultPack_blk",[["30Rnd_45ACP_Mag_SMG_01",10,30]]],"H_Cap_police","G_Balaclava_blk",["Rangefinder","","","",[],[],""],["ItemMap","ItemGPS","","ItemCompass","","Integrated_NVG_F"]];
	[["srtDisable", _unit], "TON_fnc_handleSRT_SRV", 2] call life_fnc_MP;
};

if (_unit getVariable ["ga_restrained", false] || _unit getVariable ["ga_downed", false]) then {
	if (_unit getVariable ["ga_arrested", false]) exitWith {};

	private _sendToJailObject = "Land_Bodybag_01_black_F" createVehicle [0, 0, 0];
	_sendToJailObject setObjectTextureGlobal  [0, "images\cl_body_bag.jpg"];
	_sendToJailObject setVariable ["ga_steamid", _uid, true];
	_sendToJailObject setVariable ["ga_playername", _name, true];
	_sendToJailObject setVariable ["ga_wantedAmt", _unit getVariable ["ga_wantedAmt", 0], true];
	_sendToJailObject enableSimulation false;
	_sendToJailObject allowDamage false;
	_sendToJailObject setDir (getDir _unit);

	private _unitPos = if (isNull objectParent _unit) then {
		if (surfaceIsWater (getPosATL _unit)) then {getPosASL _unit} else {getPosATL _unit};
	} else {
		if (surfaceIsWater (getPosATL _unit)) then {
			((vehicle _unit) modelToWorldWorld [0, -8, 0]);
		} else {
			ASLToATL (AGLToASL ((vehicle _unit) modelToWorldWorld [0, -8, 0]));
		};
	};

	if (surfaceIsWater _unitPos) then {
		_unitPos set [2, 0];
		_sendToJailObject setPosASL _unitPos;
	} else {
		if (!isTouchingGround _unit || !(isNull objectParent _unit)) then {
			_unitPos set [2, 0];
		};

		_sendToJailObject setPosATL _unitPos;
	};

	format ["-COMBATLOG- %1 (%2) disconnected while restrained or downed. POS: %3", _name, _uid, _unitPos] call TON_fnc_diagLog;

	[_sendToJailObject, _bountyHunters, _name] spawn{
		params ["_sendToJailObject", "_bountyHunters", "_name"];
		private _nearbyCops = allPlayers select {(_x distance _sendToJailObject) <= 50 && side _x isEqualTo west};
		[getPosATL _sendToJailObject, _name] remoteExec ["life_fnc_bodybagMarker", _bountyHunters + _nearbyCops];

		uiSleep 60;

		if !(isNull _sendToJailObject) then {
			deleteVehicle _sendToJailObject;
		};
	};
};

if (_uid isEqualTo (life_allPointsBulletin param [1, "hehe"])) then {
	life_allPointsBulletin = [];
	publicVariable "life_allPointsBulletin";
};

private _corpseIdx = server_corpses findIf {(_x select 0) isEqualTo _uid};
if !(_corpseIdx isEqualTo -1) then {
	(server_corpses select _corpseIdx) params ["_pid", "_corpseObj"];
	if (isNull _corpseObj) exitWith {server_corpses deleteAt _corpseIdx};
	[_corpseObj] remoteExec ["life_fnc_corpse", 0];
	server_corpses deleteAt _corpseIdx;
};

{
  detach _x;
  deleteVehicle _x;
} forEach attachedObjects _unit;

uiSleep 5;
deleteVehicle _unit;

false;
