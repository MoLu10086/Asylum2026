// File: fn_vehiclesMenuSelect.sqf

params ["_control", "_selectedIndex"];

disableSerialization;

private _display = findDisplay 31900;
private _priceDisplay = _display displayCtrl 31903;
private _purchaseButton = _display displayCtrl 31904;

// Get the classname and price of the selected vehicle
private _classname = _control lbData _selectedIndex;
private _price = _control lbValue _selectedIndex;

// Update the price display
_priceDisplay ctrlSetText format ["$%1", _price];

// Check if vehicle is locked (classname will be empty string if locked)
if (_classname isEqualTo "") then {
	_purchaseButton ctrlEnable false;
} else {
	_purchaseButton ctrlEnable true;
};
