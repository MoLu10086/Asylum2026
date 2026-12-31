// File: fn_dominationGulag.sqf
// Author: Mr. Slick

params [
	["_caseType", "", [""]],
	["_gulagData", [], [[]]]
];

switch (_caseType) do {

	case ("askToJoin"): {
		_gulagData params [
			["_corpse", objNull, [objNull]],
			["_caller", objNull, [objNull]]
		];

		if (playerSide != civilian) exitWith {};

		private _dialogQuestion = [
		  format ["Do you wish to participate in the Gulag, for a chance to parachute and respawn with your full loadout?"],
		  format ["%1 Gulag", ASY_worldName],
		  "Yes",
		  "No"
		] call BIS_fnc_guiMessage;
		if !(_dialogQuestion) exitWith {};

		[format ["Request sent to be entered into the Gulag of %1...", ASY_worldName]] spawn life_fnc_handleMessage;

		uiSleep (random 2);
		uiSleep (random 1);

		[["addPlayer", [getPlayerUID player]], "TON_fnc_dominationGulagSRV", 2] spawn life_fnc_MP;

		private _timer = (findDisplay 7300) displayCtrl 7301;
		private _respawnBtn = (findDisplay 7300) displayCtrl 7302;

		_respawnBtn ctrlEnable false;

		private _waitTime = time + 20;

		waitUntil {(player distance2D (getMarkerPos "nuketown") <= 100) || (round (_waitTime - time) <= 0)};

		if ((round (_waitTime - time) <= 0) && !(player distance2D (getMarkerPos "nuketown") <= 100)) then {
			[format ["Your request has been denied, please respawn!"]] spawn life_fnc_handleMessage;
			_respawnBtn ctrlEnable true;
		};
	};

	case ("startGulag"): {

		// ["startGulag", [_gulagTime, _loadout, _player1Caller, _player1Corpse, [_player1Pos, _player1Dir]]] remoteExec ["life_fnc_dominationGulag", _player1Caller];

		_gulagData params [
			["_gulagTime", 0, [0]],
			["_gulagLoadout", [], [[]]],
			["_caller", objNull, [objNull]],
			["_corpse", objNull, [objNull]],
			["_posData", [[0, 0, 0], 360], [[]]]
		];
		_posData params ["_pos", "_dir"];

		disableUserInput true;

		if (life_isDead) then {
			life_respawned = true;
			player setDir _dir;
			player setPosASL _pos;
			closeDialog 0;
			life_deathCamera cameraEffect ["TERMINATE","BACK"];
			camDestroy life_deathCamera;
			if !(isNil "life_suicide") then {life_suicide = nil};
			{
				if !(isNil {player getVariable _x}) then {
					player setVariable [_x, nil, true];
				};
			} forEach ["ga_revivable", "ga_reviving", "ga_executing"];
			life_isDead = false;
			[] call life_fnc_hudUpdate;
			player switchMove "amovppnemstpsnonwnondnon";
			[] spawn{
				uiSleep 3;
				[] call life_fnc_ClUpdateRequest;
			};
		};

		player setDir _dir;
		player setPosASL _pos;

		disableUserInput false;

		playSound "domGulagIntro2";

		player setDamage 0;
		player setUnitLoadout _gulagLoadout;

		life_dominationGulagData set [2, true];
	};

	case ("wonGulag"): {

		// Check if we died real quick in case of a trade
		if (life_isDead) then {
			life_respawned = true;
			player setDir (getDir life_corpse);
			player setPosASL (visiblePositionASL life_corpse);
			closeDialog 0;
			life_deathCamera cameraEffect ["TERMINATE","BACK"];
			camDestroy life_deathCamera;
			if !(isNil "life_suicide") then {life_suicide = nil};
			{
				if !(isNil {player getVariable _x}) then {
					player setVariable [_x, nil, true];
				};
			} forEach ["ga_revivable", "ga_reviving", "ga_executing"];
			life_isDead = false;
			[] call life_fnc_hudUpdate;
			player switchMove "amovppnemstpsnonwnondnon";
			[] spawn{
				uiSleep 3;
				[] call life_fnc_ClUpdateRequest;
			};
		};

		life_dominationGulagData set [2, false];

		[format ["Congrats you won the Gulag of %1!", ASY_worldName]] spawn life_fnc_handleMessage;

		["<t color='#3d85c6' size='.8'>Winner!<br />You have won the gulag!</t>",-1,-1,4,1,0,789] spawn BIS_fnc_dynamicText;

		private _deadLoadout = life_dominationGulagData param [0, []];
		private _asy_pos = life_dominationGulagData param [1, []];
		private _asy_dmg = player;
		_asy_pos set [2, 900];

		player switchMove "amovppnemstpsnonwnondnon";

		// Give gear back
		[_deadLoadout] call life_fnc_loadDeadGear;
		["You have been outfitted with all of your old gear. All your mags have been refilled", "basic"] spawn life_fnc_handleMessage;

		[] spawn{
			uiSleep 0.5;
			[uniform player, "setUniform", ""] call life_fnc_clothingTextures;
		};

		player switchMove "amovppnemstpsnonwnondnon";

		uiSleep 1;

		player enableFatigue false;

		_asy_dmg addBackpack "B_Parachute";
		_asy_dmg setDamage 0;
		_asy_dmg setPosATL _asy_pos;

		waitUntil { (getPosATL _asy_dmg) select 2 < 3 };

		[_deadLoadout] call life_fnc_loadDeadGear;

		uiSleep 0.5;

		// Fill mags
		private _startMags = count (magazinesAmmoFull [player, true]);
		private _magazines = [];
		private _capacity = 0;

		{
			_x params ["_magClassname", "_magCurrentAmmo", "_loaded"];
			if !("Grenade" in _magClassname || "Smoke" in _magClassname || "Chem" in _magClassname) then {
				_capacity = getNumber (configFile >> "CfgMagazines" >> _magClassname >> "count");
				if !(_loaded) then {
					_magazines pushBack _magClassname;
				};
			};
		} forEach (magazinesAmmoFull [player, true]);

		private _asy_player = player;
		_asy_player setAmmo [primaryWeapon player, 1000];
		_asy_player setAmmo [handgunWeapon player, 1000];

		{
			_x params ["_magClassname", "_magCurrentAmmo"];
			if !("Grenade" in _magClassname || "Smoke" in _magClassname || "Chem" in _magClassname) then {
				player removeMagazine _magClassname;
			};
		} forEach (magazinesAmmoFull [player, true]);

		{
			player addMagazine [_x, 1000];
		} forEach _magazines;

		player enableFatigue false;
	};

	case ("lostGulag"): {

		life_dominationGulagData set [2, false];

		["<t color='#3d85c6' size='.8'>Loser!<br />You have lost the gulag!</t>",-1,-1,4,1,0,789] spawn BIS_fnc_dynamicText;

		uiSleep 10;

		life_respawned = true;
		[] call life_fnc_doRespawn;
	};
};
