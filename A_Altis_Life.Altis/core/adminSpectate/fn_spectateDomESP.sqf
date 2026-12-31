// File: fn_domSpectate.sqf
// Author: Henry & Mr. Slick
// Description: 3rd Party Application Detection Script

private _deleteESP = {
	espHandlers = if (isNil "espHandlers") then {[]} else {espHandlers};
	{removeMissionEventHandler ["Draw3D", _x]} forEach espHandlers;
	espHandlers = nil;
};

if ((call life_adminLevel) <= 1) exitWith {};

call _deleteESP;
suspectESP_tracingBulletsOn = false;
suspectESP_healthBarsOn = false;
suspectESP_boxesOn = false;
suspectESP_bonesOn = false;
suspectESP_namesOn = false;
suspectESP_vehiclesOn = false;
suspectESP_eyeSightLine = false;
suspectESP_on = false;

[0] call life_fnc_spectateSettings;

// Select suspect from admin menu
suspectESP_suspectObj = nil;
suspectESP_suspectObj = lbData [12901, lbCurSel 12901];
suspectESP_suspectObj = missionNamespace getVariable suspectESP_suspectObj;

if (isNil "suspectESP_suspectObj") exitWith {systemChat "You must select someone to spectate.";};
if (suspectESP_suspectObj isEqualTo player) exitWith {systemChat "You can't spectate yourself";};

call life_fnc_closeDomHUD;
closeDialog 0;

[[player, getPlayerUID player, suspectESP_suspectObj, getPlayerUID suspectESP_suspectObj], "TON_fnc_adminPlayerQuerySRV", 2] spawn life_fnc_MP;

if (!(isNull suspectESP_suspectObj) && {isPlayer suspectESP_suspectObj}) then {

	// Log
	[["-ADMINACTION-", player, profileName, format ["spectated %1 (%2).", suspectESP_suspectObj getVariable ["ga_name", [name suspectESP_suspectObj] call life_fnc_cleanName], getPlayerUID suspectESP_suspectObj]], "TON_fnc_logIt", 2] spawn life_fnc_MP;

	// Add exit ESP KeyDown handler
	if !(isNil "SPEC_EXIT") then {(findDisplay 46) displayRemoveEventHandler ["KeyDown", SPEC_EXIT];};
	SPEC_EXIT = (findDisplay 46) displayAddEventHandler ["KeyDown", {
		params ["_ctrl", "_code", "_shift", "_ctrlKey", "_alt"];

		// F1 - Toggle ESP On
		if (_code isEqualTo 59) then {
			if (isNil "espHandlers") then {
					private _esp = addMissionEventHandler ["Draw3D", {
						// Draw players
						{
							private _curPlayer = _x;
							private _distance = round (_curPlayer distance2D suspectESP_suspectObj);
							private _posX = (_curPlayer modelToWorldVisual [0, 0, -0.15]);

							private _healthBarIcon = [round ( 100 - ((getDammage _curPlayer) * 100))] call {
								params ["_health"];
								if (_health isEqualTo 100) exitWith {"images\domination\spectate\admin_spec_hp100.paa"};
								if (_health < 100 && _health >= 90) exitWith {"images\domination\spectate\admin_spec_hp90.paa"};
								if (_health < 90 && _health >= 80) exitWith {"images\domination\spectate\admin_spec_hp80.paa"};
								if (_health < 80 && _health >= 70) exitWith {"images\domination\spectate\admin_spec_hp70.paa"};
								if (_health < 70 && _health >= 60) exitWith {"images\domination\spectate\admin_spec_hp60.paa"};
								if (_health < 60 && _health >= 50) exitWith {"images\domination\spectate\admin_spec_hp50.paa"};
								if (_health < 50 && _health >= 40) exitWith {"images\domination\spectate\admin_spec_hp40.paa"};
								if (_health < 40 && _health >= 30) exitWith {"images\domination\spectate\admin_spec_hp30.paa"};
								if (_health < 30 && _health >= 20) exitWith {"images\domination\spectate\admin_spec_hp20.paa"};
								if (_health < 20 && _health >= 10) exitWith {"images\domination\spectate\admin_spec_hp10.paa"};
								if (_health < 10) exitWith {"images\domination\spectate\admin_spec_hp10.paa"};
							};

							private _tagColor = [side _curPlayer] call {
								params ["_side"];
								if (_side isEqualTo civilian) exitWith {[1, 0.5, 1, 1]};
								if (_side isEqualTo west) exitWith {[0, 1, 1, 1]};
								if (_side isEqualTo independent) exitWith {[0, 1, 0, 1]};
								if (true) exitWith {[1, 1, 1, 1]};
							};

							if !(isNull _curPlayer) then {

								private _canSee = [_curPlayer] call {
									params ["_curPlayer"];
									private _visibility = 0;
									_visibility = _visibility + ([suspectESP_suspectObj, "VIEW", _curPlayer] checkVisibility [AGLToASL positionCameraToWorld [0, 0, 0], _curPlayer modelToWorldVisualWorld (_curPlayer selectionPosition "pelvis")]);
									_visibility = _visibility + ([suspectESP_suspectObj, "VIEW", _curPlayer] checkVisibility [AGLToASL positionCameraToWorld [0, 0, 0], _curPlayer modelToWorldVisualWorld (_curPlayer selectionPosition "head")]);
									_visibility = _visibility + ([suspectESP_suspectObj, "VIEW", _curPlayer] checkVisibility [AGLToASL positionCameraToWorld [0, 0, 0], _curPlayer modelToWorldVisualWorld (_curPlayer selectionPosition "leftfoot")]);
									_visibility = _visibility + ([suspectESP_suspectObj, "VIEW", _curPlayer] checkVisibility [AGLToASL positionCameraToWorld [0, 0, 0], _curPlayer modelToWorldVisualWorld (_curPlayer selectionPosition "rightfoot")]);
									_visibility = _visibility + ([suspectESP_suspectObj, "VIEW", _curPlayer] checkVisibility [AGLToASL positionCameraToWorld [0, 0, 0], _curPlayer modelToWorldVisualWorld (_curPlayer selectionPosition "righthand")]);
									_visibility = _visibility + ([suspectESP_suspectObj, "VIEW", _curPlayer] checkVisibility [AGLToASL positionCameraToWorld [0, 0, 0], _curPlayer modelToWorldVisualWorld (_curPlayer selectionPosition "lefthand")]);
									(_visibility isNotEqualTo 0)
								};

								private _posBox = (_curPlayer modelToWorldVisual ((_curPlayer selectionPosition "pelvis") vectorAdd [0,0,-0.1]));
								private _distance = (positionCameraToWorld [0,0,0]) distance _curPlayer;
								private _fov = (worldToScreen (positionCameraToWorld [safeZoneW, 0, safeZoneH]) select 0);
								private _width = (24 / _distance * _fov);
								private _height = (32 / _distance * _fov);
								private _color = if !(_canSee) then {[1, 0, 0, 1]} else {[0.137, 0.941, 0.137, 1]};

								if (stance _curPlayer isEqualTo "CROUCH") then {
									_posBox = (_curPlayer modelToWorldVisual ((_curPlayer selectionPosition "pelvis") vectorAdd [0, 0, 0.05]));
									_width = (24 / _distance * _fov);
									_height = (18 /_distance * _fov);
								};
								if (stance _curPlayer isEqualTo "PRONE") then {
									_width = (24 / _distance * _fov);
									_height = (7 / _distance * _fov);
								};

								if (suspectESP_boxesOn && (_distance <= suspectESP_boxesDistance)) then {
									drawIcon3D [getMissionPath "images\domination\spectate\admin_spec_box.paa", _color, _posBox, _width, _height, 0, "", 0, 0.0255, "PuristaLight"];
								};

								if (suspectESP_namesOn && (_distance <= suspectESP_namesDistance)) then {
									drawIcon3D ["", _tagColor, _posX, 0, 0, 0, format["%2 %1", name _curPlayer, ((group _curPlayer) getVariable ["ga_grpTag", ""])], 2.35, 0.0255, "PuristaSemiBold"];
									drawIcon3D ["", _tagColor, _posX, 0, 1, 0, format["[%1m]", round _distance], 2.35, 0.0255, "PuristaSemiBold"];
								};

								if (suspectESP_healthBarsOn && (_distance <= suspectESP_healthDistance)) then {
									drawIcon3D [getMissionPath _healthBarIcon, [0.137, 0.941, 0.137, 0.6], _posX, 3, 3, 0, "", 0, 1, "PuristaSemiBold"];
								};

								if (suspectESP_bonesOn && (_distance <= suspectESP_bonesDistance)) then {
									{
										// Get body part color
										private _bodyColor = [_x] call {
											params ["_bodyType"];
											if (_bodyType isEqualTo "righthand") exitWith {[1, 1, 1, 1]};
											if (_bodyType isEqualTo "lefthand") exitWith {[1, 1, 1, 1]};
											if (true) exitWith {[1, 0.5, 0, 1]};
										};

										private _distMod = [_curPlayer] call {
											params ["_curPlayer"];
											private _distance = suspectESP_suspectObj distance _curPlayer;
											if (_distance >= 700) exitWith {[20, 0.2]};
											if (_distance >= 700) exitWith {[20, 0.4]};
											if (_distance >= 800) exitWith {[20, 0.6]};
											if (_distance >= 200) exitWith {[5, 0.8]};
											if (_distance >= 100) exitWith {[4, 0.8]};
											if (_distance >= 50) exitWith {[3, 1]};
											if (_distancer >= 25) exitWith {[2.5, 1.15]};
											if (true) exitWith {[2.00, 1.15]};
										};

										// ESP through terrain
										private _posIcon = _curPlayer modelToWorldVisual (_curPlayer selectionPosition _x);
										if !((_curPlayer selectionPosition _x) isEqualTo [0, 0, 0] || (_curPlayer isEqualTo suspectESP_suspectObj)) then {
											if (_x == "neck") then {
												drawIcon3D ["\A3\ui_f\data\map\markers\military\dot_CA.paa", _color, _posIcon, (_distMod select 1), (_distMod select 1), 0, "", 2, 0.018, "TahomaB", "center", false];
											} else {
												if (suspectESP_suspectObj distance _curPlayer < 200) then {
													drawIcon3D ["\A3\ui_f\data\map\markers\military\box_CA.paa", _bodyColor, _posIcon, 0.4, 0.4, 0, ""];
												};
											};
										};
									} forEach ["neck", "pelvis", "leftfoot", "rightfoot", "righthand", "lefthand"];
								};

							};
						} forEach ((allPlayers - (units group suspectESP_suspectObj)) select {alive _x && ((suspectESP_suspectObj distance2D _x) < suspectESP_espDistance) && ((worldToScreen getPosATL _x) isNotEqualTo [])});

						// Draw line to nearest player
						if (suspectESP_eyeSightLine) then {
							_nearestPlayer = ((nearestObjects [suspectESP_suspectObj, ["Man"], 50]) select {alive _x && isPlayer _x && !(_x in (units group suspectESP_suspectObj))}) select 0;
							if !(isNull _nearestPlayer && isNil "_nearestPlayer") then {
								drawLine3D [ASLToAGL eyePos suspectESP_suspectObj, _nearestPlayer modelToWorldVisual (_nearestPlayer selectionPosition "neck"), [0.73, 0.24, 0.11, 1]];
							};

							if ((isNull objectParent suspectESP_suspectObj) && ((currentWeapon suspectESP_suspectObj) isNotEqualTo "") && (suspectESP_suspectObj isNotEqualTo player) && !(cameraView in ["INTERNAL", "GUNNER"])) then {
								private _beg = ASLToAGL eyePos suspectESP_suspectObj;
								private _endW = (_beg vectorAdd (suspectESP_suspectObj weaponDirection currentWeapon suspectESP_suspectObj vectorMultiply 100));

								// Gun View
								drawLine3D [_beg, _endW, [0, 1, 1, 1]];
							};
						};

						// ESP nearby vehicles
						if (suspectESP_vehiclesOn) then {
							{
								if (((suspectESP_suspectObj distance _x) < 500) && (vehicle suspectESP_suspectObj != _x) && ((_x isKindOf "Air") || (_x isKindOf "Ship") || (_x isKindOf "Car"))) then {

									private _tagColor = [(_x getVariable ["ga_side", ""])] call {
										params [["_side", "civ", [""]]];
										if (_side isEqualTo "civ") exitWith {[1, 0.5, 1, 1]};
										if (_side isEqualTo "cop") exitWith {[0, 1, 1, 1]};
										if (_side isEqualTo "med") exitWith {[0, 1, 0, 1]};
										if (true) exitWith {[1, 1, 1, 1]};
									};

									drawIcon3D ["", _tagColor, [visiblePosition _x select 0, visiblePosition _x select 1, (getPosATL _x select 2) + 2], 0.1, 0.1, 45, (format ["%2 | %1HP | %3m | %4crew", round (100 - ((getDammage  _x) * 100)), (getText (configfile >> "CfgVehicles" >> (typeOf _x) >> "displayName")), round (suspectESP_suspectObj distance _x), count (crew _x)]), 2, 0.01, "TahomaB", "center", false];
								};
							} forEach vehicles select {(alive _x) && ((worldToScreen getPos _x) isNotEqualTo [])};
						};
					}];
					espHandlers = [_esp];
					[format ["ESP toggled ON"], "basic"] spawn life_fnc_handleMessage;
			} else {
				espHandlers = if (isNil "espHandlers") then {[]} else {espHandlers};
				{removeMissionEventHandler ["Draw3D", _x]} forEach espHandlers;
				espHandlers = nil;
				[format ["ESP toggled OFF"], "basic"] spawn life_fnc_handleMessage;
			};
		};

		// F2 - ESP Vehicles
		if (_code isEqualTo 60) then {
			if !(suspectESP_vehiclesOn) then {
				suspectESP_vehiclesOn = true;
				[format ["ESP Vehicles toggled ON"], "basic"] spawn life_fnc_handleMessage;
			} else {
				suspectESP_vehiclesOn = false;
				[format ["ESP Vehicles toggled OFF"], "basic"] spawn life_fnc_handleMessage;
			};
		};

		// F3 - ESP Health Bars
		if (_code isEqualTo 61) then {
			if !(suspectESP_healthBarsOn) then {
				suspectESP_healthBarsOn = true;
				[format ["ESP Health Bars toggled ON"], "basic"] spawn life_fnc_handleMessage;
			} else {
				suspectESP_healthBarsOn = false;
				[format ["ESP Health Bars toggled OFF"], "basic"] spawn life_fnc_handleMessage;
			};
		};

		// F4 - ESP Names
		if (_code isEqualTo 62) then {
			if !(suspectESP_namesOn) then {
				suspectESP_namesOn = true;
				[format ["ESP Names toggled ON"], "basic"] spawn life_fnc_handleMessage;
			} else {
				suspectESP_namesOn = false;
				[format ["ESP Names toggled OFF"], "basic"] spawn life_fnc_handleMessage;
			};
		};

		// F5 - ESP Boxes
		if (_code isEqualTo 63) then {
			if !(suspectESP_boxesOn) then {
				suspectESP_boxesOn = true;
				[format ["ESP Boxes toggled ON"], "basic"] spawn life_fnc_handleMessage;
			} else {
				suspectESP_boxesOn = false;
				[format ["ESP Boxes toggled OFF"], "basic"] spawn life_fnc_handleMessage;
			};
		};

		// F6 - ESP Bones
		if (_code isEqualTo 64) then {
			if !(suspectESP_bonesOn) then {
				suspectESP_bonesOn = true;
				[format ["ESP Bones toggled ON"], "basic"] spawn life_fnc_handleMessage;
			} else {
				suspectESP_bonesOn = false;
				[format ["ESP Bones toggled OFF"], "basic"] spawn life_fnc_handleMessage;
			};
		};

		// F7 - Toggle bullet tracing
		if (_code isEqualTo 65) then {
			if !(suspectESP_tracingBulletsOn) then {
				BIS_tracedShooter = nil;
				[suspectESP_suspectObj, suspectESP_bulletsTracing] spawn BIS_fnc_traceBullets;
				suspectESP_tracingBulletsOn = true;
				[format ["Bullet Tracing toggled ON"], "basic"] spawn life_fnc_handleMessage;
			} else {
				BIS_tracedShooter = nil;
				[player, 0] spawn BIS_fnc_traceBullets;
				suspectESP_tracingBulletsOn = false;
				[format ["Bullet Tracing toggled OFF"], "basic"] spawn life_fnc_handleMessage;
			};
		};

		// F8 - Toggle eyesight line
		if (_code isEqualTo 66) then {
			if !(suspectESP_eyeSightLine) then {
				suspectESP_eyeSightLine = true;
				[format ["ESP Eye Sight Line toggled ON"], "basic"] spawn life_fnc_handleMessage;
			} else {
				suspectESP_eyeSightLine = false;
				[format ["ESP Eye Sight Line toggled OFF"], "basic"] spawn life_fnc_handleMessage;
			};
		};

		// F9 - Spectate settings
		if (_code isEqualTo 67) then {
			["spectateSettings"] call life_fnc_createDialog;
		};

		// F10 - Stop spectate
		if (_code isEqualTo 68) then {
			call _deleteESP;
			[format ["<t color='#FF0000'><t size='1.5'><t align='center'>Spectating Suspect<br/><br/></t></t></t>You have stopped spectating: %1", suspectESP_suspectObj getVariable ["ga_name", [name suspectESP_suspectObj] call life_fnc_cleanName]], "shortwarning"] spawn life_fnc_handleMessage;
			(findDisplay 46) displayRemoveEventHandler ["KeyDown", SPEC_EXIT];
			[["-ADMINACTION-", player, profileName, format ["stopped spectating %1 (%2).", suspectESP_suspectObj getVariable ["ga_name", [name suspectESP_suspectObj] call life_fnc_cleanName], getPlayerUID suspectESP_suspectObj]], "TON_fnc_logIt", 2] spawn life_fnc_MP;

			if ((uiNamespace getVariable "RscTitleDisplayEmpty") isNotEqualTo controlNull) then {
		    	(uiNamespace getVariable ["RscTitleDisplayEmpty", displayNull]) closeDisplay 0;
			};

			// if ((call life_fnc_isDominationActive) && life_enableDomHUD) then {
			// 	[] call life_fnc_initDomHUD;
			// };

			(findDisplay 46) displayRemoveEventHandler ["KeyDown", SPEC_EXIT];
			player switchCamera "Internal";
			suspectESP_suspectObj = nil;
		};

		false;
	}];

	// Announce spectate
	[format ["<t color='#FF0000'><t size='1.5'><t align='center'>Spectating Suspect<br/><br/></t></t></t>You are now spectating: %1", suspectESP_suspectObj getVariable ["ga_name", [name suspectESP_suspectObj] call life_fnc_cleanName]], "shortwarning"] spawn life_fnc_handleMessage;

	[_deleteESP] spawn{
		params ["_deleteESP"];

		suspectESP_suspectObj switchCamera "INTERNAL";

		waitUntil {uiSleep 0.1; (life_suspectInfo isNotEqualTo [])};

		// Create suspect info panel
		"infoLayer" cutRsc ["RscTitleDisplayEmpty", "PLAIN", -1, true];
		private _asy_display = uiNamespace getVariable "RscTitleDisplayEmpty";

		private _suspectInfoTitle = _asy_display ctrlCreate ["Life_RscTitle", -1];
		_suspectInfoTitle ctrlSetPosition [0.005 * safezoneW + safezoneX, 0.1634 * safezoneH + safezoneY, 0.145625 * safezoneW, 0.0249999 * safezoneH];
		_suspectInfoTitle ctrlSetBackgroundColor [0.4,0,0,0.7];
		_suspectInfoTitle ctrlCommit 0;

		private _suspectInfoText = _asy_display ctrlCreate ["Life_RscStructuredText", -1];
		_suspectInfoText ctrlSetPosition [0.005 * safezoneW + safezoneX, 0.1898 * safezoneH + safezoneY, 0.145625 * safezoneW, 0.22 * safezoneH];
		_suspectInfoText ctrlSetBackgroundColor [0,0,0,0.5];
		_suspectInfoText ctrlCommit 0;

		private _domStatsTitle = _asy_display ctrlCreate ["Life_RscTitle", -1];
		_domStatsTitle ctrlSetPosition [0.005 * safezoneW + safezoneX, 0.42586 * safezoneH + safezoneY, 0.145625 * safezoneW, 0.0249999 * safezoneH];
		_domStatsTitle ctrlSetBackgroundColor [0.4,0,0,0.7];
		_domStatsTitle ctrlCommit 0;

		private _domStatsText = _asy_display ctrlCreate ["Life_RscStructuredText", -1];
		_domStatsText ctrlSetPosition [0.005 * safezoneW + safezoneX, 0.4538 * safezoneH + safezoneY, 0.145625 * safezoneW, 0.3822 * safezoneH];
		_domStatsText ctrlSetBackgroundColor [0,0,0,0.5];
		_domStatsText ctrlCommit 0;

		private _keyBindInfo = _asy_display ctrlCreate ["Life_RscStructuredText", -1];
		_keyBindInfo ctrlSetPosition [0.896406 * safezoneW + safezoneX, 0.82 * safezoneH + safezoneY, 0.12375 * safezoneW, 0.20 * safezoneH];
		_keyBindInfo ctrlSetBackgroundColor [0,0,0,0.5];
		_keyBindInfo ctrlCommit 0;

		_suspectInfoTitle ctrlsetText "Suspect Info";
		_domStatsTitle ctrlsetText "Domination Stats";

		_keyBindInfo ctrlSetStructuredText parseText "<t size='0.800' align='left' valign='middle' color='#ffffff'>F1 to toggle ESP</t><br/><t size='0.800' align='left' valign='middle' color='#ffffff'>F2 to toggle ESP Vehicles</t><br/><t size='0.800' align='left' valign='middle' color='#ffffff'>F3 to toggle ESP Health Bars</t><br/><t size='0.800' align='left' valign='middle' color='#ffffff'>F4 to toggle ESP Names</t><br/><t size='0.800' align='left' valign='middle' color='#ffffff'>F5 to toggle ESP Boxes</t><br/><t size='0.800' align='left' valign='middle' color='#ffffff'>F6 to toggle ESP Bones</t><br/><t size='0.800' align='left' valign='middle' color='#ffffff'>F7 to toggle Bullet Tracing</t><br/><t size='0.800' align='left' valign='middle' color='#ffffff'>F8 to toggle ESP Eye Line</t><br/><t size='0.800' align='left' valign='middle' color='#ffffff'>F9 to open Spectate Settings</t><br/><t size='0.800' align='left' valign='middle' color='#ffffff'>F10 to stop Spectating</t><br/>";

		// Static info
		private _name = name suspectESP_suspectObj;
		private _pid = getPlayerUID suspectESP_suspectObj;

		private _lastUpdatedData = time;

		// Update suspect info panel
		while {!isNil "suspectESP_suspectObj"} do {

			if (isNil "suspectESP_suspectObj") exitWith {};

			// Find cursorObject
			private _targetName = switch (true) do {
				case (cursorObject isKindOf "CAManBase"): {format ["%1 (Vis: %2%3) (%4m)", (name cursorTarget), (round (([objNull, "VIEW"] checkVisibility [eyePos suspectESP_suspectObj, eyePos cursorObject]) * 100)), "%", (round (suspectESP_suspectObj distance cursorObject))]};
				case ((cursorObject isKindOf "Car" || cursorObject isKindOf "Ship" || cursorObject isKindOf "Air") && !(isNull (currentPilot cursorObject))): {format ["%1 (Vis: %2%3) (%4m)", (name (currentPilot cursorObject)), (round (([objNull, "VIEW"] checkVisibility [eyePos suspectESP_suspectObj, eyePos (currentPilot cursorObject)]) * 100)), "%", (round (suspectESP_suspectObj distance (currentPilot cursorObject)))]};
				default {""};
			};

			if !(_lastUpdatedData > time - 15) then {
				_lastUpdatedData = time;
				[[player, getPlayerUID player, suspectESP_suspectObj, getPlayerUID suspectESP_suspectObj], "TON_fnc_adminPlayerQuerySRV", 2] spawn life_fnc_MP;
			};

			// Get current UTC date and time
			private _timeDate = call life_fnc_getDateUTC;

			if (isNil "suspectESP_suspectObj") exitWith {};

			(suspectESP_suspectObj getVariable ["gang_data", [-1, "No Gang"]]) params ["_suspectGangID", "_suspectGangName"];
			life_suspectInfo params ["_suspectNetworkInfo", "_firstJoined", "_suspectCivTime", "_xPlayerKills", "_xPlayerDeaths", "_xPlayerCaptures", "_xPlayerHeadshots", "_xPlayerArmorRips", "_xPlayerFullAuto250mRip", "_xPlayerFullAuto250m", "_longTermInfo"];
			_longTermInfo params ["_longTermKills", "_longTermDeaths", "_longTermsHeadshots", "_longTermCaptures", "_longTermRips", "_domsPlayed", "_longTermFullAuto250mRip", "_longTermFullAuto250m"];

			_suspectTextFormat = format ["<t %1 %2>Username: %3</t><br/><t %1 %2>Steam Profile: %4</t><br/><t %1 %2>UID: %5</t><br/><t %1 %2>Gang: %6 (%7)</t><br/><t %1 %2>Ping/Bandwith/Desync: %8</t><br/><t %1 %2>Health: %9 HP</t><br/><t %1 %2>Weapon: %10</t><br/><t %1 %2>CurObj: %12</t><br/><t %1 %2>%11 UTC</t>",
				"size='0.85'",
				"",
				_name,
				(suspectESP_suspectObj getVariable ["ga_steamname", _name]),
				_pid,
				_suspectGangName,
				_suspectGangID,
				_suspectNetworkInfo,
				round ( 100 - ((getDammage suspectESP_suspectObj) * 100)),
				getText (configFile >> "CfgWeapons" >> (currentWeapon suspectESP_suspectObj) >> "DisplayName"),
				_timeDate,
				_targetName
			];

			_domStatsTextFormat = format ["<t %1 %2>First Joined: %3</t><br/><t %1 %2>Civ Hours: %4</t><br/><t %1 %2>Doms Played: %18</t><br/><t %1 %2>Session Kills: %5</t><br/><t %1 %2>Session Deaths: %6</t><br/><t %1 %2>Session K/D: %7</t><br/><t %1 %2>Session Rips: %8</t><br/><t %1 %2>Session FullAuto 250m+: %19</t><br/><t %1 %2>Session FullAuto 250m+ Rips: %20</t><br/><t %1 %2>Session Headshots: %9</t><br/><t %1 %2>Session Headshot Percent: %10%11</t><br/><t %1 %2>Total Kills: %12</t><br/><t %1 %2>Total Deaths: %13</t><br/><t %1 %2>Total K/D: %16</t><br/><t %1 %2>Total Rips: %15</t><br/><t %1 %2>Total FullAuto 250m+: %21</t><br/><t %1 %2>Total FullAuto 250m+ Rips: %22</t><br/><t %1 %2>Total Headshots: %14</t><br/><t %1 %2>Total Headshot Percent: %17%11</t>",
				"size='0.85'",
				"",
				_firstJoined,
				_suspectCivTime,
				_xPlayerKills,
				_xPlayerDeaths,
				(_xPlayerKills / _xPlayerDeaths),
				_xPlayerArmorRips,
				_xPlayerHeadshots,
				((_xPlayerHeadshots / _xPlayerKills) * 100),
				"%",
				_longTermKills,
				_longTermDeaths,
				_longTermsHeadshots,
				_longTermRips,
				(_longTermKills / _longTermDeaths),
				((_longTermsHeadshots / _longTermKills) * 100),
				_domsPlayed,
				_xPlayerFullAuto250m,
				_xPlayerFullAuto250mRip,
				_longTermFullAuto250m,
				_longTermFullAuto250mRip
			];

			_suspectInfoText ctrlSetStructuredText (parseText _suspectTextFormat);
			_domStatsText ctrlSetStructuredText (parseText _domStatsTextFormat);

			uiSleep 0.5;
		};

		life_suspectInfo = [];
	};

	// Asylum Map ESP
	[] spawn{
		while {true} do {
			if (isNil "suspectESP_suspectObj" || life_adminMode) exitWith {};
			private _markers = [];
			private _marker = "";
			private _color = "";
			waitUntil {uiSleep 0.2; visibleMap};
			{
				_marker = createMarkerLocal [format ["%1_marker_HAX", _x], getPosATL _x];
				private _markerType = if (_x isEqualTo suspectESP_suspectObj || _x isEqualTo player) then {"mil_arrow2"} else {"Mil_dot"};
				_marker setMarkerTypeLocal _markerType;
				_marker setMarkerTextLocal format ["%1 - %2m", name _x, round (suspectESP_suspectObj distance _x)];
				_markers pushBack [_marker, _x];
				_color = switch (true) do {
					case (_x isEqualTo suspectESP_suspectObj || _x isEqualTo player): {"ColorOrange"};
					case (side _x isEqualTo west): {"colorBLUFOR"};
					case (side _x isEqualTo independent): {"ColorGreen"};
					default {"colorCivilian"};
				};
				_marker setMarkerColorLocal _color;
			} forEach allPlayers;

			while {visibleMap} do {
				{
					_x params ["_marker", "_unit"];
					if (!isNull _unit && !isNil "_unit") then {
						_marker setMarkerPosLocal (getPosATL _unit);
						if ((markerColor _marker) isEqualTo "ColorOrange") then {_marker setMarkerDirLocal (getDir suspectESP_suspectObj)};
					};
				} forEach _markers;
				if !(visibleMap) exitWith {};
				uiSleep 0.02;
			};

			{
				deleteMarkerLocal (_x select 0);
			} forEach _markers;
			_markers = [];
			if (isNil "suspectESP_suspectObj" || life_adminMode) exitWith {};
		};
	};
};
