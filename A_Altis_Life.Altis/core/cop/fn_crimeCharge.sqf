// File: fn_crimeCharge
// Author: Paratus & Pizza Man
// Description: Prompts to add a charge to a player

// Grab passed cursorObject from addaction -- WATCH INDEXs!!
params [
	"_target",
	"_caller",
	"_actionId",
	"_arguments"
];

_arguments params [
	["_unit", objNull, [objNull]]
];

disableSerialization;

// Error checks
if ((isNull _unit) || (!isPlayer _unit) || (!alive _unit) || ((side _unit) isEqualTo west)) exitWith {};
if (player distance _unit > 8) exitWith {};
if (!isNull (findDisplay 5520)) exitWith {closeDialog 0;};

// Create menu
createDialog "crimeChargeDiag";
waitUntil {!isNull (findDisplay 5520)};

// Dialog display
private _display = findDisplay 5520;
if (isNull _display) exitWith {};

// Controls
private _title = _display displayCtrl 5521;
private _list = _display displayCtrl 5522;
private _input = _display displayCtrl 5523;
private _button = _display displayCtrl 5524;

// Reset controls
{_x ctrlEnable false} forEach [_input, _button];
_title ctrlSetText format["Charge Citizen: %1", name _unit];

private _chargeList = ["getManualCharges"] call life_fnc_wantedChargesConfig;
{

	// Init
	_x params ["_chargeID", "_title", "_bounty", "_jailTime", "_isStackable"];

	// Populate list
	private _index = _list lbAdd _title;
	_list lbSetData [_index, str [_chargeID, _bounty, _isStackable]];
	if (_isStackable) then {_list lbSetTextRight [_index, "[Stackable]"]};
} forEach _chargeList;

// Sort list
lbSort _list;

// Event handlers
if ((isNull _unit) || (!isPlayer _unit) || (!alive _unit) || ((side _unit) isEqualTo west)) exitWith {closeDialog 0;};

// LBSelChanged
private _chargeSelected = {

	// Check display
	private _display = findDisplay 5520;
	if (isNull _display) exitWith {};

	// Controls
	private _input = _display displayCtrl 5523;
	private _button = _display displayCtrl 5524;
	private _chargeText = _display displayCtrl 5525;

	// Charge data
	private _chargeInfo = parseSimpleArray (lbData [5522, lbCurSel 5522]);
	_chargeInfo params [["_chargeID", 0], ["_bounty", 0], ["_isStackable", false]];

	// Reset charge input
	_input ctrlSetText "1";
	_input ctrlEnable _isStackable;

	// Enable charge button
	_button ctrlEnable true;

	// Update bounty text
	_chargeText ctrlSetStructuredText (parseText format ["<t size='0.125'>&#160;</t><br/><t size='0.85'>Charge Amount: <t color='#8CFF9B'>$%1</t></t>", [_bounty] call life_fnc_numberText]);

	// Fade in control
	if ((ctrlFade _chargeText) isEqualTo 1) then {_chargeText spawn{_this ctrlSetFade 0; _this ctrlCommit 0.10}};
};

// Assign handlers
_list ctrlSetEventHandler ["LBSelChanged", format ["call %1", _chargeSelected]];
_button ctrlSetEventHandler ["ButtonClick", format ["['%1'] call life_fnc_applyCharge", getPlayerUID _unit]];
