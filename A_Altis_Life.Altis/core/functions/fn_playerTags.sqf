// File: fn_playerTags.sqf
// Author: Paratus & Tonic
// Description: Adds the tags above other players heads when close and have visible range.

disableSerialization;

// Forced tag override - always shows this title and paints the name red, regardless of what they have set
private _forcedTagUID = "76561198990000027";
private _forcedTagTitle = ["KILL ME", "#FF0000"];

// Hide names checks
if (visibleMap || {!alive player} || {dialog}) exitWith {500 cutText ["","PLAIN"];};

// Normal players view
private _ui = uiNamespace getVariable ["ga_hud_nametags", displayNull];
if (isNull _ui) then {
	500 cutRsc ["ga_hud_nametags","PLAIN"];
	_ui = uiNamespace getVariable ["ga_hud_nametags", displayNull];
};

// Server 2 runs Domination as the gamemode, Server 1 runs it as a timed event confined to a polygon.
private _isDominationActive = (call life_fnc_isDominationActive) || {!isNil "SRV_dominationEvent" && {(SRV_dominationEvent select 0) && {player inPolygon life_polygonDomination}}};

// Add cursorTarget to tagged objects
if (life_targetTag) then {
	if !(isNull cursorTarget) then {
		if !(cursorTarget in life_tag_units) then {
			if ((cursorTarget isKindOf "CAManBase" && isPlayer cursorTarget) || cursorTarget isKindOf "Car" || cursorTarget isKindOf "Air" || cursorTarget isKindOf "Ship") then {
				if (_isDominationActive && {!(cursorTarget in (units group player))}) exitWith {};
				life_tag_units pushBack cursorTarget;
			};
		};
	};
};

private _eyePosVehicle = if (isNull objectParent player) then {player} else {objectParent player};

// Calculate and display needed tag info
{
	private _idc = _ui displayCtrl (78000 + _forEachIndex);
	private _targetCrew = crew _x;
	private _targetHasCrew = _targetCrew isNotEqualTo []; // (crew player) returns an array with the player - only empty vehicles should return an empty array

	private _canSeeTarget = if !(_targetHasCrew) then {false} else {
		private _targetUnit = _targetCrew select 0;
		private _nearSmoke = life_activeSmoke;

		if (_nearSmoke) then {
			// Solid geometry still blocks, but ` beats the smoke range cap the same way it beats _maxDistance below
			!(lineIntersects [eyePos _eyePosVehicle, eyePos _targetUnit, objectParent player, objectParent _targetUnit]) && {((_x distance player) <= 20) || {life_targetTag && _x isEqualTo cursorTarget}}
		} else {
			[objectParent _targetUnit, "VIEW", objectParent player] checkVisibility [eyePos _eyePosVehicle, eyePos _targetUnit] > 0.02
		};
	};

	// If you see it, tag it. Ignore the target's objectParent as well as your player's objectParent.
	if (alive _x && _targetHasCrew && _canSeeTarget) then {

		private _pos = [visiblePosition _x select 0, visiblePosition _x select 1, ((_x modelToWorld (_x selectionPosition "head")) select 2) + 0.5];
		private _sPos = worldToScreen _pos;
		private _distance = _pos distance player;
		private _maxDistance = if (goggles _x in life_masks) then { [7, 20] select _isDominationActive } else { 20 };
		private _hidden = ((goggles _x in life_masks) && (_distance > _maxDistance) && !(side _x isEqualTo independent));

		// Player is visible and within distance
		if (count _sPos > 1 && !(_x getVariable ["ga_invisOn", false]) && {(_distance <= _maxDistance) || {life_targetTag && _x isEqualTo cursorTarget}}) then {

			// Pick icon to display
			private _icon = call {

				if !(_x isKindOf "CAManBase") exitWith {
					if (_x getVariable ["ga_vehicleIconCache", ""] isEqualTo "") then {
						_x setVariable ["ga_vehicleIconCache", getText (configFile >> "CfgVehicles" >> typeOf _x >> "picture")];
					};
					format ["<img image='%1' size='1'></img>  ", _x getVariable ["ga_vehicleIconCache", ""]];
				};

				if (side _x isEqualTo independent) exitWith {
					private _iconPath = ["", "icons\med_emr.paa", "icons\med_emt.paa", "icons\med_advemt.paa", "icons\med_paramedic.paa", "icons\med_asstchief.paa", "icons\med_chief.paa"] select (_x getVariable ["ga_medLevel", 0]);
					format ["<img image='%1' size='1'></img>  ", MISSION_ROOT+_iconPath];
				};

				if ((side _x isEqualTo west) && (call life_fnc_isDominationActive)) exitWith {
					format ["<img image='%1icons\SrtIcon.paa' size='1'></img>  ", MISSION_ROOT]
				};

				// Cop icons
				if ((side _x isEqualTo west) && {_x getVariable ["ga_showrank", true]}) exitWith {
					private _iconPath = [
						"",
						"\A3\Ui_f\data\GUI\Cfg\Ranks\private_gs.paa",
						MISSION_ROOT + "icons\pfc_gs.paa",
						"\A3\Ui_f\data\GUI\Cfg\Ranks\corporal_gs.paa",
						"\A3\Ui_f\data\GUI\Cfg\Ranks\sergeant_gs.paa",
						"\A3\Ui_f\data\GUI\Cfg\Ranks\lieutenant_gs.paa",
						"\A3\Ui_f\data\GUI\Cfg\Ranks\captain_gs.paa",
						"\A3\Ui_f\data\GUI\Cfg\Ranks\colonel_gs.paa"
					] select (_x getVariable ["ga_copLevel", 0]);
					format ["<img image='%1' size='1'></img>  ", _iconPath];
				};

				// Player is red = dead
				if ((_x getVariable ["ga_aggressive", -300]) > (time - 300)) exitWith {format ["<img image='%1icons\rook.paa' size='1' shadow='0'></img>  ", MISSION_ROOT] };

				// Player is in gang war, red = dead
				if ((_x getVariable ["gang_data", [-1]] select 0) in life_gang_wars) exitWith {format ["<img image='%1icons\gangwar.paa' size='1' shadow='0'></img>  ", MISSION_ROOT] };

				if (_x getVariable ["ga_activeBounty", false]) exitWith { format ["<img image='%1icons\police.paa' size='1'></img>  ", MISSION_ROOT] };

				if ((getPlayerUID _x) isEqualTo (SRV_governorData param [0, "Nah"])) exitWith { format ["<img image='%1icons\govern.paa' color='#FF0000' size='1'></img>  ", MISSION_ROOT] };

				if ((_x getVariable ["ga_subscriber", false]) && {!(call life_fnc_isDominationActive) && (_x getVariable ["ga_ShowAsylumPlusIcon", false])}) exitWith { format ["<img image='%1icons\asylumPlus.paa' size='1'></img>  ", MISSION_ROOT] };

				//if (_x isKindOf "CAManBase" && !(isPlayer _x)) exitWith { format ["<img image='%1icons\asylumPlus.paa' size='1'></img>  ", MISSION_ROOT] };

				""
			};

			// Pick text to display
			private _text = call {

				if !(_x isKindOf "CAManBase") exitWith {
					private _text = [];
					{
						if !(_x getVariable ["ga_invisOn", false]) then {
							private _extra = if (_forEachIndex > 0) then {", "} else {""};
							private _playerName = [_x getVariable ["ga_name", [name _x]]] call life_fnc_cleanName;

							if ((goggles _x in life_masks) && {(_distance > _maxDistance)}) then {
								if ((currentWeapon player in ["Binocular", "Rangefinder"] && {cameraView == "Gunner"}) || (_x in (units group player))) then {
									_text pushBack (format ["%1%3%2", _extra, _playerName, ((group _x) getVariable ["ga_grpTag", ""])])
								} else {
									_text pushBack (format ["%1Unknown", _extra]);
								};
							} else {
								_text pushBack (format ["%1%3%2", _extra, _playerName, ((group _x) getVariable ["ga_grpTag", ""])])
							};
						};
					} forEach (crew _x);
					_text
				};

				// Hidden players
				if (_hidden) exitWith {
					if ((_x in (units group player)) || (currentWeapon player in ["Binocular", "Rangefinder"] && {cameraView == "Gunner"})) then {
						_x getVariable ["ga_name", [name _x] call life_fnc_cleanName]
					} else {
						"Unknown";
					};
				};

				// Cop ranks
				if ((side _x isEqualTo west) && {_x getVariable ["ga_showrank", true]}) exitWith {
					private _nameCache = _x getVariable ["ga_nameCache", ""];
					if (_nameCache isEqualTo "") then {
						private _prefix = if (call life_fnc_isDominationActive) then {
							"SRT Trooper"
						} else {
							private _text = "";
							if (_x getVariable ["ga_copRetiredLevel", 0] != 0) then {
								_text = switch (_x getVariable ["ga_copRetiredLevel", 0]) do {
									// case 1: {"APD Cadet "};
									// case 2: {"APD Constable "};
									// case 3: {"APD Corporal "};
									case 4: {"Retired APD Sergeant "};
									case 5: {"Retired APD Lieutenant "};
									case 6: {"Retired APD Captain "};
									// case 7: {"APD Chief of Police "};
									default {""};
								};
							} else {
								_text = switch (_x getVariable ["ga_copLevel", 0]) do {
									case 1: {"APD Cadet "};
									case 2: {"APD Constable "};
									case 3: {"APD Corporal "};
									case 4: {"APD Sergeant "};
									case 5: {"APD Lieutenant "};
									case 6: {"APD Captain "};
									case 7: {"APD Chief of Police "};
									default {""};
								};
							};

							_text
						};

						private _name = [_x getVariable ["ga_name", name _x]] call life_fnc_cleanName;
						private _tagText = format ["%1 %2", _prefix, _name];
						_x setVariable ["ga_nameCache", _tagText];
					};
					_x getVariable ["ga_nameCache", ""];
				};

				if ((side _x isEqualTo independent) && {_x getVariable ["ga_showrank", true]}) exitWith {
					private _nameCache = _x getVariable ["ga_nameCache", ""];
					if (_nameCache isEqualTo "") then {
						private _prefix = ["", "AFD EMR", "AFD EMT", "AFD Adv. EMT", "AFD Paramedic", "AFD Asst. Chief", "AFD Chief"] select (_x getVariable ["ga_medLevel", 0]);
						private _name = [_x getVariable ["ga_name", name _x]] call life_fnc_cleanName;
						private _tagText = format ["%1 %2", _prefix, _name];
						_x setVariable ["ga_nameCache", _tagText];
					};
					_x getVariable ["ga_nameCache", ""];
				};

				if ((side _x isEqualTo civilian) && {_x getVariable ["ga_passivemode", false]}) exitWith {
					private _nameCache = _x getVariable ["ga_nameCache", ""];
					if (_nameCache isEqualTo "") then {
						private _prefix = if (_x getVariable ["ga_tutorialEnabled", false]) then {"[TUTORIAL MODE]"} else {"[PASSIVE MODE]"};
						private _name = [_x getVariable ["ga_name", name _x]] call life_fnc_cleanName;
						private _tagText = format ["%1 %2", _prefix, _name];
						_x setVariable ["ga_nameCache", _tagText];
					};
					_x getVariable ["ga_nameCache", ""];
				};

				if (local _x) then {
					_x getVariable ["ga_name", ""];
				} else {
					_x getVariable ["ga_name", [name _x] call life_fnc_cleanName];
				};
			};

			if (_text isEqualTo []) then {_icon = "";};

			// Players not hidden
			if ((_x isKindOf "CAManBase") && (isPlayer _x) && {!(_hidden)}) then {
				if (_x getVariable ["ga_prefix",""] isNotEqualTo "" && life_showTitle) then {
					_text = format [_x getVariable ["ga_prefix", ""], _text];
				};

				private _title = if ((getPlayerUID _x) isEqualTo _forcedTagUID) then {
					_forcedTagTitle
				} else {
					["", _x getVariable ["ga_title", ["", "#B6B6B6"]]] select life_showTitle
				};

				if (((_x distance player) < 25) || ((currentWeapon player in ["Binocular", "Rangefinder"]) && {cameraView == "Gunner"})) then {
					// Display gang group text under name
					if !(((group _x) getVariable ["gang_name", ""]) isEqualTo "") then {
						private _groupName = ((group _x) getVariable ["gang_name", ""]);
						_text = format ["%1<br/><t size='0.8' align='center' color='#B6B6B6'>%2</t>", _text, _groupName];
					} else {
						private _index = [group _x, randomized_life_group_list] call life_fnc_index;
						private _groupName = (randomized_life_group_list param [_index, ""]) param [0, ""];
						if !(_groupName isEqualTo "") exitWith {
							_text = format ["%1<br/><t size='0.8' align='center' color='#B6B6B6'>%2</t>", _text, _groupName];
						};
					};
					// Add title - just empty string if toggled off
					_text = _text + format ["<br/><t align='center' color='%2' size='0.7'>%1</t>", _title param [0, ""], _title param [1, "#B6B6B6"]];
				};
			};

			// NPC
			if (_x isKindOf "CAManBase" && !(isPlayer _x)) then {
				private _title = _x getVariable ["ga_title", []];

				if (_title isNotEqualTo []) then {
					// Add title - just empty string if toggled off
					_text = _text + format ["<br/><t align='center' color='%2' size='0.7'>%1</t>", _title param [0, ""], _title param [1, "#04D194"]];
				};
			};

			// Pick color for text
			private _color = call {

				if !(_x isKindOf "CAManBase") exitWith {
					(crew _x) apply {
						call {

							// Forced red name
							if ((getPlayerUID _x) isEqualTo _forcedTagUID) exitWith {"FF0000"};

							// Same group
							if (_x in (units group player) && {playerSide isEqualTo civilian}) exitWith {"00FF00"};

							if (call life_fnc_isDominationActive) exitWith {"FF0000"};

							// Player is red = dead
							if ((_x getVariable ["ga_aggressive", -300]) > (time - 300)) exitWith {"FF0000"};

							// Player is in gang war, red = dead
							if ((_x getVariable ["gang_data", [-1]] select 0) in life_gang_wars) exitWith {"FF0000"};

							// Default
							"FFFFFF"
						};
					};
				};

				// Forced red name
				if ((getPlayerUID _x) isEqualTo _forcedTagUID) exitWith {"FF0000"};

				// Passive mode
				if (_x getVariable ["ga_passivemode", false]) exitWith {"353635"};

				// Player is in group, green
				if (_x in (units group player) && {playerSide isEqualTo civilian}) exitWith {"00FF00"};

				// Player default, white
				if (!isPlayer _x && {_x isKindOf "CAManBase"}) exitWith {"CCCCCC"};

				// Player is red = dead
				if ((_x getVariable ["ga_aggressive", -300]) > (time - 300)) exitWith {"FF0000"};

				// Player is in gang war, red = dead
				if ((_x isKindOf "CAManBase") && {(_x getVariable ["gang_data", [-1]] select 0) in life_gang_wars}) exitWith {"FF0000"};

				// Player is police and not UC
				if (side _x isEqualTo west && _x getVariable ["ga_showrank", false]) exitWith {"1bc6fa"};

				// Player is medic
				if (side _x isEqualTo independent) exitWith {"aafa93"};

				if (_x isKindOf "CAManBase" && !(isPlayer _x)) exitWith {"04D194"};

				// if player titles are disabled
				if ((isPlayer _x && {_x isKindOf "CAManBase"}) && (!life_showTitle)) exitWith {"CCCCCC"};

				[_x getVariable ["ga_prefix", ""]] call life_fnc_getTitleColor;
			};

			private _nameTag = call {
				if !(_x isKindOf "CAManBase") exitWith {
					private _xNameTag = format ["<t align='center'>%1", _icon];
					{
						_xNameTag = _xNameTag + format ["<t color='#%2'>%1</t>", _x , _color select _forEachIndex];
					} forEach _text;
					format ["%1</t>", _xNameTag];
				};

				format ["<t align='center'>%3<t color='#%2'>%1</t></t>", _text, _color, _icon]
			};

			_idc ctrlSetStructuredText parseText _nameTag;
			_idc ctrlSetPosition [(_sPos select 0) - 0.27, _sPos select 1];
			_idc ctrlSetScale 0.9;
			_idc ctrlSetFade 0;
			_idc ctrlCommit 0;
			_idc ctrlShow true;
		} else {
			_idc ctrlShow false;
		};
	} else {
		_idc ctrlShow false;
	};
} forEach life_tag_units;

// Cache for players already seen
if (count life_tag_cache > count life_tag_units) then {
	for "_i" from (count life_tag_units) to (count life_tag_cache) - 1 do {
		private _idc = _ui displayCtrl (78000 + _i);
		_idc ctrlShow false;
	};
};
