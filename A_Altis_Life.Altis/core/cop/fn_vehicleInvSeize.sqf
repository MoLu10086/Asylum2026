// File: fn_vehicleInvSeize.sqf
// Author: Tonic
// Description: Searches the vehicle for illegal items.

if ([] call life_fnc_checkIntegrity) exitWith {};

params [
	["_civVehicle", objNull, [objNull]]
];

if (isNull _civVehicle) exitWith {};
if !(alive _civVehicle) exitWith {};
private _isTent = if (typeOf _civVehicle in ["Land_TentA_F", "Land_TentDome_F", "B_CargoNet_01_ammo_F", "Land_Pod_Heli_Transport_04_covered_black_F"]) then [{true}, {false}];
private _vehText = if !(_isTent) then [{"vehicle"}, {"container"}];
if !(_civVehicle isKindOf "Air" || _civVehicle isKindOf "Ship" || _civVehicle isKindOf "LandVehicle" || _isTent) exitWith {};
if ((_civVehicle getVariable ["ga_lockdownLoot", false]) && ((SRV_lockdown select 3) > serverTime - 600)) exitWith {
	[format ["Our techs are working to disable the rebel-locking virus. Try in another %1 minutes. Check back frequently!", ceil ((((SRV_lockdown select 3) + 600) - serverTime) / 60)], "basic"] spawn life_fnc_handleMessage;
};

if ((_civVehicle getVariable ["ga_disableVehicle", false]) && (SRV_disableVehicle)) exitWith {
 ["This has not been secured yet, wait until you have control of the area", "basic"] spawn life_fnc_handleMessage;
};

private _civVehicleSide = _civVehicle getVariable ["ga_side", ""];
if (_civVehicleSide isEqualTo "cop") exitWith {["You cannot seize the trunk of a police vehicle! Take this vehicle back to an HQ to seize items into evidence!", "basic"] spawn life_fnc_handleMessage;};

// Phys inv in use
private _usedBy = _civVehicle getVariable ["ga_veh_in_use", objNull];
if (_usedBy isNotEqualTo objNull) exitWith {["This vehicle's trunk is in use!", "basic"] spawn life_fnc_handleMessage;};

// Virtual inv in use
private _activeTrunk = _civVehicle getVariable ["ga_activeTrunk", objNull];
if (_activeTrunk isNotEqualTo objNull) exitWith {["This vehicle's trunk is in use!", "basic"] spawn life_fnc_handleMessage;};

private _allPhyItems = [getWeaponCargo _civVehicle, getItemCargo _civVehicle, getBackpackCargo _civVehicle, getMagazineCargo _civVehicle] select {_x isNotEqualTo [[], []]};
private _allVirItems = _civVehicle getVariable ["ga_vinv", [[],0]];

private _weapons = weaponCargo _civVehicle;
private _magazines = magazineCargo _civVehicle;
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
} forEach weaponsItemsCargo _civVehicle;

private _bpWeps = [];

{
	_bpWeps = _bpWeps +  (WeaponsItemsCargo _x);
} forEach (everyBackpack _civVehicle);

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
} forEach (everyBackpack _civVehicle);

private _clothes = [];
{
	if (getNumber (missionConfigFile >> "CfgWeights" >> _x select 0 >> "illegal") isEqualTo 1) then {
		_clothes pushBack (_x select 0);
	};
} forEach (everyContainer _civVehicle);

private _nearVehicles = nearestObjects [_civVehicle, ["Car","Air","Ship"], 30];
private _copVehicle = _nearVehicles param [_nearVehicles findIf {_x getVariable ["ga_side", ""] isEqualTo "cop" && !(_x getVariable ["ga_mobileHeadQuartersTruckLocked", false])}, objNull];

if (isNull _copVehicle) exitWith {[format ["There aren't any nearby police vehicles to seize this %1's illegal items into!", _vehText], "basic"] spawn life_fnc_handleMessage;};
if !(alive _copVehicle) exitWith {[format ["You cannot seize items into a %1 which has been destroyed!", _vehText], "basic"] spawn life_fnc_handleMessage;};

// Exit check
if (_civVehicle getVariable ["ga_seizing", false]) exitWith {[format ["This %1 inventory is already being seized!", _vehText], "basic"] spawn life_fnc_handleMessage;};
_civVehicle setVariable ["ga_seizing", true, true];

// Get the virtual
(_civVehicle getVariable ["ga_vinv", [[], 0]]) params ["_civItems", "_civWeight"];
(_copVehicle getVariable ["ga_vinv", [[], 0]]) params ["_copItems", "_copWeight"];

private _seizeValue = 0;
private _illegalItems = ["getIllegalItems"] call life_fnc_virtItemCfg;
private _illegalExempt = if (SRV_governorData param [3, false]) then {life_governorLegalisableItems} else {[]};

private _newCivItems = +_civItems;
private _newCopItems = +_copItems;

// Handle virtual seizing
{
	_x params ["_var", "_val"];

	private _index = _illegalItems findIf {(_x select 0) isEqualTo _var};
	if (!(_index isEqualTo -1) && !(_var in _illegalExempt)) then {
		_seizeValue = _seizeValue + (_val * ((_illegalItems select _index) select 1));
		_newCivItems = _newCivItems - [_x];

		// Add item to cop vehicle
		private _copItemIndex = _newCopItems findIf {(_x select 0) isEqualTo _var};
		if (_copItemIndex isEqualTo -1) then {
			_newCopItems pushBack _x;
		} else {
			private _oldVal = (_newCopItems select _copItemIndex) select 1;
			(_newCopItems select _copItemIndex) set [1, _oldVal + _val];
		};

		// Deal with inv weights
		private _itemWeight = ["getItemWeight", _var] call life_fnc_virtItemCfg;
		_civWeight = _civWeight - (_itemWeight * _val);
		_copWeight = _copWeight + (_itemWeight * _val);
	};
} forEach _civItems;

if (_civVehicle getVariable ["ga_drugrunning", false]) then {
	_seizeValue = 10000;
	_civVehicle setVariable ["ga_drugrunning", false, true];
	_civVehicle setVariable ["ga_canSeize", true, true];
	[[player, _seizeValue], "TON_fnc_copSplit", 2] spawn life_fnc_MP;
	[floor (_seizeValue / 10)] spawn life_fnc_earnPrestige;
	[0, format ["A drug plane was searched and $%1 worth of drugs / contraband has been taken into evidence.", [_seizeValue] call life_fnc_numberText]] remoteExec ["life_fnc_broadcast", -2];
	_seizeValue = 0;
};

if (_civVehicle getVariable ["ga_bankIllegal", false]) then {
	_seizeValue = 20000;
	_civVehicle setVariable ["ga_bankIllegal", false, true];
	_civVehicle setVariable ["ga_canSeize", true, true];
	[[player, _seizeValue], "TON_fnc_copSplit", 2] spawn life_fnc_MP;
	[floor (_seizeValue / 10)] spawn life_fnc_earnPrestige;
	[0, format ["An illegal cash shipment has been seized $%1 worth of counterfeit bills have been taken into evidence.", [_seizeValue] call life_fnc_numberText]] remoteExec ["life_fnc_broadcast", -2];
	_seizeValue = 0;
};

if (_civVehicle getVariable ["ga_supplyPlane", false]) then {
	_seizeValue = _seizeValue + 10000;
	_civVehicle setVariable ["ga_supplyPlane", false, true];
	_civVehicle setVariable ["ga_canSeize", true, true];
	[[player, _seizeValue], "TON_fnc_copSplit", 2] spawn life_fnc_MP;
	[floor (_seizeValue / 10)] spawn life_fnc_earnPrestige;
	[0, format ["The Supply Plane cargo container was searched and $%1 worth of drugs / contraband has been taken into evidence.", [_seizeValue] call life_fnc_numberText]] remoteExec ["life_fnc_broadcast", -2];
	_seizeValue = 0;
};

// Init
private _isSuccess = false;

if ((_seizeValue > 0) || (count (_weapons + _magazines + _wepItems + _bpItems + _clothes) > 0)) then {

	// Create the progress bar
	disableSerialization;
	private _control_group = [] call life_fnc_createProgressBar;
	private _progressBar = _control_group controlsGroupCtrl 100;
	private _progressText = _control_group controlsGroupCtrl 200;
	life_action_in_use = true;

	// Init [out of 100]
	private _increment = 1;
	private _totalTime = 20; //Seizeing from civ vehicle to cop vehicle
	private _currentPoint = 0;
	private _loopDelay = _totalTime / floor (100 / _increment);
	private _text = "Seizing Vehicle Inventory";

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
		if ((!life_action_in_use) || (!alive player) || ((player distance _civVehicle) >= 5) || (player distance _copVehicle > 30)) exitWith {[2, format ["You failed to seize the %1 inventory.", _vehText]] call life_fnc_broadcast; false};

		// Phys inv in use
		private _usedBy = _civVehicle getVariable ["ga_veh_in_use", objNull];
		if (_usedBy isNotEqualTo objNull) exitWith {["This vehicle's trunk is in use!", "basic"] spawn life_fnc_handleMessage; false;};
		// Virtual inv in use
		private _activeTrunk = _civVehicle getVariable ["ga_activeTrunk", objNull];
		if (_activeTrunk isNotEqualTo objNull) exitWith {["This vehicle's trunk is in use!", "basic"] spawn life_fnc_handleMessage; false;};

		false;
	};

	// Update
	life_action_in_use = false;
	[] spawn life_fnc_handleAnim;

	// Close progress bar
	[_control_group] call life_fnc_deleteProgressBar;

	if (_isSuccess) then {
		{
			_copVehicle addItemCargoGlobal [_x, 1];
		} forEach (_weapons + _magazines + _wepItems + _bpItems + _clothes);
		clearWeaponCargoGlobal _civVehicle;
		clearMagazineCargoGlobal _civVehicle;
		clearItemCargoGlobal _civVehicle;
		{
			clearWeaponCargoGlobal _x;
			clearMagazineCargoGlobal _x;
			clearItemCargoGlobal _x;
		} forEach everyBackpack _civVehicle;

		if (_seizeValue > 0) then {
			_civVehicle setVariable ["ga_vinv", [_newCivItems, _civWeight], true];
			_copVehicle setVariable ["ga_vinv", [_newCopItems, _copWeight], true];

			private _rank = [west, player] call life_fnc_getRankString;

			[[0, format ["A %1 was searched by %2%3 and $%4 worth of drugs / contraband were taken into police custody.", getText (configFile >> "CfgVehicles" >> typeOf _civVehicle >> "displayName"), _rank, profileName, [_seizeValue] call life_fnc_numberText]],"life_fnc_broadcast",-2,false,false] spawn life_fnc_MP;

			// Add vehicle mass if gold & disable slingloading if oil/gold.
			[_copVehicle] call TON_fnc_slingAndMass;
			[_civVehicle] call TON_fnc_slingAndMass;

			if (_seizeValue >= 5000) then {
				_civVehicle setVariable ["ga_canSeize", true, true];
			};
		};

		titleText [format ["The illegal items from this %1 have been seized into the nearest police vehicle. The items can be placed into evidence from any Police HQ.", _vehText],"PLAIN DOWN"];

		[["-SEIZE-", player, (profileName), format ["seized $%1 worth of drugs / contraband from a %2, POS: %3. All Virtual items: %4, All Physical items: %5", [_seizeValue] call life_fnc_numberText, (getText (configFile >> "CfgVehicles" >> (typeOf _civVehicle) >> "displayName")), (getPosATL _civVehicle), _allVirItems, _allPhyItems]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
	};
} else {
	[format ["Nothing illegal to seize in this %1.", _vehText], "basic"] spawn life_fnc_handleMessage;
};

_civVehicle setVariable ["ga_seizing", nil, true];
