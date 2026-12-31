// File: fn_vehicleGarageLBChange.sqf
// Description: Fills the garage details panel for the selected vehicle and enables the buttons it allows.
// Author: Jesse "tkcjesse" & PizzaMan
disableSerialization;
params ["_control","_index"];

private _data = parseSimpleArray (_control lbData _index);
if ((_data select 0) isEqualTo "") exitWith {};

//_temp variable info: car type, plate, color, insured, mods array, vehwear array
//"[""C_Hatchback_01_sport_F"",-1,0,[],[0,0.5,1]]"
_data params [
	"_classname",
	"_plate",
	"_color",
	"_insured",
	"_mods",
	"_vehWear",
	"_customPlate",
	"_alive"
];

life_gang_data params [
	["_myGangID", -1, [0]],
	["_myGangName", "", [""]],
	["_myGangRank", -1, [0]]
];

private _display = findDisplay 100150;
private _vehicleTitle = _display displayCtrl 100152;
private _detailsText = _display displayCtrl 100153;
private _sellButton = _display displayCtrl 100154;
private _getButton = _display displayCtrl 100155;
private _modButton = _display displayCtrl 100156;
private _repairRefuelButton = _display displayCtrl 100169;
private _toGangGarageButton = _display displayCtrl 100170;
private _transferButton = _display displayCtrl 100178;
private _insureButton = _display displayCtrl 100179;


private _vehCfgRow = ["getVehicleRowParsed", "", _classname] call life_fnc_vehicleConfig;
if (_vehCfgRow isEqualTo []) exitWith {};
private _isStrifeDomination = if ("strifedom_car" in (_vehCfgRow select 3) || _classname == "I_APC_Wheeled_03_cannon_F") then {true} else {false};

private _enableToGarage = ((_myGangID isNotEqualTo -1) && (_myGangRank <= 3) && (playerSide isEqualTo civilian) && (_alive isNotEqualTo 0) && !(_isStrifeDomination));
//_enableToGarage = if (_alive == 0) then {false};

// Disable Get until vehicle is talent checked
_sellButton ctrlEnable true;
_getButton ctrlEnable true;
_modButton ctrlEnable true;
_repairRefuelButton ctrlEnable true;
_toGangGarageButton ctrlEnable false;
_transferButton ctrlEnable false;
_transferButton ctrlShow false;

// Insurable only while it is alive and not already covered. The label carries the state, so a covered vehicle reads as covered from the button.
_insureButton ctrlSetText (if (_insured isEqualTo 1) then {"Insured"} else {"Insure"});
_insureButton ctrlEnable ((_alive isNotEqualTo 0) && {_insured isNotEqualTo 1});
_insureButton buttonSetAction format ["[%1] spawn life_fnc_vehicleGarageInsure;", _data];

if (_enableToGarage) then {
	_toGangGarageButton ctrlEnable true;
	_toGangGarageButton ctrlShow true;
} else {
	_toGangGarageButton ctrlEnable false;
	_toGangGarageButton ctrlShow false;
};

// Show transfer button for alive vehicles
if (_alive isNotEqualTo 0) then {
	_transferButton ctrlEnable true;
	_transferButton ctrlShow true;
};

private _talentRequired = ["talentCheck", "", _classname] call life_fnc_vehicleConfig;
if (_talentRequired isEqualTo "") then {
	if (_alive == 1) then {
		_getButton buttonSetAction "[] spawn life_fnc_vehicleGaragePull;";
	} else {
		_getButton buttonSetAction (format ['["This vehicle is destroyed and cannot be recovered from the garage.","basic"] spawn life_fnc_handleMessage'])
	};
} else {
	_getButton buttonSetAction (format ['["You require the %1 talent before being able to pull this vehicle from your garage.","basic"] spawn life_fnc_handleMessage',_talentRequired]);
};

// {_x ctrlEnable !(_index isEqualTo -1)} forEach [_sellButton, _getButton];
if (_alive == 0) then {
	_sellButton ctrlEnable false;
	_modButton ctrlEnable false;
	_repairRefuelButton ctrlEnable false;
	_insureButton ctrlEnable false;
};

private _vehCfgRow = ["getVehicleRowParsed", "", _classname] call life_fnc_vehicleConfig;

_modButton buttonSetAction format ["[%1] spawn life_fnc_garageModMenu;", _data];
_repairRefuelButton buttonSetAction format ["[%1, %2] spawn life_fnc_vehicleGarageRepairRefuel;", _data, _vehCfgRow select 8];
_toGangGarageButton buttonSetAction format ["[%1] spawn life_fnc_gangGarageAdd;", _data];
_transferButton buttonSetAction format ["[%1] spawn life_fnc_vehicleGarageTransfer;", _data];

private _skin = ["colorname", _classname, _color] call life_fnc_vehicleTextures;
private _vehInfo = [_classname] call life_fnc_fetchVehInfo;
private _vehSellPrice = _vehCfgRow select 8;
private _vehGarageFee = _vehCfgRow select 9;
private _vehTrunkSpace = _vehCfgRow select 10;
private _textColor = if (_alive == 0) then {"#FF0000"} else {"#FFFFFF"};  // Set text color to red if _alive is 0, otherwise white
private _extraText = if (_alive == 0 ) then {"DESTROYED - "} else {""};

/*
	The title is the vehicle name and nothing else. It is one line high and does not wrap, so anything
	appended competes with the name for room. The plate and cover state share a details row below instead.

	A destroyed vehicle says nothing about cover: it has either paid out or there was none. The price is
*/
private _insuredText = switch (true) do {
	case (_alive == 0): {""};
	case (_insured isEqualTo 1): {"     <t color='#8cff9b'>INSURED</t>"};
	default {"     <t color='#ff8c8c'>NOT INSURED</t>"};
};

private _message = parseText format ["<t size='0.40'>&#160;</t><br/><img image='%2' size='1.15'/> | <t color='%3'>%4%1</t>", _vehInfo select 3, _vehInfo select 2, _textColor, _extraText];
_vehicleTitle ctrlSetStructuredText _message;

if (count _mods < 9) then {
	private _toAdd = 9 - (count _mods);
	for [{_x = 1}, {_x <= _toAdd}, {_x = _x + 1}] do {
		_mods pushBack 0;
	};
};

private _virtualModCap = ["getVirtualStorage", [_mods select 1]] call life_fnc_vehicleModConfig;
_vehTrunkSpace = _vehTrunkSpace + _virtualModCap;

private _details = "";

{
	_x params ["_title", "_value", "_show"];
	if (_show) then {
		_details = _details + format["%1: %2<br/><t size='0.25'>&#160;</t><br/>", _title, _value];
	};
} forEach [
	// Vehicle details
	// Plate and cover state on one row, above Garage Fee. One row not two: the panel shows ten and Paint is the tenth.
	["License plate", format ["%1%2", if (_customPlate isEqualTo "") then {_plate} else {_customPlate}, _insuredText], true],
	["Garage Fee", format ["<t color='#8cff9b'>$%1</t>", [_vehGarageFee] call life_fnc_numberText], _alive == 1],
	["Sale Price", format ["<t color='#8cff9b'>$%1</t>", [_vehSellPrice] call life_fnc_numberText], _alive == 1],
	["Max Speed", format ["%1 km/h", _vehInfo select 8], true],
	["Passenger Seats", (([_classname, true] call BIS_fnc_crewCount)-1), true],
	["Trunk Capacity", _vehTrunkSpace, true],
	["Fuel Capacity", format ["%1 [%2%3 Full]", _vehInfo select 12, ((_vehWear select 1) * 100) toFixed 1, "%"], true],
	["Armor Rating", format ["%1 [%2%3 Damage]", _vehInfo select 9, ((_vehWear select 0) * 100) toFixed 1, "%"], true],
	["Vehicle Alarm", if ((_mods select 0) isEqualTo 0) then {"No"} else {"Yes"}, true],
	["Paint", if !(_skin isEqualTo "") then {_skin} else {"Default"}, true]
];

_detailsText ctrlSetStructuredText parseText ("<t size='0.90'>" + _details + "</t>");
