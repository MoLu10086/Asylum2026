#include "..\..\macro.h"
// File: fn_spawnConfirm.sqf
// Author: Tonic
// Description: Spawns the player where he selected.
params [
	["_redeploy", false, [true]]
];

private _redeploySWAT = (playerSide isEqualTo west && {life_redeploySWAT});
if (_redeploy && !_redeploySWAT && ASY_Server isEqualTo 1 && {scriptAvailable(300)}) exitWith {closeDialog 0; ["You can only redeploy once every 5 minutes!", "basic"] spawn life_fnc_handleMessage;};

private _exit = false;
if (_redeploy && !_redeploySWAT && !(call life_fnc_isDominationActive)) then {
	closeDialog 0;
	private _damage = damage player;
	private _startPos = getPos player;
	for "_i" from 1 to 15 step 1 do {
		if !(alive player) exitWith {_exit = true;};
		if !(isNull objectParent player) exitWith {_exit = true; ["Redeploy aborted.", "basic"] spawn life_fnc_handleMessage;};
		if (damage player > _damage) exitWith {_exit = true; ["You took damage while attempting to deploy to a new location. Redeploy aborted.", "basic"] spawn life_fnc_handleMessage;};
		if (player distance2D _startPos > 10) exitWith {_exit = true; ["You wandered off while attempting to deploy to a new location. Redeploy aborted.", "basic"] spawn life_fnc_handleMessage;};
		titleText [format ["Redeploying to %1 in %2 seconds...", life_spawn_point select 1, 16 - _i], "PLAIN DOWN"];
		uiSleep 1;
		titleText ["", "PLAIN DOWN"];
		life_copEviReq = nil;
	};
};

if (_exit) exitWith {closeDialog 0};
if (call life_fnc_isDominationActive) then {
	if (life_inv_debitcard isEqualTo 0) then { [true, "debitcard", 1] call life_fnc_handleInv; };
	[] call life_fnc_giveMedkits;
};

private _text = if (_redeploy) then {"You have deployed to"} else {"You have spawned at"};
private _asy_pos = [0,0,0];
private _marker = life_spawn_point param [0, ""];

// Re-checked here as well as in fn_spawnPointCfg -- the menu list only rebuilds on a disabled-spawn change, so a robbery can start while it is open.
if ((playerSide isEqualTo civilian) && {"house" in _marker} && {["nearActiveRobbery", [getMarkerPos _marker]] call life_fnc_shopRobbery}) exitWith {
	["There is a robbery in progress near that house. Pick another spawn point.", "basic"] spawn life_fnc_handleMessage;
};

// Check if we need sidechat on
if (life_sidechat && (playerSide isEqualTo civilian) && !(player in ((radioChannelInfo life_radio_civ) param [3, []]))) then {
	[life_sidechat] call life_fnc_manageSidechat;
};

if (life_spawn_point isEqualTo []) then {
	private _spawnPoint = ([playerSide] call life_fnc_spawnPointCfg) select 0;

	if ((playerSide isEqualTo civilian) || (call life_fnc_isDominationActive)) then {
		private _spawnPos = selectRandom (missionNamespace getVariable _spawnPoint);
		_spawnPos = _spawnPos buildingPos 0;
	} else {
		private _marker = _spawnPoint select 0;
		if (playerSide isEqualTo west) then {_marker = format ["%1_%2", _marker, floor random 4]};
		_asy_pos = getMarkerPos _marker;
	};

	titleText [format ["%2 %1", _spawnPoint select 1, _text], "BLACK IN"];
} else {
	if (playerSide isEqualTo civilian) then {
		switch (true) do {
			case ("house" in _marker): {
				private _house = [getMarkerPos _marker] call life_fnc_getHouseAtPosition;
				private _buildingPos = [_house] call life_fnc_getBuildingPositions;

				if (_buildingPos isEqualTo []) exitWith {
					_asy_pos = getMarkerPos _marker;
				};

				_asy_pos = selectRandom _buildingPos;
			};
			case ("safezone" in _marker): {
				_asy_pos = [[[getMarkerPos _marker, 5]],[]] call BIS_fnc_randomPos;
			};
			default {
				private _houses = missionNamespace getVariable _marker;
				if (isNil "_houses") then {
					if (_marker isEqualTo "gangboat_label" && {(!isNil "SRV_gangBoatShops")}) then {
						_asy_pos = (SRV_gangBoatShops select 3);
					} else {
					    _asy_pos = getMarkerPos _marker;
					};
				} else {
					_asy_pos = getPosATL (selectRandom _houses);
				};
			};
		};
	} else {
		// Cop spawns
		if (playerSide isEqualTo west && !(_marker in ["armory_marker"]) && !((_marker find "adminspawn_") isEqualTo 0) && (ASY_Server isEqualTo 1)) then {_marker = format ["%1_%2", _marker, floor random 4]};
		_asy_pos = getMarkerPos _marker;
		life_eviSpawn = false;

		if (life_spawn_point select 1 in ["Mobile HQ"]) then {_asy_pos = life_spawn_point select 0};
		if (life_spawn_point select 1 in ["Domination Spawn 1","Domination Spawn 2", "Admin Event Spawn"]) then {_asy_pos = getMarkerPos (life_spawn_point select 0)};

		if (playerSide isEqualTo west && _marker isEqualTo "armory_marker" && life_evidence_spawns < 2) then {
			while {true} do {
				private _safePos = [getMarkerPos "armory_marker", 25, 195, 3, 0, 0.2, 0] call BIS_fnc_findSafePos;
				_safePos pushBack 0;
				if (_safePos inPolygon life_eviFencePoly) exitWith {_asy_pos = _safePos};
			};
		};

		if (_marker isEqualTo "armory_marker" && life_evidence_spawns < 2) then {
			private _loadouts = [
				[["arifle_MX_Black_F","","","optic_Arco_blk_F",["30Rnd_65x39_caseless_black_mag",30],[],""],[],["hgun_P07_F","muzzle_snds_L","","",["30Rnd_9x21_Mag",26],[],""],["U_Rangemaster",[["SmokeShellBlue",1,1]]],["V_PlateCarrier1_blk",[["30Rnd_556x45_Stanag",1,30],["30Rnd_9x21_Mag",1,30],["30Rnd_65x39_caseless_black_mag",8,30],["SmokeShellBlue",2,1],["MiniGrenade",3,1]]],["B_Bergen_blk",[["ToolKit",1],["30Rnd_65x39_caseless_black_mag",8,30]]],"H_Cap_police","",["Binocular","","","",[],[],""],["ItemMap","ItemGPS","","ItemCompass","ItemWatch","Integrated_NVG_F"]],
				[["arifle_MXM_Black_F","","","optic_Arco_blk_F",["30Rnd_65x39_caseless_black_mag",30],[],""],[],["hgun_P07_F","muzzle_snds_L","","",["30Rnd_9x21_Mag",26],[],""],["U_Rangemaster",[["SmokeShellBlue",1,1]]],["V_PlateCarrier1_blk",[["30Rnd_556x45_Stanag",1,30],["30Rnd_9x21_Mag",1,30],["30Rnd_65x39_caseless_black_mag",8,30],["SmokeShellBlue",2,1],["MiniGrenade",3,1]]],["B_Bergen_blk",[["ToolKit",1],["30Rnd_65x39_caseless_black_mag",8,30]]],"H_Cap_police","",["Binocular","","","",[],[],""],["ItemMap","ItemGPS","","ItemCompass","ItemWatch","Integrated_NVG_F"]],
				[["srifle_DMR_03_F","","","optic_Arco_blk_F",["20Rnd_762x51_Mag",20],[],""],[],[],["U_Rangemaster",[["20Rnd_762x51_Mag",3,20],["SmokeShellBlue",1,1]]],["V_PlateCarrier1_blk",[["20Rnd_762x51_Mag",11,20],["SmokeShellBlue",2,1]]],["B_FieldPack_blk",[["ToolKit",1],["20Rnd_762x51_Mag",1,20]]],"H_Cap_police","",["Binocular","","","",[],[],""],["ItemMap","ItemGPS","","ItemCompass","ItemWatch","Integrated_NVG_F"]],
				[["arifle_SPAR_01_blk_F","","","optic_Aco",["30Rnd_556x45_Stanag",30],[],""],[],["hgun_P07_F","muzzle_snds_L","","",["30Rnd_9x21_Mag",26],[],""],["U_Rangemaster",[["SmokeShellBlue",1,1]]],["V_TacVest_blk_POLICE",[["30Rnd_556x45_Stanag",9,30],["MiniGrenade",2,1],["1Rnd_SmokeBlue_Grenade_shell",1,1],["30Rnd_9x21_Mag",1,30]]],[],"H_Cap_police","",["Binocular","","","",[],[],""],["ItemMap","ItemGPS","","ItemCompass","ItemWatch","Integrated_NVG_F"]]
			];

			life_eviSpawn = true;
			life_swatLoadout = getUnitLoadout player;
			player setUnitLoadout (_loadouts select floor random count _loadouts);
			[["-COPEVIDENCE-", player, (profileName), "spawned at the evidence lockup."], "TON_fnc_logIt", 2] spawn life_fnc_MP;
			life_evidence_spawns = life_evidence_spawns + 1;
			[] spawn{uiSleep 360; life_evidence_spawns = 0;};
		};
	};
	titleText [format ["%2 %1", life_spawn_point select 1, _text], "BLACK IN"];
};

if (_asy_pos isEqualTo [0,0,0]) exitWith {
	if (call life_fnc_isDominationActive) then {
		[format ["You currently have no domination rebels to spawn at. Your spawns will re-enabled in %1 seconds!", round ((profileNamespace getVariable ["ga_dominationRespawnTimer", -1000]) - time)], "basic"] spawn life_fnc_handleMessage;
	} else {
		["Error. Please wait a bit or try a different spawn point.", "basic"] spawn life_fnc_handleMessage;
	};
};

player setPosATL _asy_pos;

// Log who dropped in on an admin placed spawn point
private _usedMarker = life_spawn_point param [0, ""];
if ((_usedMarker isEqualType "") && {(_usedMarker find "adminspawn_") isEqualTo 0}) then {
	[["-ADMINEVENT-", player, (profileName), format ["spawned at '%1' (%2) at %3", life_spawn_point param [1, "Unknown"], _usedMarker, _asy_pos]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
};

closeDialog 0;
"loadingScreen" cutText ["", "PLAIN"];
cutText ["", "BLACK IN"];

if (life_firstSpawn) then {
	life_firstSpawn = false;
	//[] call life_fnc_welcomeNotification;
};

[] call life_fnc_hudUpdate;

if (playerSide isEqualTo civilian) then {
	if (ASY_Server isEqualTo 1) then {
		[] call life_fnc_civLoadout;
	};
} else {
	if !(_redeploy) then {
		[uniform player, "setUniform", ""] call life_fnc_clothingTextures;
	};
};

if (!_redeploy && playerSide isEqualTo west && life_activeSWAT && !(_marker isEqualTo "armory_marker")) then {
	life_SWATActionAvail = false;
	player setUnitLoadout life_swatLoadout;
	life_activeSWAT = false;
	life_swatLoadout = nil;
};

if (!_redeploy && playerSide isEqualTo west && life_activeEnhancedResponse && !(_marker isEqualTo "armory_marker")) then {
	life_EnhancedResponseActionAvail = false;
	player setUnitLoadout life_enhancedResponseLoadout;
	life_activeEnhancedResponse = false;
	life_enhancedResponseLoadout = nil;
};

// Limit to 1 minute spawn timer for domination event
if (!_redeploy && (life_disabled_spawns isEqualTo []) && (call life_fnc_isDominationActive) && ([player] call life_fnc_inDomSafezone)) then {
  [] spawn{
    	life_disabled_spawns = +(["getDominationSpawnsCfg", SRV_dominationID] call life_fnc_dominationCfg apply {_x select 0});
		profileNameSpace setVariable ["ga_dominationRespawnTimer", time + 60];
		player enableFatigue false;
		uiSleep 60;
		life_disabled_spawns = [];
	};
};

if (_redeploySWAT) then {life_redeploySWAT = false;};

[["-RESPAWN-", player, (profileName), format ["spawned at %1", getPosATL player]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
