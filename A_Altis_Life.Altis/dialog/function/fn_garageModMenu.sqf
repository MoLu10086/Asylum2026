// File: fn_garageModMenu.sqf
// Description: Opens the vehicle modification menu and loads the current mods.
// Author: Jesse "tkcjesse" & WitZ
params ["_data", ["_isGang", false, [false]], ["_gangID", -1, [0]]];
_data params [
	["_classname", "", [""]],
	"_plate",
	"_color",
	"_insured",
	["_mods", [0,0,0,0,0,0,0,0,0], [[]]],
	["_vehWear", [0,0,0], [[]]],
	["_customPlate", "", [""]]
];

["ASY_garageMods"] call life_fnc_createDialog;
disableSerialization;
waitUntil {uiSleep 0.01; !isNull (findDisplay 100210)};

private _asy_display = findDisplay 100210;
private _currentMods = _asy_display displayCtrl 100151;
private _trunkCombo = _asy_display displayCtrl 100152;
private _skinCombo = _asy_display displayCtrl 100153;
private _hornCombo = _asy_display displayCtrl 100154;
private _handlingCombo = _asy_display displayCtrl 100155;
private _licensePlate = _asy_display displayCtrl 100157;
private _licenseText = _asy_display displayCtrl 100158;
private _saveButton = _asy_display displayCtrl 100160;
private _backButton = _asy_display displayCtrl 100161;
private _costText = _asy_display displayCtrl 100162;
private _nitrousCombo = _asy_display displayCtrl 100170;
private _pStorageCombo = _asy_display displayCtrl 100171;
private _hardenedLocksCombo = _asy_display displayCtrl 100172;
private _trackerCombo = _asy_display displayCtrl 100173;
private _alarmCombo = _asy_display displayCtrl 100174;
private _doorCombo = _asy_display displayCtrl 100175;
private _doorText = _asy_display displayCtrl 100176;

// In correct order
private _allComboCtrls = [_alarmCombo, _trunkCombo, _handlingCombo, _hornCombo, _nitrousCombo, _trackerCombo, _pStorageCombo, _hardenedLocksCombo, _doorCombo];
{ _x ctrlEnable false; } forEach _allComboCtrls;

_licensePlate ctrlEnable false;

if !(call life_subscribed) then {_licensePlate ctrlSetText "Asylum Plus Required"; _customPlate = "";};

_costText ctrlSetText "$0";

if (count _mods < 9) then {
	private _toAdd = 9 - (count _mods);
	for [{_x = 1}, {_x <= _toAdd}, {_x = _x + 1}] do {
		_mods pushBack 0;
	};
};

_mods params [
	"_vehAlarm",
	"_trunkMod",
	"_handlingMod",
	"_hornMod",
	"_nitrousMod",
	"_trackerMod",
	"_pStorageMod",
	"_lockpickMod",
	"_doorsMod"
];

_mods pushBack _color;
_mods pushBack _customPlate;

life_modShopVehicle = [_classname, _plate];
life_modShopIsGang = _isGang;
life_modShopGangID = _gangID;
life_modShopMods = +_mods;
life_modShopChanges = +_mods;
// life_modShopCosts = [alarm, trunk, handling, horn, plate, skin] old
// new                 [alarm, vStorage, handling, hornID, nitrous, tracker, storage, lockpickResistance, qilin doors, skin, plate]
life_modShopCosts = [0,0,0,0,0,0,0,0,0,0,0];

//_mods set [0, 1];

// Load combos
private _vehModConfig = ["getConfig", [_classname]] call life_fnc_vehicleModConfig;
{
	private _index = _forEachIndex;

	_x params ["_id", "_text", "_optionsArray"];

	if !(_optionsArray isEqualTo []) then {
		private _comboCtrl = _allComboCtrls select _index;

		{
			_x params ["_optionText", "_optionValue", "_optionPrice"];
			_comboCtrl lbAdd _optionText;
			_comboCtrl lbSetValue [_forEachIndex, _optionValue];

			if ((_mods select _index) isEqualTo _optionValue) then {
				_comboCtrl lbSetCurSel _forEachIndex;
			};
		} forEach _optionsArray;
	};
} forEach _vehModConfig;

// Load Horns
private _availableHorns = [1] call life_fnc_hornCfg;
{
	_hornCombo lbAdd format ["%1 - $%2", _x select 1, [_x select 2] call life_fnc_numberText];
	_hornCombo lbSetValue [_forEachIndex, _x select 0];
} forEach _availableHorns;

private _curHornIndex = _availableHorns findIf {(_x select 0) isEqualTo _hornMod};
if !(_curHornIndex isEqualTo -1) then {_hornCombo lbSetCurSel _curHornIndex;};

// Load Skins
private _sideFlag = switch (playerSide) do {
	case west: {"cop"};
	case independent: {"med"};
	case civilian: {"civ"};
};
private _availTextures = [];
_availTextures = ["modTextures", _classname, _sideFlag] call life_fnc_vehicleTextures;

{
	_skinCombo lbAdd (_x select 1);
	_skinCombo lbSetValue [_forEachIndex, (_x select 0)];
} forEach _availTextures;

private _curSkinIndex = _availTextures findIf {(_x select 0) isEqualTo _color};
if !(_curSkinIndex isEqualTo -1) then {_skinCombo lbSetCurSel _curSkinIndex;};

// License Plate -- body lives in fn_garageModPlate so the web UI can run the same rule.
_licensePlate ctrlAddEventHandler ["KeyUp", {
	params ["_control"];
	[ctrlText _control] call life_fnc_garageModPlate;
}];

// Alarm
_alarmCombo ctrlAddEventHandler ["LBSelChanged", { [0, _this select 0, _this select 1] call life_fnc_garageModComboChange; }];

// Trunk
_trunkCombo ctrlAddEventHandler ["LBSelChanged", { [1, _this select 0, _this select 1] call life_fnc_garageModComboChange; }];

// Handling
_handlingCombo ctrlAddEventHandler ["LBSelChanged", { [2, _this select 0, _this select 1] call life_fnc_garageModComboChange; }];

// Horn
_hornCombo ctrlAddEventHandler ["LBSelChanged", { [3, _this select 0, _this select 1] call life_fnc_garageModComboChange; }];

// Nitrous
_nitrousCombo ctrlAddEventHandler ["LBSelChanged", { [4, _this select 0, _this select 1] call life_fnc_garageModComboChange; }];

// Tracker
_trackerCombo ctrlAddEventHandler ["LBSelChanged", { [5, _this select 0, _this select 1] call life_fnc_garageModComboChange; }];

// pStorage
_pStorageCombo ctrlAddEventHandler ["LBSelChanged", { [6, _this select 0, _this select 1] call life_fnc_garageModComboChange; }];

// Hardened lockpicks
_hardenedLocksCombo ctrlAddEventHandler ["LBSelChanged", { [7, _this select 0, _this select 1] call life_fnc_garageModComboChange; }];

// Doors (qilin) / offroad armed
_doorCombo ctrlAddEventHandler ["LBSelChanged", format ["[8, _this select 0, _this select 1, '%1'] call life_fnc_garageModComboChange;", _classname]];

// Skins
_skinCombo ctrlAddEventHandler ["LBSelChanged", { [9, _this select 0, _this select 1] call life_fnc_garageModComboChange; }];

// Info panel
private _vehName = ([_classname] call life_fnc_fetchVehInfo) select 3;

private _curAlarm = switch (_vehAlarm) do {
	case 0: {"No Alarm System"};
	case 1: {"Basic Alarm"};
	default {"N/A"};
};

private _proccTruck = switch (_pStorageMod) do {
	case 0: {"No Processor"};
	case 1: {"Processor Attachment"};
	default {"N/A"};
};
private _curTrunk = switch (_trunkMod) do {
	case 0: {"Base Storage"};
	case 1: {"+50 Storage"};
	case 2: {"+75 Storage"};
	case 3: {"+100 Storage"};
	default {"N/A"};
};

private _curHandling = "";

if (_classname isKindOf "Car") then {
	_curHandling = switch (_handlingMod) do {
		case 0: {"Stock Handling"};
		case 1: {"Suspension Mod"};
		case 2: {"Brakes and Suspension"};
		case 3: {"Watertight Hull"};
		default {"N/A"};
	};
} else {
	_curHandling = switch (_handlingMod) do {
		case 0: {"Stock Handling"};
		case 1: {"Aero upgrade"};
		case 2: {"Engine tuning & Aero"};
		case 3: {"Watertight Hull"};
		default {"N/A"};
	};
};



private _curHorn = (_availableHorns param [_availableHorns findIf {(_x select 0) isEqualTo _hornMod}, "Stock Horn"]) param [1, "Stock Horn"];

private _combosHandled = false;

if (_classname isKindOf "Car" && !_combosHandled) then {
	_combosHandled = true;

	_alarmCombo ctrlEnable true;
	_hornCombo ctrlEnable true;
	_handlingCombo ctrlEnable true;
	_pStorageCombo ctrlEnable true;
	_skinCombo ctrlEnable true;
	_trunkCombo ctrlEnable true;
	_nitrousCombo ctrlEnable true;
	_trackerCombo ctrlEnable true;
	_hardenedLocksCombo ctrlEnable true;

	if (_customPlate != "") then {
		_licensePlate ctrlSetText _customPlate;
	};

	if (call life_subscribed) then {_licensePlate ctrlEnable true;};
};

if (_classname isKindOf "Helicopter" && !_combosHandled) then {
	_combosHandled = true;

	{
		private _idx = _x lbAdd "Unmodifiable";
		_x lbSetCurSel _idx;
	} forEach [_hornCombo, _nitrousCombo,_pStorageCombo];

	_skinCombo ctrlEnable true;
	_trunkCombo ctrlEnable true;
	_handlingCombo ctrlEnable true;
	//_pStorageCombo ctrlEnable true;
	_hardenedLocksCombo ctrlEnable true;
	_alarmCombo ctrlEnable true;
	_trackerCombo ctrlEnable true;
}; 

if (!_combosHandled) then {
	_combosHandled = true;

	{
		private _idx = _x lbAdd "Unmodifiable";
		_x lbSetCurSel _idx;
	} forEach [_hornCombo, _handlingCombo, _nitrousCombo];

	_skinCombo ctrlEnable true;
	_trunkCombo ctrlEnable true;
	_pStorageCombo ctrlEnable true;
	_hardenedLocksCombo ctrlEnable true;
	_alarmCombo ctrlEnable true;
	_trackerCombo ctrlEnable true;
};

if (_classname in ["O_T_LSV_02_unarmed_F", "B_T_LSV_01_unarmed_F", "B_G_Offroad_01_armed_F"]) then {
	_doorCombo ctrlEnable true;
	if (_classname isEqualTo "B_G_Offroad_01_armed_F") then {
		_doorText ctrlSetText "Gunner:";
	};
} else {
	_doorCombo ctrlShow false;
	_doorText ctrlShow false;
};

if (playerSide isEqualTo independent) then {_skinCombo ctrlEnable false; _trunkCombo ctrlEnable false;};

private _customPlate = if !(_classname isKindOf "Car") then {_plate} else {if (_customPlate isEqualTo "") then {"No Custom Plate"} else {_customPlate}};

private _currentSkin = ["colorname", _classname, _color] call life_fnc_vehicleTextures;
_currentMods ctrlSetStructuredText parseText format ["<t align='center'>%1</t><br/><br/><t size='0.85'>Storage: %2<br/>Paint: %3<br/>Horn: %4<br/>Handling: %5<br/>Alarm: %6<br/>Processor Attachment: %8<br/>Plate Text: %7</t>", _vehName, _curTrunk, if (_currentSkin isEqualTo "") then {"Default"} else {_currentSkin}, _curHorn, _curHandling, _curAlarm, if (_customPlate isEqualTo "") then {"No Cu"} else {_customPlate},_proccTruck];

_saveButton buttonSetAction "[] call life_fnc_garageBuyMods;";
