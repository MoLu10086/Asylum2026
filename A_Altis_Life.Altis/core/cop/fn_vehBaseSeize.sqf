// File: fn_vehBaseSeize.sqf
// Author: Gnashes
// Description: Searches the vehicle for illegal items, deletes them, and pays the police.

params [
	["_vehicle", objNull, [objNull]]
];

if (isNull _vehicle) exitWith {};
if !(alive _vehicle) exitWith {["Couldn't search the vehicle.", "basic"] spawn life_fnc_handleMessage;};
if (_vehicle getVariable ["ga_seizing", false]) exitWith {["This vehicle inventory is already being seized!", "basic"] spawn life_fnc_handleMessage;};

// Phys inv in use
private _usedBy = _vehicle getVariable ["ga_veh_in_use", objNull];
if (_usedBy isNotEqualTo objNull) exitWith {["This vehicle's trunk is in use!", "basic"] spawn life_fnc_handleMessage;};

// Virtual inv in use
private _activeTrunk = _vehicle getVariable ["ga_activeTrunk", objNull];
if (_activeTrunk isNotEqualTo objNull) exitWith {["This vehicle's trunk is in use!", "basic"] spawn life_fnc_handleMessage;};


private _isTent = if (typeOf _vehicle in ["Land_TentA_F", "Land_TentDome_F", "B_CargoNet_01_ammo_F", "B_CargoNet_01_ammo_F"]) then [{true}, {false}];
if !(_vehicle isKindOf "Air" || _vehicle isKindOf "Ship" || _vehicle isKindOf "LandVehicle" || _isTent) exitWith {};
private _vehText = if !(_isTent) then [{"vehicle"}, {"container"}];

_vehicle setVariable ["ga_seizing", true, true];

private _allPhyItems = [getWeaponCargo _vehicle, getItemCargo _vehicle, getBackpackCargo _vehicle, getMagazineCargo _vehicle] select {_x isNotEqualTo [[], []]};
private _allVirItems = _vehicle getVariable ["ga_vinv", [[],0]];

(_vehicle getVariable ["ga_vinv", [[], 0]]) params ["_items", "_weight"];
private _illegalValue = 0;
private _illegalItems = ["getIllegalItems"] call life_fnc_virtItemCfg;
private _idx = -1;
private _seizedVirt = [];

{
	_x params ["_var", "_val"];
	_idx = _illegalItems findIf {_x select 0 == _var};
	if !(_idx isEqualTo -1) then {
		_seizedVirt pushBack _x;
		_illegalValue = _illegalValue + (_val * ((_illegalItems select _idx) select 1));
		_items = _items - [_x];
		_weight = _weight - (_val * (["getItemWeight", _var] call life_fnc_virtItemCfg));
	};
} forEach _items;

private _multiplier = 1.3;

_illegalValue = _illegalValue * _multiplier;

private _weapons = weaponCargo _vehicle;
private _magazines = magazineCargo _vehicle;
private _wepItems = [];
{
	for "_i" from 1 to 3 do {
		if ((_x select _i) != "") then {
			_wepItems = _wepItems + [_x select _i]
		};
	};

	if ((_x select 4 select 0) != "") then {
		_wepItems = _wepItems + [_x select 4 select 0];
	};
} forEach weaponsItemsCargo _vehicle;

private _bpWeps = [];

{
	_bpWeps = _bpWeps +  (WeaponsItemsCargo _x);
} forEach (everyBackpack _vehicle);

private _bpItems = [];
{
	for "_i" from 0 to 3 do {
		if ((_x select _i) != "") then {
			_bpItems = _bpItems + [_x select _i]
		};
	};

	if ((_x select 4 select 0) != "") then {
		_bpItems = _bpItems + [_x select 4 select 0];
	};
} forEach _bpWeps;

{
	_bpItems = _bpItems + (magazineCargo _x);
	_bpItems = _bpItems + (itemCargo _x);
} forEach (everyBackpack _vehicle);

private _clothes = [];
{
	if (getNumber (missionConfigFile >> "CfgWeights" >> _x select 0 >> "illegal") isEqualTo 1) then {
		_clothes pushBack (_x select 0);
	};
} forEach (everyContainer _vehicle);

// Init
private _isSuccess = false;

if ((_illegalValue > 0) || (count (_weapons + _magazines + _wepItems + _bpItems + _clothes) > 0)) then {

	// Create the progress bar
	disableSerialization;
	private _control_group = [] call life_fnc_createProgressBar;
	private _progressBar = _control_group controlsGroupCtrl 100;
	private _progressText = _control_group controlsGroupCtrl 200;
	life_action_in_use = true;

	// Init [out of 100]
	private _increment = 1;
	private _totalTime = 20;
	private _currentPoint = 0;
	private _loopDelay = _totalTime / floor (100 / _increment);
	private _text = format ["Seizing %1 Inventory", _vehText];

	// Start progress bar
	private _startCount = 0;
	_progressBar progressSetPosition _startCount;
	_progressText ctrlSetText format ["%1 (%2%3)", _text, _startCount, "%"];

	// Animate action
	private _duration = 20;
	private _animation = "AinvPknlMstpSnonWnonDnon_medic_1";
	[_animation, _duration] spawn life_fnc_handleAnim;

	// Animate progress bar and return result
	_isSuccess = for "_i" from 0 to 1 step 0 do {

		// Loop delay
		uiSleep _loopDelay;

		// Error checks
		if (isNull _progressBar) exitWith {[2, format ["You failed to seize the %1 inventory.", _vehText]] call life_fnc_broadcast; false};

		// Update current position
		_currentPoint = (progressPosition _progressBar) + (_increment / 100);

		// Update progress bar
		_progressBar progressSetPosition _currentPoint;
		_progressText ctrlSetText format ["%1 (%2%3)", _text, round (_currentPoint * 100), "%"];

		// Check to exit
		if (_currentPoint >= 1) exitWith {true};
		if ((speed player) >= 2) exitWith {[2, format ["You failed to seize the %1 inventory.", _vehText]] call life_fnc_broadcast; false};
		if !((vehicle player) isEqualTo player) exitWith {[2, format ["You failed to seize the %1 inventory.", _vehText]] call life_fnc_broadcast; false};
		if (player getVariable ["ga_downed", false] || player getVariable ["ga_restrained", false]) exitWith {[2, format ["You failed to seize the %1 inventory.", _vehText]] call life_fnc_broadcast; false};
		if ((!life_action_in_use) || (!alive player) || ((player distance _vehicle) >= 5)) exitWith {[2, format ["You failed to seize the %1 inventory.", _vehText]] call life_fnc_broadcast; false};

		// Phys inv in use
		private _usedBy = _vehicle getVariable ["ga_veh_in_use", objNull];
		if (_usedBy isNotEqualTo objNull) exitWith {["This vehicle's trunk is in use!", "basic"] spawn life_fnc_handleMessage; false;};
		// Virtual inv in use
		private _activeTrunk = _vehicle getVariable ["ga_activeTrunk", objNull];
		if (_activeTrunk isNotEqualTo objNull) exitWith {["This vehicle's trunk is in use!", "basic"] spawn life_fnc_handleMessage; false;};

		false;
	};

	// Update
	life_action_in_use = false;
	[] spawn life_fnc_handleAnim;

	// Close progress bar
	[_control_group] call life_fnc_deleteProgressBar;

	if (_isSuccess) then {

		private _dice = random 100;
		private _vehicleOwners = _vehicle getVariable ["ga_vehOwners", [[getPlayerUID player, profileName]]];
		private _evidenceTruck = ((_vehicleOwners param [0, ["123", "yes"]]) param [0, "123"]) isEqualTo "000000000";

		// Add weapons and virtual to evidence lockup
		if (!_isTent && !_evidenceTruck) then {
			if (_dice > 75) then {
				[[_seizedVirt, 2], "TON_fnc_evidenceAppend", 2] spawn life_fnc_MP;
			} else {
				[[_weapons, 1], "TON_fnc_evidenceAppend", 2] spawn life_fnc_MP;
			};
		};

		clearWeaponCargoGlobal _vehicle;
		clearMagazineCargoGlobal _vehicle;
		clearItemCargoGlobal _vehicle;

		if (_illegalValue > 0) then {
			private _rank = "APD Officer ";

			[[0, format ["A %1 was searched by %2%3 and $%4 worth of drugs / contraband were seized into evidence.", (getText (configFile >> "CfgVehicles" >> (typeOf _vehicle) >> "displayName")), _rank, (profileName), [_illegalValue] call life_fnc_numberText]],"life_fnc_broadcast",-2,false,false] spawn life_fnc_MP;

			[floor (_illegalValue / 10)] spawn life_fnc_earnPrestige;
			[[player, _illegalValue], "TON_fnc_copSplit", 2] spawn life_fnc_MP;

			_vehicle setVariable ["ga_vinv", [_items, _weight], true];

			// Add vehicle mass if gold & disable slingloading if oil/gold.
			[_vehicle] call TON_fnc_slingAndMass;

			if ((_illegalValue >= 5000) && !(_vehicle getVariable ["ga_side", ""] isEqualTo "cop")) then {
				_vehicle setVariable ["ga_canSeize", true, true];
			};

			// HandleQuestActions (Search me to find all handlers)
			["action", "seizevehiclevalue", _illegalValue] call life_fnc_handleQuest;
		};

		titleText [format ["You have seized the weapons and items from this %1.", _vehText], "PLAIN DOWN"];

		[["-SEIZE-", player, (profileName), format ["seized $%1 worth of drugs / contraband from a %2, POS: %3. All Virtual items: %4, All Physical items: %5 ", [_illegalValue] call life_fnc_numberText, (getText (configFile >> "CfgVehicles" >> (typeOf _vehicle) >> "displayName")), (getPosATL _vehicle), _allVirItems, _allPhyItems]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
	};
} else {
	[format ["Nothing illegal in this %1.", _vehText], "basic"] spawn life_fnc_handleMessage;
};

_vehicle setVariable ["ga_seizing", nil, true];
