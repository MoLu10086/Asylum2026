// File: fn_garageModComboChange.sqf
// Author: WitZ
// Description: Update garage mod prices.
params [
	["_typeMod", -1, [0]],
	["_comboCtrl", controlNull],
	["_selectedIndex", -1],
	["_classname", "", [""]] // Important for qilin/offroad etc
];

if (_typeMod isEqualTo -1) exitWith {};
if (_selectedIndex isEqualTo -1) exitWith {};

//if (_typeMod isEqualTo 6) exitwith {}; // Temp disable pStorage

disableSerialization;
private _asy_display = findDisplay 100210;
private _costText = _asy_display displayCtrl 100162;

private _cost = 0;
private _setValue = 0;
private _exit = false;

if (_typeMod in [0,1,2,4,5,6,7,8]) then {
	private _vehModConfig = ["getConfig", [_classname]] call life_fnc_vehicleModConfig;
	private _modArray = _vehModConfig select _typeMod;

	_modArray params ["_id", "_text", "_optionsArray"];

	if (_selectedIndex > ((count _optionsArray) - 1)) exitWith { _exit = true; };

	private _optionsSelected = _optionsArray select _selectedIndex;
	_optionsSelected params ["_optionText", "_optionValue", "_optionPrice"];

	//private _comboData = _comboCtrl lbValue _selectedIndex;

	private _result = call {
		if ((life_modShopMods select _typeMod) isEqualTo _optionValue) exitWith {}; // Player has this currently owned.
		if (true) exitWith {_cost = _optionPrice;};
	};	

	_setValue = _optionValue;
};

if (_exit) exitWith {};

if (_typeMod isEqualTo 3) then {
	// Horns
	private _availableHorns = [1] call life_fnc_hornCfg;
	private _hornID = _comboCtrl lbValue _selectedIndex;

	if !(_hornID isEqualTo (life_modShopMods select 3)) then {
		private _index = _availableHorns findIf {(_x select 0) isEqualTo _hornID};
		private _hornCost = (_availableHorns select _index) select 2;

		_cost = _hornCost;
	} else {
		_cost = 0;
	};

	_setValue = _hornID;
};

if (_typeMod isEqualTo 9) then {
	// Skins
	private _skinID = _comboCtrl lbValue _selectedIndex;

	if !(_skinID isEqualTo (life_modShopMods select 5)) then {
		_cost = 2500;
	} else {
		_cost = 0;
	};

	_setValue = _skinID;
};

life_modShopChanges set [_typeMod, _setValue];
life_modShopCosts set [_typeMod, _cost];

private _total = 0;
{_total = _total + _x} forEach life_modShopCosts;
_costText ctrlSetText format ["$%1", [_total] call life_fnc_numberText];





switch (_typeMod) do {
	case 0: {

	};

	case 1: {
		// 1 - Trunk
		/*
		params [["_trunkComboBox", controlNull], ["_selectedIndex", -1]];
		if (isNull _trunkComboBox) exitWith {};

		disableSerialization;
		private _asy_display = ctrlParent _trunkComboBox;
		if (isNull _asy_display) exitWith {};
		private _costText = _asy_display displayCtrl 100162;

		if ((_trunkComboBox lbValue _selectedIndex) > (life_modShopMods select 1)) then {
			private _cost = switch (_trunkComboBox lbValue _selectedIndex) do {
				case 0: {0};
				case 50: {5000};
				case 75: {7500};
				case 100: {10000};
				default {2500};
			};
			life_modShopCosts set [1, _cost];
		} else {
			life_modShopCosts set [1, 0];
		};
		life_modShopChanges set [1, _trunkComboBox lbValue _selectedIndex];

		private _saveButton = _asy_display displayCtrl 100160;
		private _licensePlate = ctrlText (_asy_display displayCtrl 100157);
		if ([_licensePlate] call life_fnc_checkPlate) then {life_modShopCosts set [4, 2500]; _saveButton ctrlEnable true;} else {life_modShopCosts set [4, 0]; _saveButton ctrlEnable false;};
		if (_licensePlate isEqualTo "") then {life_modShopCosts set [4, 0]; _saveButton ctrlEnable true;};
		life_modShopChanges set [5, _licensePlate];

		private _total = 0;
		{_total = _total + _x} forEach life_modShopCosts;
		_costText ctrlSetText format ["$%1", [_total] call life_fnc_numberText];
		*/
	};

	case 2: {
		// 2 - Horn
		/*
		params [["_hornComboBox", controlNull], ["_selectedIndex", -1]];
		if (isNull _hornComboBox) exitWith {};

		disableSerialization;
		private _asy_display = ctrlParent _hornComboBox;
		if (isNull _asy_display) exitWith {};

		private _availableHorns = [1] call life_fnc_hornCfg;
		private _costText = _asy_display displayCtrl 100162;
		private _hornID = _hornComboBox lbValue _selectedIndex;

		if !(_hornID isEqualTo (life_modShopMods select 3)) then {
			private _index = _availableHorns findIf {(_x select 0) isEqualTo _hornID};
			private _cost = (_availableHorns select _index) select 2;

			life_modShopCosts set [3, _cost];
		} else {
			life_modShopCosts set [3, 0];
		};
		life_modShopChanges set [3, _hornComboBox lbValue _selectedIndex];

		private _saveButton = _asy_display displayCtrl 100160;
		private _licensePlate = ctrlText (_asy_display displayCtrl 100157);
		if ([_licensePlate] call life_fnc_checkPlate) then {life_modShopCosts set [4, 2500]; _saveButton ctrlEnable true;} else {life_modShopCosts set [4, 0]; _saveButton ctrlEnable false;};
		if (_licensePlate isEqualTo "") then {life_modShopCosts set [4, 0]; _saveButton ctrlEnable true;};
		life_modShopChanges set [5, _licensePlate];

		private _total = 0;
		{_total = _total + _x} forEach life_modShopCosts;
		_costText ctrlSetText format ["$%1", [_total] call life_fnc_numberText];
		*/
	};


	case 3: {
		// 3 - Handling
		/*
		params [["_handlingComboBox", controlNull], ["_selectedIndex", -1]];
		if (isNull _handlingComboBox) exitWith {};

		disableSerialization;
		private _asy_display = ctrlParent _handlingComboBox;
		if (isNull _asy_display) exitWith {};
		private _costText = _asy_display displayCtrl 100162;

		if !((_handlingComboBox lbValue _selectedIndex) isEqualTo (life_modShopMods select 2)) then {
			private _cost = switch (_handlingComboBox lbValue _selectedIndex) do {
				case 0: {0};
				case 1: {3500};
				case 2: {7500};
				default {1500};
			};
			life_modShopCosts set [2, _cost];
		} else {
			life_modShopCosts set [2, 0];
		};
		life_modShopChanges set [2, _handlingComboBox lbValue _selectedIndex];

		private _saveButton = _asy_display displayCtrl 100160;
		private _licensePlate = ctrlText (_asy_display displayCtrl 100157);
		if ([_licensePlate] call life_fnc_checkPlate) then {life_modShopCosts set [4, 2500]; _saveButton ctrlEnable true;} else {life_modShopCosts set [4, 0]; _saveButton ctrlEnable false;};
		if (_licensePlate isEqualTo "") then {life_modShopCosts set [4, 0]; _saveButton ctrlEnable true;};
		life_modShopChanges set [5, _licensePlate];

		private _total = 0;
		{_total = _total + _x} forEach life_modShopCosts;
		_costText ctrlSetText format ["$%1", [_total] call life_fnc_numberText];
		*/
	};


	case 4: {
		// 4 - Alarm
		/*
		params [["_alarmComboBox", controlNull], ["_selectedIndex", -1]];
		if (isNull _alarmComboBox) exitWith {};

		disableSerialization;
		private _asy_display = ctrlParent _alarmComboBox;
		if (isNull _asy_display) exitWith {};
		private _costText = _asy_display displayCtrl 100162;

		if !((_alarmComboBox lbValue _selectedIndex) isEqualTo (life_modShopMods select 0)) then {
			private _cost = switch (_alarmComboBox lbValue _selectedIndex) do {
				case 0: {0};
				case 1: {500};
				default {250};
			};
			life_modShopCosts set [0, _cost];
		} else {
			life_modShopCosts set [0, 0];
		};
		life_modShopChanges set [0, _alarmComboBox lbValue _selectedIndex];

		private _saveButton = _asy_display displayCtrl 100160;
		private _licensePlate = ctrlText (_asy_display displayCtrl 100157);
		if ([_licensePlate] call life_fnc_checkPlate) then {life_modShopCosts set [4, 2500]; _saveButton ctrlEnable true;} else {life_modShopCosts set [4, 0]; _saveButton ctrlEnable false;};
		if (_licensePlate isEqualTo "") then {life_modShopCosts set [4, 0]; _saveButton ctrlEnable true;};
		life_modShopChanges set [5, _licensePlate];

		private _total = 0;
		{_total = _total + _x} forEach life_modShopCosts;
		_costText ctrlSetText format ["$%1", [_total] call life_fnc_numberText];
		*/
	};


	case 5: {
		// 5 - Skin
		/*
		params [["_skinComboBox", controlNull], ["_selectedIndex", -1]];
		if (isNull _skinComboBox) exitWith {};

		disableSerialization;
		private _asy_display = ctrlParent _skinComboBox;
		if (isNull _asy_display) exitWith {};
		private _costText = _asy_display displayCtrl 100162;

		if !((_skinComboBox lbValue _selectedIndex) isEqualTo (life_modShopMods select 5)) then {
			life_modShopCosts set [5, 2500];
		} else {
			life_modShopCosts set [5, 0];
		};
		life_modShopChanges set [4, _skinComboBox lbValue _selectedIndex];

		private _saveButton = _asy_display displayCtrl 100160;
		private _licensePlate = ctrlText (_asy_display displayCtrl 100157);
		if ([_licensePlate] call life_fnc_checkPlate) then {life_modShopCosts set [4, 2500]; _saveButton ctrlEnable true;} else {life_modShopCosts set [4, 0]; _saveButton ctrlEnable false;};
		if (_licensePlate isEqualTo "") then {life_modShopCosts set [4, 0]; _saveButton ctrlEnable true;};
		life_modShopChanges set [5, _licensePlate];

		private _total = 0;
		{_total = _total + _x} forEach life_modShopCosts;
		_costText ctrlSetText format ["$%1", [_total] call life_fnc_numberText];
		*/
	};


	case 6: {

	};


	case 7: {

	};

	default {};	
};