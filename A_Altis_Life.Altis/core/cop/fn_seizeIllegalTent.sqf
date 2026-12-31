// File: fn_seizeIllegalTent.sqf
// Author: Mr. Slick
// Description: Seizes a tents illegal virtual items, and makes them go poof and pay cops

params [
	["_vehicle", objNull, [objNull]]
];

private _vehicleClassname = typeOf _vehicle;
private _vehicleDisplayName = getText (configFile >> "CfgVehicles" >> _vehicleClassname >> "displayName");

if (isNull _vehicle) exitWith {};
if !(typeOf _vehicle in ["Land_TentA_F", "Land_TentDome_F"]) exitWith {};

// Exit check
if (_vehicle getVariable ["ga_seizing", false]) exitWith {[format ["This %1 inventory is already being seized!", _vehicleDisplayName], "basic"] spawn life_fnc_handleMessage;};
_vehicle setVariable ["ga_seizing", true, true];

// Get the virtual
(_vehicle getVariable ["ga_vinv", [[], 0]]) params ["_tentItems", "_tentWeight"];

private _seizeValue = 0;
private _illegalItems = ["getIllegalItems"] call life_fnc_virtItemCfg;
private _illegalExempt = if (SRV_governorData param [3, false]) then {life_governorLegalisableItems} else {[]};

private _newTentItems = +_tentItems;

// Handle virtual seizing
{
	_x params ["_var", "_val"];

	private _index = _illegalItems findIf {(_x select 0) isEqualTo _var};
	if (!(_index isEqualTo -1) && !(_var in _illegalExempt)) then {
		_seizeValue = _seizeValue + (_val * ((_illegalItems select _index) select 1));
		_newTentItems = _newTentItems - [_x];

		// Deal with inv weights
		private _itemWeight = ["getItemWeight", _var] call life_fnc_virtItemCfg;
		_tentWeight = _tentWeight - (_itemWeight * _val);
	};
} forEach _tentItems;

// Init
private _isSuccess = false;
if (_seizeValue > 0) then {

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
	private _text = format ["Seizing %1 Inventory", _vehicleDisplayName];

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
		if (isNull _progressBar) exitWith {[2, format ["You failed to seize the %1 inventory.", _vehicleDisplayName]] call life_fnc_broadcast; false};

		// Update current position
		_currentPoint = (progressPosition _progressBar) + (_increment / 100);

		// Update progress bar
		_progressBar progressSetPosition _currentPoint;
		_progressText ctrlSetText format ["%1 (%2%3)", _text, round (_currentPoint * 100), "%"];

		// Check to exit
		if (_currentPoint >= 1) exitWith {true};
		if ((speed player) >= 2) exitWith {[2, format ["You failed to seize the %1 inventory.", _vehicleDisplayName]] call life_fnc_broadcast; false};
		if !((vehicle player) isEqualTo player) exitWith {[2, format ["You failed to seize the %1 inventory.", _vehicleDisplayName]] call life_fnc_broadcast; false};
		if (player getVariable ["ga_downed", false] || player getVariable ["ga_restrained", false]) exitWith {[2, format ["You failed to seize the %1 inventory.", _vehicleDisplayName]] call life_fnc_broadcast; false};
		if ((!life_action_in_use) || (!alive player) || ((player distance _vehicle) >= 5)) exitWith {[2, format ["You failed to seize the %1 inventory.", _vehicleDisplayName]] call life_fnc_broadcast; false};

		false;
	};

	// Update
	life_action_in_use = false;
	[] spawn life_fnc_handleAnim;

	// Close progress bar
	[_control_group] call life_fnc_deleteProgressBar;

	if (_isSuccess) then {

		if (_seizeValue > 0) then {
			_vehicle setVariable ["ga_vinv", [_newTentItems, _tentWeight], true];

			private _rank = [west, player] call life_fnc_getRankString;

			[[0, format ["A %1 was searched by %2%3 and $%4 worth of drugs / contraband were taken into police evidence.", _vehicleDisplayName, _rank, profileName, [_seizeValue] call life_fnc_numberText]],"life_fnc_broadcast",-2,false,false] spawn life_fnc_MP;
			[["-SEIZE-", player, (profileName), format ["seized $%1 worth of drugs / contraband from a %2, POS: %3", [_seizeValue] call life_fnc_numberText, _vehicleDisplayName, (getPosATL _vehicle)]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

			[floor (_seizeValue / 10)] spawn life_fnc_earnPrestige;
			[[player, _seizeValue], "TON_fnc_copSplit", 2] spawn life_fnc_MP;
		};
		titleText [format ["The illegal items from this %1 have been seized into the nearest HQ's evidence locker.", _vehicleDisplayName], "PLAIN DOWN"];
	};
} else {
	[format ["Nothing illegal to seize in this %1.", _vehicleDisplayName], "basic"] spawn life_fnc_handleMessage;
};

_vehicle setVariable ["ga_seizing", nil, true];
