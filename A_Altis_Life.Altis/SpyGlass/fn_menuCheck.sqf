#include "..\macro.h"
// Author: Tonic
// Description: Checks for known cheat menus and closes them then reports them to the server. DESCRIPTIONEND

disableSerialization;

private "_display";

private _displays = [
	[3030,"RscConfigEditor_Main"],[162,"RscDisplayFieldManual"],[125,"RscDisplayEditDiaryRecord"],[69,"RscDisplayPort"],[19,"RscDisplayIPAddress"],[71,"RscDisplayFilter"],[45,"RscDisplayArcadeMarker"],[132,"RscDisplayHostSettings"],
	[132,"RscDisplaySetupServer"],[32,"RscDisplayIntel"],[165,"RscDisplayPublishMission"],[165,"display3DENPublishMission"],[2727,"RscDisplayLocWeaponInfo"],
	[30,"RscDisplayTemplateLoad"],[166,"RscDisplayPublishMissionSelectTags"],[166,"display3DENPublishMissionSelectTags"],[167,"RscDisplayFileSelect"],[167,"RscDisplayFileSelectImage"],[167,"display3DENPublishMissionSelectImage"],
	["RscDisplayMultiplayer","RscDisplayMultiplayer"],["RscDisplayRemoteMissions","RscDisplayRemoteMissions"],["RscDisplayMovieInterrupt","RscDisplayMovieInterrupt"],
	["RscDisplayArsenal","RscDisplayArsenal"]
];

//[157,"RscDisplayPhysX3Debug"],[157,"RscDisplayModLauncher"]

private _badUIStrings = [
	"menu loaded","rustler","hangender","hungender","douggem","monstercheats","bigben","fireworks"," is god","hydroxus","kill target","no recoil","rapid fire","explode all","teleportall","destroyall","destroy all","code to execute","g-e-f","box-esp","god on","god mode","unlimited mags","_execscript","_theban","rhynov1","b1g_b3n","infishit","e_x_t_a_s_y","weppp3","att4chm3nt","f0od_dr1nk","m3d1c4l","t0ol_it3ms","b4ckp4cks","it3m5","cl0th1ng","lystic","extasy","glasssimon_flo","remote_execution","gladtwoown","_pathtoscripts","flo_simon","sonicccc_","fury_","phoenix_","_my_new_bullet_man","_jm3","thirtysix","dmc_fnc_4danews","w_o_o_k_i_e_m_e_n_u","xbowbii_","jm3_","wuat","menutest_","listening to jack","dmcheats.de","kichdm","_news_banner","fucked up","lystics menu","rsccombo_2100","\dll\datmalloc","rsclistbox_1501","rsclistbox_1500","\dll\tcmalloc_bi","___newbpass","updated_playerlist","recking_ki","gg_ee_ff","ggggg_eeeee_fffff","gggg_eeee_ffff","mord all","teleport all","__byass","_altislifeh4x","antifrezze","ownscripts","ownscripted","mesnu","mystic_","init re","init life re","spoody","gef_","throx_","_adasaasasa","_dsfnsjf","cheatmenu","in54nity","markad","fuck_me_","_v4fin","a3randvar","infinite ammo","player markers","+ _code +","menu","infistar","target","T e l e p o r t","N u K e","Crash","Spawn","Money","Remote","Scripts","â","ð","ĝ","ĵ","ś","Ź","Ŵ","Ĥ","Ţ","Ñ","ESP:","AIM:","silentaim","troll","godmode","restrain"
];

private _badUIVariables = [
	"_obscuratedmain","_gitmadistrack","_lb1","_lb2","_lb3","_eggsrcute","_popedit","_infobox","_lb3mode","_loadouts","_fhandler","_colortogges","_colortogges","_lb3mode","_lb3mode","_lb3mode","_lb3mode","_lb3mode","_lb3mode","_lb3mode","_PlayahVision","_playerdraw","_PlayahVision","_bombehicleVission","_Vehiclerdraw","_bombehicleVission","_safeviz","_safedraw","_safeviz","_messiahmode","_messiahmode","_speeeeeedy","_speeeeeedy","_staminup","_staminup","_murdurmode","_muderenabled","_murdurmode","_fastaskeem","_fastaskeem","_neverrunsout","_neverrunsout","_nocoil","_nocoil","_explooammo","_exploammo","_explooammo","_flareamooo","_flareamooo","_noosway","_noosway","ExileIsLocked","ExileIsLocked","_animalfarmers","_animalfarmers","_ghettoflyy","_ghettoflyy","ExileLocker","_spawntabs","_PlayahVision","_bombehicleVission","_murdurmode","_messiahmode","_ghettoflyy","_fastaskeem","_neverrunsout","_explooammo","_noosway","_animalfarmers","_nocoil","_staminup","_safeviz","_speeeeeedy","_slidersetup","_flareamooo","_infohandler","_spectator","_nearvehicss","_bantyplayers","_bantah2add","_lbvihics","_vehcisarrayy","_bags","_magazines","_weapons","_bombests","_heads","_uniforms","_fillemup","_remotemethod","_safezz","_kissmyballs","_colortogges","_colorfunccs","w_1","w_2","w_3","b_1","b_2","ac","bc"
];

private _flaggedMenus = [];
private _detection = false;
private _wasDetected = false;
private _wasMoneyDetected = false;

private _teleportPosOld = getPosATL player;
private _teleportTypeVeh = 0;
private _teleportTypeVehOld = 0;
private _teleportCount = 0;
private _teleportMarkers = ["respawn_west", "respawn_civilian", "sky_dive", "jail_marker_asylum", "illegal_marker_6_0", "courtroom", "duel_arena_1", "lasertag", "gangf_rebel_c_0", "gangf_rebel_c_1"];
private _teleportTimer = diag_tickTime;

for "_i" from 0 to 1 step 0 do {

	// Check bad displays
	{
		_x params ["_targetDisplay", "_targetName"];

		private _display = switch (typeName _targetDisplay) do {
			case (typeName 0): {findDisplay _targetDisplay};
			case (typeName ""): {uiNamespace getVariable [_targetDisplay, displayNull]};
			default {displayNull};
		};

		if !(isNull _display) then {
			_display closeDisplay 0;
			_detection = true;
		};

		if (_detection) exitWith {
			if !(_targetName in _flaggedMenus) then {
				_flaggedMenus pushBack _targetName;
				//[["-HACKLOG-", player, profileName, format ["has a potentially bad menu open: %1. Controls: %2", _targetName, ((allControls _display) select {!((ctrlText _x) isEqualTo "")}) apply {ctrlText _x}]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
				[player, [20, _targetName, str (((allControls _display) select {!((ctrlText _x) isEqualTo "")}) apply {ctrlText _x})]] remoteExec ["TON_fnc_wacClient", 2];
			};
		};

		uiSleep 0.075;
	} forEach _displays;

	{
		if !(isNull _x) then {
			private _display = _x;

			{
				if !(isNil {_display getVariable _x}) exitWith {
					//[["-HACKLOG-", player, profileName, format ["was detected with a blacklisted variable in %1. Variable detected: %2 - value: %3.", _display, _x, _display getVariable _x]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
					[player, [21, str _display, str _x, str (_display getVariable _x)]] remoteExec ["TON_fnc_wacClient", 2];
					["SpyGlass", false, false] execVM "\a3\functions_f\Misc\fn_endMission.sqf";
				};
			} forEach _badUIVariables;
		};
	} forEach [findDisplay 0, (findDisplay 0) displayCtrl 999];

	// Dynamic text
	// if !(isNull (uiNamespace getVariable ["BIS_dynamicText", displayNull])) then {
	// 	{
	// 		private _string = toLower _x;
	// 		{
	// 			if (_string in (toLower (ctrlText _x))) exitWith {
	// 				//[["-HACKLOG-", player, profileName, format ["was detected with dynamic text display (BIS_dynamicText). Detected string: %1 - full text: %2.", _string, ctrlText _x]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
	// 				[player, [22, _string, ctrlText _x]] remoteExec ["TON_fnc_wacClient", 2];

	// 				(uiNamespace getVariable ["BIS_dynamicText", displayNull]) closeDisplay 0;
	// 				(findDisplay 24) closeDisplay 0;
	// 				["SpyGlass", false, false] execVM "\a3\functions_f\Misc\fn_endMission.sqf";
	// 			};
	// 		} forEach (allControls (uiNamespace getVariable ["BIS_dynamicText", displayNull]));
	// 	} forEach _badUIStrings;
	// };

	if !(isNull (findDisplay -1)) then {
		private _toCheck = (allControls (findDisplay -1)) select {ctrlText _x != "" && !("A3\" in ctrlText _x)};

		if !(_toCheck isEqualTo []) then {
			private _detectedStrings = [];
			{
				private _string = toLower _x;
				{
					if (_string in (toLower (ctrlText _x)) && (count (ctrlText _x) <= 35)) then {
						_detectedStrings pushBack (ctrlText _x);
					};
				} forEach _toCheck;
			} forEach _badUIStrings;

			if ((count _detectedStrings) >= 2) then {
				//[["-HACKLOG-", player, profileName, format ["was detected with bad controls for a display with no ID. Detected strings: %1. See logs for all ctrlTexts.", _detectedStrings]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
				[["-HACKINFO-", player, profileName, format ["All ctrlTexts: %1.", _toCheck apply {ctrlText _x}]], "TON_fnc_logIt", 2] call life_fnc_MP;

				[player, [23, str _detectedStrings]] remoteExec ["TON_fnc_wacClient", 2];

				(findDisplay -1) closeDisplay 0;
				["SpyGlass", false, false] execVM "\a3\functions_f\Misc\fn_endMission.sqf";
			} else {
				if (((count _detectedStrings) isEqualTo 1) && !(_wasDetected)) then {
					_wasDetected = true;
					//[["-HACKLOG-", player, profileName, format ["was detected with a potentially bad control for a display with no ID. Detected string: %1. See logs for all ctrlTexts.", _detectedStrings select 0]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
					[["-HACKINFO-", player, profileName, format ["All ctrlTexts: %1.", _toCheck apply {ctrlText _x}]], "TON_fnc_logIt", 2] call life_fnc_MP;

					[player, [24, str (_detectedStrings select 0)]] remoteExec ["TON_fnc_wacClient", 2];
				};
			};
		};
	};

	if !(isNull (findDisplay 6)) then {
		private _controls = allControls (findDisplay 6);

		if (count _controls > 33) then {
			private _toCheck = _controls select {ctrlText _x != ""};
			{
				private _string = toLower _x;
				{
					if (_string in (toLower (ctrlText _x))) exitWith {
						//[["-HACKLOG-", player, profileName, format ["was detected with bad controls for Display 6 (RscDisplayOptionsAudio). Detected string: %1 - full text: %2. Expected control count: 30 - actual: %3.", _string, ctrlText _x, count _controls]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
						[["-HACKINFO-", player, profileName, format ["All ctrlTexts: %1.", _toCheck apply {ctrlText _x}]], "TON_fnc_logIt", 2] call life_fnc_MP;

						[player, [25, _string, ctrlText _x, count _controls]] remoteExec ["TON_fnc_wacClient", 2];

						(findDisplay 6) closeDisplay 0;
						["SpyGlass", false, false] execVM "\a3\functions_f\Misc\fn_endMission.sqf";
					};
				} forEach _toCheck;
			} forEach _badUIStrings
		};
	};

	// Map display
	if !(isNull findDisplay 12) then {
		if ((count (allControls (findDisplay 12)) > 113)) then {
			private _toCheck = (allControls (findDisplay 12)) select {ctrlText _x != ""};
			{
				private _string = toLower _x;
				{
					if (_string in (toLower (ctrlText _x))) exitWith {
						//[["-HACKLOG-", player, profileName, format ["was detected with bad controls for Display 12 (Map display). Detected string: %1 - full text: %2. Expected control count: 113 - actual: %3.", _string, ctrlText _x, count (allControls (findDisplay 12))]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
						[player, [26, _string, ctrlText _x, count _controls]] remoteExec ["TON_fnc_wacClient", 2];

						(findDisplay 12) closeDisplay 0;
						["SpyGlass", false, false] execVM "\a3\functions_f\Misc\fn_endMission.sqf";
					};
				} forEach _toCheck;
			} forEach _badUIStrings
		};
	};

	// Chat display
	if !(isNull (findDisplay 24)) then {
		if (count (allControls (findDisplay 24)) > 2) exitWith {
			//[["-HACKLOG-", player, profileName, format ["has too many controls for Display 24 (RscDisplayChat) - amount: %1. All ctrlTexts: %2", count (allControls (findDisplay 24)), ((allControls (findDisplay 24)) select {ctrlText _x != "" && !("\A3\" in ctrlText _x)}) apply {ctrlText _x}]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
			[player, [27, count (allControls (findDisplay 24)), str (((allControls (findDisplay 24)) select {ctrlText _x != "" && !("\A3\" in ctrlText _x)}) apply {ctrlText _x})]] remoteExec ["TON_fnc_wacClient", 2];

			(findDisplay 24) closeDisplay 0;
			["SpyGlass", false, false] execVM "\a3\functions_f\Misc\fn_endMission.sqf";
		};
	};

	// Mission display
	if !(isNull (findDisplay 46)) then {
		if (12 in (allControls (findDisplay 46) apply {ctrlType _x})) then {
			private _treeControl = (allControls (findDisplay 46)) param [(allControls (findDisplay 46)) findIf {ctrlType _x isEqualTo 12}, controlNull];

			if !(isNull _treeControl) then {
				private _tvTexts = [];

				for "_parent" from 0 to 10 do {
					private _tvCount = _treeControl tvCount [_parent];

					if !(_tvCount isEqualTo -1) then {
						for "_child" from 0 to (_tvCount - 1) do {
							_tvTexts pushBack (_treeControl tvText [_parent, _child])
						};
					};
				};

				{
					private _badString = toLower _x;

					if !(_tvTexts findIf {_badString in (toLower _x)} isEqualTo -1) exitWith {
						//[["-HACKLOG-", player, profileName, format ["was detected with a potential TreeView cheat menu for Display 46 (Mission display). TreeView texts: %1.", _tvTexts]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
						[player, [28, str _tvTexts]] remoteExec ["TON_fnc_wacClient", 2];

						["SpyGlass", false, false] execVM "\a3\functions_f\Misc\fn_endMission.sqf";
					};
				} forEach _badUIStrings;
			};
		};
	};

	// Escape display
	if !(isNull (findDisplay 49)) then {
		{
			private _control = _x;
			{
				if (_x in (ctrlText _control)) exitWith {
					//[["-HACKLOG-", player, profileName, format ["was detected with modified display (RscDisplayInterrupt). Control: %1 - text: %2.", _control, ctrlText _control]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
					[player, [29, str _control, ctrlText _control]] remoteExec ["TON_fnc_wacClient", 2];

					(findDisplay 49) closeDisplay 0;
					["SpyGlass", false, false] execVM "\a3\functions_f\Misc\fn_endMission.sqf";
				};
			} forEach _badUIStrings;
		} forEach [(findDisplay 49) displayCtrl 2, (findDisplay 49) displayCtrl 103, (findDisplay 49) displayCtrl 1010];
	};

	// Marker insert display
	_display = findDisplay 54;
	if !(isNull _display) then {
		if !((count allControls (findDisplay 54)) isEqualTo 9) then {
			//[["-HACKLOG-", player, profileName, format ["doesn't have the right control amount for Display 54 (RscDisplayInsertMarker) - amount: %1 (expected 9). All ctrlTexts: %2", count (allControls (findDisplay 54)), ((allControls (findDisplay 24)) select {ctrlText _x != "" && !("\A3\" in ctrlText _x)}) apply {ctrlText _x}]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
			[player, [30, count (allControls (findDisplay 54)), str (((allControls (findDisplay 24)) select {ctrlText _x != "" && !("\A3\" in ctrlText _x)}) apply {ctrlText _x})]] remoteExec ["TON_fnc_wacClient", 2];

			(findDisplay 54) closeDisplay 0;
			["SpyGlass", false, false] execVM "\a3\functions_f\Misc\fn_endMission.sqf";
		};

		{
			if (_x && !isNull _display) exitWith {
				//[[3, player, "Menu Hack Detected", "RscDisplayInsertMarker"], "TON_fnc_discordEmbed", 2] call life_fnc_MP;
				//[["-SpyG-", player, (profileName), "DisplayInsertMarker Hack"], "TON_fnc_logIt", 2] call life_fnc_MP;
				[player, [31]] remoteExec ["TON_fnc_wacClient", 2];
				closeDialog 0;
				//uiSleep 4;
				//[[7, player], "TON_fnc_hackDetection", 2] call life_fnc_MP;
			};
		} forEach [
			(toLower ctrlText (_display displayCtrl 1001) != toLower localize "STR_A3_RscDisplayInsertMarker_Title"),
			{if (buttonAction (_display displayCtrl _x) != "") exitWith {true}; false} forEach [1, 2]
		];
	};

	// A very old menu that can cause false-positives so we close it
	if !(isNull (findDisplay 129)) then {
		(findDisplay 129) closeDisplay 0;
	};

	// Action configure display
	_display = findDisplay 131;
	if !(isNull _display) then {
		// These shouldn't be here...
		(_display displayCtrl 102) ctrlRemoveAllEventHandlers "LBDblClick";
		(_display displayCtrl 102) ctrlRemoveAllEventHandlers "LBSelChanged";

		{
			if (_x && !isNull _display) exitWith {
				//[["-SpyG-", player, (profileName), "DisplayConfigureAction Hack"], "TON_fnc_logIt", 2] call life_fnc_MP;
				[player, [32]] remoteExec ["TON_fnc_wacClient", 2];
				closeDialog 0;
				//uiSleep 4;
				//[[7, player], "TON_fnc_hackDetection", 2] call life_fnc_MP;
			};
		} forEach [
			(toLower ctrlText (_display displayCtrl 1000) != toLower localize "STR_A3_RscDisplayConfigureAction_Title"),
			{if (buttonAction (_display displayCtrl _x) != "") exitWith {true}; false} forEach [1,104,105,106,107,108,109]
		];
	};

	// Configure controller display
	if !(isNull (findDisplay 148)) then {
		uiSleep 0.5;
		if ((lbSize 104) -1 > 3) exitWith {
			//[["-SpyG-", player, (profileName), "MenuBasedHack_RscDisplayConfigureControllers"], "TON_fnc_logIt", 2] call life_fnc_MP;
			[player, [33]] remoteExec ["TON_fnc_wacClient", 2];
			closeDialog 0;
			//uiSleep 4;
			//[[7, player], "TON_fnc_hackDetection", 2] call life_fnc_MP;
		};
	};

	// Game options display
	
	if !(isNull (findDisplay 151)) then {
		if (count (allControls (findDisplay 151)) > 146) exitWith {
			//[["-HACKLOG-", player, profileName, format ["has too many controls for Display 151 (RscDisplayGameOptions) - amount: %1. ctrlTexts: %2", count (allControls (findDisplay 151)), ((allControls (findDisplay 151)) select [142, count (allControls (findDisplay 151))]) apply {ctrlText _x}]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
			[player, [34, count (allControls (findDisplay 151)), str (((allControls (findDisplay 151)) select [142, count (allControls (findDisplay 151))]) apply {ctrlText _x})]] remoteExec ["TON_fnc_wacClient", 2];

			(findDisplay 151) closeDisplay 0;
			["SpyGlass", false, false] execVM "\a3\functions_f\Misc\fn_endMission.sqf";
		};
	};
	

	// Controls scheme display
	_display = findDisplay 163;
	if !(isNull _display) then {
		(_display displayCtrl 101) ctrlRemoveAllEventHandlers "LBDblClick";
		(_display displayCtrl 101) ctrlRemoveAllEventHandlers "LBSelChanged";

		{
			if (_x && !isNull _display) exitWith {
				//[["-SpyG-", player, (profileName), "ControlSchemes Hack"], "TON_fnc_logIt", 2] call life_fnc_MP;
				[player, [35]] remoteExec ["TON_fnc_wacClient", 2];
				closeDialog 0;
				//uiSleep 4;
				//[[7, player], "TON_fnc_hackDetection", 2] call life_fnc_MP;
			};
		} forEach [
			(toLower ctrlText (_display displayCtrl 1000) != toLower localize "STR_DISP_OPTIONS_SCHEME"),
			{if (buttonAction (_display displayCtrl _x) != "") exitWith {true}; false} forEach [1,2]
		];
	};

	// Inventory display
	if (!isNull (findDisplay 602) && {(count (allControls (findDisplay 602)) > 97) && !(count (allControls (findDisplay 602)) isEqualTo 107)}) exitWith {
		//[["-HACKLOG-", player, profileName, format ["has too many controls for Display 602 (RscDisplayInventory) - amount: %1. All ctrlTexts: %2", count (allControls (findDisplay 602)), ((allControls (findDisplay 602)) select {ctrlText _x != "" && !("\A3\" in ctrlText _x)}) apply {ctrlText _x}]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
		[player, [36, count (allControls (findDisplay 602)), str (((allControls (findDisplay 602)) select {ctrlText _x != "" && !("\A3\" in ctrlText _x)}) apply {ctrlText _x})]] remoteExec ["TON_fnc_wacClient", 2];

		(findDisplay 602) closeDisplay 0;
		["SpyGlass", false, false] execVM "\a3\functions_f\Misc\fn_endMission.sqf";
	};

	if !((unitRecoilCoefficient player) in [1, -1]) then {
		//[[3, player, "Bad RecoilCoef Value", str(unitRecoilCoefficient player)], "TON_fnc_discordEmbed", 2] call life_fnc_MP;
		//[["-SpyG-", player, profileName, format ["Possible no-recoil hack: RecoilCoef: %1", unitRecoilCoefficient player]], "TON_fnc_logIt", 2] call life_fnc_MP;
		//uiSleep 4;
		//[[7, player], "TON_fnc_hackDetection", 2] call life_fnc_MP;

		[player, [37, unitRecoilCoefficient player]] remoteExec ["TON_fnc_wacClient", 2];
	};

	private _staminaVariables = [life_loweredSwayEnabled, life_fatigueEnabled];

	if (_staminaVariables isEqualTypeAll true) then {
		if (((life_loweredSwayEnabled) && ((getCustomAimCoef player) < 0.31)) || (!(life_loweredSwayEnabled) && ((getCustomAimCoef player) < 0.35))) then {
			//[[3, player, "No Sway Detected", str(getCustomAimCoef player)], "TON_fnc_discordEmbed", 2] call life_fnc_MP;
			//[["-SpyG-", player, (profileName), format ["Possible no-sway hack: Aim coefficient: %1", getCustomAimCoef player]], "TON_fnc_logIt", 2] call life_fnc_MP;
			//uiSleep 4;
			//[[7, player], "TON_fnc_hackDetection", 2] call life_fnc_MP;

			[player, [38, getCustomAimCoef player]] remoteExec ["TON_fnc_wacClient", 2];
		};

		if (life_fatigueEnabled && ((getAnimSpeedCoef player) > 1.15)) then {
			//[[3, player, "Speed Hack Detected", str (getAnimSpeedCoef player)], "TON_fnc_discordEmbed", 2] call life_fnc_MP;
			//[["-SpyG-", player, (profileName), format ["Possible speed hack: AnimSpeed: %1", getAnimSpeedCoef player]], "TON_fnc_logIt", 2] call life_fnc_MP;
			//uiSleep 4;
			//[[7, player], "TON_fnc_hackDetection", 2] call life_fnc_MP;

			[player, [39, getAnimSpeedCoef player]] remoteExec ["TON_fnc_wacClient", 2];
		};
	} else {
		private _variableNames = ["life_loweredSwayEnabled", "life_fatigueEnabled"];
		//[["-HACKLOG-", player, profileName, format ["has modified one or more of the variables: %1 - values: %2", _variableNames, _staminaVariables]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
		[player, [40, str _variableNames, str _staminaVariables]] remoteExec ["TON_fnc_wacClient", 2];
	};

	if (!isNil "life_atmcash" && !isNil "life_adminLevel" && !_wasMoneyDetected && {(call life_adminLevel) isEqualTo 0 && life_atmcash isEqualType 0 && {life_atmcash >= 1000000000}}) then {
		_wasMoneyDetected = true;

		[["-MONEYWARNING-", player, profileName, format ["has $%1 in their bank. Civ time: %2 minutes | Bank: $%3 | Cash: $%4 | Position: %5 | Experience: %6.", [life_atmcash] call life_fnc_numberText, A_stats_civTime, [life_atmCash] call life_fnc_numberText, [life_cash] call life_fnc_numberText, getPosATL player, [life_side_exp] call life_fnc_numberText]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
	};

	private _currentTypeVehicle = call {
		if ((vehicle player) isKindOf "CAManBase") exitWith {0};
		if ((vehicle player) isKindOf "Air") exitWith {2};
		if (true) exitWith {1};
	};

	if(_currentTypeVehicle > _teleportTypeVeh) then {_teleportTypeVeh = _currentTypeVehicle;};

	// Teleport
	private _teleportDistance = [12, 135, 370] select _teleportTypeVeh;
	private _getDistance = _teleportPosOld distance2D player;
	private _currentPos = getPosATL player;
	private _passedTime = diag_tickTime - _teleportTimer;

	private _teleportDistanceMax = _teleportDistance * _passedTime * (1 + (1 / diag_fpsMin));

	if (_getDistance > _teleportDistanceMax && {(_currentPos select 2) < 20 && {playerSide isEqualTo civilian && !(call life_fnc_isDominationActive) && {isNull attachedTo (vehicle player) && {!((animationState player) in ["unconscious", "unconsciousrevivedefault", "unconsciousfaceup", "unconsciousfacedown"]) && {!(SRV_adminEvent select 0) && {((serverTime - (SRV_adminEvent select 4)) > 30)}}}}}}) then {
		if (!isNil "life_adminLevel" && {(call life_adminLevel) > 2}) exitWith {};
		if (!isNil "life_eventCoordinatorLevel" && {(call life_eventCoordinatorLevel) > 0}) exitWith {};

		private _ignore = false;
		{
			private _markerPOS = getMarkerPos _x;

			if ((_teleportPosOld distance2D _markerPOS) < 300 || (_currentPos distance2D _markerPOS) < 300) exitWith {_ignore = true};
		} forEach _teleportMarkers;

		if (_ignore) exitWith {};

		private _nearbyPlayers = (allPlayers - [player]) select {_x distance2D player < 10 && {_x getVariable ["ga_tp", false]}};
		if (_nearbyPlayers isNotEqualTo []) exitWith {};

		_teleportCount = _teleportCount + 1;

		private _vehName = ["Foot", "Car", "Air"] select _teleportTypeVeh;

		[player, [41, str _getDistance, str _passedTime, str _teleportDistanceMax, str _teleportPosOld, str _currentPos, _vehName]] remoteExec ["TON_fnc_wacClient", 2];

		// if (_teleportCount >= 5) then {
		// 	uiSleep 0.1;
		// 	["SpyGlass", false, false] execVM "\a3\functions_f\Misc\fn_endMission.sqf";
		// };
	};

	_teleportTypeVeh = _currentTypeVehicle;
	_teleportPosOld = getPosATL player;
	_teleportTimer = diag_tickTime;

	uiSleep 2;
};
