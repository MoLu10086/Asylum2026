// File: fn_harvester.sqf
// Author: Fitz
// Description: Augmented gathering of trees
params [
	["_vehicle", objNull, [objNull]]
];
if(isEngineOn _vehicle) exitWith {["The vehicle must be turned off to power the saws.", "basic"] spawn life_fnc_handleMessage;};
if ((fuel _vehicle) isEqualTo 0) exitWith {["The vehicle is out of fuel.", "basic"] spawn life_fnc_handleMessage;};
if !(objNull isEqualTo (_vehicle getVariable ["ga_mining", objNull])) exitWith {["This vehicle is already hammering", "basic"] spawn life_fnc_handleMessage;};
if (life_gatheringDevice) exitWith {["You can only operate one gathering device at a time.","basic"] spawn life_fnc_handleMessage;};
if (((_vehicle distance (getMarkerPos "city")) < 1000) || ((_vehicle distance (getMarkerPos "civ_spawn_3")) < 500) || ((_vehicle distance (getMarkerPos "civ_spawn_4")) < 500) || ((_vehicle distance (getMarkerPos "civ_spawn_2")) < 500) || ((_vehicle distance (getMarkerPos "donor_town")) < 500)) exitWith { ["You cannot cut down a tree within city limits.", "basic"] spawn life_fnc_handleMessage; };


private _timeDelay = 6;

life_gatheringDevice = true;
_vehicle setVariable ["ga_mining", player, true];
private _dbInfo = _vehicle getVariable ["ga_dbInfo", []];
private _time = 0;
private _maxWeight = _vehicle getVariable ["ga_vcap", 900];
private _sum = 0;
private _gathered = [];
private _index = 0;
private _itemWeight = 0;
private _totalGathered = 0;
private _gathered = [];
private _fuelCounter = 0;
private _fuelDrain = 0.01;
private _fuelWarning = false;
private _trees = [];

{
	if (str _x  find " t_" > -1) then { 
		_trees pushBack _x ;
	};
} forEach nearestTerrainObjects [_vehicle, [], 25];

for "_x" from 0 to (count _trees) -1 do {
	//Exit Checks
	if (player distance _vehicle > 10) exitWith {["You must stay near the vehicle.", "basic"] spawn life_fnc_handleMessage;};
	if (isEngineOn _vehicle) exitWith {titleText ["You cannot turn the vehicle on when chopping", "PLAIN DOWN"];};
	if !(player isEqualTo (_vehicle getVariable ["ga_mining", objNull])) exitWith {["You can only have one device running at a time.", "basic"] spawn life_fnc_handleMessage;};
	titleText ["Searching for trees","PLAIN DOWN"];
	uiSleep 3;
	if (_trees isEqualTo []) exitWith {
	  titleText ["Dumbass do you know what a tree looks like?","PLAIN DOWN"], life_gatheringDevice =false;
	};
	_vehicle setVariable ["ga_mining", player, true];
	private _toSend = (allPlayers - [allDeadMen]) select {(_x distance player) <= 2000};
	[[_vehicle], "life_fnc_soundDevice", _toSend, false, false] spawn life_fnc_mp;

	//Tree Typing
	private _tree = _trees select 0;
	private _treeType = ((getModelInfo _tree) select 0);
	private _pile = switch (_treeType) do {
		case ("t_pinuss1s_f.p3d"): {"timber"};
		case ("t_pinuss2s_f.p3d"): {"timber"};
		case ("t_pinuss2s_b_f.p3d"): {"timber"};
		case ("t_pinusp3s_f.p3d"): {"timberh"};
		case ("t_ficusb1s_f.p3d"): {"timber"};
		case ("t_broussonetiap1s_f.p3d"): {"timber"};
		case ("t_oleae1s_f.p3d"): {"timberl"};
		case ("t_oleae2s_f.p3d"): {"timberl"};
		case ("t_ficusb2s_f.p3d"): {"timber"};
		case ("t_fraxinusav2s_f.p3d"): {"timberh"};
		case ("t_phoenixc1s_f.p3d"): {"timberh"};
		case ("t_phoenixc3s_f.p3d"): {"timberh"};
		case ("t_quercusir2s_f.p3d"): {"timberh"};
		case ("t_populusn3s_f.p3d"): {"timberh"};
		case ("t_poplar2f_dead_f.p3d"): {"timberh"};
		default {"timber"};
	};

	//Figure Tree position
	private _pos3D = getPos _tree;
	private _pos2D = [_pos3D select 0, _pos3D select 1, 0];
	private _height = _pos2D distance _pos3D;
	private _amount = round (_height / 3);
	if (_amount > 4) then { _amount = 4 };

	//Kill the Trees
	private _asy_dmg = _tree;
	if !(alive _tree) exitWith {};
	_asy_dmg setDamage 1;
	private _pileSize = _amount * 4;

	titleText [format ["The truck chopped %1 %2 from a %3m tall tree.", _pileSize, (["getName", _pile] call life_fnc_virtItemCfg), round(_height * 100) / 100],"PLAIN DOWN"];

	uiSleep 3;

	//Handle Inventory
	private _vehInv = _vehicle getVariable ["ga_vinv", [[], 0]];
	_vehInv params ["_items", "_weight"];
	_sum = [_pile, _pileSize, _weight, _maxWeight] call life_fnc_calWeightDiff;
	if (_sum < 1) exitWith {titleText ["The vehicle is full", "PLAIN DOWN"];};
	_itemWeight = ((["getItemWeight", _pile] call life_fnc_virtItemCfg) * _sum);
	_index = _items findIf {(_x select 0) isEqualTo _pile};
	if (_index isEqualTo -1) then {
		_items pushBack [_pile, _sum];
	} else {
		private _oldVal = (_items select _index) select 1;
		(_items select _index) set [1, _oldVal + _sum];
	};
	[_pile, _sum] call life_fnc_statArrUpdate;
	_totalGathered = _totalGathered + _sum;
	_vehicle setVariable ["ga_vinv", [_items, _weight + _itemWeight], true];

	// Track the gathered items.
	private _index = _gathered findIf {(_x select 0) isEqualTo _pile};
	if (_index isEqualTo -1) then {
		_gathered pushBack [_pile, _sum];
	} else {
		private _currentAmount = (_gathered select _index) select 1;
		(_gathered select _index) set [1, _currentAmount + _sum];
	};

	_sum = [_pile, _pileSize, _weight + _itemWeight, _maxWeight] call life_fnc_calWeightDiff;
	if (_sum < 1) exitWith {titleText ["The vehicle is full.", "PLAIN DOWN"];};

	uiSleep 3;

	//Handle Fuel Reductions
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
	_trees deleteAt 0
};

uiSleep 1.5;

titleText ["There are no more trees in the area to chop, move the truck to a location with more trees","PLAIN DOWN"];

life_gatheringDevice = false;

if ((_totalGathered isNotEqualTo 0) && (_dbInfo isNotEqualTo [])) then {
	_dbInfo params ["_ownerPID", "_plate"];
	_keychainUIDs = (_vehicle getVariable ["ga_vehOwners", []]);

	{ _gathered set [_forEachIndex, [["getName", _x select 0] call life_fnc_virtItemCfg, _x select 1]]; } forEach _gathered;

	[["-GATHERDEVICE-", player, profileName, format ["gathered a total of %1 items: %2 with a harvester device at position %3. Plate: %4. OwnerUID: %5. Keychain: %6", _totalGathered, _gathered, getPosATL player, _plate, _ownerPID, _keychainUIDs]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
};

if !(player isEqualTo (_vehicle getVariable ["ga_mining", objNull])) exitWith {};
_vehicle setVariable ["ga_mining", objNull, true];

//[["-GATHERDEVICE-", player, profileName, format ["gathered a total of %1 items: %2 with a woodtruck at position %3. Plate: %4. OwnerUID: %5. Keychain: %6", _totalGathered, _gathered, getPosATL player, _plate, _ownerPID, _keychainUIDs]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
