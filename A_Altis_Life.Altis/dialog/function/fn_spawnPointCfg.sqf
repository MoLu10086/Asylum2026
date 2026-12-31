// File: fn_spawnPointCfg.sqf
// Author: Tonic
// Description:Master configuration for available spawn points depending on the units side.
// Return: [Spawn Marker, Spawn Name, Image Path]

private _return = [];
params [
	["_side", civilian, [civilian]],
	["_isRedeploy", false, [false]]
];

// Spawn Marker, Spawn Name, PathToImage
switch (_side) do {
	case west: {
		_return = [
			["cop_spawn_1", "Kavala HQ"],
			["cop_spawn_2", "Pyrgos HQ"],
			["cop_spawn_3", "Athira HQ"],
			["cop_spawn_4", "Air HQ"],
			["cop_spawn_5", "HW HQ"]
		];

		if !(isNull (SRV_mobileHQ select 1)) then {
			if !(speed (SRV_mobileHQ select 1) > 0) then {
				private _spawnPoint = getPos (SRV_mobileHQ select 1);
				_spawnPoint set [0, (_spawnPoint select 0) + 1.5];
				_spawnPoint set [1, (_spawnPoint select 1) + 1.5];

				_return pushBack [_spawnPoint, "Mobile HQ"];
			};
		};

		if ((SRV_dominationEvent select 0) && (player getVariable ["ga_srtActive", false])) then {
			_return pushBack ["gangf_rebel_c_0", "Domination Spawn 1"];
			_return pushBack ["gangf_rebel_c_1", "Domination Spawn 2"];
		};

	};

	case civilian: {
		_return = [
			["civ_spawn_1", "Kavala"],
			["civ_spawn_3", "Athira"],
			["civ_spawn_2", "Pyrgos"],
			["civ_spawn_4", "Sofia"],
			["donor_town", "Therisa"]
		];

		if (life_houses isNotEqualTo []) then {
			{
				private _pos = parseSimpleArray (_x select 0);
				private _notInActiveTurf = ({_pos distance (getPos _x) <= 800 && (_x getVariable ["ga_turf_data", [-1, "Unknown", false, "Unknown"]] select 2)} count [rodo_flag, syrta_flag, panagia_flag, zaros_flag] isEqualTo 0);
				private _notInCartelOrWarzone = (({_pos distance (getPos _x) <= 600} count [arms_flag, drug_flag, wongs_flag, oil_flag] isEqualTo 0) && !(_pos inPolygon life_polygonDomination));
				private _notInActiveFortressAndParticipating = !((_pos distance2D gang_fortress_flag <= 2000) && ((gang_fortress_flag getVariable ["ga_gang_fortress_data", [-1, "Unknown", false]]) param [2, false]) && (getPlayerUID player) in SRV_diedInGangFort);
				private _notInActiveJewelry = !((_pos distance2D (getMarkerPos "life_jewelryEmporiumMarker") <= 800) && (SRV_jewelryEmporiumSRV param [1, false]));
				private _notInActiveEvidence = !((_pos distance2D life_evidence_dome <= 300) && ((SRV_evidence_status param [0, false]) || !(SRV_evidence_status param [1, true])));
				private _notInActiveShopRobbery = !(["nearActiveRobbery", [_pos]] call life_fnc_shopRobbery);

				if (_notInActiveTurf && _notInCartelOrWarzone && _notInActiveFortressAndParticipating && _notInActiveJewelry && _notInActiveEvidence && _notInActiveShopRobbery) then {
					private _house = [_pos] call life_fnc_getHouseAtPosition;

					if !(isNull _house) then {
						private _houseType = typeOf _house;

						private _houseName = if (_house getVariable ["ga_house_gang", -1] isEqualTo -1) then {getText (configFile >> "CfgVehicles" >> typeOf _house >> "displayName")} else {"Gang Building"};

						if ((_houseType in life_houseTypes) && !((_house getVariable ["ga_house_tax", [false]]) select 0)) then {
							_return pushBack [format ["phouse_%1", _house getVariable "ga_houseID"], _houseName];
						};
					};
				};
			} forEach life_houses;
		};

		// Gang building
		if !((life_gang_data param [3, [0, 0, 0]]) isEqualTo [0, 0,0 ]) then {
			private _pos = life_gang_data select 3;
			private _gangBuilding = (life_gangBuilding param [0, objNull]);
			private _bldgOwner = _gangBuilding getVariable ["ga_homeOwner", ""];

			private _notInActiveTurf = ({_pos distance (getPos _x) <= 800 && (_x getVariable ["ga_turf_data", [-1, "Unknown", false, "Unknown"]] select 2)} count [rodo_flag, syrta_flag, panagia_flag, zaros_flag] isEqualTo 0);
			private _notInCartelOrWarzone = (({_pos distance (getPos _x) <= 600} count [arms_flag, drug_flag, wongs_flag, oil_flag] isEqualTo 0) && !(_pos inPolygon life_polygonDomination));
			private _notInActiveFortress = !((_pos distance2D gang_fortress_flag <= 2000) && ((gang_fortress_flag getVariable ["ga_gang_fortress_data", [-1, "Unknown", false]]) param [2, false]) && (getPlayerUID player) in SRV_diedInGangFort);
			private _notInActiveJewelry = !((_pos distance2D (getMarkerPos "life_jewelryEmporiumMarker") <= 800) && (SRV_jewelryEmporiumSRV param [1, false]));
			private _notInActiveEvidence = !((_pos distance2D life_evidence_dome <= 300) && ((SRV_evidence_status param [0, false]) || !(SRV_evidence_status param [1, true])));
			private _notInActiveShopRobbery = !(["nearActiveRobbery", [_pos]] call life_fnc_shopRobbery);

			if (((typeOf _gangBuilding) in life_houseTypes) && !(({(_x select 1) find "Gang Building"} forEach _return) >= 0) && alive _gangBuilding) then {
				if (_notInActiveTurf && _notInCartelOrWarzone && _notInActiveFortress && _notInActiveJewelry && _notInActiveEvidence && _notInActiveShopRobbery) then {
					if ((_bldgOwner isNotEqualTo (getPlayerUID player)) && !((_gangBuilding getVariable ["ga_house_tax", [false]]) select 0)) then {
						_return pushBack [format ["phouse_%1%2", life_gang_data select 0, _bldgOwner], "Gang Building"];
					};
				};
			};
		};

		// Turfs
		{
			if ((life_gang_data select 0) isEqualTo (_x getVariable ["ga_turf_data", [-1, "Unknown", false, "Unknown"]] select 0) && !(_x getVariable ["ga_turf_data", [-1, "Unknown", false, "Unknown"]] select 2)) then {
				private _text = switch (_forEachIndex) do {
					case 0: {"Rodopoli"};
					case 1: {"Syrta"};
					case 2: {"Panagia"};
					case 3: {"Zaros"};
				};
				_return pushBack [format ["turf_label_%1", _x], _text];
			};
		} forEach [rodo_flag, syrta_flag, panagia_flag, zaros_flag];


		if (getPlayerUID player isEqualTo (SRV_governorData param [0, "GovUID"])) then {
			_return pushBack ["gov", "Governor Office"];
		};


		if (!isNil "gang_fortress_flag" && {!((gang_fortress_flag getVariable ["ga_gang_fortress_data", [-1, "Unknown", false]]) param [2, false]) && ((gang_fortress_flag getVariable ["ga_gang_fortress_data", [-1, "Unknown", false]]) param [0, -1]) isEqualTo (life_gang_data param [0, -1])}) then {
			if (life_gang_data isNotEqualTo []) then {
				_return pushBack ["gang_fortress_marker", "Gang Fortress"];
			};
		};

		if (!isNil "life_gangBoatFortressObject" && {!((life_gangBoatFortressObject getVariable ["ga_gang_fortress_data", [-1, "Uncontrolled", false]]) param [2, false]) && ((life_gangBoatFortressObject getVariable ["ga_gang_fortress_data", [-1, "Uncontrolled", false]]) param [0, -1]) isEqualTo (life_gang_data param [0, -1])}) then {
			if (life_gang_data isNotEqualTo []) then {
				_return pushBack ["gangboat_label", "Gang Boat"];
			};
		};

		//Event Spawn
		if (((life_adminCircle select 0) && (life_adminCircle select 1) && (player getVariable ["ga_eventSpawn", false])) || ( (SRV_adminEvent isEqualTo [true, true, 6, 1000, 0]))) then {
				_return pushBack ["event_marker", "Admin Event Spawn"];
		};

		//Dom Spawn
		if ((SRV_dominationEvent select 0) && (player getVariable ["dominationEventInited", false])) then {
			_return pushBack ["gangf_rebel_c_0", "Domination Spawn 1"];
			_return pushBack ["gangf_rebel_c_1", "Domination Spawn 2"];
		};

		//Gang fort
		if ((gang_fortress_flag getVariable ["ga_gang_fortress_data", [-1, "Unknown", false]]) param [2, false]) then {
			_return pushBack ["gangf_rebel_c_0", "Gang Fort Spawn 1 [HIGHLY DANGEROUS]"];
			_return pushBack ["gangf_rebel_c_1", "Gang Fort Spawn 2 [HIGHLY DANGEROUS]"];
		};

		//Gang Boat
		if (SRV_gangBoatFortressData select 0) then {
			_return pushBack ["gangf_rebel_c_0", "Gang Boat Spawn 1 [HIGHLY DANGEROUS]"];
			_return pushBack ["gangf_rebel_c_1", "Gang Boat Spawn 2 [HIGHLY DANGEROUS]"];
		};


	};

	case independent: {
		_return = [
			["med_spawn_1", "Kavala"],
			["med_spawn_2", "Pyrgos"],
			["med_spawn_3", "Athira"],
			["med_spawn_4", "Sofia Highway Station"],
			["med_spawn_5", "Air"]
		];
	};
};

if (playerSide in [west, civilian] && !(life_disabled_spawns isEqualTo []) && !_isRedeploy) then {
	_return = _return select {!((_x select 0) in life_disabled_spawns)};
};

if (playerSide isEqualTo west && !(call life_fnc_isDominationActive) && (evidenceLaptop getVariable ["ga_laptopstatus", 2] isEqualTo 2) && life_evidence_spawns < 2) then {
	_return pushBack ["armory_marker", "Evidence Lockup"];
};

//Admin placed spawn points - open to every side, markers are kept in sync locally by fn_adminSpawnsClient
if (!isNil "SRV_adminSpawns") then {
	{
		_return pushBack [format ["adminspawn_%1", _forEachIndex], format ["Admin Spawn: %1", _x param [0, "Unknown"]]];
	} forEach SRV_adminSpawns;
};

_return;