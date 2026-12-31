// File: fn_adminMode.sqf

if ((call life_adminLevel) <= 1) exitWith {closeDialog 0;};
if (life_adminMode) exitWith {
	life_adminMode = false;
	player allowDamage true;
	systemChat "Admin mode: off";
	[["-ADMINACTION-", player, profileName, "disabled admin godmode."], "TON_fnc_logIt", 2] spawn life_fnc_MP;
	[] spawn{
		uiSleep (60 * 2);
		if !(life_adminMode) then {
			player setVariable ["ga_aMode", false, true];
			[["-ADMINACTION-", player, profileName, "admin godmode shutoff."], "TON_fnc_logIt", 2] spawn life_fnc_MP;
		};
	};
};

player setVariable ["ga_aMode", true, true];
player allowDamage false;
systemChat "Admin mode: on";
disableSerialization;

[["-ADMINACTION-", player, profileName, "enabled admin godmode."], "TON_fnc_logIt", 2] spawn life_fnc_MP;

life_adminMode = true;
asyv_hunger = 100;
asyv_thirst = 100;

private _asy_dmg = player;
_asy_dmg setDamage 0;

[] spawn{
	while {true} do {
		if !(life_adminMode) exitWith {};
		private _markers = [];
		private _marker = "";
		private _color = "";
		waitUntil {uiSleep 0.2; visibleMap};

		{
			_marker = createMarkerLocal [format ["%1_marker_HAX", _x], getPosATL _x];
			_marker setMarkerTypeLocal "Mil_dot";
			_marker setMarkerTextLocal format ["[DEAD] - %1 - %2m", _x getVariable ["ga_name", "Unknown"], round (player distance _x)];
			_marker setMarkerColorLocal "ColorGrey";
			_markers pushBack [_marker, _x];
		} forEach allDeadMen - [player];

		{
			_marker = createMarkerLocal [format ["%1_marker_HAX", _x], getPosATL _x];
			_marker setMarkerTypeLocal "Mil_dot";
			_marker setMarkerTextLocal format ["%1 - %2m", name _x, round (player distance _x)];
			_markers pushBack [_marker, _x];
			_color = switch (side _x) do {
				case west: {"colorBLUFOR"};
				case independent: {"ColorGreen"};
				default {"colorCivilian"};
			};
			_marker setMarkerColorLocal _color;
		} forEach playableUnits - [player];

		while {visibleMap && life_adminMode} do {
			{
				_x params ["_marker", "_unit"];
				if (!isNull _unit && !isNil "_unit") then {
					_marker setMarkerPosLocal (getPosATL _unit);
				};
			} forEach _markers;
			if !(visibleMap) exitWith {};
			uiSleep 0.02;
		};

		{
			deleteMarkerLocal (_x select 0);
		} forEach _markers;
		_markers = [];
		if !(life_adminMode) exitWith {};
	};
};

[] spawn{
	private _handleID = addMissionEventHandler ["Draw3D", {
		private _alpha = 0;
		private _pos = [0, 0, 0];
		private _damage = 0;
		private _name = "";
		private _color = [0, 0, 0, 1];

		{
			if (isPlayer _x) then {
				if !(name _x isEqualTo profileName) then {
					_color = switch (side _x) do {
						case civilian: {[0.467, 0, 1]};
						case west: {[0, 0.5, 1]};
						case independent: {[0, 0.65, 0]};
						default {[1, 1, 1]};
					};
					_alpha = switch (true) do {
						case (player distance _x < 100): {1};
						case (player distance _x < 250): {0.9};
						case (player distance _x < 500): {0.8};
						case (player distance _x < 750): {0.75};
						case (player distance _x < 1250): {0.5};
						default {0};
					};
					_color pushBack _alpha;
					_pos = visiblePosition _x;
					_pos set [2, (getPosATL _x select 2) + 2];
					_damage = damage _x;
					_name = format ["%1 (%2%3) - %4m", name _x, 100 - (ceil (_damage * 100)), "%", round (player distance _x)];
				};
			};
			drawIcon3D ["", _color, _pos, 0, -1, 0, _name, 1.5, 0.03, "PuristaMedium", "center", false];
		} forEach playableUnits;
	}];
	waitUntil {uiSleep 1; !life_adminMode};
	removeMissionEventHandler ["Draw3D", _handleID];
};
