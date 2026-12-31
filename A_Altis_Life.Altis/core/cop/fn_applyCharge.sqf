#include "..\..\macro.h"
if (scriptAvailable(0.75)) exitWith {["Please don't spam charges!", "basic"] spawn life_fnc_handleMessage;};
// File: fn_applyCharge.sqf
// Author: Paratus & Pizza Man

params [
	["_unitUID", ""]
];

if (_unitUID isEqualTo "") exitWith {closeDialog 0;};
disableSerialization;

// Error checks
if (isNull (findDisplay 5520)) exitWith {};
if ((lbCurSel 5522) isEqualTo -1) exitWith {["No charge selected", "basic"] spawn life_fnc_handleMessage;};

// Dialog display
private _display = findDisplay 5520;
waitUntil {!isNull _display};

// Controls
private _title = _display displayCtrl 5521;
private _list = _display displayCtrl 5522;
private _input = _display displayCtrl 5523;
private _button = _display displayCtrl 5524;

// Find unit object
private _players = allPlayers;
private _unit = _players param [_players findIf {((getPlayerUID _x) isEqualTo _unitUID) && !((side _x) isEqualTo west)}, objNull];
if (isNull _unit) exitWith {closeDialog 0};

// Init
private _inputAmount = parseNumber (ctrlText _input);
private _max = 5;

// Check if input exceeds max
if (_inputAmount > _max) then {

	// Inform player
	systemChat format["You cannot charge someone with more than %1 crimes at once!", _max];

	// Update
	_inputAmount = 0;
	ctrlSetText[5523, format["%1", _max]];
};

// More error checks
if (_inputAmount <= 0) exitWith {};
if ((isNull _unit) || (!isPlayer _unit) || (!alive _unit)) exitWith {closeDialog 0};

// Initalize data into variables
private _label = lbText[5522, lbCurSel 5522];
private _charge = (parseSimpleArray (lbData[5522, lbCurSel 5522])) select 0;

// Charge unit with 'x' number of crimes
[[_charge, _unit, _inputAmount], "TON_fnc_wantedAdd", 2] spawn life_fnc_MP;

// Inform all cops of charge
[[1, format["%4 has charged %1 with %2 count(s) of %3", [name _unit] call life_fnc_cleanName, _inputAmount, _label, [profileName] call life_fnc_cleanName]],"life_fnc_broadcast", west];

// Inform player of charge again
systemChat format ["You have charged %1 with %2 count(s) of %3", [name _unit] call life_fnc_cleanName, _inputAmount, _label];

[["-ADDCHARGE-", player, (profileName), format ["charged %1 (%2) with %3 count(s) of %4.", (name _unit), (getPlayerUID _unit), _inputAmount, _label]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;