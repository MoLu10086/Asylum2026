#include "..\..\macro.h"
params [
		["_vehicle", objNull, [objNull]]
];

private _resourceZones = ["pan_1", "pan_2"];
private _dbInfo = _vehicle getVariable ["ga_dbInfo", []];
private _zone = _resourceZones param [_resourceZones findIf {(player distance (getMarkerPos _x) < 100)}, ""];

life_action_in_use = true;
if (_zone find "pan" isEqualTo -1) exitWith { ["You are not near a gold panning site", "basic"] spawn life_fnc_handleMessage; life_action_in_use = false; };

private _waterpan = ["doubloon", "silverpiece", "goldnugget", "diamondf", "rock", "ruby", "pearl", "saltwater","oilp","lockpick","ziptie","cocainep","tbacon","redgull"];
private _panweights = [0.15, 0.30, 0.000005, 0.05, 0.1, 0.06, 0.06, 0.07,.06,.05,.02,.02,.01,.01];
private _randomGatherMax = 10;

life_action_in_use = false;

if(isEngineOn _vehicle) exitWith {["The vehicle must be turned off to power the pump.", "basic"] spawn life_fnc_handleMessage;};
if ((fuel _vehicle) isEqualTo 0) exitWith {["The vehicle is out of fuel.", "basic"] spawn life_fnc_handleMessage;};
if !(objNull isEqualTo (_vehicle getVariable ["ga_mining", objNull])) exitWith {["This vehicle is already pumping", "basic"] spawn life_fnc_handleMessage;};
if (life_gatheringDevice) exitWith {["You can only operate one gathering device at a time.","basic"] spawn life_fnc_handleMessage;};
life_gatheringDevice = true;

uiSleep (random 1);
_vehicle setVariable ["ga_mining", player, true];

private _toSend = (allPlayers - [allDeadMen]) select {(_x distance player) <= 2000};
[[_vehicle], "life_fnc_soundDevice", _toSend, false, false] spawn life_fnc_mp;

private _timeDelay = 3.0;

private _time = 0;
private _maxWeight = _vehicle getVariable ["ga_vcap", 900];
private _sum = 0;
private _index = 0;
private _itemWeight = 0;
private _amountPerCycle = 0;
private _totalGathered = 0;
private _gathered = [];
private _fuelCounter = 0;
private _fuelDrain = 0.01;
private _fuelWarning = false;

for "_i" from 0 to 1 step 0 do {
	// Basic checks
	if (!alive _vehicle || isNull _vehicle) exitWith {};
	if (player distance _vehicle > 10) exitWith {["You must stay near the vehicle.","basic"] spawn life_fnc_handleMessage;};
	if (isEngineOn _vehicle) exitWith {titleText ["The vehicle must be turned off to power the goldpan pump.","PLAIN DOWN"];};
	if (surfaceIsWater (getPosATL _vehicle)) exitWith {["The truck must be on dry land for the pump to operate.","basic"] spawn life_fnc_handleMessage;};
	if !(player isEqualTo (_vehicle getVariable ["ga_mining", objNull])) exitWith {["You can only have one device running at a time", "basic"] spawn life_fnc_handleMessage;};
	if (fuel _vehicle isEqualTo 0) exitWith {titleText["Vehicle is out of fuel.", "PLAIN DOWN"];};


	titleText ["The truck is pumping water to the filter.","PLAIN DOWN"];
	_time = time + _timeDelay;

	// Timer & recurring checks
	waitUntil {
		if (isEngineOn _vehicle) exitWith {titleText ["You cannot turn the vehicle on when pumping.", "PLAIN DOWN"]; true};
		if (player distance _vehicle > 10) exitWith {true};
		if (round(_time - time) < 1) exitWith {true};
		uiSleep 0.1;
		false;
	};

	// Actual exits for the above errors
	if (isEngineOn _vehicle) exitWith {titleText ["You cannot turn the vehicle on when pumping.", "PLAIN DOWN"];};
	if (player distance _vehicle > 10) exitWith {["You must stay near the vehicle.", "basic"] spawn life_fnc_handleMessage;};

    // Random amount of items
	_amountPerCycle = round (random _randomGatherMax);
	if (_amountPerCycle isEqualTo 0) then {_amountPerCycle = 1;};

	for "_i" from 0 to _amountPerCycle do {
		if (!alive _vehicle || isNull _vehicle) exitWith {};
		if (player distance _vehicle > 10) exitWith {};
		if (isEngineOn _vehicle) exitWith {};
		if !(player isEqualTo (_vehicle getVariable ["ga_mining", objNull])) exitWith {};
		if (fuel _vehicle isEqualTo 0) exitWith {};

		// Get random item and its weight
		private _item = _waterpan selectRandomWeighted _panweights;
		private _itemWeight = (["getItemWeight",_item] call life_fnc_virtItemCfg);
		private _vehInv = _vehicle getVariable ["ga_vinv", [[], 0]];
		_vehInv params ["_items", "_weight"];

		_itemWeight = ((["getItemWeight", _item] call life_fnc_virtItemCfg) * _sum);
		_index = _items findIf {(_x select 0) isEqualTo _item};

		if (_index isEqualTo -1) then {
			_items pushBack [_item, _sum];
		} else {
			private _oldVal = (_items select _index) select 1;
			(_items select _index) set [1, _oldVal + _sum];
		};

		_sum = [_item, 1, _weight, _maxWeight] call life_fnc_calWeightDiff;
		if (_sum < 1) exitWith {};

		titleText [format ["The truck filtered out %1 %2.", _sum, ["getName", _item] call life_fnc_virtItemCfg], "PLAIN DOWN"];

		// Track the gathered items.
		private _index = _gathered findIf {(_x select 0) isEqualTo _item};
		if (_index isEqualTo -1) then {
			_gathered pushBack [_item, _sum];
		} else {
			private _currentAmount = (_gathered select _index) select 1;
			(_gathered select _index) set [1, _currentAmount + _sum];
		};

		[_item, _sum] call life_fnc_statArrUpdate;
		_totalGathered = _totalGathered + _sum;
		_vehicle setVariable ["ga_vinv", [_items, _weight + _itemWeight], true];

		_sum = [_item, 1, _weight + _itemWeight, _maxWeight] call life_fnc_calWeightDiff;
		if (_sum < 1) exitWith {};

		uiSleep 2;
	};

	_fuelCounter = _fuelCounter + 1;

	if (fuel _vehicle isEqualTo 0) exitWith {titleText ["The vehicle is out of fuel.", "PLAIN DOWN"];};

	if (_fuelCounter >= 8 || ((fuel _vehicle) - (_fuelCounter * _fuelDrain)) <= 0) then {
		if (local _vehicle) then {
			_vehicle setFuel ((fuel _vehicle) - (_fuelCounter * _fuelDrain));
		} else {
			[[_vehicle, (fuel _vehicle) - (_fuelCounter * _fuelDrain)], "life_fnc_setFuel", _vehicle, false] spawn life_fnc_MP;
		};

		_fuelCounter = 0;
	};

	if (_sum < 1) exitWith {titleText ["The vehicle is full.", "PLAIN DOWN"];};
	if (!_fuelWarning && {fuel _vehicle < 0.12}) then {["The vehicle is on low fuel!", "basic"] spawn life_fnc_handleMessage; _fuelWarning = true;};
};

if (_fuelCounter > 0) then {
	if (local _vehicle) then {
		_vehicle setFuel ((fuel _vehicle) - (_fuelCounter * _fuelDrain));
	} else {
		[[_vehicle, (fuel _vehicle) - (_fuelCounter * _fuelDrain)], "life_fnc_setFuel", _vehicle, false] spawn life_fnc_MP;
	};
};

life_gatheringDevice = false;

if ((_totalGathered isNotEqualTo 0) && (_dbInfo isNotEqualTo [])) then {
	_dbInfo params ["_ownerPID", "_plate"];
	_keychainUIDs = (_vehicle getVariable ["ga_vehOwners", []]);

	{ _gathered set [_forEachIndex, [["getName", _x select 0] call life_fnc_virtItemCfg, _x select 1]]; } forEach _gathered;

	[["-GATHERDEVICE-", player, profileName, format ["gathered a total of %1 items: %2 with a goldpan device at position %3. Plate: %4. OwnerUID: %5. Keychain: %6", _totalGathered, _gathered, getPosATL player, _plate, _ownerPID, _keychainUIDs]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
};

if !(player isEqualTo (_vehicle getVariable ["ga_mining", objNull])) exitWith {};
_vehicle setVariable ["ga_mining", objNull, true];